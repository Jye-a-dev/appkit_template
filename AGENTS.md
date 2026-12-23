# Hướng dẫn Agent — AppKitTemplate (macOS Desktop)

## Kiến trúc & Ngôn ngữ

- Dự án sử dụng **Swift 6** với chế độ **Strict Concurrency** (`@MainActor` cho mọi thành phần UI).
- Giao diện viết bằng **Programmatic AppKit** thuần (`NSApplication`, `NSWindowController`, `NSSplitViewController`, `NSViewController`, `NSStackView`, `NSLayoutConstraint.activate`).
- Tuyệt đối **không** dùng `.xib`, `.storyboard`, Objective-C legacy API, force unwrap (`!`), `as!`, hoặc `try!`.
- Sử dụng `Observation` (`@Observable` + `withObservationTracking`) để đồng bộ trạng thái giữa Store và View.
- Mọi cập nhật UI phải thực thi trên `@MainActor`, không block main thread bằng tác vụ mạng hoặc I/O đồng bộ.

## Cấu trúc thư mục

- `Sources/AppKitTemplate/App/`: `AppDelegate.swift` mỏng, chỉ điều phối khởi tạo môi trường, `DevHealthServer` và cửa sổ chính.
- `Sources/AppKitTemplate/Config/`: `AppEnv.swift` đọc và validate `.env` theo cơ chế fail-fast (`PORT=7000`).
- `Sources/AppKitTemplate/Lib/`: `DevHealthServer.swift` chạy nền qua `NWListener` cung cấp `GET /health` ở môi trường dev.
- `Sources/AppKitTemplate/Theme/`: `DesignTokens.swift` định nghĩa màu động Light/Dark (`NSColor`), font và khoảng cách.
- `Sources/AppKitTemplate/Controllers/`: Các controller điều hướng cấp cao (`MainWindowController`, `MainSplitViewController`, `SidebarViewController`).
- `Sources/AppKitTemplate/Features/Example/`: Tổ chức theo Feature-Based Hybrid (`API/`, `Schemas/`, `Services/`, `Types/`, `Views/`).
- `Tests/AppKitTemplateTests/`: Unit tests dùng `Testing` framework cho schema, store và cấu hình môi trường.
- `Resources/`: Chứa `Info.plist` và `AppKitTemplate.entitlements` (App Sandbox, Hardened Runtime).
- `scripts/package.sh`: Script đóng gói `.app` và `.dmg` trên macOS.

## Quy tắc chất lượng & Môi trường

- Luôn giữ nguyên `.env` và `.env.example` với `PORT=7000`, `APP_ENV=development`, `APP_URL=http://localhost:7000`.
- Không tạo thêm file `.md`, file tạm hoặc file log ngoài 4 file chuẩn (`README.md`, `AGENTS.md`, `CLAUDE.md`, `.github/pull_request_template.md`).
- Mọi thay đổi code phải vượt qua `swiftlint lint --strict` và `prettier --check .` (qua `npm run lint`).
- Đóng gói phát hành `.app` và `.dmg` qua `scripts/package.sh` kèm `AppKitTemplate.entitlements` (App Sandbox, Hardened Runtime).
- Commit phải tuân thủ Conventional Commits (`feat:`, `fix:`, `chore:`, `docs:`, `refactor:`, `test:`).
- Trên môi trường không phải macOS, không giả lập kết quả `swift build`; ghi nhận rõ trạng thái skipped cho các bước cần AppKit/Network.framework.
