# Z-FontStudio MCP API

- 程序：`zfontstudio-mcp.exe`
- 传输：stdio JSON-RPC 2.0，每行一条消息
- 协议版本：`2025-06-18`
- 支持方法：`initialize`、`notifications/initialized`、`ping`、`tools/list`、`tools/call`、`resources/list`、`resources/read`
- 资源：`zfontstudio://docs/mcp`（内嵌工具说明）

## 工具清单（11 个）

- `fontstudio_capabilities`：版本、引擎版本与特性；无参数
- `fontstudio_list_fonts`：列出系统字体家族；参数 `filter`、`limit`
- `fontstudio_list_presets`：列出内置与用户预设；无参数
- `fontstudio_save_preset`：保存用户预设；参数 `name`、`description`、`base_preset`、`size`、`aa`、`beautify`、`bold`、`italic`、`charset`、`emoji` 等
- `fontstudio_plan_build`：计算构建计划（不落盘）；参数 `font`、`preset`、`size`、`out_dir`、`overwrite`、`aa`、`beautify`、`bold`、`italic`、`charset`、`emoji`
- `fontstudio_build_font`：构建单个 `.zFont`；参数同 `fontstudio_plan_build`
- `fontstudio_build_batch`：批量构建多个字体；参数 `fonts`（最多 32 个字符串）+ 构建参数

`charset` 取值：`chinese`（中文简繁 + 中英文符号，默认）、`english`（纯英文 ASCII 95）、`all`（全部有效 BMP 文字：中/英/日/梵/韩等）、`gbk`（旧兼容）、`sample`（ASCII 95 探针）；兼容旧别名 `core`/`ascii`/`full`。`emoji` 是独立布尔开关（BMP Emoji/符号区）：`chinese`/`all` 默认 `true`，`english`/`gbk`/`sample` 默认 `false`，显式传值优先。构建结果 JSON 含 `charset`、`emoji`、`core`/`ascii`/`gbk`/`full`、`quick_sample` 字段。
- `fontstudio_inspect_font`：读取 `.zFont` 元数据；参数 `path`
- `fontstudio_scan_library`：扫描目录中的 `.zFont`；参数 `dir`
- `fontstudio_render_preview`：用 `TFontRaster` 渲染预览 PNG；参数 `path`、`text`、`width`、`height`、`theme`、`out`
- `fontstudio_selfcheck`：构建 + 读回 + 渲染端到端自检；无参数

## 调用示例

初始化并列出工具：

```json
{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"my-client","version":"1.0"}}}
{"jsonrpc":"2.0","method":"notifications/initialized"}
{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}
```

构建字体：

```json
{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"fontstudio_build_font","arguments":{"font":"Tahoma","preset":"sample-ascii-28","out_dir":"fonts","overwrite":true}}}
```

渲染预览：

```json
{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"fontstudio_render_preview","arguments":{"path":"fonts/Tahoma_28(ASCII).zFont","theme":"dark","width":960,"height":420,"out":"fonts/tahoma_preview.png"}}}
```

## 返回约定

- 成功：`result.content[0]` 为 `type:"text"`，`text` 是 JSON 字符串，包含 `"ok":true` 与结果字段；`structuredContent` 同源。
- 失败：`result.isError=true`，`text` 为 `{"ok":false,"error":"CODE","message":"..."}`。
- 未知工具：JSON-RPC error `-32602`。

## 客户端接入

默认可在 Z-AgentHub 中按标准 stdio MCP 配置接入；也可用于 LM Studio、其他 MCP host 或自建客户端：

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

服务端不绑定私有协议，也不强制依赖特定后台。Windows 桌面会话下需要能调用 GDI 枚举与栅格化字体。