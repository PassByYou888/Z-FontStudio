{ Z-FontStudio - service layer shared by CLI, MCP and LCL UI }

unit Z.FontStudio.Service;

{$DEFINE FPC_DELPHI_MODE}
{$I ..\dep\Z.Define.inc}
{$CODEPAGE UTF8}

interface

uses
  {$IFDEF MSWINDOWS}Windows,{$ENDIF}
  SysUtils, Classes, DateUtils, Math, StrUtils,
  Z.Core, Z.PascalStrings, Z.UPascalStrings, Z.Geometry2D, Z.MemoryRaster,
  Z.FontBuilder.Types, Z.FontBuilder.Charset, Z.FontBuilder.Core, Z.FontBuilder.JSON,
  Z.FontStudio.Types;

type
  TFSAssetInfo = record
    OK: Boolean;
    FileName: string;
    ZFontPath: string;
    FontInfo: string;
    FontSize: Integer;
    GlyphCount: Integer;
    RequestedGlyphs: Integer;
    AtlasW: Integer;
    AtlasH: Integer;
    ByteSize: Int64;
    Message: string;
    Skipped: Boolean;
  end;

  TFSAssetArray = array of TFSAssetInfo;

  TFSRenderResult = record
    OK: Boolean;
    FileName: string;
    Width: Integer;
    Height: Integer;
    Bytes: Int64;
    Message: string;
  end;

function ConfigDir: string;
function SettingsPath: string;
function UserPresetsDir: string;
function LoadSettings: TStudioSettings;
procedure SaveSettings(const s: TStudioSettings);
function LoadUserPresets: TFontPresetArray;
function AllPresets: TFontPresetArray;
function FindPreset(const id: string; out p: TFontPreset): Boolean;
function SaveUserPreset(p: TFontPreset; out savedPath, err: string): Boolean;
function ResolveOutputDir(const dir, baseDir: string): string;
function TargetFontPath(const fontName: string; const p: TFontPreset; const outDir: string): string;
function PlanBuildJSON(const fontName: string; const p: TFontPreset; const outDir: string): string;
function BuildWithPreset(const fontName: string; const p: TFontPreset; const outDir: string; overwrite: Boolean; out asset: TFSAssetInfo; out elapsedMs: Int64): Boolean;
function InspectAsset(const path: string): TFSAssetInfo;
function ScanLibrary(const dir: string; out assets: TFSAssetArray; out err: string): Boolean;
function AssetJSON(const a: TFSAssetInfo; elapsedMs: Int64): string;
function RenderPreview(const zfontPath, text, outPng: string; width, height: Integer; dark: Boolean; out rr: TFSRenderResult): Boolean;
function Doctor(const workDir: string; skipFontList: Boolean; out textReport, jsonReport: string): Boolean;
function CapabilitiesJSON: string;
function UserPresetsJSON: string;
function ScanLibraryJSON(const dir: string): string;
function ErrorJSON(const code, msg: string): string;

implementation

procedure SplitLines(const text: string; dst: TStrings);
var
  s: string;
begin
  dst.Clear;
  s := StringReplace(text, #13#10, #10, [rfReplaceAll]);
  s := StringReplace(s, #13, #10, [rfReplaceAll]);
  dst.Text := s;
  if (dst.Count = 0) then dst.Add('');
end;

function ConfigDir: string;
var
  base: string;
begin
  base := Trim(GetEnvironmentVariable('LOCALAPPDATA'));
  if base = '' then
    base := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + '.zfontstudio'
  else
    base := IncludeTrailingPathDelimiter(base) + 'Z-FontStudio';
  Result := IncludeTrailingPathDelimiter(base);
end;

function SettingsPath: string;
begin
  Result := IncludeTrailingPathDelimiter(ConfigDir) + 'settings.json';
end;

function UserPresetsDir: string;
begin
  Result := IncludeTrailingPathDelimiter(ConfigDir) + 'presets';
end;

function LoadSettings: TStudioSettings;
var
  sl: TStringList;
  v: TJValue;
  err: string;
begin
  Result := DefaultStudioSettings;
  if not FileExists(SettingsPath) then exit;
  sl := TStringList.Create;
  try
    try
      sl.LoadFromFile(SettingsPath);
      if not ParseJSON(sl.Text, v, err) then exit;
      try
        if (v = nil) or (v.Kind <> jkObject) then exit;
        Result.ThemeDark := v.GetBool('theme_dark', False);
        Result.OutputDir := v.GetStr('output_dir', FSDefaultOutputDir);
        if Trim(Result.OutputDir) = '' then Result.OutputDir := FSDefaultOutputDir;
        Result.LastFont := v.GetStr('last_font', Result.LastFont);
        Result.LastPresetId := v.GetStr('last_preset', Result.LastPresetId);
        if Trim(Result.LastPresetId) = '' then Result.LastPresetId := 'core-sharp-36';
      finally
        v.Free;
      end;
    except
      Result := DefaultStudioSettings;
    end;
  finally
    sl.Free;
  end;
end;

procedure SaveSettings(const s: TStudioSettings);
var
  txt: string;
  sl: TStringList;
begin
  try
    ForceDirectories(ConfigDir);
    txt := '{"theme_dark":' + LowerCase(BoolText(s.ThemeDark)) +
      ',"output_dir":' + JsonQuote(s.OutputDir) +
      ',"last_font":' + JsonQuote(s.LastFont) +
      ',"last_preset":' + JsonQuote(s.LastPresetId) + '}';
    sl := TStringList.Create;
    try
      sl.Text := txt;
      sl.SaveToFile(SettingsPath);
    finally
      sl.Free;
    end;
  except
    { settings are best-effort; read-only config folders must not break the tool }
  end;
end;

function CompareFileNameText(List: TStringList; Index1, Index2: Integer): Integer;
begin
  Result := CompareText(List[Index1], List[Index2]);
end;

{ Enumerate matching files in one directory without relying on locale-aware
  TStringList.Sorted; the result is ASCII-case-insensitive sorted. }
function ListFilesByExt(const dir, mask: string): TStringList;
var
{$IFDEF MSWINDOWS}
  h: THandle;
  fd: Windows.TWin32FindDataW;
  pat: WideString;
{$ENDIF}
  sr: TSearchRec;
begin
  Result := TStringList.Create;
  Result.Sorted := False;
  Result.Duplicates := dupAccept;
{$IFDEF MSWINDOWS}
  pat := WideString(IncludeTrailingPathDelimiter(dir) + mask);
  h := Windows.FindFirstFileW(PWideChar(pat), fd);
  if h <> Windows.INVALID_HANDLE_VALUE then
    begin
      repeat
        if (fd.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) = 0 then
          Result.Add(IncludeTrailingPathDelimiter(dir) + string(WideString(fd.cFileName)));
      until not Windows.FindNextFileW(h, fd);
      Windows.FindClose(h);
    end;
{$ELSE}
  if FindFirst(IncludeTrailingPathDelimiter(dir) + mask, faAnyFile, sr) = 0 then
    begin
      repeat
        if (sr.Attr and faDirectory) = 0 then
          Result.Add(IncludeTrailingPathDelimiter(dir) + sr.Name);
      until FindNext(sr) <> 0;
      FindClose(sr);
    end;
{$ENDIF}
  Result.CustomSort(@CompareFileNameText);
end;

function LoadUserPresets: TFontPresetArray;
var
  dir, err: string;
  sl, files: TStringList;
  i: Integer;
  p: TFontPreset;
  bp: TFontPreset;
begin
  SetLength(Result, 0);
  dir := UserPresetsDir;
  if not DirectoryExists(dir) then exit;
  files := ListFilesByExt(dir, '*.json');
  try
    sl := TStringList.Create;
    try
      for i := 0 to files.Count - 1 do
        begin
          try
            sl.LoadFromFile(files[i]);
            if PresetFromJSONText(sl.Text, p, err) then
              begin
                if FindBuiltinPreset(p.Id, bp) then
                  p.Id := 'user-' + p.Id;
                if not FileExists(IncludeTrailingPathDelimiter(dir) + p.Id + '.json') then
                  p.Id := ChangeFileExt(ExtractFileName(files[i]), '');
                p.Builtin := False;
                SetLength(Result, Length(Result) + 1);
                Result[Length(Result) - 1] := p;
              end;
          except
            { skip malformed preset file }
          end;
        end;
    finally
      sl.Free;
    end;
  finally
    files.Free;
  end;
end;

function AllPresets: TFontPresetArray;
var
  b, u: TFontPresetArray;
  i, n: Integer;
begin
  b := BuiltinPresets;
  u := LoadUserPresets;
  n := Length(b) + Length(u);
  SetLength(Result, n);
  for i := 0 to Length(b) - 1 do Result[i] := b[i];
  for i := 0 to Length(u) - 1 do Result[Length(b) + i] := u[i];
end;

function FindPreset(const id: string; out p: TFontPreset): Boolean;
var
  key: string;
  u: TFontPresetArray;
  i: Integer;
begin
  key := LowerCase(Trim(id));
  if (key = '') or (key = 'default') then
    begin
      p := DefaultPreset;
      exit(True);
    end;
  if FindBuiltinPreset(key, p) then exit(True);
  u := LoadUserPresets;
  for i := 0 to Length(u) - 1 do
    if LowerCase(u[i].Id) = key then
      begin
        p := u[i];
        exit(True);
      end;
  p := DefaultPreset;
  Result := False;
end;

function SaveUserPreset(p: TFontPreset; out savedPath, err: string): Boolean;
var
  bp: TFontPreset;
  id: string;
  sl: TStringList;
begin
  Result := False;
  savedPath := '';
  err := '';
  try
    id := NormalizePresetId(p.Id);
    if FindBuiltinPreset(id, bp) then id := 'user-' + id;
    p.Id := id;
    p.Builtin := False;
    if Trim(p.Name) = '' then p.Name := '自定义预设';
    if Trim(p.Description) = '' then p.Description := '用户保存的字体构建参数';
    if p.FontSize < FBMinSize then p.FontSize := FBMinSize;
    if p.FontSize > FBMaxSize then p.FontSize := FBMaxSize;
    if OptionCharsetCount(PresetOption('probe', p)) = 0 then
      begin
        p.CharsetCore := True;
        p.CharsetEmoji := True;
        p.QuickSample := False;
      end;
    ForceDirectories(UserPresetsDir);
    savedPath := IncludeTrailingPathDelimiter(UserPresetsDir) + p.Id + '.json';
    sl := TStringList.Create;
    try
      sl.Text := PresetToJSON(p);
      sl.SaveToFile(savedPath);
    finally
      sl.Free;
    end;
    Result := True;
  except
    on E: Exception do
      begin
        err := E.Message;
        Result := False;
      end;
  end;
end;

function IsAbsPath(const p: string): Boolean;
begin
  Result := (Length(p) >= 2) and (p[2] = ':');
  if not Result then
    Result := (Length(p) >= 2) and ((p[1] = '\') or (p[1] = '/')) and ((p[2] = '\') or (p[2] = '/'));
  if (not Result) and (Length(p) > 0) and ((p[1] = '\') or (p[1] = '/')) then
    Result := True;
end;

function ResolveOutputDir(const dir, baseDir: string): string;
var
  d, b: string;
begin
  d := Trim(dir);
  if d = '' then d := FSDefaultOutputDir;
  if IsAbsPath(d) then
    Result := ExcludeTrailingPathDelimiter(ExpandFileName(d))
  else
    begin
      b := Trim(baseDir);
      if b = '' then b := GetCurrentDir;
      b := IncludeTrailingPathDelimiter(b);
      Result := ExcludeTrailingPathDelimiter(ExpandFileName(b + d));
    end;
end;

function TargetFontPath(const fontName: string; const p: TFontPreset; const outDir: string): string;
var
  opt: TFontBuildOption;
begin
  opt := PresetOption(fontName, p);
  Result := IncludeTrailingPathDelimiter(outDir) + MakeFontFileName(opt);
end;

function PlanBuildJSON(const fontName: string; const p: TFontPreset; const outDir: string): string;
var
  opt: TFontBuildOption;
  valid: Boolean;
  err, target: string;
  chars: Integer;
  exists_: Boolean;
begin
  opt := PresetOption(fontName, p);
  valid := OptionValid(opt);
  if valid then err := '' else err := OptionErrorText(opt);
  if p.QuickSample then
    chars := 95
  else
    begin
      chars := Length(GenerateCharListForOption(opt));
    end;
  target := TargetFontPath(fontName, p, outDir);
  exists_ := FileExists(target);
  Result := '{"ok":' + LowerCase(BoolText(valid)) +
    ',"valid":' + LowerCase(BoolText(valid)) +
    ',"error":' + JsonQuote(err) +
    ',"font":' + JsonQuote(fontName) +
    ',"preset_id":' + JsonQuote(p.Id) +
    ',"preset_name":' + JsonQuote(p.Name) +
    ',"size":' + IntToStr(p.FontSize) +
    ',"aa":' + LowerCase(BoolText(p.Antialias)) +
    ',"beautify":' + LowerCase(BoolText(p.Beautify)) +
    ',"bold":' + LowerCase(BoolText(p.Bold)) +
    ',"italic":' + LowerCase(BoolText(p.Italic)) +
    ',"core":' + LowerCase(BoolText(p.CharsetCore)) +
    ',"ascii":' + LowerCase(BoolText(p.CharsetASCII)) +
    ',"gbk":' + LowerCase(BoolText(p.CharsetGBK)) +
    ',"full":' + LowerCase(BoolText(p.CharsetFULL)) +
    ',"emoji":' + LowerCase(BoolText(p.CharsetEmoji)) +
    ',"quick_sample":' + LowerCase(BoolText(p.QuickSample)) +
    ',"charset":' + JsonQuote(PresetCharsetMode(p)) +
    ',"requested_chars":' + IntToStr(chars) +
    ',"target_name":' + JsonQuote(ExtractFileName(target)) +
    ',"target_path":' + JsonQuote(target) +
    ',"exists":' + LowerCase(BoolText(exists_)) + '}';
end;


function InspectAsset(const path: string): TFSAssetInfo;
var
  info, fullPath: string;
  fs, gc, aw, ah: Integer;
  srec: TSearchRec;
begin
  Result.OK := False;
  fullPath := path;
  if FileExists(fullPath) then fullPath := ExpandFileName(fullPath);
  Result.FileName := ExtractFileName(fullPath);
  Result.ZFontPath := fullPath;
  Result.FontInfo := '';
  Result.FontSize := 0;
  Result.GlyphCount := 0;
  Result.RequestedGlyphs := 0;
  Result.AtlasW := 0;
  Result.AtlasH := 0;
  Result.ByteSize := 0;
  Result.Message := '';
  Result.Skipped := False;
  if not FileExists(fullPath) then
    begin
      Result.Message := 'file not found';
      exit;
    end;
  if FindFirst(fullPath, faAnyFile, srec) = 0 then
    begin
      Result.ByteSize := srec.Size;
      FindClose(srec);
    end;
  if InspectZFontFile(fullPath, info, fs, gc, aw, ah) then
    begin
      Result.OK := True;
      Result.FontInfo := info;
      Result.FontSize := fs;
      Result.GlyphCount := gc;
      Result.AtlasW := aw;
      Result.AtlasH := ah;
      Result.Message := 'ok';
    end
  else
    Result.Message := 'cannot load .zFont';
end;

function AssetJSON(const a: TFSAssetInfo; elapsedMs: Int64): string;
begin
  Result := '{"ok":' + LowerCase(BoolText(a.OK)) +
    ',"file":' + JsonQuote(a.ZFontPath) +
    ',"name":' + JsonQuote(a.FileName) +
    ',"font_info":' + JsonQuote(a.FontInfo) +
    ',"font_size":' + IntToStr(a.FontSize) +
    ',"glyphs":' + IntToStr(a.GlyphCount) +
    ',"build_glyphs":' + IntToStr(a.RequestedGlyphs) +
    ',"atlas_w":' + IntToStr(a.AtlasW) +
    ',"atlas_h":' + IntToStr(a.AtlasH) +
    ',"bytes":' + IntToStr(a.ByteSize) +
    ',"skipped":' + LowerCase(BoolText(a.Skipped)) +
    ',"message":' + JsonQuote(a.Message);
  if elapsedMs >= 0 then
    Result := Result + ',"elapsed_ms":' + IntToStr(elapsedMs);
  Result := Result + '}';
end;

function BuildWithPreset(const fontName: string; const p: TFontPreset; const outDir: string; overwrite: Boolean; out asset: TFSAssetInfo; out elapsedMs: Int64): Boolean;
var
  opt: TFontBuildOption;
  res: TFontBuildResult;
  t0: TDateTime;
  ins: TFSAssetInfo;
begin
  asset.OK := False;
  asset.FileName := '';
  asset.ZFontPath := '';
  asset.FontInfo := '';
  asset.FontSize := 0;
  asset.GlyphCount := 0;
  asset.RequestedGlyphs := 0;
  asset.AtlasW := 0;
  asset.AtlasH := 0;
  asset.ByteSize := 0;
  asset.Message := '';
  asset.Skipped := False;
  elapsedMs := 0;
  opt := PresetOption(fontName, p);
  if not OptionValid(opt) then
    begin
      asset.Message := OptionErrorText(opt);
      exit(False);
    end;
  if not ForceDirectories(outDir) then
    begin
      asset.Message := 'cannot create output directory';
      exit(False);
    end;
  t0 := Now;
  try
    if p.QuickSample then
      Result := BuildFontFileFromChars(opt, GenerateVisibleAsciiChars, outDir, overwrite, res)
    else
      Result := BuildFontFile(opt, outDir, overwrite, res);
  except
    on E: Exception do
      begin
        asset.Message := E.Message;
        Result := False;
      end;
  end;
  elapsedMs := MilliSecondsBetween(Now, t0);
  asset.OK := Result;
  asset.ZFontPath := res.FileName;
  asset.FileName := ExtractFileName(res.FileName);
  asset.RequestedGlyphs := res.GlyphCount;
  asset.ByteSize := res.ByteSize;
  asset.Skipped := res.Skipped;
  asset.Message := res.Message;
  if Result and FileExists(res.FileName) then
    begin
      ins := InspectAsset(res.FileName);
      if ins.OK then
        begin
          asset.FontInfo := ins.FontInfo;
          asset.FontSize := ins.FontSize;
          asset.GlyphCount := ins.GlyphCount;
          asset.AtlasW := ins.AtlasW;
          asset.AtlasH := ins.AtlasH;
          asset.ByteSize := ins.ByteSize;
        end;
    end;
  Result := asset.OK;
end;

function ListZFontFiles(const dir: string): TStringList;
begin
  Result := ListFilesByExt(dir, '*.zFont');
end;

function ScanLibrary(const dir: string; out assets: TFSAssetArray; out err: string): Boolean;
var
  files: TStringList;
  i: Integer;
  a: TFSAssetInfo;
begin
  SetLength(assets, 0);
  err := '';
  Result := True;
  if not DirectoryExists(dir) then
    exit(True);
  files := ListZFontFiles(dir);
  try
    for i := 0 to files.Count - 1 do
      begin
        a := InspectAsset(files[i]);
        if a.OK then
          begin
            SetLength(assets, Length(assets) + 1);
            assets[Length(assets) - 1] := a;
          end;
      end;
  finally
    files.Free;
  end;
end;

function RenderPreview(const zfontPath, text, outPng: string; width, height: Integer; dark: Boolean; out rr: TFSRenderResult): Boolean;
const
  Samples: array[0..4] of string = (
    '字由心生 · 清晰如刻',
    'Z-FontStudio 字体工作台 0123456789',
    '中文符号：，。！？《》「」；英文：AaBbCc !@#$%&*()',
    'BMP Emoji：★☆♥♫☀☎✉❤☺✓✈←→↑↓⚡✨',
    'The quick brown fox jumps over the lazy dog.');
var
  fr: TFontRaster;
  canvas: TMRaster;
  bg, fg, muted, accent, bar: TRColor;
  outPath: string;
  x, y, lineH, size1, size2, i, maxLines: Integer;
  lines: TStringList;
  s: UnicodeString;
  f: TFileStream;
begin
  rr.OK := False;
  rr.FileName := '';
  rr.Width := 0;
  rr.Height := 0;
  rr.Bytes := 0;
  rr.Message := '';
  if (Trim(zfontPath) = '') or (not FileExists(zfontPath)) then
    begin
      rr.Message := 'zFont file not found';
      exit(False);
    end;
  if width <= 0 then width := 960;
  if height <= 0 then height := 420;
  if width < 320 then width := 320;
  if height < 140 then height := 140;
  if width > 4096 then width := 4096;
  if height > 4096 then height := 4096;
  outPath := Trim(outPng);
  if outPath = '' then
    outPath := ChangeFileExt(zfontPath, '.preview.png')
  else
    outPath := ExpandFileName(outPath);
  try
    if (ExtractFilePath(outPath) <> '') and (not ForceDirectories(ExtractFilePath(outPath))) then
      begin
        rr.Message := 'cannot create preview output directory';
        exit(False);
      end;
    fr := TFontRaster.Create;
    canvas := nil;
    lines := nil;
    try
      try
        fr.LoadFromFile(zfontPath);
      except
        on E: Exception do
          begin
            rr.Message := 'cannot load .zFont: ' + E.Message;
            exit(False);
          end;
      end;
      canvas := NewRaster();
      if dark then
        begin
          bg := RColor(11, 17, 32);
          fg := RColor(232, 239, 250);
          muted := RColor(148, 163, 184);
          accent := RColor(129, 140, 248);
          bar := RColor(23, 35, 60);
        end
      else
        begin
          bg := RColor(248, 250, 252);
          fg := RColor(15, 23, 42);
          muted := RColor(92, 107, 130);
          accent := RColor(67, 56, 202);
          bar := RColor(226, 232, 240);
        end;
      canvas.SetSize(width, height, bg);
      canvas.FillRect(0, 0, width, 8, accent);
      canvas.FillRect(0, height - 42, width, height - 41, bar);
      x := 48;
      y := 42;
      lineH := Max(34, (height - 96) div 6);
      size1 := Max(22, Min(44, width div 16));
      size2 := Max(16, Min(26, width div 32));
      lines := TStringList.Create;
      if Trim(text) = '' then
        begin
          for i := Low(Samples) to High(Samples) do
            lines.Add(Samples[i]);
        end
      else
        SplitLines(text, lines);
      maxLines := Max(1, (height - 92) div lineH);
      for i := 0 to lines.Count - 1 do
        begin
          if i >= maxLines then break;
          s := UTF8Decode(lines[i]);
          if i = 0 then
            fr.DrawText(s, canvas, x, y, size1, fg)
          else
            fr.DrawText(s, canvas, x, y, size2, fg);
          Inc(y, lineH);
        end;
      s := UTF8Decode('TFontRaster 实际渲染 · FontInfo: ' + fr.FontInfo.Text);
      fr.DrawText(s, canvas, 48, height - 31, 15, accent);
      canvas.SaveToFile(outPath);
      rr.OK := True;
      rr.FileName := outPath;
      rr.Width := width;
      rr.Height := height;
      try
        f := TFileStream.Create(outPath, fmOpenRead or fmShareDenyNone);
        try
          rr.Bytes := f.Size;
        finally
          f.Free;
        end;
      except
        rr.Bytes := 0;
      end;
      rr.Message := 'ok';
      Result := True;
    finally
      if lines <> nil then lines.Free;
      if canvas <> nil then disposeObject(canvas);
      fr.Free;
    end;
  except
    on E: Exception do
      begin
        rr.OK := False;
        rr.Message := E.Message;
        Result := False;
      end;
  end;
end;

function CapabilitiesJSON: string;
begin
  Result := '{"ok":true,"name":' + JsonQuote(FSAppName) +
    ',"version":' + JsonQuote(FSAppVersion) +
    ',"engine_version":' + JsonQuote(FBAppVersion) +
    ',"platform":"Windows x64 GDI"' +
    ',"features":["font_build","batch_build","font_scan","zfont_inspect","zfont_preview_render","presets","mcp","cli","lcl_ui","charset_chinese_simplified_traditional","charset_english","charset_all_bmp","emoji_toggle"]}';
end;

function UserPresetsJSON: string;
var
  arr: TFontPresetArray;
  i: Integer;
begin
  arr := LoadUserPresets;
  Result := '[';
  for i := 0 to Length(arr) - 1 do
    begin
      if i > 0 then Result := Result + ',';
      Result := Result + PresetToJSON(arr[i]);
    end;
  Result := Result + ']';
end;

function ScanLibraryJSON(const dir: string): string;
var
  assets: TFSAssetArray;
  err: string;
  ok: Boolean;
  i: Integer;
begin
  ok := ScanLibrary(dir, assets, err);
  Result := '{"ok":' + LowerCase(BoolText(ok)) +
    ',"dir":' + JsonQuote(dir) +
    ',"count":' + IntToStr(Length(assets)) +
    ',"error":' + JsonQuote(err) +
    ',"assets":[';
  for i := 0 to Length(assets) - 1 do
    begin
      if i > 0 then Result := Result + ',';
      Result := Result + AssetJSON(assets[i], -1);
    end;
  Result := Result + ']}';
end;

function ErrorJSON(const code, msg: string): string;
begin
  Result := '{"ok":false,"error":{"code":' + JsonQuote(code) + ',"message":' + JsonQuote(msg) + '}}';
end;

function Doctor(const workDir: string; skipFontList: Boolean; out textReport, jsonReport: string): Boolean;
var
  dir, fontName, pngPath, info, err, target: string;
  fonts: TStringList;
  p: TFontPreset;
  a: TFSAssetInfo;
  rr: TFSRenderResult;
  elapsed: Int64;
  fontsCount: Integer;
  buildOK, inspectOK, previewOK, pass: Boolean;
  sl: TStringList;
begin
  Result := False;
  textReport := '';
  jsonReport := '{}';
  sl := TStringList.Create;
  try
    dir := IncludeTrailingPathDelimiter(Trim(workDir));
    if Trim(workDir) = '' then
      dir := IncludeTrailingPathDelimiter(GetTempDir) + 'zfontstudio_doctor';
    ForceDirectories(dir);
    fontName := 'Tahoma';
    fontsCount := 0;
    if not skipFontList then
      begin
        fonts := TStringList.Create;
        try
          ListSystemFonts('', fonts);
          fontsCount := fonts.Count;
          if fonts.Count > 0 then
            begin
              if fonts.IndexOf('Tahoma') < 0 then
                fontName := fonts[0];
            end;
        finally
          fonts.Free;
        end;
      end;
    p := DefaultPreset;
    p.Id := 'doctor-probe';
    p.Name := 'doctor probe';
    p.FontSize := 24;
    p.CharsetCore := False;
    p.CharsetASCII := True;
    p.CharsetGBK := False;
    p.CharsetFULL := False;
    p.CharsetEmoji := False;
    p.QuickSample := True;
    buildOK := BuildWithPreset(fontName, p, dir, True, a, elapsed);
    inspectOK := False;
    previewOK := False;
    if buildOK then
      begin
        inspectOK := InspectZFontFile(a.ZFontPath, info, a.FontSize, a.GlyphCount, a.AtlasW, a.AtlasH);
        pngPath := IncludeTrailingPathDelimiter(dir) + 'doctor_preview.png';
        previewOK := RenderPreview(a.ZFontPath, '', pngPath, 640, 260, False, rr);
      end
    else
      info := a.Message;
    pass := buildOK and inspectOK and previewOK and (a.ByteSize > 100) and ((fontsCount > 0) or skipFontList);
    textReport := FSAppName + ' ' + FSAppVersion + ' doctor' + #13#10 +
      '  font: ' + fontName + #13#10 +
      '  build: ' + LowerCase(BoolText(buildOK)) + ' glyphs=' + IntToStr(a.RequestedGlyphs) +
      ' file_bytes=' + IntToStr(a.ByteSize) + #13#10 +
      '  inspect: ' + LowerCase(BoolText(inspectOK)) + ' info=' + info +
      ' size=' + IntToStr(a.FontSize) + ' glyphs=' + IntToStr(a.GlyphCount) +
      ' atlas=' + IntToStr(a.AtlasW) + 'x' + IntToStr(a.AtlasH) + #13#10 +
      '  preview: ' + LowerCase(BoolText(previewOK)) + ' png_bytes=' + IntToStr(rr.Bytes) + #13#10 +
      '  fonts_count: ' + IntToStr(fontsCount) + #13#10 +
      '  result: ' + IfThen(pass, 'PASS', 'FAIL');
    jsonReport := '{"ok":' + LowerCase(BoolText(pass)) +
      ',"name":' + JsonQuote(FSAppName) +
      ',"version":' + JsonQuote(FSAppVersion) +
      ',"engine_version":' + JsonQuote(FBAppVersion) +
      ',"font":' + JsonQuote(fontName) +
      ',"fonts_count":' + IntToStr(fontsCount) +
      ',"build_ok":' + LowerCase(BoolText(buildOK)) +
      ',"inspect_ok":' + LowerCase(BoolText(inspectOK)) +
      ',"preview_ok":' + LowerCase(BoolText(previewOK)) +
      ',"glyphs":' + IntToStr(a.GlyphCount) +
      ',"build_glyphs":' + IntToStr(a.RequestedGlyphs) +
      ',"file_bytes":' + IntToStr(a.ByteSize) +
      ',"preview_bytes":' + IntToStr(rr.Bytes) +
      ',"font_info":' + JsonQuote(info) +
      ',"selfcheck":' + JsonQuote(IfThen(pass, 'PASS', 'FAIL')) + '}';
    Result := pass;
    { clean temporary probe artifacts }
    try
      if buildOK and FileExists(a.ZFontPath) then DeleteFile(a.ZFontPath);
      if previewOK and FileExists(rr.FileName) then DeleteFile(rr.FileName);
      RemoveDir(dir);
    except
      { cleanup is best-effort }
    end;
  finally
    sl.Free;
  end;
end;

end.