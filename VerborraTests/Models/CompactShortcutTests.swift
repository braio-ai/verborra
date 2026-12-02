import Carbon.HIToolbox
import Foundation
import Testing
@testable import Verborra

// MARK: - CompactShortcutTests (issue #4)

@MainActor
struct CompactShortcutTests {

    private let optionSpace = GlobalShortcut(keyCode: UInt16(kVK_Space), modifiers: [.option])
    private let optionShiftSpace = GlobalShortcut(keyCode: UInt16(kVK_Space), modifiers: [.option, .shift])
    private let commandShiftK = GlobalShortcut(keyCode: UInt16(kVK_ANSI_K), modifiers: [.command, .shift])

    private func isolatedDefaults() -> UserDefaults {
        let suite = "CompactShortcutTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    private func stubValidator() -> ShortcutValidator {
        ShortcutValidator(symbolicHotKeys: { [] }, trialRegister: { _ in true })
    }

    private func compactStore(_ defaults: UserDefaults) -> GlobalShortcutStore {
        GlobalShortcutStore(
            defaults: defaults,
            storageKey: GlobalShortcutStore.compactStorageKey,
            fallback: .compactDefault,
            legacyKey: nil
        )
    }

    private func storeData(_ shortcut: GlobalShortcut, in defaults: UserDefaults) {
        defaults.set(try? JSONEncoder().encode(shortcut), forKey: GlobalShortcutStore.storageKey)
    }

    // MARK: - Store and defaults (A1, R11)

    @Test func compactStoreDefaultsToOptionSpace() {
        let store = compactStore(isolatedDefaults())
        #expect(store.current == optionSpace)
        #expect(GlobalShortcut.compactDefault == optionSpace)
        #expect(store.active == optionSpace)
        #expect(store.isCleared == false)
    }

    @Test func freshMainStoreDefaultsToOptionShiftSpace() {
        let defaults = isolatedDefaults()
        let store = GlobalShortcutStore(defaults: defaults)
        store.swapDefaultsOnce()
        #expect(store.current == optionShiftSpace)
        #expect(GlobalShortcut.fullDefault == optionShiftSpace)
        #expect(defaults.bool(forKey: GlobalShortcutStore.defaultsSwappedKey))
    }

    @Test func storedOptionSpaceMovesToOptionShiftSpaceOnce() {
        let defaults = isolatedDefaults()
        storeData(optionSpace, in: defaults)
        let first = GlobalShortcutStore(defaults: defaults)
        first.swapDefaultsOnce()
        #expect(first.current == optionShiftSpace)

        // The user sets ⌥Space again on purpose: the next launch keeps it.
        first.save(optionSpace)
        let second = GlobalShortcutStore(defaults: defaults)
        second.swapDefaultsOnce()
        #expect(second.current == optionSpace)
    }

    @Test func legacyOptionSpaceAlsoMoves() {
        let defaults = isolatedDefaults()
        defaults.set(#"{"carbonKeyCode":49,"carbonModifiers":2048}"#, forKey: GlobalShortcutStore.legacyStorageKey)
        let store = GlobalShortcutStore(defaults: defaults)
        store.swapDefaultsOnce()
        #expect(store.current == optionShiftSpace)
        #expect(GlobalShortcutStore(defaults: defaults).current == optionShiftSpace)
    }

    @Test func otherStoredMainShortcutStays() {
        let defaults = isolatedDefaults()
        storeData(commandShiftK, in: defaults)
        let store = GlobalShortcutStore(defaults: defaults)
        store.swapDefaultsOnce()
        #expect(store.current == commandShiftK)
        #expect(defaults.bool(forKey: GlobalShortcutStore.defaultsSwappedKey))
    }

    @Test func compactStoreDoesNotTouchTheMainKey() {
        let defaults = isolatedDefaults()
        let store = compactStore(defaults)
        store.save(commandShiftK)
        #expect(defaults.data(forKey: GlobalShortcutStore.storageKey) == nil)
        #expect(defaults.object(forKey: GlobalShortcutStore.legacyStorageKey) == nil)
        #expect(defaults.data(forKey: GlobalShortcutStore.compactStorageKey) != nil)
    }

    @Test func clearedShortcutSurvivesRelaunch() {
        let defaults = isolatedDefaults()
        compactStore(defaults).clear()
        let relaunched = compactStore(defaults)
        #expect(relaunched.isCleared)
        #expect(relaunched.active == nil)
    }

    @Test func saveEndsTheClearedState() {
        let defaults = isolatedDefaults()
        let store = compactStore(defaults)
        let before = store.current
        store.clear()
        store.save(before)
        #expect(store.isCleared == false)
        #expect(store.active == before)
        #expect(compactStore(defaults).active == before)
    }

    // MARK: - Validation (A3)

    @Test func shortcutOfTheOtherWindowIsRejected() {
        let validator = stubValidator()
        #expect(validator.validate(optionSpace, taken: optionSpace) == .rejected(.usedByOtherShortcut))
        let withFn = GlobalShortcut(keyCode: optionSpace.keyCode, modifiers: [.fn, .option])
        #expect(validator.validate(withFn, taken: optionSpace) == .rejected(.usedByOtherShortcut))
        #expect(validator.validate(optionShiftSpace, taken: optionSpace) == .ok)
    }

    @Test func mainFieldRejectsTheCompactShortcut() {
        let main = GlobalHotkeyService(
            store: GlobalShortcutStore(defaults: isolatedDefaults()),
            validator: stubValidator(),
            otherShortcut: { [optionSpace] in optionSpace }
        )
        #expect(main.validate(optionSpace) == .rejected(.usedByOtherShortcut))
        #expect(main.apply(optionSpace) == .rejected(.usedByOtherShortcut))
        #expect(main.lastRejection == .usedByOtherShortcut)
        #expect(main.shortcut != optionSpace)
    }

    // MARK: - Registration (A1, A3)

    @Test func shortcutEqualToTheOtherIsNotRegistered() {
        #expect(GlobalHotkeyService.shouldRegister(optionSpace, other: optionSpace) == false)
        let withFn = GlobalShortcut(keyCode: optionSpace.keyCode, modifiers: [.fn, .option])
        #expect(GlobalHotkeyService.shouldRegister(withFn, other: optionSpace) == false)
        #expect(GlobalHotkeyService.shouldRegister(optionSpace, other: optionShiftSpace))
    }

    @Test func clearedShortcutIsNotRegistered() {
        #expect(GlobalHotkeyService.shouldRegister(nil, other: nil) == false)
        #expect(GlobalHotkeyService.shouldRegister(nil, other: optionSpace) == false)
    }

    @Test func mainShortcutRegistersWhenEqualToCompact() {
        #expect(GlobalHotkeyService.shouldRegister(optionSpace, other: nil))
    }

    // MARK: - Settings row (A2)

    @Test func recorderShowsNotSetWhenCleared() {
        let notSet = LocalizationManager.shared.string("shortcut.recorder.none")
        #expect(notSet != "shortcut.recorder.none")
        #expect(ShortcutRecorderNSView.idleText(for: nil) == notSet)
        #expect(ShortcutRecorderNSView.idleText(for: optionSpace) == ShortcutFormatter.string(optionSpace))
    }
}
