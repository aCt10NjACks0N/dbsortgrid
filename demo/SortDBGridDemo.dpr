program SortDBGridDemo;

uses
  Vcl.Forms,
  MidasLib,
  SortDBGrid in '..\source\SortDBGrid.pas',
  MainForm in 'MainForm.pas' {FormMain};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFormMain, FormMain);
  Application.Run;
end.
