{ Z-FontStudio - LCL Flux Workbench main window }

unit Z.FontStudio.Form;

{$MODE DELPHI}
{$H+}
{$CODEPAGE UTF8}

interface

uses
  Classes, SysUtils, StrUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, CheckLst,
  ExtCtrls, ComCtrls, Clipbrd, LCLType, Math,
  Z.FontStudio.Theme, Z.FontStudio.UiKit, Z.FontStudio.Types, Z.FontStudio.Service,
  Z.FontStudio.AsyncBuild, Z.FontBuilder.Types, Z.FontBuilder.Core, Z.FontBuilder.JSON;

type
  TZFontStudioForm = class(TForm)
    dlgSelectDir: TSelectDirectoryDialog;
    pnlTop: TFSCardPanel;
    cardLogo: TFSCardPanel;
    lblLogo: TLabel;
    lblBrand: TLabel;
    lblBrandSub: TLabel;
    sepTop: TFSCardPanel;
    lblPageTitle: TLabel;
    lblPageSub: TLabel;
    badgeTopEngine: TFSBadge;
    btnTopRefresh: TFSFlatBtn;
    btnTopTheme: TFSFlatBtn;
    pnlTopLine: TFSCardPanel;
    pnlRail: TFSCardPanel;
    navWorkbench: TFSNavItem;
    navAssets: TFSNavItem;
    navPresets: TFSNavItem;
    navSettings: TFSNavItem;
    pnlRailLine: TFSCardPanel;
    lblRailNote: TLabel;
    lblRailVer: TLabel;
    pnlRailLineR: TFSCardPanel;
    pnlStatus: TFSCardPanel;
    lblStatusDot: TLabel;
    lblStatusLeft: TLabel;
    lblStatusRight: TLabel;

    tabWorkbench: TFSCardPanel;
    cardFonts: TFSCardPanel;
    lblFontsTitle: TLabel;
    badgeFontCount: TFSBadge;
    lblFontsHint: TLabel;
    shellFontFilter: TFSCardPanel;
    edtFontFilter: TEdit;
    lbFonts: TCheckListBox;
    lblFontFooter: TLabel;
    cardBuilder: TFSCardPanel;
    lblBuilderTitle: TLabel;
    badgeBuilderPreset: TFSBadge;
    lblPresetLabel: TLabel;
    cmbPreset: TComboBox;
    lblPresetDesc: TLabel;
    sepBuild1: TFSCardPanel;
    lblSizeLabel: TLabel;
    shellSize: TFSCardPanel;
    edtSize: TEdit;
    lblSizeUnit: TLabel;
    lblCharsetLabel: TLabel;
    cmbCharset: TComboBox;
    tgEmoji: TFSToggle;
    lblEffectsLabel: TLabel;
    tgAA: TFSToggle;
    tgBeautify: TFSToggle;
    tgBold: TFSToggle;
    tgItalic: TFSToggle;
    lblSharpenHint: TLabel;
    sepBuild2: TFSCardPanel;
    lblOutLabel: TLabel;
    shellOut: TFSCardPanel;
    edtOut: TEdit;
    btnBrowseOutDir: TFSFlatBtn;
    lblOutHint: TLabel;
    btnBuild: TFSFlatBtn;
    btnBatch: TFSFlatBtn;
    btnSelfCheck: TFSFlatBtn;
    btnCancelBuild: TFSFlatBtn;
    pbBuild: TProgressBar;
    lblBuildStatus: TLabel;
    lblEngineNote: TLabel;
    cardPreview: TFSCardPanel;
    lblPreviewTitle: TLabel;
    badgePreviewStyle: TFSBadge;
    lblPreviewFont: TLabel;
    cardStage: TFSCardPanel;
    paintPreview: TPaintBox;
    lblPreviewSpec: TLabel;
    badgePreviewHint: TFSBadge;
    lblPreviewHint: TLabel;
    cardLog: TFSCardPanel;
    lblLogTitle: TLabel;
    badgeLogStatus: TFSBadge;
    memLog: TMemo;

    tabAssets: TFSCardPanel;
    cardAssetsToolbar: TFSCardPanel;
    lblAssetsTitle: TLabel;
    lblAssetsSub: TLabel;
    shellAssetDir: TFSCardPanel;
    edtAssetDir: TEdit;
    btnScanAssets: TFSFlatBtn;
    badgeAssetCount: TFSBadge;
    cardAssetList: TFSCardPanel;
    lblAssetListTitle: TLabel;
    lblAssetListHint: TLabel;
    lbAssets: TListBox;
    cardAssetDetail: TFSCardPanel;
    lblAssetTitle: TLabel;
    badgeAssetMode: TFSBadge;
    lblAssetFontInfo: TLabel;
    cardAssetStage: TFSCardPanel;
    imgAssetPreview: TImage;
    lblAssetGlyphs: TLabel;
    lblAssetSize: TLabel;
    lblAssetAtlas: TLabel;
    lblAssetBytes: TLabel;
    lblAssetPath: TLabel;
    btnRenderAsset: TFSFlatBtn;
    btnCopyAssetPath: TFSFlatBtn;
    lblAssetPager: TLabel;
    lblAssetNote: TLabel;

    tabPresets: TFSCardPanel;
    cardPresetList: TFSCardPanel;
    lblPresetListTitle: TLabel;
    lblPresetListHint: TLabel;
    lbPresets: TListBox;
    shellPresetName: TFSCardPanel;
    edtPresetName: TEdit;
    btnSavePreset: TFSFlatBtn;
    lblPresetSaveHint: TLabel;
    cardPresetDetail: TFSCardPanel;
    lblPresetTitle: TLabel;
    badgePresetBuiltin: TFSBadge;
    lblPresetDetailDesc: TLabel;
    badgePresetSize: TFSBadge;
    badgePresetAA: TFSBadge;
    badgePresetCharset: TFSBadge;
    cardPresetSpec: TFSCardPanel;
    lblPresetSpecTitle: TLabel;
    memPresetDetail: TMemo;
    btnApplyPreset: TFSFlatBtn;
    btnCopyPreset: TFSFlatBtn;
    lblPresetApplyHint: TLabel;
    cardPresetFlow: TFSCardPanel;
    lblFlowTitle: TLabel;
    lblFlowSub: TLabel;
    cardFlow1: TFSCardPanel;
    lblFlow1Title: TLabel;
    lblFlow1Sub: TLabel;
    cardFlow2: TFSCardPanel;
    lblFlow2Title: TLabel;
    lblFlow2Sub: TLabel;
    cardFlow3: TFSCardPanel;
    lblFlow3Title: TLabel;
    lblFlow3Sub: TLabel;
    cardFlow4: TFSCardPanel;
    lblFlow4Title: TLabel;
    lblFlow4Sub: TLabel;

    tabSettings: TFSCardPanel;
    cardSettings: TFSCardPanel;
    lblSettingsTitle: TLabel;
    lblSettingsSub: TLabel;
    lblAppearanceLabel: TLabel;
    tgDarkTheme: TFSToggle;
    lblThemeHint: TLabel;
    lblSettingsOutLabel: TLabel;
    shellSettingsOut: TFSCardPanel;
    edtSettingsOut: TEdit;
    btnSettingsBrowse: TFSFlatBtn;
    btnSettingsSave: TFSFlatBtn;
    lblSettingsSaved: TLabel;
    sepSettings1: TFSCardPanel;
    lblMcpTitle: TLabel;
    lblMcpSub: TLabel;
    memMcp: TMemo;
    btnCopyMcp: TFSFlatBtn;
    btnCopyCli: TFSFlatBtn;
    lblMcpTools: TLabel;
    tmrBuildPoll: TTimer;
    sepSettings2: TFSCardPanel;
    lblDoctorTitle: TLabel;
    btnSettingsDoctor: TFSFlatBtn;
    lblDoctorHint: TLabel;
    memSettingsDoctor: TMemo;

    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure HandleException(Sender: TObject; E: Exception);
    procedure navItemClick(Sender: TObject);
    procedure btnTopRefreshClick(Sender: TObject);
    procedure btnTopThemeClick(Sender: TObject);
    procedure edtFontFilterChange(Sender: TObject);
    procedure lbFontsDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
    procedure lbFontsClick(Sender: TObject);
    procedure lbFontsClickCheck(Sender: TObject);
    procedure cmbPresetChange(Sender: TObject);
    procedure cmbCharsetChange(Sender: TObject);
    procedure edtOptionChange(Sender: TObject);
    procedure tgOptionChange(Sender: TObject);
    procedure paintPreviewPaint(Sender: TObject);
    procedure btnBrowseOutDirClick(Sender: TObject);
    procedure btnBuildClick(Sender: TObject);
    procedure btnBatchClick(Sender: TObject);
    procedure btnSelfCheckClick(Sender: TObject);
    procedure btnCancelBuildClick(Sender: TObject);
    procedure tmrBuildPollTimer(Sender: TObject);
    procedure btnScanAssetsClick(Sender: TObject);
    procedure lbAssetsDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
    procedure lbAssetsClick(Sender: TObject);
    procedure btnRenderAssetClick(Sender: TObject);
    procedure btnCopyAssetPathClick(Sender: TObject);
    procedure lbPresetsDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
    procedure lbPresetsClick(Sender: TObject);
    procedure btnSavePresetClick(Sender: TObject);
    procedure btnApplyPresetClick(Sender: TObject);
    procedure btnCopyPresetClick(Sender: TObject);
    procedure tgDarkThemeChange(Sender: TObject);
    procedure btnSettingsBrowseClick(Sender: TObject);
    procedure btnSettingsSaveClick(Sender: TObject);
    procedure btnCopyMcpClick(Sender: TObject);
    procedure btnCopyCliClick(Sender: TObject);
    procedure btnSettingsDoctorClick(Sender: TObject);
  private
    FSettings: TStudioSettings;
    FFontsAll: TStringList;
    FPresets: TFontPresetArray;
    FAssets: TFSAssetArray;
    FSelectedFont: string;
    FSelectedAssetIndex: Integer;
    FCurrentPage: Integer;
    FUpdatingUi: Boolean;
    FDemoMode: Boolean;
    FLaunchPage: Integer;
    FPreviewPng: string;
    FFontsLoaded: Boolean;
    FBuildWorker: TFSBuildWorker;
    FBuildTotal: Integer;
    FBuildDone: Integer;
    FBuildSucceeded: Integer;
    FBuildFailed: Integer;
    FBuildSingleMode: Boolean;
    FBuildFailText: string;
    FBuildLastFile: string;
    FBuildLastMessage: string;
    FBuildLastGlyphs: Integer;
    FBuildLastBytes: Int64;
    FBuildLastElapsedMs: Int64;
    procedure StartBuildJob(names: TStringList; const p: TFontPreset; const outDir: string; singleMode: Boolean);
    procedure HandleBuildEvent(ev: TFSBuildEvent);
    procedure FinishBuild(const ev: TFSBuildEvent);
    procedure ApplyFonts;
    procedure ApplyTheme;
    procedure StyleCard(ACard: TFSCardPanel; Fill, Border: TColor; ShowB: Boolean);
    procedure SwitchPage(Index: Integer);
    procedure LoadSystemFonts;
    procedure RefreshFontList(const KeepSelection: string);
    procedure SetSelectedFont(const AName: string);
    procedure UpdateFontSelectionUi;
    procedure UpdateBatchCaption;
    procedure UpdatePreviewInfo;
    procedure RefreshCurrentPresetUi;
    procedure ApplyPresetToUi(const p: TFontPreset);
    function GetUiPreset: TFontPreset;
    function CharsetIndexForPreset(const p: TFontPreset): Integer;
    procedure RefreshAllPresets(const SelectId: string; ApplyFirst: Boolean);
    procedure ShowPresetDetail(Index: Integer);
    procedure ScanAssets(const ADir: string);
    function ChooseDefaultAssetIndex: Integer;
    procedure SelectAsset(Index: Integer);
    procedure RenderSelectedAssetPreview;
    procedure ClearAssetDetail;
    procedure LogLine(const s: string);
    procedure SetStatus(const s: string);
    procedure SetBuildBusy(Busy: Boolean);
    function OutBaseDir: string;
    function CurrentOutDirAbsolute: string;
    procedure SaveQuiet;
    function BuildMcpConfig(const WithActualPath: Boolean): string;
    function PathUnderBaseRel(const APath: string): string;
    procedure SetDarkTheme(Dark: Boolean);
  end;

var
  ZFontStudioForm: TZFontStudioForm;

implementation

{$R *.lfm}

function PickTone(Cond: Boolean; A, B: TFSTone): TFSTone;
begin
  if Cond then Result := A else Result := B;
end;

procedure TZFontStudioForm.StyleCard(ACard: TFSCardPanel; Fill, Border: TColor; ShowB: Boolean);
begin
  ACard.FillColor := Fill;
  ACard.BorderColor := Border;
  ACard.ShowBorder := ShowB;
end;

function TZFontStudioForm.OutBaseDir: string;
begin
  Result := ExcludeTrailingPathDelimiter(ExtractFilePath(ExpandFileName(ParamStr(0))));
end;

function TZFontStudioForm.CurrentOutDirAbsolute: string;
var
  d: string;
begin
  d := Trim(edtOut.Text);
  if d = '' then d := FSDefaultOutputDir;
  Result := ResolveOutputDir(d, OutBaseDir);
end;

procedure TZFontStudioForm.SaveQuiet;
begin
  if FDemoMode then Exit;
  FSettings.LastFont := FSelectedFont;
  if (cmbPreset.ItemIndex >= 0) and (cmbPreset.ItemIndex < Length(FPresets)) then
    FSettings.LastPresetId := FPresets[cmbPreset.ItemIndex].Id;
  try
    SaveSettings(FSettings);
  except
  end;
end;

function TZFontStudioForm.BuildMcpConfig(const WithActualPath: Boolean): string;
var
  cmdPath: string;
begin
  if WithActualPath then
    cmdPath := StringReplace(IncludeTrailingPathDelimiter(OutBaseDir) + 'demos\lazarus\Binary\zfontstudio-mcp.exe', '\', '\\', [rfReplaceAll])
  else
    cmdPath := StringReplace('<Z-FontStudio>' + PathDelim + 'demos' + PathDelim + 'lazarus' + PathDelim + 'Binary' + PathDelim + 'zfontstudio-mcp.exe', '\', '\\', [rfReplaceAll]);
  Result := '{' + sLineBreak +
    '  "mcpServers": {' + sLineBreak +
    '    "z-fontstudio": {' + sLineBreak +
    '      "command": "' + cmdPath + '",' + sLineBreak +
    '      "args": []' + sLineBreak +
    '    }' + sLineBreak +
    '  }' + sLineBreak + '}';
end;

function TZFontStudioForm.PathUnderBaseRel(const APath: string): string;
var
  base: string;
begin
  base := IncludeTrailingPathDelimiter(OutBaseDir);
  if LowerCase(Copy(APath, 1, Length(base))) = LowerCase(base) then
    Result := Copy(APath, Length(base) + 1, MaxInt)
  else
    Result := APath;
end;

procedure TZFontStudioForm.ApplyFonts;
var
  i: Integer;
  c: TComponent;
begin
  for i := 0 to ComponentCount - 1 do
  begin
    c := Components[i];
    if c is TLabel then
    begin
      TLabel(c).Font.Name := ThemeUiFont;
      TLabel(c).Transparent := True;
    end
    else if c is TEdit then
      TEdit(c).Font.Name := ThemeUiFont
    else if c is TComboBox then
      TComboBox(c).Font.Name := ThemeUiFont
    else if c is TCheckListBox then
      TCheckListBox(c).Font.Name := ThemeUiFont
    else if c is TListBox then
      TListBox(c).Font.Name := ThemeUiFont
    else if c is TMemo then
    begin
      TMemo(c).Font.Name := ThemeMonoFont;
      TMemo(c).Font.Height := -12;
    end;
  end;
end;

procedure TZFontStudioForm.ApplyTheme;
var
  T: TFSTheme;
  i: Integer;
  c: TComponent;
begin
  SetCurrentTheme(FSettings.ThemeDark);
  T := CurrentTheme;

  { page and frame surfaces }
  StyleCard(tabWorkbench, T.PageBg, T.Border, False);
  StyleCard(tabAssets, T.PageBg, T.Border, False);
  StyleCard(tabPresets, T.PageBg, T.Border, False);
  StyleCard(tabSettings, T.PageBg, T.Border, False);
  StyleCard(pnlTop, T.TopBar, T.Border, False);
  StyleCard(pnlRail, T.NavRail, T.Border, False);
  StyleCard(pnlStatus, T.StatusBg, T.Border, False);
  StyleCard(cardLogo, T.Accent, T.Accent, False);
  StyleCard(pnlTopLine, T.Border, T.Border, False);
  StyleCard(pnlRailLine, T.Border, T.Border, False);
  StyleCard(pnlRailLineR, T.Border, T.Border, False);
  StyleCard(sepTop, T.Border, T.Border, False);
  StyleCard(sepBuild1, T.Border, T.Border, False);
  StyleCard(sepBuild2, T.Border, T.Border, False);
  StyleCard(sepSettings1, T.Border, T.Border, False);
  StyleCard(sepSettings2, T.Border, T.Border, False);

  { cards }
  StyleCard(cardFonts, T.Surface, T.Border, True);
  StyleCard(cardBuilder, T.Surface, T.Border, True);
  StyleCard(cardPreview, T.Surface, T.Border, True);
  StyleCard(cardLog, T.Surface, T.Border, True);
  StyleCard(cardAssetsToolbar, T.Surface, T.Border, True);
  StyleCard(cardAssetList, T.Surface, T.Border, True);
  StyleCard(cardAssetDetail, T.Surface, T.Border, True);
  StyleCard(cardPresetList, T.Surface, T.Border, True);
  StyleCard(cardPresetDetail, T.Surface, T.Border, True);
  StyleCard(cardSettings, T.Surface, T.Border, True);

  { input shells }
  StyleCard(shellFontFilter, T.SurfaceAlt, T.Border, True);
  StyleCard(shellSize, T.SurfaceAlt, T.Border, True);
  StyleCard(shellOut, T.SurfaceAlt, T.Border, True);
  StyleCard(shellAssetDir, T.SurfaceAlt, T.Border, True);
  StyleCard(shellPresetName, T.SurfaceAlt, T.Border, True);
  StyleCard(shellSettingsOut, T.SurfaceAlt, T.Border, True);

  { inner stages and sub-cards }
  StyleCard(cardStage, T.StageBg, T.Border, True);
  StyleCard(cardAssetStage, T.StageBg, T.Border, True);
  StyleCard(cardPresetSpec, T.SurfaceAlt, T.Border, True);
  StyleCard(cardPresetFlow, T.SurfaceAlt, T.Border, True);
  StyleCard(cardFlow1, T.Surface, T.Border, True);
  StyleCard(cardFlow2, T.Surface, T.Border, True);
  StyleCard(cardFlow3, T.Surface, T.Border, True);
  StyleCard(cardFlow4, T.Surface, T.Border, True);

  { list boxes / edits / memos }
  lbFonts.Color := T.Surface;
  lbAssets.Color := T.Surface;
  lbPresets.Color := T.Surface;
  lbFonts.Font.Color := T.TextPrimary;
  lbAssets.Font.Color := T.TextPrimary;
  lbPresets.Font.Color := T.TextPrimary;

  for i := 0 to ComponentCount - 1 do
  begin
    c := Components[i];
    if c is TEdit then
    begin
      TEdit(c).Color := T.SurfaceAlt;
      TEdit(c).Font.Color := T.TextPrimary;
    end
    else if c is TComboBox then
    begin
      TComboBox(c).Color := T.SurfaceAlt;
      TComboBox(c).Font.Color := T.TextPrimary;
    end
    else if c is TMemo then
    begin
      TMemo(c).Color := T.SurfaceAlt;
      TMemo(c).Font.Color := T.TextSecondary;
    end
    else if c is TLabel then
    begin
      case TLabel(c).Tag of
        1: TLabel(c).Font.Color := T.TextSecondary;
        2: TLabel(c).Font.Color := T.TextMuted;
        3: TLabel(c).Font.Color := T.Accent;
        4: TLabel(c).Font.Color := T.Success;
        5: TLabel(c).Font.Color := T.Warning;
        6: TLabel(c).Font.Color := T.Teal;
        7: TLabel(c).Font.Color := T.OnAccent;
      else
        TLabel(c).Font.Color := T.TextPrimary;
      end;
    end;
  end;

  { update the theme toggle state and paint surface }
  if tgDarkTheme.Checked <> FSettings.ThemeDark then
    tgDarkTheme.Checked := FSettings.ThemeDark;
  paintPreview.Invalidate;

  { refresh all visible custom controls }
  for i := 0 to ComponentCount - 1 do
  begin
    c := Components[i];
    if c is TControl then
      TControl(c).Invalidate;
  end;
  if FCurrentPage = 1 then
    RenderSelectedAssetPreview;
end;

procedure TZFontStudioForm.LogLine(const s: string);
begin
  memLog.Lines.Add(FormatDateTime('hh:nn:ss', Now) + '  ' + s);
  if memLog.Lines.Count > 200 then
  begin
    memLog.Lines.Delete(0);
    memLog.Lines.Delete(0);
  end;
  memLog.SelStart := Length(memLog.Text);
  memLog.SelLength := 0;
end;

procedure TZFontStudioForm.SetStatus(const s: string);
begin
  lblStatusLeft.Caption := s;
end;

procedure TZFontStudioForm.SetBuildBusy(Busy: Boolean);
begin
  btnBuild.Enabled := not Busy;
  btnBatch.Enabled := not Busy;
  btnSelfCheck.Enabled := not Busy;
  btnScanAssets.Enabled := not Busy;
  btnSettingsDoctor.Enabled := not Busy;
  btnBrowseOutDir.Enabled := not Busy;
  edtOut.Enabled := not Busy;
  edtSize.Enabled := not Busy;
  cmbPreset.Enabled := not Busy;
  cmbCharset.Enabled := not Busy;
  tgEmoji.Enabled := not Busy;
  tgAA.Enabled := not Busy;
  tgBeautify.Enabled := not Busy;
  tgBold.Enabled := not Busy;
  tgItalic.Enabled := not Busy;
  btnCancelBuild.Visible := Busy;
  btnCancelBuild.Enabled := Busy;
  pbBuild.Visible := Busy;
  if Busy then
    pbBuild.Position := 0;
  Screen.Cursor := crDefault; { never freeze the UI thread; window stays draggable }
end;

procedure TZFontStudioForm.LoadSystemFonts;
var
  tmp: TStringList;
  i: Integer;
  s: string;
begin
  FFontsAll.Clear;
  tmp := TStringList.Create;
  try
    try
      { ListSystemFonts already returns a sorted, de-duplicated family list }
      ListSystemFonts('', tmp);
      for i := 0 to tmp.Count - 1 do
      begin
        s := Trim(tmp[i]);
        if (s <> '') and (s[1] <> '@') then
          FFontsAll.Add(s);
      end;
    except
      on E: Exception do
        LogLine('读取系统字体失败: ' + E.Message);
    end;
  finally
    tmp.Free;
  end;
end;

procedure TZFontStudioForm.RefreshFontList(const KeepSelection: string);
var
  i, sel: Integer;
  key, nm: string;
begin
  key := LowerCase(Trim(edtFontFilter.Text));
  lbFonts.Items.BeginUpdate;
  try
    lbFonts.Items.Clear;
    for i := 0 to FFontsAll.Count - 1 do
    begin
      nm := FFontsAll[i];
      if (key = '') or (Pos(key, LowerCase(nm)) > 0) then
        lbFonts.Items.Add(nm);
    end;
  finally
    lbFonts.Items.EndUpdate;
  end;
  sel := -1;
  if KeepSelection <> '' then
  begin
    for i := 0 to lbFonts.Items.Count - 1 do
      if SameText(lbFonts.Items[i], KeepSelection) then
      begin
        sel := i;
        Break;
      end;
  end;
  if (sel < 0) and (lbFonts.Items.Count > 0) then
    sel := 0;
  if sel >= 0 then
  begin
    lbFonts.ItemIndex := sel;
    lbFonts.TopIndex := Max(0, sel - 3);
    SetSelectedFont(lbFonts.Items[sel]);
  end
  else
    SetSelectedFont('');
  UpdateFontSelectionUi;
end;

procedure TZFontStudioForm.SetSelectedFont(const AName: string);
begin
  FSelectedFont := AName;
  if not FUpdatingUi then
    UpdatePreviewInfo;
  paintPreview.Invalidate;
end;

procedure TZFontStudioForm.UpdateBatchCaption;
var
  n, i: Integer;
begin
  n := 0;
  for i := 0 to lbFonts.Items.Count - 1 do
    if lbFonts.Checked[i] then
      Inc(n);
  if n > 0 then
    btnBatch.Caption := Format('构建所选 (%d)', [n])
  else
    btnBatch.Caption := '构建所选';
  lblFontFooter.Caption := Format('共 %d 个字体 · 已勾选 %d', [FFontsAll.Count, n]);
end;

procedure TZFontStudioForm.UpdateFontSelectionUi;
begin
  badgeFontCount.Caption := IntToStr(lbFonts.Items.Count);
  UpdateBatchCaption;
  paintPreview.Invalidate;
end;

function TZFontStudioForm.CharsetIndexForPreset(const p: TFontPreset): Integer;
begin
  if p.QuickSample then Result := 4
  else if p.CharsetCore then Result := 0
  else if p.CharsetFULL then Result := 2
  else if p.CharsetGBK and (not p.CharsetASCII) then Result := 3
  else Result := 1;
end;

function TZFontStudioForm.GetUiPreset: TFontPreset;
var
  idx, sz: Integer;
  mode: string;
begin
  idx := cmbPreset.ItemIndex;
  if (idx >= 0) and (idx < Length(FPresets)) then
    Result := FPresets[idx]
  else
    Result := DefaultPreset;
  if not TryStrToInt(Trim(edtSize.Text), sz) then
    sz := Result.FontSize;
  if sz < 4 then sz := 4;
  if sz > 512 then sz := 512;
  Result.FontSize := sz;
  Result.Antialias := tgAA.Checked;
  Result.Beautify := tgBeautify.Checked;
  Result.Bold := tgBold.Checked;
  Result.Italic := tgItalic.Checked;
  case cmbCharset.ItemIndex of
    0: mode := 'chinese';
    1: mode := 'english';
    2: mode := 'all';
    3: mode := 'gbk';
    4: mode := 'sample';
  else
    mode := 'chinese';
  end;
  PresetSetCharsetMode(Result, mode);
  Result.CharsetEmoji := tgEmoji.Checked;
  if Result.QuickSample then Result.CharsetEmoji := False;
  Result.Builtin := False;
end;

procedure TZFontStudioForm.UpdatePreviewInfo;
var
  p: TFontPreset;
  fname, style: string;
begin
  if FUpdatingUi then Exit;
  p := GetUiPreset;
  fname := FSelectedFont;
  if fname = '' then fname := 'Segoe UI';
  lblPreviewFont.Caption := Format('%s · %d pt', [Trim(fname), p.FontSize]);
  if p.Antialias and p.Beautify then style := 'AA · 锐利'
  else if p.Antialias then style := 'AA · 标准'
  else style := '1-BIT 像素';
  badgePreviewStyle.Caption := style;
  badgePreviewStyle.Tone := PickTone(p.Antialias and p.Beautify, tnTeal, tnAccent);
  lblPreviewSpec.Caption := PresetSummary(p);
  if p.Antialias and p.Beautify then
    badgePreviewHint.Tone := tnTeal
  else
    badgePreviewHint.Tone := tnAccent;
  paintPreview.Invalidate;
end;

procedure TZFontStudioForm.RefreshCurrentPresetUi;
var
  p: TFontPreset;
begin
  if FUpdatingUi then Exit;
  p := GetUiPreset;
  lblPresetDesc.Caption := PresetSummary(p);
  badgeBuilderPreset.Caption := UpperCase(PresetCharsetMode(p));
  lblPresetDesc.Invalidate;
  lblPresetDesc.Repaint;
  UpdatePreviewInfo;
end;

procedure TZFontStudioForm.ApplyPresetToUi(const p: TFontPreset);
var
  i: Integer;
begin
  FUpdatingUi := True;
  try
    for i := 0 to Length(FPresets) - 1 do
      if SameText(FPresets[i].Id, p.Id) then
      begin
        cmbPreset.ItemIndex := i;
        Break;
      end;
    edtSize.Text := IntToStr(p.FontSize);
    tgAA.Checked := p.Antialias;
    tgBeautify.Checked := p.Beautify and p.Antialias;
    tgBeautify.Enabled := p.Antialias;
    tgBold.Checked := p.Bold;
    tgItalic.Checked := p.Italic;
    cmbCharset.ItemIndex := CharsetIndexForPreset(p);
    tgEmoji.Checked := p.CharsetEmoji;
  finally
    FUpdatingUi := False;
  end;
  lblPresetDesc.Caption := PresetSummary(p);
  badgeBuilderPreset.Caption := UpperCase(PresetCharsetMode(p));
  UpdatePreviewInfo;
end;

procedure TZFontStudioForm.RefreshAllPresets(const SelectId: string; ApplyFirst: Boolean);
var
  i, sel: Integer;
begin
  FPresets := AllPresets;
  FUpdatingUi := True;
  try
    cmbPreset.Items.BeginUpdate;
    lbPresets.Items.BeginUpdate;
    try
      cmbPreset.Items.Clear;
      lbPresets.Items.Clear;
      for i := 0 to Length(FPresets) - 1 do
      begin
        cmbPreset.Items.Add(FPresets[i].Name);
        lbPresets.Items.Add(FPresets[i].Name);
      end;
    finally
      cmbPreset.Items.EndUpdate;
      lbPresets.Items.EndUpdate;
    end;
    sel := 0;
    for i := 0 to Length(FPresets) - 1 do
      if SameText(FPresets[i].Id, SelectId) then
      begin
        sel := i;
        Break;
      end;
    if sel < 0 then sel := 0;
    if Length(FPresets) > 0 then
    begin
      cmbPreset.ItemIndex := sel;
      lbPresets.ItemIndex := sel;
    end;
  finally
    FUpdatingUi := False;
  end;
  ShowPresetDetail(sel);
  if ApplyFirst and (Length(FPresets) > 0) then
    ApplyPresetToUi(FPresets[sel]);
end;

procedure TZFontStudioForm.ShowPresetDetail(Index: Integer);
var
  p: TFontPreset;
  txt: string;
begin
  if (Index < 0) or (Index >= Length(FPresets)) then Exit;
  p := FPresets[Index];
  lblPresetTitle.Caption := p.Name;
  badgePresetBuiltin.Caption := IfThen(p.Builtin, '内置预设', '用户预设');
  badgePresetBuiltin.Tone := PickTone(p.Builtin, tnAccent, tnTeal);
  lblPresetDetailDesc.Caption := p.Description;
  badgePresetSize.Caption := Format('%d pt', [p.FontSize]);
  if p.Antialias then
    badgePresetAA.Caption := IfThen(p.Beautify, 'AA · 锐利美化', 'AA · 旧管线')
  else
    badgePresetAA.Caption := '1-BIT · 无 AA';
  badgePresetAA.Tone := PickTone(p.Antialias and p.Beautify, tnTeal, tnAccent);
  badgePresetCharset.Caption := PresetCharsetLabel(p);
  txt := PresetToJSON(p);
  txt := StringReplace(txt, ',"', ',' + sLineBreak + '"', [rfReplaceAll]);
  memPresetDetail.Text := txt;
  memPresetDetail.SelStart := 0;
  memPresetDetail.SelLength := 0;
end;

procedure TZFontStudioForm.SwitchPage(Index: Integer);
begin
  if (Index < 0) or (Index > 3) then Index := 0;
  FCurrentPage := Index;
  tabWorkbench.Visible := Index = 0;
  tabAssets.Visible := Index = 1;
  tabPresets.Visible := Index = 2;
  tabSettings.Visible := Index = 3;
  navWorkbench.Selected := Index = 0;
  navAssets.Selected := Index = 1;
  navPresets.Selected := Index = 2;
  navSettings.Selected := Index = 3;
  case Index of
    0:
      begin
        lblPageTitle.Caption := '工作台';
        lblPageSub.Caption := '选择系统字体，生成 Z-Photonic 光栅引擎可直接读取的 .zFont';
      end;
    1:
      begin
        lblPageTitle.Caption := '资产库';
        lblPageSub.Caption := '扫描并读回 .zFont 资产，用 TFontRaster 真实渲染每个字体';
      end;
    2:
      begin
        lblPageTitle.Caption := '构建预设';
        lblPageSub.Caption := '可复用的字体参数：9 套内置预设 + 用户自定义预设';
      end;
    3:
      begin
        lblPageTitle.Caption := '设置与集成';
        lblPageSub.Caption := '主题、输出目录，以及 CLI / MCP 接入配置';
      end;
  end;
  if Index = 1 then
  begin
    if (Length(FAssets) > 0) and ((FSelectedAssetIndex < 0) or (FSelectedAssetIndex >= Length(FAssets))) then
      SelectAsset(ChooseDefaultAssetIndex);
  end
  else if Index = 2 then
  begin
    if lbPresets.ItemIndex >= 0 then
      ShowPresetDetail(lbPresets.ItemIndex);
  end;
end;

procedure TZFontStudioForm.navItemClick(Sender: TObject);
begin
  if Sender is TControl then
    SwitchPage(TControl(Sender).Tag);
end;

procedure TZFontStudioForm.btnTopRefreshClick(Sender: TObject);
begin
  edtAssetDir.Text := Trim(edtOut.Text);
  ScanAssets(edtAssetDir.Text);
  if FCurrentPage = 1 then
  begin
    if Length(FAssets) > 0 then
      SelectAsset(ChooseDefaultAssetIndex)
    else
      ClearAssetDetail;
  end;
  LogLine(Format('已刷新资产库：输出目录 %s，发现 %d 个 .zFont', [Trim(edtOut.Text), Length(FAssets)]));
  SetStatus(Format('已刷新 · %d 个 .zFont 资产', [Length(FAssets)]));
end;

procedure TZFontStudioForm.SetDarkTheme(Dark: Boolean);
begin
  FSettings.ThemeDark := Dark;
  ApplyTheme;
  if not FDemoMode then
    SaveQuiet;
  if Dark then
    LogLine('已切换主题：深色 · Midnight Indigo')
  else
    LogLine('已切换主题：浅色 · Flux Workbench');
end;

procedure TZFontStudioForm.btnTopThemeClick(Sender: TObject);
begin
  SetDarkTheme(not FSettings.ThemeDark);
end;

procedure TZFontStudioForm.edtFontFilterChange(Sender: TObject);
begin
  if FUpdatingUi then Exit;
  RefreshFontList(FSelectedFont);
end;

procedure TZFontStudioForm.lbFontsDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
var
  lb: TCheckListBox;
  cnv: TCanvas;
  rowBg, textCol: TColor;
  chkL, chkT, cy: Integer;
  chk: TRect;
  nm: string;
  th: Integer;
begin
  lb := Control as TCheckListBox;
  cnv := lb.Canvas;
  if odSelected in State then
    rowBg := CurrentTheme.AccentSoft
  else
    rowBg := CurrentTheme.Surface;
  cnv.Brush.Style := bsSolid;
  cnv.Brush.Color := rowBg;
  cnv.FillRect(ARect);
  if odSelected in State then
  begin
    cnv.Brush.Color := CurrentTheme.Accent;
    cnv.FillRect(ARect.Left, ARect.Top + 4, ARect.Left + 3, ARect.Bottom - 4);
  end;

  cy := (ARect.Top + ARect.Bottom) div 2;
  chkL := ARect.Left + 12;
  chkT := cy - 8;
  chk := Rect(chkL, chkT, chkL + 16, chkT + 16);

  if (Index >= 0) and (Index < lb.Items.Count) then
  begin
    if lb.Checked[Index] then
    begin
      cnv.Pen.Style := psClear;
      cnv.Brush.Style := bsSolid;
      cnv.Brush.Color := CurrentTheme.Accent;
      cnv.RoundRect(chk.Left, chk.Top, chk.Right, chk.Bottom, 8, 8);
      DrawFSIcon(cnv, ikCheck, chk.Left + 3, chk.Top + 3, 10, CurrentTheme.OnAccent, 2);
    end
    else
    begin
      cnv.Brush.Style := bsClear;
      cnv.Pen.Style := psSolid;
      cnv.Pen.Width := 1;
      cnv.Pen.Color := CurrentTheme.BorderStrong;
      cnv.RoundRect(chk.Left, chk.Top, chk.Right, chk.Bottom, 8, 8);
    end;

    nm := lb.Items[Index];
    cnv.Brush.Style := bsClear;
    cnv.Font.Assign(lb.Font);
    cnv.Font.Name := ThemeUiFont;
    cnv.Font.Height := -13;
    cnv.Font.Style := [];
    cnv.Font.Color := CurrentTheme.TextPrimary;
    th := cnv.TextHeight('国');
    cnv.TextOut(chk.Right + 10, cy - th div 2, nm);

    cnv.Font.Name := nm;
    cnv.Font.Height := -13;
    cnv.Font.Color := CurrentTheme.TextMuted;
    cnv.TextOut(ARect.Right - 12 - cnv.TextWidth('Aa'), cy - cnv.TextHeight('Aa') div 2, 'Aa');
  end;
end;

procedure TZFontStudioForm.lbFontsClick(Sender: TObject);
begin
  if FUpdatingUi then Exit;
  if (lbFonts.ItemIndex >= 0) and (lbFonts.ItemIndex < lbFonts.Items.Count) then
    SetSelectedFont(lbFonts.Items[lbFonts.ItemIndex]);
  UpdateBatchCaption;
  lbFonts.Invalidate;
end;

procedure TZFontStudioForm.lbFontsClickCheck(Sender: TObject);
begin
  if FUpdatingUi then Exit;
  UpdateBatchCaption;
  lbFonts.Invalidate;
end;

procedure TZFontStudioForm.cmbPresetChange(Sender: TObject);
begin
  if FUpdatingUi then Exit;
  if (cmbPreset.ItemIndex >= 0) and (cmbPreset.ItemIndex < Length(FPresets)) then
  begin
    ApplyPresetToUi(FPresets[cmbPreset.ItemIndex]);
    lbPresets.ItemIndex := cmbPreset.ItemIndex;
    ShowPresetDetail(cmbPreset.ItemIndex);
    LogLine('切换预设：' + FPresets[cmbPreset.ItemIndex].Name);
  end;
end;

procedure TZFontStudioForm.cmbCharsetChange(Sender: TObject);
begin
  if FUpdatingUi then Exit;
  { English and sample are pure ASCII defaults; the Emoji switch stays an
    independent option and can still be re-enabled by the user afterwards. }
  if (cmbCharset.ItemIndex = 1) or (cmbCharset.ItemIndex = 3) or (cmbCharset.ItemIndex = 4) then
  begin
    FUpdatingUi := True;
    try
      tgEmoji.Checked := False;
    finally
      FUpdatingUi := False;
    end;
  end;
  RefreshCurrentPresetUi;
end;

procedure TZFontStudioForm.edtOptionChange(Sender: TObject);
begin
  if FUpdatingUi then Exit;
  RefreshCurrentPresetUi;
end;

procedure TZFontStudioForm.tgOptionChange(Sender: TObject);
begin
  if FUpdatingUi then Exit;
  tgBeautify.Enabled := tgAA.Checked;
  RefreshCurrentPresetUi;
end;

procedure TZFontStudioForm.paintPreviewPaint(Sender: TObject);
var
  cnv: TCanvas;
  w, h, mainH, secondH, thirdH, y: Integer;
  fontName, s1, s2, s3, s4: string;
  p: TFontPreset;
  styles: TFontStyles;

  procedure DrawLine(const txt: string; aHeight, aY: Integer; aColor: TColor; aStyles: TFontStyles);
  begin
    cnv.Brush.Style := bsClear;
    cnv.Font.Name := fontName;
    cnv.Font.Height := -aHeight;
    cnv.Font.Quality := fqClearType;
    cnv.Font.Style := aStyles;
    cnv.Font.Color := aColor;
    cnv.TextOut(20, aY, txt);
  end;

begin
  try
    cnv := paintPreview.Canvas;
  except
    on E: Exception do
    begin
      Exit;
    end;
  end;
  w := paintPreview.Width;
  h := paintPreview.Height;
  cnv.Brush.Style := bsSolid;
  cnv.Brush.Color := CurrentTheme.StageBg;
  cnv.FillRect(Rect(0, 0, w, h));
  cnv.Brush.Style := bsClear;

  fontName := FSelectedFont;
  if Trim(fontName) = '' then
    fontName := 'Microsoft YaHei UI';
  p := GetUiPreset;
  mainH := Max(22, Min(44, Round(p.FontSize * 0.86)));
  secondH := Max(15, Min(24, Round(p.FontSize * 0.46)));
  thirdH := Max(14, Min(20, Round(p.FontSize * 0.4)));

  if p.CharsetASCII and (not p.CharsetCore) and (not p.CharsetGBK) and (not p.CharsetFULL) then
  begin
    s1 := 'Z-FontStudio · Clear & Sharp';
    s2 := 'abcdefghijklmnopqrstuvwxyz';
    s3 := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    s4 := '0123456789 !@#$%^&*()_+-=[]{};:,.<>/?';
  end
  else if p.CharsetFULL then
  begin
    s1 := FSDefaultSampleText;
    s2 := 'Z-FontStudio · 0123456789 · 日本語かな · 한국어';
    s3 := '中文符号：，。！？【】《》“”·—… · देवनागरी';
    if p.CharsetEmoji then
      s4 := 'Symbols: ★ ☆ ♥ ♫ ☎ ✉ ✓ ☀ ☁'
    else
      s4 := 'All BMP scripts · 中文 / English / 日本語 / 한국어 / संस्कृत';
  end
  else
  begin
    s1 := FSDefaultSampleText;
    s2 := 'Z-FontStudio · 0123456789';
    s3 := '中文符号：，。！？【】《》“”·—…';
    if p.CharsetEmoji then
      s4 := 'Symbols: ★ ☆ ♥ ♫ ☎ ✉ ✓ ☀ ☁'
    else
      s4 := '中文简体 + 繁体 · 英文与符号 · 无 Emoji';
  end;

  styles := [];
  if p.Bold then styles := styles + [fsBold];
  if p.Italic then styles := styles + [fsItalic];

  y := 20;
  DrawLine(s1, mainH, y, CurrentTheme.StageText, styles);
  Inc(y, Round(mainH * 1.25) + 10);
  DrawLine(s2, secondH, y, CurrentTheme.StageText, styles);
  Inc(y, Round(secondH * 1.25) + 18);
  DrawLine(s3, thirdH, y, CurrentTheme.StageMuted, styles);
  Inc(y, Round(thirdH * 1.25) + 14);
  DrawLine(s4, thirdH, y, CurrentTheme.Accent, []);
  if (p.Antialias and p.Beautify) and (h > 120) then
  begin
    cnv.Brush.Style := bsSolid;
    cnv.Brush.Color := CurrentTheme.Accent;
    cnv.FillRect(20, h - 14, 92, h - 10);
    cnv.Brush.Style := bsClear;
  end;
end;

procedure TZFontStudioForm.btnBrowseOutDirClick(Sender: TObject);
var
  d: string;
begin
  d := CurrentOutDirAbsolute;
  if DirectoryExists(d) then
    dlgSelectDir.InitialDir := d;
  if dlgSelectDir.Execute then
  begin
    edtOut.Text := PathUnderBaseRel(ExcludeTrailingPathDelimiter(dlgSelectDir.FileName));
    RefreshCurrentPresetUi;
    SetStatus('输出目录已改为：' + edtOut.Text);
  end;
end;

procedure TZFontStudioForm.btnBuildClick(Sender: TObject);
var
  p: TFontPreset;
  outDir: string;
  names: TStringList;
begin
  if Trim(FSelectedFont) = '' then
  begin
    LogLine('请先在系统字体列表中选择一个字体。');
    SetStatus('未选择字体');
    Exit;
  end;
  if FBuildWorker <> nil then
  begin
    LogLine('已有后台构建任务在运行，请等待完成或点击「取消构建」。');
    Exit;
  end;
  p := GetUiPreset;
  outDir := CurrentOutDirAbsolute;
  LogLine(Format('开始后台构建：%s · %d pt · %s · Emoji=%s · AA=%s · 美化=%s', [FSelectedFont, p.FontSize, UpperCase(PresetCharsetMode(p)), BoolToStr(p.CharsetEmoji, True), BoolToStr(p.Antialias, True), BoolToStr(p.Beautify, True)]));
  names := TStringList.Create;
  try
    names.Add(FSelectedFont);
    StartBuildJob(names, p, outDir, True);
  finally
    names.Free;
  end;
end;

procedure TZFontStudioForm.btnBatchClick(Sender: TObject);
var
  i: Integer;
  names: TStringList;
  p: TFontPreset;
  outDir: string;
begin
  if FBuildWorker <> nil then
  begin
    LogLine('已有后台构建任务在运行，请等待完成或点击「取消构建」。');
    Exit;
  end;
  names := TStringList.Create;
  try
    for i := 0 to lbFonts.Items.Count - 1 do
      if lbFonts.Checked[i] then
        names.Add(lbFonts.Items[i]);
    if names.Count = 0 then
    begin
      LogLine('批量构建：请先在左侧字体列表中勾选一个或多个字体。');
      SetStatus('未勾选字体');
      Exit;
    end;
    p := GetUiPreset;
    outDir := CurrentOutDirAbsolute;
    LogLine(Format('开始后台批量构建：%d 个字体 · %d pt · %s · Emoji=%s · 并行子进程最多 3 个', [names.Count, p.FontSize, UpperCase(PresetCharsetMode(p)), BoolToStr(p.CharsetEmoji, True)]));
    StartBuildJob(names, p, outDir, False);
  finally
    names.Free;
  end;
end;

procedure TZFontStudioForm.StartBuildJob(names: TStringList; const p: TFontPreset; const outDir: string; singleMode: Boolean);
var
  cliPath: string;
begin
  if names.Count = 0 then Exit;
  cliPath := IncludeTrailingPathDelimiter(OutBaseDir) + 'zfontstudio-cli.exe';
  if not FileExists(cliPath) then
  begin
    LogLine('无法启动后台构建：找不到子进程 CLI ' + cliPath);
    SetStatus('后台构建失败：缺少 zfontstudio-cli.exe');
    Exit;
  end;
  FBuildTotal := names.Count;
  FBuildDone := 0;
  FBuildSucceeded := 0;
  FBuildFailed := 0;
  FBuildSingleMode := singleMode;
  FBuildFailText := '';
  FBuildLastFile := '';
  FBuildLastMessage := '';
  FBuildLastGlyphs := 0;
  FBuildLastBytes := 0;
  FBuildLastElapsedMs := 0;
  SetBuildBusy(True);
  lblBuildStatus.Caption := Format('后台构建已启动（%d 个字体，独立子进程并行）…', [names.Count]);
  badgeLogStatus.Caption := 'RUNNING';
  badgeLogStatus.Tone := tnAccent;
  SetStatus(lblBuildStatus.Caption);
  FBuildWorker := TFSBuildWorker.Create(cliPath, outDir, names, p, 3);
  tmrBuildPoll.Enabled := True;
end;

procedure TZFontStudioForm.tmrBuildPollTimer(Sender: TObject);
var
  evList: TList;
  i: Integer;
begin
  if FBuildWorker = nil then
  begin
    tmrBuildPoll.Enabled := False;
    Exit;
  end;
  evList := TList.Create;
  try
    FBuildWorker.DrainEvents(evList);
    for i := 0 to evList.Count - 1 do
      HandleBuildEvent(TFSBuildEvent(evList[i]));
  finally
    for i := 0 to evList.Count - 1 do
      TObject(evList[i]).Free;
    evList.Free;
  end;
end;

procedure TZFontStudioForm.HandleBuildEvent(ev: TFSBuildEvent);
begin
  case ev.Kind of
    bekItemStarted:
      begin
        lblBuildStatus.Caption := Format('后台构建 (%d/%d)：%s', [ev.Index, ev.Total, ev.FontName]);
        SetStatus(lblBuildStatus.Caption);
        if not FBuildSingleMode then
          LogLine(Format('  [%d/%d] 子进程启动：%s', [ev.Index, ev.Total, ev.FontName]));
      end;
    bekItemDone:
      begin
        Inc(FBuildDone);
        if ev.OK then
        begin
          Inc(FBuildSucceeded);
          FBuildLastFile := ev.FileName;
          FBuildLastGlyphs := ev.GlyphCount;
          FBuildLastBytes := ev.ByteSize;
          FBuildLastElapsedMs := ev.ElapsedMs;
          LogLine(Format('  [%d/%d] %s → %s · %d 字形 · %.1f KB · %d ms', [FBuildDone, FBuildTotal, ev.FontName, ev.FileName, ev.GlyphCount, ev.ByteSize / 1024, ev.ElapsedMs]));
        end
        else
        begin
          Inc(FBuildFailed);
          FBuildLastMessage := ev.Message;
          FBuildFailText := FBuildFailText + IfThen(FBuildFailText = '', '', '、') + ev.FontName;
          LogLine(Format('  [%d/%d] %s 失败：%s', [FBuildDone, FBuildTotal, ev.FontName, ev.Message]));
        end;
        if FBuildTotal > 0 then
          pbBuild.Position := Min(100, Round(FBuildDone * 100.0 / FBuildTotal));
        lblBuildStatus.Caption := Format('后台构建进度 %d / %d（成功 %d，失败 %d）…', [FBuildDone, FBuildTotal, FBuildSucceeded, FBuildFailed]);
        SetStatus(lblBuildStatus.Caption);
      end;
    bekDone:
      FinishBuild(ev);
  end;
end;

procedure TZFontStudioForm.FinishBuild(const ev: TFSBuildEvent);
var
  msg, failText: string;
begin
  tmrBuildPoll.Enabled := False;
  if FBuildWorker <> nil then
  begin
    FBuildWorker.WaitFor;
    FreeAndNil(FBuildWorker);
  end;
  SetBuildBusy(False);
  lblBuildStatus.Visible := True;
  if ev.Canceled then
  begin
    msg := Format('构建已取消：完成 %d / %d（成功 %d，失败 %d）', [FBuildDone, FBuildTotal, FBuildSucceeded, FBuildFailed]);
    lblBuildStatus.Caption := msg;
    LogLine(msg);
    badgeLogStatus.Caption := 'CANCELLED';
    badgeLogStatus.Tone := tnWarning;
    SetStatus(msg);
  end
  else if FBuildSingleMode then
  begin
    if FBuildSucceeded > 0 then
    begin
      msg := Format('构建成功：%s · %d 字形 · %.1f KB · %d ms', [FBuildLastFile, FBuildLastGlyphs, FBuildLastBytes / 1024, FBuildLastElapsedMs]);
      lblBuildStatus.Caption := msg;
      LogLine(msg);
      badgeLogStatus.Caption := 'BUILT';
      badgeLogStatus.Tone := tnSuccess;
      SetStatus('构建成功：' + FBuildLastFile);
      SaveQuiet;
    end
    else
    begin
      msg := '构建失败：' + FBuildLastMessage;
      lblBuildStatus.Caption := msg;
      LogLine(msg);
      badgeLogStatus.Caption := 'ERROR';
      badgeLogStatus.Tone := tnDanger;
      SetStatus('构建失败');
    end;
  end
  else
  begin
    failText := FBuildFailText;
    msg := Format('批量完成：成功 %d / %d%s', [FBuildSucceeded, FBuildTotal, IfThen(ev.Failed > 0, ' · 失败 ' + failText, '')]);
    lblBuildStatus.Caption := msg;
    LogLine(msg);
    if FBuildSucceeded > 0 then
    begin
      badgeLogStatus.Caption := 'BUILT';
      badgeLogStatus.Tone := tnSuccess;
      SetStatus(msg);
      SaveQuiet;
    end
    else
    begin
      badgeLogStatus.Caption := 'ERROR';
      badgeLogStatus.Tone := tnDanger;
      SetStatus(msg);
    end;
  end;
  if FBuildSucceeded > 0 then
  begin
    edtAssetDir.Text := Trim(edtOut.Text);
    ScanAssets(Trim(edtAssetDir.Text));
  end;
end;

procedure TZFontStudioForm.btnCancelBuildClick(Sender: TObject);
begin
  if FBuildWorker = nil then Exit;
  FBuildWorker.RequestCancel;
  btnCancelBuild.Enabled := False;
  lblBuildStatus.Caption := '正在取消后台构建，等待子进程退出…';
  SetStatus('正在取消构建…');
  LogLine('用户请求取消构建，正在终止子进程…');
end;

procedure TZFontStudioForm.btnSelfCheckClick(Sender: TObject);
var
  tmpDir, textReport, jsonReport: string;
  ok: Boolean;
  i: Integer;
  sl: TStringList;
begin
  tmpDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) + 'ZFontStudio\ui_selfcheck';
  ForceDirectories(tmpDir);
  LogLine('开始端到端自检：构建 → 读回 → 渲染预览 …');
  SetBuildBusy(True);
  ok := Doctor(tmpDir, True, textReport, jsonReport);
  SetBuildBusy(False);
  if ok then
  begin
    lblBuildStatus.Caption := '端到端自检通过 PASS';
    badgeLogStatus.Caption := 'PASS';
    badgeLogStatus.Tone := tnSuccess;
    SetStatus('端到端自检通过 PASS');
  end
  else
  begin
    lblBuildStatus.Caption := '端到端自检失败 FAIL';
    badgeLogStatus.Caption := 'FAIL';
    badgeLogStatus.Tone := tnDanger;
    SetStatus('端到端自检失败 FAIL');
  end;
  LogLine('自检结果：' + IfThen(ok, 'PASS', 'FAIL'));
  if Trim(textReport) <> '' then
  begin
    sl := TStringList.Create;
    try
      sl.Text := textReport;
      for i := 0 to sl.Count - 1 do
        LogLine('  ' + sl[i]);
    finally
      sl.Free;
    end;
  end;
  memSettingsDoctor.Text := textReport;
end;

procedure TZFontStudioForm.ScanAssets(const ADir: string);
var
  resolved, err: string;
  i: Integer;
begin
  resolved := ResolveOutputDir(Trim(ADir), OutBaseDir);
  if Trim(ADir) = '' then
    resolved := ResolveOutputDir(FSDefaultOutputDir, OutBaseDir);
  ScanLibrary(resolved, FAssets, err);
  lbAssets.Items.BeginUpdate;
  try
    lbAssets.Items.Clear;
    for i := 0 to Length(FAssets) - 1 do
      lbAssets.Items.Add(FAssets[i].FileName);
  finally
    lbAssets.Items.EndUpdate;
  end;
  badgeAssetCount.Caption := Format('%d 个资产', [Length(FAssets)]);
  FSelectedAssetIndex := -1;
  if lbAssets.Items.Count > 0 then
    lbAssets.ItemIndex := 0
  else
    lbAssets.ItemIndex := -1;
  if Trim(err) <> '' then
    LogLine('扫描资产失败：' + err);
  if FCurrentPage = 1 then
  begin
    if Length(FAssets) > 0 then
      SelectAsset(ChooseDefaultAssetIndex)
    else
      ClearAssetDetail;
  end;
end;

function TZFontStudioForm.ChooseDefaultAssetIndex: Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to Length(FAssets) - 1 do
    if Pos('(CORE)', UpperCase(FAssets[i].FileName)) > 0 then
    begin
      Result := i;
      Break;
    end;
  if Result >= Length(FAssets) then Result := 0;
end;

procedure TZFontStudioForm.ClearAssetDetail;
begin
  FSelectedAssetIndex := -1;
  lblAssetTitle.Caption := '选择一个 .zFont 资产';
  lblAssetFontInfo.Caption := '—';
  lblAssetGlyphs.Caption := '字形 —';
  lblAssetSize.Caption := '字号 —';
  lblAssetAtlas.Caption := '图集 —';
  lblAssetBytes.Caption := '体积 —';
  lblAssetPath.Caption := '输出目录：' + Trim(edtAssetDir.Text);
  imgAssetPreview.Visible := False;
  lblAssetNote.Caption := '预览由 TFontRaster.DrawText 从 .zFont 读回渲染，所见即光栅引擎实际字形。';
end;

procedure TZFontStudioForm.SelectAsset(Index: Integer);
var
  a: TFSAssetInfo;
begin
  if (Index < 0) or (Index >= Length(FAssets)) then
  begin
    ClearAssetDetail;
    Exit;
  end;
  FSelectedAssetIndex := Index;
  if lbAssets.ItemIndex <> Index then
    lbAssets.ItemIndex := Index;
  a := FAssets[Index];
  lblAssetTitle.Caption := a.FileName;
  lblAssetFontInfo.Caption := Format('%s · %d pt · 字形 %d（请求 %d）', [a.FontInfo, a.FontSize, a.GlyphCount, a.RequestedGlyphs]);
  lblAssetGlyphs.Caption := Format('字形 %d / 请求 %d', [a.GlyphCount, a.RequestedGlyphs]);
  lblAssetSize.Caption := Format('字号 %d pt', [a.FontSize]);
  lblAssetAtlas.Caption := Format('图集 %d × %d', [a.AtlasW, a.AtlasH]);
  lblAssetBytes.Caption := Format('体积 %.1f KB', [a.ByteSize / 1024]);
  lblAssetPath.Caption := Format('输出目录：%s  ·  %s', [Trim(edtAssetDir.Text), a.FileName]);
  lblAssetNote.Caption := '预览由 TFontRaster.DrawText 从 .zFont 读回渲染，所见即光栅引擎实际字形。';
  RenderSelectedAssetPreview;
end;

procedure TZFontStudioForm.RenderSelectedAssetPreview;
var
  rr: TFSRenderResult;
  tmp, pngPath: string;
begin
  if (FSelectedAssetIndex < 0) or (FSelectedAssetIndex >= Length(FAssets)) then
  begin
    imgAssetPreview.Visible := False;
    Exit;
  end;
  tmp := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP'));
  if tmp = '' then tmp := IncludeTrailingPathDelimiter(OutBaseDir) + 'Temp\';
  pngPath := IncludeTrailingPathDelimiter(tmp) + 'ZFontStudio\ui_asset_preview.png';
  FPreviewPng := pngPath;
  try
    if RenderPreview(FAssets[FSelectedAssetIndex].ZFontPath, '', pngPath, 1200, 520, FSettings.ThemeDark, rr) then
    begin
      try
        imgAssetPreview.Picture.LoadFromFile(pngPath);
        imgAssetPreview.Visible := True;
      except
        on E: Exception do
        begin
          imgAssetPreview.Visible := False;
          LogLine('读取预览图失败：' + E.Message);
        end;
      end;
    end
    else
    begin
      imgAssetPreview.Visible := False;
      LogLine('渲染预览失败：' + rr.Message);
    end;
  except
    on E: Exception do
    begin
      imgAssetPreview.Visible := False;
      LogLine('渲染预览异常：' + E.Message);
    end;
  end;
end;

procedure TZFontStudioForm.btnScanAssetsClick(Sender: TObject);
begin
  if Length(FAssets) > 0 then
    SelectAsset(ChooseDefaultAssetIndex)
  else
    ClearAssetDetail;
  LogLine(Format('扫描资产：输出目录 %s，发现 %d 个 .zFont', [Trim(edtAssetDir.Text), Length(FAssets)]));
  SetStatus(Format('资产库已更新 · %d 个 .zFont', [Length(FAssets)]));
end;

procedure TZFontStudioForm.lbAssetsDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
var
  lb: TListBox;
  cnv: TCanvas;
  rowBg: TColor;
  a: TFSAssetInfo;
  x0, y0: Integer;
begin
  lb := Control as TListBox;
  cnv := lb.Canvas;
  if odSelected in State then
    rowBg := CurrentTheme.AccentSoft
  else
    rowBg := CurrentTheme.Surface;
  cnv.Brush.Style := bsSolid;
  cnv.Brush.Color := rowBg;
  cnv.FillRect(ARect);
  if odSelected in State then
  begin
    cnv.Brush.Color := CurrentTheme.Accent;
    cnv.FillRect(ARect.Left, ARect.Top + 4, ARect.Left + 3, ARect.Bottom - 4);
  end;

  if (Index < 0) or (Index >= Length(FAssets)) then Exit;
  a := FAssets[Index];

  cnv.Pen.Style := psClear;
  cnv.Brush.Style := bsSolid;
  cnv.Brush.Color := CurrentTheme.SurfaceAlt;
  cnv.RoundRect(ARect.Left + 13, ARect.Top + 13, ARect.Left + 49, ARect.Top + 49, 16, 16);
  cnv.Brush.Style := bsClear;
  cnv.Font.Name := ThemeUiFont;
  cnv.Font.Height := -13;
  cnv.Font.Style := [fsBold];
  cnv.Font.Color := CurrentTheme.Accent;
  cnv.TextOut(ARect.Left + 21, ARect.Top + 22, 'zF');

  x0 := ARect.Left + 62;
  y0 := ARect.Top + 8;
  cnv.Font.Assign(lb.Font);
  cnv.Font.Name := ThemeUiFont;
  cnv.Font.Height := -13;
  cnv.Font.Style := [fsBold];
  cnv.Font.Color := CurrentTheme.TextPrimary;
  cnv.Brush.Style := bsClear;
  cnv.TextOut(x0, y0, a.FileName);

  cnv.Font.Height := -12;
  cnv.Font.Style := [];
  cnv.Font.Color := CurrentTheme.TextSecondary;
  cnv.TextOut(x0, y0 + 19, Format('%s · %d pt', [a.FontInfo, a.FontSize]));

  cnv.Font.Height := -11;
  cnv.Font.Color := CurrentTheme.TextMuted;
  cnv.TextOut(x0, y0 + 37, Format('%d 字形 · %d×%d · %.1f KB', [a.GlyphCount, a.AtlasW, a.AtlasH, a.ByteSize / 1024]));
end;

procedure TZFontStudioForm.lbAssetsClick(Sender: TObject);
begin
  if FUpdatingUi then Exit;
  if (lbAssets.ItemIndex >= 0) and (lbAssets.ItemIndex < Length(FAssets)) then
    SelectAsset(lbAssets.ItemIndex);
end;

procedure TZFontStudioForm.btnRenderAssetClick(Sender: TObject);
begin
  RenderSelectedAssetPreview;
  if (FSelectedAssetIndex >= 0) and (FSelectedAssetIndex < Length(FAssets)) then
  begin
    LogLine('已重新渲染预览：' + FAssets[FSelectedAssetIndex].FileName);
    SetStatus('已重新渲染：' + FAssets[FSelectedAssetIndex].FileName);
  end;
end;

procedure TZFontStudioForm.btnCopyAssetPathClick(Sender: TObject);
var
  p: string;
begin
  if (FSelectedAssetIndex < 0) or (FSelectedAssetIndex >= Length(FAssets)) then Exit;
  p := FAssets[FSelectedAssetIndex].ZFontPath;
  try
    Clipboard.AsText := p;
    LogLine('已复制路径：' + FAssets[FSelectedAssetIndex].FileName);
    SetStatus('已复制 .zFont 路径');
  except
  end;
end;

procedure TZFontStudioForm.lbPresetsDrawItem(Control: TWinControl; Index: Integer; ARect: TRect; State: TOwnerDrawState);
var
  lb: TListBox;
  cnv: TCanvas;
  rowBg: TColor;
  p: TFontPreset;
  tagText: string;
begin
  lb := Control as TListBox;
  cnv := lb.Canvas;
  if odSelected in State then
    rowBg := CurrentTheme.AccentSoft
  else
    rowBg := CurrentTheme.Surface;
  cnv.Brush.Style := bsSolid;
  cnv.Brush.Color := rowBg;
  cnv.FillRect(ARect);
  if odSelected in State then
  begin
    cnv.Brush.Color := CurrentTheme.Accent;
    cnv.FillRect(ARect.Left, ARect.Top + 5, ARect.Left + 3, ARect.Bottom - 5);
  end;

  if (Index < 0) or (Index >= Length(FPresets)) then Exit;
  p := FPresets[Index];
  cnv.Brush.Style := bsClear;
  cnv.Font.Assign(lb.Font);
  cnv.Font.Name := ThemeUiFont;
  cnv.Font.Height := -14;
  cnv.Font.Style := [fsBold];
  cnv.Font.Color := CurrentTheme.TextPrimary;
  cnv.TextOut(ARect.Left + 18, ARect.Top + 9, p.Name);

  cnv.Font.Height := -12;
  cnv.Font.Style := [];
  cnv.Font.Color := CurrentTheme.TextSecondary;
  cnv.TextOut(ARect.Left + 18, ARect.Top + 32, Format('%d pt · %s', [p.FontSize, PresetCharsetMode(p)]));
  if p.Antialias and p.Beautify then
  begin
    cnv.Font.Height := -11;
    cnv.Font.Color := CurrentTheme.Teal;
    cnv.TextOut(ARect.Left + 18, ARect.Top + 48, 'AA + 锐利美化');
  end
  else if p.Antialias then
  begin
    cnv.Font.Height := -11;
    cnv.Font.Color := CurrentTheme.TextMuted;
    cnv.TextOut(ARect.Left + 18, ARect.Top + 48, 'AA 标准管线');
  end;

  tagText := IfThen(p.Builtin, '内置', '用户');
  cnv.Font.Height := -11;
  cnv.Font.Style := [fsBold];
  cnv.Font.Color := CurrentTheme.Accent;
  cnv.TextOut(ARect.Right - 14 - cnv.TextWidth(tagText), ARect.Top + 12, tagText);
end;

procedure TZFontStudioForm.lbPresetsClick(Sender: TObject);
begin
  if FUpdatingUi then Exit;
  ShowPresetDetail(lbPresets.ItemIndex);
end;

procedure TZFontStudioForm.btnSavePresetClick(Sender: TObject);
var
  p, existing: TFontPreset;
  nm, id, savedPath, err: string;
begin
  nm := Trim(edtPresetName.Text);
  if nm = '' then
  begin
    if (lbPresets.ItemIndex >= 0) and (lbPresets.ItemIndex < Length(FPresets)) then
      nm := FPresets[lbPresets.ItemIndex].Name + ' 副本'
    else
      nm := '自定义预设';
  end;
  p := GetUiPreset;
  p.Name := nm;
  p.Description := 'UI 保存 · ' + PresetSummary(p);
  p.Builtin := False;
  id := NormalizePresetId(nm);
  if FindBuiltinPreset(id, existing) then
    id := 'user-' + id;
  p.Id := id;
  if SaveUserPreset(p, savedPath, err) then
  begin
    LogLine(Format('已保存用户预设：%s（%s）', [p.Name, p.Id]));
    SetStatus('已保存预设：' + p.Name);
    edtPresetName.Text := '';
    RefreshAllPresets(p.Id, False);
    ApplyPresetToUi(p);
  end
  else
  begin
    LogLine('保存预设失败：' + err);
    SetStatus('保存预设失败');
  end;
end;

procedure TZFontStudioForm.btnApplyPresetClick(Sender: TObject);
begin
  if (lbPresets.ItemIndex < 0) or (lbPresets.ItemIndex >= Length(FPresets)) then Exit;
  ApplyPresetToUi(FPresets[lbPresets.ItemIndex]);
  LogLine('已应用预设到工作台：' + FPresets[lbPresets.ItemIndex].Name);
  SetStatus('已应用预设：' + FPresets[lbPresets.ItemIndex].Name);
  SwitchPage(0);
end;

procedure TZFontStudioForm.btnCopyPresetClick(Sender: TObject);
var
  p: TFontPreset;
begin
  if (lbPresets.ItemIndex < 0) or (lbPresets.ItemIndex >= Length(FPresets)) then Exit;
  p := FPresets[lbPresets.ItemIndex];
  try
    Clipboard.AsText := PresetToJSON(p);
    LogLine('已复制预设 JSON：' + p.Name);
    SetStatus('已复制预设 JSON');
  except
  end;
end;

procedure TZFontStudioForm.tgDarkThemeChange(Sender: TObject);
begin
  if FUpdatingUi then Exit;
  SetDarkTheme(tgDarkTheme.Checked);
end;

procedure TZFontStudioForm.btnSettingsBrowseClick(Sender: TObject);
var
  d: string;
begin
  d := ResolveOutputDir(Trim(edtSettingsOut.Text), OutBaseDir);
  if DirectoryExists(d) then
    dlgSelectDir.InitialDir := d;
  if dlgSelectDir.Execute then
    edtSettingsOut.Text := PathUnderBaseRel(ExcludeTrailingPathDelimiter(dlgSelectDir.FileName));
end;

procedure TZFontStudioForm.btnSettingsSaveClick(Sender: TObject);
var
  d: string;
begin
  d := Trim(edtSettingsOut.Text);
  if d = '' then d := FSDefaultOutputDir;
  FSettings.OutputDir := d;
  FSettings.ThemeDark := tgDarkTheme.Checked;
  try
    SaveSettings(FSettings);
  except
  end;
  edtOut.Text := d;
  edtAssetDir.Text := d;
  lblSettingsSaved.Caption := '已保存 ' + FormatDateTime('hh:nn:ss', Now);
  LogLine('设置已保存：输出目录 ' + d + ' · 主题 ' + IfThen(FSettings.ThemeDark, '深色', '浅色'));
  SetStatus('设置已保存');
end;

procedure TZFontStudioForm.btnCopyMcpClick(Sender: TObject);
begin
  try
    Clipboard.AsText := BuildMcpConfig(True);
    LogLine('已复制 MCP 配置（包含本机 zfontstudio-mcp.exe 路径）。');
    SetStatus('已复制 MCP 配置');
  except
  end;
end;

procedure TZFontStudioForm.btnCopyCliClick(Sender: TObject);
begin
  try
    Clipboard.AsText := 'zfontstudio-cli.exe build "Microsoft YaHei UI" --preset=core-sharp-36 --out=fonts --json';
    LogLine('已复制 CLI 示例命令。');
    SetStatus('已复制 CLI 示例');
  except
  end;
end;

procedure TZFontStudioForm.btnSettingsDoctorClick(Sender: TObject);
var
  tmpDir, textReport, jsonReport: string;
  ok: Boolean;
begin
  tmpDir := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) + 'ZFontStudio\ui_selfcheck';
  ForceDirectories(tmpDir);
  LogLine('设置页：开始端到端自检 …');
  SetBuildBusy(True);
  ok := Doctor(tmpDir, True, textReport, jsonReport);
  SetBuildBusy(False);
  memSettingsDoctor.Text := textReport;
  LogLine('设置页自检结果：' + IfThen(ok, 'PASS', 'FAIL'));
  SetStatus('端到端自检 ' + IfThen(ok, 'PASS', 'FAIL'));
end;

procedure TZFontStudioForm.FormCreate(Sender: TObject);
var
  i: Integer;
  s: string;
  presetId: string;
  ff: string;
begin
  FUpdatingUi := True;
  FDemoMode := False;
  FLaunchPage := 0;
  FSelectedAssetIndex := -1;
  FCurrentPage := 0;
  FPreviewPng := '';
  FBuildWorker := nil;
  FBuildTotal := 0;
  FBuildDone := 0;
  FBuildSucceeded := 0;
  FBuildFailed := 0;
  FBuildSingleMode := False;
  FBuildFailText := '';
  FBuildLastFile := '';
  FBuildLastMessage := '';
  FBuildLastGlyphs := 0;
  FBuildLastBytes := 0;
  FBuildLastElapsedMs := 0;
  FFontsAll := TStringList.Create;
  FFontsAll.Sorted := False;
  FFontsAll.Duplicates := dupIgnore;
  FFontsAll.CaseSensitive := False;

  FSettings := LoadSettings;

  for i := 1 to ParamCount do
  begin
    s := ParamStr(i);
    if SameText(s, '--demo') then
      FDemoMode := True
    else if SameText(s, '--theme=dark') then
      FSettings.ThemeDark := True
    else if SameText(s, '--theme=light') then
      FSettings.ThemeDark := False
    else if SameText(s, '--page=workbench') then
      FLaunchPage := 0
    else if SameText(s, '--page=assets') then
      FLaunchPage := 1
    else if SameText(s, '--page=presets') then
      FLaunchPage := 2
    else if SameText(s, '--page=settings') then
      FLaunchPage := 3;
  end;
  if FDemoMode then
  begin
    FSettings.OutputDir := FSDefaultOutputDir;
    FSettings.LastFont := 'Microsoft YaHei UI';
    FSettings.LastPresetId := 'core-sharp-28';
    if ParamCount > 0 then
    begin
      // explicit --theme flags were already applied above
    end;
  end;

  Constraints.MinWidth := 1120;
  Constraints.MinHeight := 720;
  dlgSelectDir.Title := '选择输出目录';
  tmrBuildPoll.Enabled := False;
  btnCancelBuild.Visible := False;
  pbBuild.Visible := False;
  SetCurrentTheme(FSettings.ThemeDark);
  ApplyFonts;

  { populate charset combo }
  cmbCharset.Items.Clear;
  cmbCharset.Items.Add('中文简繁 · 简体+繁体 + 英文与符号');
  cmbCharset.Items.Add('纯英文 · 95 个英文可打印字符');
  cmbCharset.Items.Add('全部字体 · 中/英/日/梵/韩等全 BMP');
  cmbCharset.Items.Add('GBK · 经典宽字符集（旧）');
  cmbCharset.Items.Add('快速示例 · ASCII 95（冒烟验证）');

  lbFonts.Style := lbOwnerDrawFixed;
  lbFonts.ItemHeight := 32;
  lbFonts.IntegralHeight := False;
  lbAssets.Style := lbOwnerDrawFixed;
  lbAssets.ItemHeight := 62;
  lbAssets.IntegralHeight := False;
  lbPresets.Style := lbOwnerDrawFixed;
  lbPresets.ItemHeight := 66;
  lbPresets.IntegralHeight := False;

  edtOut.Text := FSettings.OutputDir;
  edtSettingsOut.Text := FSettings.OutputDir;
  edtAssetDir.Text := FSettings.OutputDir;
  memMcp.Text := BuildMcpConfig(False);
  lblSettingsSaved.Caption := '保存在用户配置目录 settings.json';
  memSettingsDoctor.Text := '点击「运行端到端自检」查看结果。';

  RefreshAllPresets(FSettings.LastPresetId, True);
  if Trim(FSelectedFont) = '' then
    lblPreviewFont.Caption := '请选择字体';

  tgDarkTheme.Checked := FSettings.ThemeDark;
  ApplyTheme;
  SwitchPage(0);
  edtAssetDir.Text := Trim(edtOut.Text);

  FUpdatingUi := False;
  LogLine('Z-FontStudio ' + FSAppVersion + ' 启动 · 引擎 Z-FontBuilder ' + FBAppVersion + ' · FPC 3.2.2 / LCL');
  LogLine('主题：' + IfThen(FSettings.ThemeDark, '深色 · Midnight Indigo', '浅色 · Flux Workbench'));
  LogLine(Format('已加载 %d 套构建预设 · 输出目录 %s · 资产 %d', [Length(FPresets), Trim(edtOut.Text), Length(FAssets)]));
  badgeLogStatus.Caption := 'READY';
  badgeLogStatus.Tone := tnSuccess;
  lblBuildStatus.Caption := '就绪：选择字体与预设，点击「构建 .zFont」开始。';
  SwitchPage(FLaunchPage);
end;

procedure TZFontStudioForm.FormShow(Sender: TObject);
var
  target, nm: string;
  i, idx: Integer;
begin
  if not FFontsLoaded then
  begin
    FFontsLoaded := True;
    LoadSystemFonts;
    RefreshFontList(FSettings.LastFont);
    if FDemoMode then
    begin
      if FSettings.LastFont <> '' then target := FSettings.LastFont else target := 'Microsoft YaHei UI';
      idx := -1;
      for i := 0 to lbFonts.Items.Count - 1 do
        if SameText(lbFonts.Items[i], target) then
        begin
          idx := i;
          Break;
        end;
      if idx < 0 then
        for i := 0 to lbFonts.Items.Count - 1 do
          if SameText(lbFonts.Items[i], 'Tahoma') then
          begin
            idx := i;
            Break;
          end;
      if idx >= 0 then
      begin
        lbFonts.ItemIndex := idx;
        lbFonts.Checked[idx] := True;
        lbFonts.TopIndex := Max(0, idx - 4);
        SetSelectedFont(lbFonts.Items[idx]);
      end;
    end;
    if (FSelectedFont = '') and (lbFonts.Items.Count > 0) then
    begin
      lbFonts.ItemIndex := 0;
      SetSelectedFont(lbFonts.Items[0]);
    end;
    UpdateFontSelectionUi;
    LogLine(Format('已读取 %d 个系统字体家族 · 当前字体 %s', [FFontsAll.Count, Trim(FSelectedFont)]));
    LogLine('就绪：选择字体与预设，点击「构建 .zFont」或「构建所选」。');
    nm := Trim(FSelectedFont);
    if nm = '' then nm := 'fonts';
    SetStatus('就绪 · 输出目录: ' + Trim(edtOut.Text) + ' · 字体 ' + IntToStr(FFontsAll.Count) + ' · 预设 ' + IntToStr(Length(FPresets)));
  end;
  try
    ScanAssets(Trim(edtAssetDir.Text));
  except
    on E: Exception do
      LogLine('扫描资产失败：' + E.Message);
  end;
  LogLine(Format('资产库：输出目录 %s · 发现 %d 个 .zFont', [Trim(edtAssetDir.Text), Length(FAssets)]));
  SetStatus('就绪 · 输出目录: ' + Trim(edtOut.Text) + ' · 字体 ' + IntToStr(FFontsAll.Count) + ' · 预设 ' + IntToStr(Length(FPresets)) + ' · 资产 ' + IntToStr(Length(FAssets)));
  if FCurrentPage = 1 then
  begin
    if Length(FAssets) > 0 then
      SelectAsset(ChooseDefaultAssetIndex)
    else
      ClearAssetDetail;
  end;
  paintPreview.Invalidate;
  ActiveControl := nil;
end;

procedure TZFontStudioForm.HandleException(Sender: TObject; E: Exception);
var
  sl: TStringList;
begin
  sl := TStringList.Create;
  try
    try
      sl.Add(E.ClassName + ': ' + E.Message);
      sl.SaveToFile(IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'ui_error.log');
    except
    end;
  finally
    sl.Free;
  end;
end;

procedure TZFontStudioForm.FormDestroy(Sender: TObject);
begin
  tmrBuildPoll.Enabled := False;
  if FBuildWorker <> nil then
  begin
    FBuildWorker.RequestCancel;
    FBuildWorker.WaitFor;
    FreeAndNil(FBuildWorker);
  end;
  SaveQuiet;
  if FFontsAll <> nil then
    FreeAndNil(FFontsAll);
end;

end.