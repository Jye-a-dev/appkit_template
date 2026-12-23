import AppKit

enum DesignTokens {
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
    }

    enum Radius {
        static let sm: CGFloat = 6
        static let md: CGFloat = 10
    }

    enum Typography {
        static let title = NSFont.systemFont(ofSize: 20, weight: .semibold)
        static let headline = NSFont.systemFont(ofSize: 14, weight: .semibold)
        static let body = NSFont.systemFont(ofSize: 13, weight: .regular)
        static let caption = NSFont.systemFont(ofSize: 11, weight: .medium)
    }

    enum Colors {
        static let background = NSColor(name: "AppBackground") { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                ? NSColor(srgbRed: 0.11, green: 0.12, blue: 0.14, alpha: 1.0)
                : NSColor(srgbRed: 0.97, green: 0.97, blue: 0.98, alpha: 1.0)
        }

        static let surface = NSColor(name: "AppSurface") { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                ? NSColor(srgbRed: 0.16, green: 0.17, blue: 0.20, alpha: 1.0)
                : NSColor.white
        }

        static let border = NSColor(name: "AppBorder") { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                ? NSColor.white.withAlphaComponent(0.12)
                : NSColor.black.withAlphaComponent(0.10)
        }

        static let primaryText = NSColor.labelColor
        static let secondaryText = NSColor.secondaryLabelColor
        static let accent = NSColor.controlAccentColor
        static let danger = NSColor.systemRed
        static let success = NSColor.systemGreen
    }
}
