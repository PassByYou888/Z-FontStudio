# Z-FontStudio 验证记录（verification）

验证日期：2026-12-27。环境：Windows 10/11 x64 桌面会话，Lazarus + FPC 3.2.2，PascalMake。以下均为真实运行结果，不含推测。

## 1. 构建验证

命令：`pmmake pmmake.pms --build`（仓库根目录）

结果：`projects=3 dproj=0 lpi=3 failed=0 warnings=0`，`builds=3 buildfailed=0`。三个工程：

- `ZFontStudioCli` → `demos/lazarus/Binary/zfontstudio-cli.exe`
- `ZFontStudioMcp` → `demos/lazarus/Binary/zfontstudio-mcp.exe`
- `ZFontStudioUI` → `demos/lazarus/Binary/zfontstudio.exe`

## 2. CLI 验证

- `zfontstudio-cli capabilities --json`：返回 `ok=true`、`version=1.0.0`、`engine_version=1.1.1`、`platform=Windows x64 GDI`，features 含 `font_build`、`batch_build`、`font_scan`、`zfont_inspect`、`zfont_preview_render`、`presets`、`mcp`、`cli`、`lcl_ui`。
- `zfontstudio-cli selfcheck --json`：返回 `selfcheck=PASS`，`build_ok=true`、`inspect_ok=true`、`preview_ok=true`，95 字形，`font_info=Tahoma (AA) (Sharp)`。
- `zfontstudio-cli scan fonts --json`：扫描到 2 个真实 `.zFont`：
  - `Microsoft_YaHei_UI_28(CORE).zFont`：`Microsoft YaHei UI (AA) (Sharp)`，28 pt，21864 字形，图集 6805×9480，6,455,161 字节。
  - `Tahoma_28(ASCII).zFont`：`Tahoma (AA) (Sharp)`，28 pt，95 字形，图集 330×648，12,422 字节。
- `zfontstudio-cli fonts --limit=30`：系统字体列表正常返回 204 个家族（与 UI 状态栏一致）。

## 3. 桌面 UI 验证

- 修正前定位并修复：LCL GUI 进程内 locale 敏感排序（`TStringList.Sorted:=True` / `Sort` / `AnsiCompareText`）抛出 `EOSError: System error, (OS Code 6): 句柄无效。`；已改用 `Sorted:=False` + `CustomSort` 的 `CompareText`，目录枚举改用 Win32 `FindFirstFileW/FindNextFileW`。
- `.zFont` 检视改为轻量头部解析，不再为每个资产创建完整 64 MB 图集，资产页扫描稳定。
- 工作台：显示 204 个系统字体、默认 `Microsoft YaHei UI`，状态栏「字体 204 · 预设 6 · 资产 2」，日志无错误。
- 资产库：显示 2 个资产；选中 `Microsoft_YaHei_UI_28(CORE).zFont` 真实渲染预览（中文、符号、Emoji、英文五行）正常，元数据 21864 字形 / 28 pt / 6805×9480 / 6303.9 KB。
- 预设页：6 套内置预设与 JSON 详情正常。
- 设置页：主题开关、输出目录、MCP 配置 JSON（11 工具）、CLI 示例、端到端自检区布局正常。
- 浅色/深色主题均正常；8 张截图均为 1320×840 单一窗口客户区，已目视检查无文字重叠、无桌面/任务栏/豆包信息。
- 修复预览图底部 `FontInfo` 重叠：`Service.RenderPreview` 改为单行拼接绘制，并统一输出绝对路径。

## 4. MCP 验证

- `zfontstudio-mcp.exe` 通过 Python 驱动的 stdio 会话验证：`initialize`、`tools/list`（11 个工具）、`tools/call`（`fontstudio_capabilities`、`fontstudio_list_fonts`、`fontstudio_list_presets`、`fontstudio_plan_build`、`fontstudio_build_font`、`fontstudio_build_batch`、`fontstudio_inspect_font`、`fontstudio_scan_library`、`fontstudio_render_preview`、`fontstudio_selfcheck`、`fontstudio_save_preset`）均返回正常 JSON-RPC 结果。

## 5. 已知边界

- 仅支持 Windows x64 GDI；Linux/macOS 未验证（见 `PLATFORM_COMPATIBILITY.md`）。
- 批量构建为顺序调用 GDI，不在多线程中并发使用 GDI DC。
- 补充平面 Emoji 无法写入 `.zFont` 16 位字符表。
- 旧版 `Z-FontBuilder` 仓库与本仓库相互独立；本仓库不依赖外部 Delphi 或 FMX。