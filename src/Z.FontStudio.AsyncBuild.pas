{ Z-FontStudio - asynchronous multi-process build dispatcher }

unit Z.FontStudio.AsyncBuild;

{$MODE DELPHI}
{$H+}
{$CODEPAGE UTF8}

interface

uses
  Classes, SysUtils,
  Z.FontStudio.Types, Z.FontStudio.Service, Z.FontBuilder.Types, Z.FontBuilder.JSON;

type
  TFSBuildEventKind = (bekItemStarted, bekItemDone, bekDone);

  TFSBuildEvent = class
  public
    Kind: TFSBuildEventKind;
    Index: Integer;
    Total: Integer;
    FontName: string;
    FileName: string;
    Message: string;
    OK: Boolean;
    Canceled: Boolean;
    GlyphCount: Integer;
    AtlasW: Integer;
    AtlasH: Integer;
    ByteSize: Int64;
    ElapsedMs: Int64;
    Succeeded: Integer;
    Failed: Integer;
  end;

  { Runs one worker thread that dispatches one hidden child CLI process per
    font. Each child process owns its own Windows GDI DC and exits after
    building one .zFont, so the UI thread never blocks and GDI stays
    single-threaded per process. Events are drained by the UI timer. }
  TFSBuildWorker = class(TThread)
  private
    FFonts: TStringList;
    FPreset: TFontPreset;
    FOutDir: string;
    FCliPath: string;
    FMaxParallel: Integer;
    FCancelRequested: Boolean;
    FLock: TRTLCriticalSection;
    FEvents: TList;
    procedure Enqueue(ev: TFSBuildEvent);
    function IsCancelRequested: Boolean;
    procedure RunFallback;
    {$IFDEF MSWINDOWS}
    procedure RunChildProcesses;
    {$ENDIF}
  protected
    procedure Execute; override;
  public
    constructor Create(const ACliPath, AOutDir: string; AFonts: TStrings;
      const APreset: TFontPreset; AMaxParallel: Integer = 3);
    destructor Destroy; override;
    procedure RequestCancel;
    procedure DrainEvents(Dst: TList);
  end;

implementation

{$IFDEF MSWINDOWS}
uses
  Windows;
{$ENDIF}

const
  FSBuildPollMs = 40;

function BoolBit(B: Boolean): string;
begin
  if B then Result := '1' else Result := '0';
end;

function QuoteArg(const s: string): string;
var
  i, bs: Integer;
  c: Char;
  body: string;
begin
  body := '';
  bs := 0;
  for i := 1 to Length(s) do
  begin
    c := s[i];
    if c = '\' then
      Inc(bs)
    else if c = '"' then
    begin
      body := body + StringOfChar('\', bs * 2 + 1) + '"';
      bs := 0;
    end
    else
    begin
      if bs > 0 then
      begin
        body := body + StringOfChar('\', bs);
        bs := 0;
      end;
      body := body + c;
    end;
  end;
  if bs > 0 then body := body + StringOfChar('\', bs * 2);
  Result := '"' + body + '"';
end;

function BuildCommandLine(const cliPath, fontName, outDir: string; const p: TFontPreset): string;
begin
  Result := QuoteArg(cliPath) +
    ' build ' + QuoteArg(fontName) +
    ' --preset=' + QuoteArg(p.Id) +
    ' --size=' + IntToStr(p.FontSize) +
    ' --out=' + QuoteArg(outDir) +
    ' --overwrite --json' +
    ' --aa=' + BoolBit(p.Antialias) +
    ' --beautify=' + BoolBit(p.Beautify) +
    ' --bold=' + BoolBit(p.Bold) +
    ' --italic=' + BoolBit(p.Italic) +
    ' --charset=' + PresetCharsetMode(p) +
    ' --emoji=' + BoolBit(p.CharsetEmoji);
end;

function ReadTextFileBestEffort(const path: string): string;
var
  sl: TStringList;
begin
  Result := '';
  if not FileExists(path) then Exit;
  sl := TStringList.Create;
  try
    try
      sl.LoadFromFile(path);
      Result := sl.Text;
    except
      Result := '';
    end;
  finally
    sl.Free;
  end;
end;

function ExtractChildMessage(const raw: string; exitCode: DWORD): string;
var
  v: TJValue;
  err, m: string;
begin
  Result := '';
  if Trim(raw) <> '' then
  begin
    try
      if ParseJSON(raw, v, err) then
      begin
        try
          if (v <> nil) and (v.Kind = jkObject) then
          begin
            m := v.GetStr('message', '');
            if Trim(m) <> '' then Result := m;
            if Result = '' then
            begin
              m := v.GetStr('error', '');
              if Trim(m) <> '' then Result := m;
            end;
          end;
        finally
          v.Free;
        end;
      end;
    except
      Result := '';
    end;
  end;
  if Result = '' then
    Result := '子进程退出码 ' + IntToStr(Integer(exitCode));
end;

constructor TFSBuildWorker.Create(const ACliPath, AOutDir: string; AFonts: TStrings;
  const APreset: TFontPreset; AMaxParallel: Integer);
var
  i: Integer;
begin
  FCliPath := ACliPath;
  FOutDir := AOutDir;
  FPreset := APreset;
  FMaxParallel := AMaxParallel;
  if FMaxParallel < 1 then FMaxParallel := 1;
  if FMaxParallel > 8 then FMaxParallel := 8;
  FCancelRequested := False;
  InitCriticalSection(FLock);
  FEvents := TList.Create;
  FFonts := TStringList.Create;
  FFonts.Sorted := False;
  for i := 0 to AFonts.Count - 1 do
  begin
    if Trim(AFonts[i]) <> '' then
      FFonts.Add(AFonts[i]);
  end;
  inherited Create(False);
end;

destructor TFSBuildWorker.Destroy;
var
  i: Integer;
begin
  if FEvents <> nil then
  begin
    for i := 0 to FEvents.Count - 1 do
      TObject(FEvents[i]).Free;
    FEvents.Clear;
  end;
  FEvents.Free;
  FFonts.Free;
  DoneCriticalSection(FLock);
  inherited Destroy;
end;

procedure TFSBuildWorker.RequestCancel;
begin
  EnterCriticalSection(FLock);
  try
    FCancelRequested := True;
  finally
    LeaveCriticalSection(FLock);
  end;
end;

function TFSBuildWorker.IsCancelRequested: Boolean;
begin
  EnterCriticalSection(FLock);
  try
    Result := FCancelRequested;
  finally
    LeaveCriticalSection(FLock);
  end;
end;

procedure TFSBuildWorker.Enqueue(ev: TFSBuildEvent);
begin
  EnterCriticalSection(FLock);
  try
    FEvents.Add(ev);
  finally
    LeaveCriticalSection(FLock);
  end;
end;

procedure TFSBuildWorker.DrainEvents(Dst: TList);
var
  i: Integer;
begin
  EnterCriticalSection(FLock);
  try
    for i := 0 to FEvents.Count - 1 do
      Dst.Add(FEvents[i]);
    FEvents.Clear;
  finally
    LeaveCriticalSection(FLock);
  end;
end;

procedure TFSBuildWorker.Execute;
begin
  if FFonts.Count = 0 then
  begin
    Enqueue(TFSBuildEvent.Create);
    Exit;
  end;
  {$IFDEF MSWINDOWS}
  RunChildProcesses;
  {$ELSE}
  RunFallback;
  {$ENDIF}
end;

procedure TFSBuildWorker.RunFallback;
var
  i, succeeded, failed: Integer;
  a: TFSAssetInfo;
  elapsed: Int64;
  ok: Boolean;
  ev: TFSBuildEvent;
begin
  succeeded := 0;
  failed := 0;
  for i := 0 to FFonts.Count - 1 do
  begin
    if IsCancelRequested then Break;
    ev := TFSBuildEvent.Create;
    ev.Kind := bekItemStarted;
    ev.Index := i + 1;
    ev.Total := FFonts.Count;
    ev.FontName := FFonts[i];
    Enqueue(ev);
    try
      ok := BuildWithPreset(FFonts[i], FPreset, FOutDir, True, a, elapsed);
    except
      on E: Exception do
      begin
        ok := False;
        a.OK := False;
        a.Message := E.Message;
      end;
    end;
    ev := TFSBuildEvent.Create;
    ev.Kind := bekItemDone;
    ev.Index := i + 1;
    ev.Total := FFonts.Count;
    ev.FontName := FFonts[i];
    ev.OK := ok;
    ev.FileName := a.FileName;
    ev.Message := a.Message;
    ev.GlyphCount := a.GlyphCount;
    ev.AtlasW := a.AtlasW;
    ev.AtlasH := a.AtlasH;
    ev.ByteSize := a.ByteSize;
    ev.ElapsedMs := elapsed;
    Enqueue(ev);
    if ok then Inc(succeeded) else Inc(failed);
  end;
  ev := TFSBuildEvent.Create;
  ev.Kind := bekDone;
  ev.Total := FFonts.Count;
  ev.Succeeded := succeeded;
  ev.Failed := failed;
  ev.Canceled := IsCancelRequested;
  Enqueue(ev);
end;

{$IFDEF MSWINDOWS}
type
  TActiveChild = record
    Handle: THandle;
    Index: Integer;
    FontName: string;
    OutFile: string;
    StartTick: QWord;
  end;

procedure TFSBuildWorker.RunChildProcesses;
var
  active: array of TActiveChild;
  nextIdx, succeeded, failed, i: Integer;
  tempDir, outFile: string;
  sa: TSecurityAttributes;
  si: TStartupInfoW;
  pi: TProcessInformation;
  hOut: THandle;
  cmd, appW, cmdW, workW: WideString;
  okStart: Boolean;
  waitRc: DWORD;
  code: DWORD;
  raw: string;
  a: TFSAssetInfo;
  ev: TFSBuildEvent;
  cur: TActiveChild;
  procSeq: Integer;

  procedure CleanupActive(const ac: TActiveChild);
  begin
    if ac.Handle <> 0 then
      CloseHandle(ac.Handle);
    if (ac.OutFile <> '') and FileExists(ac.OutFile) then
      SysUtils.DeleteFile(ac.OutFile);
  end;

  procedure CancelAllActive;
  var
    k: Integer;
  begin
    for k := 0 to Length(active) - 1 do
    begin
      if active[k].Handle <> 0 then
      begin
        TerminateProcess(active[k].Handle, 1);
        WaitForSingleObject(active[k].Handle, 2000);
      end;
      CleanupActive(active[k]);
    end;
    SetLength(active, 0);
  end;

  function StartChild(const fontName: string; idx: Integer; out ac: TActiveChild): Boolean;
  var
    inheritable: Boolean;
  begin
    Result := False;
    ac.Handle := 0;
    ac.Index := idx;
    ac.FontName := fontName;
    ac.OutFile := IncludeTrailingPathDelimiter(tempDir) +
      'proc_' + IntToStr(GetCurrentProcessId) + '_' + IntToStr(procSeq) + '.json';
    Inc(procSeq);
    FillChar(sa, SizeOf(sa), 0);
    sa.nLength := SizeOf(sa);
    sa.bInheritHandle := True;
    hOut := CreateFileW(PWideChar(WideString(ac.OutFile)), GENERIC_WRITE,
      FILE_SHARE_READ or FILE_SHARE_WRITE, @sa, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, 0);
    if hOut = INVALID_HANDLE_VALUE then
      begin
        ac.OutFile := '';
        Exit;
      end;
    SetHandleInformation(hOut, HANDLE_FLAG_INHERIT, HANDLE_FLAG_INHERIT);
    FillChar(si, SizeOf(si), 0);
    si.cb := SizeOf(si);
    si.dwFlags := STARTF_USESTDHANDLES or STARTF_USESHOWWINDOW;
    si.wShowWindow := SW_HIDE;
    si.hStdInput := 0;
    si.hStdOutput := hOut;
    si.hStdError := hOut;
    FillChar(pi, SizeOf(pi), 0);
    cmd := BuildCommandLine(FCliPath, fontName, FOutDir, FPreset);
    appW := WideString(FCliPath);
    cmdW := WideString(cmd);
    workW := WideString(ExtractFileDir(FCliPath));
    okStart := CreateProcessW(PWideChar(appW), PWideChar(cmdW), @sa, nil, True,
      CREATE_NO_WINDOW, nil, PWideChar(workW), si, pi);
    CloseHandle(hOut);
    if not okStart then
      begin
        if FileExists(ac.OutFile) then SysUtils.DeleteFile(ac.OutFile);
        ac.OutFile := '';
        Exit;
      end;
    CloseHandle(pi.hThread);
    ac.Handle := pi.hProcess;
    ac.StartTick := GetTickCount64;
    Result := True;
  end;

begin
  succeeded := 0;
  failed := 0;
  nextIdx := 0;
  procSeq := 0;
  SetLength(active, 0);
  tempDir := IncludeTrailingPathDelimiter(SysUtils.GetEnvironmentVariable('TEMP')) +
    'ZFontStudio\proc_' + IntToStr(GetCurrentProcessId);
  if Trim(SysUtils.GetEnvironmentVariable('TEMP')) = '' then
    tempDir := IncludeTrailingPathDelimiter(ExtractFileDir(FCliPath)) + 'Temp\ZFontStudio\proc';
  ForceDirectories(tempDir);

  while (nextIdx < FFonts.Count) or (Length(active) > 0) do
  begin
    if IsCancelRequested then
    begin
      CancelAllActive;
      Break;
    end;

    { dispatch up to FMaxParallel independent child processes }
    while (nextIdx < FFonts.Count) and (Length(active) < FMaxParallel) and (not IsCancelRequested) do
    begin
      if StartChild(FFonts[nextIdx], nextIdx + 1, cur) then
      begin
        ev := TFSBuildEvent.Create;
        ev.Kind := bekItemStarted;
        ev.Index := nextIdx + 1;
        ev.Total := FFonts.Count;
        ev.FontName := FFonts[nextIdx];
        Enqueue(ev);
        SetLength(active, Length(active) + 1);
        active[Length(active) - 1] := cur;
        Inc(nextIdx);
      end
      else
      begin
        Inc(failed);
        ev := TFSBuildEvent.Create;
        ev.Kind := bekItemDone;
        ev.Index := nextIdx + 1;
        ev.Total := FFonts.Count;
        ev.FontName := FFonts[nextIdx];
        ev.OK := False;
        ev.Message := '无法启动子进程: ' + FCliPath;
        Enqueue(ev);
        Inc(nextIdx);
      end;
    end;

    { reap completed children }
    for i := Length(active) - 1 downto 0 do
    begin
      waitRc := WaitForSingleObject(active[i].Handle, 0);
      if waitRc = WAIT_OBJECT_0 then
      begin
        code := 0;
        GetExitCodeProcess(active[i].Handle, code);
        raw := ReadTextFileBestEffort(active[i].OutFile);
        CloseHandle(active[i].Handle);
        active[i].Handle := 0;
        if FileExists(active[i].OutFile) then SysUtils.DeleteFile(active[i].OutFile);

        ev := TFSBuildEvent.Create;
        ev.Kind := bekItemDone;
        ev.Index := active[i].Index;
        ev.Total := FFonts.Count;
        ev.FontName := active[i].FontName;
        ev.OK := (code = 0);
        ev.ElapsedMs := Int64(GetTickCount64 - active[i].StartTick);
        if ev.OK then
        begin
          a := InspectAsset(TargetFontPath(ev.FontName, FPreset, FOutDir));
          if a.OK then
          begin
            ev.FileName := a.FileName;
            ev.GlyphCount := a.GlyphCount;
            ev.AtlasW := a.AtlasW;
            ev.AtlasH := a.AtlasH;
            ev.ByteSize := a.ByteSize;
          end
          else
          begin
            ev.OK := False;
            ev.Message := '子进程退出 0，但读回目标 .zFont 失败: ' + a.Message;
          end;
        end
        else
          ev.Message := ExtractChildMessage(raw, code);
        Enqueue(ev);
        if ev.OK then Inc(succeeded) else Inc(failed);

        active[i] := active[Length(active) - 1];
        SetLength(active, Length(active) - 1);
      end;
    end;

    if IsCancelRequested then
    begin
      CancelAllActive;
      Break;
    end;
    if Length(active) > 0 then Sleep(FSBuildPollMs);
  end;

  ev := TFSBuildEvent.Create;
  ev.Kind := bekDone;
  ev.Total := FFonts.Count;
  ev.Succeeded := succeeded;
  ev.Failed := failed;
  ev.Canceled := IsCancelRequested;
  Enqueue(ev);
end;
{$ENDIF}

end.