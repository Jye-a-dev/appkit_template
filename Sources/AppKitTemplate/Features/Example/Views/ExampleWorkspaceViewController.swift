import AppKit
import Observation

@MainActor
final class ExampleWorkspaceViewController: NSViewController {
    private let store: ExampleStore
    private let appEnv: AppEnv?

    private let headerLabel = NSTextField(labelWithString: "Example Workspace")
    private let subtitleLabel = NSTextField(labelWithString: "")
    private let inputField = NSTextField()
    private let addButton = NSButton(title: "Add Item", target: nil, action: nil)
    private let filterControl = NSSegmentedControl(
        labels: ExampleFilter.allCases.map(\.title),
        trackingMode: .selectOne,
        target: nil,
        action: nil
    )
    private let errorBanner = NSTextField(labelWithString: "")
    private let listStackView = NSStackView()
    private let scrollView = NSScrollView()

    init(store: ExampleStore, appEnv: AppEnv?) {
        self.store = store
        self.appEnv = appEnv
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported for programmatic view controllers")
    }

    override func loadView() {
        let rootView = NSView()
        rootView.wantsLayer = true
        rootView.layer?.backgroundColor = DesignTokens.Colors.background.cgColor
        view = rootView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureHierarchy()
        configureActions()
        observeStore()

        Task { [weak self] in
            await self?.store.loadItems()
        }
    }

    private func configureHierarchy() {
        headerLabel.font = DesignTokens.Typography.title
        headerLabel.textColor = DesignTokens.Colors.primaryText

        let portText = appEnv.map { String($0.port) } ?? "7000"
        let envText = appEnv?.appEnv.rawValue ?? "development"
        subtitleLabel.font = DesignTokens.Typography.caption
        subtitleLabel.textColor = DesignTokens.Colors.secondaryText
        subtitleLabel.stringValue = "Env: \(envText) · Health: http://localhost:\(portText)/health"

        inputField.placeholderString = "Enter a task title (min 3 chars)..."
        inputField.bezelStyle = .roundedBezel

        addButton.bezelStyle = .rounded
        addButton.keyEquivalent = "\r"

        filterControl.selectedSegment = 0

        errorBanner.font = DesignTokens.Typography.caption
        errorBanner.textColor = DesignTokens.Colors.danger
        errorBanner.isHidden = true

        let inputRow = NSStackView(views: [inputField, addButton])
        inputRow.orientation = .horizontal
        inputRow.spacing = DesignTokens.Spacing.sm
        inputRow.alignment = .centerY

        listStackView.orientation = .vertical
        listStackView.spacing = DesignTokens.Spacing.sm
        listStackView.alignment = .leading
        listStackView.translatesAutoresizingMaskIntoConstraints = false

        let documentContainer = NSView()
        documentContainer.translatesAutoresizingMaskIntoConstraints = false
        documentContainer.addSubview(listStackView)

        NSLayoutConstraint.activate([
            listStackView.topAnchor.constraint(equalTo: documentContainer.topAnchor),
            listStackView.leadingAnchor.constraint(equalTo: documentContainer.leadingAnchor),
            listStackView.trailingAnchor.constraint(equalTo: documentContainer.trailingAnchor),
            listStackView.bottomAnchor.constraint(lessThanOrEqualTo: documentContainer.bottomAnchor)
        ])

        scrollView.documentView = documentContainer
        scrollView.hasVerticalScroller = true
        scrollView.drawsBackground = false

        NSLayoutConstraint.activate([
            documentContainer.widthAnchor.constraint(equalTo: scrollView.contentView.widthAnchor)
        ])

        let mainStack = NSStackView(views: [
            headerLabel,
            subtitleLabel,
            inputRow,
            filterControl,
            errorBanner,
            scrollView
        ])
        mainStack.orientation = .vertical
        mainStack.alignment = .leading
        mainStack.spacing = DesignTokens.Spacing.md
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(mainStack)

        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: view.topAnchor, constant: DesignTokens.Spacing.lg),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DesignTokens.Spacing.lg),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DesignTokens.Spacing.lg),
            mainStack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -DesignTokens.Spacing.lg),
            inputRow.widthAnchor.constraint(equalTo: mainStack.widthAnchor),
            scrollView.widthAnchor.constraint(equalTo: mainStack.widthAnchor)
        ])
    }

    private func configureActions() {
        addButton.target = self
        addButton.action = #selector(handleAddItem)

        filterControl.target = self
        filterControl.action = #selector(handleFilterChanged)
    }

    private func observeStore() {
        withObservationTracking {
            renderState()
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                self?.observeStore()
            }
        }
    }

    private func renderState() {
        if let errorMessage = store.errorMessage {
            errorBanner.stringValue = errorMessage
            errorBanner.isHidden = false
        } else {
            errorBanner.isHidden = true
        }

        if let filterIndex = ExampleFilter.allCases.firstIndex(of: store.filter) {
            filterControl.selectedSegment = filterIndex
        }

        for arrangedSubview in listStackView.arrangedSubviews {
            listStackView.removeArrangedSubview(arrangedSubview)
            arrangedSubview.removeFromSuperview()
        }

        let items = store.filteredItems
        if items.isEmpty {
            let emptyLabel = NSTextField(labelWithString: "No items match the current filter.")
            emptyLabel.font = DesignTokens.Typography.body
            emptyLabel.textColor = DesignTokens.Colors.secondaryText
            listStackView.addArrangedSubview(emptyLabel)
            return
        }

        for item in items {
            let row = makeRowView(for: item)
            listStackView.addArrangedSubview(row)
            row.widthAnchor.constraint(equalTo: listStackView.widthAnchor).isActive = true
        }
    }

    private func makeRowView(for item: ExampleItem) -> NSView {
        let checkbox = NSButton(
            checkboxWithTitle: item.title,
            target: self,
            action: #selector(handleToggleItem(_:))
        )
        checkbox.state = item.isCompleted ? .on : .off
        checkbox.font = DesignTokens.Typography.body
        checkbox.identifier = NSUserInterfaceItemIdentifier(item.id.uuidString)

        let deleteButton = NSButton(
            title: "Delete",
            target: self,
            action: #selector(handleDeleteItem(_:))
        )
        deleteButton.bezelStyle = .inline
        deleteButton.identifier = NSUserInterfaceItemIdentifier(item.id.uuidString)

        let rowStack = NSStackView(views: [checkbox, NSView(), deleteButton])
        rowStack.orientation = .horizontal
        rowStack.alignment = .centerY
        rowStack.spacing = DesignTokens.Spacing.sm
        rowStack.edgeInsets = NSEdgeInsets(
            top: DesignTokens.Spacing.sm,
            left: DesignTokens.Spacing.md,
            bottom: DesignTokens.Spacing.sm,
            right: DesignTokens.Spacing.md
        )
        rowStack.wantsLayer = true
        rowStack.layer?.backgroundColor = DesignTokens.Colors.surface.cgColor
        rowStack.layer?.cornerRadius = DesignTokens.Radius.sm
        rowStack.layer?.borderWidth = 1
        rowStack.layer?.borderColor = DesignTokens.Colors.border.cgColor
        return rowStack
    }

    @objc private func handleAddItem() {
        let title = inputField.stringValue
        inputField.stringValue = ""
        Task { [weak self] in
            await self?.store.addItem(title: title)
        }
    }

    @objc private func handleFilterChanged() {
        let index = filterControl.selectedSegment
        guard ExampleFilter.allCases.indices.contains(index) else {
            return
        }
        store.filter = ExampleFilter.allCases[index]
    }

    @objc private func handleToggleItem(_ sender: NSButton) {
        guard let rawID = sender.identifier?.rawValue,
              let id = UUID(uuidString: rawID)
        else {
            return
        }
        Task { [weak self] in
            await self?.store.toggleItem(id: id)
        }
    }

    @objc private func handleDeleteItem(_ sender: NSButton) {
        guard let rawID = sender.identifier?.rawValue,
              let id = UUID(uuidString: rawID)
        else {
            return
        }
        Task { [weak self] in
            await self?.store.deleteItem(id: id)
        }
    }
}
