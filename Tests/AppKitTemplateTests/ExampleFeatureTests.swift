import Foundation
import Testing

@testable import AppKitTemplate

@Suite("Example Feature Tests")
struct ExampleFeatureTests {
    @Test("Schema trims and validates valid title")
    func validateValidTitle() throws {
        let result = try ExampleSchema.validateTitle("  Build macOS app  ")
        #expect(result == "Build macOS app")
    }

    @Test("Schema rejects empty or short titles")
    func rejectInvalidTitles() {
        #expect(throws: ExampleError.emptyTitle) {
            try ExampleSchema.validateTitle("   ")
        }
        #expect(throws: ExampleError.titleTooShort(min: 3)) {
            try ExampleSchema.validateTitle("ab")
        }
    }

    @Test("Store loads, adds, toggles, and deletes items")
    @MainActor
    func storeCrudFlow() async {
        let client = InMemoryExampleAPIClient(seedItems: [])
        let store = ExampleStore(apiClient: client)

        await store.loadItems()
        #expect(store.items.isEmpty)

        await store.addItem(title: "Write unit tests")
        #expect(store.items.count == 1)
        #expect(store.activeCount == 1)

        if let firstID = store.items.first?.id {
            await store.toggleItem(id: firstID)
            #expect(store.items.first?.isCompleted == true)
            #expect(store.activeCount == 0)

            await store.deleteItem(id: firstID)
            #expect(store.items.isEmpty)
        }
    }

    @Test("AppEnv validates environment dictionary")
    func validateAppEnv() throws {
        let env = try AppEnv.validate(environment: [
            "PORT": "7000",
            "APP_ENV": "development",
            "APP_URL": "http://localhost:7000"
        ])
        #expect(env.port == 7000)
        #expect(env.appEnv == .development)
        #expect(env.appURL.absoluteString == "http://localhost:7000")
    }
}
