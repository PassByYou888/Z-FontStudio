program zfontstudio;

{$MODE DELPHI}
{$H+}

uses
  Interfaces, Forms,
  Z.FontStudio.Form;

begin
  Application.Scaled := False;
  Application.Initialize;
  Application.Title := 'Z-FontStudio';
  Application.CreateForm(TZFontStudioForm, ZFontStudioForm);
  Application.OnException := ZFontStudioForm.HandleException;
  Application.Run;
end.