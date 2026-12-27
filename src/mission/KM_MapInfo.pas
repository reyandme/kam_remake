unit KM_MapInfo;
{$I KaM_Remake.inc}
interface
uses
  Classes,
  KM_CommonTypes, KM_CommonClasses, KM_Defaults,
  KM_Pics, KM_Points,
  KM_MapTypes;


type
  TKMMapInfoAmount = (iaBase, iaExtra);

  TKMMapGoalInfo = packed record
    Cond: TKMGoalCondition;
    Play: TKMHandID;
    Stat: TKMGoalStatus;
  end;

  // Additional map data from TXT file
  TKMMapTxtInfo = class
  private
    // Saved
    // Desc fixed string in the .txt file. Should be saved
    fSmallDesc: UnicodeString;
    fBigDesc: UnicodeString;

    // Desc LibxID. Should be saved
    fSmallDescLibx: Integer;
    fBigDescLibx: Integer;

    // Not saved
    // Translated text, which we load by LibxID. Should not be saved
    fSmallDescTranslated: UnicodeString;
    fBigDescTranslated: UnicodeString;

    fBlockColorSelection: Boolean;
    function IsEmpty: Boolean;
    function GetBlockColorSelection: Boolean;

    procedure NormalizeDesc;

    procedure SetSmallDesc(const aSmallDesc: UnicodeString);
    procedure SetBigDesc(const aBigDesc: UnicodeString);

    function GetSmallDescSanitized: UnicodeString;
    function GetBigDescToDisplay: UnicodeString;
  public
    Author: UnicodeString;
    Version: UnicodeString;
    IsCoop: Boolean; // Some multiplayer missions are defined as coop
    IsSpecial: Boolean; // Some missions are defined as special (e.g. tower defence, quest, etc.)
    IsRMG: Boolean; // Missions that were generated via Random Map Generator
    IsPlayableAsSP: Boolean; // Is MP map playable as SP map ?

    DifficultyLevels: TKMMissionDifficultySet;

    BlockTeamSelection: Boolean;
    BlockPeacetime: Boolean;
    BlockFullMapPreview: Boolean;

    constructor Create;

    // SmallDesc can be set as text or Libx index by the mapmaker
    // Since the data is in the text, we can't forbid the mapmaker to use EOLs and other unsupported symbols
    // Hence, read and let edit what is there, but sanitize for the display in the SP table
    property SmallDesc: UnicodeString read fSmallDesc write SetSmallDesc;
    property SmallDescLibx: Integer read fSmallDescLibx;
    procedure SetSmallDescLibxAndTranslation(aSmallDescLibx: Integer; aTranslation: UnicodeString);
    property SmallDescSanitized: UnicodeString read GetSmallDescSanitized;

    property BigDesc: UnicodeString write SetBigDesc;
    property BigDescLibx: Integer read fBigDescLibx;
    procedure SetBigDescLibxAndTranslation(aBigDescLibx: Integer; aTranslation: UnicodeString);
    property BigDescToDisplay: UnicodeString read GetBigDescToDisplay;

    procedure Load(LoadStream: TKMemoryStream);
    procedure Save(SaveStream: TKMemoryStream);

    function IsSmallDescLibxSet: Boolean;
    function IsBigDescLibxSet: Boolean;

    function CanAddDefaultGoals: Boolean;

    procedure ResetInfo;

    procedure SaveTXTInfo(const aFilePath: String);
    procedure LoadTXTInfo(const aFilePath: String);
    function HasDifficultyLevels: Boolean;

    property BlockColorSelection: Boolean read GetBlockColorSelection write fBlockColorSelection;
  end;


  TKMMapTxtInfoArray = array of TKMMapTxtInfo;


  TKMMapInfo = class
  private
    fDir: String;
    fName: UnicodeString; //without extension
    fCRC: Cardinal;
    fDatCRC: Cardinal; //Used to speed up scanning
    fMapAndDatCRC: Cardinal; //Used to determine map by its .map + .dat files, ignoring other map data (.txt and .script)
    fVersion: AnsiString; //Savegame version, yet unused in maps, they always have actual version
    fInfoAmount: TKMMapInfoAmount;
    fKind: TKMMapKind; // SP / MP / DL
    fTxtInfo: TKMMapTxtInfo;
    fSize: TKMMapSize;
    fSizeText: String;
    fCustomScriptParams: TKMCustomScriptParamDataArray;

    procedure ResetInfo;
    procedure LoadFromStreamObj(aStreamObj: TObject; const aPath: UnicodeString);
    procedure LoadFromFile(const aPath: UnicodeString);
    procedure SaveToStreamObj(aStreamObj: TObject; const aPath: UnicodeString);
    procedure SaveToFile(const aPath: UnicodeString);
    function GetSize: TKMMapSize;
    function GetSizeText: String;
    function GetFavouriteMapPic: TKMPic;
    function GetCanBeHumanCount: Byte;
    function GetCanBeOnlyHumanCount: Byte;
    function GetCanBeAICount: Byte;
    function GetCanBeOnlyAICount: Byte;
    function GetCanBeHumanAndAICount: Byte;
    function GetBigDesc: UnicodeString;
    function GetTxtInfo: TKMMapTxtInfo;
    function GetDimentions: TKMPoint;

    constructor Create; overload;
    function GetAICanBeOnlyClassic(aIndex: Integer): Boolean;
    function GetAICanBeOnlyAdvanced(aIndex: Integer): Boolean;
  public
    MapSizeX, MapSizeY: Integer;
    MissionMode: TKMissionMode;
    LocCount: Byte;
    CanBeHuman: array [0..MAX_HANDS-1] of Boolean;
    CanBeClassicAI: array [0..MAX_HANDS-1] of Boolean;
    CanBeAdvancedAI: array [0..MAX_HANDS-1] of Boolean;
    DefaultHuman: TKMHandID;
    GoalsVictoryCount, GoalsSurviveCount: array [0..MAX_HANDS-1] of Byte;
    GoalsVictory: array [0..MAX_HANDS-1] of array of TKMMapGoalInfo;
    GoalsSurvive: array [0..MAX_HANDS-1] of array of TKMMapGoalInfo;
    Alliances: array [0..MAX_HANDS-1, 0..MAX_HANDS-1] of TKMAllianceType;
    FlagColors: array [0..MAX_HANDS-1] of Cardinal;
    IsFavourite: Boolean;

    class function CreateDummy: TKMMapInfo;

    constructor Create(const aMapName: string; aStrictParsing: Boolean; aMapKind: TKMMapKind; aSilent: Boolean = False); overload;
    constructor Create(const aDir, aMapName: string; aStrictParsing: Boolean; aMapKind: TKMMapKind = mkUnknown; aSilent: Boolean = False); overload;
    destructor Destroy; override;

    procedure AddGoal(aGoalType: TKMGoalType; aPlayer: TKMHandID; aCondition: TKMGoalCondition; aStatus: TKMGoalStatus; aPlayerIndex: TKMHandID);
    procedure LoadExtra(aAddDefailtGoals: Boolean = False);

    property TxtInfo: TKMMapTxtInfo read GetTxtInfo;
    property BigDesc: UnicodeString read GetBigDesc;
    property InfoAmount: TKMMapInfoAmount read fInfoAmount;
    property Dir: string read fDir;
    property Kind: TKMMapKind read fKind;
    property Name: UnicodeString read fName;
    function FullPath(const aExt: string): string;
    function HumanUsableLocs: TKMHandIDArray;
    function AIUsableLocs: TKMHandIDArray;
    function AdvancedAIUsableLocs: TKMHandIDArray;
    function FixedLocsColors: TKMCardinalArray;
    function AIOnlyLocsColors: TKMCardinalArray;
    function IsOnlyAILoc(aLoc: Integer): Boolean;
    property CRC: Cardinal read fCRC;
    property MapAndDatCRC : Cardinal read fMapAndDatCRC;
    function LocationName(aIndex: TKMHandID): string;
    property Size: TKMMapSize read GetSize;
    property SizeText: string read GetSizeText;
    property Dimensions: TKMPoint read GetDimentions;
    function IsValid: Boolean;
    function HumanPlayerCount: Byte;
    function HumanPlayerCountMP: Byte;
    function AIOnlyLocCount: Byte;
    function FileNameWithoutHash: UnicodeString;
    function HasReadme: Boolean;
    function DetermineReadmeFilePath: String;
    function GetLobbyColor: Cardinal;
    function IsFilenameEndMatchHash: Boolean;
    function IsSinglePlayer: Boolean;
    function IsMultiPlayer: Boolean;
    function IsPlayableForSP: Boolean;
    function IsSinglePlayerKind: Boolean;
    function IsMultiPlayerKind: Boolean;
    function IsDownloadedKind: Boolean;
    function IsBuildingMission: Boolean;
    function IsFightingMission: Boolean;
    property FavouriteMapPic: TKMPic read GetFavouriteMapPic;

    property AICanBeOnlyClassic[aIndex: Integer]: Boolean read GetAICanBeOnlyClassic;
    property AICanBeOnlyAdvanced[aIndex: Integer]: Boolean read GetAICanBeOnlyAdvanced;

    property CanBeHumanCount: Byte read GetCanBeHumanCount;
    property CanBeOnlyHumanCount: Byte read GetCanBeOnlyHumanCount;
    property CanBeAICount: Byte read GetCanBeAICount;
    property CanBeOnlyAICount: Byte read GetCanBeOnlyAICount;
    property CanBeHumanAndAICount: Byte read GetCanBeHumanAndAICount;
    function HasDifferentAITypes(aExceptLoc: TKMHandID = -1): Boolean;
  end;



implementation
uses
  SysUtils, StrUtils, TypInfo, Math,
  KromUtils,
  KM_Log, KM_CommonUtils, KM_Utils,
  KM_GameSettings, KM_FileIO,
  KM_MissionScript_Info,
  KM_ScriptPreProcessor, KM_ScriptFilesCollection,
  KM_ResLocales, KM_ResTypes, KM_ResTexts;

const
  MAP_TXT_INFO_MARKER = 'MapTxtInfo';


{ TKMMapInfo }
class function TKMMapInfo.CreateDummy: TKMMapInfo;
begin
  Result := Create;
end;


// Dummy instance, used to fill fields
constructor TKMMapInfo.Create;
begin
  inherited;
end;


constructor TKMMapInfo.Create(const aMapName: string; aStrictParsing: Boolean; aMapKind: TKMMapKind; aSilent: Boolean = False);
begin
  Assert(aMapKind <> mkUnknown); // Do not allow to create 'unknown' maps with this constructor
  Create(ExeDir + MAP_FOLDER_NAME[aMapKind] + PathDelim + aMapName + PathDelim, aMapName, aStrictParsing, aMapKind, aSilent);
end;


constructor TKMMapInfo.Create(const aDir, aMapName: string; aStrictParsing: Boolean; aMapKind: TKMMapKind = mkUnknown; aSilent: Boolean = False);

  function GetLIBXCRC(const aSearchFile: UnicodeString): Cardinal;
  var
    searchRec: TSearchRec;
  begin
    Result := 0;
    if FindFirst(aSearchFile, faAnyFile - faDirectory, searchRec) = 0 then
    try
      repeat
        if (searchRec.Name <> '.') and (searchRec.Name <> '..') then
          Result := Result xor Adler32CRC(ExtractFilePath(aSearchFile) + searchRec.Name);
      until FindNext(searchRec) <> 0;
    finally
      FindClose(searchRec);
    end;
  end;

var
  I: Integer;
  datFile, mapFile, scriptFile, txtFile, libxFiles: string;
  datCRC, mapCRC, othersCRC: Cardinal;
  missionParser: TKMMissionParserInfo;
  scriptPreProcessor: TKMScriptPreProcessor;
  scriptFiles: TKMScriptFilesCollection;
  CSP: TKMCustomScriptParam;
begin
  inherited Create;

  fDir := aDir;
  fName := aMapName;
  fKind := aMapKind;

  fTxtInfo := TKMMapTxtInfo.Create;

  for CSP := Low(TKMCustomScriptParam) to High(TKMCustomScriptParam) do
  begin
    fCustomScriptParams[CSP].Added := False;
    fCustomScriptParams[CSP].Data := '';
  end;

  datFile := fDir + fName + '.dat';
  mapFile := fDir + fName + '.map';
  scriptFile := fDir + fName + EXT_FILE_SCRIPT_DOT; //Needed for CRC
  txtFile := fDir + fName + '.txt'; //Needed for CRC
  libxFiles := fDir + fName + '.*.libx'; //Needed for CRC

  fSizeText := ''; //Lazy initialization

  if not FileExists(datFile) then Exit;

  //Try loading info from cache, since map scanning is rather slow
  LoadFromFile(fDir + fName + '.mi'); //Data will be empty if failed

  //We will scan map once again if anything has changed
  //In SP mode (non-strict) we check DAT CRC and version, that is enough
  //In MP mode (strict) we also need exact CRCs to match maps between players

  datCRC := Adler32CRC(datFile);
  //.map file CRC is the slowest, so only calculate it if necessary
  othersCRC := 0; //Supresses incorrect warning by Delphi
  mapCRC := 0;
  if aStrictParsing then
  begin
    mapCRC := Adler32CRC(mapFile);
    othersCRC := mapCRC xor Adler32CRC(txtFile) xor GetLIBXCRC(libxFiles);
    fMapAndDatCRC := datCRC xor mapCRC;

    //Add main script CRC and all included scripts CRC
    if FileExists(scriptFile) then
    begin
      othersCRC := othersCRC xor Adler32CRC(scriptFile);
      scriptPreProcessor := TKMScriptPreProcessor.Create(aSilent);
      try
        if scriptPreProcessor.PreProcessFile(scriptFile) then
        begin
          //Copy custom script params
          for CSP := Low(TKMCustomScriptParam) to High(TKMCustomScriptParam) do
            fCustomScriptParams[CSP] := scriptPreProcessor.CustomScriptParams[CSP];

          scriptFiles := scriptPreProcessor.ScriptFilesInfo;
          for I := 0 to scriptFiles.IncludedCount - 1 do
            othersCRC := othersCRC xor Adler32CRC(scriptFiles[I].FullFilePath);
        end;
      finally
        scriptPreProcessor.Free;
      end;
    end;
  end;

  //Does the map need to be fully rescanned? (.mi cache is outdated?)
  if (fVersion <> GAME_REVISION) or
     (fDatCRC <> datCRC) or //In non-strict mode only DAT CRC matters (SP)
     (aStrictParsing and (fCRC <> datCRC xor othersCRC)) //In strict mode we check all CRCs (MP)
  then
  begin
    //Calculate OthersCRC if it wasn't calculated before
    if not aStrictParsing then
    begin
      mapCRC := Adler32CRC(mapFile);
      othersCRC := mapCRC xor Adler32CRC(scriptFile) xor Adler32CRC(txtFile);
    end;

    fCRC := datCRC xor othersCRC;
    fDatCRC := datCRC;
    fMapAndDatCRC := datCRC xor mapCRC;
    fVersion := GAME_REVISION;

    //First reset everything because e.g. CanBeHuman is assumed False by default and set True when we encounter SET_USER_PLAYER
    ResetInfo;

    missionParser := TKMMissionParserInfo.Create;
    try
      //Fill Self properties with MissionParser
      missionParser.LoadMission(datFile, Self, pmBase);
    finally
      missionParser.Free;
    end;

    //Load additional text info
    fTxtInfo.LoadTXTInfo(fDir + fName + '.txt');

    if gGameSettings = nil // In case we are closing app and settings object is already destroyed
      then Exit;

    IsFavourite := gGameSettings.FavouriteMaps.Contains(fMapAndDatCRC);

    SaveToFile(fDir + fName + '.mi'); //Save new cache file
  end;

  fInfoAmount := iaBase;
end;


destructor TKMMapInfo.Destroy;
begin
  FreeAndNil(fTxtInfo);

  inherited;
end;


procedure TKMMapInfo.AddGoal(aGoalType: TKMGoalType; aPlayer: TKMHandID; aCondition: TKMGoalCondition; aStatus: TKMGoalStatus; aPlayerIndex: TKMHandID);
begin
  var newGoal := default(TKMMapGoalInfo);
  newGoal.Cond := aCondition;
  newGoal.Play := aPlayerIndex;
  newGoal.Stat := aStatus;

  case aGoalType of
    gltVictory: begin
                  SetLength(GoalsVictory[aPlayer], GoalsVictoryCount[aPlayer] + 1);
                  GoalsVictory[aPlayer, GoalsVictoryCount[aPlayer]] := newGoal;
                  Inc(GoalsVictoryCount[aPlayer]);
                end;
    gltSurvive: begin
                  SetLength(GoalsSurvive[aPlayer], GoalsSurviveCount[aPlayer] + 1);
                  GoalsSurvive[aPlayer, GoalsSurviveCount[aPlayer]] := newGoal;
                  Inc(GoalsSurviveCount[aPlayer]);
                end;
  end;
end;


function TKMMapInfo.FullPath(const aExt: string): string;
begin
  Result := fDir + fName + aExt;
end;


function TKMMapInfo.HumanUsableLocs: TKMHandIDArray;
var
  I: Integer;
begin
  SetLength(Result, 0);
  for I := 0 to MAX_HANDS - 1 do
    if CanBeHuman[I] then
    begin
      SetLength(Result, Length(Result)+1);
      Result[Length(Result)-1] := I;
    end;
end;


function TKMMapInfo.AIUsableLocs: TKMHandIDArray;
var
  I: Integer;
begin
  SetLength(Result, 0);
  for I := 0 to MAX_HANDS - 1 do
    if CanBeClassicAI[I] then
    begin
      SetLength(Result, Length(Result)+1);
      Result[Length(Result)-1] := I;
    end;
end;


function TKMMapInfo.AdvancedAIUsableLocs: TKMHandIDArray;
var
  I: Integer;
begin
  SetLength(Result, 0);
  for I := 0 to MAX_HANDS - 1 do
    if CanBeAdvancedAI[I] then
    begin
      SetLength(Result, Length(Result)+1);
      Result[Length(Result)-1] := I;
    end;
end;


function TKMMapInfo.IsOnlyAILoc(aLoc: Integer): Boolean;
begin
  Assert(aLoc < MAX_HANDS);
  Result := not CanBeHuman[aLoc] and (CanBeClassicAI[aLoc] or CanBeAdvancedAI[aLoc]);
end;


// Color is fixed for loc if map has BlockColorSelection attribute
// or if its only AI loc, no available for player
function TKMMapInfo.FixedLocsColors: TKMCardinalArray;
var
  I: Integer;
begin
  SetLength(Result, 0);
  if Self = nil then Exit;

  SetLength(Result, LocCount);
  for I := 0 to LocCount - 1 do
    if TxtInfo.BlockColorSelection or IsOnlyAILoc(I) then
      Result[I] := FlagColors[I]
    else
      Result[I] := 0;
end;


// Colors that are used by only AI locs
function TKMMapInfo.AIOnlyLocsColors: TKMCardinalArray;
var
  I, K: Integer;
begin
  SetLength(Result, 0);
  if Self = nil then Exit;

  SetLength(Result, LocCount);
  K := 0;
  for I := 0 to LocCount - 1 do
    if IsOnlyAILoc(I) then
    begin
      Result[K] := FlagColors[I];
      Inc(K);
    end;

  SetLength(Result, K);
end;


function TKMMapInfo.LocationName(aIndex: TKMHandID): string;
begin
  Result := Format(gResTexts[TX_LOBBY_LOCATION_X], [aIndex + 1]);
end;


function TKMMapInfo.GetSize: TKMMapSize;
begin
  if fSize = msNone then
    fSize := MapSizeIndex(MapSizeX, MapSizeY);
  Result := fSize;
end;


function TKMMapInfo.GetSizeText: string;
begin
  if fSizeText = '' then
    fSizeText := MapSizeText(MapSizeX, MapSizeY);
  Result := fSizeText;
end;


function TKMMapInfo.GetTxtInfo: TKMMapTxtInfo;
begin
  if Self = nil then Exit(nil);

  Result := fTxtInfo;
end;


//Load additional information for map that is not in main SP list
procedure TKMMapInfo.LoadExtra(aAddDefailtGoals: Boolean = False);
var
  I, K: Integer;
  datFile: string;
  missionParser: TKMMissionParserInfo;
  gc: TKMGoalCondition;
begin
  //Do not append Extra info twice
  if fInfoAmount = iaExtra then Exit;

  //First reset everything because e.g. CanBeHuman is assumed False by default and set True when we encounter SET_USER_PLAYER
  ResetInfo;

  datFile := fDir + fName + '.dat';

  missionParser := TKMMissionParserInfo.Create;
  try
    //Fill Self properties with MissionParser
    missionParser.LoadMission(datFile, Self, pmExtra);
  finally
    missionParser.Free;
  end;

  if IsFightingMission then
    fTxtInfo.BlockPeacetime := True;

  fTxtInfo.LoadTXTInfo(fDir + fName + '.txt');

  fInfoAmount := iaExtra;

  if not aAddDefailtGoals then Exit;
  
  // Add Default goals for a certain maps
  if fTxtInfo.IsPlayableAsSP and fTxtInfo.CanAddDefaultGoals then
  begin
    if IsBuildingMission then
      gc := gcBuildings
    else
      gc := gcTroops;

    for I := 0 to LocCount - 1 do
    begin
      AddGoal(gltSurvive, I, gc, gsTrue, I);
      for K := 0 to LocCount - 1 do
      if I <> K then
        AddGoal(gltVictory, I, gc, gsFalse, K);
    end;
  end;
end;


procedure TKMMapInfo.ResetInfo;
var
  I, K: Integer;
begin
  MissionMode := mmBuilding;
  DefaultHuman := 0;
  fTxtInfo.ResetInfo;
  for I:=0 to MAX_HANDS-1 do
  begin
    FlagColors[I] := DEFAULT_PLAYERS_COLORS[I];
    CanBeHuman[I] := False;
    CanBeClassicAI[I] := False;
    CanBeAdvancedAI[I] := False;
    GoalsVictoryCount[I] := 0;
    SetLength(GoalsVictory[I], 0);
    GoalsSurviveCount[I] := 0;
    SetLength(GoalsSurvive[I], 0);
    for K:=0 to MAX_HANDS-1 do
      if I = K then
        Alliances[I,K] := atAlly
      else
        Alliances[I,K] := atEnemy;
  end;
end;


//todo -cPractical: Rename to LoadStreamFromFile
procedure TKMMapInfo.LoadFromStreamObj(aStreamObj: TObject; const aPath: UnicodeString);
var
  S: TKMemoryStream;
begin
  Assert(aStreamObj is TKMemoryStreamBinary, 'Wrong stream object class');

  S := TKMemoryStreamBinary(aStreamObj);

  S.LoadFromFile(aPath);

  //Internal properties
  S.Read(fCRC);
  S.Read(fDatCRC);
  S.Read(fMapAndDatCRC);
  S.ReadA(fVersion);

  //Exposed properties
  S.Read(MapSizeX);
  S.Read(MapSizeY);
  S.Read(MissionMode, SizeOf(TKMissionMode));
  S.Read(LocCount);
  S.Read(CanBeHuman, SizeOf(CanBeHuman));

  fTxtInfo.Load(S);

  IsFavourite := gGameSettings.FavouriteMaps.Contains(fMapAndDatCRC);
end;


procedure TKMMapInfo.LoadFromFile(const aPath: UnicodeString);
var
  S: TKMemoryStream;
  errorStr: UnicodeString;
begin
  if not FileExists(aPath) then Exit;

  S := TKMemoryStreamBinary.Create;
  try
    // Try to load map cache up to 3 times (in case its updating by other thread
    // its much easier and working well, then synchronize threads
    if not TryExecuteMethod(LoadFromStreamObj, TObject(S), aPath, 'LoadFromStreamObj', errorStr) then
    begin
      gLog.AddTime(errorStr);
      gLog.AddTime('Error loading map cache: "%s". The file will be deleted.', [aPath]);
      KMDeleteFile(aPath);
    end;
  finally
    //Other properties are not saved, they are fast to reload
    S.Free;
  end;
end;


//todo -cPractical: Rename to SaveStreamToFile
procedure TKMMapInfo.SaveToStreamObj(aStreamObj: TObject; const aPath: UnicodeString);
var
  S: TKMemoryStream;
begin
  Assert(aStreamObj is TKMemoryStreamBinary, 'Wrong stream object class');

  S := TKMemoryStreamBinary(aStreamObj);

  S.SaveToFile(aPath);
end;


procedure TKMMapInfo.SaveToFile(const aPath: UnicodeString);
var
  S: TKMemoryStream;
  errorStr: UnicodeString;
begin
  S := TKMemoryStreamBinary.Create;
  try
    //Internal properties
    S.Write(fCRC);
    S.Write(fDatCRC);
    S.Write(fMapAndDatCRC);
    S.WriteA(fVersion);

    //Exposed properties
    S.Write(MapSizeX);
    S.Write(MapSizeY);
    S.Write(MissionMode, SizeOf(TKMissionMode));
    S.Write(LocCount);
    S.Write(CanBeHuman, SizeOf(CanBeHuman));

    fTxtInfo.Save(S);

    //Try to save map cache up to 3 times (in case its updating by other thread
    //its much easier and working well, then synchronize threads
    if not TryExecuteMethod(SaveToStreamObj, TObject(S), aPath, 'SaveToStreamObj', errorStr) then
      gLog.AddTime(errorStr);
  finally
    //Other properties from text file are not saved, they are fast to reload
    S.Free;
  end;
end;


function TKMMapInfo.IsValid: Boolean;
begin
  Result := (LocCount > 0) and
            FileExists(fDir + fName + '.dat') and
            FileExists(fDir + fName + '.map');
end;


function TKMMapInfo.HumanPlayerCount: Byte;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to MAX_HANDS - 1 do
    if CanBeHuman[I] then
      Inc(Result);
end;


function TKMMapInfo.HumanPlayerCountMP: Byte;
begin
  Result := HumanPlayerCount;

  // Enforce MP limit
  if Result > MAX_LOBBY_PLAYERS then
    Result := MAX_LOBBY_PLAYERS;
end;


function TKMMapInfo.AIOnlyLocCount: Byte;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to MAX_HANDS - 1 do
    if (CanBeClassicAI[I] or CanBeAdvancedAI[I]) and not CanBeHuman[I] then
      Inc(Result);
end;


//Returns True if map filename ends with this map actual CRC hash.
//Used to check if downloaded map was changed
function TKMMapInfo.IsFilenameEndMatchHash: Boolean;
begin
  Result := (Length(fName) > 9)
    and (fName[Length(Name) - 8] = '_')
    and (IntToHex(fCRC, 8) = RightStr(fName, 8));
end;


function TKMMapInfo.IsSinglePlayer: Boolean;
begin
  Result := HumanPlayerCount = 1;
end;


function TKMMapInfo.IsMultiPlayer: Boolean;
begin
  Result := HumanPlayerCount > 1;
end;


function TKMMapInfo.IsPlayableForSP: Boolean;
begin
  Result := IsSinglePlayerKind or TxtInfo.IsPlayableAsSP;
end;


function TKMMapInfo.IsSinglePlayerKind: Boolean;
begin
  Result := fKind = mkSP;
end;


function TKMMapInfo.IsMultiPlayerKind: Boolean;
begin
  Result := fKind = mkMP;
end;


function TKMMapInfo.IsDownloadedKind: Boolean;
begin
  Result := fKind = mkDL;
end;


function TKMMapInfo.IsBuildingMission: Boolean;
begin
  Result := MissionMode = mmBuilding;
end;


function TKMMapInfo.IsFightingMission: Boolean;
begin
  Result := MissionMode = mmFighting;
end;


function TKMMapInfo.FileNameWithoutHash: UnicodeString;
begin
  if (fKind = mkDL) and IsFilenameEndMatchHash then
    Result := LeftStr(Name, Length(Name)-9)
  else
    Result := Name;
end;


function TKMMapInfo.DetermineReadmeFilePath: String;
begin
  if Self = nil then Exit('');
  
  Assert(gGameSettings <> nil, 'gGameSettings = nil!');

  Result := GetLocalizedFilePath(fDir + fName, gResLocales.UserLocale, gResLocales.FallbackLocale, '.pdf');
end;


function TKMMapInfo.GetFavouriteMapPic: TKMPic;
begin
  Result := MakePic(rxGuiMain, IfThen(IsFavourite, 77, 85), True);
end;


function TKMMapInfo.GetCanBeHumanCount: Byte;
var
  I: Integer;
begin
  Result := 0;
  for I := Low(CanBeHuman) to High(CanBeHuman) do
    if CanBeHuman[I] then
      Inc(Result);
end;


function TKMMapInfo.GetCanBeOnlyHumanCount: Byte;
var
  I: Integer;
begin
  Result := 0;
  for I := Low(CanBeHuman) to High(CanBeHuman) do
    if CanBeHuman[I] and not CanBeClassicAI[I] and not CanBeAdvancedAI[I] then
      Inc(Result);
end;


function TKMMapInfo.GetDimentions: TKMPoint;
begin
  Result := TKMPoint.New(MapSizeX, MapSizeY);
end;


function TKMMapInfo.GetCanBeAICount: Byte;
var
  I: Integer;
begin
  Result := 0;
  for I := Low(CanBeClassicAI) to High(CanBeClassicAI) do
    if CanBeClassicAI[I] or CanBeAdvancedAI[I] then
      Inc(Result);
end;


function TKMMapInfo.GetCanBeOnlyAICount: Byte;
var
  I: Integer;
begin
  Result := 0;
  for I := Low(CanBeHuman) to High(CanBeHuman) do
    if (CanBeClassicAI[I] or CanBeAdvancedAI[I]) and not CanBeHuman[I] then
      Inc(Result);
end;


function TKMMapInfo.GetAICanBeOnlyAdvanced(aIndex: Integer): Boolean;
begin
  Result := CanBeAdvancedAI[aIndex] and not CanBeClassicAI[aIndex];
end;


function TKMMapInfo.GetAICanBeOnlyClassic(aIndex: Integer): Boolean;
begin
  Result := CanBeClassicAI[aIndex] and not CanBeAdvancedAI[aIndex];
end;


function TKMMapInfo.GetCanBeHumanAndAICount: Byte;
var
  I: Integer;
begin
  Result := 0;
  for I := Low(CanBeHuman) to High(CanBeHuman) do
    if (CanBeClassicAI[I] or CanBeAdvancedAI[I]) and CanBeHuman[I] then
      Inc(Result);
end;


function TKMMapInfo.HasDifferentAITypes(aExceptLoc: TKMHandID = -1): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to MAX_HANDS - 1 do
  begin
    if I = aExceptLoc then
      Continue;

    if CanBeClassicAI[I] and CanBeAdvancedAI[I] then
      Result := True;
  end;
end;


function TKMMapInfo.GetBigDesc: UnicodeString;
var
  CSP: TKMCustomScriptParam;
begin
  Result := '';
  for CSP := Low(TKMCustomScriptParam) to High(TKMCustomScriptParam) do
    if fCustomScriptParams[CSP].Added then
      Result := Result + WrapColor(gResTexts[CUSTOM_MAP_PARAM_DESCR_TX[CSP]] + ':', icRed) + '|'
                       + WrapColor('[' + fCustomScriptParams[CSP].Data + ']', icOrange) + '||';

  Result := Result + TxtInfo.BigDescToDisplay;

  // Add 1 new line for author & version section
  if (TxtInfo.Author <> '') or (TxtInfo.Version <> '') and (Result <> '') then
    Result := Result + '|';

  if (TxtInfo.Author <> '') then
    Result := Result + Format('|[$00B0FF]%s:[] %s', [gResTexts[TX_MAPED_MISSION_AUTHOR], TxtInfo.Author]);

  if TxtInfo.Version <> '' then
    Result := Result + Format('|[$7070FF]%s:[] %s', [gResTexts[TX_MAPED_MISSION_VERSION], TxtInfo.Version]);
end;


function TKMMapInfo.HasReadme: Boolean;
begin
  Result := DetermineReadmeFilePath <> '';
end;


function TKMMapInfo.GetLobbyColor: Cardinal;
begin
  if fKind = mkDL then
    Result := $FFC9BBBB
  else
    Result := $FF9CF6FF;
end;


{ TKMMapTxtInfo }
constructor TKMMapTxtInfo.Create;
begin
  inherited;

  // Only these two fields should be "non-zero" by default
  fSmallDescLibx := LIBX_NO_ID;
  fBigDescLibx := LIBX_NO_ID;
end;


procedure TKMMapTxtInfo.SaveTXTInfo(const aFilePath: String);
var
  St: String;
  MD: TKMMissionDifficulty;
  SL: TStringList;

  procedure WriteLine(const aLineHeader: String; const aLineValue: String = '');
  begin
    SL.Add(aLineHeader);
    if aLineValue <> '' then
      SL.Add(aLineValue);
    SL.Add('');
  end;

begin
  if IsEmpty then
  begin
    if FileExists(aFilePath) then
      KMDeleteFile(aFilePath);
    Exit;
  end;

  ForceDirectories(ExtractFilePath(aFilePath));

  SL := TStringList.Create;
  try
    if Author <> '' then
      WriteLine('Author', Author);

    if Version <> '' then
      WriteLine('Version', Version);

    if fSmallDescLibx <> LIBX_NO_ID then
      WriteLine('SmallDescLIBX', IntToStr(fSmallDescLibx))
    else
    if fSmallDesc <> '' then
      WriteLine('SmallDesc', fSmallDesc);

    if fBigDescLibx <> LIBX_NO_ID then
      WriteLine('BigDescLIBX', IntToStr(fBigDescLibx))
    else
    if fBigDesc <> '' then
      WriteLine('BigDesc', fBigDesc);

    if IsCoop then
      WriteLine('SetCoop');

    if IsSpecial then
      WriteLine('SetSpecial');

    if IsRMG then
      WriteLine('RMG');

    if IsPlayableAsSP then
      WriteLine('PlayableAsSP');

    if BlockPeacetime then
      WriteLine('BlockPeacetime');

    if BlockTeamSelection then
      WriteLine('BlockTeamSelection');

    if BlockColorSelection then
      WriteLine('BlockColorSelection');

    if BlockFullMapPreview then
      WriteLine('BlockFullMapPreview');

    if HasDifficultyLevels then
    begin
      St := '';
      for MD := MISSION_DIFFICULTY_MIN to MISSION_DIFFICULTY_MAX do
        if MD in DifficultyLevels then
        begin
          if St <> '' then
            St := St + ',';
          St := St + GetEnumName(TypeInfo(TKMMissionDifficulty), Integer(MD));
        end;
      WriteLine('DifficultyLevels', St);
    end;

    // Use UTF8 to save Chinese properly f.e.
    SL.SaveToFile(aFilePath, TEncoding.UTF8);
  finally
    SL.Free;
  end;
end;


procedure TKMMapTxtInfo.LoadTXTInfo(const aFilePath: String);

  function LoadDescriptionFromLIBX(aIndex: Integer): UnicodeString;
  var
    missionTexts: TKMTextLibrarySingle;
  begin
    Result := '';
    if aIndex = -1 then Exit;
    missionTexts := TKMTextLibrarySingle.Create;
    missionTexts.LoadLocale(ChangeFileExt(aFilePath, '.%s.libx'));
    Result := missionTexts.Texts[aIndex];
    missionTexts.Free;
  end;

var
  I, K, tmpInt: Integer;
  line: String;
  stList, fileSList: TStringList;
  MD: TKMMissionDifficulty;
begin
  //Load additional text info
  if not FileExists(aFilePath) then Exit;

  try
    fileSList := TStringList.Create;
    try
      try
         // Try to load as a UTF8 file to get Chinese properly f.e.
        fileSList.LoadFromFile(aFilePath, TEncoding.UTF8);
      except
        on E: Exception do
        begin
          // Even if the file is not in UTF8 we have to load it.
          // We would not load proper strings (BigDesc / SmallDesc f.e.)
          // but at least we will get map settings like Coop / Special etc
          fileSList.LoadFromFile(aFilePath);
        end;
      end;

      for K := 0 to fileSList.Count - 1 do
      begin
        line := fileSList.Strings[K];
        if SameText(line, 'Author') then
          Author := fileSList.Strings[K + 1];

        if SameText(line, 'Version') then
          Version := fileSList.Strings[K + 1];

        if SameText(line, 'BigDesc') then
          BigDesc := fileSList.Strings[K + 1]; // Will reset BigDescLIBX if needed

        if SameText(line, 'BigDescLIBX') then
        begin
          tmpInt := StrToIntDef(fileSList.Strings[K + 1], LIBX_NO_ID);
          if tmpInt <> LIBX_NO_ID then
            SetBigDescLibxAndTranslation(tmpInt, LoadDescriptionFromLIBX(tmpInt));
        end;

        if SameText(line, 'SmallDesc') then
        begin
          SmallDesc := fileSList.Strings[K + 1]; // Will reset SmallDescLIBX if needed
        end;

        if SameText(line, 'SmallDescLIBX') then
        begin
          tmpInt := StrToIntDef(fileSList.Strings[K + 1], LIBX_NO_ID);
          if tmpInt <> LIBX_NO_ID then
            SetSmallDescLibxAndTranslation(tmpInt, LoadDescriptionFromLIBX(tmpInt));
        end;

        if SameText(line, 'SetCoop') then
        begin
          IsCoop := True;
          BlockTeamSelection := True;
          BlockPeacetime := True;
          BlockFullMapPreview := True;
        end;

        if SameText(line, 'SetSpecial') then
          IsSpecial := True;
        if SameText(line, 'RMG') then
          IsRMG := True;
        if SameText(line, 'PlayableAsSP') then
          IsPlayableAsSP := True;
        if SameText(line, 'BlockTeamSelection') then
          BlockTeamSelection := True;
        if SameText(line, 'BlockColorSelection') then
          BlockColorSelection := True;
        if SameText(line, 'BlockPeacetime') then
          BlockPeacetime := True;
        if SameText(line, 'BlockFullMapPreview') then
          BlockFullMapPreview := True;

        if SameText(line, 'DifficultyLevels') then
        begin
          stList := TStringList.Create;
          try
            StringSplit(fileSList.Strings[K + 1], ',', stList);
            for I := 0 to stList.Count - 1 do
              for MD := MISSION_DIFFICULTY_MIN to MISSION_DIFFICULTY_MAX do
                if SameText(stList[I], GetEnumName(TypeInfo(TKMMissionDifficulty), Integer(MD))) then
                  Include(DifficultyLevels, MD);
          finally
            stList.Free;
          end;
        end;
      end;
    finally
      fileSList.Free;
    end;

    // Normalize descriptions
    NormalizeDesc;
  except
    on E: Exception do
      gLog.AddTime('Error loading map TXT file: "%s": %s', [aFilePath, E.Message]);
  end;
end;


function TKMMapTxtInfo.GetSmallDescSanitized: UnicodeString;
var
  I: Integer;
begin
  if fSmallDescLibx = LIBX_NO_ID then
    Result := fSmallDesc
  else
    Result := fSmallDescTranslated;

  // Trim to EOL (for display in a table)
  I := Pos('|', Result);
  if I <> 0 then
    Result := LeftStr(Result, I);
end;


function TKMMapTxtInfo.GetBigDescToDisplay: UnicodeString;
begin
  if fBigDescLibx = LIBX_NO_ID then
    Result := fBigDesc
  else
    Result := fBigDescTranslated;
end;


procedure TKMMapTxtInfo.SetSmallDesc(const aSmallDesc: UnicodeString);
begin
  fSmallDesc := aSmallDesc;

  if fSmallDesc <> '' then
    SetSmallDescLibxAndTranslation(LIBX_NO_ID, '');
end;


procedure TKMMapTxtInfo.SetBigDesc(const aBigDesc: UnicodeString);
begin
  fBigDesc := aBigDesc;

  if fBigDesc <> '' then
    SetBigDescLibxAndTranslation(LIBX_NO_ID, '');
end;


// Sets LibxID and its translation from Libx
procedure TKMMapTxtInfo.SetSmallDescLibxAndTranslation(aSmallDescLibx: Integer; aTranslation: UnicodeString);
begin
  fSmallDescLibx := aSmallDescLibx;
  fSmallDescTranslated :=  aTranslation;
  if fSmallDescLibx <> LIBX_NO_ID then
    fSmallDesc := '';
end;


// Sets LibxID and its translation from Libx
procedure TKMMapTxtInfo.SetBigDescLibxAndTranslation(aBigDescLibx: Integer; aTranslation: UnicodeString);
begin
  fBigDescLibx := aBigDescLibx;
  fBigDescTranslated :=  aTranslation;
  if fBigDescLibx <> LIBX_NO_ID then
    fBigDesc := '';
end;


function TKMMapTxtInfo.GetBlockColorSelection: Boolean;
begin
  if Self = nil then Exit(False);

  Result := fBlockColorSelection;
end;


// Normalize descriptions, thus they should have either LibxID or text
procedure TKMMapTxtInfo.NormalizeDesc;
begin
  if fSmallDescLibx = LIBX_NO_ID then
    fSmallDescTranslated := ''
  else
    fSmallDesc := '';

  if fBigDescLibx = LIBX_NO_ID then
    fBigDescTranslated := ''
  else
    fBigDesc := '';
end;


function TKMMapTxtInfo.IsSmallDescLibxSet: Boolean;
begin
  Result := SmallDescLibx <> LIBX_NO_ID;
end;


function TKMMapTxtInfo.IsBigDescLibxSet: Boolean;
begin
  Result := BigDescLibx <> LIBX_NO_ID;
end;


function TKMMapTxtInfo.CanAddDefaultGoals: Boolean;
begin
  Result := not IsSpecial and not IsCoop;
end;


function TKMMapTxtInfo.IsEmpty: Boolean;
begin
  Result := not (IsCoop or IsSpecial or IsPlayableAsSP or IsRMG
            or BlockTeamSelection or BlockColorSelection or BlockPeacetime or BlockFullMapPreview
            or (Author <> '') or (Version <> '')
            or (fSmallDesc <> '') or IsSmallDescLibxSet
            or (fBigDesc <> '') or IsBigDescLibxSet
            or HasDifficultyLevels);
end;


function TKMMapTxtInfo.HasDifficultyLevels: Boolean;
var
  MD: TKMMissionDifficulty;
begin
  if Self = nil then Exit(False);

  Result := (DifficultyLevels <> []);

  // We say that there are no difficulty levels, if there is only one
  for MD := MISSION_DIFFICULTY_MIN to MISSION_DIFFICULTY_MAX do
    Result := Result and (DifficultyLevels <> [MD]);
end;


procedure TKMMapTxtInfo.ResetInfo;
begin
  IsCoop := False;
  IsSpecial := False;
  IsRMG := False;
  IsPlayableAsSP := False;
  BlockTeamSelection := False;
  BlockColorSelection := False;
  BlockPeacetime := False;
  BlockFullMapPreview := False;
  DifficultyLevels := [];
  Author := '';
  Version := '';
  fSmallDesc := '';
  fSmallDescLibx := LIBX_NO_ID;
  fSmallDescTranslated := '';
  fBigDesc := '';
  fBigDescLibx := LIBX_NO_ID;
  fBigDescTranslated := '';
end;


procedure TKMMapTxtInfo.Load(LoadStream: TKMemoryStream);
begin
  LoadStream.CheckMarker(MAP_TXT_INFO_MARKER);

  LoadStream.ReadW(Author);
  LoadStream.ReadW(Version);
  LoadStream.Read(IsCoop);
  LoadStream.Read(IsSpecial);
  LoadStream.Read(IsRMG);
  LoadStream.Read(IsPlayableAsSP);

  LoadStream.Read(BlockTeamSelection);
  LoadStream.Read(fBlockColorSelection);
  LoadStream.Read(BlockPeacetime);
  LoadStream.Read(BlockFullMapPreview);

  LoadStream.ReadW(fSmallDesc);
  LoadStream.Read(fSmallDescLibx);

  LoadStream.ReadW(fBigDesc);
  LoadStream.Read(fBigDescLibx);
end;


procedure TKMMapTxtInfo.Save(SaveStream: TKMemoryStream);
begin
  SaveStream.PlaceMarker(MAP_TXT_INFO_MARKER);

  SaveStream.WriteW(Author);
  SaveStream.WriteW(Version);
  SaveStream.Write(IsCoop);
  SaveStream.Write(IsSpecial);
  SaveStream.Write(IsRMG);
  SaveStream.Write(IsPlayableAsSP);

  SaveStream.Write(BlockTeamSelection);
  SaveStream.Write(fBlockColorSelection);
  SaveStream.Write(BlockPeacetime);
  SaveStream.Write(BlockFullMapPreview);

  SaveStream.WriteW(fSmallDesc);
  SaveStream.Write(fSmallDescLibx);

  SaveStream.WriteW(fBigDesc);
  SaveStream.Write(fBigDescLibx);
end;


end.

