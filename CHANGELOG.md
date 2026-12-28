# 更新记录（CHANGELOG）

## v1.2.0 — 2026-12-29

字符集选项扩展：新增「纯英文」「中文简繁」「全部字体」三种明确模式，并把「包含 Emoji」拆成独立开关。

### 新增

- 字符集模式：
  - `chinese`（兼容旧别名 `core`）：中文简体 + 繁体（CJK 统一表意文字 U+4E00..U+9FFF）+ 中文标点/全角符号 + 95 个英文可打印 ASCII + 英文标点。
  - `english`（兼容旧别名 `ascii`）：仅 95 个英文可打印 ASCII，体积最小。
  - `all`（兼容旧别名 `full`）：全部有效 BMP 文字标量（中文、英文、日文假名、梵文/天城文、韩文谚文、希腊、西里尔等），覆盖旧「全部构建」范围并剔除控制字符/代理项/非字符。
  - `gbk`：保留旧 GBK 兼容模式；`sample`：ASCII 95 冒烟探针。
- 独立 `CharsetEmoji` / `--emoji=0/1` 开关（工作台「包含 Emoji（BMP 符号区）」）：可与任意模式组合；中文/All 默认开启，纯英文/GBK/示例默认关闭，用户可手动勾选；关闭时从 All 模式中过滤 BMP Emoji/符号区。
- 工作台字符集下拉、实时预览样例与状态摘要随模式联动：纯英文只显示英文样例，中文无 Emoji 不再显示符号行，All 显示日文/韩文/天城文样例。
- 内置预设扩充到 9 套：新增 `english-sharp-28`（纯英文）、`all-sharp-28`（全部字体）、`core-noemoji-32`（中文简繁无 Emoji）；保留 `classic-gbk-32`。
- CLI / MCP 同步支持 `--charset=chinese|english|all|gbk|sample` 与 `--emoji=0/1`；MCP 工具参数新增 `emoji`，JSON 输出新增 `emoji` 字段。

### 变更

- 版本号提升到 `Z-FontStudio 1.2.0` / 引擎 `Z-FontBuilder 1.2.0`；Windows 清单版本 `1.2.0.0`。
- 文件名区分 Emoji 开关且保持旧默认兼容：`Font_36(CORE).zFont`（中文简繁含 Emoji）、`Font_36(CORE-NoEmoji).zFont`、`Font_28(ASCII).zFont`（纯英文）、`Font_28(ASCII+Emoji).zFont`、`Font_28(FULL).zFont` / `Font_28(FULL-NoEmoji).zFont`。
- 后台构建子进程命令行显式传递 `--charset` 与 `--emoji`，确保工作台界面选择与子进程构建参数完全一致。

### 验证

- `pmmake pmmake.pms --build` 三工程通过（`failed=0 warnings=0`）。
- `selfcheck` PASS（95 字形探针）；`plan` 验证：中文简繁+Emoji 22614 / 中文简繁无 Emoji 21441 / 纯英文 95 / 纯英文+Emoji 1272 / 全部字体 63421 / 全部字体无 Emoji 62244 个请求字符。
- 实测构建：`Microsoft_YaHei_UI_28(ASCII).zFont`（95 字形，12.6 KB）、`Microsoft_YaHei_UI_28(CORE-NoEmoji).zFont`（21441 请求字形 / 21357 有效字形，6.34 MB）、`Microsoft_YaHei_UI_6(FULL).zFont`（63421 请求字形 / 51249 有效字形，2.03 MB）。
- GUI 自动化：下拉切换到纯英文自动关闭 Emoji 并成功构建；切回中文后独立勾选/取消 Emoji，徽标、摘要与实时预览同步变化。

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