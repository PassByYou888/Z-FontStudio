program zfontstudio;

{$MODE DELPHI}
{$H+}

uses
  Interfaces, Forms,
  Z.FontStudio.Form;
{$R *.res}

begin
  Application.Scaled := True;
  RequireDerivedFormResource := True;
  Application.Initialize;
  Application.Title := 'Z-FontStudio';
  Application.CreateForm(TZFontStudioForm, ZFontStudioForm);
  Application.OnException := ZFontStudioForm.HandleException;
  Application.Run;
end.