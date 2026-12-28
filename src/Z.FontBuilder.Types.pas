{ Z-FontBuilder - shared option record, validation and file naming }

unit Z.FontBuilder.Types;

{$DEFINE FPC_DELPHI_MODE}
{$I ..\dep\Z.Define.inc}

interface

uses
  SysUtils;

const
  FBAppName = 'Z-FontBuilder';
  FBAppVersion = '1.2.0';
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
    CharsetCore: Chinese Simplified + Traditional curated text charset:
                 CJK Unified Ideographs U+4E00..U+9FFF (common simplified and
                 traditional Hanzi), Chinese punctuation / full-width symbols,
                 printable ASCII 0x20..0x7E and common English punctuation.
                 Emoji is controlled independently by CharsetEmoji.
    CharsetASCII: pure English mode - printable ASCII 0x20..0x7E only.
    CharsetGBK : legacy GBK compatibility charset.
    CharsetFULL: all valid BMP text characters (Chinese, English, Japanese,
                 Devanagari/Sanskrit, Hangul, ...); emoji blocks are filtered
                 out when CharsetEmoji is False.
    CharsetEmoji: independent switch for BMP emoji/symbol blocks.  It can be
                 combined with any charset mode.  Default is True for the
                 Chinese and ALL modes and False for English/GBK/sample. }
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
    CharsetEmoji: Boolean;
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
function MakeFontBuildOptionEx2(const fontName: string; size: Integer; aa, beautify, bold, italic, ascii_, core_, gbk_, full_, emoji_: Boolean): TFontBuildOption;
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
  Result.CharsetEmoji := True;
end;

function MakeFontBuildOptionEx2(const fontName: string; size: Integer; aa, beautify, bold, italic, ascii_, core_, gbk_, full_, emoji_: Boolean): TFontBuildOption;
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
  Result.CharsetEmoji := emoji_;
end;

function MakeFontBuildOptionEx(const fontName: string; size: Integer; aa, beautify, bold, italic, ascii_, core_, gbk_, full_: Boolean): TFontBuildOption;
begin
  { Legacy 9-argument form: CORE and FULL historically included BMP emoji,
    while pure ASCII and legacy GBK did not. }
  Result := MakeFontBuildOptionEx2(fontName, size, aa, beautify, bold, italic,
    ascii_, core_, gbk_, full_, core_ or full_);
end;

function MakeFontBuildOption(const fontName: string; size: Integer; aa, bold, italic, ascii_, gbk_, full_: Boolean): TFontBuildOption;
begin
  { legacy 8-switch form: no curated core charset, beautify still defaults on }
  Result := MakeFontBuildOptionEx2(fontName, size, aa, True, bold, italic,
    ascii_, False, gbk_, full_, full_);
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
      Result := 'at least one charset mode (chinese / english / all / gbk) must be enabled'
  else
      Result := '';
end;

function OptPart(const v: Boolean; const s: string): string;
begin
  if v then Result := s else Result := '';
end;

function MakeFontFileName(const opt: TFontBuildOption): string;
var
  s, tag: string;
  emojiDefault: Boolean;
begin
  s := StringReplace(opt.FontName, ' ', '_', [rfReplaceAll]);
  { CORE already contains printable ASCII, so an extra (ASCII) tag is omitted
    when both are enabled.  Beautify is a rendering switch recorded in
    FontInfo, not in the file name (same convention as the AA switch).
    Emoji is recorded only when it differs from the mode default so legacy
    names such as Font_36(CORE).zFont and Font_28(ASCII).zFont stay stable. }
  tag := OptPart(opt.CharsetASCII and not opt.CharsetCore, '(ASCII)') +
    OptPart(opt.CharsetCore, '(CORE)') +
    OptPart(opt.CharsetGBK, '(GBK)') +
    OptPart(opt.CharsetFULL, '(FULL)');
  emojiDefault := opt.CharsetCore or opt.CharsetFULL;
  if (not opt.CharsetEmoji) and emojiDefault then
    begin
      tag := StringReplace(tag, '(CORE)', '(CORE-NoEmoji)', [rfReplaceAll]);
      tag := StringReplace(tag, '(FULL)', '(FULL-NoEmoji)', [rfReplaceAll]);
    end
  else if opt.CharsetEmoji and (not emojiDefault) then
    begin
      tag := StringReplace(tag, '(ASCII)', '(ASCII+Emoji)', [rfReplaceAll]);
      tag := StringReplace(tag, '(GBK)', '(GBK+Emoji)', [rfReplaceAll]);
    end;
  Result := Format('%s_%s%d%s%s', [s, OptPart(opt.Bold, '(BOLD)'),
    opt.FontSize, OptPart(opt.Italic, '(Italic)'), tag]) + FBFontExt;
end;

function OptionToText(const opt: TFontBuildOption): string;
begin
  Result := Format('font="%s" size=%d AA=%s BEAUTIFY=%s BOLD=%s ITALIC=%s ASCII=%s CORE=%s GBK=%s FULL=%s EMOJI=%s',
    [opt.FontName, opt.FontSize, BoolText(opt.Antialias), BoolText(opt.Beautify), BoolText(opt.Bold), BoolText(opt.Italic),
    BoolText(opt.CharsetASCII), BoolText(opt.CharsetCore), BoolText(opt.CharsetGBK), BoolText(opt.CharsetFULL), BoolText(opt.CharsetEmoji)]);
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