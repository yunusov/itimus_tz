unit Person;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, FireDAC.UI.Intf, FireDAC.VCLUI.Login,
  FireDAC.Stan.Intf, FireDAC.Comp.UI, FireDAC.Stan.Option, FireDAC.Stan.Param,
  FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf,
  FireDAC.Stan.Async, FireDAC.DApt, Data.DB, Vcl.Grids, Vcl.DBGrids,
  FireDAC.Comp.DataSet, FireDAC.Comp.Client, Vcl.ExtCtrls, Vcl.Buttons,
  Vcl.DBCtrls, System.UITypes, FireDAC.Phys.IBWrapper, IniFiles,
  DataModule, Vcl.StdCtrls, Vcl.Mask, Vcl.WinXPickers, Types, Vcl.Menus;

type
  TfrmPerson = class(TForm)
    Panel2: TPanel;
    gPerson: TDBGrid;
    Splitter1: TSplitter;
    MainMenu1: TMainMenu;
    Nbgs1: TMenuItem;
    N1: TMenuItem;
    N2: TMenuItem;
    GroupBox1: TGroupBox;
    leName: TLabeledEdit;
    leSurname: TLabeledEdit;
    leSecName: TLabeledEdit;
    lDob: TLabel;
    dpDob: TDatePicker;
    leAge: TLabeledEdit;
    cbSex: TComboBox;
    lSex: TLabel;
    bAddPerson: TButton;
    Button1: TButton;
    bAllUsers: TButton;
    bSearch: TButton;
    GroupBox2: TGroupBox;
    leContactData: TLabeledEdit;
    bAddContactData: TButton;
    bDeleteConData: TButton;
    gContact: TDBGrid;
    bContactEdit: TButton;
    bSaveContact: TButton;
    bCancelEditContact: TButton;
    bEditPerson: TButton;
    bSavePerson: TButton;
    bCancelPerson: TButton;
    bPersonRefresh: TButton;
    procedure FormShow(Sender: TObject);
    procedure lDeletePersonClick(Sender: TObject);
    procedure bAddPersonClick(Sender: TObject);
    procedure bSearchClick(Sender: TObject);
    procedure leAgeKeyPress(Sender: TObject; var Key: Char);
    procedure bAllUsersClick(Sender: TObject);
    procedure bContactTypesClick(Sender: TObject);
    procedure N1Click(Sender: TObject);
    procedure bAddContactDataClick(Sender: TObject);
    procedure bDeleteConDataClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure bContactEditClick(Sender: TObject);
    procedure bCancelEditContactClick(Sender: TObject);
    procedure bSaveContactClick(Sender: TObject);
    procedure bEditPersonClick(Sender: TObject);
    procedure bCancelPersonClick(Sender: TObject);
    procedure bSavePersonClick(Sender: TObject);
    procedure bPersonRefreshClick(Sender: TObject);
  private
    { Private declarations }
    FDataModule: Tdm;
    procedure FormInit;
  public
    { Public declarations }
    property DataModule: TDM read FDataModule write FDataModule;
    procedure SetDataModule(const Value: TDM);
  end;

implementation

{$R *.dfm}

uses ThemeHelper;

procedure TfrmPerson.lDeletePersonClick(Sender: TObject);
var sp: TFDStoredProc;
begin
  if FDataModule.spPerson.IsEmpty then Exit;
  if MessageDlg('Удалить "' +
      FDataModule.spPerson.FieldByName('Name').AsString + ' ' +
      FDataModule.spPerson.FieldByName('Surname').AsString +
      '" и все его контакты?', mtConfirmation,
    [mbYes, mbNo], 0) <> mrYes then Exit;

  sp := TFDStoredProc.Create(nil);
  try
    try
      sp.Connection := FDataModule.FDConnection;
      sp.StoredProcName := 'SP_DEL_PERSON';
      sp.Params.Add('P_ID', FDataModule.spPerson.FieldByName('ID').AsInteger);
      FDataModule.logDataSet(sp);

      sp.ExecProc;
      FDataModule.spPerson.Refresh;
    except
      on E: Exception do
        MessageDlg('Ошибка удаления: ' + E.Message, mtError, [mbOK], 0);
    end;
  finally
    sp.Free;
  end;
end;

procedure TfrmPerson.leAgeKeyPress(Sender: TObject; var Key: Char);
begin
  if not CharInSet(Key, ['0'..'9', #8, #27]) then
    if Length(Trim(leAge.Text)) >= 3 then Key := #0;
end;

procedure TfrmPerson.N1Click(Sender: TObject);
begin
  Close;
end;

procedure TfrmPerson.SetDataModule(const Value: TDM);
begin
  FDataModule := Value;
  FormInit;

  if Assigned(FDataModule) then
  begin
    gPerson.DataSource := FDataModule.dsPerson;
  end;
end;


procedure TfrmPerson.bAddContactDataClick(Sender: TObject);
var
  sp: TFDStoredProc;
  errmsg: string;
begin
  if Trim(leContactData.Text) = '' then
  begin
    MessageDlg('Введите значение контакта', mtWarning, [mbOK], 0);
    Exit;
  end;

  sp := TFDStoredProc.Create(nil);
  try
    try
      sp.Connection := FDataModule.FDConnection;
      sp.StoredProcName := 'SP_ADD_CONTACT';
      sp.Params.Add('P_PERSON_ID', FDataModule.spPerson.FieldByName('ID').AsInteger);
      sp.Params.Add('P_CONTACT_TYPE_ID', FDataModule.spContact.FieldByName('CT_ID').AsInteger);
      sp.Params.Add('P_VAL', Trim(leContactData.Text));
      FDataModule.logDataSet(sp);

      sp.ExecProc;
      FDataModule.spContact.Refresh;
    except
      on E: EIBNativeException do begin
        if E.Message.Contains('_UNIQUE') then
           errmsg := 'Контакт этого типа с таким значением у персоны уже существует!'#13#10#13#10;
        MessageDlg('Ошибка добавления контакта: ' + errmsg + E.Message, mtError, [mbOK], 0);
      end;
      on E: Exception do
        MessageDlg('Ошибка добавления контакта: ' + E.Message, mtError, [mbOK], 0);
    end;
  finally
    sp.Free;
  end;
end;

procedure TfrmPerson.bAddPersonClick(Sender: TObject);
var
  sp: TFDStoredProc;
  errmsg: string;
  person_id: integer;
begin
  if Trim(leSurname.Text) = '' then
  begin
    MessageDlg('Введите значение поля "Фамилия"!', mtWarning, [mbOK], 0);
    Exit;
  end;
  if Trim(leName.Text) = '' then
  begin
    MessageDlg('Введите значение поля "Имя"!', mtWarning, [mbOK], 0);
    Exit;
  end;
  if Trim(cbSex.Text) = '' then
  begin
    MessageDlg('Введите значение поля "Пол"!', mtWarning, [mbOK], 0);
    Exit;
  end;
  if Date < dpDob.Date then
  begin
    MessageDlg('Введите дату рождение сегодня или ранее!', mtWarning, [mbOK], 0);
    Exit;
  end;


  sp := TFDStoredProc.Create(nil);
  try
    try
      sp.Connection := FDataModule.FDConnection;
      sp.StoredProcName := 'SP_ADD_PERSON';

      sp.Params.Add('P_SURNAME', Trim(leSurname.Text));
      sp.Params.Add('P_NAME', Trim(leName.Text));
      sp.Params.Add('P_SECOND_NAME', Trim(leSecName.Text));
      sp.Params.Add('P_SEX', cbSex.ItemIndex = 1);
      sp.Params.Add('P_DOB', dpDob.Date);
      sp.ParamByName('P_DOB').AsDateTime := dpDob.Date;
      FDataModule.logDataSet(sp);

      sp.ExecProc;
      person_id := sp.ParamByName('P_ID').AsInteger;
      FDataModule.spPerson.Refresh;
      FDataModule.spPerson.Locate('ID', person_id);
    except
      on E: EIBNativeException do begin
        if E.Message.Contains('_UNIQUE') then
           errmsg := 'Персона с такими данными уже существует!'#13#10#13#10;
        MessageDlg('Ошибка добавления персоны: ' + errmsg + E.Message, mtError, [mbOK], 0);
      end;
      on E: Exception do
        MessageDlg('Ошибка добавления персоны: ' + E.Message, mtError, [mbOK], 0);
    end;
  finally
    sp.Free;
  end;
end;

procedure TfrmPerson.bAllUsersClick(Sender: TObject);
begin
  FDataModule.spPerson.Close;
  FDataModule.spPerson.ParamByName('P_SEX').Value := NULL;
  FDataModule.spPerson.ParamByName('P_AGE').Value := NULL;
  FDataModule.spPerson.ParamByName('P_NAME').Value := NULL;
  FDataModule.spPerson.ParamByName('P_SURNAME').Value := NULL;
  FDataModule.spPerson.ParamByName('P_SECOND_NAME').Value := NULL;
  FDataModule.spPerson.ParamByName('P_CONTACT_DATA').Value := NULL;

  FDataModule.spPerson.Open;
  FDataModule.spContact.Refresh;
end;

procedure TfrmPerson.bCancelEditContactClick(Sender: TObject);
begin
  bSaveContact.Visible := false;
  bCancelEditContact.Visible := false;
  leContactData.Text := '';
end;

procedure TfrmPerson.bCancelPersonClick(Sender: TObject);
begin
  bSavePerson.Visible := false;
  bCancelPerson.Visible := false;
  leName.Text := '';
  leSurname.Text := '';
  leSecName.Text := '';
  cbSex.ItemIndex := 0;
  dpDob.Date := Date;
end;

procedure TfrmPerson.bContactEditClick(Sender: TObject);
begin
  bSaveContact.Visible := true;
  bCancelEditContact.Visible := true;
  leContactData.Text := DataModule.spContact.FieldByName('VAL').AsString;
end;

procedure TfrmPerson.bContactTypesClick(Sender: TObject);
var frmTypes: TfrmTypes;
begin
  frmTypes := TfrmTypes.Create(nil);
  TSystemThemeHelper.ApplyThemeToForm(frmTypes);
  try
    frmTypes.SetDataModule(FDataModule);
    frmTypes.ShowModal;
  finally
    frmTypes.Free;
  end;
end;

procedure TfrmPerson.bDeleteConDataClick(Sender: TObject);
var  sp: TFDStoredProc;
begin
  if FDataModule.spContact.FieldByName('ID').Value = NULL then Exit;
  if MessageDlg('Удалить значение "' +
      FDataModule.spContact.FieldByName('VAL').AsString + '" типа "' +
      FDataModule.spContact.FieldByName('NAME').AsString +
      '"?', mtConfirmation,
    [mbYes, mbNo], 0) <> mrYes then Exit;

  sp := TFDStoredProc.Create(nil);
  try
    try
      sp.Connection := FDataModule.FDConnection;
      sp.StoredProcName := 'SP_DEL_CONTACT';
      sp.Params.Add('P_CONTACT_ID', FDataModule.spContact.FieldByName('ID').AsInteger);
      FDataModule.logDataSet(sp);

      sp.ExecProc;
      FDataModule.spContact.Refresh;
    except
      on E: Exception do
        MessageDlg('Ошибка удаления контакта: ' + E.Message, mtError, [mbOK], 0);
    end;
  finally
    sp.Free;
  end;
end;

procedure TfrmPerson.bEditPersonClick(Sender: TObject);
begin
  bSavePerson.Visible := true;
  bCancelPerson.Visible := true;
  leName.Text := DataModule.spPerson.FieldByName('NAME').AsString;
  leSurname.Text := DataModule.spPerson.FieldByName('SURNAME').AsString;
  leSecName.Text := DataModule.spPerson.FieldByName('SECOND_NAME').AsString;
  cbSex.ItemIndex := if DataModule.spPerson.FieldByName('SEX').AsString = 'МУЖ.' then 1 else 2;
  dpDob.Date := DataModule.spPerson.FieldByName('DOB').AsDateTime;
end;

procedure TfrmPerson.bPersonRefreshClick(Sender: TObject);
var
  contact_id: integer;
begin
  contact_id := DataModule.spContact.FieldByName('ID').AsInteger;
  FDataModule.spContact.Close;
  FDataModule.spContact.Open;
  FDataModule.spContact.Locate('ID', contact_id);
end;

procedure TfrmPerson.bSaveContactClick(Sender: TObject);
var
  sp: TFDStoredProc;
  errmsg: string;
  contact_id: integer;
begin
  if Trim(leContactData.Text) = '' then
  begin
    MessageDlg('Введите данные контакта', mtWarning, [mbOK], 0);
    Exit;
  end;

  sp := TFDStoredProc.Create(nil);
  try
    try
      sp.Connection := FDataModule.FDConnection;
      contact_id := DataModule.spContact.FieldByName('ID').AsInteger;

      if contact_id = 0 then
      begin
        sp.StoredProcName := 'SP_ADD_CONTACT';
        sp.Params.Add('P_PERSON_ID', FDataModule.spPerson.FieldByName('ID').AsInteger);
        sp.Params.Add('P_CONTACT_TYPE_ID', FDataModule.spContact.FieldByName('CT_ID').AsInteger);
        sp.Params.Add('P_VAL', UpperCase(Trim(leContactData.Text)));
      end
      else
      begin
        sp.StoredProcName := 'SP_UPD_CONTACT';
        sp.Params.Add('P_CONTACT_ID', contact_id);
        sp.Params.Add('P_VALUE', UpperCase(Trim(leContactData.Text)));
      end;

      FDataModule.logDataSet(sp);
      sp.ExecProc;
      if contact_id = 0
      then
        contact_id := sp.ParamByName('P_ID').AsInteger;

      FDataModule.spContact.Close;
      FDataModule.spContact.Open;
      FDataModule.spContact.Locate('ID', contact_id);
      bCancelEditContactClick(Sender);
    except
      on E: EIBNativeException do begin
        if E.Message.Contains('_UNIQUE') then
           errmsg := 'Тип с таким именем уже существует!'#13#10#13#10;
        MessageDlg('Ошибка изменении контакта: ' + errmsg + E.Message, mtError, [mbOK], 0);
      end;
      on E: Exception do
        MessageDlg('Ошибка изменении контакта: ' + E.Message, mtError, [mbOK], 0);
    end;
  finally
    sp.Free;
  end;
end;

procedure TfrmPerson.bSavePersonClick(Sender: TObject);
var
  sp: TFDStoredProc;
  errmsg: string;
  person_id: integer;
begin
  if Trim(leSurname.Text) = '' then
  begin
    MessageDlg('Введите значение поля "Фамилия"!', mtWarning, [mbOK], 0);
    Exit;
  end;
  if Trim(leName.Text) = '' then
  begin
    MessageDlg('Введите значение поля "Имя"!', mtWarning, [mbOK], 0);
    Exit;
  end;
  if Trim(cbSex.Text) = '' then
  begin
    MessageDlg('Введите значение поля "Пол"!', mtWarning, [mbOK], 0);
    Exit;
  end;
  if Date < dpDob.Date then
  begin
    MessageDlg('Введите дату рождение сегодня или ранее!', mtWarning, [mbOK], 0);
    Exit;
  end;


  sp := TFDStoredProc.Create(nil);
  try
    try
      person_id := FDataModule.spPerson.FieldByName('ID').AsInteger;
      sp.Connection := FDataModule.FDConnection;
      sp.StoredProcName := 'SP_UPD_PERSON';
      sp.Params.Add('P_ID', person_id);
      sp.Params.Add('P_SURNAME', Trim(leSurname.Text));
      sp.Params.Add('P_NAME', Trim(leName.Text));
      sp.Params.Add('P_SECOND_NAME', Trim(leSecName.Text));
      sp.Params.Add('P_SEX', cbSex.ItemIndex = 1);
      sp.Params.Add('P_DOB', dpDob.Date);
      sp.ParamByName('P_DOB').AsDate := dpDob.Date;
      FDataModule.logDataSet(sp);

      sp.ExecProc;
      FDataModule.spPerson.Refresh;
      FDataModule.spPerson.Locate('ID', person_id);
      bCancelPersonClick(Sender);
    except
      on E: EIBNativeException do begin
        if E.Message.Contains('_UNIQUE') then
           errmsg := 'Персона с такими данными уже существует!'#13#10#13#10;
        MessageDlg('Ошибка изменения данных персоны: ' + errmsg + E.Message, mtError, [mbOK], 0);
      end;
      on E: Exception do
        MessageDlg('Ошибка изменения данных персоны: ' + E.Message, mtError, [mbOK], 0);
    end;
  finally
    sp.Free;
  end;
end;

procedure TfrmPerson.bSearchClick(Sender: TObject);
var sex, age: Variant;
begin
  sex := NULL;
  age := NULL;

  if cbSex.ItemIndex = 1
  then sex := True
  else if  cbSex.ItemIndex = 2
  then sex := False;

  if string(leAge.Text).Length > 0
  then age := leAge.Text;

  FDataModule.spPerson.Close;
  FDataModule.spPerson.ParamByName('P_SEX').Value := sex;
  FDataModule.spPerson.ParamByName('P_AGE').Value := age;
  FDataModule.spPerson.ParamByName('P_NAME').Value := UpperCase(Trim(leName.Text));
  FDataModule.spPerson.ParamByName('P_SURNAME').Value := UpperCase(Trim(leSurname.Text));
  FDataModule.spPerson.ParamByName('P_SECOND_NAME').Value := UpperCase(Trim(leSecName.Text));
  FDataModule.spPerson.ParamByName('P_CONTACT_DATA').Value := UpperCase(leContactData.Text);

  FDataModule.spPerson.Open;
end;

procedure TfrmPerson.FormClose(Sender: TObject; var Action: TCloseAction);
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(FDataModule.IniPath);
  try
    Ini.WriteInteger('frmPerson', 'Left', Left);
    Ini.WriteInteger('frmPerson', 'Top', Top);
  finally
    Ini.Free;
  end;
end;

procedure TfrmPerson.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  if MessageDlg('Вы действительно хотите покинуть программу?',
                      mtConfirmation,
                      [mbYes, mbNo],
                      0) = mrYes
  then Application.Terminate
  else CanClose := False;
end;

procedure TfrmPerson.FormShow(Sender: TObject);
begin
  if not Assigned(FDataModule) then
    raise Exception.Create('TfrmPerson: свойство DataModule не назначен перед открытием');

  try
    FDataModule.spPerson.Open;
    FDataModule.spContact.Open;
  except
    on E: Exception do
        MessageDlg('Ошибка получения данных: ' + E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TfrmPerson.FormInit;
var
  Ini: TIniFile;
  i: integer;
begin
  Ini := TIniFile.Create(FDataModule.IniPath);
  try
    Left := Ini.ReadInteger('frmPerson', 'Left', Left);
    Top := Ini.ReadInteger('frmPerson', 'Top', Top);
  finally
    Ini.Free;
  end;

  for i := 0 to 4 do
      gPerson.Columns[i].Width := 100;

  for i := 0 to 1 do
      gContact.Columns[i].Width := 100;
end;

end.
