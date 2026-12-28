{ Z-FontStudio - lightweight LCL Fluent/Flux controls for the workbench UI }

unit Z.FontStudio.UiKit;

{$MODE DELPHI}
{$H+}
{$CODEPAGE UTF8}

interface

uses
  Classes, SysUtils, Controls, Graphics, Forms, ExtCtrls, LCLType, LCLIntf, Math,
  Z.FontStudio.Theme;

type
  TFSIconKind = (
    ikNone, ikWorkbench, ikAssets, ikPresets, ikSettings, ikTheme, ikRefresh,
    ikFolder, ikPlay, ikInspect, ikCopy, ikCheck, ikSpark, ikSearch, ikBatch,
    ikShield, ikClose, ikSun, ikStop
  );

  TFSButtonKind = (bkPrimary, bkTeal, bkSecondary, bkGhost, bkDanger, bkSubtle);

  TFSTone = (tnNeutral, tnAccent, tnTeal, tnSuccess, tnWarning, tnDanger);

  TFSBaseControl = class(TCustomControl)
  private
    FHot: Boolean;
    FPressed: Boolean;
  protected
    procedure MouseEnter; override;
    procedure MouseLeave; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    function ParentBg: TColor;
  public
    constructor Create(AOwner: TComponent); override;
    property IsHot: Boolean read FHot;
    property IsPressed: Boolean read FPressed;
  published
    property Anchors;
    property Visible;
    property Enabled;
    property TabOrder;
    property TabStop;
    property OnClick;
  end;

  TFSFlatBtn = class(TFSBaseControl)
  private
    FCaption: string;
    FKind: TFSButtonKind;
    FIconKind: TFSIconKind;
    FRadius: Integer;
    FBackColor: TColor;
    procedure SetCaption(const Value: string);
    procedure SetKind(Value: TFSButtonKind);
    procedure SetIconKind(Value: TFSIconKind);
    procedure SetRadius(Value: Integer);
    procedure SetBackColor(Value: TColor);
  protected
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property Caption: string read FCaption write SetCaption;
    property Kind: TFSButtonKind read FKind write SetKind default bkSecondary;
    property IconKind: TFSIconKind read FIconKind write SetIconKind default ikNone;
    property Radius: Integer read FRadius write SetRadius default 10;
    property BackColor: TColor read FBackColor write SetBackColor default clNone;
  end;

  TFSCardPanel = class(TPanel)
  private
    FFillColor: TColor;
    FBorderColor: TColor;
    FRadius: Integer;
    FShowBorder: Boolean;
    procedure SetFillColor(Value: TColor);
    procedure SetBorderColor(Value: TColor);
    procedure SetRadius(Value: Integer);
    procedure SetShowBorder(Value: Boolean);
  public
    constructor Create(AOwner: TComponent); override;
    procedure Paint; override;
  published
    property FillColor: TColor read FFillColor write SetFillColor;
    property BorderColor: TColor read FBorderColor write SetBorderColor;
    property Radius: Integer read FRadius write SetRadius default 16;
    property ShowBorder: Boolean read FShowBorder write SetShowBorder default True;
  end;

  TFSNavItem = class(TFSBaseControl)
  private
    FCaption: string;
    FIconKind: TFSIconKind;
    FSelected: Boolean;
    procedure SetCaption(const Value: string);
    procedure SetIconKind(Value: TFSIconKind);
    procedure SetSelected(Value: Boolean);
  protected
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property Caption: string read FCaption write SetCaption;
    property IconKind: TFSIconKind read FIconKind write SetIconKind default ikWorkbench;
    property Selected: Boolean read FSelected write SetSelected default False;
  end;

  TFSToggle = class(TFSBaseControl)
  private
    FCaption: string;
    FChecked: Boolean;
    FOnChange: TNotifyEvent;
    procedure SetCaption(const Value: string);
    procedure SetChecked(Value: Boolean);
  protected
    procedure Paint; override;
    procedure Click; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property Caption: string read FCaption write SetCaption;
    property Checked: Boolean read FChecked write SetChecked default False;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

  TFSBadge = class(TFSBaseControl)
  private
    FCaption: string;
    FTone: TFSTone;
    FRadius: Integer;
    procedure SetCaption(const Value: string);
    procedure SetTone(Value: TFSTone);
    procedure SetRadius(Value: Integer);
  protected
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property Caption: string read FCaption write SetCaption;
    property Tone: TFSTone read FTone write SetTone default tnNeutral;
    property Radius: Integer read FRadius write SetRadius default 12;
  end;

procedure DrawFSIcon(Canvas: TCanvas; Kind: TFSIconKind; X, Y, Size: Integer; Color: TColor; Thickness: Integer = 2);

implementation

function C(R, G, B: Byte): TColor;
begin
  Result := RGBToColor(R, G, B);
end;

procedure DrawFSIcon(Canvas: TCanvas; Kind: TFSIconKind; X, Y, Size: Integer; Color: TColor; Thickness: Integer);
var
  Pts: array of TPoint;
  cx, cy, s: Double;
  i: Integer;
  ang, endX, endY, tanX, tanY: Double;
  p1, p2: TPoint;

  function PX(v: Double): Integer;
  begin
    Result := X + Round(v * Size);
  end;

  function PY(v: Double): Integer;
  begin
    Result := Y + Round(v * Size);
  end;

  procedure Line(x1, y1, x2, y2: Double);
  begin
    Canvas.MoveTo(PX(x1), PY(y1));
    Canvas.LineTo(PX(x2), PY(y2));
  end;

  procedure Dot(vx, vy, r: Double);
  begin
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := Color;
    Canvas.Ellipse(PX(vx - r), PY(vy - r), PX(vx + r), PY(vy + r));
    Canvas.Brush.Style := bsClear;
  end;

  procedure ArcPath(aStart, aEnd: Double; Radius: Double; Steps: Integer);
  var
    k: Integer;
    a: Double;
  begin
    for k := 0 to Steps do
    begin
      a := DegToRad(aStart + (aEnd - aStart) * k / Steps);
      if k = 0 then
        Canvas.MoveTo(PX(0.5 + Cos(a) * Radius), PY(0.5 + Sin(a) * Radius))
      else
        Canvas.LineTo(PX(0.5 + Cos(a) * Radius), PY(0.5 + Sin(a) * Radius));
    end;
  end;

begin
  if (Kind = ikNone) or (Size <= 0) or (Canvas = nil) then
    Exit;
  Canvas.Pen.Style := psSolid;
  Canvas.Pen.Color := Color;
  Canvas.Pen.Width := Max(1, Thickness);
  Canvas.Pen.Mode := pmCopy;
  Canvas.Brush.Style := bsClear;
  s := Size;

  case Kind of
    ikWorkbench, ikSpark:
      begin
        SetLength(Pts, 9);
        Pts[0] := Point(PX(0.5), PY(0.04));
        Pts[1] := Point(PX(0.62), PY(0.38));
        Pts[2] := Point(PX(0.96), PY(0.5));
        Pts[3] := Point(PX(0.62), PY(0.62));
        Pts[4] := Point(PX(0.5), PY(0.96));
        Pts[5] := Point(PX(0.38), PY(0.62));
        Pts[6] := Point(PX(0.04), PY(0.5));
        Pts[7] := Point(PX(0.38), PY(0.38));
        Pts[8] := Pts[0];
        Canvas.PolyLine(Pts);
        if Kind = ikWorkbench then
          Dot(0.84, 0.18, 0.05);
      end;

    ikAssets:
      begin
        SetLength(Pts, 5);
        Pts[0] := Point(PX(0.5), PY(0.06));
        Pts[1] := Point(PX(0.94), PY(0.3));
        Pts[2] := Point(PX(0.5), PY(0.54));
        Pts[3] := Point(PX(0.06), PY(0.3));
        Pts[4] := Pts[0];
        Canvas.PolyLine(Pts);
        SetLength(Pts, 4);
        Pts[0] := Point(PX(0.08), PY(0.46));
        Pts[1] := Point(PX(0.5), PY(0.68));
        Pts[2] := Point(PX(0.92), PY(0.46));
        Canvas.PolyLine([Point(PX(0.08), PY(0.46)), Point(PX(0.5), PY(0.68)), Point(PX(0.92), PY(0.46))]);
        Canvas.PolyLine([Point(PX(0.08), PY(0.66)), Point(PX(0.5), PY(0.88)), Point(PX(0.92), PY(0.66))]);
      end;

    ikPresets:
      begin
        Line(0.08, 0.24, 0.92, 0.24);
        Line(0.08, 0.5, 0.92, 0.5);
        Line(0.08, 0.76, 0.92, 0.76);
        Dot(0.34, 0.24, 0.1);
        Dot(0.66, 0.5, 0.1);
        Dot(0.44, 0.76, 0.1);
      end;

    ikSettings:
      begin
        cx := X + 0.5 * s;
        cy := Y + 0.5 * s;
        Canvas.Ellipse(Round(cx - 0.27 * s), Round(cy - 0.27 * s), Round(cx + 0.27 * s), Round(cy + 0.27 * s));
        for i := 0 to 7 do
        begin
          ang := i * Pi / 4;
          Canvas.MoveTo(Round(cx + Cos(ang) * 0.38 * s), Round(cy + Sin(ang) * 0.38 * s));
          Canvas.LineTo(Round(cx + Cos(ang) * 0.48 * s), Round(cy + Sin(ang) * 0.48 * s));
        end;
        Dot(0.5, 0.5, 0.06);
      end;

    ikTheme, ikSun:
      begin
        cx := X + 0.5 * s;
        cy := Y + 0.5 * s;
        Canvas.Ellipse(Round(cx - 0.2 * s), Round(cy - 0.2 * s), Round(cx + 0.2 * s), Round(cy + 0.2 * s));
        for i := 0 to 7 do
        begin
          ang := i * Pi / 4;
          Canvas.MoveTo(Round(cx + Cos(ang) * 0.32 * s), Round(cy + Sin(ang) * 0.32 * s));
          Canvas.LineTo(Round(cx + Cos(ang) * 0.46 * s), Round(cy + Sin(ang) * 0.46 * s));
        end;
      end;

    ikRefresh:
      begin
        ArcPath(-50, 220, 0.32, 26);
        ang := DegToRad(220);
        endX := X + 0.5 * s + Cos(ang) * 0.32 * s;
        endY := Y + 0.5 * s + Sin(ang) * 0.32 * s;
        tanX := -Sin(ang);
        tanY := Cos(ang);
        p1 := Point(Round(endX + tanX * 0.18 * s - tanY * 0.14 * s), Round(endY + tanY * 0.18 * s + tanX * 0.14 * s));
        p2 := Point(Round(endX + tanX * 0.18 * s + tanY * 0.14 * s), Round(endY + tanY * 0.18 * s - tanX * 0.14 * s));
        Canvas.MoveTo(p1.X, p1.Y);
        Canvas.LineTo(Round(endX), Round(endY));
        Canvas.LineTo(p2.X, p2.Y);
      end;

    ikFolder:
      begin
        SetLength(Pts, 7);
        Pts[0] := Point(PX(0.08), PY(0.26));
        Pts[1] := Point(PX(0.38), PY(0.26));
        Pts[2] := Point(PX(0.47), PY(0.37));
        Pts[3] := Point(PX(0.92), PY(0.37));
        Pts[4] := Point(PX(0.92), PY(0.82));
        Pts[5] := Point(PX(0.08), PY(0.82));
        Pts[6] := Pts[0];
        Canvas.PolyLine(Pts);
      end;

    ikPlay:
      begin
        SetLength(Pts, 3);
        Pts[0] := Point(PX(0.26), PY(0.16));
        Pts[1] := Point(PX(0.84), PY(0.5));
        Pts[2] := Point(PX(0.26), PY(0.84));
        Canvas.Brush.Style := bsSolid;
        Canvas.Brush.Color := Color;
        Canvas.Pen.Color := Color;
        Canvas.Polygon(Pts);
        Canvas.Brush.Style := bsClear;
      end;

    ikInspect, ikSearch:
      begin
        cx := X + 0.42 * s;
        cy := Y + 0.42 * s;
        Canvas.Ellipse(Round(cx - 0.28 * s), Round(cy - 0.28 * s), Round(cx + 0.28 * s), Round(cy + 0.28 * s));
        Line(0.63, 0.63, 0.92, 0.92);
      end;

    ikCopy:
      begin
        Canvas.RoundRect(PX(0.34), PY(0.08), PX(0.92), PY(0.66), Round(0.12 * s), Round(0.12 * s));
        Canvas.RoundRect(PX(0.08), PY(0.34), PX(0.66), PY(0.92), Round(0.12 * s), Round(0.12 * s));
      end;

    ikCheck:
      begin
        SetLength(Pts, 3);
        Pts[0] := Point(PX(0.1), PY(0.54));
        Pts[1] := Point(PX(0.4), PY(0.82));
        Pts[2] := Point(PX(0.9), PY(0.2));
        Canvas.PolyLine(Pts);
      end;

    ikBatch:
      begin
        Canvas.RoundRect(PX(0.08), PY(0.08), PX(0.42), PY(0.42), Round(0.08 * s), Round(0.08 * s));
        Canvas.RoundRect(PX(0.58), PY(0.08), PX(0.92), PY(0.42), Round(0.08 * s), Round(0.08 * s));
        Canvas.RoundRect(PX(0.08), PY(0.58), PX(0.42), PY(0.92), Round(0.08 * s), Round(0.08 * s));
        Canvas.RoundRect(PX(0.58), PY(0.58), PX(0.92), PY(0.92), Round(0.08 * s), Round(0.08 * s));
      end;

    ikShield:
      begin
        SetLength(Pts, 9);
        Pts[0] := Point(PX(0.5), PY(0.05));
        Pts[1] := Point(PX(0.88), PY(0.19));
        Pts[2] := Point(PX(0.88), PY(0.46));
        Pts[3] := Point(PX(0.75), PY(0.72));
        Pts[4] := Point(PX(0.5), PY(0.94));
        Pts[5] := Point(PX(0.25), PY(0.72));
        Pts[6] := Point(PX(0.12), PY(0.46));
        Pts[7] := Point(PX(0.12), PY(0.19));
        Pts[8] := Pts[0];
        Canvas.PolyLine(Pts);
        Line(0.32, 0.5, 0.45, 0.64);
        Line(0.45, 0.64, 0.68, 0.36);
      end;

    ikClose:
      begin
        Line(0.18, 0.18, 0.82, 0.82);
        Line(0.82, 0.18, 0.18, 0.82);
      end;

    ikStop:
      begin
        Canvas.Brush.Style := bsSolid;
        Canvas.Brush.Color := Color;
        Canvas.Pen.Color := Color;
        Canvas.RoundRect(PX(0.2), PY(0.2), PX(0.8), PY(0.8), Round(0.08 * s), Round(0.08 * s));
        Canvas.Brush.Style := bsClear;
      end;
  end;
end;

{ TFSBaseControl }

constructor TFSBaseControl.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  DoubleBuffered := True;
  TabStop := True;
  Cursor := crHandPoint;
  Font.Name := ThemeUiFont;
  Font.Height := -13;
  Font.Quality := fqClearType;
  FHot := False;
  FPressed := False;
end;

function TFSBaseControl.ParentBg: TColor;
begin
  if (Parent <> nil) and (Parent is TWinControl) then
    Result := TWinControl(Parent).Color
  else
    Result := CurrentTheme.PageBg;
end;

procedure TFSBaseControl.MouseEnter;
begin
  inherited MouseEnter;
  FHot := True;
  Invalidate;
end;

procedure TFSBaseControl.MouseLeave;
begin
  inherited MouseLeave;
  FHot := False;
  FPressed := False;
  Invalidate;
end;

procedure TFSBaseControl.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button = mbLeft) and Enabled then
  begin
    FPressed := True;
    Invalidate;
  end;
end;

procedure TFSBaseControl.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  if Button = mbLeft then
  begin
    FPressed := False;
    Invalidate;
  end;
end;

procedure TFSBaseControl.DoEnter;
begin
  inherited DoEnter;
  Invalidate;
end;

procedure TFSBaseControl.DoExit;
begin
  inherited DoExit;
  Invalidate;
end;

procedure TFSBaseControl.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if not Enabled then Exit;
  if (Key = VK_SPACE) or (Key = VK_RETURN) then
  begin
    Click;
    Key := 0;
  end;
end;

{ TFSFlatBtn }

constructor TFSFlatBtn.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FKind := bkSecondary;
  FIconKind := ikNone;
  FRadius := 10;
  FBackColor := clNone;
  Height := 34;
  Width := 110;
end;

procedure TFSFlatBtn.SetCaption(const Value: string);
begin
  if FCaption = Value then Exit;
  FCaption := Value;
  Invalidate;
end;

procedure TFSFlatBtn.SetKind(Value: TFSButtonKind);
begin
  if FKind = Value then Exit;
  FKind := Value;
  Invalidate;
end;

procedure TFSFlatBtn.SetIconKind(Value: TFSIconKind);
begin
  if FIconKind = Value then Exit;
  FIconKind := Value;
  Invalidate;
end;

procedure TFSFlatBtn.SetRadius(Value: Integer);
begin
  if FRadius = Value then Exit;
  FRadius := Value;
  Invalidate;
end;

procedure TFSFlatBtn.SetBackColor(Value: TColor);
begin
  if FBackColor = Value then Exit;
  FBackColor := Value;
  Invalidate;
end;

procedure TFSFlatBtn.Paint;
var
  bg, fill, fg, border: TColor;
  hasBorder: Boolean;
  tw, iw, gap, total, tx, th: Integer;
  fm: TFontStyles;
  h: Integer;
begin
  h := Height;
  bg := FBackColor;
  if bg = clNone then bg := ParentBg;
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := bg;
  Canvas.FillRect(ClientRect);

  fill := CurrentTheme.Surface;
  border := CurrentTheme.Border;
  fg := CurrentTheme.TextPrimary;
  hasBorder := False;
  fm := [];

  case FKind of
    bkPrimary:
      begin
        fill := CurrentTheme.Accent;
        fg := CurrentTheme.OnAccent;
        fm := [fsBold];
        if FHot then fill := CurrentTheme.AccentHover;
        if FPressed then fill := CurrentTheme.AccentPressed;
      end;
    bkTeal:
      begin
        fill := CurrentTheme.Teal;
        fg := CurrentTheme.OnAccent;
        fm := [fsBold];
        if FHot then fill := CurrentTheme.Teal;
        if FPressed then fill := CurrentTheme.AccentPressed;
      end;
    bkSecondary:
      begin
        fill := CurrentTheme.Surface;
        border := CurrentTheme.BorderStrong;
        fg := CurrentTheme.TextPrimary;
        hasBorder := True;
        if FHot then
        begin
          fill := CurrentTheme.SurfaceHover;
          border := CurrentTheme.Accent;
        end;
        if FPressed then fill := CurrentTheme.AccentSoft;
      end;
    bkGhost:
      begin
        fill := bg;
        fg := CurrentTheme.TextSecondary;
        if FHot then
        begin
          fill := CurrentTheme.SurfaceHover;
          fg := CurrentTheme.TextPrimary;
        end;
        if FPressed then fill := CurrentTheme.AccentSoft;
      end;
    bkDanger:
      begin
        fill := CurrentTheme.Danger;
        fg := CurrentTheme.OnAccent;
        fm := [fsBold];
        if FHot then fill := CurrentTheme.Danger;
      end;
    bkSubtle:
      begin
        fill := CurrentTheme.SurfaceAlt;
        border := CurrentTheme.Border;
        fg := CurrentTheme.TextSecondary;
        hasBorder := True;
        if FHot then
        begin
          fill := CurrentTheme.SurfaceHover;
          fg := CurrentTheme.TextPrimary;
        end;
      end;
  end;

  if not Enabled then
  begin
    fill := CurrentTheme.SurfaceAlt;
    fg := CurrentTheme.TextMuted;
    border := CurrentTheme.Border;
    hasBorder := True;
    fm := [];
  end;

  Canvas.Pen.Mode := pmCopy;
  Canvas.Pen.Width := 1;
  if hasBorder then
  begin
    Canvas.Pen.Style := psSolid;
    Canvas.Pen.Color := border;
  end
  else
    Canvas.Pen.Style := psClear;
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := fill;
  if FRadius > 0 then
    Canvas.RoundRect(0, 0, Width, h, FRadius * 2, FRadius * 2)
  else
    Canvas.FillRect(ClientRect);

  if Focused and Enabled then
  begin
    Canvas.Brush.Style := bsClear;
    Canvas.Pen.Style := psDot;
    Canvas.Pen.Width := 1;
    Canvas.Pen.Color := CurrentTheme.Accent;
    if FRadius > 0 then
      Canvas.RoundRect(2, 2, Width - 2, h - 2, FRadius * 2, FRadius * 2)
    else
      Canvas.Rectangle(2, 2, Width - 2, h - 2);
  end;

  Canvas.Brush.Style := bsClear;
  Canvas.Font.Assign(Font);
  Canvas.Font.Name := ThemeUiFont;
  Canvas.Font.Color := fg;
  Canvas.Font.Style := fm;
  Canvas.Font.Quality := fqClearType;

  tw := 0;
  if FCaption <> '' then
    tw := Canvas.TextWidth(FCaption);
  iw := 0;
  if FIconKind <> ikNone then iw := 16;
  gap := 0;
  if (iw > 0) and (tw > 0) then gap := 8;
  total := iw + gap + tw;
  tx := (Width - total) div 2;
  if iw > 0 then
  begin
    if tw = 0 then
      DrawFSIcon(Canvas, FIconKind, (Width - 16) div 2, (h - 16) div 2, 16, fg, 2)
    else
      DrawFSIcon(Canvas, FIconKind, tx, (h - 16) div 2, 16, fg, 2);
  end;
  if tw > 0 then
  begin
    th := Canvas.TextHeight('国A');
    if iw > 0 then
      tx := tx + iw + gap;
    Canvas.TextOut(tx, (h - th) div 2, FCaption);
  end;
end;

{ TFSCardPanel }

constructor TFSCardPanel.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  BevelOuter := bvNone;
  BevelInner := bvNone;
  FFillColor := clWhite;
  FBorderColor := C(221, 228, 240);
  FRadius := 16;
  FShowBorder := True;
  Color := FFillColor;
end;

procedure TFSCardPanel.SetFillColor(Value: TColor);
begin
  if FFillColor = Value then Exit;
  FFillColor := Value;
  Color := Value;
  Invalidate;
end;

procedure TFSCardPanel.SetBorderColor(Value: TColor);
begin
  if FBorderColor = Value then Exit;
  FBorderColor := Value;
  Invalidate;
end;

procedure TFSCardPanel.SetRadius(Value: Integer);
begin
  if FRadius = Value then Exit;
  FRadius := Value;
  Invalidate;
end;

procedure TFSCardPanel.SetShowBorder(Value: Boolean);
begin
  if FShowBorder = Value then Exit;
  FShowBorder := Value;
  Invalidate;
end;

procedure TFSCardPanel.Paint;
var
  bg: TColor;
begin
  if Parent <> nil then
    bg := TWinControl(Parent).Color
  else
    bg := CurrentTheme.PageBg;
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := bg;
  Canvas.FillRect(ClientRect);
  Canvas.Pen.Mode := pmCopy;
  Canvas.Pen.Width := 1;
  if FShowBorder then
  begin
    Canvas.Pen.Style := psSolid;
    Canvas.Pen.Color := FBorderColor;
  end
  else
    Canvas.Pen.Style := psClear;
  Canvas.Brush.Color := FFillColor;
  if FRadius > 0 then
    Canvas.RoundRect(0, 0, ClientWidth, ClientHeight, FRadius * 2, FRadius * 2)
  else
    Canvas.FillRect(ClientRect);
end;

{ TFSNavItem }

constructor TFSNavItem.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FIconKind := ikWorkbench;
  FSelected := False;
  Width := 76;
  Height := 64;
end;

procedure TFSNavItem.SetCaption(const Value: string);
begin
  if FCaption = Value then Exit;
  FCaption := Value;
  Invalidate;
end;

procedure TFSNavItem.SetIconKind(Value: TFSIconKind);
begin
  if FIconKind = Value then Exit;
  FIconKind := Value;
  Invalidate;
end;

procedure TFSNavItem.SetSelected(Value: Boolean);
begin
  if FSelected = Value then Exit;
  FSelected := Value;
  Invalidate;
end;

procedure TFSNavItem.Paint;
var
  tx, ty, tw, th: Integer;
  iconColor: TColor;
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := ParentBg;
  Canvas.FillRect(ClientRect);

  tx := (Width - 44) div 2;
  ty := 5;
  if FSelected then
  begin
    Canvas.Pen.Style := psClear;
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := CurrentTheme.Accent;
    Canvas.RoundRect(tx, ty, tx + 44, ty + 40, 24, 24);
    iconColor := CurrentTheme.OnAccent;
  end
  else if FHot then
  begin
    Canvas.Pen.Style := psClear;
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := CurrentTheme.SurfaceHover;
    Canvas.RoundRect(tx, ty, tx + 44, ty + 40, 24, 24);
    iconColor := CurrentTheme.TextPrimary;
  end
  else
    iconColor := CurrentTheme.TextSecondary;

  if Focused and Enabled then
  begin
    Canvas.Brush.Style := bsClear;
    Canvas.Pen.Style := psDot;
    Canvas.Pen.Width := 1;
    Canvas.Pen.Color := CurrentTheme.Accent;
    Canvas.RoundRect(tx - 2, ty - 2, tx + 46, ty + 42, 24, 24);
  end;

  DrawFSIcon(Canvas, FIconKind, tx + 11, ty + 9, 22, iconColor, 2);

  Canvas.Brush.Style := bsClear;
  Canvas.Font.Assign(Font);
  Canvas.Font.Name := ThemeUiFont;
  Canvas.Font.Height := -12;
  Canvas.Font.Quality := fqClearType;
  if FSelected then
  begin
    Canvas.Font.Style := [fsBold];
    Canvas.Font.Color := CurrentTheme.Accent;
  end
  else
  begin
    Canvas.Font.Style := [];
    Canvas.Font.Color := CurrentTheme.TextSecondary;
  end;
  tw := Canvas.TextWidth(FCaption);
  th := Canvas.TextHeight('国');
  Canvas.TextOut((Width - tw) div 2, ty + 44, FCaption);
end;

{ TFSToggle }

constructor TFSToggle.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Height := 30;
  Width := 160;
  Font.Height := -13;
  FChecked := False;
end;

procedure TFSToggle.SetCaption(const Value: string);
begin
  if FCaption = Value then Exit;
  FCaption := Value;
  Invalidate;
end;

procedure TFSToggle.SetChecked(Value: Boolean);
begin
  if FChecked = Value then Exit;
  FChecked := Value;
  Invalidate;
end;

procedure TFSToggle.Click;
begin
  if not Enabled then Exit;
  FChecked := not FChecked;
  Invalidate;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TFSToggle.Paint;
var
  trackX, trackY, trackW, trackH, knob: Integer;
  trackColor, knobColor: TColor;
  th: Integer;
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := ParentBg;
  Canvas.FillRect(ClientRect);

  trackX := 2;
  trackW := 40;
  trackH := 22;
  trackY := (Height - trackH) div 2;
  if FChecked then
    trackColor := CurrentTheme.Accent
  else
    trackColor := CurrentTheme.BorderStrong;
  if not Enabled and not FChecked then
    trackColor := CurrentTheme.Border;

  Canvas.Pen.Style := psClear;
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := trackColor;
  Canvas.RoundRect(trackX, trackY, trackX + trackW, trackY + trackH, trackH, trackH);

  knob := 16;
  if FChecked then
    knobColor := CurrentTheme.OnAccent
  else
    knobColor := CurrentTheme.Surface;
  if not Enabled and not FChecked then
    knobColor := CurrentTheme.SurfaceAlt;
  Canvas.Brush.Color := knobColor;
  Canvas.Ellipse(
    trackX + 3 + Ord(FChecked) * (trackW - 6 - knob),
    trackY + 3,
    trackX + 3 + Ord(FChecked) * (trackW - 6 - knob) + knob,
    trackY + 3 + knob
  );

  if Focused and Enabled then
  begin
    Canvas.Brush.Style := bsClear;
    Canvas.Pen.Style := psDot;
    Canvas.Pen.Width := 1;
    Canvas.Pen.Color := CurrentTheme.Accent;
    Canvas.RoundRect(trackX - 3, trackY - 3, trackX + trackW + 3, trackY + trackH + 3, 26, 26);
  end;

  Canvas.Brush.Style := bsClear;
  Canvas.Font.Assign(Font);
  Canvas.Font.Name := ThemeUiFont;
  Canvas.Font.Height := -13;
  Canvas.Font.Quality := fqClearType;
  if Enabled then
    Canvas.Font.Color := CurrentTheme.TextPrimary
  else
    Canvas.Font.Color := CurrentTheme.TextMuted;
  th := Canvas.TextHeight('国');
  Canvas.TextOut(trackX + trackW + 12, (Height - th) div 2, FCaption);
end;

{ TFSBadge }

constructor TFSBadge.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  TabStop := False;
  Cursor := crDefault;
  Font.Height := -12;
  FRadius := 12;
  FTone := tnNeutral;
  Height := 24;
  Width := 72;
end;

procedure TFSBadge.SetCaption(const Value: string);
begin
  if FCaption = Value then Exit;
  FCaption := Value;
  Invalidate;
end;

procedure TFSBadge.SetTone(Value: TFSTone);
begin
  if FTone = Value then Exit;
  FTone := Value;
  Invalidate;
end;

procedure TFSBadge.SetRadius(Value: Integer);
begin
  if FRadius = Value then Exit;
  FRadius := Value;
  Invalidate;
end;

procedure TFSBadge.Paint;
var
  bg, fg: TColor;
  tw, th: Integer;
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := ParentBg;
  Canvas.FillRect(ClientRect);

  case FTone of
    tnAccent:
      begin
        bg := CurrentTheme.AccentSoft;
        fg := CurrentTheme.Accent;
      end;
    tnTeal:
      begin
        bg := CurrentTheme.TealSoft;
        fg := CurrentTheme.Teal;
      end;
    tnSuccess:
      begin
        bg := CurrentTheme.SuccessSoft;
        fg := CurrentTheme.Success;
      end;
    tnWarning:
      begin
        bg := CurrentTheme.WarningSoft;
        fg := CurrentTheme.Warning;
      end;
    tnDanger:
      begin
        bg := CurrentTheme.DangerSoft;
        fg := CurrentTheme.Danger;
      end;
  else
    begin
      bg := CurrentTheme.SurfaceAlt;
      fg := CurrentTheme.TextSecondary;
    end;
  end;

  Canvas.Pen.Style := psClear;
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := bg;
  Canvas.RoundRect(0, 0, Width, Height, Min(FRadius, Height div 2) * 2, Min(FRadius, Height div 2) * 2);

  Canvas.Brush.Style := bsClear;
  Canvas.Font.Assign(Font);
  Canvas.Font.Name := ThemeUiFont;
  Canvas.Font.Height := -12;
  Canvas.Font.Style := [fsBold];
  Canvas.Font.Color := fg;
  Canvas.Font.Quality := fqClearType;
  tw := Canvas.TextWidth(FCaption);
  th := Canvas.TextHeight('国A');
  Canvas.TextOut((Width - tw) div 2, (Height - th) div 2, FCaption);
end;

initialization
  RegisterClass(TFSFlatBtn);
  RegisterClass(TFSCardPanel);
  RegisterClass(TFSNavItem);
  RegisterClass(TFSToggle);
  RegisterClass(TFSBadge);
end.