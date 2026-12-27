# THIRD_PARTY_NOTICES — 第三方来源、版权与许可说明

本文档记录 `Z-FontStudio` 仓库中不属于作者（老张 / PassByYou888）完全原创的代码、算法移植、二进制与资源，以及它们各自的版权和许可。**本文档与 `LICENSES/` 一起构成仓库的第三方许可合规材料；不是法律意见。**

## 0. 总体结论

- 本仓库以 **GPL-3.0-or-later** 分发；根目录 [`LICENSE`](LICENSE) 为带项目归属头的完整 GPLv3 全文。
- 下列第三方组件中，能够核实的许可（MIT、BSD-3-Clause、Apache-2.0、IJG、AGG 2.4 Public License、LGPL-3.0-or-later）均与 GPL-3.0-or-later 兼容；许可全文已放在 [`LICENSES/`](LICENSES/)。
- `dep/` 保留 Z 系母体单元名（`Z.*`）：其中既有作者原创的底座、光栅库与渲染引擎，也有多个第三方组件（AGG / AggPasMod、pascal_jls、CharLS 参考、IJG JPEG、libwebp 派生）。**`dep/` 不是全部作者原创。**
- Z-FontStudio 自身的业务代码为 `src/Z.FontBuilder.*.pas`（6 个单元：Types / Charset / GDI / Core / JSON / MCP）、`cli/`、`mcp/`、`scripts/`、`docs/`，全部由作者编写，GPL-3.0-or-later。
- Z-FontStudio 是纯 Free Pascal（FPC）+ Lazarus/LCL 的 Windows 字体工作台：桌面 LCL 窗体、CLI 与 MCP 服务共用同一服务层，调用 Windows GDI 取字形轮廓位图，再由 Z 光栅引擎（`Z.MemoryRaster` 的 `TFontRaster`）打包成 `.zFont`。它不依赖任何 Delphi 编译器、工程、VCL/FMX 或 Embarcadero 组件。

## 1. 逐项归属与许可

### 1.1 Z-FontStudio 本体

- **文件**: `src/Z.FontBuilder.*.pas`（Types / Charset / GDI / Core / JSON / MCP）、`cli/zfontbuilder-cli.lpr`、`mcp/zfontbuilder-mcp.lpr`、`demos/screenshots/*`、`scripts/`、`docs/`、`source-data/`、根文档。
- **版权**: Copyright (C) 2026 老张 (PassByYou888)。
- **许可**: GPL-3.0-or-later。
- **独立性说明**: `Z-FontStudio` 不包含任何第三方界面框架、窗体资源或 Embarcadero 代码；8 位置参数与 `.zFont` 文件格式只用于批处理和文件兼容。

### 1.2 AGG / AggPasMod 与光栅库闭包（`dep/Z.Agg.*`、`dep/Z.MemoryRaster.*`、`dep/Z.JLS.*`、`dep/Z.DrawEngine.pas`）

- **AGG / AggPasMod**: `dep/Z.Agg.*`（158 个文件）。Copyright (C) 2002-2005 Maxim Shemanarev；Pascal port Copyright (c) 2005-2006 Milan Marusinec；AggPasMod fork Copyright (c) 2012-2017 Christian-W. Budde。Anti-Grain Geometry 2.4 Public License，全文 [`LICENSES/AGG-2.4.txt`](LICENSES/AGG-2.4.txt)。原版权头保留。Z-FontStudio 在启用 AA（抗锯齿）时由 `Z.MemoryRaster` 的 `Antialias32` / `Scale` 走这条光栅路径。
- **pascal_jls**: `dep/Z.JLS.*` 与 `dep/Z.MemoryRaster.pas` 的 JPEG-LS 兼容路径。Copyright (c) 2018 zekiguven，MIT，见 [`LICENSES/MIT.txt`](LICENSES/MIT.txt)。
- **CharLS 参考**: `dep/Z.JLS.BitIO.pas` 等中的 JPEG-LS 缓存算术逻辑参照 CharLS（BSD-3-Clause，Copyright (c) 2007, Jan de Vaan and Victor Derks）。
- **Independent JPEG Group (IJG)**: `dep/Z.MemoryRaster.JPEG.*.pas`。Copyright (C) 1991-1998, Thomas G. Lane；Pascal 翻译/整理含 Nils Haeck（SIMDesign）记录。IJG License，全文 [`LICENSES/IJG.txt`](LICENSES/IJG.txt)。
- **libwebp 参考实现派生**: `dep/Z.MemoryRaster.WEBP.pas` 及 `Z.MemoryRaster.WEBP.*.inc`。Copyright (c) 2010, Google Inc. All rights reserved. BSD-3-Clause，全文 [`LICENSES/BSD-3-Clause-libwebp.txt`](LICENSES/BSD-3-Clause-libwebp.txt)。不得使用 Google 名称背书。
- **PNG / Morphology / 字体栅格化及其它 `Z.MemoryRaster.*` 单元**: 作者编写的纯 Pascal 光栅与图像处理代码（PNG 编解码、形态学分割、`TFontRaster` 字形图集打包与 `.zFont` 读写等），除上述派生部分外为作者原创，按 GPL-3.0-or-later 分发。
- **Z.DrawEngine**: 同作者编写的 2D 渲染引擎；本仓库只随闭包带入 `dep/Z.DrawEngine.pas`（供 `Z.MemoryRaster` 依赖），Z-FontStudio 的字体构建路径不调用它。
- **内置位图字体资源**: `dep/MemoryRaster_DefaultFont.RES`、`dep/Z.MemoryRaster.Font.inc`、`dep/Z.MemoryRaster.Font.Data.inc`；服务于光栅字体兜底，Z-FontStudio 构建的 `.zFont` 来自所选系统字体，不使用该内置位图字体。

### 1.3 Z 底座闭包（`dep/Z.*`）

- **文件**: `dep/` 共 303 个文件（`.pas` / `.inc` / `.RES` / `.obj`），是把 `Z.MemoryRaster` 完整编译通过所需的最小闭包，外加字集枚举依赖的 `Z.FastGBK.pas`。
- **作者原创单元**: `Z.Core`（含 `Z.Core.*.inc`）、`Z.PascalStrings`、`Z.UPascalStrings`、`Z.UnicodeMixedLib`、`Z.FastGBK`、`Z.Status`、`Z.Json`、`Z.ZDB2`、`Z.MemoryStream`、`Z.Geometry2D`、`Z.Cadencer`、`Z.Compress`、`Z.LZ4_Pas`、`Z.Snappy_Pas`、`Z.Parsing`、`Z.TextDataEngine`、`Z.ListEngine` 等 —— 老张（PassByYou888）编写，GPL-3.0-or-later。
- **JsonDataObjects**: `dep/Z.Delphi.JsonDataObjects.pas`（历史文件名）。Copyright (c) 2015-2016 Andreas Hausladen，MIT，见 [`LICENSES/MIT.txt`](LICENSES/MIT.txt)。
- **mbed TLS Blowfish**: `dep/Z.Cipher.imp_TBlowfish.inc`。F 函数逐字移植自 mbed TLS（ARM Limited），Apache-2.0，全文 [`LICENSES/Apache-2.0.txt`](LICENSES/Apache-2.0.txt)。
- **FastMD5 / MD5_Transform-x64**: `dep/Z.MD5.pas`、`dep/Z.MD5_32.obj`、`dep/Z.MD5_64.obj`。32 位算法 Peter Sawatzki；64 位与 Rtlabs 版本 Copyright (C) 2018-2020 Ritlabs, SRL；Copyright (C) 2020-2025 Maxim Masiutin。按 LGPL-3.0-or-later 使用（MPL-2.0 或 LGPL-3.0-or-later 双许可）。
- **Z.Cipher / Z.AES / Z.Int128**: `Z.Cipher.*`、`Z.AES.pas`、`Z.Int128.pas` 随闭包带入（`Z.MemoryRaster` 的压缩/哈希路径引用）；除上述 Blowfish 片段外为作者整理的实现，随本仓库按 GPL-3.0-or-later 分发。

### 1.4 构建与运行期依赖（不随仓库分发）

- **Lazarus / Free Pascal RTL 与 LCL**: 仅用于构建与 Lazarus 生态兼容（LCL 为 LGPL-2.1 或更新版本并附链接例外），不复制源码进本仓库；CLI 与 MCP 为控制台工程，不依赖 LCL。
- **Windows 系统库**: `gdi32.dll`（字形栅格化：`CreateFontIndirectW` / `TextOutW` / `GetTextMetricsW` / `EnumFontFamiliesExW`）、`user32.dll` 等系统组件随 Windows 提供，不作为仓库内容分发。
- **系统字体**: 被构建的字体（例如 Tahoma、微软雅黑）是用户机器上的系统字体，不随仓库分发；生成的 `.zFont` 只含字形位图，是否可再分发请以字体的原始许可为准。

## 2. 残余边界

- `dep/Z.Cipher.imp_TSerpent.inc` 等历史密码算法整理代码上游未附明确许可声明；Z-FontStudio 的字体构建路径不调用任何 `Z.Cipher.*` 能力，它们只作为闭包的一部分存在。
- 内置位图字体资源（`MemoryRaster_DefaultFont.RES` 等）来源未逐项留档，Z-FontStudio 运行期不使用。
- 本项目不构成法律意见，不提供专利 FTO 分析，也不构成权利无瑕疵担保。

## 3. 维护规则

- 新增或升级第三方代码、资源、预编译产物时，同步更新本文件、`LICENSES/` 与源文件头归属。
- 第三方许可不得被根许可覆盖或重写；不得删除上游版权头与许可文本。
- 分发源码或二进制时，保留 `LICENSE`、本文件与 `LICENSES/`。