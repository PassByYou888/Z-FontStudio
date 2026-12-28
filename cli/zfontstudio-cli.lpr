{ Z-FontStudio CLI - human friendly and --json automation entry }

program zfontstudio_cli;

{$MODE DELPHI}
{$H+}
{$CODEPAGE UTF8}

uses
  {$IFDEF MSWINDOWS}Windows,{$ENDIF}
  SysUtils, Classes, StrUtils, DateUtils, Math,
  Z.FontBuilder.Types, Z.FontBuilder.Core, Z.FontBuilder.JSON,
  Z.FontStudio.Types, Z.FontStudio.Service;

type
  TCli = class
  public
    JsonOut: Boolean;
    Positional: TStringList;
    Opts: TStringList;
    constructor Create;
    destructor Destroy; override;
    procedure ParseFromCmdLine;
    function HasOpt(const key: string): Boolean;
    function Opt(const key, def: string): string;
    function BoolOpt(const key: string; def: Boolean): Boolean;
  end;

constructor TCli.Create;
begin
  inherited Create;
  JsonOut := False;
  Positional := TStringList.Create;
  Opts := TStringList.Create;
  Opts.CaseSensitive := False;
end;

destructor TCli.Destroy;
begin
  Positional.Free;
  Opts.Free;
  inherited Destroy;
end;

procedure TCli.ParseFromCmdLine;
var
  i, eq: Integer;
  s, key, val: string;
begin
  for i := 1 to ParamCount do
    begin
      s := ParamStr(i);
      if s = '--json' then
        begin
          JsonOut := True;
          Continue;
        end;
      if s = '-h' then s := '--help';
      if (Length(s) > 2) and (Copy(s, 1, 2) = '--') then
        begin
          key := Copy(s, 3, Length(s));
          val := '';
          eq := Pos('=', key);
          if eq > 0 then
            begin
              val := Copy(key, eq + 1, Length(key));
              key := Copy(key, 1, eq - 1);
            end;
          key := LowerCase(Trim(key));
          if key = '' then Continue;
          if val = '' then val := '1';
          Opts.Values[key] := val;
        end
      else if (s = '--json') then
        JsonOut := True
      else
        Positional.Add(s);
    end;
end;

function TCli.HasOpt(const key: string): Boolean;
begin
  Result := Opts.IndexOfName(LowerCase(key)) >= 0;
end;

function TCli.Opt(const key, def: string): string;
var
  idx: Integer;
begin
  idx := Opts.IndexOfName(LowerCase(key));
  if idx >= 0 then Result := Opts.ValueFromIndex[idx] else Result := def;
end;

function TCli.BoolOpt(const key: string; def: Boolean): Boolean;
begin
  if not HasOpt(key) then exit(def);
  Result := ParseBoolText(Opt(key, ''), def);
end;

procedure PrintUsage;
begin
  Writeln(FSAppName + ' ' + FSAppVersion + ' - 字库构建与预览工作台 CLI');
  Writeln('用法: zfontstudio-cli <命令> [选项] [--json]');
  Writeln('');
  Writeln('命令:');
  Writeln('  fonts [filter] [--limit=N]             列出系统字体');
  Writeln('  presets                                列出内置与用户预设');
  Writeln('  plan <font> [选项]                     预览构建计划（不写文件）');
  Writeln('  build <font> [选项]                    构建 .zFont');
  Writeln('  batch <font1;font2;...> [选项]         批量构建多个字体');
  Writeln('  inspect <file.zFont>                   读取 .zFont 元数据');
  Writeln('  scan <dir>                             扫描目录内的 .zFont 资产');
  Writeln('  preview <file.zFont> [--out=a.png]     用 TFontRaster 真实渲染预览图');
  Writeln('  preset-save <name> [--id=id] [选项]    保存当前参数为用户预设');
  Writeln('  selfcheck                              端到端自检（构建+读回+渲染）');
  Writeln('  capabilities                           输出能力 JSON');
  Writeln('');
  Writeln('构建选项（覆盖预设/默认参数）:');
  Writeln('  --preset=<id|name>   --size=<4..512>   --out=<dir>   --overwrite');
  Writeln('  --aa=0/1  --beautify=0/1  --sharp=0/1  --bold  --italic');
  Writeln('  --charset=chinese|english|all|gbk|sample  --emoji=0/1');
  Writeln('    （兼容旧别名：core=chinese, ascii=english, full=all；也可用 --core/--ascii/--gbk/--full/--sample）');
  Writeln('');
  Writeln('预览选项: --text="示例文字" --width=960 --height=420 --theme=light|dark --out=<png>');
  Writeln('预设选项: --name=<名称> --desc=<描述> --id=<id> --preset=<基础预设>');
  Writeln('所有命令均支持 --json，输出机器可读 JSON。');
end;

procedure ApplyOverrides(var p: TFontPreset; var sampled: Boolean; cli: TCli);
var
  mode: string;
begin
  sampled := False;
  if cli.HasOpt('size') then
    p.FontSize := StrToIntDef(Trim(cli.Opt('size', IntToStr(p.FontSize))), p.FontSize);
  if cli.HasOpt('aa') then p.Antialias := cli.BoolOpt('aa', p.Antialias);
  if cli.HasOpt('beautify') then p.Beautify := cli.BoolOpt('beautify', p.Beautify);
  if cli.HasOpt('sharp') then p.Beautify := cli.BoolOpt('sharp', p.Beautify);
  if cli.HasOpt('bold') then p.Bold := cli.BoolOpt('bold', p.Bold);
  if cli.HasOpt('italic') then p.Italic := cli.BoolOpt('italic', p.Italic);
  if cli.HasOpt('charset') then
    begin
      mode := LowerCase(Trim(cli.Opt('charset', 'core')));
      PresetSetCharsetMode(p, mode);
      if mode = 'sample' then sampled := True;
    end;
  if cli.HasOpt('core') then p.CharsetCore := cli.BoolOpt('core', p.CharsetCore);
  if cli.HasOpt('ascii') then p.CharsetASCII := cli.BoolOpt('ascii', p.CharsetASCII);
  if cli.HasOpt('gbk') then p.CharsetGBK := cli.BoolOpt('gbk', p.CharsetGBK);
  if cli.HasOpt('full') then p.CharsetFULL := cli.BoolOpt('full', p.CharsetFULL);
  if cli.HasOpt('emoji') then p.CharsetEmoji := cli.BoolOpt('emoji', p.CharsetEmoji);
  if cli.HasOpt('sample') then
    begin
      PresetSetCharsetMode(p, 'sample');
      sampled := True;
    end;
  if (not p.QuickSample) and sampled then p.QuickSample := True;
end;

function ResolvePresetFromCli(cli: TCli; out p: TFontPreset; out err: string): Boolean;
var
  id: string;
begin
  id := Trim(cli.Opt('preset', ''));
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

function CmdFonts(cli: TCli): Integer;
var
  filter, outS: string;
  fonts: TStringList;
  i, limit: Integer;
begin
  if cli.HasOpt('font') then filter := cli.Opt('font', '') else filter := '';
  if cli.Positional.Count > 1 then filter := cli.Positional[1];
  limit := StrToIntDef(cli.Opt('limit', '0'), 0);
  fonts := TStringList.Create;
  try
    ListSystemFonts(filter, fonts);
    if cli.JsonOut then
      begin
        outS := '{"ok":true,"filter":' + JsonQuote(filter) + ',"count":' + IntToStr(fonts.Count) + ',"fonts":[';
        for i := 0 to fonts.Count - 1 do
          begin
            if (limit > 0) and (i >= limit) then break;
            if i > 0 then outS := outS + ',';
            outS := outS + JsonQuote(fonts[i]);
          end;
        outS := outS + ']}';
        Writeln(outS);
      end
    else
      begin
        Writeln(Format('系统字体: %d 个（过滤: %s）', [fonts.Count, IfThen(filter = '', '无', filter)]));
        for i := 0 to fonts.Count - 1 do
          begin
            if (limit > 0) and (i >= limit) then break;
            Writeln('  ', fonts[i]);
          end;
      end;
  finally
    fonts.Free;
  end;
  Result := 0;
end;

function CmdPresets(cli: TCli): Integer;
var
  arr: TFontPresetArray;
  i: Integer;
  s: string;
begin
  arr := AllPresets;
  if cli.JsonOut then
    begin
      s := '{"ok":true,"count":' + IntToStr(Length(arr)) + ',"presets":[';
      for i := 0 to Length(arr) - 1 do
        begin
          if i > 0 then s := s + ',';
          s := s + PresetToJSON(arr[i]);
        end;
      s := s + ']}';
      Writeln(s);
    end
  else
    begin
      Writeln(Format('预设: %d 个（内置 6 + 用户 %d）', [Length(arr), Length(arr) - 6]));
      for i := 0 to Length(arr) - 1 do
        Writeln(Format('  %-18s %-18s %s', [arr[i].Id, arr[i].Name, PresetSummary(arr[i])]));
    end;
  Result := 0;
end;

function ResolveFontArg(cli: TCli; idx: Integer): string;
begin
  Result := Trim(cli.Opt('font', ''));
  if Result = '' then
    if cli.Positional.Count > idx then Result := Trim(cli.Positional[idx]);
end;

function CmdPlan(cli: TCli): Integer;
var
  fontName, baseDir, outDir: string;
  p: TFontPreset;
  err: string;
  sampled: Boolean;
begin
  if not ResolvePresetFromCli(cli, p, err) then
    begin
      Writeln(ErrorJSON('UNKNOWN_PRESET', err));
      exit(1);
    end;
  ApplyOverrides(p, sampled, cli);
  fontName := ResolveFontArg(cli, 1);
  baseDir := GetCurrentDir;
  outDir := ResolveOutputDir(cli.Opt('out', FSDefaultOutputDir), baseDir);
  if cli.JsonOut then
    Writeln(PlanBuildJSON(fontName, p, outDir))
  else
    begin
      Writeln('计划目标: ', ExtractFileName(TargetFontPath(fontName, p, outDir)));
      Writeln('输出路径: ', TargetFontPath(fontName, p, outDir));
      Writeln('参数: ', PresetSummary(p));
    end;
  Result := 0;
end;

function CmdBuild(cli: TCli): Integer;
var
  fontName, baseDir, outDir: string;
  p: TFontPreset;
  err: string;
  sampled, overwrite: Boolean;
  a: TFSAssetInfo;
  elapsed: Int64;
  ok: Boolean;
begin
  if not ResolvePresetFromCli(cli, p, err) then
    begin
      Writeln(ErrorJSON('UNKNOWN_PRESET', err));
      exit(1);
    end;
  ApplyOverrides(p, sampled, cli);
  fontName := ResolveFontArg(cli, 1);
  if fontName = '' then
    begin
      Writeln(ErrorJSON('MISSING_FONT', 'font name is required'));
      exit(1);
    end;
  baseDir := GetCurrentDir;
  outDir := ResolveOutputDir(cli.Opt('out', FSDefaultOutputDir), baseDir);
  overwrite := cli.BoolOpt('overwrite', False);
  ok := BuildWithPreset(fontName, p, outDir, overwrite, a, elapsed);
  if cli.JsonOut then
    Writeln(AssetJSON(a, elapsed))
  else if ok then
    Writeln(Format('构建完成: %s  glyphs=%d  bytes=%d  耗时=%dms', [a.ZFontPath, a.GlyphCount, a.ByteSize, elapsed]))
  else
    Writeln('构建失败: ', a.Message);
  if ok then Result := 0 else Result := 1;
end;

procedure SplitFontNames(const src: string; dst: TStrings);
var
  i: Integer;
  x: string;
  parts: TStringList;
begin
  dst.Clear;
  parts := TStringList.Create;
  try
    parts.StrictDelimiter := True;
    parts.Delimiter := ';';
    parts.DelimitedText := src;
    for i := 0 to parts.Count - 1 do
      begin
        x := Trim(parts[i]);
        if x <> '' then dst.Add(x);
      end;
  finally
    parts.Free;
  end;
end;

function CmdBatch(cli: TCli): Integer;
var
  fontsSrc, baseDir, outDir, xml, rel: string;
  p: TFontPreset;
  err: string;
  sampled, overwrite: Boolean;
  names: TStringList;
  i, succeeded, failed: Integer;
  a: TFSAssetInfo;
  elapsed, totalElapsed: Int64;
  t0: TDateTime;
begin
  if not ResolvePresetFromCli(cli, p, err) then
    begin
      Writeln(ErrorJSON('UNKNOWN_PRESET', err));
      exit(1);
    end;
  ApplyOverrides(p, sampled, cli);
  names := TStringList.Create;
  try
    if cli.HasOpt('fonts') then
      SplitFontNames(cli.Opt('fonts', ''), names);
    if cli.Positional.Count > 1 then
      begin
        fontsSrc := '';
        for i := 1 to cli.Positional.Count - 1 do
          begin
            if fontsSrc <> '' then fontsSrc := fontsSrc + ';';
            fontsSrc := fontsSrc + cli.Positional[i];
          end;
        SplitFontNames(fontsSrc, names);
      end;
    if names.Count = 0 then
      begin
        Writeln(ErrorJSON('MISSING_FONTS', 'at least one font is required'));
        exit(1);
      end;
    if names.Count > 32 then
      begin
        Writeln(ErrorJSON('TOO_MANY_FONTS', 'batch accepts at most 32 fonts'));
        exit(1);
      end;
    baseDir := GetCurrentDir;
    outDir := ResolveOutputDir(cli.Opt('out', FSDefaultOutputDir), baseDir);
    overwrite := cli.BoolOpt('overwrite', False);
    xml := '{"ok":true,"count":' + IntToStr(names.Count) + ',"results":[';
    succeeded := 0;
    failed := 0;
    t0 := Now;
    for i := 0 to names.Count - 1 do
      begin
        if BuildWithPreset(names[i], p, outDir, overwrite, a, elapsed) then
          Inc(succeeded)
        else
          Inc(failed);
        if cli.JsonOut then
          begin
            if i > 0 then xml := xml + ',';
            xml := xml + '{"font":' + JsonQuote(names[i]) + ',"result":' + AssetJSON(a, elapsed) + '}';
          end
        else
          begin
            if a.OK then
              Writeln(Format('[%d/%d] OK   %-28s %s  glyphs=%d bytes=%d', [i + 1, names.Count, names[i], a.FileName, a.GlyphCount, a.ByteSize]))
            else
              Writeln(Format('[%d/%d] FAIL %-28s %s', [i + 1, names.Count, names[i], a.Message]));
          end;
      end;
    totalElapsed := MilliSecondsBetween(Now, t0);
    if cli.JsonOut then
      begin
        xml := xml + '],"succeeded":' + IntToStr(succeeded) + ',"failed":' + IntToStr(failed) +
          ',"elapsed_ms":' + IntToStr(totalElapsed) + '}';
        Writeln(xml);
      end
    else
      Writeln(Format('批量完成: 成功 %d，失败 %d，总耗时 %dms', [succeeded, failed, totalElapsed]));
    if failed = 0 then Result := 0 else Result := 1;
  finally
    names.Free;
  end;
end;

function CmdInspect(cli: TCli): Integer;
var
  path: string;
  a: TFSAssetInfo;
begin
  if cli.Positional.Count > 1 then path := cli.Positional[1] else path := cli.Opt('path', '');
  a := InspectAsset(path);
  if cli.JsonOut then
    Writeln(AssetJSON(a, -1))
  else if a.OK then
    begin
      Writeln('文件: ', a.ZFontPath);
      Writeln('字体: ', a.FontInfo, '  字号: ', a.FontSize);
      Writeln(Format('字形: %d  图集: %dx%d  大小: %d bytes', [a.GlyphCount, a.AtlasW, a.AtlasH, a.ByteSize]));
    end
  else
    Writeln('读取失败: ', a.Message);
  if a.OK then Result := 0 else Result := 1;
end;

function CmdScan(cli: TCli): Integer;
var
  dir: string;
  assets: TFSAssetArray;
  err: string;
  ok: Boolean;
  i: Integer;
begin
  if cli.Positional.Count > 1 then dir := cli.Positional[1] else dir := cli.Opt('out', FSDefaultOutputDir);
  dir := ResolveOutputDir(dir, GetCurrentDir);
  if cli.JsonOut then
    begin
      Writeln(ScanLibraryJSON(dir));
      ok := True;
    end
  else
    begin
      ok := ScanLibrary(dir, assets, err);
      Writeln(Format('资产库: %s  (%d 个 .zFont)', [dir, Length(assets)]));
      for i := 0 to Length(assets) - 1 do
        Writeln(Format('  %-34s %s %dpt glyphs=%d bytes=%d', [assets[i].FileName, assets[i].FontInfo, assets[i].FontSize, assets[i].GlyphCount, assets[i].ByteSize]));
    end;
  if ok then Result := 0 else Result := 1;
end;

function CmdPreview(cli: TCli): Integer;
var
  path, outPng, text, s: string;
  width, height: Integer;
  dark, ok: Boolean;
  rr: TFSRenderResult;
begin
  if cli.Positional.Count > 1 then path := cli.Positional[1] else path := cli.Opt('path', '');
  text := cli.Opt('text', '');
  outPng := cli.Opt('out', '');
  width := StrToIntDef(cli.Opt('width', '960'), 960);
  height := StrToIntDef(cli.Opt('height', '420'), 420);
  dark := LowerCase(Trim(cli.Opt('theme', 'light'))) = 'dark';
  ok := RenderPreview(path, text, outPng, width, height, dark, rr);
  if cli.JsonOut then
    begin
      s := '{"ok":' + LowerCase(BoolText(ok)) + ',"file":' + JsonQuote(rr.FileName) +
        ',"width":' + IntToStr(rr.Width) + ',"height":' + IntToStr(rr.Height) +
        ',"bytes":' + IntToStr(rr.Bytes) + ',"message":' + JsonQuote(rr.Message) + '}';
      Writeln(s);
    end
  else if ok then
    Writeln(Format('预览已生成: %s (%dx%d, %d bytes)', [rr.FileName, rr.Width, rr.Height, rr.Bytes]))
  else
    Writeln('预览失败: ', rr.Message);
  if ok then Result := 0 else Result := 1;
end;

function CmdPresetSave(cli: TCli): Integer;
var
  p: TFontPreset;
  err, name, desc, id, savedPath: string;
  sampled, ok: Boolean;
begin
  if not ResolvePresetFromCli(cli, p, err) then
    begin
      Writeln(ErrorJSON('UNKNOWN_PRESET', err));
      exit(1);
    end;
  ApplyOverrides(p, sampled, cli);
  if cli.Positional.Count > 1 then name := cli.Positional[1] else name := cli.Opt('name', '');
  if name = '' then name := p.Name;
  desc := cli.Opt('desc', '来自 zfontstudio-cli 保存的构建参数');
  id := cli.Opt('id', '');
  if id = '' then id := NormalizePresetId(name);
  p.Id := id;
  p.Name := name;
  p.Description := desc;
  p.Builtin := False;
  ok := SaveUserPreset(p, savedPath, err);
  if cli.JsonOut then
    begin
      if ok then
        Writeln('{"ok":true,"path":' + JsonQuote(savedPath) + ',"preset":' + PresetToJSON(p) + '}')
      else
        Writeln(ErrorJSON('SAVE_FAILED', err));
    end
  else if ok then
    Writeln('预设已保存: ', savedPath)
  else
    Writeln('保存失败: ', err);
  if ok then Result := 0 else Result := 1;
end;

function CmdSelfcheck(cli: TCli): Integer;
var
  text, js: string;
  ok: Boolean;
begin
  ok := Doctor('', False, text, js);
  if cli.JsonOut then
    Writeln(js)
  else
    Writeln(text);
  if ok then Result := 0 else Result := 1;
end;

var
  cli: TCli;
  cmd: string;
  rc: Integer;
begin
  SetMultiByteConversionCodePage(CP_UTF8);
  {$IFDEF MSWINDOWS}
  try SetConsoleOutputCP(65001); except end;
  {$ENDIF}
  cli := TCli.Create;
  try
    cli.ParseFromCmdLine;
    if cli.Positional.Count = 0 then
      begin
        PrintUsage;
        ExitCode := 0;
        Halt;
      end;
    cmd := LowerCase(cli.Positional[0]);
    if (cmd = 'help') or cli.HasOpt('help') then
      begin
        PrintUsage;
        rc := 0;
      end
    else if (cmd = 'version') or cli.HasOpt('version') then
      begin
        if cli.JsonOut then
          Writeln('{"name":' + JsonQuote(FSAppName) + ',"version":' + JsonQuote(FSAppVersion) + ',"engine_version":' + JsonQuote(FBAppVersion) + '}')
        else
          Writeln(FSAppName + ' ' + FSAppVersion + ' (engine ' + FBAppVersion + ')');
        rc := 0;
      end
    else if cmd = 'fonts' then rc := CmdFonts(cli)
    else if cmd = 'presets' then rc := CmdPresets(cli)
    else if cmd = 'plan' then rc := CmdPlan(cli)
    else if cmd = 'build' then rc := CmdBuild(cli)
    else if cmd = 'batch' then rc := CmdBatch(cli)
    else if cmd = 'inspect' then rc := CmdInspect(cli)
    else if cmd = 'scan' then rc := CmdScan(cli)
    else if cmd = 'preview' then rc := CmdPreview(cli)
    else if cmd = 'preset-save' then rc := CmdPresetSave(cli)
    else if cmd = 'selfcheck' then rc := CmdSelfcheck(cli)
    else if cmd = 'capabilities' then
      begin
        Writeln(CapabilitiesJSON);
        rc := 0;
      end
    else
      begin
        Writeln('未知命令: ', cmd);
        PrintUsage;
        rc := 1;
      end;
    ExitCode := rc;
  finally
    cli.Free;
  end;
end.