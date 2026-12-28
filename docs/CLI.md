# Z-FontStudio CLI 参考

程序：`zfontstudio-cli.exe`（与仓库 `demos/lazarus/Binary/` 同目录）。所有命令支持 `--json` 输出机器可读 JSON。

## 命令列表

- `fonts [filter] [--limit=N]`：列出系统字体家族，例 `zfontstudio-cli fonts --limit=20`
- `presets [--json]`：列出内置与用户预设，例 `zfontstudio-cli presets --json`
- `plan <font> [选项]`：预览构建计划，不写文件，例 `zfontstudio-cli plan "Tahoma" --preset=sample-ascii-28 --json`
- `build <font> [选项]`：构建单个 `.zFont`，例 `zfontstudio-cli build "Microsoft YaHei UI" --preset=core-sharp-28 --out=fonts --overwrite`
- `batch <font1;font2;...> [选项]`：批量构建多个字体，例 `zfontstudio-cli batch "Tahoma;Microsoft YaHei UI" --preset=sample-ascii-28 --out=fonts --overwrite`
- `inspect <file.zFont>`：读取 `.zFont` 元数据，例 `zfontstudio-cli inspect "fonts\Microsoft_YaHei_UI_28(CORE).zFont" --json`
- `scan <dir>`：扫描目录内 `.zFont` 资产，例 `zfontstudio-cli scan fonts --json`
- `preview <file.zFont> [选项]`：用 `TFontRaster` 真实渲染预览 PNG，例 `zfontstudio-cli preview "fonts\X.zFont" --out=out.png --theme=dark`
- `preset-save <name> [选项]`：保存当前参数为用户预设，例 `zfontstudio-cli preset-save "我的正文" --preset=core-sharp-28 --size=30`
- `selfcheck`：端到端自检（构建 + 读回 + 渲染），例 `zfontstudio-cli selfcheck --json`
- `capabilities`：输出能力 JSON，例 `zfontstudio-cli capabilities --json`

## 构建选项

- `--preset=<id|name>`：选择内置或用户预设，例如 `core-sharp-36`、`core-sharp-28`、`core-bold-48`、`core-italic-32`、`english-sharp-28`、`all-sharp-28`、`core-noemoji-32`、`sample-ascii-28`、`classic-gbk-32`。
- `--size=<4..512>`：字号（pt）。
- `--out=<dir>`：输出目录，默认 `fonts`。
- `--overwrite`：目标 `.zFont` 已存在时覆盖。
- `--aa=0/1`：抗锯齿。
- `--beautify=0/1` / `--sharp=0/1`：锐利美化（`--sharp` 是 `--beautify` 别名）。
- `--bold`、`--italic`：粗体/斜体。
- `--charset=chinese|english|all|gbk|sample`：字符集模式；兼容旧别名 `core=chinese`、`ascii=english`、`full=all`。也可用 `--core=0/1 --ascii=0/1 --gbk=0/1 --full=0/1 --sample` 单独控制。
- `--emoji=0/1`：是否包含 BMP Emoji/符号区，独立于字符集模式；`chinese`/`all` 默认 1，`english`/`gbk`/`sample` 默认 0，可在模式后覆盖（例如 `--charset=english --emoji=1`）。

布尔值接受 `1/0/true/false/yes/no/on/off`。

## 预览选项

- `--text="示例文字"`：自定义预览文字；省略时使用内置 5 行示例（含中文、英文、符号与 BMP Emoji）。
- `--width=960 --height=420`：输出 PNG 尺寸（320..4096）。
- `--theme=light|dark`：预览背景主题。
- `--out=<png>`：输出文件，省略时写到同目录 `<font>.preview.png`。

## 预设选项

- `--preset=<基础预设>`、`--size`、`--aa`、`--beautify`、`--bold`、`--italic`、`--charset`、`--id=<id>`、`--desc=<描述>`。

## 字符集边界

- **chinese（默认，旧名 CORE）**：中文简体 + 繁体（CJK 统一表意文字 U+4E00..U+9FFF）、中文标点/全角、ASCII 0x20..0x7E（英文与英文标点）；BMP Emoji/符号区由 `--emoji=1` 叠加，默认开启。
- **english（旧名 ASCII）**：95 个英文可打印 ASCII（0x20..0x7E），默认不含 Emoji；加 `--emoji=1` 可附加 BMP Emoji。
- **all（旧名 FULL）**：全部有效 BMP 文字标量：0x20..0x7E、0xA0..0xD7FF、0xE000..0xFFFD（含中/英/日文假名/梵文天城文/韩文谚文/希腊/西里尔等）；`--emoji=0` 时过滤 BMP Emoji/符号区。
- **gbk / sample**：GBK 旧兼容与 95 字符冒烟探针。
- 补充平面 Emoji（U+1F000+）不在 `.zFont` 16 位字符表支持范围内。
- 文件名会记录非默认 Emoji 状态：`Font_36(CORE).zFont`、`Font_36(CORE-NoEmoji).zFont`、`Font_28(ASCII).zFont`、`Font_28(ASCII+Emoji).zFont`、`Font_28(FULL).zFont`、`Font_28(FULL-NoEmoji).zFont`。

## 返回结构示例

`selfcheck --json`：

```json
{"ok":true,"name":"Z-FontStudio","version":"1.2.0","engine_version":"1.2.0","font":"Tahoma","fonts_count":204,"build_ok":true,"inspect_ok":true,"preview_ok":true,"glyphs":95,"build_glyphs":95,"file_bytes":10737,"preview_bytes":25073,"font_info":"Tahoma (AA) (Sharp)","selfcheck":"PASS"}
```

错误返回：`{"ok":false,"error":"CODE","message":"..."}`，`CODE` 如 `MISSING_FONT`、`UNKNOWN_PRESET`、`SAVE_FAILED`、`MISSING_FONTS`、`TOO_MANY_FONTS`、`MISSING_PATH`。