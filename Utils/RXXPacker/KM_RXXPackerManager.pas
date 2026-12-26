unit KM_RXXPackerManager;
{$I ..\..\KaM_Remake.inc}
interface
uses
  System.SysUtils,
  KM_RXXPackerSetup,
  KM_ResTypes, KM_ResPalettes, KM_ResSprites;


type
  TKMRXXPackerManager = class
  private
    fPalettes: TKMResPalettes;
    fOnMessage: TProc<string>;

    fTimeBegin: TDateTime;

    procedure DoLog(aMsg: string);

    procedure PackAsync(aRxSetup: TKMRXXPackerSetup);
    procedure PackSync(aRxSetup: TKMRXXPackerSetup);
  public
    constructor Create(aPalettes: TKMResPalettes; aOnMessage: TProc<string>);

    procedure PackSet(aRxSetup: TKMRXXPackerSetup);

    class function GetAvailableToPack(const aPath: string): TRXTypeSet;
  end;


implementation
uses
  System.Classes, System.Generics.Collections,
  KM_RXXPacker;


{ TKMRXXPackerManager }
constructor TKMRXXPackerManager.Create(aPalettes: TKMResPalettes; aOnMessage: TProc<string>);
begin
  inherited Create;

  fPalettes := aPalettes;
  fOnMessage := aOnMessage;
end;


class function TKMRXXPackerManager.GetAvailableToPack(const aPath: string): TRXTypeSet;
begin
  Result := [rxTiles]; //Tiles are always in the list

  for var RT := Low(TRXType) to High(TRXType) do
    if FileExists(aPath + RX_INFO[RT].FileName + '.rx') then
      Result := Result + [RT];
end;


procedure TKMRXXPackerManager.DoLog(aMsg: string);
begin
  // Packing is so lengthy, we show timestamp with minutes
  fOnMessage(Format('%s %s', [TimeToStr(Now - fTimeBegin), aMsg]));
end;


procedure TKMRXXPackerManager.PackAsync(aRxSetup: TKMRXXPackerSetup);
  procedure CaptureAndCreateThread(aRT: TRXType; aThreadList: TList<TThread>);
  begin
    var t := TThread.CreateAnonymousThread(
      procedure
      begin
        TThread.NameThreadForDebugging('Packing ' + RX_INFO[aRT].FileName);

        fOnMessage('Creating thread for ' + RX_INFO[aRT].FileName);

        var rxxPacker := TKMRXXPacker.Create(aRT, aRxSetup.SourcePathRX, aRxSetup.SourcePathInterp, aRxSetup.DestinationPath, aRxSetup.PackToRXX, aRxSetup.PackToRXA, aRxSetup.RXXFormat, fPalettes, DoLog);
        rxxPacker.Pack;
        rxxPacker.Free;
      end);

    t.FreeOnTerminate := False;

    aThreadList.Add(t);
  end;
begin
  var threadList := TList<TThread>.Create;
  try
    for var I := Low(TRXType) to High(TRXType) do
    if I in aRxSetup.RxSet then
      CaptureAndCreateThread(I, threadList);

    for var t in threadList do
      t.Start;

    for var t in threadList do
      t.WaitFor;
  finally
    threadList.Free;
  end;
end;


procedure TKMRXXPackerManager.PackSync(aRxSetup: TKMRXXPackerSetup);
begin
  for var I := Low(TRXType) to High(TRXType) do
  if I in aRxSetup.RxSet then
  begin
    var rxxPacker := TKMRXXPacker.Create(I, aRxSetup.SourcePathRX, aRxSetup.SourcePathInterp, aRxSetup.DestinationPath, aRxSetup.PackToRXX, aRxSetup.PackToRXA, aRxSetup.RXXFormat, fPalettes, DoLog);
    rxxPacker.Pack;
    rxxPacker.Free;
  end;
end;


procedure TKMRXXPackerManager.PackSet(aRxSetup: TKMRXXPackerSetup);
begin
  if not DirectoryExists(aRxSetup.SourcePathRX) then
  begin
    fOnMessage('Cannot find "' + aRxSetup.SourcePathRX + '" folder.' + sLineBreak + 'Please make sure this folder exists and has data.');
    Exit;
  end;

  if aRxSetup.PackToRXA and not DirectoryExists(aRxSetup.SourcePathInterp) then
  begin
    fOnMessage('Cannot find "' + aRxSetup.SourcePathInterp + '" folder.' + sLineBreak + 'Please make sure this folder exists and has data.');
    Exit;
  end;

  fTimeBegin := Now;

  PackASync(aRxSetup);
  //PackSync(aRxSetup);

  fOnMessage(Format('Everything packed in %dsec', [Round((Now - fTimeBegin) * SecsPerDay)]));
end;


end.
