# 更新记录（CHANGELOG）

## v1.0.0 — 2026-12-27

首个独立开源版本。

### 新增

- 独立开源仓库 `Z-FontStudio`：纯 FPC 3.2.2 + Lazarus/LCL，无任何 Delphi/FMX 成分。
- 内置完整字体构建引擎（`Z.FontBuilder.Types/Charset/GDI/Core/JSON`）与 `dep/` 运行时闭包。
- 统一服务层 `Z.FontStudio.Service`：字体枚举、构建计划、单字体构建、批量构建、`.zFont` 轻量检视、目录扫描、`TFontRaster` 真实预览、预设管理、配置读写、端到端自检。
- 命令行 `zfontstudio-cli.exe`：`fonts`、`presets`、`plan`、`build`、`batch`、`inspect`、`scan`、`preview`、`preset-save`、`selfcheck`、`capabilities`，全部支持 `--json`。
- MCP stdio 服务 `zfontstudio-mcp.exe`：JSON-RPC 2.0 / 协议 `2025-06-18`，提供 11 个 `fontstudio_*` 工具与内嵌资源说明。
- 现代 LCL 工作台 `zfontstudio.exe`：工作台、资产库、预设、设置四页；浅色/深色主题；状态栏与日志区；`--demo` 演示模式。
- 6 套内置预设：`core-sharp-36`、`core-sharp-28`、`core-bold-48`、`core-italic-32`、`sample-ascii-28`、`classic-gbk-32`。
- 锐利美化默认开启：4 倍超采样 4×4 盒式平均 + smoothstep 边缘收紧，`FontInfo` 标记 ` (Sharp)`。
- 默认 CORE 字符集：中文 + 中文符号 + 英文 + 英文符号 + BMP Emoji/符号区。
- 8 张真实界面截图（4 页 × 浅/深主题）。

### 修复与稳定性

- 修复 LCL GUI 进程内 locale 排序触发的 `EOSError: System error, (OS Code 6)`：字体列表与目录扫描改用 `CustomSort` 的 `CompareText` 与 Win32 `FindFirstFileW`。
- `.zFont` 资产扫描改为轻量头部解析，避免为每个资产生成完整 64 MB 图集。
- 修复资产预览图底部 `FontInfo` 文字重叠，并统一预览输出为绝对路径。
- 预览/扫描/字体枚举加异常保护，错误写入日志而非阻塞弹窗。

### 验证

- PascalMake 三工程 Release 构建通过（`failed=0 warnings=0`）。
- CLI `selfcheck` PASS；204 个系统字体可枚举；2 个真实 `.zFont` 资产可读回并真实渲染预览。
- MCP `initialize` / `tools/list` / `tools/call` 全链路验证通过。