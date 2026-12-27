# 平台兼容性（PLATFORM_COMPATIBILITY）

## 已验证

- **Windows x64（L1 运行 + L2 编译）**：Lazarus + FPC 3.2.2 编译通过；CLI、MCP、LCL 桌面工作台均在本机桌面会话真实运行并完成截图。
- 构建工具链：PascalMake `pmmake.pas` 生成 `.lpi` 并调用 Lazarus 构建三个工程。
- 架构依赖：Windows GDI（`CreateFontIndirectW`、`TextOutW`、位图 DIB、字体枚举 `EnumFontFamiliesExW`、`CreateCompatibleDC`）与 LCL Win32 后端。

## 未验证 / 不支持

- **Linux / macOS**：未验证。字体构建核心直接调用 Windows GDI API，LCL 工作台使用 Win32 字体枚举，当前版本不提供跨平台实现。
- **Windows 32 位**：未验证。
- **无桌面会话的 Windows 服务/容器**：字体枚举与 GDI 栅格化可能无法取得字体或设备上下文，未验证。

## 运行边界

- `.zFont` 字符表为 16 位 UTF-16 索引：只支持 BMP 范围字符，补充平面 Emoji（U+1F000+）无法写入。
- 批量构建逐个调用 GDI，不使用多线程并发 GDI DC。
- 生成的 `.zFont` 由 Z 光栅引擎 `TFontRaster` 读取，不依赖 .NET、Node 或外部字体运行时。
- 依赖闭包在 `dep/` 内随仓提供；构建与运行不需要作者本机路径或内部共享盘。