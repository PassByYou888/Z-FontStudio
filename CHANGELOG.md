# 更新记录（CHANGELOG）

## v1.1.0 — 2026-12-28

工作台构建体验升级：后台线程调度 + 每字体独立子进程并行构建，主界面不再卡死。

### 新增

- `Z.FontStudio.AsyncBuild.pas`：新增 `TFSBuildWorker` 后台工作线程，内置线程安全事件队列，UI 通过 `TTimer` 定时 `DrainEvents` 消费进度事件。
- Windows 下由后台线程用 `CreateProcessW` + `CREATE_NO_WINDOW` 为每个字体启动独立的 `zfontstudio-cli.exe build ... --json --overwrite` 子进程；每个子进程独占自己的 GDI DC，构建完成即退出，最多同时并行 3 个（`MaxParallel=3`）。
- 子进程 stdout/stderr 重定向到临时 JSON 文件，退出后读回消息并 `InspectAsset` 校验目标 `.zFont`，汇总字形数、图集尺寸、体积与耗时。
- 工作台新增「取消构建」按钮、进度条与轮询定时器（120 ms）；构建中禁用构建/批量/自检/扫描/设置/输出目录/字号/预设/字符集/效果开关，但窗口可自由拖动，日志实时滚动，状态徽标显示 `RUNNING` / `BUILT` / `CANCELLED`。
- 取消构建会 `TerminateProcess` 终止活动子进程、清理临时文件并输出「构建已取消：完成 X / Y（成功 A，失败 B）」。

### 变更

- 版本号提升到 `1.1.0`；工作台「构建 .zFont」与「构建所选」改为异步任务，不再同步阻塞 UI 线程，也不再调用 `Application.ProcessMessages`。
- `UiKit` 新增 `ikStop` 图标用于取消按钮；「运行端到端自检」按钮改窄为 218 px 并简写文案避免截断。
- 新增 Windows 应用清单资源 `zfontstudio.manifest/.rc/.res`（PerMonitorV2 DPI 感知 + Common Controls v6 + `1.1.0.0` 程序集版本），由 `windres` 编译并由 `{$R *.res}` 链接。

### 验证

- `pmmake pmmake.pms --build` 三工程 Release 构建通过（`failed=0 warnings=0`）。
- 真实 GUI 自动化测试：单字体异步构建（UI 响应、窗口可移动、进度/日志/RUNNING/BUILT 正常）；双字体批量构建（同时出现 2 个独立 `zfontstudio-cli.exe` 子进程，最终生成 2 个 `.zFont`）；取消构建（活动子进程被终止，状态 `CANCELLED`）。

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