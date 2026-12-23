import AppKit

@MainActor
private func bootstrapApplication() {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.regular)
    app.run()
}

bootstrapApplication()
