unit RXXPackerConsole;
{$I ..\..\KaM_Remake.inc}
interface
uses
  Classes,
  KM_RXXPackerSetup;


type
  TKMRXXPackerConsole = class
  private class var
    fParams: TStringList;
  private
    class procedure OutputInstructions;
    class function ParseArguments: TKMRXXPackerSetup;
    class procedure Pack(aRxSetup: TKMRXXPackerSetup);
  public
    class procedure Execute;
  end;


implementation
uses
  SysUtils, Windows,
  KM_Defaults,
  KM_RXXPackerManager,
  KM_ResTypes, KM_ResPalettes, KM_ResSprites;

const
  // Everything except rxCustom
  RXX_TO_PACK: TRXTypeSet = [rxTrees, rxHouses, rxUnits, rxGui, rxGuiMain, rxTiles];


{ TKMRXXPackerConsole }
class procedure TKMRXXPackerConsole.OutputInstructions;
begin
  Writeln('Arguments:');
  Writeln(' - srx %s - RX sprites source path');
  Writeln(' - sint %s - Interpolated sprites source path');
  Writeln(' - d %s - destination path');
  Writeln(' - rxa - pack to RXA files');
  Writeln(' - all - pack all RX libraries');
  Writeln(' - %s - pack specific RX library (trees, houses, units, gui, guimain, tileset)');
  Writeln('');
  Writeln('Usage examples:');
  Writeln(' - RxxPacker.exe srx "C:\kmr_sprites\" sint "C:\kmr_sprites_interp\" d "C:\kmr_sprites\out\" all');
  Writeln(' - RxxPacker.exe srx "C:\kmr_sprites\" sint "C:\kmr_sprites_interp\" d "C:\kmr_sprites\out\" rxa trees units');
end;


class function TKMRXXPackerConsole.ParseArguments: TKMRXXPackerSetup;
var
  I: Integer;
  rxType: TRXType;
begin
  Result := TKMRXXPackerSetup.NewDefault;

  Writeln('Supplied arguments:');

  // Take in all params for simpler parsing down below
  for I := 1 to ParamCount do
  begin
    Writeln(' - ' + ParamStr(I));
    fParams.Append(ParamStr(I));
  end;

  for I := 0 to fParams.Count - 1 do
  begin
    if LowerCase(fParams[I]) = 'srx' then
      if I < fParams.Count - 1 then
      begin
        Result.SourcePathRX := fParams[I+1];
        fParams[I+1] := ''; // Make sure we dont parse it as some other key
      end else
        raise Exception.Create('Source RX sprites path ("srx") not specified');

    if LowerCase(fParams[I]) = 'sint' then
      if I < fParams.Count - 1 then
      begin
        Result.SourcePathInterp := fParams[I+1];
        fParams[I+1] := ''; // Make sure we dont parse it as some other key
      end else
        raise Exception.Create('Source interpolated sprites path ("sint") not specified');

    if LowerCase(fParams[I]) = 'd' then
      if I < fParams.Count - 1 then
      begin
        Result.DestinationPath := fParams[I+1];
        fParams[I+1] := ''; // Make sure we dont parse it as some other key
      end else
        raise Exception.Create('Destination path ("d") not specified');

    if LowerCase(fParams[I]) = 'rxa' then
      Result.PackToRXA := True;

    for rxType := Low(TRXType) to High(TRXType) do
    if LowerCase(fParams[I]) = 'all' then
      Result.RxSet := RXX_TO_PACK
    else
    if LowerCase(fParams[I]) = LowerCase(RX_INFO[rxType].FileName) then
      Result.RxSet := Result.RxSet + [rxType];
  end;
end;


class procedure TKMRXXPackerConsole.Pack(aRxSetup: TKMRXXPackerSetup);
begin
  ExeDir := ExpandFileName(ExtractFilePath(ParamStr(0)) + '..\..\');

  var resPalettes := TKMResPalettes.Create;
  resPalettes.LoadPalettes(ExeDir + 'data\gfx\');

  var rxxPackerManager := TKMRXXPackerManager.Create(resPalettes,
    procedure (aMsg: string)
    begin
      TThread.Queue(nil,
      procedure
      begin
        Writeln(aMsg);
      end);
    end);
  try
    rxxPackerManager.PackSet(aRxSetup);
  finally
    rxxPackerManager.Free;
    resPalettes.Free;
  end;
end;


class procedure TKMRXXPackerConsole.Execute;
begin
  Writeln('KaM Remake RXX Packer');
  Writeln('');

  fParams := TStringList.Create;
  try
    var rxSetup := ParseArguments;

    rxSetup.Prepare;

    if fParams.Count = 0 then
    begin
      OutputInstructions;
      Exit;
    end;

    Pack(rxSetup);
  except
    on E: Exception do
    begin
      Writeln('Exception occurred:');
      Writeln(E.Message);
    end;
  end;
end;


end.
