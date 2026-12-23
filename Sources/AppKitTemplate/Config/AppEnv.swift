import Foundation

enum AppEnvironment: String, Sendable {
    case development
    case staging
    case production
}

enum AppEnvError: Error, LocalizedError, Sendable {
    case missingFile(String)
    case invalidLine(Int, String)
    case missingKey(String)
    case invalidPort(String)
    case invalidEnvironment(String)
    case invalidURL(String)

    var errorDescription: String? {
        switch self {
        case let .missingFile(path):
            return "Missing environment file at: \(path)"
        case let .invalidLine(line, content):
            return "Invalid .env syntax at line \(line): \(content)"
        case let .missingKey(key):
            return "Missing required environment key: \(key)"
        case let .invalidPort(value):
            return "Invalid PORT value (expected 1...65535): \(value)"
        case let .invalidEnvironment(value):
            return "Invalid APP_ENV value: \(value)"
        case let .invalidURL(value):
            return "Invalid APP_URL value: \(value)"
        }
    }
}

struct AppEnv: Sendable {
    let port: UInt16
    let appEnv: AppEnvironment
    let appURL: URL

    static func load(
        fileManager: FileManager = FileManager(),
        processEnvironment: [String: String] = ProcessInfo.processInfo.environment
    ) throws -> AppEnv {
        let envURL = URL(fileURLWithPath: fileManager.currentDirectoryPath)
            .appendingPathComponent(".env")

        var merged = processEnvironment
        if fileManager.fileExists(atPath: envURL.path) {
            let contents = try String(contentsOf: envURL, encoding: .utf8)
            let parsed = try parse(contents: contents)
            for (key, value) in parsed where merged[key] == nil {
                merged[key] = value
            }
        } else if merged["PORT"] == nil && merged["APP_ENV"] == nil {
            throw AppEnvError.missingFile(envURL.path)
        }

        return try validate(environment: merged)
    }

    static func parse(contents: String) throws -> [String: String] {
        var result: [String: String] = [:]
        let lines = contents.components(separatedBy: .newlines)

        for (index, rawLine) in lines.enumerated() {
            let trimmed = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty || trimmed.hasPrefix("#") {
                continue
            }

            guard let separatorIndex = trimmed.firstIndex(of: "=") else {
                throw AppEnvError.invalidLine(index + 1, rawLine)
            }

            let key = String(trimmed[..<separatorIndex])
                .trimmingCharacters(in: .whitespaces)
            let rawValue = String(trimmed[trimmed.index(after: separatorIndex)...])
                .trimmingCharacters(in: .whitespaces)

            guard !key.isEmpty else {
                throw AppEnvError.invalidLine(index + 1, rawLine)
            }

            let cleanedValue = stripQuotes(from: rawValue)
            result[key] = cleanedValue
        }

        return result
    }

    static func validate(environment: [String: String]) throws -> AppEnv {
        let portString = environment["PORT"] ?? "7000"
        guard let portInt = Int(portString), (1...65535).contains(portInt),
              let port = UInt16(exactly: portInt)
        else {
            throw AppEnvError.invalidPort(portString)
        }

        guard let envRaw = environment["APP_ENV"], !envRaw.isEmpty else {
            throw AppEnvError.missingKey("APP_ENV")
        }
        guard let appEnv = AppEnvironment(rawValue: envRaw) else {
            throw AppEnvError.invalidEnvironment(envRaw)
        }

        guard let urlString = environment["APP_URL"], !urlString.isEmpty else {
            throw AppEnvError.missingKey("APP_URL")
        }
        guard let appURL = URL(string: urlString), appURL.scheme != nil else {
            throw AppEnvError.invalidURL(urlString)
        }

        return AppEnv(port: port, appEnv: appEnv, appURL: appURL)
    }

    private static func stripQuotes(from value: String) -> String {
        if value.count >= 2,
           (value.hasPrefix("\"") && value.hasSuffix("\"")) ||
           (value.hasPrefix("'") && value.hasSuffix("'")) {
            return String(value.dropFirst().dropLast())
        }
        return value
    }
}
