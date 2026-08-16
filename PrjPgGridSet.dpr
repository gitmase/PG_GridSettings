program PrjPgGridSet;

uses
  Vcl.Forms,
  PgGridSet in 'PgGridSet.pas' {Form1},
  PgWwPictureMasks in 'PgWwPictureMasks.pas',
  PgTableGetInfo in 'PgTableGetInfo.pas' {PgTableGet};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.CreateForm(TPgTableGet, PgTableGet);
  Application.Run;
end.
