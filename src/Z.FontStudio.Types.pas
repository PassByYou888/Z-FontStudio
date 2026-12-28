{ Z-FontStudio - shared product types, presets and settings }

unit Z.FontStudio.Types;

{$DEFINE FPC_DELPHI_MODE}
{$I ..\dep\Z.Define.inc}
{$CODEPAGE UTF8}

interface

uses
  SysUtils, Z.FontBuilder.Types;

const
  FSAppName = 'Z-FontStudio';
  FSAppVersion = '1.2.0';
  FSDefaultOutputDir = 'fonts';
  FSDefaultSampleText = '字由心生 · 清晰如刻';

type
  TFontPreset = record
    Id: string;
    Name: string;
    Description: string;
    Builtin: Boolean;
    FontSize: Integer;
    Antialias: Boolean;
    Beautify: Boolean;
    Bold: Boolean;
    Italic: Boolean;
    CharsetCore: Boolean;     { Chinese Simplified + Traditional mode }
    CharsetASCII: Boolean;    { pure English mode (ASCII 95) }
    CharsetGBK: Boolean;      { legacy GBK compatibility mode }
    CharsetFULL: Boolean;     { ALL BMP text mode }
    CharsetEmoji: Boolean;    { independent BMP emoji/symbol switch }
    QuickSample: Boolean;
  end;

  TFontPresetArray = array of TFontPreset;

  TStudioSettings = record
    ThemeDark: Boolean;
    OutputDir: string;
    LastFont: string;
    LastPresetId: string;
  end;

function DefaultPreset: TFontPreset;
function BuiltinPresets: TFontPresetArray;
function FindBuiltinPreset(const id: string; out p: TFontPreset): Boolean;
function PresetOption(const fontName: string; const p: TFontPreset): TFontBuildOption;
function PresetCharsetMode(const p: TFontPreset): string;
function PresetCharsetLabel(const p: TFontPreset): string;
function PresetSummary(const p: TFontPreset): string;
function CharsetModeDefaultEmoji(const mode: string): Boolean;
function DefaultStudioSettings: TStudioSettings;
function MakePresetFromOption(const id, name, desc: string; const opt: TFontBuildOption; quickSample: Boolean): TFontPreset;
function NormalizePresetId(const raw: string): string;
procedure PresetSetCharsetMode(var p: TFontPreset; const mode: string);
function PresetToJSON(const p: TFontPreset): string;
function PresetFromJSONText(const text: string; out p: TFontPreset; out err: string): Boolean;

implementation

uses
  Z.FontBuilder.JSON;

function NewPreset(const id, name, desc: string; size: Integer; aa, beautify, bold, italic, core, ascii_, gbk, full_, emoji, quick: Boolean): TFontPreset;
begin
  Result.Id := id;
  Result.Name := name;
  Result.Description := desc;
  Result.Builtin := True;
  Result.FontSize := size;
  Result.Antialias := aa;
  Result.Beautify := beautify;
  Result.Bold := bold;
  Result.Italic := italic;
  Result.CharsetCore := core;
  Result.CharsetASCII := ascii_;
  Result.CharsetGBK := gbk;
  Result.CharsetFULL := full_;
  Result.CharsetEmoji := emoji;
  Result.QuickSample := quick;
end;

function BuiltinPresets: TFontPresetArray;
begin
  SetLength(Result, 9);
  Result[0] := NewPreset('core-sharp-36', '中文简繁 锐利标准',
    '36 pt · AA + 锐利美化 · 中文简体+繁体、中文符号、英文与符号、BMP Emoji',
    36, True, True, False, False, True, False, False, False, True, False);
  Result[1] := NewPreset('core-sharp-28', '中文简繁 小字清晰',
    '28 pt · AA + 锐利美化 · 适合正文与小字标签，线性采样后依然清晰',
    28, True, True, False, False, True, False, False, False, True, False);
  Result[2] := NewPreset('core-bold-48', '中文简繁 标题粗体',
    '48 pt · 粗体 + AA + 锐利美化 · 适合大标题和展示文字',
    48, True, True, True, False, True, False, False, False, True, False);
  Result[3] := NewPreset('core-italic-32', '中文简繁 斜体强调',
    '32 pt · 斜体 + AA + 锐利美化 · 适合强调与引用文字',
    32, True, True, False, True, True, False, False, False, True, False);
  Result[4] := NewPreset('english-sharp-28', '纯英文 锐利 28',
    '28 pt · AA + 锐利美化 · 仅 95 个英文可打印字符（无 Emoji，体积最小）',
    28, True, True, False, False, False, True, False, False, False, False);
  Result[5] := NewPreset('all-sharp-28', '全部字体 锐利 28',
    '28 pt · AA + 锐利美化 · 全 BMP 文字（中/英/日/梵/韩等）与 BMP Emoji',
    28, True, True, False, False, False, False, False, True, True, False);
  Result[6] := NewPreset('core-noemoji-32', '中文简繁 无 Emoji',
    '32 pt · AA + 锐利美化 · 中文简体+繁体、中文符号、英文与符号，不含 Emoji',
    32, True, True, False, False, True, False, False, False, False, False);
  Result[7] := NewPreset('sample-ascii-28', '快速示例 ASCII 95',
    '28 pt · 仅 95 个可打印 ASCII · 用于快速冒烟与链路验证',
    28, True, True, False, False, False, True, False, False, False, True);
  Result[8] := NewPreset('classic-gbk-32', '经典 GBK 兼容',
    '32 pt · 旧 AA 管线（无锐利美化）· GBK 宽字符集兼容档',
    32, True, False, False, False, False, False, True, False, False, False);
end;

function DefaultPreset: TFontPreset;
begin
  Result := BuiltinPresets[0];
end;

function CharsetModeDefaultEmoji(const mode: string): Boolean;
var
  m: string;
begin
  m := LowerCase(Trim(mode));
  Result := not ((m = 'english') or (m = 'en') or (m = 'ascii') or
    (m = 'gbk') or (m = 'sample'));
end;

function FindBuiltinPreset(const id: string; out p: TFontPreset): Boolean;
var
  arr: TFontPresetArray;
  i: Integer;
  key: string;
begin
  arr := BuiltinPresets;
  key := LowerCase(Trim(id));
  for i := 0 to Length(arr) - 1 do
    if LowerCase(arr[i].Id) = key then
      begin
        p := arr[i];
        exit(True);
      end;
  p := DefaultPreset;
  Result := False;
end;

function PresetOption(const fontName: string; const p: TFontPreset): TFontBuildOption;
begin
  Result := MakeFontBuildOptionEx2(fontName, p.FontSize, p.Antialias, p.Beautify, p.Bold, p.Italic,
    p.CharsetASCII, p.CharsetCore, p.CharsetGBK, p.CharsetFULL, p.CharsetEmoji);
end;

function PresetCharsetMode(const p: TFontPreset): string;
begin
  if p.QuickSample then
    Result := 'sample'
  else if p.CharsetCore then
    Result := 'chinese'
  else if p.CharsetASCII and (not p.CharsetGBK) and (not p.CharsetFULL) then
    Result := 'english'
  else if p.CharsetGBK and (not p.CharsetFULL) then
    Result := 'gbk'
  else if p.CharsetFULL then
    Result := 'all'
  else
    Result := 'chinese';
end;

function PresetCharsetLabel(const p: TFontPreset): string;
var
  e: string;
begin
  if p.QuickSample then
    begin
      Result := '示例 · ASCII 95（冒烟验证）';
      exit;
    end;
  if p.CharsetEmoji then e := ' · 含 Emoji' else e := ' · 无 Emoji';
  if p.CharsetCore then
    Result := '中文简繁 · 简繁汉字/英文/符号' + e
  else if p.CharsetASCII and (not p.CharsetGBK) and (not p.CharsetFULL) then
    Result := '纯英文 · ASCII 95' + e
  else if p.CharsetGBK and (not p.CharsetFULL) then
    Result := 'GBK · 经典宽字符集' + e
  else if p.CharsetFULL then
    Result := '全部字体 · 全 BMP（中/英/日/梵/韩）' + e
  else
    Result := '自定义字符集' + e;
end;

function PresetSummary(const p: TFontPreset): string;
var
  s: string;
begin
  s := Format('%d pt', [p.FontSize]);
  if p.Antialias then
    begin
      s := s + ' · AA';
      if p.Beautify then
        s := s + ' + 锐利美化'
      else
        s := s + '（旧管线）';
    end
  else
    s := s + ' · 无 AA（像素）';
  if p.Bold then s := s + ' · 粗体';
  if p.Italic then s := s + ' · 斜体';
  s := s + ' · ' + PresetCharsetLabel(p);
  Result := s;
end;

function DefaultStudioSettings: TStudioSettings;
begin
  Result.ThemeDark := False;
  Result.OutputDir := FSDefaultOutputDir;
  Result.LastFont := 'Microsoft YaHei UI';
  Result.LastPresetId := 'core-sharp-36';
end;

function MakePresetFromOption(const id, name, desc: string; const opt: TFontBuildOption; quickSample: Boolean): TFontPreset;
begin
  Result.Id := NormalizePresetId(id);
  Result.Name := Trim(name);
  if Result.Name = '' then Result.Name := '自定义预设';
  Result.Description := Trim(desc);
  if Result.Description = '' then Result.Description := '用户保存的字体构建参数';
  Result.Builtin := False;
  Result.FontSize := opt.FontSize;
  Result.Antialias := opt.Antialias;
  Result.Beautify := opt.Beautify;
  Result.Bold := opt.Bold;
  Result.Italic := opt.Italic;
  Result.CharsetCore := opt.CharsetCore;
  Result.CharsetASCII := opt.CharsetASCII;
  Result.CharsetGBK := opt.CharsetGBK;
  Result.CharsetFULL := opt.CharsetFULL;
  Result.CharsetEmoji := opt.CharsetEmoji;
  Result.QuickSample := quickSample;
  if Result.QuickSample then
    begin
      Result.CharsetCore := False;
      Result.CharsetASCII := True;
      Result.CharsetGBK := False;
      Result.CharsetFULL := False;
      Result.CharsetEmoji := False;
    end;
end;

function NormalizePresetId(const raw: string): string;
var
  s, r: string;
  i: Integer;
  c: Char;
begin
  s := LowerCase(Trim(raw));
  r := '';
  for i := 1 to Length(s) do
    begin
      c := s[i];
      if (c in ['a'..'z', '0'..'9', '-', '_']) then
        r := r + c
      else if (c = ' ') and (r <> '') and (r[Length(r)] <> '-') then
        r := r + '-';
    end;
  while (Length(r) > 0) and (r[Length(r)] = '-') do
    Delete(r, Length(r), 1);
  while (Length(r) > 0) and (r[1] = '-') do
    Delete(r, 1, 1);
  if r = '' then
    r := 'user-' + FormatDateTime('yyyymmdd-hhnnss', Now);
  Result := r;
end;

procedure PresetSetCharsetMode(var p: TFontPreset; const mode: string);
var
  m: string;
begin
  m := LowerCase(Trim(mode));
  p.CharsetCore := False;
  p.CharsetASCII := False;
  p.CharsetGBK := False;
  p.CharsetFULL := False;
  p.QuickSample := False;
  if (m = 'sample') then
    begin
      p.QuickSample := True;
      p.CharsetASCII := True;
    end
  else if (m = 'english') or (m = 'en') or (m = 'ascii') then
    p.CharsetASCII := True
  else if (m = 'all') or (m = 'full') then
    p.CharsetFULL := True
  else if m = 'gbk' then
    p.CharsetGBK := True
  else
    begin
      { chinese / core / cn / zh / simplified / traditional and unknown fallback }
      p.CharsetCore := True;
    end;
  p.CharsetEmoji := CharsetModeDefaultEmoji(m);
end;

function PresetToJSON(const p: TFontPreset): string;
begin
  Result := '{"id":' + JsonQuote(p.Id) +
    ',"name":' + JsonQuote(p.Name) +
    ',"description":' + JsonQuote(p.Description) +
    ',"builtin":' + LowerCase(BoolText(p.Builtin)) +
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
    ',"charset_label":' + JsonQuote(PresetCharsetLabel(p)) +
    ',"summary":' + JsonQuote(PresetSummary(p)) + '}';
end;

function PresetFromJSONText(const text: string; out p: TFontPreset; out err: string): Boolean;
var
  v: TJValue;
  hasFlags: Boolean;
begin
  Result := False;
  p := DefaultPreset;
  err := '';
  if not ParseJSON(text, v, err) then exit;
  try
    if (v = nil) or (v.Kind <> jkObject) then
      begin
        err := 'preset JSON is not an object';
        exit;
      end;
    p.Id := NormalizePresetId(v.GetStr('id', ''));
    p.Name := v.GetStr('name', '');
    if Trim(p.Name) = '' then p.Name := '自定义预设';
    p.Description := v.GetStr('description', '');
    p.Builtin := False;
    p.FontSize := v.GetInt('size', FBDefaultSize);
    if p.FontSize < FBMinSize then p.FontSize := FBMinSize;
    if p.FontSize > FBMaxSize then p.FontSize := FBMaxSize;
    p.Antialias := v.GetBool('aa', True);
    p.Beautify := v.GetBool('beautify', True);
    p.Bold := v.GetBool('bold', False);
    p.Italic := v.GetBool('italic', False);
    hasFlags := v.Has('core') or v.Has('ascii') or v.Has('gbk') or v.Has('full');
    if hasFlags then
      begin
        p.CharsetCore := v.GetBool('core', True);
        p.CharsetASCII := v.GetBool('ascii', False);
        p.CharsetGBK := v.GetBool('gbk', False);
        p.CharsetFULL := v.GetBool('full', False);
        p.CharsetEmoji := v.GetBool('emoji', p.CharsetCore or p.CharsetFULL);
      end
    else
      begin
        PresetSetCharsetMode(p, v.GetStr('charset', 'chinese'));
        if v.Has('emoji') then
          p.CharsetEmoji := v.GetBool('emoji', p.CharsetEmoji);
      end;
    p.QuickSample := v.GetBool('quick_sample', False);
    if p.QuickSample then
      begin
        p.CharsetCore := False;
        p.CharsetASCII := True;
        p.CharsetGBK := False;
        p.CharsetFULL := False;
        p.CharsetEmoji := False;
      end;
    if OptionCharsetCount(PresetOption('probe', p)) = 0 then
      begin
        p.CharsetCore := True;
        p.CharsetEmoji := True;
      end;
    Result := True;
  finally
    v.Free;
  end;
end;

end.