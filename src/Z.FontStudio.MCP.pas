{ Z-FontStudio MCP server - stdio JSON-RPC 2.0 (newline delimited) exposing
  the FontStudio service layer to AI agents / MCP hosts.

  Tools:
    fontstudio_capabilities
    fontstudio_list_fonts
    fontstudio_list_presets
    fontstudio_save_preset
    fontstudio_plan_build
    fontstudio_build_font
    fontstudio_build_batch
    fontstudio_inspect_font
    fontstudio_scan_library
    fontstudio_render_preview
    fontstudio_selfcheck

  Resources:
    zfontstudio://docs/cli
    zfontstudio://docs/mcp
    zfontstudio://docs/presets }

unit Z.FontStudio.MCP;

{$DEFINE FPC_DELPHI_MODE}
{$I ..\dep\Z.Define.inc}
{$CODEPAGE UTF8}

interface

uses
  SysUtils, Classes, StrUtils, DateUtils, Z.FontBuilder.Types, Z.FontBuilder.Charset,
  Z.FontBuilder.Core, Z.FontBuilder.JSON, Z.FontStudio.Types, Z.FontStudio.Service;

procedure RunMCPServer;

implementation

const
  MCPProtocolVersion = '2025-06-18';
  MCPServerName = 'zfontstudio-mcp';

function ToolListJSON: string;
begin
  Result := '[' +
    '{"name":"fontstudio_capabilities","description":"Return Z-FontStudio version, engine version and feature list.","inputSchema":{"type":"object","properties":{}}},' +
    '{"name":"fontstudio_list_fonts","description":"List installed Windows system font families (sorted, unique, no @ vertical variants).","inputSchema":{"type":"object","properties":{"filter":{"type":"string","description":"case-insensitive substring filter"},"limit":{"type":"integer","description":"max names returned, default 200"}}}},' +
    '{"name":"fontstudio_list_presets","description":"List built-in and user font build presets.","inputSchema":{"type":"object","properties":{}}},' +
    '{"name":"fontstudio_save_preset","description":"Save a reusable user preset (custom size/AA/beautify/bold/italic/charset) to the FontStudio config folder.","inputSchema":{"type":"object","properties":{"name":{"type":"string","description":"preset display name"},"id":{"type":"string","description":"optional safe id (a-z 0-9 - _)"},"description":{"type":"string"},"base_preset":{"type":"string","description":"starting preset id, default core-sharp-36"},"size":{"type":"integer","description":"point size 4..512"},"aa":{"type":"boolean"},"beautify":{"type":"boolean"},"bold":{"type":"boolean"},"italic":{"type":"boolean"},"charset":{"type":"string","enum":["chinese","english","all","gbk","sample","core","ascii","full"]},"emoji":{"type":"boolean","description":"include BMP emoji/symbol blocks (independent of charset mode); default true for chinese/all, false for english/gbk/sample"},"sample":{"type":"boolean"}},"required":["name"]}},' +
    '{"name":"fontstudio_plan_build","description":"Plan a .zFont build without writing files: target filename/path, effective parameters and requested character count.","inputSchema":{"type":"object","properties":{"font":{"type":"string","description":"system font family name"},"preset":{"type":"string","description":"preset id or name, default core-sharp-36"},"size":{"type":"integer"},"aa":{"type":"boolean"},"beautify":{"type":"boolean"},"bold":{"type":"boolean"},"italic":{"type":"boolean"},"charset":{"type":"string","enum":["chinese","english","all","gbk","sample","core","ascii","full"]},"emoji":{"type":"boolean","description":"include BMP emoji/symbol blocks (independent of charset mode); default true for chinese/all, false for english/gbk/sample"},"core":{"type":"boolean"},"ascii":{"type":"boolean"},"gbk":{"type":"boolean"},"full":{"type":"boolean"},"sample":{"type":"boolean"},"out_dir":{"type":"string","description":"output directory, default fonts"}},"required":["font"]}},' +
    '{"name":"fontstudio_build_font","description":"Build one .zFont atlas from an installed Windows system font. Charset modes: chinese (Simplified+Traditional Hanzi + Chinese symbols + printable ASCII + English punctuation), english (ASCII 95 only), all (all valid BMP text: Chinese, English, Japanese, Devanagari/Sanskrit, Hangul, ...), gbk (legacy), sample (ASCII 95 probe). Emoji is an independent boolean switch. Default preset is chinese with AA and sharp beautify enabled. Returns built file path, glyph count, byte size and read-back metadata.","inputSchema":{"type":"object","properties":{"font":{"type":"string","description":"system font family name, e.g. Microsoft YaHei UI"},"preset":{"type":"string","description":"preset id or name, default core-sharp-36"},"size":{"type":"integer","description":"point size 4..512"},"aa":{"type":"boolean"},"beautify":{"type":"boolean"},"bold":{"type":"boolean"},"italic":{"type":"boolean"},"charset":{"type":"string","enum":["chinese","english","all","gbk","sample","core","ascii","full"]},"emoji":{"type":"boolean","description":"include BMP emoji/symbol blocks (independent of charset mode); default true for chinese/all, false for english/gbk/sample"},"core":{"type":"boolean"},"ascii":{"type":"boolean"},"gbk":{"type":"boolean"},"full":{"type":"boolean"},"sample":{"type":"boolean"},"out_dir":{"type":"string","description":"output directory, default fonts"},"overwrite":{"type":"boolean","description":"overwrite existing .zFont, default false"}},"required":["font"]}},' +
    '{"name":"fontstudio_build_batch","description":"Build multiple .zFont files sequentially with the same preset/overrides. At most 32 font names per call.","inputSchema":{"type":"object","properties":{"fonts":{"type":"array","items":{"type":"string"},"description":"up to 32 font family names"},"preset":{"type":"string"},"size":{"type":"integer"},"aa":{"type":"boolean"},"beautify":{"type":"boolean"},"bold":{"type":"boolean"},"italic":{"type":"boolean"},"charset":{"type":"string","enum":["chinese","english","all","gbk","sample","core","ascii","full"]},"emoji":{"type":"boolean","description":"include BMP emoji/symbol blocks (independent of charset mode); default true for chinese/all, false for english/gbk/sample"},"core":{"type":"boolean"},"ascii":{"type":"boolean"},"gbk":{"type":"boolean"},"full":{"type":"boolean"},"sample":{"type":"boolean"},"out_dir":{"type":"string"},"overwrite":{"type":"boolean"}},"required":["fonts"]}},' +
    '{"name":"fontstudio_inspect_font","description":"Read metadata of an existing .zFont: font info, size, active glyph count, atlas dimensions and byte size.","inputSchema":{"type":"object","properties":{"path":{"type":"string"}},"required":["path"]}},' +
    '{"name":"fontstudio_scan_library","description":"Scan a directory for .zFont assets and return metadata for every loadable file.","inputSchema":{"type":"object","properties":{"dir":{"type":"string","description":"directory to scan, default fonts"}}}},' +
    '{"name":"fontstudio_render_preview","description":"Render a real preview PNG from a .zFont using the TFontRaster engine (no system font fallback). Useful for visually verifying glyphs, crisp edges and CORE coverage.","inputSchema":{"type":"object","properties":{"path":{"type":"string","description":".zFont file path"},"text":{"type":"string","description":"optional custom sample text; omit for the standard Chinese/English/symbol/emoji specimen"},"out":{"type":"string","description":"output PNG path, default beside the .zFont"},"width":{"type":"integer","description":"pixel width 320..4096, default 960"},"height":{"type":"integer","description":"pixel height 140..4096, default 420"},"theme":{"type":"string","enum":["light","dark"],"description":"preview background theme, default light"}},"required":["path"]}},' +
    '{"name":"fontstudio_selfcheck","description":"End-to-end health check: build a 95-glyph probe font, read it back and render a preview PNG with TFontRaster.","inputSchema":{"type":"object","properties":{}}}' +
    ']';
end;

function ResourceListJSON: string;
begin
  Result := '[' +
    '{"uri":"zfontstudio://docs/cli","name":"Z-FontStudio CLI guide","description":"Command list, build overrides and JSON output fields","mimeType":"text/markdown"},' +
    '{"uri":"zfontstudio://docs/mcp","name":"Z-FontStudio MCP guide","description":"Tool names, parameter semantics and response shape","mimeType":"text/markdown"},' +
    '{"uri":"zfontstudio://docs/presets","name":"Z-FontStudio preset guide","description":"Built-in presets and charset semantics","mimeType":"text/markdown"}' +
    ']';
end;

function ResourceText(const uri: string; out found: Boolean): string;
begin
  found := True;
  if uri = 'zfontstudio://docs/cli' then
    Result := '# Z-FontStudio CLI' + #10#10 +
      'Commands: fonts, presets, plan, build, batch, inspect, scan, preview, preset-save, selfcheck, capabilities.' + #10 +
      'Every command accepts --json. Build overrides: --preset, --size, --out, --overwrite, --aa, --beautify/--sharp, --bold, --italic, --charset=chinese|english|all|gbk|sample, --emoji=0/1 (legacy aliases core/ascii/full are accepted).' + #10 +
      'Preview: --text, --width, --height, --theme=light|dark, --out.' + #10 +
      'Defaults: preset core-sharp-36 (36 pt, AA + sharp beautify, chinese charset + emoji), output directory fonts.'
  else if uri = 'zfontstudio://docs/mcp' then
    Result := '# Z-FontStudio MCP' + #10#10 +
      'Newline-delimited JSON-RPC 2.0 over stdio, protocol 2025-06-18. Methods: initialize, ping, tools/list, tools/call, resources/list, resources/read.' + #10 +
      'Tools return content[0].text (JSON string) and structuredContent (same JSON object). Tool failures set isError=true and include {ok:false,error:{code,message}}.' + #10 +
      'Typical AI loop: fontstudio_list_fonts -> fontstudio_plan_build -> fontstudio_build_font -> fontstudio_render_preview -> inspect the PNG.' + #10 +
      'Output paths are resolved against the server current working directory unless absolute. Use absolute out_dir for deterministic automation.'
  else if uri = 'zfontstudio://docs/presets' then
    Result := '# Z-FontStudio Presets' + #10#10 +
      'Built-ins: core-sharp-36, core-sharp-28, core-bold-48, core-italic-32, english-sharp-28, all-sharp-28, core-noemoji-32, sample-ascii-28, classic-gbk-32.' + #10 +
      'Charset modes: chinese = Simplified+Traditional Hanzi U+4E00..U+9FFF + Chinese punctuation/full-width + 95 printable ASCII + English punctuation; english = printable ASCII 95 only; all = all valid BMP text scalars (Chinese, English, Japanese kana, Devanagari/Sanskrit, Hangul, Greek, Cyrillic, ...); gbk = legacy; sample = ASCII 95 probe.' + #10 +
      'Emoji is an independent boolean (--emoji=0/1): True adds BMP emoji/symbol blocks (arrows, misc technical, geometric shapes, misc symbols/dingbats, supplemental arrows/stars); False removes them from chinese/all and keeps english truly ASCII-only.' + #10 +
      'Beautify (sharp edges) is on by default with AA; it uses exact 4x4 box downsample plus a smoothstep S-curve LUT and records " (Sharp)" in FontInfo.' + #10 +
      '.zFont uses 16-bit UTF-16 character indices, so supplementary-plane emoji (U+1F000+) cannot be stored.'
  else
    begin
      found := False;
      Result := '';
    end;
end;

function ToolResult(payload: string; isError: Boolean): string;
begin
  Result := '{"content":[{"type":"text","text":' + JsonQuote(payload) + '}],"structuredContent":' + payload +
    ',"isError":' + LowerCase(BoolText(isError)) + '}';
end;

function ToolError(const code, msg: string): string;
begin
  Result := ToolResult(ErrorJSON(code, msg), True);
end;

function PropOrNil(v: TJValue; const key: string): TJValue;
begin
  if v = nil then Result := nil else Result := v.Prop(key);
end;

function ArgStr(v: TJValue; const key, def: string): string;
begin
  if v = nil then Result := def else Result := v.GetStr(key, def);
end;

function ArgInt(v: TJValue; const key: string; def: Integer): Integer;
begin
  if v = nil then Result := def else Result := v.GetInt(key, def);
end;

function ArgBool(v: TJValue; const key: string; def: Boolean): Boolean;
begin
  if v = nil then Result := def else Result := v.GetBool(key, def);
end;

function ResolvePresetFromArgs(args: TJValue; out p: TFontPreset; out err: string): Boolean;
var
  id: string;
begin
  id := Trim(ArgStr(args, 'preset', ''));
  if id = '' then
    begin
      p := DefaultPreset;
      Result := True;
      err := '';
      exit;
    end;
  Result := FindPreset(id, p);
  if not Result then err := 'unknown preset: ' + id else err := '';
end;

procedure ApplyOverridesFromArgs(args: TJValue; var p: TFontPreset);
var
  mode: string;
begin
  if args = nil then exit;
  if args.Has('size') then p.FontSize := ArgInt(args, 'size', p.FontSize);
  if args.Has('aa') then p.Antialias := ArgBool(args, 'aa', p.Antialias);
  if args.Has('beautify') then p.Beautify := ArgBool(args, 'beautify', p.Beautify);
  if args.Has('sharp') then p.Beautify := ArgBool(args, 'sharp', p.Beautify);
  if args.Has('bold') then p.Bold := ArgBool(args, 'bold', p.Bold);
  if args.Has('italic') then p.Italic := ArgBool(args, 'italic', p.Italic);
  if args.Has('charset') then
    begin
      mode := LowerCase(Trim(ArgStr(args, 'charset', 'core')));
      PresetSetCharsetMode(p, mode);
    end;
  if args.Has('core') then p.CharsetCore := ArgBool(args, 'core', p.CharsetCore);
  if args.Has('ascii') then p.CharsetASCII := ArgBool(args, 'ascii', p.CharsetASCII);
  if args.Has('gbk') then p.CharsetGBK := ArgBool(args, 'gbk', p.CharsetGBK);
  if args.Has('full') then p.CharsetFULL := ArgBool(args, 'full', p.CharsetFULL);
  if args.Has('emoji') then p.CharsetEmoji := ArgBool(args, 'emoji', p.CharsetEmoji);
  if args.Has('sample') and ArgBool(args, 'sample', False) then
    PresetSetCharsetMode(p, 'sample');
  if args.Has('quick_sample') and ArgBool(args, 'quick_sample', False) then
    PresetSetCharsetMode(p, 'sample');
  if (not p.QuickSample) and (not p.CharsetCore) and (not p.CharsetASCII) and (not p.CharsetGBK) and (not p.CharsetFULL) then
    begin
      p.CharsetCore := True;
      p.CharsetEmoji := True;
    end;
end;

function EnrichBuildJSON(const payload: string; const p: TFontPreset): string;
var
  base: string;
begin
  base := Copy(payload, 1, Length(payload) - 1);
  Result := base +
    ',"preset_id":' + JsonQuote(p.Id) +
    ',"preset_name":' + JsonQuote(p.Name) +
    ',"charset":' + JsonQuote(PresetCharsetMode(p)) +
    ',"beautify":' + LowerCase(BoolText(p.Beautify)) +
    ',"emoji":' + LowerCase(BoolText(p.CharsetEmoji)) +
    ',"core":' + LowerCase(BoolText(p.CharsetCore)) +
    ',"ascii":' + LowerCase(BoolText(p.CharsetASCII)) +
    ',"gbk":' + LowerCase(BoolText(p.CharsetGBK)) +
    ',"full":' + LowerCase(BoolText(p.CharsetFULL)) +
    ',"quick_sample":' + LowerCase(BoolText(p.QuickSample)) + '}';
end;

function DoCapabilities(args: TJValue): string;
begin
  Result := ToolResult(CapabilitiesJSON, False);
end;

function DoListFonts(args: TJValue): string;
var
  l: TStringList;
  filter, payload: string;
  limit, total, i: Integer;
begin
  filter := ArgStr(args, 'filter', '');
  limit := ArgInt(args, 'limit', 200);
  if limit <= 0 then limit := 200;
  if limit > 2000 then limit := 2000;
  l := TStringList.Create;
  try
    ListSystemFonts(filter, l);
    total := l.Count;
    payload := '{"ok":true,"filter":' + JsonQuote(filter) + ',"count":' + IntToStr(total) + ',"returned":';
    if total < limit then payload := payload + IntToStr(total) else payload := payload + IntToStr(limit);
    payload := payload + ',"fonts":[';
    for i := 0 to l.Count - 1 do
      begin
        if i >= limit then break;
        if i > 0 then payload := payload + ',';
        payload := payload + JsonQuote(l[i]);
      end;
    payload := payload + ']}';
    Result := ToolResult(payload, False);
  finally
    l.Free;
  end;
end;

function DoListPresets(args: TJValue): string;
var
  arr: TFontPresetArray;
  i: Integer;
  payload: string;
begin
  arr := AllPresets;
  payload := '{"ok":true,"count":' + IntToStr(Length(arr)) + ',"presets":[';
  for i := 0 to Length(arr) - 1 do
    begin
      if i > 0 then payload := payload + ',';
      payload := payload + PresetToJSON(arr[i]);
    end;
  payload := payload + ']}';
  Result := ToolResult(payload, False);
end;

function DoSavePreset(args: TJValue): string;
var
  p: TFontPreset;
  err, name, desc, id, savedPath: string;
  baseId: string;
begin
  name := Trim(ArgStr(args, 'name', ''));
  if name = '' then exit(ToolError('MISSING_NAME', 'preset name is required'));
  baseId := ArgStr(args, 'base_preset', '');
  if baseId = '' then p := DefaultPreset
  else if not FindPreset(baseId, p) then
    exit(ToolError('UNKNOWN_PRESET', 'unknown base_preset: ' + baseId));
  ApplyOverridesFromArgs(args, p);
  id := Trim(ArgStr(args, 'id', ''));
  if id = '' then id := NormalizePresetId(name);
  p.Id := id;
  p.Name := name;
  desc := Trim(ArgStr(args, 'description', ''));
  if desc = '' then desc := '来自 MCP 保存的字体构建参数';
  p.Description := desc;
  p.Builtin := False;
  if not SaveUserPreset(p, savedPath, err) then
    exit(ToolError('SAVE_FAILED', err));
  Result := ToolResult('{"ok":true,"path":' + JsonQuote(savedPath) + ',"preset":' + PresetToJSON(p) + '}', False);
end;

function DoPlanBuild(args: TJValue): string;
var
  p: TFontPreset;
  err, fontName, outDir, payload: string;
begin
  fontName := Trim(ArgStr(args, 'font', ''));
  if fontName = '' then exit(ToolError('MISSING_FONT', 'font is required'));
  if not ResolvePresetFromArgs(args, p, err) then exit(ToolError('UNKNOWN_PRESET', err));
  ApplyOverridesFromArgs(args, p);
  outDir := ResolveOutputDir(ArgStr(args, 'out_dir', FSDefaultOutputDir), GetCurrentDir);
  payload := PlanBuildJSON(fontName, p, outDir);
  if Pos('"ok":false', payload) > 0 then
    Result := ToolResult(payload, True)
  else
    Result := ToolResult(payload, False);
end;

function DoBuildFont(args: TJValue): string;
var
  p: TFontPreset;
  err, fontName, outDir: string;
  overwrite_: Boolean;
  a: TFSAssetInfo;
  elapsed: Int64;
  ok: Boolean;
begin
  fontName := Trim(ArgStr(args, 'font', ''));
  if fontName = '' then exit(ToolError('MISSING_FONT', 'font is required'));
  if not ResolvePresetFromArgs(args, p, err) then exit(ToolError('UNKNOWN_PRESET', err));
  ApplyOverridesFromArgs(args, p);
  outDir := ResolveOutputDir(ArgStr(args, 'out_dir', FSDefaultOutputDir), GetCurrentDir);
  overwrite_ := ArgBool(args, 'overwrite', False);
  ok := BuildWithPreset(fontName, p, outDir, overwrite_, a, elapsed);
  Result := ToolResult(EnrichBuildJSON(AssetJSON(a, elapsed), p), not ok);
end;

function DoBuildBatch(args: TJValue): string;
var
  p: TFontPreset;
  err, outDir, payload: string;
  fontsV: TJValue;
  names: TStringList;
  i, succeeded, failed: Integer;
  overwrite_: Boolean;
  a: TFSAssetInfo;
  elapsed, totalMs: Int64;
  t0: TDateTime;
  fontName, item: string;
begin
  if not ResolvePresetFromArgs(args, p, err) then exit(ToolError('UNKNOWN_PRESET', err));
  ApplyOverridesFromArgs(args, p);
  fontsV := PropOrNil(args, 'fonts');
  if (fontsV = nil) or (fontsV.Kind <> jkArray) or (fontsV.Arr.Count = 0) then
    exit(ToolError('MISSING_FONTS', 'fonts must be a non-empty array of font names'));
  if fontsV.Arr.Count > 32 then
    exit(ToolError('TOO_MANY_FONTS', 'fonts accepts at most 32 font names per call'));
  outDir := ResolveOutputDir(ArgStr(args, 'out_dir', FSDefaultOutputDir), GetCurrentDir);
  overwrite_ := ArgBool(args, 'overwrite', False);
  t0 := Now;
  succeeded := 0;
  failed := 0;
  item := '';
  item := '"results":[';
  for i := 0 to fontsV.Arr.Count - 1 do
    begin
      if TJValue(fontsV.Arr[i]).Kind = jkString then
        fontName := Trim(TJValue(fontsV.Arr[i]).StrV)
      else
        fontName := '';
      if fontName = '' then
        begin
          Inc(failed);
          a := InspectAsset('');
          elapsed := 0;
          a.Message := 'font name is empty';
        end
      else if not BuildWithPreset(fontName, p, outDir, overwrite_, a, elapsed) then
        Inc(failed)
      else
        Inc(succeeded);
      if i > 0 then item := item + ',';
      item := item + '{"font":' + JsonQuote(fontName) + ',"result":' + AssetJSON(a, elapsed) + '}';
    end;
  totalMs := MilliSecondsBetween(Now, t0);
  item := item + ']';
  if failed = 0 then
    payload := '{"ok":true'
  else
    payload := '{"ok":false,"error":{"code":"BATCH_PARTIAL","message":"one or more fonts failed"}';
  payload := payload + ',"count":' + IntToStr(fontsV.Arr.Count) +
    ',"preset_id":' + JsonQuote(p.Id) +
    ',"preset_name":' + JsonQuote(p.Name) +
    ',"charset":' + JsonQuote(PresetCharsetMode(p)) +
    ',"succeeded":' + IntToStr(succeeded) +
    ',"failed":' + IntToStr(failed) +
    ',"elapsed_ms":' + IntToStr(totalMs) + ',' + item + '}';
  Result := ToolResult(payload, failed > 0);
end;

function DoInspectFont(args: TJValue): string;
var
  path: string;
  a: TFSAssetInfo;
begin
  path := Trim(ArgStr(args, 'path', ''));
  if path = '' then exit(ToolError('MISSING_PATH', 'path is required'));
  a := InspectAsset(path);
  Result := ToolResult(AssetJSON(a, -1), not a.OK);
end;

function DoScanLibrary(args: TJValue): string;
var
  dir: string;
  a: TFSAssetInfo;
begin
  dir := ResolveOutputDir(ArgStr(args, 'dir', FSDefaultOutputDir), GetCurrentDir);
  Result := ToolResult(ScanLibraryJSON(dir), False);
end;

function DoRenderPreview(args: TJValue): string;
var
  path, text, outPng, payload: string;
  width, height: Integer;
  dark, ok: Boolean;
  rr: TFSRenderResult;
begin
  path := Trim(ArgStr(args, 'path', ''));
  if path = '' then exit(ToolError('MISSING_PATH', 'path is required'));
  text := ArgStr(args, 'text', '');
  outPng := ArgStr(args, 'out', '');
  width := ArgInt(args, 'width', 960);
  height := ArgInt(args, 'height', 420);
  dark := LowerCase(Trim(ArgStr(args, 'theme', 'light'))) = 'dark';
  ok := RenderPreview(path, text, outPng, width, height, dark, rr);
  payload := '{"ok":' + LowerCase(BoolText(ok)) + ',"file":' + JsonQuote(rr.FileName) +
    ',"width":' + IntToStr(rr.Width) + ',"height":' + IntToStr(rr.Height) +
    ',"bytes":' + IntToStr(rr.Bytes) + ',"theme":' + JsonQuote(IfThen(dark, 'dark', 'light')) +
    ',"message":' + JsonQuote(rr.Message) + '}';
  Result := ToolResult(payload, not ok);
end;

function DoSelfCheck(args: TJValue): string;
var
  text, js: string;
  ok: Boolean;
begin
  ok := Doctor('', False, text, js);
  Result := ToolResult(js, not ok);
end;

function HandleToolsCall(params: TJValue; out known: Boolean): string;
var
  name: string;
  args: TJValue;
begin
  known := True;
  name := ArgStr(params, 'name', '');
  args := PropOrNil(params, 'arguments');
  if name = 'fontstudio_capabilities' then Result := DoCapabilities(args)
  else if name = 'fontstudio_list_fonts' then Result := DoListFonts(args)
  else if name = 'fontstudio_list_presets' then Result := DoListPresets(args)
  else if name = 'fontstudio_save_preset' then Result := DoSavePreset(args)
  else if name = 'fontstudio_plan_build' then Result := DoPlanBuild(args)
  else if name = 'fontstudio_build_font' then Result := DoBuildFont(args)
  else if name = 'fontstudio_build_batch' then Result := DoBuildBatch(args)
  else if name = 'fontstudio_inspect_font' then Result := DoInspectFont(args)
  else if name = 'fontstudio_scan_library' then Result := DoScanLibrary(args)
  else if name = 'fontstudio_render_preview' then Result := DoRenderPreview(args)
  else if name = 'fontstudio_selfcheck' then Result := DoSelfCheck(args)
  else
    begin
      known := False;
      Result := '';
    end;
end;

function HandleRequest(const line: string): string;
var
  root, idv, params: TJValue;
  err, method, idText, rid, uri, rt: string;
  hasId, known, found: Boolean;
begin
  Result := '';
  if not ParseJSON(line, root, err) then
    begin
      Result := '{"jsonrpc":"2.0","id":null,"error":{"code":-32700,"message":"parse error: ' + JsonEscape(err) + '"}}';
      exit;
    end;
  try
    method := root.GetStr('method', '');
    idv := root.Prop('id');
    hasId := (idv <> nil) and (idv.Kind <> jkNull);
    idText := JsonIDText(idv);
    if (method = '') or (not hasId) then
      begin
        Result := '';
        exit;
      end;
    params := root.Prop('params');
    if method = 'initialize' then
      Result := '{"jsonrpc":"2.0","id":' + idText + ',"result":{"protocolVersion":"' + MCPProtocolVersion +
        '","capabilities":{"tools":{"listChanged":false},"resources":{"subscribe":false,"listChanged":false}},' +
        '"serverInfo":{"name":"' + MCPServerName + '","version":"' + FSAppVersion +
        '"},"instructions":"Z-FontStudio builds and previews Z raster engine .zFont atlases. Use fontstudio_list_presets and fontstudio_list_fonts, then fontstudio_build_font, then fontstudio_render_preview to visually verify the result."}}'
    else if method = 'ping' then
      Result := '{"jsonrpc":"2.0","id":' + idText + ',"result":{}}'
    else if method = 'tools/list' then
      Result := '{"jsonrpc":"2.0","id":' + idText + ',"result":{"tools":' + ToolListJSON + '}}'
    else if method = 'tools/call' then
      begin
        rid := HandleToolsCall(params, known);
        if not known then
          Result := '{"jsonrpc":"2.0","id":' + idText + ',"error":{"code":-32602,"message":"unknown tool"}}'
        else
          Result := '{"jsonrpc":"2.0","id":' + idText + ',"result":' + rid + '}';
      end
    else if method = 'resources/list' then
      Result := '{"jsonrpc":"2.0","id":' + idText + ',"result":{"resources":' + ResourceListJSON + '}}'
    else if method = 'resources/read' then
      begin
        uri := ArgStr(params, 'uri', '');
        rt := ResourceText(uri, found);
        if not found then
          Result := '{"jsonrpc":"2.0","id":' + idText + ',"error":{"code":-32602,"message":"unknown resource uri"}}'
        else
          Result := '{"jsonrpc":"2.0","id":' + idText + ',"result":{"contents":[{"uri":' + JsonQuote(uri) +
            ',"mimeType":"text/markdown","text":' + JsonQuote(rt) + '}]}}';
      end
    else if method = 'resources/templates/list' then
      Result := '{"jsonrpc":"2.0","id":' + idText + ',"result":{"resourceTemplates":[]}}'
    else
      Result := '{"jsonrpc":"2.0","id":' + idText + ',"error":{"code":-32601,"message":"method not found: ' + JsonEscape(method) + '"}}';
  except
    on E: Exception do
      Result := '{"jsonrpc":"2.0","id":' + idText + ',"error":{"code":-32603,"message":"internal error: ' + JsonEscape(E.Message) + '"}}';
  end;
end;

procedure RunMCPServer;
var
  line, resp: string;
begin
  SetTextLineEnding(Output, #10);
  while not Eof(Input) do
    begin
      ReadLn(Input, line);
      while (line <> '') and (line[1] <> '{') and (line[1] <> '[') do
        Delete(line, 1, 1);
      line := TrimRight(line);
      if line = '' then continue;
      resp := HandleRequest(line);
      if resp <> '' then
        begin
          WriteLn(Output, resp);
          Flush(Output);
        end;
    end;
end;

end.