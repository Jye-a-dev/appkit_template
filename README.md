# AppKitTemplate

## 1. Tổng quan

`AppKitTemplate` là template ứng dụng macOS Desktop chuẩn production, xây dựng bằng **Swift 6 (Strict Concurrency)** và **Programmatic AppKit** thuần. Dự án áp dụng kiến trúc Feature-Based Hybrid, hỗ trợ `Observation` framework (`@Observable` + `withObservationTracking`), đóng gói `.app`/`.dmg`, cùng hệ thống kiểm soát chất lượng tự động.

## 2. Tech Stack

- **Ngôn ngữ & Concurrency:** Swift 6.0, Strict Concurrency (`@MainActor`, `Sendable`)
- **UI Framework:** Programmatic AppKit (`NSApplication`, `NSWindowController`, `NSSplitViewController`, `NSStackView`, `NSLayoutConstraint.activate`), `Observation`
- **Build & Project:** Swift Package Manager (`Package.swift`), XcodeGen (`project.yml`), Hardened Runtime & App Sandbox
- **Networking & Config:** `Network.framework` (`NWListener` cho `DevHealthServer`), `AppEnv` fail-fast `.env`
- **Quality Gates:** SwiftLint (`--strict`), `swift-format`, Prettier, Husky, lint-staged, Commitlint

## 3. Cấu trúc thư mục

```text
appkit_template/
├── Package.swift
├── project.yml
├── Resources/
│   ├── AppKitTemplate.entitlements
│   └── Info.plist
├── Sources/AppKitTemplate/
│   ├── main.swift
│   ├── App/AppDelegate.swift
│   ├── Config/AppEnv.swift
│   ├── Controllers/
│   │   ├── MainWindowController.swift
│   │   ├── MainSplitViewController.swift
│   │   └── SidebarViewController.swift
│   ├── Features/Example/
│   │   ├── API/ExampleAPIClient.swift
│   │   ├── Schemas/ExampleSchema.swift
│   │   ├── Services/ExampleStore.swift
│   │   ├── Types/ExampleTypes.swift
│   │   └── Views/ExampleWorkspaceViewController.swift
│   ├── Lib/DevHealthServer.swift
│   └── Theme/DesignTokens.swift
├── Tests/AppKitTemplateTests/
│   └── ExampleFeatureTests.swift
└── scripts/package.sh
```

## 4. Cài đặt & Khởi chạy

```bash
# Cài đặt devDependencies và kích hoạt Git hooks
npm install

# Kiểm tra biến môi trường (.env đã cấu hình sẵn PORT=7000)
cp .env.example .env

# Chạy ứng dụng trên macOS
npm run dev

# Kiểm tra health endpoint khi app đang chạy ở chế độ development
curl http://localhost:7000/health
```

## 5. Kiểm thử & Quality Gates

```bash
# Kiểm tra SwiftLint (--strict) và Prettier
npm run lint

# Format các file cấu hình và Markdown
npm run format

# Kiểm tra biên dịch Swift 6 (yêu cầu macOS)
npm run type-check

# Build release & đóng gói .app / .dmg (yêu cầu macOS)
npm run build
npm run package
```

## 6. Đóng góp & Quy ước Git

- Nhánh mặc định là `main`.
- Mọi commit phải tuân thủ **Conventional Commits** (`feat:`, `fix:`, `chore:`, `docs:`, `refactor:`, `test:`) được kiểm tra tự động qua `commitlint` trong `.husky/commit-msg`.
- Hook `.husky/pre-commit` tự động chạy `lint-staged` và kiểm tra lint trước khi commit.
