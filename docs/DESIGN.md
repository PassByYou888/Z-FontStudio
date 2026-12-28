# Z-FontStudio 系统设计（DESIGN）

## 1. 目标与边界

Z-FontStudio 把 Windows 已安装系统字体经 GDI 取字形位图，再由 Z 光栅引擎 `TFontRaster` 打包为 `.zFont`。仓库完全独立、纯 FPC/Lazarus，不包含任何 Delphi/FMX 代码；`X:` 盘旧 Delphi 母体不属于本仓库。

## 2. 目录结构

- `src/Z.FontBuilder.Types.pas`、`Charset.pas`、`GDI.pas`、`Core.pas`、`JSON.pas`：从 Z-FontBuilder 迁入的字体构建引擎（平台相关，归口本仓库）。
- `src/Z.FontStudio.Types.pas`：预设、配置、Doctor 结果、资产与预览记录类型。
- `src/Z.FontStudio.Service.pas`：面向 UI/CLI/MCP 的统一服务层（字体枚举、构建、批量、扫描、检视、渲染预览、预设读写、自检、文件枚举）。
- `src/Z.FontStudio.AsyncBuild.pas`：工作台后台构建调度器 `TFSBuildWorker`，在后台线程中为每个字体派发独立 CLI 子进程（Windows `CreateProcessW`）。
- `src/Z.FontStudio.MCP.pas`：标准 MCP stdio JSON-RPC 2.0 服务与 11 个工具。
- `src/Z.FontStudio.Theme.pas`、`UiKit.pas`、`Form.pas`、`Form.lfm`：LCL 桌面工作台，全部控件在 `.lfm` 设计文件中定义。
- `cli/zfontstudio-cli.lpr`、`mcp/zfontstudio-mcp.lpr`、`demos/lazarus/_352_ZFontStudio/zfontstudio.lpr`：三个入口工程。
- `dep/`：Z 系运行时闭包（`Z.MemoryRaster` 的 `TFontRaster`、Z.Core、Z.FastGBK、AGG/PNG/JPEG 等），构建自包含。
- `pmmake.pms`：PascalMake 三工程定义，输出到 `demos/lazarus/Binary/`。
- `assets/screenshots/`：13 张真实界面截图（4 页 × 浅/深主题 + 后台构建中/完成 + 三种字符集模式实拍）。
- `docs/`：产品、设计、UI、CLI、MCP、验证文档。

## 3. 分层架构

```mermaid
flowchart LR
  UI["zfontstudio.exe<br/>LCL 工作台"] --> SVC
  CLI["zfontstudio-cli.exe"] --> SVC
  MCP["zfontstudio-mcp.exe"] --> SVC
  SVC["Z.FontStudio.Service"] --> CORE["Z.FontBuilder.Core / Charset / GDI"]
  CORE --> RAST["dep/Z.MemoryRaster<br/>TFontRaster"]
  UI --> THEME["Theme + UiKit + Form.lfm"]
```

- UI 只做事件、状态绑定与展示，不重复实现字体逻辑。
- CLI 与 MCP 接收文本/JSON 参数，调用同一 Service 并输出 JSON。
- CLI、MCP 与 `build`/`batch` 服务本身是同步路径，批量命令按字体逐个顺序调用 GDI 构建，不在单进程多线程中并发使用 GDI DC。
- 桌面工作台的大批量构建走 `TFSBuildWorker` 后台线程：为每个字体启动一个独立的 `zfontstudio-cli.exe build ... --json --overwrite` 子进程（`CreateProcessW` + `CREATE_NO_WINDOW`），每个子进程独占自己的 GDI DC、构建一个字体后退出，最多并行 3 个。工作线程通过线程安全事件队列把 `bekItemStarted`/`bekItemDone`/`bekDone` 交给 UI 定时器消费；取消时 `TerminateProcess` 终止活动子进程并清理临时 JSON。

## 4. 构建流水线

1. **选项与字符集**：`TFontPreset` 保存字体、字号（4..512）、AA、Beautify、Bold、Italic、字符集模式与独立 Emoji 开关。模式：`chinese`（中文简繁 U+4E00..U+9FFF + 中文符号/全角 + 95 ASCII + 英文标点，旧名 CORE）、`english`（纯英文 95 ASCII，旧名 ASCII）、`all`（全部有效 BMP 文字，旧名 FULL）、`gbk`（旧兼容）、`sample`（ASCII 95 探针）。`CharsetEmoji` 独立控制是否叠加 BMP Emoji/符号区（中文/All 默认 true，纯英文/GBK/示例默认 false），关闭时 All 模式同时过滤 Emoji 区。默认中文简繁 + Emoji。
2. **GDI 栅格化**：内存 DIB + `CreateFontIndirectW` + `TextOutW`，4 倍超采样；锐利美化路径用 4×4 盒式平均 + smoothstep LUT（`FBSharpLo=0.22`、`FBSharpHi=0.78`）收紧边缘。
3. **图集打包**：`TFontRaster.Add` / `Build` 用 MD5 去重字形并排入灰度图集；字符表为 16 位 UTF-16 索引。
4. **保存 `.zFont`**：`SaveToFile` 写出 Z 二进制流；文件 stem 做了 ASCII 安全转换，原始家族名保存在 `FontInfo`。

## 5. 服务层关键约定

- 字体枚举：`CreateCompatibleDC(0)` + GDI 字体回调，结果用 `CompareText` 排序去重并过滤 `@` 竖排变体，当前环境返回 204 个家族。
- `.zFont` 轻量检视：`InspectZFontFile` 解压后直接读 16 字节头并跳过图集与 7 字节/字符的字符表，再读 `FontInfo`，不加载完整 64 MB 图集。
- 目录扫描：Windows 下用 `FindFirstFileW` / `FindNextFileW` 枚举，再用 `CompareText` 排序，避免 GUI 进程中 locale 排序异常。
- 预览渲染：`RenderPreview` 加载 `.zFont`、创建 `TMRaster`、用 `TFontRaster.DrawText` 绘制示例行与底部 `FontInfo`，保存 PNG；输出路径统一转为绝对路径。
- 预设与配置：位于用户配置目录（`%LOCALAPPDATA%\Z-FontStudio` 等）的文件；`--demo` 只读演示使用相对输出目录与占位配置。

## 6. 多入口一致性

CLI、MCP、UI 的能力映射：

- 字体列表 / 预设列表 / 构建计划 / 单字体构建 / 批量构建 / 资产扫描 / 元数据检视 / 渲染预览 / 自检在 Service 中各有一个入口。
- MCP 工具名与 CLI 命令一一对应（`fontstudio_build_font` ↔ `build` 等）。
- 错误统一以 JSON `{"ok":false,"error":"CODE","message":"..."}` 或在 MCP 中 `isError:true` 返回。

## 7. 依赖与许可

`dep/` 为 Z 系运行时闭包，含作者原创与第三方组件（AGG/AggPasMod、pascal_jls、IJG、libwebp 派生、JsonDataObjects 等），逐项归属与许可见根目录 `THIRD_PARTY_NOTICES.md` 与 `LICENSES/`。业务源码按 GPL-3.0-or-later 分发。