import ApplicationServices
import Foundation
import KeyboardShortcuts
import Observation

// MARK: - KeyboardShortcuts Name Extension

extension KeyboardShortcuts.Name {
    static let toggleOverlay = Self("toggleOverlay", default: .init(.space, modifiers: .option))
    /// Compact mode (issue #4); no default here: `GlobalShortcutStore.compact` is the source.
    static let toggleCompact = Self("toggleCompact")
}

// MARK: - HotkeyRegistrationStatus (spec 015, T073)

enum HotkeyRegistrationStatus: Equatable {
    enum Mechanism: String {
        case carbon
        case eventTap
    }

    case active(Mechanism)
    case needsAccessibility
    case failed(String)
    case paused
    /// Nothing registered: the shortcut is cleared or equals the other Verborra shortcut (issue #4).
    case off
}

// MARK: - GlobalHotkeyServiceProtocol (contracts/global-shortcut.md)

@MainActor
protocol GlobalHotkeyServiceProtocol: AnyObject {
    var shortcut: GlobalShortcut? { get }
    var status: HotkeyRegistrationStatus { get }
    var isPaused: Bool { get set }
    func start(onToggle: @escaping @MainActor () -> Void)
    func validate(_ candidate: GlobalShortcut) -> ShortcutValidationResult
    func apply(_ candidate: GlobalShortcut) -> ShortcutValidationResult
    func resetToDefault()
    func stop()
}

// MARK: - GlobalHotkeyService

/// The global shortcut that opens the floating window. Shortcuts without Fn use Carbon
/// (via KeyboardShortcuts, no permission needed); shortcuts with Fn use `FnEventTap`
/// (needs Accessibility). Only one mechanism is ever active.
@MainActor
@Observable
final class GlobalHotkeyService: GlobalHotkeyServiceProtocol {
    private(set) var status: HotkeyRegistrationStatus = .paused
    /// The last rejection, shown under the recorder field.
    private(set) var lastRejection: ShortcutRejection?

    /// nil when cleared (compact mode only, issue #4).
    var shortcut: GlobalShortcut? { store.active }

    var isPaused: Bool = false {
        didSet {
            guard isPaused != oldValue else { return }
            applyPause()
        }
    }

    /// Called after a successful `apply` or `clear`.
    @ObservationIgnored var onShortcutChange: (@MainActor () -> Void)?

    @ObservationIgnored private let name: KeyboardShortcuts.Name
    @ObservationIgnored private let store: GlobalShortcutStore
    @ObservationIgnored private let validator: ShortcutValidator
    @ObservationIgnored private let otherShortcut: @MainActor () -> GlobalShortcut?
    @ObservationIgnored private let yieldsToOther: Bool
    @ObservationIgnored private var fnTap: FnEventTap?
    @ObservationIgnored private var onToggle: (@MainActor () -> Void)?
    @ObservationIgnored private var didInstallCarbonHandler = false
    @ObservationIgnored private var mechanism: HotkeyRegistrationStatus.Mechanism = .carbon
    @ObservationIgnored private let log = DiagnosticLogger.logger(for: .hotkey)
    @ObservationIgnored private let logUserAction = DiagnosticLogger.logger(for: .userAction)

    /// `otherShortcut`: the other Verborra shortcut, rejected by `validate`. `yieldsToOther`: when true,
    /// a shortcut equal to it is not registered (only the compact service yields, so the main one always works).
    init(
        name: KeyboardShortcuts.Name = .toggleOverlay,
        store: GlobalShortcutStore? = nil,
        validator: ShortcutValidator = ShortcutValidator(),
        otherShortcut: @escaping @MainActor () -> GlobalShortcut? = { nil },
        yieldsToOther: Bool = false
    ) {
        self.name = name
        self.store = store ?? .shared
        self.validator = validator
        self.otherShortcut = otherShortcut
        self.yieldsToOther = yieldsToOther
    }

    func start(onToggle: @escaping @MainActor () -> Void) {
        self.onToggle = onToggle
        register()
        observeAccessibility()
    }

    func stop() {
        KeyboardShortcuts.disable(name)
        fnTap?.stop()
        fnTap = nil
    }

    func validate(_ candidate: GlobalShortcut) -> ShortcutValidationResult {
        validator.validate(candidate, current: store.current, taken: otherShortcut())
    }

    @discardableResult
    func apply(_ candidate: GlobalShortcut) -> ShortcutValidationResult {
        let result = validate(candidate)
        switch result {
        case .rejected(let rejection):
            lastRejection = rejection
            log.info("Global shortcut rejected", metadata: [
                "hotkey": name.rawValue,
                "candidate": ShortcutFormatter.string(candidate),
                "reason": rejection.rawValue
            ])
        case .ok:
            lastRejection = nil
            let old = store.current
            store.save(candidate)
            register()
            log.info("Global shortcut changed", metadata: [
                "hotkey": name.rawValue,
                "old": ShortcutFormatter.string(old),
                "new": ShortcutFormatter.string(candidate),
                "mechanism": mechanism.rawValue
            ])
            onShortcutChange?()
        }
        return result
    }

    func resetToDefault() {
        apply(store.fallback)
    }

    /// Clears the shortcut: nothing is registered until a new one is set (compact mode, issue #4).
    func clear() {
        let old = store.current
        store.clear()
        register()
        DiagnosticLogger.logger(for: .settings).info("Global shortcut cleared", metadata: [
            "hotkey": name.rawValue,
            "old": ShortcutFormatter.string(old)
        ])
        onShortcutChange?()
    }

    /// False for a cleared shortcut or one equal to `other` (Fn ignored).
    static func shouldRegister(_ shortcut: GlobalShortcut?, other: GlobalShortcut?) -> Bool {
        guard let shortcut else { return false }
        return !ShortcutValidator.isSame(shortcut, other)
    }

    // MARK: - Registration

    /// Tears down both mechanisms, then sets up the one the current shortcut needs.
    func register() {
        fnTap?.stop()
        fnTap = nil
        guard let current = store.active,
              Self.shouldRegister(current, other: yieldsToOther ? otherShortcut() : nil) else {
            KeyboardShortcuts.setShortcut(nil, for: name)
            status = .off
            return
        }

        if current.requiresEventTap {
            mechanism = .eventTap
            KeyboardShortcuts.setShortcut(nil, for: name)
            let tap = FnEventTap(shortcut: current) { [weak self] in
                Task { @MainActor in self?.fire() }
            }
            tap.isPaused = isPaused
            if tap.start() {
                fnTap = tap
                status = isPaused ? .paused : .active(.eventTap)
            } else if !AXIsProcessTrusted() {
                status = .needsAccessibility
                logRegistrationFailure(current, error: "accessibility not granted")
            } else {
                status = .failed("CGEvent.tapCreate returned nil")
                logRegistrationFailure(current, error: "tapCreate returned nil")
            }
        } else {
            mechanism = .carbon
            KeyboardShortcuts.setShortcut(
                .init(carbonKeyCode: Int(current.keyCode), carbonModifiers: current.modifiers.carbonFlags),
                for: name
            )
            if !didInstallCarbonHandler {
                didInstallCarbonHandler = true
                KeyboardShortcuts.onKeyDown(for: name) { [weak self] in
                    Task { @MainActor in self?.fire() }
                }
            }
            if isPaused {
                KeyboardShortcuts.disable(name)
                status = .paused
            } else {
                KeyboardShortcuts.enable(name)
                status = .active(.carbon)
            }
        }
    }

    // MARK: - Private

    private func fire() {
        guard !isPaused else { return }
        logUserAction.info("Hotkey triggered", metadata: ["hotkey": name.rawValue, "mechanism": mechanism.rawValue])
        onToggle?()
    }

    private func applyPause() {
        guard status != .off else { return }
        switch mechanism {
        case .carbon:
            if isPaused {
                KeyboardShortcuts.disable(name)
            } else {
                KeyboardShortcuts.enable(name)
            }
        case .eventTap:
            fnTap?.isPaused = isPaused
        }
        if isPaused {
            status = .paused
        } else if case .paused = status {
            status = mechanism == .eventTap && fnTap == nil ? .needsAccessibility : .active(mechanism)
        }
    }

    private func logRegistrationFailure(_ shortcut: GlobalShortcut, error: String) {
        log.error(
            "Global shortcut registration failed",
            parameters: [
                "hotkey": name.rawValue,
                "shortcut": ShortcutFormatter.string(shortcut),
                "mechanism": mechanism.rawValue,
                "error": error
            ],
            errorCode: "hotkeyRegistrationFailed"
        )
    }

    /// Re-registers the Fn tap once Accessibility is granted.
    private func observeAccessibility() {
        withObservationTracking {
            _ = PermissionManager.shared.accessibilityStatus
        } onChange: { [weak self] in
            Task { @MainActor in
                guard let self else { return }
                if PermissionManager.shared.accessibilityStatus == .granted, self.status == .needsAccessibility {
                    self.register()
                }
                self.observeAccessibility()
            }
        }
    }
}
