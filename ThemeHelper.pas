unit ThemeHelper;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Forms, Vcl.Themes, Vcl.Styles, Winapi.DwmApi;

type
  TSystemThemeHelper = class
  public
    class function IsSystemDarkMode: Boolean;
    class procedure ApplyThemeToForm(AForm: TForm);
  end;

implementation

const
  DWMWA_USE_IMMERSIVE_DARK_MODE_19 = 19;
  DWMWA_USE_IMMERSIVE_DARK_MODE_20 = 20;

{ TSystemThemeHelper }

class function TSystemThemeHelper.IsSystemDarkMode: Boolean;
var
  Reg: HKEY;
  Value: DWORD;
  Size: DWORD;
begin
  Result := False;
  if RegOpenKeyEx(HKEY_CURRENT_USER,
    'Software\Microsoft\Windows\CurrentVersion\Themes\Personalize',
    0, KEY_READ, Reg) = ERROR_SUCCESS then
  try
    Size := SizeOf(Value);
    if RegQueryValueEx(Reg, 'AppsUseLightTheme', nil, nil,
      @Value, @Size) = ERROR_SUCCESS then
      Result := (Value = 0); // 0 = тёмная тема, 1 = светлая
  finally
    RegCloseKey(Reg);
  end;
end;

class procedure TSystemThemeHelper.ApplyThemeToForm(AForm: TForm);
var
  DarkMode: BOOL;
  Attr: Integer;
begin
  if AForm = nil then Exit;

  if IsSystemDarkMode then
  begin
    if not TStyleManager.TrySetStyle('Windows10 Dark') then
      if not TStyleManager.TrySetStyle('Carbon') then
        TStyleManager.TrySetStyle('Windows');
  end
  else
  begin
    TStyleManager.TrySetStyle('Windows');
  end;

  DarkMode := IsSystemDarkMode;
  Attr := DWMWA_USE_IMMERSIVE_DARK_MODE_20; // для Windows 11
  if TOSVersion.Build < 22000 then
    Attr := DWMWA_USE_IMMERSIVE_DARK_MODE_19; // для Windows 10

  DwmSetWindowAttribute(AForm.Handle, Attr, @DarkMode, SizeOf(DarkMode));
end;

end.
