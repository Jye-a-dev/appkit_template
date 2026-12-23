import AppKit
import Observation

@MainActor
final class SidebarViewController: NSViewController {
    private let store: ExampleStore
    private let titleLabel = NSTextField(labelWithString: "Navigation")
    private let countLabel = NSTextField(labelWithString: "")

    init(store: ExampleStore) {
        self.store = store
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported for programmatic view controllers")
    }

    override func loadView() {
        let rootView = NSView()
        rootView.wantsLayer = true
        rootView.layer?.backgroundColor = DesignTokens.Colors.surface.cgColor
        view = rootView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureLayout()
        observeCounts()
    }

    private func configureLayout() {
        titleLabel.font = DesignTokens.Typography.headline
        titleLabel.textColor = DesignTokens.Colors.primaryText

        countLabel.font = DesignTokens.Typography.caption
        countLabel.textColor = DesignTokens.Colors.secondaryText

        let buttons = ExampleFilter.allCases.map { filter in
            let button = NSButton(
                title: filter.title,
                target: self,
                action: #selector(handleSelectFilter(_:))
            )
            button.bezelStyle = .recessed
            button.identifier = NSUserInterfaceItemIdentifier(filter.rawValue)
            return button
        }

        let stack = NSStackView(views: [titleLabel, countLabel] + buttons)
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = DesignTokens.Spacing.sm
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: DesignTokens.Spacing.lg),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DesignTokens.Spacing.md),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DesignTokens.Spacing.md)
        ])
    }

    private func observeCounts() {
        withObservationTracking {
            countLabel.stringValue = "\(store.activeCount) active · \(store.items.count) total"
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                self?.observeCounts()
            }
        }
    }

    @objc private func handleSelectFilter(_ sender: NSButton) {
        guard let rawValue = sender.identifier?.rawValue,
              let filter = ExampleFilter(rawValue: rawValue)
        else {
            return
        }
        store.filter = filter
    }
}
