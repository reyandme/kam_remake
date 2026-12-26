unit KM_RXXPackerSetup;
{$I ..\..\KaM_Remake.inc}
interface
uses
  KM_ResTypes, KM_ResSprites;


type
  TKMRXXPackerSetup = record
  public
    //todo: PathToOriginalRx: string;

    SourcePathRX: string;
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
  SourcePathRX           := IncludeTrailingPathDelimiter(SourcePathRX);
  PathSourceInterpolated := IncludeTrailingPathDelimiter(PathSourceInterpolated);
  PathDestination        := IncludeTrailingPathDelimiter(PathDestination);
end;


end.
