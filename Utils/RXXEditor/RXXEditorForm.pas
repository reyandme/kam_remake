unit RXXEditorForm;
{$I ..\..\KaM_Remake.inc}
interface
uses
  Classes, Controls, Dialogs,
  ExtCtrls, FileCtrl, Forms, Graphics, Spin, StdCtrls, SysUtils,
  {$IFDEF FPC} LResources, {$ENDIF}
  KM_Defaults, KM_Log, KM_IoPNG, KM_ResPalettes, KM_ResSprites, KM_ResSpritesEdit;


type
  TfmRXXEditor = class(TForm)
    btnAdd: TButton;
    odLoadRxx: TOpenDialog;
    sdSaveRxx: TSaveDialog;
    sdSaveRxxFolder: TFileOpenDialog;
    btnSaveRXX: TButton;
    lbSpritesList: TListBox;
    btnLoadRXX: TButton;
    btnDelete: TButton;
    btnReplace: TButton;
    btnExport: TButton;
    Panel1: TPanel;
    imgMain: TImage;
    Label1: TLabel;
    Panel2: TPanel;
    imgMask: TImage;
    Label2: TLabel;
    Label3: TLabel;
    edtPivotX: TSpinEdit;
    edtPivotY: TSpinEdit;
    chkHasMask: TCheckBox;
    chbImageStretch: TCheckBox;
    Label4: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure odLoadRxxShow(Sender: TObject);
    procedure sdSaveRxxShow(Sender: TObject);
    procedure btnLoadRXXClick(Sender: TObject);
    procedure btnAddClick(Sender: TObject);
    procedure btnSaveRXXClick(Sender: TObject);
    procedure lbSpritesListClick(Sender: TObject);
    procedure btnDeleteClick(Sender: TObject);
    procedure btnReplaceClick(Sender: TObject);
    procedure btnExportClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure PivotChange(Sender: TObject);
    procedure chbImageStretchClick(Sender: TObject);
  private
    fPalettes: TKMResPalettes;
    fSprites: TKMSpritePackEdit;
    procedure UpdateList;
    procedure ImageExport(aID: Integer; const aFileName: string);
  end;


implementation
uses
  Math,
  KM_ResTypes;

{$R *.dfm}

procedure TfmRXXEditor.FormCreate(Sender: TObject);
begin
  ExeDir := ExpandFileName(ExtractFilePath(ParamStr(0)) + '..\..\');

  Caption := 'RXX Editor (' + GAME_REVISION + ')';

  gLog := TKMLog.Create(ExeDir + 'RXXEditor.log');

  fPalettes := TKMResPalettes.Create;
  fPalettes.LoadPalettes(ExeDir + 'data\gfx\');

  chbImageStretchClick(nil);
end;


procedure TfmRXXEditor.FormDestroy(Sender: TObject);
begin
  FreeAndNil(fSprites);
  FreeAndNil(fPalettes);
  FreeAndNil(gLog);
end;


procedure TfmRXXEditor.lbSpritesListClick(Sender: TObject);
  procedure ToggleImageButtons(aEnabled: Boolean);
  begin
    edtPivotX.Enabled := aEnabled;
    edtPivotY.Enabled := aEnabled;
    btnDelete.Enabled := aEnabled;
    btnReplace.Enabled := aEnabled;
    btnExport.Enabled := aEnabled;
  end;
var
  id: Integer;
  bmpBase, bmpMask: TBitmap;
begin
  ToggleImageButtons(False);

  imgMain.Picture.Bitmap.Canvas.Brush.Color := 0;
  imgMain.Picture.Bitmap.Canvas.FillRect(imgMain.Picture.Bitmap.Canvas.ClipRect);
  imgMask.Picture.Bitmap.Canvas.Brush.Color := 0;
  imgMask.Picture.Bitmap.Canvas.FillRect(imgMain.Picture.Bitmap.Canvas.ClipRect);
  chkHasMask.Checked := False;

  if lbSpritesList.SelCount <> 1 then
  begin
    // With multiple images selected there's nothing we can display or edit, we can only Export them
    btnExport.Enabled := True;
    Exit;
  end;

  id := lbSpritesList.ItemIndex + 1;
  if id = 0 then Exit;
  if fSprites.RXData.Flag[id] = 0 then Exit;

  bmpBase := TBitmap.Create;
  bmpMask := TBitmap.Create;
  try
    fSprites.GetImageToBitmap(id, bmpBase, bmpMask);
    imgMain.Picture.Assign(bmpBase);

    if bmpMask.Width * bmpMask.Height <> 0 then
      imgMask.Picture.Assign(bmpMask);
  finally
    bmpBase.Free;
    bmpMask.Free;
  end;

  edtPivotX.Value := fSprites.RXData.Pivot[id].x;
  edtPivotY.Value := fSprites.RXData.Pivot[id].y;
  chkHasMask.Checked := fSprites.RXData.HasMask[id];

  ToggleImageButtons(True);
end;


procedure TfmRXXEditor.odLoadRxxShow(Sender: TObject);
begin
  //Win7 needs InitialDir to be set OnShow after Execute
  odLoadRxx.InitialDir := ExeDir;
end;


procedure TfmRXXEditor.sdSaveRxxShow(Sender: TObject);
begin
  //Win7 needs InitialDir to be set OnShow after Execute
  sdSaveRxx.InitialDir := ExtractFilePath(odLoadRxx.FileName);
end;


procedure TfmRXXEditor.btnLoadRXXClick(Sender: TObject);
var
  RT: TRXType;
begin
  //WinXP needs InitialDir to be set before Execute
  odLoadRxx.Filter := 'RX, RXX packages (*.rx;*.rxx)|*.rxx;*.rx;';
  if DirectoryExists(ExeDir + 'data\sprites\') then
    odLoadRxx.InitialDir := ExeDir + 'data\sprites\'
  else
    odLoadRxx.InitialDir := ExeDir + 'data\';

  odLoadRxx.Options := odLoadRxx.Options - [ofAllowMultiSelect];
  if not odLoadRxx.Execute then Exit;

  //GuiMain needs to know it's type to use special palette mappings
  if SameText(ExtractFileName(odLoadRxx.FileName), 'guimain.rx') then
    RT := rxGuiMain
  else
  if SameText(LowerCase(ExtractFileName(odLoadRxx.FileName)), 'units.rxx')
    or SameText(LowerCase(ExtractFileName(odLoadRxx.FileName)), 'units_a.rxx') then
    RT := rxUnits
  else
  if SameText(LowerCase(ExtractFileName(odLoadRxx.FileName)), 'tileset.rxx') then
    RT := rxTiles
  else
    RT := rxTrees;

  FreeAndNil(fSprites);
  fSprites := TKMSpritePackEdit.Create(RT, fPalettes);

  Label1.Caption := ExtractFileName(odLoadRxx.FileName);

  if SameText(ExtractFileExt(odLoadRxx.FileName), '.rx') then
    fSprites.LoadFromRXFile(odLoadRxx.FileName)
  else
  if SameText(ExtractFileExt(odLoadRxx.FileName), '.rxx') then
    fSprites.LoadFromRXXFile(odLoadRxx.FileName);

  btnSaveRXX.Enabled := fSprites.IsLoaded;
  btnAdd.Enabled := fSprites.IsLoaded;

  UpdateList;
end;


procedure TfmRXXEditor.btnAddClick(Sender: TObject);
var
  I: Integer;
begin
  //WinXP needs InitialDir to be set before Execute
  odLoadRxx.InitialDir := ExeDir;
  odLoadRxx.Filter := 'Supported images (*.bmp;*.png)|*.bmp;*.png';
  odLoadRxx.Options := odLoadRxx.Options + [ofAllowMultiSelect];
  if not odLoadRxx.Execute then Exit;

  for I := 0 to odLoadRxx.Files.Count - 1 do
    fSprites.AddImage(ExtractFilePath(odLoadRxx.Files[I]),
                      ExtractFileName(odLoadRxx.Files[I]), fSprites.RXData.Count+1);

  UpdateList;
end;


procedure TfmRXXEditor.btnReplaceClick(Sender: TObject);
var
  id: Integer;
begin
  id := lbSpritesList.ItemIndex + 1;
  if id = 0 then Exit;

  //WinXP needs InitialDir to be set before Execute
  odLoadRxx.InitialDir := ExeDir;
  odLoadRxx.Filter := 'Supported images (*.png)|*.png';
  odLoadRxx.Options := odLoadRxx.Options - [ofAllowMultiSelect];
  if not odLoadRxx.Execute then Exit;

  fSprites.AddImage(ExtractFilePath(odLoadRxx.FileName),
                    ExtractFileName(odLoadRxx.FileName), id);

  UpdateList;
end;


procedure TfmRXXEditor.btnDeleteClick(Sender: TObject);
var
  id: Integer;
begin
  id := lbSpritesList.ItemIndex + 1;
  if id = 0 then Exit;

  fSprites.Delete(id);

  UpdateList;
end;


procedure TfmRXXEditor.btnExportClick(Sender: TObject);
var
  I: Integer;
begin
  if lbSpritesList.SelCount = 1 then
  begin
    sdSaveRxx.InitialDir := ExeDir;
    sdSaveRxx.Filter := 'PNG image (*.png)|*.png';
    sdSaveRxx.Options := sdSaveRxx.Options - [ofAllowMultiSelect];
    if not sdSaveRxx.Execute then Exit;

    ImageExport(lbSpritesList.ItemIndex + 1, sdSaveRxx.FileName);
  end else
  if lbSpritesList.SelCount > 1 then
  begin
    sdSaveRxxFolder.DefaultFolder := ExeDir;
    if not sdSaveRxxFolder.Execute then Exit;

    for I := 0 to lbSpritesList.Items.Count - 1 do
      if lbSpritesList.Selected[I] then
        ImageExport(I+1, sdSaveRxxFolder.FileName + '\' + IntToStr(I+1) + '.png');
  end;
end;


procedure TfmRXXEditor.ImageExport(aID: Integer; const aFileName: string);
var
  maskFileName: string;
begin
  if fSprites.RXData.Flag[aID] = 0 then Exit;

  fSprites.ExportImage(aFileName, aID);

  maskFileName := ChangeFileExt(aFileName, 'a.png');
  fSprites.ExportMask(maskFileName, aID);
end;


procedure TfmRXXEditor.btnSaveRXXClick(Sender: TObject);
begin
  if not sdSaveRxx.Execute then Exit;
  gLog.AddTime('Trimmed ' + IntToStr(fSprites.TrimSprites));

  // Always save as latest format for now. Later on we could allow format change in UI
  fSprites.SaveToRXXFile(sdSaveRxx.FileName, rxxTwo);
end;


procedure TfmRXXEditor.chbImageStretchClick(Sender: TObject);
begin
  imgMain.Stretch := chbImageStretch.Checked;
  imgMain.Center := not chbImageStretch.Checked;

  imgMask.Stretch := chbImageStretch.Checked;
  imgMask.Center := not chbImageStretch.Checked;
end;


procedure TfmRXXEditor.PivotChange(Sender: TObject);
var
  ID: Integer;
begin
  //To avoid OnChange misfire when we change selected Item we disable controls
  if not TEdit(Sender).Enabled then Exit;
  if not TryStrToInt(TEdit(Sender).Text, ID) then Exit;

  ID := lbSpritesList.ItemIndex + 1;
  if ID = 0 then Exit;

  fSprites.RXData.Pivot[ID].x := edtPivotX.Value;
  fSprites.RXData.Pivot[ID].y := edtPivotY.Value;
end;


procedure TfmRXXEditor.UpdateList;
var
  I: Integer;
  prevIndex: Integer;
begin
  prevIndex := lbSpritesList.ItemIndex;

  lbSpritesList.Items.BeginUpdate;
  try
    lbSpritesList.Items.Clear;

    for I := 1 to fSprites.RXData.Count do
    if fSprites.RXData.Flag[I] = 0 then
      lbSpritesList.Items.Add(IntToStr(I) + '.')
    else
      lbSpritesList.Items.Add(Format('%d. %dx%d', [I, fSprites.RXData.Size[I].X, fSprites.RXData.Size[I].Y]));
  finally
    lbSpritesList.Items.EndUpdate;
  end;

  lbSpritesList.ItemIndex := Min(prevIndex, lbSpritesList.Items.Count - 1);

  lbSpritesListClick(Self);
end;


{$IFDEF FPC}
initialization
  {$i RXXEditorForm.lrs}
{$ENDIF}


end.
