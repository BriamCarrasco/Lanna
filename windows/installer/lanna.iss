#if Ver < EncodeVer(6, 7, 0)
  #error Lanna necesita Inno Setup 6.7.0 o posterior
#endif
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\build\windows\x64\runner\Release"
#endif
#ifndef OutputDir
  #define OutputDir "..\..\dist"
#endif
#ifndef OutputName
  #define OutputName "lanna-setup"
#endif

[Setup]
AppId={{8FE89C59-D8E2-483F-8B8B-3484872444FE}
AppName=Lanna
AppVersion={#AppVersion}
AppVerName=Lanna {#AppVersion}
AppPublisher=Lanna
AppPublisherURL=https://github.com/BriamCarrasco/Lanna
AppSupportURL=https://github.com/BriamCarrasco/Lanna/issues
AppUpdatesURL=https://github.com/BriamCarrasco/Lanna/releases
DefaultDirName={autopf}\Lanna
DefaultGroupName=Lanna
DisableProgramGroupPage=yes
LicenseFile=..\..\LICENSE
OutputDir={#OutputDir}
OutputBaseFilename={#OutputName}
SetupIconFile=..\runner\resources\app_icon.ico
ShowLanguageDialog=auto
UninstallDisplayIcon={app}\lanna.exe
UninstallDisplayName=Lanna
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern dynamic
DisableWelcomePage=no
WizardBackColor=#FBF7EE
WizardBackColorDynamicDark=#121116
WizardImageFile=images\wizard-light-164.png,images\wizard-light-205.png,images\wizard-light-246.png,images\wizard-light-328.png,images\wizard-light-410.png
WizardImageFileDynamicDark=images\wizard-dark-164.png,images\wizard-dark-205.png,images\wizard-dark-246.png,images\wizard-dark-328.png,images\wizard-dark-410.png
WizardImageBackColor=#EFE7D8
WizardImageBackColorDynamicDark=#0D0D10
WizardSmallImageFile=images\small-light-55.png,images\small-light-69.png,images\small-light-83.png,images\small-light-110.png,images\small-light-138.png
WizardSmallImageFileDynamicDark=images\small-dark-55.png,images\small-dark-69.png,images\small-dark-83.png,images\small-dark-110.png,images\small-dark-138.png
WizardSmallImageBackColor=#FBF7EE
WizardSmallImageBackColorDynamicDark=#121116
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
CloseApplications=yes

[Languages]
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Messages]
spanish.SelectLanguageTitle=Idioma de la instalación
spanish.SelectLanguageLabel=Elige el idioma de la instalación.
spanish.PrivilegesRequiredOverrideTitle=Modo de instalación
spanish.PrivilegesRequiredOverrideInstruction=Elige cómo instalar
spanish.PrivilegesRequiredOverrideText1=%1 se puede instalar para todos los usuarios (necesita permisos de administrador) o solo para ti.
spanish.PrivilegesRequiredOverrideText2=%1 se puede instalar solo para ti o para todos los usuarios (necesita permisos de administrador).
spanish.ExitSetupTitle=Salir de la instalación
spanish.ExitSetupMessage=La instalación no ha terminado. Si sales ahora, Lanna no quedará instalada.%n%nPuedes volver a abrir el instalador cuando quieras.%n%n¿Salir de la instalación?
spanish.WelcomeLabel1=Te damos la bienvenida a [name]
spanish.WelcomeLabel2=Este asistente instala [name/ver] en tu equipo.
spanish.ClickNext=Pulsa Siguiente para continuar o Cancelar para salir.
spanish.WizardLicense=Licencia
spanish.LicenseLabel=Lee esto antes de seguir.
spanish.LicenseLabel3=Lee la licencia. Para seguir con la instalación tienes que aceptarla.
spanish.WizardSelectDir=Carpeta de destino
spanish.SelectDirDesc=¿Dónde quieres instalar [name]?
spanish.SelectDirLabel3=[name] se instalará en esta carpeta.
spanish.SelectDirBrowseLabel=Pulsa Siguiente para continuar, o Examinar para elegir otra carpeta.
spanish.DiskSpaceWarningTitle=Falta espacio en el disco
spanish.DiskSpaceWarning=La instalación necesita al menos %1 KB libres, pero la unidad elegida solo tiene %2 KB.%n%n¿Quieres continuar igual?
spanish.WizardSelectTasks=Tareas adicionales
spanish.SelectTasksDesc=Elige qué más hace la instalación.
spanish.SelectTasksLabel2=Marca lo que quieras y pulsa Siguiente.
spanish.WizardReady=Listo para instalar
spanish.ReadyLabel1=Todo listo para instalar [name] en tu equipo.
spanish.ReadyLabel2a=Pulsa Instalar para empezar, o Atrás para revisar o cambiar algo.
spanish.ReadyLabel2b=Pulsa Instalar para empezar.
spanish.WizardPreparing=Preparando la instalación
spanish.InstallingLabel=Espera mientras se instala [name] en tu equipo.
spanish.FinishedHeadingLabel=Instalación terminada
spanish.FinishedLabelNoIcons=[name] ya está instalada en tu equipo.
spanish.FinishedLabel=[name] ya está instalada en tu equipo. Puedes abrirla desde sus accesos directos.
spanish.ClickFinish=Pulsa Finalizar para cerrar el asistente.
spanish.ConfirmUninstall=¿Quieres desinstalar %1?
spanish.UninstallStatusLabel=Espera mientras se desinstala %1.
spanish.UninstalledAll=%1 se desinstaló de tu equipo.
english.WelcomeLabel1=Welcome to [name]
english.WelcomeLabel2=This wizard installs [name/ver] on your computer.

[CustomMessages]
spanish.LaunchProgram=Abrir %1
spanish.DeleteUserData=¿Borrar también tus datos de Lanna?%n%nSe borran tu progreso, marcadores, subrayados, notas, colecciones y estadísticas, y las copias de los libros importados en versiones antiguas. Los libros de tus carpetas no se tocan.%n%nNo se puede deshacer. Si no estás seguro, pulsa No: al volver a instalar Lanna, todo seguirá ahí.
english.DeleteUserData=Also delete your Lanna data?%n%nThis deletes your progress, bookmarks, highlights, notes, collections and statistics, and the copies of books imported in older versions. The books in your folders are not touched.%n%nThis can't be undone. If you're not sure, choose No: if you reinstall Lanna, everything will still be there.

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\..\assets\fonts\Manrope.ttf"; Flags: dontcopy
Source: "..\..\assets\fonts\Newsreader.ttf"; Flags: dontcopy
Source: "images\button-*.bmp"; Flags: dontcopy

[Icons]
Name: "{autoprograms}\Lanna"; Filename: "{app}\lanna.exe"
Name: "{autodesktop}\Lanna"; Filename: "{app}\lanna.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\lanna.exe"; Description: "{cm:LaunchProgram,Lanna}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
Type: filesandordirs; Name: "{localappdata}\Lanna\Lanna"
Type: dirifempty; Name: "{localappdata}\Lanna"

[Code]
const
  FontPrivate = $10;
  ButtonWidth = 104;
  ButtonHeight = 34;
  ButtonGap = 10;

var
  LannaButtons: array[0..2] of TBitmapButton;
  NativeButtons: array[0..2] of TNewButton;
  ButtonArt: array[0..2] of TBitmap;
  ShownState: array[0..2] of String;
  ArtScale: Integer;
  SyncTimer: LongWord;
  SideStrip: TBitmapImage;

function AddFontResourceEx(FileName: String; Flags: DWORD; Reserved: Cardinal): Integer;
  external 'AddFontResourceExW@gdi32.dll stdcall';
function SetTimer(Wnd: HWND; IDEvent, Elapse: LongWord; TimerFunc: LongWord): LongWord;
  external 'SetTimer@user32.dll stdcall';
function KillTimer(Wnd: HWND; IDEvent: LongWord): BOOL;
  external 'KillTimer@user32.dll stdcall';

function ThemeColor(const Light, Dark: String): TColor;
begin
  if IsDarkInstallMode then
    Result := StrToColor(Dark)
  else
    Result := StrToColor(Light);
end;

function ThemeName: String;
begin
  if IsDarkInstallMode then
    Result := 'dark'
  else
    Result := 'light';
end;

function TempFile(const Name: String): String;
begin
  Result := ExpandConstant('{tmp}\' + Name);
  if not FileExists(Result) then
    ExtractTemporaryFile(Name);
end;

procedure LoadPrivateFont(const Name: String);
begin
  AddFontResourceEx(TempFile(Name), FontPrivate, 0);
end;

function NearestArtScale: Integer;
var
  Wanted: Integer;
begin
  Wanted := ScaleX(100);
  if Wanted >= 225 then
    Result := 250
  else if Wanted >= 175 then
    Result := 200
  else if Wanted >= 138 then
    Result := 150
  else if Wanted >= 113 then
    Result := 125
  else
    Result := 100;
end;

procedure StyleText(Control: TNewStaticText; const FontName: String; PixelSize: Integer; Color: TColor);
begin
  Control.StyleElements := Control.StyleElements - [seFont];
  Control.Font.Name := FontName;
  Control.Font.Style := [];
  Control.Font.Height := -ScaleY(PixelSize);
  Control.Font.Color := Color;
end;

function ButtonLabel(Caption: String): String;
begin
  StringChangeEx(Caption, '&', '', True);
  StringChangeEx(Caption, '< ', '', True);
  StringChangeEx(Caption, ' >', '', True);
  Result := Trim(Caption);
end;

function ButtonKind(Index: Integer; Enabled: Boolean): String;
begin
  if Index = 1 then
    Result := 'primary'
  else
    Result := 'secondary';
  if not Enabled then
    Result := Result + 'disabled';
end;

function ButtonInk(Index: Integer; Enabled: Boolean): TColor;
begin
  if not Enabled then
    Result := ThemeColor('#8A8494', '#6D6A63')
  else if Index = 1 then
    Result := ThemeColor('#FFFFFF', '#121116')
  else
    Result := ThemeColor('#2B2723', '#E9E4DA');
end;

procedure PaintButton(Index: Integer);
var
  Native: TNewButton;
  Art: TBitmap;
  Text: String;
begin
  Native := NativeButtons[Index];
  Text := ButtonLabel(Native.Caption);
  Art := ButtonArt[Index];
  Art.LoadFromFile(TempFile('button-' + ThemeName + '-' + ButtonKind(Index, Native.Enabled) + '-' + IntToStr(ArtScale) + '.bmp'));
  Art.Canvas.Brush.Style := bsClear;
  Art.Canvas.Font.Name := 'Manrope';
  Art.Canvas.Font.Style := [fsBold];
  Art.Canvas.Font.Height := -MulDiv(13, ArtScale, 100);
  Art.Canvas.Font.Color := ButtonInk(Index, Native.Enabled);
  Art.Canvas.TextOut((Art.Width - Art.Canvas.TextWidth(Text)) div 2, (Art.Height - Art.Canvas.TextHeight(Text)) div 2, Text);
  LannaButtons[Index].Bitmap := Art;
  LannaButtons[Index].Caption := Text;
  LannaButtons[Index].Enabled := Native.Enabled;
  LannaButtons[Index].Visible := Native.Visible;
end;

procedure SyncButtons;
var
  I: Integer;
  State: String;
begin
  for I := 0 to 2 do
  begin
    State := NativeButtons[I].Caption + '|' + IntToStr(Ord(NativeButtons[I].Enabled)) + '|' + IntToStr(Ord(NativeButtons[I].Visible));
    if State <> ShownState[I] then
    begin
      ShownState[I] := State;
      PaintButton(I);
    end;
  end;
end;

procedure MoveFocusOffNativeButtons; forward;

procedure SyncTimerTick(Wnd: HWND; Msg: UINT; IDEvent: UINT_PTR; Time: DWORD);
begin
  SyncButtons;
  MoveFocusOffNativeButtons;
end;

procedure LannaButtonClick(Sender: TObject);
var
  I: Integer;
begin
  for I := 0 to 2 do
    if (Sender = LannaButtons[I]) and NativeButtons[I].Enabled then
    begin
      NativeButtons[I].OnClick(NativeButtons[I]);
      Exit;
    end;
end;

procedure WizardKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  I: Integer;
begin
  if Shift <> [] then
    Exit;
  for I := 0 to 2 do
    if WizardForm.ActiveControl = LannaButtons[I] then
    begin
      if Key = 13 then
      begin
        Key := 0;
        LannaButtonClick(LannaButtons[I]);
      end
      else if (Key = 27) and NativeButtons[2].Enabled then
      begin
        Key := 0;
        NativeButtons[2].OnClick(NativeButtons[2]);
      end;
      Exit;
    end;
end;

procedure CreateLannaButtons;
var
  I, Right, Width, Height: Integer;
begin
  NativeButtons[0] := WizardForm.BackButton;
  NativeButtons[1] := WizardForm.NextButton;
  NativeButtons[2] := WizardForm.CancelButton;
  Width := MulDiv(ButtonWidth, ArtScale, 100) + 4;
  Height := MulDiv(ButtonHeight, ArtScale, 100) + 4;
  Right := WizardForm.CancelButton.Left + WizardForm.CancelButton.Width;
  for I := 2 downto 0 do
  begin
    ButtonArt[I] := TBitmap.Create;
    LannaButtons[I] := TBitmapButton.Create(WizardForm);
    LannaButtons[I].Parent := WizardForm;
    LannaButtons[I].AutoSize := False;
    LannaButtons[I].Center := True;
    LannaButtons[I].BackColor := ThemeColor('#FBF7EE', '#121116');
    LannaButtons[I].Width := Width;
    LannaButtons[I].Height := Height;
    LannaButtons[I].Left := Right - Width;
    LannaButtons[I].Top := WizardForm.CancelButton.Top + (WizardForm.CancelButton.Height - Height) div 2;
    LannaButtons[I].Cursor := crHand;
    LannaButtons[I].OnClick := @LannaButtonClick;
    Right := Right - Width - ScaleX(ButtonGap);
  end;
  for I := 0 to 2 do
  begin
    LannaButtons[I].TabOrder := WizardForm.ControlCount - 1;
    NativeButtons[I].TabStop := False;
    NativeButtons[I].Left := -ScaleX(1000);
  end;
end;

procedure MoveFocusOffNativeButtons;
var
  I: Integer;
begin
  for I := 0 to 2 do
    if WizardForm.ActiveControl = NativeButtons[I] then
    begin
      if LannaButtons[1].Visible and LannaButtons[1].Enabled then
        WizardForm.ActiveControl := LannaButtons[1]
      else if LannaButtons[I].Visible and LannaButtons[I].Enabled then
        WizardForm.ActiveControl := LannaButtons[I];
      Exit;
    end;
end;

function RtfColor(const Hex: String): String;
begin
  Result := '\red' + IntToStr(StrToInt('$' + Copy(Hex, 2, 2))) +
    '\green' + IntToStr(StrToInt('$' + Copy(Hex, 4, 2))) +
    '\blue' + IntToStr(StrToInt('$' + Copy(Hex, 6, 2))) + ';';
end;

procedure ColorLicenseText;
var
  Text, Ink: String;
begin
  Text := WizardForm.LicenseMemo.Text;
  StringChangeEx(Text, '\', '\\', True);
  StringChangeEx(Text, '{', '\{', True);
  StringChangeEx(Text, '}', '\}', True);
  StringChangeEx(Text, #13#10, #10, True);
  StringChangeEx(Text, #10, '\par ', True);
  if IsDarkInstallMode then
    Ink := '#E9E4DA'
  else
    Ink := '#2B2723';
  WizardForm.LicenseMemo.RTFText := '{\rtf1\ansi{\colortbl;' + RtfColor(Ink) + '}\cf1 ' + Text + '}';
end;

procedure StyleWizard;
begin
  WizardForm.Font.Name := 'Manrope';
  WizardForm.Bevel.Visible := False;
  WizardForm.Bevel1.Visible := False;
  StyleText(WizardForm.WelcomeLabel1, 'Newsreader', 26, ThemeColor('#2B2723', '#E9E4DA'));
  StyleText(WizardForm.WelcomeLabel2, 'Manrope', 13, ThemeColor('#2B2723', '#E9E4DA'));
  StyleText(WizardForm.FinishedHeadingLabel, 'Newsreader', 26, ThemeColor('#2B2723', '#E9E4DA'));
  StyleText(WizardForm.FinishedLabel, 'Manrope', 13, ThemeColor('#2B2723', '#E9E4DA'));
  StyleText(WizardForm.PageNameLabel, 'Newsreader', 19, ThemeColor('#2B2723', '#E9E4DA'));
  StyleText(WizardForm.PageDescriptionLabel, 'Manrope', 12, ThemeColor('#5E5A66', '#9A9488'));
  WizardForm.PageNameLabel.Height := ScaleY(26);
  WizardForm.PageDescriptionLabel.Top := WizardForm.PageNameLabel.Top + ScaleY(28);
  ColorLicenseText;
end;

procedure CreateSideStrip;
var
  Art: TBitmap;
  Image: TBitmapImage;
begin
  Image := WizardForm.WizardBitmapImage;
  SideStrip := TBitmapImage.Create(WizardForm);
  SideStrip.Parent := WizardForm;
  SideStrip.Left := WizardForm.OuterNotebook.Left + WizardForm.WelcomePage.Left + Image.Left;
  SideStrip.Top := WizardForm.OuterNotebook.Top + WizardForm.OuterNotebook.Height;
  SideStrip.Width := Image.Width;
  SideStrip.Height := WizardForm.ClientHeight - SideStrip.Top;
  Art := TBitmap.Create;
  Art.Width := SideStrip.Width;
  Art.Height := SideStrip.Height;
  Art.Canvas.Brush.Color := ThemeColor('#EFE7D8', '#0D0D10');
  Art.Canvas.Pen.Color := Art.Canvas.Brush.Color;
  Art.Canvas.Rectangle(0, 0, Art.Width, Art.Height);
  SideStrip.Bitmap := Art;
end;

procedure InitializeWizard;
begin
  LoadPrivateFont('Manrope.ttf');
  LoadPrivateFont('Newsreader.ttf');
  ArtScale := NearestArtScale;
  StyleWizard;
  CreateSideStrip;
  CreateLannaButtons;
  WizardForm.KeyPreview := True;
  WizardForm.OnKeyDown := @WizardKeyDown;
  SyncButtons;
  SyncTimer := SetTimer(0, 0, 100, CreateCallback(@SyncTimerTick));
end;

procedure CurPageChanged(CurPageID: Integer);
begin
  SideStrip.Visible := (CurPageID = wpWelcome) or (CurPageID = wpFinished);
  SyncButtons;
  MoveFocusOffNativeButtons;
end;

procedure DeinitializeSetup;
begin
  if SyncTimer <> 0 then
    KillTimer(0, SyncTimer);
end;

procedure DeleteUserData;
var
  Database: String;
begin
  DelTree(ExpandConstant('{userappdata}\Lanna\Lanna'), True, True, True);
  RemoveDir(ExpandConstant('{userappdata}\Lanna'));
  Database := ExpandConstant('{userdocs}\lanna.sqlite');
  DeleteFile(Database);
  DeleteFile(Database + '-journal');
  DeleteFile(Database + '-wal');
  DeleteFile(Database + '-shm');
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep <> usPostUninstall then
    Exit;
  if SuppressibleMsgBox(CustomMessage('DeleteUserData'), mbConfirmation,
    MB_YESNO or MB_DEFBUTTON2, IDNO) = IDYES then
    DeleteUserData;
end;
