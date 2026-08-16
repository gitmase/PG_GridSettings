unit PgTableGetInfo;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ComCtrls,
  Vcl.ExtCtrls;

type
  TPgTableGet = class(TForm)
    btnReadFile: TButton;
    btnSaveFile: TButton;
    lblStatus: TLabel;
    ProgressBar: TProgressBar;
    pnlLog: TMemo;
    dlgOpen: TOpenDialog;
    dlgSave: TSaveDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure btnReadFileClick(Sender: TObject);
    procedure btnSaveFileClick(Sender: TObject);
  private
    { Private declarations }
    FLoadedLines: TStringList;
    FLogFile: TStringList;
    procedure DisplayError(const Msg: string);
    procedure DisplayInfo(const Msg: string);
    procedure LogMsg(const Msg: string);
    procedure SaveLogFile;
    procedure ClearLogFile;
    procedure UpdateProgress(Value, Max: Integer);
    procedure ResetProgress;
  public
    { Public declarations }
    function ReadFileContent(const FileName: string; out Success: Boolean): TStringList;
    function SaveStringListToFile(const List: TStringList; const FileName: string): Boolean;
  end;

var
  PgTableGet: TPgTableGet;

implementation

{$R *.dfm}

const
  LOG_FILE_NAME = 'FileReaderWriter.log';

// -------------------------------------------------------------------
// Logging  to Logfile
// -------------------------------------------------------------------

procedure TPgTableGet.LogMsg(const Msg: string);
begin
  FLogFile.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss', Now) + ' | ' + Msg);
  pnlLog.Lines.Add(FormatDateTime('hh:nn:ss', Now) + ' | ' + Msg);
end;

procedure TPgTableGet.ClearLogFile;
begin
  FLogFile.Clear;
  pnlLog.Clear;
end;

procedure TPgTableGet.SaveLogFile;
begin
  try
    FLogFile.SaveToFile(ExtractFilePath(Application.ExeName) + LOG_FILE_NAME);
  except
    on E: Exception do
      { Silently fail logging — don't disrupt app for log errors }
  end;
end;

// -------------------------------------------------------------------
// Progress Bar Helpers
// -------------------------------------------------------------------

procedure TPgTableGet.UpdateProgress(Value, Max: Integer);
begin
  ProgressBar.Max := Max;
  ProgressBar.Position := Value;
  ProgressBar.Visible := True;
  Application.ProcessMessages;
end;

procedure TPgTableGet.ResetProgress;
begin
  ProgressBar.Position := 0;
  ProgressBar.Visible := False;
  Application.ProcessMessages;
end;

// -------------------------------------------------------------------
// Dialog Helpers
// -------------------------------------------------------------------

procedure TPgTableGet.DisplayError(const Msg: string);
begin
  LogMsg('ERROR: ' + Msg);
  MessageDlg(Msg, mtError, [mbOK], 0);
end;

procedure TPgTableGet.DisplayInfo(const Msg: string);
begin
  LogMsg('INFO: ' + Msg);
  MessageDlg(Msg, mtInformation, [mbOK], 0);
end;

// -------------------------------------------------------------------
// Debug Output Helper
// -------------------------------------------------------------------

procedure DebugWriteStringList(const List: TStringList);
var
  i: Integer;
begin
  if not Assigned(List) then
  begin
    OutputDebugString(PWideChar('StringList is nil'));
    Exit;
  end;

  OutputDebugString(PWideChar(Format('--- StringList Start --- (%d lines)', [List.Count])));
  for i := 0 to List.Count - 1 do
  begin
    OutputDebugString(PWideChar(Format('[%d] %s', [i, List[i]])));
  end;
  OutputDebugString(PWideChar('--- StringList End ---'));
end;

// -------------------------------------------------------------------
// File Reading Function
// -------------------------------------------------------------------

function TPgTableGet.ReadFileContent(const FileName: string; out Success: Boolean): TStringList;
begin
  Result := TStringList.Create;
  Success := False;

  try
    if not FileExists(FileName) then
    begin
      LogMsg('File not found: ' + FileName);

      if MessageDlg(
           'File not found:' + sLineBreak + sLineBreak +
           FileName + sLineBreak + sLineBreak +
           'Do you want to continue?',
           mtWarning, [mbYes, mbNo], 0) = mrNo then
      begin
        Result.Free;
        Result := nil;
        Exit;
      end;
    end;

    Result.LoadFromFile(FileName);
    Success := True;

    if Result.Count > 0 then
    begin
      UpdateProgress(0, Result.Count);
      var i: Integer;
      for i := 0 to Result.Count - 1 do
      begin
        OutputDebugString(PWideChar(Format('[%d] %s', [i, Result[i]])));

        if (i mod (Result.Count div 10 + 1)) = 0 then
          UpdateProgress(i, Result.Count);
      end;
      UpdateProgress(Result.Count, Result.Count);
      ResetProgress;
    end;

    LogMsg(Format('Loaded %d lines from: %s', [Result.Count, FileName]));
  except
    on E: EOSError do
    begin
      Result.Free;
      Result := nil;
      DisplayError('Error accessing file:' + sLineBreak + sLineBreak +
                   FileName + sLineBreak + sLineBreak +
                   'System Error:' + sLineBreak + E.Message);
      ResetProgress;
    end;
    on E: EInOutError do
    begin
      Result.Free;
      Result := nil;
      DisplayError('I/O Error:' + sLineBreak + sLineBreak +
                   FileName + sLineBreak + sLineBreak +
                   'Details:' + sLineBreak + E.Message);
      ResetProgress;
    end;
    on E: Exception do
    begin
      Result.Free;
      Result := nil;
      DisplayError('Unexpected error:' + sLineBreak + sLineBreak +
                   FileName + sLineBreak + sLineBreak +
                   'Details:' + sLineBreak + E.Message);
      ResetProgress;
    end;
  end;
end;

// -------------------------------------------------------------------
// File Saving Function
// -------------------------------------------------------------------

function TPgTableGet.SaveStringListToFile(const List: TStringList; const FileName: string): Boolean;
begin
  Result := False;

  if not Assigned(List) then
  begin
    DisplayError('Cannot save: TStringList is nil');
    Exit;
  end;

  if List.Count = 0 then
  begin
    DisplayInfo('StringList is empty — nothing to save');
    Exit;
  end;

  // Check if file exists and confirm overwrite
  if FileExists(FileName) then
  begin
    if MessageDlg(
         'File already exists:' + sLineBreak + sLineBreak +
         FileName + sLineBreak + sLineBreak +
         'Overwrite existing file?',
         mtWarning, [mbYes, mbNo], 0) = mrNo then
    begin
      LogMsg('Save cancelled by user: ' + FileName);
      Exit;
    end;
  end;

  try
    LogMsg('Saving file: ' + FileName);
    UpdateProgress(0, List.Count);

    var TempFile := FileName + '.tmp';
    List.SaveToFile(TempFile);

    UpdateProgress(List.Count div 2, List.Count);

    if FileExists(FileName) then
      DeleteFile(FileName);
    RenameFile(TempFile, FileName);

    UpdateProgress(List.Count, List.Count);
    ResetProgress;

    Result := True;
    LogMsg(Format('Saved %d lines to: %s', [List.Count, FileName]));
    DisplayInfo('File saved successfully:' + sLineBreak + FileName);
  except
    on E: EOSError do
    begin
      DisplayError('Error saving file:' + sLineBreak + sLineBreak +
                   'Permission denied or file is locked:' + sLineBreak + sLineBreak +
                   FileName + sLineBreak + sLineBreak +
                   'System Error:' + sLineBreak + E.Message);
      ResetProgress;
    end;
    on E: EInOutError do
    begin
      DisplayError('I/O Error during save:' + sLineBreak + sLineBreak +
                   FileName + sLineBreak + sLineBreak +
                   'Details:' + sLineBreak + E.Message);
      ResetProgress;
    end;
    on E: Exception do
    begin
      DisplayError('Error saving file:' + sLineBreak + sLineBreak +
                   'Unexpected error:' + sLineBreak + sLineBreak +
                   FileName + sLineBreak + sLineBreak +
                   'Details:' + sLineBreak + E.Message);
      ResetProgress;
    end;
  end;
end;
// -------------------------------------------------------------------
// Button Click Handlers
// -------------------------------------------------------------------

procedure TPgTableGet.btnReadFileClick(Sender: TObject);
var
  Lines: TStringList;
  Success: Boolean;
begin
  // Open file dialog
  dlgOpen.Title := 'Select file to read';
  dlgOpen.Filter := 'Text files (*.txt)|*.txt|CSV files (*.csv)|*.csv|All files (*.*)|*.*';
  dlgOpen.DefaultExt := 'txt';
  dlgOpen.InitialDir := ExtractFilePath(Application.ExeName);

  if dlgOpen.Execute then
  begin
    Lines := ReadFileContent(dlgOpen.FileName, Success);

    try
      if Success then
      begin
        // Free previous data
        if Assigned(FLoadedLines) then
          FreeAndNil(FLoadedLines);

        FLoadedLines := Lines;
        lblStatus.Caption := Format('Loaded %d lines from: %s', [Lines.Count,
          ExtractFileName(dlgOpen.FileName)]);
        LogMsg('Read complete: ' + dlgOpen.FileName);
      end
      else
      begin
        lblStatus.Caption := 'Failed to load file';
        LogMsg('Read failed: ' + dlgOpen.FileName);
      end;
    finally
      if not Success then
        Lines.Free;
    end;
  end
  else
  begin
    LogMsg('Open file dialog cancelled');
    lblStatus.Caption := 'No file selected';
  end;
end;

procedure TPgTableGet.btnSaveFileClick(Sender: TObject);
var
  Success: Boolean;
begin
  if not Assigned(FLoadedLines) then
  begin
    DisplayInfo('No data loaded to save.' + sLineBreak + 'Click "Read File" first.');
    Exit;
  end;

  // Save file dialog
  dlgSave.Title := 'Save file as';
  dlgSave.Filter := 'Text files (*.txt)|*.txt|CSV files (*.csv)|*.csv|All files (*.*)|*.*';
  dlgSave.DefaultExt := 'txt';
  dlgSave.InitialDir := ExtractFilePath(Application.ExeName);

  if dlgSave.Execute then
  begin
    Success := SaveStringListToFile(FLoadedLines, dlgSave.FileName);

    if Success then
    begin
      lblStatus.Caption := 'File saved: ' + ExtractFileName(dlgSave.FileName);
    end
    else
    begin
      lblStatus.Caption := 'Save failed';
    end;
  end
  else
  begin
    LogMsg('Save file dialog cancelled');
    lblStatus.Caption := 'Save cancelled';
  end;
end;

// -------------------------------------------------------------------
// Form Events
// -------------------------------------------------------------------

procedure TPgTableGet.FormCreate(Sender: TObject);
begin
  FLoadedLines := nil;
  FLogFile := TStringList.Create;

  // Load existing log if present
  if FileExists(ExtractFilePath(Application.ExeName) + LOG_FILE_NAME) then
  begin
    try
      FLogFile.LoadFromFile(ExtractFilePath(Application.ExeName) + LOG_FILE_NAME);
      pnlLog.Lines.Assign(FLogFile);
    except
      on E: Exception do
        FLogFile.Clear;
    end;
  end;

  ProgressBar.Visible := False;
  lblStatus.Caption := 'Ready';
  Caption := 'File Reader/Writer';

  LogMsg('Application started');
end;

procedure TPgTableGet.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  LogMsg('Application closing');

  // Save log file
  SaveLogFile;

  // Cleanup
  if Assigned(FLoadedLines) then
    FreeAndNil(FLoadedLines);
  if Assigned(FLogFile) then
    FreeAndNil(FLogFile);
end;

end.
