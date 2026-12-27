{ Z-FontBuilder - font build pipeline facade: charset -> glyph raster -> TFontRaster -> .zFont }

unit Z.FontBuilder.Core;

{$DEFINE FPC_DELPHI_MODE}
{$I ..\dep\Z.Define.inc}

interface

uses
  SysUtils, Classes, Z.Core, Z.PascalStrings, Z.UPascalStrings, Z.UnicodeMixedLib,
  Z.MemoryRaster, Z.MemoryStream, Z.FastGBK, Z.FontBuilder.Types, Z.FontBuilder.Charset;

{ Build the char raster table for an explicit char list and pack the glyph atlas.
  Caller owns the result and must free it with disposeObject. }
function BuildFontRasterFromChars(const opt: TFontBuildOption; const chars: TUArrayChar; out GlyphCount: Integer): TFontRaster;

{ Build the char raster table using the enabled charset flags. }
function BuildFontRaster(const opt: TFontBuildOption; out GlyphCount: Integer): TFontRaster;

{ Build one .zFont into saveDir from the enabled charset flags. When the target
  file already exists and overwrite_ is False the call returns OK=True and
  Skipped=True without rewriting (same behaviour as the original console build). }
function BuildFontFile(const opt: TFontBuildOption; const saveDir: string; overwrite_: Boolean; out res: TFontBuildResult): Boolean;

{ Build one .zFont from an explicit char list (used by self checks and samples). }
function BuildFontFileFromChars(const opt: TFontBuildOption; const chars: TUArrayChar; const saveDir: string; overwrite_: Boolean; out res: TFontBuildResult): Boolean;

{ Read a .zFont back and report its metadata. }
function InspectZFontFile(const fileName: string; out fontInfo: string; out fontSize, glyphCount, atlasW, atlasH: Integer): Boolean;

{ System font families, optional case-insensitive substring filter; sorted, unique. }
procedure ListSystemFonts(const filter: string; FontList: TStrings);

function MakeFontInfoText(const opt: TFontBuildOption): string;

implementation

{$IFDEF MSWINDOWS}
uses Z.FontBuilder.GDI;
{$ENDIF MSWINDOWS}

function MakeFontInfoText(const opt: TFontBuildOption): string;
begin
  Result := opt.FontName;
  if opt.Antialias then
    begin
      Result := Result + ' (AA)';
      if opt.Beautify then
          Result := Result + ' (Sharp)';
    end;
  if opt.Bold then Result := Result + '(BOLD)';
  if opt.Italic then Result := Result + '(Italic)';
end;

function BuildFontRasterFromChars(const opt: TFontBuildOption; const chars: TUArrayChar; out GlyphCount: Integer): TFontRaster;
{$IFDEF MSWINDOWS}
var
  fr: TFontRaster;
  renderer: TGDIGlyphRenderer;
  i: Integer;
  ras: TMRaster;
begin
  GlyphCount := 0;
  fr := TFontRaster.Create;
  renderer := TGDIGlyphRenderer.Create(opt);
  try
    for i := 0 to Length(chars) - 1 do
      begin
        ras := renderer.MakeCharRaster(chars[i]);
        fr.Add(chars[i], ras);
        Inc(GlyphCount);
      end;
  finally
    disposeObject(renderer);
  end;
  fr.Build(MakeFontInfoText(opt), opt.FontSize, False);
  Result := fr;
end;
{$ELSE MSWINDOWS}
begin
  raise Exception.Create('Z-FontBuilder glyph rasterizer uses Windows GDI; this platform is not supported for font building');
end;
{$ENDIF MSWINDOWS}

function BuildFontRaster(const opt: TFontBuildOption; out GlyphCount: Integer): TFontRaster;
begin
  Result := BuildFontRasterFromChars(opt, GenerateCharListForOption(opt), GlyphCount);
end;

function BuildFontFileFromChars(const opt: TFontBuildOption; const chars: TUArrayChar; const saveDir: string; overwrite_: Boolean; out res: TFontBuildResult): Boolean;
var
  fn: string;
  fr: TFontRaster;
  fs: TFileStream;
  n: Integer;
begin
  res.OK := False;
  res.Skipped := False;
  res.FileName := '';
  res.GlyphCount := 0;
  res.ByteSize := 0;
  res.Message := '';
  Result := False;
  if not OptionValid(opt) then
    begin
      res.Message := OptionErrorText(opt);
      exit;
    end;
  if Length(chars) = 0 then
    begin
      res.Message := 'empty charset';
      exit;
    end;
  ForceDirectories(saveDir);
  fn := IncludeTrailingPathDelimiter(saveDir) + MakeFontFileName(opt);
  res.FileName := fn;
  if FileExists(fn) and (not overwrite_) then
    begin
      res.OK := True;
      res.Skipped := True;
      res.Message := 'file exists, skipped';
      Result := True;
      exit;
    end;
  try
    fr := BuildFontRasterFromChars(opt, chars, n);
    try
      fr.ClearFragRaster();
      fr.SaveToFile(fn);
    finally
      disposeObject(fr);
    end;
    res.OK := True;
    res.GlyphCount := n;
    fs := TFileStream.Create(fn, fmOpenRead or fmShareDenyNone);
    try
      res.ByteSize := fs.Size;
    finally
      fs.Free;
    end;
    res.Message := 'built';
    Result := True;
  except
    on E: Exception do
      begin
        res.OK := False;
        res.Message := E.Message;
        Result := False;
      end;
  end;
end;

function BuildFontFile(const opt: TFontBuildOption; const saveDir: string; overwrite_: Boolean; out res: TFontBuildResult): Boolean;
begin
  Result := BuildFontFileFromChars(opt, GenerateCharListForOption(opt), saveDir, overwrite_, res);
end;

function InspectZFontFile(const fileName: string; out fontInfo: string; out fontSize, glyphCount, atlasW, atlasH: Integer): Boolean;
var
  fs: TCore_FileStream;
  m64: TMS64;
  ps: TPascalString;
  rawW, rawH: Integer;
  skipBytes: Int64;
begin
  Result := False;
  fontInfo := '';
  fontSize := 0;
  glyphCount := 0;
  atlasW := 0;
  atlasH := 0;
  if not FileExists(fileName) then exit;
  fs := TCore_FileStream.Create(fileName, fmOpenRead);
  m64 := TMS64.Create;
  try
    try
      DecompressStream(fs, m64);
      if m64.Size < 16 then exit;
      m64.Position := 0;
      m64.read(fontSize, 4);
      m64.read(glyphCount, 4);
      m64.read(rawW, 4);
      m64.read(rawH, 4);
      if (fontSize < 1) or (fontSize > 1024) or (rawW < 0) or (rawH < 0) or
         (Int64(rawW) * rawH > 512 * 1024 * 1024) then
        exit;
      atlasW := rawW;
      atlasH := rawH;
      skipBytes := Int64(rawW) * rawH + Int64(65536) * 7;
      if m64.Position + skipBytes + 4 <= m64.Size then
        begin
          m64.Position := m64.Position + skipBytes;
          ps := m64.ReadString;
          fontInfo := ps.Text;
        end
      else
        fontInfo := '';
      Result := True;
    except
      Result := False;
    end;
  finally
    disposeObject(m64);
    disposeObject(fs);
  end;
end;

function CompareFontName(List: TStringList; Index1, Index2: Integer): Integer; forward;

procedure ListSystemFonts(const filter: string; FontList: TStrings);
var
  all: TStringList;
  i: Integer;
  f: string;
  s: string;
  prev: string;
begin
  FontList.Clear;
  all := TStringList.Create;
  try
    all.Sorted := False;
    all.Duplicates := dupAccept;
{$IFDEF MSWINDOWS}
    EnumerateSystemFonts(all);
{$ENDIF MSWINDOWS}
    all.CustomSort(@CompareFontName);
    f := LowerCase(Trim(filter));
    prev := '';
    for i := 0 to all.Count - 1 do
      begin
        s := Trim(all[i]);
        if (s = '') or (s[1] = '@') then continue;
        if (i > 0) and (CompareText(s, prev) = 0) then continue;
        prev := s;
        if (f = '') or (Pos(f, LowerCase(s)) > 0) then
            FontList.Add(s);
      end;
  finally
    all.Free;
  end;
end;

function CompareFontName(List: TStringList; Index1, Index2: Integer): Integer;
begin
  Result := CompareText(List[Index1], List[Index2]);
end;

end.
