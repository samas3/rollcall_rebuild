program RollCall;

// Reconstructed Delphi project for rollcall.exe ("梦畅语音点名软件 1.0").
// The original executable is a Delphi XE2-era VCL application.
// See README.md for required third-party packages and runtime files.

uses
  Vcl.Forms,
  Unit1 in 'Unit1.pas' {Form1};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
