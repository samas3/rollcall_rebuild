unit Unit1;

// Reconstructed from the unpacked binary rollcall_unpacked.exe.
//
// Evidence for the handler addresses, strings, property/method wrappers,
// and WinAPI calls is recorded in ../analysis/rollcall_analysis.md and
// ../analysis/handlers_disasm.txt.
//
// This is behaviour-equivalent reconstructed code, not the original source.

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.ShellAPI,
  System.SysUtils, System.Classes, System.IniFiles,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  SpeechLib_TLB,
  sSkinManager, sSkinProvider, sButton, sLabel, sCheckBox, sMemo, Vcl.StdCtrls;

type
  TForm1 = class(TForm)
    Label1: TsLabelFX;
    sWebLabel1: TsWebLabel;
    sButton1: TsButton;
    Memo1: TsMemo;
    sCheckBox1: TsCheckBox;
    editList: TsButton;
    sSkinManager1: TsSkinManager;
    sSkinProvider1: TsSkinProvider;
    SpVoice1: TSpVoice;

    procedure FormCreate(Sender: TObject);
    procedure sButton1Click(Sender: TObject);
    procedure sCheckBox1Click(Sender: TObject);
    procedure editListClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

var
  Ini: TIniFile;       // global at 0x63dba4
  ListCount: Integer;  // global at 0x63dba0

// Exact check observed at 0x6209ba:
//   [sSkinManager1 + $48] -> [+$8] -> compare [+$8] with 0.
// The original code did not nil-check the intermediate pointers.
function SkinManagerDataMissing(Manager: TObject): Boolean;
var
  P1, P2: Pointer;
begin
  P1 := PPointer(NativeUInt(Manager) + $48)^;
  P2 := PPointer(NativeUInt(P1) + $8)^;
  Result := PPointer(NativeUInt(P2) + $8)^ = nil;
end;

// 0x620ab8: callback passed to SetTimer.
// It ignores the callback parameters and uses the global Form1 instead.
procedure TimerProc(hWnd: HWND; uMsg: UINT; idEvent: UINT_PTR;
  dwTime: DWORD); stdcall;
begin
  Form1.Label1.Tag := Form1.Label1.Tag + 1;
  Form1.Label1.Caption := Form1.Memo1.Lines[Form1.Label1.Tag - 1];

  if Form1.Label1.Tag >= ListCount then
    Form1.Label1.Tag := 0;
end;

// 0x6208d8
procedure TForm1.FormCreate(Sender: TObject);
begin
  Ini := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Config.ini');

  // Observed string is '.\名单.txt': relative to the current working
  // directory, not to the executable directory.
  Memo1.Lines.LoadFromFile('.\名单.txt');
  ListCount := Memo1.Lines.Count;

  if ListCount = 0 then
    ShowMessage('名单里没人！');

  if Ini.ReadBool('Convention', 'Speak', True) then
  begin
    sButton1.Tag := 1;
    sCheckBox1.Checked := True;

    // 0x61fb0c = TSpVoice.put_Volume, 0x61fa58 = TSpVoice.put_Rate
    SpVoice1.Volume := 100;
    SpVoice1.Rate := 0;
  end;

  if SkinManagerDataMissing(sSkinManager1) then
    ShowMessage('皮肤文件丢失1');
end;

// 0x620b4c
procedure TForm1.sButton1Click(Sender: TObject);
begin
  if sButton1.Caption = '开始' then
  begin
    SetTimer(Handle, 1, 60, @TimerProc);
    sButton1.Caption := '就你了';
  end
  else if sButton1.Caption = '就你了' then
  begin
    KillTimer(Handle, 1);
    sButton1.Caption := '开始';

    if sButton1.Tag = 1 then
      // 0x407b6c converts UnicodeString to WideString; 0x61fee4 calls
      // ISpeechVoice.Speak with Flags = 1 (SVSFAsync, asynchronous speech).
      SpVoice1.Speak(WideString(Label1.Caption), 1);
  end;
end;

// 0x620c80
procedure TForm1.sCheckBox1Click(Sender: TObject);
begin
  // The binary reads sCheckBox1.Checked twice (two separate tests), so the
  // reconstructed code keeps two independent if statements.
  if sCheckBox1.Checked then
  begin
    Ini.WriteBool('Convention', 'Speak', True);
    sButton1.Tag := 1;
  end;

  if not sCheckBox1.Checked then
  begin
    Ini.WriteBool('Convention', 'Speak', False);
    sButton1.Tag := 0;
  end;
end;

// 0x620d2c
procedure TForm1.editListClick(Sender: TObject);
var
  FileName: string;
begin
  FileName := ExtractFilePath(ParamStr(0)) + '名单.txt';
  ShellExecuteW(Handle, 'Open', PWideChar(FileName), nil, nil, SW_SHOWNORMAL);
end;

end.
