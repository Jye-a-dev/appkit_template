import AppKit

@MainActor
final class MainWindowController: NSWindowController, NSToolbarDelegate {
    private static let toolbarIdentifier = NSToolbar.Identifier("MainToolbar")
    private static let reloadItemIdentifier = NSToolbarItem.Identifier("ReloadItems")

    private let splitViewController: MainSplitViewController
    private let store = ExampleStore()

    init(appEnv: AppEnv?) {
        self.splitViewController = MainSplitViewController(store: store, appEnv: appEnv)

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 920, height: 600),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "AppKitTemplate"
        window.minSize = NSSize(width: 680, height: 440)
        window.center()
        window.contentViewController = splitViewController

        super.init(window: window)

        let toolbar = NSToolbar(identifier: Self.toolbarIdentifier)
        toolbar.delegate = self
        toolbar.displayMode = .iconOnly
        window.toolbar = toolbar
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported for programmatic window controllers")
    }

    func toolbarAllowedItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
        [
            .flexibleSpace,
            Self.reloadItemIdentifier
        ]
    }

    func toolbarDefaultItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
        [
            .flexibleSpace,
            Self.reloadItemIdentifier
        ]
    }

    func toolbar(
        _ toolbar: NSToolbar,
        itemForItemIdentifier itemIdentifier: NSToolbarItem.Identifier,
        willBeInsertedIntoToolbar flag: Bool
    ) -> NSToolbarItem? {
        guard itemIdentifier == Self.reloadItemIdentifier else {
            return nil
        }

        let item = NSToolbarItem(itemIdentifier: itemIdentifier)
        item.label = "Reload"
        item.toolTip = "Reload Example Items"
        item.image = NSImage(systemSymbolName: "arrow.clockwise", accessibilityDescription: "Reload")
        item.target = self
        item.action = #selector(handleReload)
        return item
    }

    @objc private func handleReload() {
        Task { [weak self] in
            await self?.store.loadItems()
        }
    }
}
