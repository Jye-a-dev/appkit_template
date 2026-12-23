import Foundation
import Observation

@MainActor
@Observable
final class ExampleStore {
    private let apiClient: any ExampleAPIClientProtocol

    private(set) var items: [ExampleItem] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    var filter: ExampleFilter = .all

    var filteredItems: [ExampleItem] {
        switch filter {
        case .all:
            return items
        case .active:
            return items.filter { !$0.isCompleted }
        case .completed:
            return items.filter(\.isCompleted)
        }
    }

    var activeCount: Int {
        items.count(where: { !$0.isCompleted })
    }

    init(apiClient: any ExampleAPIClientProtocol = InMemoryExampleAPIClient()) {
        self.apiClient = apiClient
    }

    func loadItems() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            items = try await apiClient.fetchItems()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func addItem(title: String) async {
        errorMessage = nil
        do {
            let validTitle = try ExampleSchema.validateTitle(title)
            let created = try await apiClient.createItem(title: validTitle)
            items.insert(created, at: 0)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleItem(id: UUID) async {
        errorMessage = nil
        do {
            let updated = try await apiClient.toggleItem(id: id)
            if let index = items.firstIndex(where: { $0.id == id }) {
                items[index] = updated
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteItem(id: UUID) async {
        errorMessage = nil
        do {
            try await apiClient.deleteItem(id: id)
            items.removeAll { $0.id == id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func clearError() {
        errorMessage = nil
    }
}
