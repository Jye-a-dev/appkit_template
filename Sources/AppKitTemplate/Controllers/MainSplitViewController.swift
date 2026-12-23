import AppKit

@MainActor
final class MainSplitViewController: NSSplitViewController {
    private let store: ExampleStore
    private let appEnv: AppEnv?

    init(store: ExampleStore = ExampleStore(), appEnv: AppEnv?) {
        self.store = store
        self.appEnv = appEnv
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported for programmatic view controllers")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        let sidebarVC = SidebarViewController(store: store)
        let workspaceVC = ExampleWorkspaceViewController(store: store, appEnv: appEnv)

        let sidebarItem = NSSplitViewItem(sidebarWithViewController: sidebarVC)
        sidebarItem.minimumThickness = 180
        sidebarItem.maximumThickness = 260

        let workspaceItem = NSSplitViewItem(viewController: workspaceVC)
        workspaceItem.minimumThickness = 420

        addSplitViewItem(sidebarItem)
        addSplitViewItem(workspaceItem)
    }
}
