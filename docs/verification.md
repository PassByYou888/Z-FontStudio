# Z-FontStudio 验证记录（verification）

验证日期：2026-12-29（v1.2.0 字符集模式扩展；v1.1.0 后台构建记录保留于下文）。环境：Windows 10/11 x64 桌面会话，Lazarus + FPC 3.2.2，PascalMake。以下均为真实运行结果，不含推测。

## 0. v1.2.0 字符集选项与 Emoji 开关验证

- 构建：`pmmake pmmake.pms --build` → `projects=3 dproj=0 lpi=3 failed=0 warnings=0`、`builds=3 buildfailed=0`。
- 版本：`capabilities --json` 返回 `version=1.2.0`、`engine_version=1.2.0`，features 新增 `charset_chinese_simplified_traditional`、`charset_english`、`charset_all_bmp`、`emoji_toggle`。
- `selfcheck --json`：`PASS`，95 字形探针，`font_info=Tahoma (AA) (Sharp)`。
- `plan` 请求字符数（Microsoft YaHei UI）：
  - `--charset=chinese --emoji=1`：22614，目标 `Microsoft_YaHei_UI_36(CORE).zFont`
  - `--charset=chinese --emoji=0`：21441，目标 `Microsoft_YaHei_UI_36(CORE-NoEmoji).zFont`
  - `--charset=english`：95，目标 `Microsoft_YaHei_UI_36(ASCII).zFont`
  - `--charset=english --emoji=1`：1272，目标 `Microsoft_YaHei_UI_36(ASCII+Emoji).zFont`
  - `--charset=all --emoji=1`：63421，目标 `Microsoft_YaHei_UI_36(FULL).zFont`
  - `--charset=all --emoji=0`：62244，目标 `Microsoft_YaHei_UI_36(FULL-NoEmoji).zFont`
- 实测 CLI 构建（输出至临时测试目录，不随仓库分发）：
  - `Microsoft_YaHei_UI_28(ASCII).zFont`：95 字形，12,908 字节，147 ms。
  - `Microsoft_YaHei_UI_28(CORE-NoEmoji).zFont`：21441 请求字形 / 21357 有效字形，6,338,151 字节，图集 6625×9416，66.4 s。
  - `Microsoft_YaHei_UI_6(FULL).zFont`：63421 请求字形 / 51249 有效字形，2,034,693 字节，图集 3597×4548，80.8 s。
- 桌面 UI 真机自动化（`zfontstudio.exe --demo --page=workbench`，复制至独立临时运行目录）：
  - 字符集下拉从中文简繁切到纯英文：徽标 `ENGLISH`，Emoji 开关自动关闭，预览切换为纯英文样例；点击「构建 .zFont」后台子进程生成 `Microsoft_YaHei_UI_28(ASCII).zFont`（95 字形，12.6 KB），日志 `ENGLISH · Emoji=False`，徽标 `BUILT`。
  - 切回中文简繁：徽标 `CHINESE`，Emoji 保持独立未勾选，摘要「中文简繁 · 简繁汉字/英文/符号 · 无 Emoji」，预览隐藏符号行。
  - 点击「包含 Emoji（BMP 符号区）」：开关打开，摘要变为「含 Emoji」，预览恢复符号行。
  - 截图均为 1320×840 单一工具窗口客户区：`workbench-english-built.png`、`workbench-chinese-noemoji.png`、`workbench-chinese-emoji.png`；另重拍 `workbench-light.png`、`workbench-dark.png`、`workbench-build-running.png`、`workbench-build-done.png`、`presets-light.png`、`presets-dark.png`。
- 已知口径：`.zFont` 16 位字符表只能索引 BMP，Emoji 以 BMP 符号区为准；中文简繁采用 U+4E00..U+9FFF 统一表意文字区（覆盖简体与繁体常用字），全部字体模式包含中文扩展 A、日文假名、梵文天城文、韩文谚文等全部有效 BMP 文字标量。

## v1.1.0 记录（2026-12-28）

## 1. 构建验证

命令：`pmmake pmmake.pms --build`（仓库根目录）

结果：`projects=3 dproj=0 lpi=3 failed=0 warnings=0`，`builds=3 buildfailed=0`。三个工程：

- `ZFontStudioCli` → `demos/lazarus/Binary/zfontstudio-cli.exe`
- `ZFontStudioMcp` → `demos/lazarus/Binary/zfontstudio-mcp.exe`
- `ZFontStudioUI` → `demos/lazarus/Binary/zfontstudio.exe`

## 2. CLI 验证

- `zfontstudio-cli capabilities --json`：返回 `ok=true`、`version=1.1.0`、`engine_version=1.1.1`、`platform=Windows x64 GDI`，features 含 `font_build`、`batch_build`、`font_scan`、`zfont_inspect`、`zfont_preview_render`、`presets`、`mcp`、`cli`、`lcl_ui`。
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
- **v1.1.0 后台构建真机验证**（`zfontstudio.exe --demo --page=workbench --theme=light` + 自动化点击/截客户区）：
  - 单字体构建（Microsoft YaHei UI，CORE 28 pt）：构建中 UI 可响应、窗口可移动（`window_moved=True offset=25,18`），`zfontstudio-cli.exe` 子进程数 1；约 66.6 s 后生成 `Microsoft_YaHei_UI_28(CORE).zFont`（21864 字形，6303.9 KB），徽标 `BUILT`，子进程归零。
  - 批量构建（Microsoft New Tai Lue + Microsoft PhagsPa，CORE 28 pt）：同时出现 2 个独立 `zfontstudio-cli.exe` 子进程，最终生成 2 个 `.zFont`（21714 字形 6674.8 KB / 21670 字形 6635.8 KB），日志逐项显示 `[1/2]`、`[2/2]` 与「批量完成：成功 2 / 2」。
  - 取消构建：点击「取消构建」后活动子进程被终止（`after_cancel_cli_children=0`），徽标 `CANCELLED`，日志「构建已取消：完成 0 / 1（成功 0，失败 0）」，未产生残留 `.zFont`。
  - 构建期间窗口保持可拖动，进度条与日志正常刷新；禁用状态只影响构建相关控件。

## 4. MCP 验证

- `zfontstudio-mcp.exe` 通过 Python 驱动的 stdio 会话验证：`initialize`、`tools/list`（11 个工具）、`tools/call`（`fontstudio_capabilities`、`fontstudio_list_fonts`、`fontstudio_list_presets`、`fontstudio_plan_build`、`fontstudio_build_font`、`fontstudio_build_batch`、`fontstudio_inspect_font`、`fontstudio_scan_library`、`fontstudio_render_preview`、`fontstudio_selfcheck`、`fontstudio_save_preset`）均返回正常 JSON-RPC 结果。

## 5. 已知边界

- 仅支持 Windows x64 GDI；Linux/macOS 未验证（见 `PLATFORM_COMPATIBILITY.md`）。
- 工作台批量构建通过后台线程派发独立 CLI 子进程并行执行（最多 3 个），不在同一进程的多线程中并发使用 GDI DC；CLI/MCP 的 `batch` 仍是单进程顺序构建。
- 补充平面 Emoji 无法写入 `.zFont` 16 位字符表。
- 旧版 `Z-FontBuilder` 仓库与本仓库相互独立；本仓库不依赖外部 Delphi 或 FMX。