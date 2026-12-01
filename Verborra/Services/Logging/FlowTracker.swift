import Foundation

// MARK: - RingBuffer (T009)

/// Generic ring buffer with a fixed capacity. O(1) append, O(n) drain.
struct RingBuffer<T> {
    private var storage: [T] = []
    let capacity: Int

    init(capacity: Int) {
        self.capacity = capacity
        storage.reserveCapacity(capacity)
    }

    mutating func append(_ element: T) {
        if storage.count >= capacity {
            storage.removeFirst()
        }
        storage.append(element)
    }

    /// Returns all elements in insertion order and clears the buffer.
    mutating func drain() -> [T] {
        let result = storage
        storage.removeAll(keepingCapacity: true)
        return result
    }

    var count: Int { storage.count }
    var isEmpty: Bool { storage.isEmpty }
}

// MARK: - FlowTracker (T010)

/// Per-flow breadcrumb trail. Thread-safe (NSLock).
/// A flow starts with an initiating action (the hotkey) and ends on completion or an error.
final class FlowTracker: @unchecked Sendable {
    static let shared = FlowTracker()

    private var flows: [UUID: RingBuffer<Breadcrumb>] = [:]
    private let lock = NSLock()

    private init() {}

    /// Creates a new flow and returns its UUID.
    func beginFlow() -> UUID {
        let id = UUID()
        lock.lock()
        flows[id] = RingBuffer<Breadcrumb>(capacity: 20)
        lock.unlock()
        return id
    }

    /// Adds a breadcrumb to the given flow.
    func addBreadcrumb(_ breadcrumb: Breadcrumb, to flowId: UUID) {
        lock.lock()
        flows[flowId]?.append(breadcrumb)
        lock.unlock()
    }

    /// Drains the breadcrumbs of a flow and removes it. Returns an empty array if the flow is not found.
    func endFlow(_ flowId: UUID) -> [Breadcrumb] {
        lock.lock()
        let breadcrumbs = flows[flowId]?.drain() ?? []
        flows.removeValue(forKey: flowId)
        lock.unlock()
        return breadcrumbs
    }
}
