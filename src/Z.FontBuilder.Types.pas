{ Z-FontBuilder - shared option record, validation and file naming }

unit Z.FontBuilder.Types;

{$DEFINE FPC_DELPHI_MODE}
{$I ..\dep\Z.Define.inc}

interface

uses
  SysUtils;

const
  FBAppName = 'Z-FontBuilder';
  FBAppVersion = '1.1.1';
  FBFontExt = '.zFont';
  FBMinSize = 4;
  FBMaxSize = 512;
  FBDefaultSize = 36;

type
  { All switches of one font build.

    Antialias  : 4x supersampled GDI glyph -> grayscale coverage cell.
    Beautify   : with Antialias on, rebuild the glyph with an exact 4x4 box
                 downsample and a crisp S-curve instead of the legacy blur
                 chain (Antialias32 + bilinear Scale).  The result keeps the
                 anti-aliased edge but removes the grey halo that made old AA
                 fonts look foggy once sampled linearly.  On by default.
    CharsetCore: curated text charset - printable ASCII (English letters,
                 digits, punctuation), GBK Chinese hanzi, Chinese punctuation
                 and full-width symbols, plus BMP emoji symbols.  Other
                 scripts (kana, hangul, Greek, Cyrillic, ...) are omitted.
    CharsetASCII / CharsetGBK / CharsetFULL : legacy 8-argument command line flags
                 preserved for batch compatibility. }
  TFontBuildOption = record
    FontName: string;
    FontSize: Integer;
    Antialias: Boolean;
    Beautify: Boolean;
    Bold: Boolean;
    Italic: Boolean;
    CharsetASCII: Boolean;
    CharsetCore: Boolean;
    CharsetGBK: Boolean;
    CharsetFULL: Boolean;
  end;

  TFontBuildResult = record
    OK: Boolean;
    Skipped: Boolean;
    FileName: string;
    GlyphCount: Integer;
    ByteSize: Int64;
    Message: string;
  end;

function DefaultFontBuildOption: TFontBuildOption;
function MakeFontBuildOption(const fontName: string; size: Integer; aa, bold, italic, ascii_, gbk_, full_: Boolean): TFontBuildOption;
function MakeFontBuildOptionEx(const fontName: string; size: Integer; aa, beautify, bold, italic, ascii_, core_, gbk_, full_: Boolean): TFontBuildOption;
function OptionValid(const opt: TFontBuildOption): Boolean;
function OptionErrorText(const opt: TFontBuildOption): string;
function OptionCharsetCount(const opt: TFontBuildOption): Integer;
function MakeFontFileName(const opt: TFontBuildOption): string;
function OptionToText(const opt: TFontBuildOption): string;
function ParseBoolText(const s: string; def: Boolean): Boolean;
function BoolText(v: Boolean): string;

implementation

function DefaultFontBuildOption: TFontBuildOption;
begin
  Result.FontName := '';
  Result.FontSize := FBDefaultSize;
  Result.Antialias := True;
  Result.Beautify := True;
  Result.Bold := False;
  Result.Italic := False;
  Result.CharsetASCII := False;
  Result.CharsetCore := True;
  Result.CharsetGBK := False;
  Result.CharsetFULL := False;
end;

function MakeFontBuildOptionEx(const fontName: string; size: Integer; aa, beautify, bold, italic, ascii_, core_, gbk_, full_: Boolean): TFontBuildOption;
begin
  Result.FontName := fontName;
  Result.FontSize := size;
  Result.Antialias := aa;
  Result.Beautify := beautify;
  Result.Bold := bold;
  Result.Italic := italic;
  Result.CharsetASCII := ascii_;
  Result.CharsetCore := core_;
  Result.CharsetGBK := gbk_;
  Result.CharsetFULL := full_;
end;

function MakeFontBuildOption(const fontName: string; size: Integer; aa, bold, italic, ascii_, gbk_, full_: Boolean): TFontBuildOption;
begin
  { legacy 8-switch form: no curated core charset, beautify still defaults on }
  Result := MakeFontBuildOptionEx(fontName, size, aa, True, bold, italic, ascii_, False, gbk_, full_);
end;

function OptionCharsetCount(const opt: TFontBuildOption): Integer;
begin
  Result := 0;
  if opt.CharsetASCII then Inc(Result);
  if opt.CharsetCore then Inc(Result);
  if opt.CharsetGBK then Inc(Result);
  if opt.CharsetFULL then Inc(Result);
end;

function OptionValid(const opt: TFontBuildOption): Boolean;
begin
  Result := (Trim(opt.FontName) <> '') and (opt.FontSize >= FBMinSize) and (opt.FontSize <= FBMaxSize) and (OptionCharsetCount(opt) > 0);
end;

function OptionErrorText(const opt: TFontBuildOption): string;
begin
  if Trim(opt.FontName) = '' then
      Result := 'font name is empty'
  else if (opt.FontSize < FBMinSize) or (opt.FontSize > FBMaxSize) then
      Result := Format('font size %d is out of range %d..%d', [opt.FontSize, FBMinSize, FBMaxSize])
  else if OptionCharsetCount(opt) = 0 then
      Result := 'at least one charset (CORE / ASCII / GBK / FULL) must be enabled'
  else
      Result := '';
end;

function OptPart(const v: Boolean; const s: string): string;
begin
  if v then Result := s else Result := '';
end;

function MakeFontFileName(const opt: TFontBuildOption): string;
var
  s: string;
begin
  s := StringReplace(opt.FontName, ' ', '_', [rfReplaceAll]);
  { CORE already contains printable ASCII, so an extra (ASCII) tag is omitted
    when both are enabled.  Beautify is a rendering switch recorded in
    FontInfo, not in the file name (same convention as the AA switch). }
  Result := Format('%s_%s%d%s%s%s%s%s', [s, OptPart(opt.Bold, '(BOLD)'),
    opt.FontSize, OptPart(opt.Italic, '(Italic)'),
    OptPart(opt.CharsetASCII and not opt.CharsetCore, '(ASCII)'),
    OptPart(opt.CharsetCore, '(CORE)'),
    OptPart(opt.CharsetGBK, '(GBK)'),
    OptPart(opt.CharsetFULL, '(FULL)')]) + FBFontExt;
end;

function OptionToText(const opt: TFontBuildOption): string;
begin
  Result := Format('font="%s" size=%d AA=%s BEAUTIFY=%s BOLD=%s ITALIC=%s ASCII=%s CORE=%s GBK=%s FULL=%s',
    [opt.FontName, opt.FontSize, BoolText(opt.Antialias), BoolText(opt.Beautify), BoolText(opt.Bold), BoolText(opt.Italic),
    BoolText(opt.CharsetASCII), BoolText(opt.CharsetCore), BoolText(opt.CharsetGBK), BoolText(opt.CharsetFULL)]);
end;

function ParseBoolText(const s: string; def: Boolean): Boolean;
var
  t: string;
begin
  t := LowerCase(Trim(s));
  if (t = '1') or (t = 'true') or (t = 'yes') or (t = 'on') then
      Result := True
  else if (t = '0') or (t = 'false') or (t = 'no') or (t = 'off') then
      Result := False
  else
      Result := def;
end;

function BoolText(v: Boolean): string;
begin
  if v then Result := 'true' else Result := 'false';
end;

end.