# Z-FontStudio 界面设计（UI_DESIGN）

## 1. 窗体与尺寸

- 主窗体：`TZFontStudioForm`（`src/Z.FontStudio.Form.pas` + `src/Z.FontStudio.Form.lfm`，成对存在，纯 LCL 控件全部在设计文件中声明）。
- 默认窗口：1320×840 客户区；左侧固定导航栏 + 顶部标题区 + 主内容卡片 + 底部状态栏。
- 设计系统：`Z.FontStudio.Theme` 提供浅色/深色两套语义色 token（背景、卡片、边框、主文字、次文字、强调紫、成功绿），`Z.FontStudio.UiKit` 提供统一的按钮、卡片、标签、开关等样式绘制。

## 2. 信息架构与点击路径

- **工作台**：字体列表、搜索框、字号、字符集下拉（中文简繁 / 纯英文 / 全部字体 / GBK / 快速示例）、独立「包含 Emoji（BMP 符号区）」开关、AA/锐利美化/BOLD/Italic、输出目录、构建按钮、「构建所选(N)」批量按钮、「运行端到端自检」与「取消构建」按钮、进度条、实时预览、日志区。点击路径：左侧「工作台」→ 顶部搜索或滚动选择系统字体（可勾选多个）→ 调整字号、字符集、Emoji 与效果开关（实时预览按模式切换样例）→ 点击「构建 .zFont」构建当前字体，或点击「构建所选(N)」并行构建全部勾选字体 → 日志区与进度条实时显示进展；构建中可点击「取消构建」。
- **构建中状态**：禁用构建/批量/自检/扫描/设置/输出目录/字号/预设/字符集/效果开关（不弹阻塞框、不改变窗口可拖动性）；显示进度条与取消按钮，徽标 `RUNNING`，日志按 `[1/N] 子进程启动...` / `[1/N] ... 已生成` 输出；完成后徽标 `BUILT` 并刷新资产库，取消后徽标 `CANCELLED` 并汇总完成/成功/失败数。
- **资产库**：目录输入、扫描按钮、资产计数、文件列表、真实渲染预览、元数据、重新渲染、复制路径。点击路径：左侧「资产库」→ 点击「扫描」→ 左侧选择 `.zFont` → 右侧显示 `TFontRaster` 真实预览与字号/字形/图集/体积；可点「重新渲染预览」。
- **预设**：9 个内置预设（`core-sharp-36`、`core-sharp-28`、`core-bold-48`、`core-italic-32`、`english-sharp-28`、`all-sharp-28`、`core-noemoji-32`、`sample-ascii-28`、`classic-gbk-32`）+ 用户预设、参数详情、应用/保存按钮。点击路径：左侧「预设」→ 选择预设 → 点击「应用预设」跳转工作台并套用参数；可在工作台保存当前参数为预设。
- **设置**：深色主题开关、默认输出目录、保存设置、MCP 配置 JSON、复制 MCP 配置、复制 CLI 示例、端到端自检按钮与日志。点击路径：左侧「设置」→ 切换主题或修改输出目录 → 点击「保存设置」→ 点击「复制 MCP 配置」或「运行端到端自检」。

## 3. 状态与反馈

- **空态**：资产库无 `.zFont` 时显示提示；字体列表无匹配时列表为空但状态栏仍显示总数。
- **加载**：工作台构建在 `TFSBuildWorker` 后台线程 + 独立 CLI 子进程中异步执行，主线程只由 `tmrBuildPoll`（120 ms）轮询事件并刷新进度/日志，不阻塞 UI；扫描与自检仍在 UI 线程同步执行。
- **取消**：`btnCancelBuild`（`ikStop` 图标，仅在构建中可见）调用 `RequestCancel`，工作线程终止活动子进程、清理临时文件并回传 `bekDone(Canceled=True)`。
- **错误**：扫描、字体枚举、预览渲染均包异常保护，错误写入状态栏/日志区，不弹出阻塞对话框。
- **成功**：状态栏显示「就绪 · 输出目录: … · 字体 N · 预设 M · 资产 K」；构建完成后日志给出文件名与字节数。
- **键盘/焦点**：Tab 顺序与焦点走 LCL 默认机制，所有按钮有明确文本标签。

## 4. 主题与字号

- 浅色主题：浅灰背景、白色卡片、深灰正文、紫色强调；深色主题：深蓝背景、深色卡片、浅色正文、紫/青强调。
- 标题字号高于正文，正文与状态栏使用清晰可读的 LCL 字体；截图验证无文字截断或重叠（资产预览底部 `FontInfo` 单行绘制）。
- 顶部右侧有主题切换按钮与状态胶囊（`FPC 3.2.2 · LCL`）。

## 5. 截图清单（均为单一工具窗口客户区，1320×840）

- `assets/screenshots/workbench-light.png` / `workbench-dark.png`
- `assets/screenshots/workbench-english-built.png`（纯英文构建成功：95 字形，Emoji 关闭）
- `assets/screenshots/workbench-chinese-noemoji.png` / `workbench-chinese-emoji.png`（中文简繁 + 独立 Emoji 开关）
- `assets/screenshots/workbench-build-running.png`（后台构建中：`RUNNING` 徽标、进度条、取消按钮、滚动日志）
- `assets/screenshots/workbench-build-done.png`（构建完成：`BUILT` 徽标与生成结果日志）
- `assets/screenshots/assets-light.png` / `assets-dark.png`
- `assets/screenshots/presets-light.png` / `presets-dark.png`
- `assets/screenshots/settings-light.png` / `settings-dark.png`

## 6. 启动参数与演示模式

- `--page=workbench|assets|presets|settings`：启动后直接进入指定页。
- `--theme=light|dark`：启动主题。
- `--demo`：只读演示模式，输出目录使用相对 `fonts`，配置显示使用 `<Z-FontStudio>` 占位，避免暴露本机路径。