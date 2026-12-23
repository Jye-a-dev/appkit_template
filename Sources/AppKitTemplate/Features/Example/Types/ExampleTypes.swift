import Foundation

enum ExampleFilter: String, CaseIterable, Sendable {
    case all
    case active
    case completed

    var title: String {
        switch self {
        case .all:
            return "All"
        case .active:
            return "Active"
        case .completed:
            return "Completed"
        }
    }
}

struct ExampleItem: Identifiable, Hashable, Sendable {
    let id: UUID
    var title: String
    var isCompleted: Bool
    let createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        isCompleted: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.createdAt = createdAt
    }
}

enum ExampleError: Error, LocalizedError, Equatable, Sendable {
    case emptyTitle
    case titleTooShort(min: Int)
    case titleTooLong(max: Int)
    case itemNotFound(UUID)

    var errorDescription: String? {
        switch self {
        case .emptyTitle:
            return "Title cannot be empty."
        case let .titleTooShort(min):
            return "Title must be at least \(min) characters."
        case let .titleTooLong(max):
            return "Title must not exceed \(max) characters."
        case let .itemNotFound(id):
            return "Item not found: \(id.uuidString)"
        }
    }
}
