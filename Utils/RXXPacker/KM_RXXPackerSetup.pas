unit KM_RXXPackerSetup;
{$I ..\..\KaM_Remake.inc}
interface
uses
  KM_ResTypes, KM_ResSprites;


type
  TKMRXXPackerSetup = record
  public
    PathSourceOriginal: string;
    PathSourceRemake: string;
    PathSourceInterpolated: string;
    PathDestination: string;

    PackToRXX: Boolean;
    PackToRXA: Boolean;
    RXXFormat: TKMRXXFormat;
    RxSet: TRXTypeSet;
    class function NewDefault: TKMRXXPackerSetup; static;
    procedure Prepare;
  end;


implementation
uses
  System.SysUtils;


{ TKMRXXPackerSetup }
class function TKMRXXPackerSetup.NewDefault: TKMRXXPackerSetup;
begin
  Result := default(TKMRXXPackerSetup);

  // Default values
  Result.PackToRXX := True;
  Result.RXXFormat := rxxTwo;
end;


procedure TKMRXXPackerSetup.Prepare;
begin
  PathSourceOriginal      := IncludeTrailingPathDelimiter(PathSourceOriginal);
  PathSourceRemake        := IncludeTrailingPathDelimiter(PathSourceRemake);
  PathSourceInterpolated  := IncludeTrailingPathDelimiter(PathSourceInterpolated);
  PathDestination         := IncludeTrailingPathDelimiter(PathDestination);

  if not DirectoryExists(PathSourceOriginal) then
    raise Exception.Create('Cannot find "' + PathSourceOriginal + '" folder.' + sLineBreak + 'Please make sure this folder exists and has data.');

  if not DirectoryExists(PathSourceRemake) then
    raise Exception.Create('Cannot find "' + PathSourceRemake + '" folder.' + sLineBreak + 'Please make sure this folder exists and has data.');

  if PackToRXA and not DirectoryExists(PathSourceInterpolated) then
    raise Exception.Create('Cannot find "' + PathSourceInterpolated + '" folder.' + sLineBreak + 'Please make sure this folder exists and has data.');
end;


end.
