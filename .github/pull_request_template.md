## Mô tả thay đổi

- Mô tả ngắn gọn mục tiêu và phạm vi của Pull Request.

## Checklist kiểm tra

- [ ] Code tuân thủ Swift 6 Strict Concurrency (`@MainActor`, `Sendable`) và Programmatic AppKit thuần.
- [ ] Không sử dụng `.xib`/`.storyboard`, force unwrap (`!`), `as!`, hoặc `try!`.
- [ ] Đã chạy `npm run lint` (`swiftlint lint --strict` + `prettier --check .`) không có lỗi.
- [ ] Đã chạy `swift test` trên macOS (hoặc ghi chú rõ nếu phát triển trên môi trường khác).
- [ ] Commit message tuân thủ Conventional Commits.
