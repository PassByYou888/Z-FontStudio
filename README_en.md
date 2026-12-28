# Z-FontStudio

> **Z-series open-source tool**: a pure Free Pascal (FPC 3.2.2) + Lazarus/LCL Windows font workbench that turns installed system fonts into `.zFont` glyph atlases consumed directly by the Z raster engine (`TFontRaster`). One repository ships a **modern desktop workbench for people**, the **`zfontstudio-cli` command-line tool**, and a **standard MCP stdio server `zfontstudio-mcp`**.

- Website: <https://zpascal.net/>
- Repositories: [GitHub @PassByYou888/Z-FontStudio](https://github.com/PassByYou888/Z-FontStudio) · [Gitee @passbyyou888/Z-FontStudio](https://gitee.com/passbyyou888/Z-FontStudio)
- Build core: [Z-FontBuilder](https://github.com/PassByYou888/Z-FontBuilder) (the same engine source and runtime closure are vendored here)
- English: README_en.md ｜ 中文: [README.md](README.md)

## What it does

- **Builds `.zFont` atlases for the Z raster engine**: choose an installed font family, size, AA, sharp beautification, BOLD, Italic and charset, then produce a `.zFont` that `TFontRaster` loads directly.
- **Sharp edges by default**: AA + beautification uses an exact 4×4 box downsample from 4× supersampled GDI glyphs followed by a smoothstep S-curve edge tightening (`FontInfo` gets ` (Sharp)`), so edges stay crisp after linear sampling.
- **Three charset modes + an independent Emoji switch (default Chinese Simplified + Traditional)**:
  - `chinese`: Simplified + Traditional Hanzi (CJK U+4E00..U+9FFF) + Chinese punctuation/full-width symbols + 95 printable ASCII + English punctuation;
  - `english`: pure English, 95 printable ASCII only (smallest output);
  - `all`: all valid BMP text scalars (Chinese, English, Japanese kana, Devanagari/Sanskrit, Hangul, Greek, Cyrillic, ...);
  - `Include Emoji (BMP symbol blocks)` is an independent toggle: on by default for Chinese/All, off by default for English/GBK/sample.
- **Three entries, one service layer**: desktop LCL workbench, CLI for automation, and MCP for AI agents all share `Z.FontStudio.Service` and the `Z.FontBuilder.*` core.
- **Self-contained**: `dep/` carries the full Z runtime closure needed to compile; no external packages or DLLs required.
- **Pure FPC / Lazarus**: only `.lpr/.lpi/.pas/.lfm`; no Delphi/FMX project, UI or component.
- **Non-blocking builds**: the desktop workbench runs builds in a background thread that launches one hidden `zfontstudio-cli.exe` child process per font (up to 3 in parallel), with a live progress bar, log pane, cancel button and draggable responsive window.

## Desktop workbench

Run `zfontstudio.exe`; switch pages from the left sidebar:

- **Workbench**: pick font, options and build. Click path: left "工作台" → search/select a font → set size / charset (Chinese / pure English / All / GBK / sample) / "包含 Emoji" / AA / sharp / BOLD / Italic → click "构建 .zFont" or "构建所选" (multi-select supported). Builds run asynchronously: a background thread dispatches one independent `zfontstudio-cli.exe` child process per font (up to 3 in parallel), so the UI stays responsive and draggable, with a live progress bar, `RUNNING` / `BUILT` / `CANCELLED` badge, scrolling log and a "取消构建" cancel button. The live preview follows the selected charset (English-only sample for pure English, hidden symbol row when Emoji is off, Japanese/Korean/Devanagari sample for All).
- **Assets**: scan and truly render `.zFont` files. Click path: left "资产库" → confirm folder → click "扫描" → select a `.zFont` to see the `TFontRaster` preview.
- **Presets**: built-in and user presets. Click path: left "预设" → select preset → "应用预设" or inspect parameters.
- **Settings**: theme, output directory, AI integration, self-check. Click path: left "设置" → toggle theme → edit output dir and "保存设置" → copy MCP config or run self-check.

Light and dark themes are supported and switchable from the top-right theme button. Startup parameters: `--demo`, `--page=workbench|assets|presets|settings`, `--theme=light|dark`.

## CLI quick start

```powershell
.\zfontstudio-cli.exe fonts --limit=30
.\zfontstudio-cli.exe presets --json
.\zfontstudio-cli.exe plan "Microsoft YaHei UI" --preset=core-sharp-28 --json
.\zfontstudio-cli.exe build "Microsoft YaHei UI" --preset=core-sharp-28 --out=fonts --overwrite
.\zfontstudio-cli.exe scan fonts --json
.\zfontstudio-cli.exe inspect "fonts\Microsoft_YaHei_UI_28(CORE).zFont" --json
.\zfontstudio-cli.exe preview "fonts\Microsoft_YaHei_UI_28(CORE).zFont" --out=preview.png --theme=dark
.\zfontstudio-cli.exe batch "Tahoma;Microsoft YaHei UI" --preset=sample-ascii-28 --out=fonts --overwrite
.\zfontstudio-cli.exe selfcheck --json
```

See [docs/CLI.md](docs/CLI.md) for all commands and options.

> **Charset notes**
> - **Chinese `chinese` (default; legacy name CORE)**: Simplified + Traditional Hanzi U+4E00..U+9FFF + Chinese punctuation/full-width + printable ASCII 0x20..0x7E + English punctuation. Emoji is controlled independently by `--emoji=0/1` (default on).
> - **Pure English `english` (legacy name ASCII)**: 95 printable ASCII characters; Emoji off by default.
> - **All fonts `all` (legacy name FULL)**: all valid BMP text scalars (Chinese, English, Japanese kana, Devanagari/Sanskrit, Hangul, Greek, Cyrillic, ...); BMP Emoji/symbol blocks are filtered out when Emoji is off.
> - **GBK / sample**: legacy GBK compatibility and the 95-character smoke probe.
> - **Emoji boundary**: `.zFont` uses a 16-bit UTF-16 character table, so only BMP symbol emoji (arrows, misc technical, geometric shapes, misc symbols/dingbats, supplemental arrows/stars) are supported; supplementary-plane emoji (U+1F000+) cannot be indexed.
> - **File names**: `Font_28(CORE).zFont` (Chinese with Emoji), `Font_28(CORE-NoEmoji).zFont`, `Font_28(ASCII).zFont`, `Font_28(ASCII+Emoji).zFont`, `Font_28(FULL).zFont` / `Font_28(FULL-NoEmoji).zFont`.

## MCP integration (AI)

`zfontstudio-mcp.exe` speaks stdio JSON-RPC 2.0 (protocol `2025-06-18`) and exposes 11 tools: `fontstudio_capabilities`, `fontstudio_list_fonts`, `fontstudio_list_presets`, `fontstudio_save_preset`, `fontstudio_plan_build`, `fontstudio_build_font`, `fontstudio_build_batch`, `fontstudio_inspect_font`, `fontstudio_scan_library`, `fontstudio_render_preview`, `fontstudio_selfcheck`.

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

Works with Z-AgentHub and any standard MCP host (for example LM Studio or another MCP client).

## Build from source

Requirements: Windows 10/11 x64, Lazarus + FPC 3.2.2, PascalMake (`pmmake.exe`).

```powershell
pmmake pmmake.pms --build
.\scripts\build.ps1 -Pmmake <path-to-pmmake.exe>
.\scripts\smoke_test.ps1
```

Outputs go to `demos/lazarus/Binary/`: `zfontstudio-cli.exe`, `zfontstudio-mcp.exe`, `zfontstudio.exe`.

## Documentation

- [docs/PRODUCT.md](docs/PRODUCT.md) — product definition and PRD-lite
- [docs/DESIGN.md](docs/DESIGN.md) — architecture and build pipeline
- [docs/UI_DESIGN.md](docs/UI_DESIGN.md) — window layout, design system, click paths, screenshot list
- [docs/CLI.md](docs/CLI.md) — CLI reference
- [docs/MCP_API.md](docs/MCP_API.md) — MCP tools and return shapes
- [docs/verification.md](docs/verification.md) — build, smoke, MCP and verification records
- [PLATFORM_COMPATIBILITY.md](PLATFORM_COMPATIBILITY.md) — platform scope and untested boundaries
- [CHANGELOG.md](CHANGELOG.md) — changelog
- [llms.txt](llms.txt) — compact project brief for LLMs

## License

GPL-3.0-or-later. Third-party components in `dep/` are documented in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and [LICENSES/](LICENSES/).

## Real UI screenshots

All screenshots capture only the client area of the single `zfontstudio.exe` window (1320×840; no desktop, taskbar, other windows or system information).

![Workbench light](assets/screenshots/workbench-light.png)

![Workbench dark](assets/screenshots/workbench-dark.png)

![Workbench pure English built](assets/screenshots/workbench-english-built.png)

![Workbench Chinese without Emoji](assets/screenshots/workbench-chinese-noemoji.png)

![Workbench Chinese with Emoji](assets/screenshots/workbench-chinese-emoji.png)

![Workbench async build running](assets/screenshots/workbench-build-running.png)

![Workbench async build done](assets/screenshots/workbench-build-done.png)

![Assets light](assets/screenshots/assets-light.png)

![Assets dark](assets/screenshots/assets-dark.png)

![Presets light](assets/screenshots/presets-light.png)

![Presets dark](assets/screenshots/presets-dark.png)

![Settings light](assets/screenshots/settings-light.png)

![Settings dark](assets/screenshots/settings-dark.png)

---

AI disclosure: AI assistance was used in designing and implementing this project.