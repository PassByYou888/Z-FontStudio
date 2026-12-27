{ Z-FontStudio - design tokens for the Flux Workbench LCL UI }

unit Z.FontStudio.Theme;

{$MODE DELPHI}
{$H+}
{$CODEPAGE UTF8}

interface

uses
  Graphics;

type
  TFSTheme = record
    Dark: Boolean;
    PageBg, Surface, SurfaceAlt, SurfaceHover, Border, BorderStrong: TColor;
    TopBar, NavRail, StatusBg: TColor;
    TextPrimary, TextSecondary, TextMuted: TColor;
    Accent, AccentHover, AccentPressed, AccentSoft: TColor;
    Teal, TealSoft, Success, SuccessSoft, Warning, WarningSoft, Danger, DangerSoft: TColor;
    OnAccent: TColor;
    StageBg, StageText, StageMuted: TColor;
  end;

var
  CurrentTheme: TFSTheme;
  CurrentUIThemeDark: Boolean = False;

function ThemeLight: TFSTheme;
function ThemeDark: TFSTheme;
function ThemeFor(Dark: Boolean): TFSTheme;
procedure SetCurrentTheme(Dark: Boolean);
function ThemeUiFont: string;
function ThemeMonoFont: string;

implementation

function C(R, G, B: Byte): TColor;
begin
  Result := RGBToColor(R, G, B);
end;

function ThemeLight: TFSTheme;
begin
  Result.Dark := False;
  Result.PageBg := C(243, 245, 251);        { #F3F5FB }
  Result.Surface := C(255, 255, 255);       { #FFFFFF }
  Result.SurfaceAlt := C(248, 250, 252);    { #F8FAFC }
  Result.SurfaceHover := C(238, 242, 255);  { #EEF2FF }
  Result.Border := C(221, 228, 240);        { #DDE4F0 }
  Result.BorderStrong := C(199, 210, 229);  { #C7D2E5 }
  Result.TopBar := C(255, 255, 255);
  Result.NavRail := C(255, 255, 255);
  Result.StatusBg := C(236, 240, 247);
  Result.TextPrimary := C(15, 23, 42);      { #0F172A }
  Result.TextSecondary := C(71, 85, 105);   { #475569 }
  Result.TextMuted := C(114, 129, 153);     { #728199 }
  Result.Accent := C(67, 56, 202);          { #4338CA }
  Result.AccentHover := C(55, 48, 163);     { #3730A3 }
  Result.AccentPressed := C(49, 46, 129);   { #312E81 }
  Result.AccentSoft := C(224, 231, 255);    { #E0E7FF }
  Result.Teal := C(13, 148, 136);           { #0D9488 }
  Result.TealSoft := C(204, 251, 241);      { #CCFBF1 }
  Result.Success := C(21, 128, 61);         { #15803D }
  Result.SuccessSoft := C(220, 252, 231);   { #DCFCE7 }
  Result.Warning := C(180, 83, 9);          { #B45309 }
  Result.WarningSoft := C(254, 243, 199);   { #FEF3C7 }
  Result.Danger := C(190, 18, 60);          { #BE123C }
  Result.DangerSoft := C(255, 228, 230);    { #FFE4E6 }
  Result.OnAccent := C(255, 255, 255);
  Result.StageBg := C(255, 255, 255);
  Result.StageText := C(15, 23, 42);
  Result.StageMuted := C(100, 116, 139);
end;

function ThemeDark: TFSTheme;
begin
  Result.Dark := True;
  Result.PageBg := C(11, 17, 32);           { #0B1120 }
  Result.Surface := C(17, 26, 46);          { #111A2E }
  Result.SurfaceAlt := C(23, 35, 60);       { #17233C }
  Result.SurfaceHover := C(30, 45, 77);     { #1E2D4D }
  Result.Border := C(38, 54, 84);           { #263654 }
  Result.BorderStrong := C(51, 71, 107);    { #33476B }
  Result.TopBar := C(15, 23, 42);           { #0F172A }
  Result.NavRail := C(15, 23, 42);
  Result.StatusBg := C(13, 22, 41);         { #0D1629 }
  Result.TextPrimary := C(230, 238, 249);   { #E6EEF9 }
  Result.TextSecondary := C(168, 184, 208); { #A8B8D0 }
  Result.TextMuted := C(127, 147, 176);     { #7F93B0 }
  Result.Accent := C(129, 140, 248);        { #818CF8 }
  Result.AccentHover := C(165, 180, 252);   { #A5B4FC }
  Result.AccentPressed := C(99, 102, 241);  { #6366F1 }
  Result.AccentSoft := C(30, 42, 82);       { #1E2A52 }
  Result.Teal := C(45, 212, 191);           { #2DD4BF }
  Result.TealSoft := C(18, 59, 59);
  Result.Success := C(74, 222, 128);        { #4ADE80 }
  Result.SuccessSoft := C(18, 58, 36);
  Result.Warning := C(251, 191, 36);        { #FBBF24 }
  Result.WarningSoft := C(61, 46, 11);
  Result.Danger := C(251, 113, 133);        { #FB7185 }
  Result.DangerSoft := C(67, 21, 38);
  Result.OnAccent := C(11, 17, 32);
  Result.StageBg := C(15, 23, 42);          { #0F172A }
  Result.StageText := C(230, 238, 249);
  Result.StageMuted := C(148, 163, 184);
end;

function ThemeFor(Dark: Boolean): TFSTheme;
begin
  if Dark then Result := ThemeDark else Result := ThemeLight;
end;

procedure SetCurrentTheme(Dark: Boolean);
begin
  CurrentUIThemeDark := Dark;
  CurrentTheme := ThemeFor(Dark);
end;

function ThemeUiFont: string;
begin
  Result := 'Microsoft YaHei UI';
end;

function ThemeMonoFont: string;
begin
  Result := 'Consolas';
end;

initialization
  SetCurrentTheme(False);
end.