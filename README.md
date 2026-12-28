# Z-FontStudio

> **Z 系开源工具项目**：纯 Free Pascal（FPC 3.2.2）+ Lazarus/LCL 的 Windows 字体工作台，把系统字体构建成 Z 光栅引擎（`TFontRaster`）直接加载的 `.zFont` 字形图集。同一个仓库同时交付 **人类可用的现代桌面工作台**、**命令行 `zfontstudio-cli`** 和 **标准 MCP stdio 服务 `zfontstudio-mcp`**。

- 展示与文档：<https://zpascal.net/>
- 源码仓库：[GitHub @PassByYou888/Z-FontStudio](https://github.com/PassByYou888/Z-FontStudio) · [Gitee @passbyyou888/Z-FontStudio](https://gitee.com/passbyyou888/Z-FontStudio)
- 构建核心：[Z-FontBuilder](https://github.com/PassByYou888/Z-FontBuilder)（本仓库已内置同款引擎源码与运行时闭包）
- 中文版：README.md ｜ English: [README_en.md](README_en.md)

## 它能为你做什么

- **给 Z 光栅引擎做字体**：选择系统字体、字号、AA、锐利美化、BOLD、Italic 与字符集，一键生成 `TFontRaster` 可直接读取的 `.zFont`。
- **边缘锐利清晰**：默认开启 AA + 锐利美化，从 4 倍超采样位图做精确 4×4 盒式降采样，再过 smoothstep S 曲线收紧边缘（`FontInfo` 追加 ` (Sharp)`），避免灰边朦胧，光栅引擎线性采样后仍然清晰。
- **三种字符集模式 + 独立 Emoji 开关（默认中文简繁）**：
  - `chinese`：中文简体 + 繁体（CJK U+4E00..U+9FFF）+ 中文符号/全角 + 95 个英文可打印字符 + 英文标点；
  - `english`：纯英文 95 个可打印 ASCII，体积最小；
  - `all`：全部有效 BMP 文字（中文、英文、日文、梵文/天城文、韩文等）；
  - `包含 Emoji（BMP 符号区）` 可独立勾选，中文/All 默认开启，纯英文/GBK/示例默认关闭。
- **三种调用方式，同一套服务层**：桌面 LCL 工作台给人类，CLI 给脚本批处理，MCP 给 AI Agent；三者共用 `Z.FontStudio.Service` 与 `Z.FontBuilder.*` 核心。
- **自带全部依赖**：`dep/` 是编译所需 Z 系运行时闭包，不依赖外部包或 DLL。
- **纯 FPC / Lazarus**：只包含 `.lpr/.lpi/.pas/.lfm`，不含任何 Delphi/FMX 工程、界面或组件。
- **构建不卡界面**：桌面工作台在后台线程为每个字体派发隐藏的 `zfontstudio-cli.exe` 子进程（最多 3 个并行），实时进度条、滚动日志、取消按钮，构建期间窗口可自由拖动。

## 桌面工作台

启动 `zfontstudio.exe` 后进入四页工作台（左侧导航点击切换）：

- **工作台**：选字体、设字号与选项、构建 `.zFont`。点击路径：左侧「工作台」→ 搜索/选择系统字体 → 调整字号/字符集（中文简繁 / 纯英文 / 全部字体 / GBK / 快速示例）/「包含 Emoji」/ AA/锐利美化/BOLD/Italic → 点击「构建 .zFont」或「构建所选」（可一次勾选多个字体）。构建在后台线程中为每个字体派发独立的 `zfontstudio-cli.exe` 子进程并行执行（最多 3 个），主界面保持可拖动、可响应，实时显示进度条、状态徽标（`RUNNING` / `BUILT` / `CANCELLED`）与日志；可随时点击「取消构建」终止活动子进程。实时预览会按所选字符集切换样例（纯英文只显示英文、无 Emoji 时隐藏符号行、All 显示日/韩/梵样例）。
- **资产库**：扫描并真实渲染已有 `.zFont`。点击路径：左侧「资产库」→ 确认字体目录 → 点击「扫描」→ 在左侧列表选择 `.zFont` 查看 `TFontRaster` 真实渲染预览。
- **预设**：管理内置与用户预设。点击路径：左侧「预设」→ 选择预设 → 点击「应用预设」或查看参数详情。
- **设置**：主题、输出目录、AI 接入与自检。点击路径：左侧「设置」→ 切换深浅主题 → 修改默认输出目录并「保存设置」→ 复制 MCP 配置或运行端到端自检。

界面支持浅色/深色双主题（右上角主题按钮可即时切换），支持 `--demo` 只读演示模式和 `--page=workbench|assets|presets|settings` / `--theme=light|dark` 启动参数。

## 命令行快速开始

```powershell
# 1) 列出系统字体与内置预设
.\zfontstudio-cli.exe fonts --limit=30
.\zfontstudio-cli.exe presets --json

# 2) 预览构建计划（不写文件）
.\zfontstudio-cli.exe plan "Microsoft YaHei UI" --preset=core-sharp-28 --json

# 3) 构建中文简繁字体（默认含 BMP Emoji；加 --emoji=0 可去掉）
.\zfontstudio-cli.exe build "Microsoft YaHei UI" --preset=core-sharp-28 --out=fonts --overwrite

# 3b) 纯英文 / 全部字体
.\zfontstudio-cli.exe build "Microsoft YaHei UI" --charset=english --size=28 --out=fonts --overwrite
.\zfontstudio-cli.exe build "Microsoft YaHei UI" --charset=all --size=28 --out=fonts --overwrite

# 4) 扫描资产 / 检视 / 真实渲染预览
.\zfontstudio-cli.exe scan fonts --json
.\zfontstudio-cli.exe inspect "fonts\Microsoft_YaHei_UI_28(CORE).zFont" --json
.\zfontstudio-cli.exe preview "fonts\Microsoft_YaHei_UI_28(CORE).zFont" --out=preview.png --theme=dark

# 5) 批量构建与端到端自检
.\zfontstudio-cli.exe batch "Tahoma;Microsoft YaHei UI" --preset=sample-ascii-28 --out=fonts --overwrite
.\zfontstudio-cli.exe selfcheck --json
```

完整命令、选项与返回结构见 [docs/CLI.md](docs/CLI.md)。

> **字符集说明**
> - **中文简繁 `chinese`（默认，旧名 CORE）**：中文简体 + 繁体 U+4E00..U+9FFF + 中文标点/全角 + 可打印 ASCII 0x20..0x7E + 英文标点；是否含 BMP Emoji 由 `--emoji=0/1` 独立控制（默认开）。
> - **纯英文 `english`（旧名 ASCII）**：95 个可打印 ASCII（0x20..0x7E）；默认不含 Emoji。
> - **全部字体 `all`（旧名 FULL）**：全部有效 BMP 文字标量（中文、英文、日文假名、梵文/天城文、韩文谚文、希腊、西里尔等）；关闭 Emoji 时过滤 BMP Emoji/符号区。
> - **GBK / sample**：保留旧 GBK 兼容与 95 字符冒烟探针。
> - **Emoji 边界**：`.zFont` 字符表使用 16 位 UTF-16 索引，只能存放 BMP 符号区 Emoji（箭头、杂项技术、几何图形、杂项符号/装饰符号、补充箭头/星形等）；补充平面 Emoji（U+1F000+）当前格式无法索引。
> - **文件名**：`Font_28(CORE).zFont`（中文简繁含 Emoji）、`Font_28(CORE-NoEmoji).zFont`、`Font_28(ASCII).zFont`、`Font_28(ASCII+Emoji).zFont`、`Font_28(FULL).zFont` / `Font_28(FULL-NoEmoji).zFont`。

## MCP 接入（AI）

`zfontstudio-mcp.exe` 走 stdio JSON-RPC 2.0，协议版本 `2025-06-18`，提供 11 个工具：

- `fontstudio_capabilities`：版本、引擎版本与能力列表
- `fontstudio_list_fonts`：列出系统字体家族
- `fontstudio_list_presets`：列出内置与用户预设
- `fontstudio_save_preset`：保存用户预设
- `fontstudio_plan_build`：计算构建计划（不落盘）
- `fontstudio_build_font`：构建单个 `.zFont`
- `fontstudio_build_batch`：批量构建多个字体
- `fontstudio_inspect_font`：读取 `.zFont` 元数据
- `fontstudio_scan_library`：扫描目录中的 `.zFont` 资产
- `fontstudio_render_preview`：用 `TFontRaster` 真实渲染预览 PNG
- `fontstudio_selfcheck`：构建 + 读回 + 渲染端到端自检

MCP 客户端通用配置（Z-AgentHub 或用户自选的 LM Studio / 其他 MCP host 均可）：

```json
{
  "mcpServers": {
    "z-fontstudio": {
      "command": "zfontstudio-mcp.exe",
      "args": []
    }
  }
}
```

参数、返回结构与错误码见 [docs/MCP_API.md](docs/MCP_API.md)。

## 从源码构建

环境：Windows 10/11 x64、Lazarus + FPC 3.2.2、PascalMake（`pmmake.exe`）。在仓库根目录执行：

```powershell
pmmake pmmake.pms --build
# 或
.\scripts\build.ps1 -Pmmake <pmmake.exe 路径>
```

输出位于 `demos/lazarus/Binary/`：`zfontstudio-cli.exe`、`zfontstudio-mcp.exe`、`zfontstudio.exe`。冒烟测试：

```powershell
.\scripts\smoke_test.ps1
```

## 文档索引

- [docs/PRODUCT.md](docs/PRODUCT.md)：产品定义、目标用户、PRD-lite
- [docs/DESIGN.md](docs/DESIGN.md)：架构、构建流水线、服务层与多入口设计
- [docs/UI_DESIGN.md](docs/UI_DESIGN.md)：窗体结构、设计系统、点击路径、截图清单
- [docs/CLI.md](docs/CLI.md)：命令行全部命令与示例
- [docs/MCP_API.md](docs/MCP_API.md)：11 个 MCP 工具参数与返回
- [docs/verification.md](docs/verification.md)：构建、冒烟、MCP、渲染与跨平台验证记录
- [PLATFORM_COMPATIBILITY.md](PLATFORM_COMPATIBILITY.md)：平台兼容性与未覆盖边界
- [CHANGELOG.md](CHANGELOG.md)：版本变更记录
- [llms.txt](llms.txt)：给大模型的精简项目说明

## 许可

GPL-3.0-or-later。`dep/` 包含的第三方组件与许可全文见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) 与 [LICENSES/](LICENSES/)。

## 真实界面截图

以下截图均为 `zfontstudio.exe` 单一目标窗口客户区实拍（1320×840，无桌面/任务栏/其他窗口信息）。

**工作台 · 浅色**

![工作台浅色](assets/screenshots/workbench-light.png)

**工作台 · 深色**

![工作台深色](assets/screenshots/workbench-dark.png)

**工作台 · 字符集 = 纯英文（构建成功，95 字形）**

![工作台纯英文](assets/screenshots/workbench-english-built.png)

**工作台 · 中文简繁无 Emoji（独立开关关闭符号区）**

![工作台中文无 Emoji](assets/screenshots/workbench-chinese-noemoji.png)

**工作台 · 中文简繁 + Emoji（独立开关开启）**

![工作台中文含 Emoji](assets/screenshots/workbench-chinese-emoji.png)

**工作台 · 后台构建中（不卡界面，实时进度/日志/可取消）**

![工作台后台构建中](assets/screenshots/workbench-build-running.png)

**工作台 · 构建完成**

![工作台构建完成](assets/screenshots/workbench-build-done.png)

**资产库 · 浅色（真实 `.zFont` 渲染预览）**

![资产库浅色](assets/screenshots/assets-light.png)

**资产库 · 深色**

![资产库深色](assets/screenshots/assets-dark.png)

**预设 · 浅色**

![预设浅色](assets/screenshots/presets-light.png)

**预设 · 深色**

![预设深色](assets/screenshots/presets-dark.png)

**设置与集成 · 浅色**

![设置浅色](assets/screenshots/settings-light.png)

**设置与集成 · 深色**

![设置深色](assets/screenshots/settings-dark.png)

---

AI 协助披露：本项目在设计与实现过程中使用了 AI 辅助。