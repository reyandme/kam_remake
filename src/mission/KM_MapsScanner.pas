unit KM_MapsScanner;
{$I KaM_Remake.inc}
interface
uses
  Classes, SyncObjs,
  KM_MapInfo, KM_MapTypes,
  KM_CommonTypes, KM_CommonClasses, KM_Defaults, KM_Pics, KM_ResTexts, KM_Points;


type
  TKMapEvent = procedure (aMap: TKMMapInfo) of object;

  TTCustomMapsScanner = class(TThread)
  private
    fMapKinds: TKMMapKindSet;
    fOnComplete: TNotifyEvent;
    procedure ProcessMap(const aPath: UnicodeString; aKind: TKMMapKind); virtual; abstract;
  public
    constructor Create(aMapKinds: TKMMapKindSet; aOnComplete: TNotifyEvent = nil);
    procedure Execute; override;
  end;

  TTMapsScanner = class(TTCustomMapsScanner)
  private
    fOnMapAdd: TKMapEvent;
    fOnMapAddDone: TNotifyEvent;
    procedure ProcessMap(const aPath: UnicodeString; aKind: TKMMapKind); override;
  public
    constructor Create(aMapFolders: TKMMapKindSet; aOnMapAdd: TKMapEvent; aOnMapAddDone, aOnTerminate: TNotifyEvent; aOnComplete: TNotifyEvent = nil);
  end;

  TTMapsCacheUpdater = class(TTCustomMapsScanner)
  private
    fIsStopped: Boolean;
    procedure ProcessMap(const aPath: UnicodeString; aKind: TKMMapKind); override;
  public
    procedure Stop;
    constructor Create(aMapFolders: TKMMapKindSet);
  end;


implementation
uses
  SysUtils, StrUtils, TypInfo, Math,
  KromUtils,
  KM_GameSettings, KM_FileIO,
  KM_MissionScript_Info, KM_Maps,
  KM_ScriptPreProcessor, KM_ScriptFilesCollection,
  KM_ResLocales, KM_ResTypes,
  KM_CommonUtils, KM_Log, KM_MapUtils, KM_Utils;


{ TTCustomMapsScanner }
constructor TTCustomMapsScanner.Create(aMapKinds: TKMMapKindSet; aOnComplete: TNotifyEvent = nil);
begin
  //Thread isn't started until all constructors have run to completion
  //so Create(False) may be put in front as well
  inherited Create(False);

  fMapKinds := aMapKinds;
  fOnComplete := aOnComplete;
  FreeOnTerminate := False;
end;


procedure TTCustomMapsScanner.Execute;
var
  searchRec: TSearchRec;
  pathToMaps: string;
  MK: TKMMapKind;
begin
  try
    for MK in fMapKinds do
    begin
      pathToMaps := ExeDir + MAP_FOLDER_NAME[MK] + PathDelim;

      if not DirectoryExists(pathToMaps) then Continue;

      if FindFirst(pathToMaps + '*', faDirectory, searchRec) = 0 then
      try
        repeat
          if (searchRec.Name <> '.') and (searchRec.Name <> '..')
          and FileExists(TKMapsCollection.FullPath(searchRec.Name, '.dat', MK))
          and FileExists(TKMapsCollection.FullPath(searchRec.Name, '.map', MK)) then
          begin
            try
              ProcessMap(searchRec.Name, MK);
            except
              on E: Exception do
                gLog.AddTime('Error loading map "%s"', [searchRec.Name]); //Just silently log an exception
            end;
          end;
        until (FindNext(searchRec) <> 0) or Terminated;
      finally
        FindClose(searchRec);
      end;
    end;
  finally
    if not Terminated and Assigned(fOnComplete) then
      fOnComplete(Self);
  end;
end;


{ TTMapsScanner }
//aOnMapAdd - signal that there's new map that should be added
//aOnMapAddDone - signal that map has been added
//aOnTerminate - scan was terminated (but could be not complete yet)
//aOnComplete - scan is complete
constructor TTMapsScanner.Create(aMapFolders: TKMMapKindSet; aOnMapAdd: TKMapEvent; aOnMapAddDone, aOnTerminate: TNotifyEvent; aOnComplete: TNotifyEvent = nil);
begin
  inherited Create(aMapFolders, aOnComplete);

  Assert(Assigned(aOnMapAdd));

  {$IFDEF DEBUG}
  TThread.NameThreadForDebugging('MapsScanner', ThreadID);
  {$ENDIF}

  fOnMapAdd := aOnMapAdd;
  fOnMapAddDone := aOnMapAddDone;
  OnTerminate := aOnTerminate;
  FreeOnTerminate := False;
end;


procedure TTMapsScanner.ProcessMap(const aPath: UnicodeString; aKind: TKMMapKind);
var
  map: TKMMapInfo;
begin
  map := TKMMapInfo.Create(aPath, False, aKind);

  if DBG_SLOW_MAP_SCAN then
    Sleep(50);

  fOnMapAdd(map);
  fOnMapAddDone(Self);
end;


{ TTMapsCacheUpdater }
constructor TTMapsCacheUpdater.Create(aMapFolders: TKMMapKindSet);
begin
  inherited Create(aMapFolders);

  {$IFDEF DEBUG}
  TThread.NameThreadForDebugging('MapsCacheUpdater', ThreadID);
  {$ENDIF}

  FreeOnTerminate := True;
end;


procedure TTMapsCacheUpdater.ProcessMap(const aPath: UnicodeString; aKind: TKMMapKind);
var
  map: TKMMapInfo;
begin
  //Simply creating the TKMMapInfo updates the .mi cache file
  if not fIsStopped then
  begin
    map := TKMMapInfo.Create(aPath, False, aKind);
    map.Free;
  end;
end;


procedure TTMapsCacheUpdater.Stop;
begin
  if Self <> nil then
    fIsStopped := True;
end;


end.

