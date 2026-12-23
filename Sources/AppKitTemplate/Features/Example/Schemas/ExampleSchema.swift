import Foundation

enum ExampleSchema {
    static let minTitleLength = 3
    static let maxTitleLength = 120

    static func validateTitle(_ rawTitle: String) throws -> String {
        let trimmed = rawTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw ExampleError.emptyTitle
        }
        guard trimmed.count >= minTitleLength else {
            throw ExampleError.titleTooShort(min: minTitleLength)
        }
        guard trimmed.count <= maxTitleLength else {
            throw ExampleError.titleTooLong(max: maxTitleLength)
        }
        return trimmed
    }
}
