import Foundation

protocol ExampleAPIClientProtocol: Sendable {
    func fetchItems() async throws -> [ExampleItem]
    func createItem(title: String) async throws -> ExampleItem
    func toggleItem(id: UUID) async throws -> ExampleItem
    func deleteItem(id: UUID) async throws
}

actor InMemoryExampleAPIClient: ExampleAPIClientProtocol {
    private var storage: [ExampleItem]

    init(seedItems: [ExampleItem] = InMemoryExampleAPIClient.defaultSeed()) {
        self.storage = seedItems
    }

    func fetchItems() async throws -> [ExampleItem] {
        storage.sorted { $0.createdAt > $1.createdAt }
    }

    func createItem(title: String) async throws -> ExampleItem {
        let validTitle = try ExampleSchema.validateTitle(title)
        let item = ExampleItem(title: validTitle)
        storage.insert(item, at: 0)
        return item
    }

    func toggleItem(id: UUID) async throws -> ExampleItem {
        guard let index = storage.firstIndex(where: { $0.id == id }) else {
            throw ExampleError.itemNotFound(id)
        }
        storage[index].isCompleted.toggle()
        return storage[index]
    }

    func deleteItem(id: UUID) async throws {
        guard let index = storage.firstIndex(where: { $0.id == id }) else {
            throw ExampleError.itemNotFound(id)
        }
        storage.remove(at: index)
    }

    private static func defaultSeed() -> [ExampleItem] {
        [
            ExampleItem(title: "Configure Swift 6 Strict Concurrency", isCompleted: true),
            ExampleItem(title: "Verify programmatic AppKit Auto Layout", isCompleted: false),
            ExampleItem(title: "Test DevHealthServer on /health", isCompleted: false)
        ]
    }
}
