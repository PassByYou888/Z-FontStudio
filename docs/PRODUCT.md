# Z-FontStudio 产品定义（PRODUCT）

## 一句话定义

Z-FontStudio 是面向 Z 系图形/光栅生态的 Windows 字体工作台：人类在桌面界面里选系统字体、调参数、构建并真实预览 `.zFont`，脚本通过 CLI 批量构建，AI Agent 通过标准 MCP 调用同一套能力。

## 目标用户

- 使用 Z 光栅引擎（`TFontRaster` / Z.DrawEngine）的 Z 系应用开发者，需要为程序生成指定字体、字号与字符集的 `.zFont`。
- 需要批量构建字体资产的工程脚本与发布流水线。
- 需要通过 MCP 操作字体资产的 AI Agent 与自动化工作台。

## 真实问题

- Windows 系统字体不能直接被 Z 光栅引擎加载，需要转成 `.zFont` 字形图集。
- 旧字体构建只有命令行或零散脚本，缺少可视化选字、参数预览、资产扫描与真实渲染验证。
- 默认 AA 字体边缘发雾，线性采样后更模糊；需要锐利、清晰的字形边缘。
- GBK 全量字库体积大、内存占用高；实际项目只需要中文、中文符号、英文、英文符号与常用 BMP 符号 Emoji。

## 现有替代与差异价值

- 现有系统字体工具（如 BMFont 类工具）生成位图字体，不兼容 Z `.zFont` 格式，也没有 `TFontRaster` 真实回读渲染。
- 旧版 Font Builder 仅有 Delphi/FMX 实现；本项目是纯 FPC + Lazarus/LCL，完全剥离 Delphi，并同时提供 UI、CLI、MCP 三入口。
- 默认 CORE 字符集把 28 pt 微软雅黑 UI 的 `.zFont` 从全量 GBK 的约 28 MB 降到约 6.46 MB，同时保留中文、英文与 BMP Emoji。

## 成功指标

- `pmmake pmmake.pms --build` 三个工程一次构建通过。
- CLI `selfcheck` 返回 `PASS`；MCP 11 个工具可被标准客户端发现并调用。
- 工作台可枚举系统字体、扫描并真实渲染 `.zFont`，浅色/深色主题截图通过检查。
- 源码仓库零 Delphi 工程/组件/界面残留，依赖自包含。

## PRD-lite

- **必须有**：系统字体枚举、字号 4..512、AA、锐利美化、BOLD、Italic、CORE/ASCII/GBK/FULL/sample 字符集、单字体构建、批量构建、构建计划、`.zFont` 检视、目录扫描、`TFontRaster` 真实预览、内置预设与用户预设、端到端自检。
- **必须有**：桌面 LCL 工作台（工作台/资产库/预设/设置四页、深浅主题、状态栏、日志区）、CLI、MCP stdio。
- **不做**：不处理补充平面 Emoji（`.zFont` 16 位字符表限制）；不做在线字体下载；不改系统字体；不依赖 Delphi。
- **运行环境**：Windows 10/11 x64，Lazarus + FPC 3.2.2 构建；运行时不需要安装 Lazarus。

## 界面主任务路径

1. 工作台：选字体 → 调参数/预设 → 点击构建 → 查看状态与日志。
2. 资产库：扫描目录 → 选择 `.zFont` → 查看元数据与真实渲染预览。
3. 设置：配置输出目录/主题 → 复制 MCP 配置 → 运行端到端自检。