{ Z-FontBuilder - charset enumeration and default preview text }

unit Z.FontBuilder.Charset;

{$DEFINE FPC_DELPHI_MODE}
{$I ..\dep\Z.Define.inc}

interface

uses
  SysUtils, Classes, Z.Core, Z.PascalStrings, Z.UPascalStrings, Z.UnicodeMixedLib, Z.FastGBK, Z.MemoryRaster, Z.FontBuilder.Types;

{ Curated charset predicate (CORE):
    - printable ASCII 0x20..0x7E (English letters, digits, punctuation);
    - Chinese hanzi: CJK Unified Ideographs U+4E00..U+9FFF (the GBK-level
      common Chinese range, ~21k characters; rare Ext-A / non-BMP Ext-B+
      ideographs are omitted to keep the atlas small);
    - Chinese punctuation / full-width symbols (CJK punctuation, full-width forms,
      common Chinese punctuation and a few unit/currency symbols);
    - BMP emoji / symbol blocks (arrows, technical, geometric shapes,
      miscellaneous symbols, dingbats, symbols-and-arrows).
  Kana, hangul, Greek, Cyrillic and other scripts are intentionally omitted.
  Note: the .zFont table is indexed by 16-bit UTF-16 code units (0..$FFFF),
  so supplementary-plane emoji (U+1F000+) cannot be stored in this format. }
function IsCoreChar(const c: USystemChar): Boolean;
function IsCoreChinese(const c: USystemChar): Boolean;
function IsCoreSymbol(const c: USystemChar): Boolean;
function IsCoreEmoji(const c: USystemChar): Boolean;

{ Enumerate BMP code points 0..$FFFF for the selected charsets.
  GenerateCharListEx is the current form: ASCII is the printable 0x20..0x7E
  probe set; CORE is the curated Chinese/English/symbol/emoji set; GBK and
  FULL keep the original wildcard behaviour for legacy command lines.
  GenerateCharList keeps its 3-flag legacy signature (ASCII / GBK / FULL). }
function GenerateCharListEx(ascii_, core_, gbk_, full_: Boolean): TUArrayChar;
function GenerateCharList(ascii_, gbk_, full_: Boolean): TUArrayChar;
function GenerateCharListForOption(const opt: TFontBuildOption): TUArrayChar;

{ Printable ASCII only (0x20..0x7E): a small deterministic probe set used by
  self checks and quick sample builds. }
function GenerateVisibleAsciiChars: TUArrayChar;

{ Sample text used by the preview pane: Chinese, English, Chinese symbols,
  full-width forms and BMP emoji symbols. }
function DefaultPreviewText: string;

implementation

function IsVisibleAsciiChar(const c: USystemChar): Boolean;
var
  u: Integer;
begin
  u := Ord(c);
  Result := (u >= $20) and (u <= $7E);
end;

function IsCoreChinese(const c: USystemChar): Boolean;
var
  u: Integer;
begin
  { The common GBK-level CJK Unified block.  A pure Unicode range check keeps
    the curated charset independent of any external GBK dictionary payload,
    so CLI / MCP / LCL workbench produce identical char lists out of the box. }
  u := Ord(c);
  Result := (u >= $4E00) and (u <= $9FFF);
end;

function IsCoreSymbol(const c: USystemChar): Boolean;
var
  u: Integer;
begin
  u := Ord(c);
  Result :=
    (u = $00A5) or (u = $00B0) or (u = $00B1) or (u = $00B7) or (u = $00D7) or (u = $00F7) or
    ((u >= $2010) and (u <= $2027)) or   { dashes, quotes, ellipsis, bullet }
    ((u >= $2030) and (u <= $205E)) or   { per-mille, prime, reference marks, ... }
    ((u >= $2100) and (u <= $214F)) or   { letterlike symbols: ℃ ℉ № ℃ ™ ... }
    ((u >= $3000) and (u <= $303F)) or   { CJK symbols and punctuation }
    ((u >= $FE30) and (u <= $FE4F)) or   { CJK compatibility forms }
    ((u >= $FF01) and (u <= $FF5E)) or   { full-width ASCII variants }
    ((u >= $FFE0) and (u <= $FFE6));     { full-width currency symbols }
end;

function IsCoreEmoji(const c: USystemChar): Boolean;
var
  u: Integer;
begin
  u := Ord(c);
  Result :=
    (u = $00A9) or (u = $00AE) or       { (c) (r) }
    (u = $203C) or (u = $2049) or       { !! ?? }
    (u = $2122) or (u = $2139) or       { TM, information }
    (u = $24C2) or                       { circled M }
    (u = $3297) or (u = $3299) or       { circled ideographs }
    ((u >= $2190) and (u <= $21FF)) or   { arrows }
    ((u >= $2300) and (u <= $23FF)) or   { misc technical: watch, hourglass, media controls }
    ((u >= $25A0) and (u <= $25FF)) or   { geometric shapes }
    ((u >= $2600) and (u <= $27BF)) or   { misc symbols + dingbats }
    ((u >= $2B00) and (u <= $2BFF));     { misc symbols and arrows: star, circles, squares }
end;

function IsCoreChar(const c: USystemChar): Boolean;
begin
  Result := IsVisibleAsciiChar(c) or IsCoreChinese(c) or IsCoreSymbol(c) or IsCoreEmoji(c);
end;

function GenerateCharListEx(ascii_, core_, gbk_, full_: Boolean): TUArrayChar;
var
  i, j: Integer;
  c: USystemChar;
  ok: Boolean;
begin
  SetLength(Result, 65536);
  j := 0;
  for i := 0 to $FFFF do
    begin
      c := USystemChar(i);
      ok := False;
      if ascii_ and IsVisibleAsciiChar(c) then
          ok := True;
      if core_ and IsCoreChar(c) then
          ok := True;
      { legacy GBK/FULL stay as broad as the original tool; only used when
        CORE is off so the new default never falls back to the full BMP set. }
      if (not core_) and (gbk_ or full_) and IfGBKChar(c, False, gbk_, full_) then
          ok := True;
      if ok then
        begin
          Result[j] := c;
          Inc(j);
        end;
    end;
  SetLength(Result, j);
end;

function GenerateCharList(ascii_, gbk_, full_: Boolean): TUArrayChar;
begin
  Result := GenerateCharListEx(ascii_, False, gbk_, full_);
end;

function GenerateCharListForOption(const opt: TFontBuildOption): TUArrayChar;
begin
  Result := GenerateCharListEx(opt.CharsetASCII, opt.CharsetCore, opt.CharsetGBK, opt.CharsetFULL);
end;

function GenerateVisibleAsciiChars: TUArrayChar;
var
  i, j: Integer;
begin
  SetLength(Result, 95);
  j := 0;
  for i := $20 to $7E do
    begin
      Result[j] := USystemChar(i);
      Inc(j);
    end;
end;

function DefaultPreviewText: string;
begin
  Result := 'abcdefghijklmnopqrstuvwxyz'#13#10 +
    'ABCDEFGHIJKLMNOPQRSTUVWXYZ'#13#10 +
    '0123456789 !@#$%^&*()_+-=[]{};:''",.<>/?\'#13#10 +
    '０１２３４５６７８９　！＠＃￥％……＆＊（）'#13#10 +
    '一二三四五六七八九十，。、《》？：“”‘’——'#13#10 +
    '您好，世界！Z-FontBuilder 字体构建器'#13#10 +
    '★☆♥♠♣♦♪♫☀☁☎✉❤☺'#13#10 +
    'The quick brown fox jumps over the lazy dog.';
end;

end.