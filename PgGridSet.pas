unit PgGridSet;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Data.DB, MemDS, DBAccess,
  PgAccess, PgDataTypeMap, vcl.wwdatsrc, Vcl.Grids, vcl.wwdbgrid,
  vcl.wwdbigrd, PgTableGetInfo;

type
  TForm1 = class(TForm)
    PgConnection1: TPgConnection;
    PgQuery1: TPgQuery;
    Button1: TButton;
    Edit1: TEdit;
    Memo1: TMemo;
    Label1: TLabel;
    PgQuery2: TPgQuery;
    wwDBGrid1: TwwDBGrid;
    PgTable1: TPgTable;
    wwDataSource1: TwwDataSource;
    Button2: TButton;
    Button3: TButton;
    procedure Button1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    function SplitStringToList(const AText, ADelimiter: string): TStringList;
    function SplitToStringList(const AText: string; const ADelimiter: Char): TStringList;
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}
Uses
  PgWwPictureMasks;

function TForm1.SplitToStringList(const AText: string; const ADelimiter: Char): TStringList;
var
  PartsArray: TArray<string>;
  Part: string;
begin
  Result := TStringList.Create;
  PartsArray := AText.Split([ADelimiter]);
  for Part in PartsArray do
    Result.Add(Part);
end;

function TForm1.SplitStringToList(const AText, ADelimiter: string): TStringList;
var
  StartPos: Integer;
  DelimPos: Integer;
  SearchText: string;
  PartText: string;
begin
  Result := TStringList.Create;

  if ADelimiter = '' then
  begin
    Result.Add(AText);
    Exit;
  end;

  StartPos := 1;

  while StartPos <= Length(AText) do
  begin
    SearchText := Copy(AText, StartPos, MaxInt);
    DelimPos := Pos(ADelimiter, SearchText);

    if DelimPos > 0 then
    begin
      PartText := Copy(AText, StartPos, DelimPos - 1);
      Result.Add(PartText);

      StartPos := StartPos + DelimPos + Length(ADelimiter) - 1;
    end
    else
    begin
      PartText := Copy(AText, StartPos, MaxInt);
      Result.Add(PartText);
      Exit;
    end;
  end;

  // Handles case where string ends with the delimiter.
  if Copy(AText, Length(AText) - Length(ADelimiter) + 1, Length(ADelimiter)) = ADelimiter then
    Result.Add('');
end;


procedure TForm1.Button2Click(Sender: TObject);
var
  //PictureMaskSL : TStringList;
  Builder: IPgPictureMaskBuilder;
begin
  //wwDBGrid1.Selected.Clear;
  //wwDBGrid1.UseTFields :=true;
  wwDBGrid1.DataSource.DataSet.Open;
  Builder := PgWwPictureMasks.CreatePgPictureMaskBuilder;
  Builder.BuildMasks(PgTable1, Memo1.Lines);
  Builder.BuildAndApply(PgTable1, wwDBGrid1);

  wwDBGrid1.DataSource.Enabled := true;
  wwDBGrid1.Enabled := true;

end;

procedure TForm1.Button3Click(Sender: TObject);
begin
  //pgTable1.EnableControls;
  PgTableGet.Show;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  Try
  // Configure PostgreSQL connection (adjust as needed)
    PgConnection1.Connected := false;
    PgConnection1.Server := '10.211.55.2';
    PgConnection1.Database := 'postgres';
    PgConnection1.Port := 5432;
    PgConnection1.Schema := 'color_data';
    PgConnection1.UserName := 'pgadmin';
    PgConnection1.Password := 'postgres';
    PgConnection1.Connect;
    ShowMessage('Connected');

  Except
    on E : Exception do
    begin
      ShowMessage('Exception class name = '+E.ClassName);
      ShowMessage('Exception message = '+E.Message);
      Exit;
    end;
  End;

  PgTable1.DataTypeMap.AddDBTypeRule(pgUUID, ftString);
  PgTable1.DataTypeMap.AddDBTypeRule(pgText, ftString);
  PgTable1.DataTypeMap.AddDBTypeRule(pgInteger, ftInteger);
  //PgTable1.DataTypeMap.AddDBTypeRule(pgBoolean, ftBoolean);
  PgTable1.DataTypeMap.AddDBTypeRule(pgTimeStampWithTimeZone,ftDateTime);
  PgTable1.DataTypeMap.AddDBTypeRule(pgNumeric,
    0, rlAny,  // precision range
    2, 2,      // scale range: exactly 2
    ftFloat
  );
  // may need TFloatField(PgTable1.FieldByName('amount')).DisplayFormat := '0.00';
end;

procedure TForm1.Button1Click(Sender: TObject);
var
  SchemaName: string;
  TableList: TStringList;
  TableName: string;
  //FieldList: TStringList;
  FieldTypeList: TStringList;
  FieldName: string;
  FieldName1: string;
  FieldType: string;
  FieldSettings: TStringList;
  FileName: string;
  //QueryString: string;
  QueryStringList: TStringList;
  QueryString2List: TStringList;
  PartsList:  TStringList;
begin
  SchemaName := Edit1.Text;
  // ShowMessage('Schema: ' + Edit1.text + ': ' + SchemaName);
  if SchemaName.IsEmpty then
  begin
    Memo1.Lines.Add('Error: Schema name cannot be empty!');
    Exit;
  end;

  if not PgConnection1.Connected then
  begin
  ShowMessage('NotConnected');
    Try
      PgConnection1.Schema := SchemaName;
      PgConnection1.Connect;
    Except
      Memo1.Lines.Add('Error: Not connected to PostgreSQL!');
      Exit;
    End;
  end;

  // Get list of tables in the schema
  TableList := TStringList.Create;
  QueryStringList := TStringList.Create;
  try
    // Query to fetch table names in the schema
    //PgQuery2 := TPgQuery.create(nil);
    with PgQuery1 do
    begin
      try
        Connection := PgConnection1;
        QueryStringList.Clear;
        QueryStringList.Add('SELECT table_name FROM information_schema.tables ' +
         'WHERE table_schema = ' + SchemaName.QuotedString +  ' AND table_type = ' + ('BASE TABLE').QuotedString  +';');
        // ParamByName('schema').AsString := SchemaName;
        //SQL.Clear;
        SQL := QueryStringList;
        Active := true;
        execute;
        while not EOF do
        begin
          TableList.Add(FieldByName('table_name').AsString);
          Memo1.Lines.Add(FieldByName('table_name').AsString);
          Next;
        end;
      finally
        // Free;
        sleep(0);
      end;
    end;

    if TableList.Count = 0 then
    begin
      Memo1.Lines.Add('No tables found in schema: ' + SchemaName);
      Exit;
    end;

    // Process each table
    //FieldTypeList := TStringList.Create;
    for TableName in TableList do
    begin
      //FieldSettings := TStringList.Create;
      Memo1.Lines.Add('Processing table: ' + TableName);
//      ShowMessage('Processing table: ' + TableName);
      // Get list of fields in the table
      try
        with PgQuery2 do
        begin

          FieldTypeList := TStringList.Create;

          try
           Active:=false;
           QueryString2List:=TStringList.Create;
           // Connection := PgConnection1;
           QueryString2List.Add('SELECT column_name, data_type FROM information_schema.columns ' +
                        'WHERE table_schema = ' + SchemaName.QuotedString + ' AND table_name = ' +
                        TableName.QuotedString + ' ORDER BY ordinal_position;');
            SQL := QueryString2List;
            Active := true;
            execute;
            while not EOF do
            begin
              FieldName := FieldByName('column_name').AsString;
              FieldType := FieldbyName('data_type').AsString;
              FieldTypeList.Add(FieldName + '|' + FieldType);
              Next;
            end;
          finally
            Sleep(0);
          end;
          QueryString2List.free;
        end;

        if FieldTypeList.Count = 0 then
        begin
          Memo1.Lines.Add('No fields found in table: ' + TableName);
          Continue;
        end;

        // Generate field settings for the table

        try
          FieldSettings := TStringList.Create;
          FieldSettings.Add('[General]');
          FieldSettings.Add('TableName=' + TableName);
          FieldSettings.Add('SchemaName=' + SchemaName);
          FieldSettings.Add('');
          FieldSettings.Add('[Fields]');

          for FieldName1 in FieldTypeList do
          begin
            PartsList := TStringList.Create;
            PartsList := SplitToStringList(FieldName1,'|');
            //Parts := SplitStringToList(FieldName,'|');
            FieldName := PartsList[0];
            FieldType := PartsList[1];
//           ShowMessage('FieldType: ' +  FieldType);
            PartsList.Free;
            // Generate default field settings
            FieldSettings.Add('Field[' + FieldName + '].DisplayLabel=' + FieldName);
            FieldSettings.Add('Field[' + FieldName + '].FieldName=' + FieldName);
            FieldSettings.Add('Field[' + FieldName + '].FieldType=' + FieldType);
            FieldSettings.Add('Field[' + FieldName + '].DisplayWidth=100');
            FieldSettings.Add('Field[' + FieldName + '].Visible=True');
            FieldSettings.Add('Field[' + FieldName + '].DisplayFormat=');
            FieldSettings.Add('Field[' + FieldName + '].EditMask=');
            FieldSettings.Add('Field[' + FieldName + '].Alignment=0');
            FieldSettings.Add('Field[' + FieldName + '].ReadOnly=False');
            FieldSettings.Add('Field[' + FieldName + '].Required=False');
            FieldSettings.Add('');
          end;

          // Save field settings to a file
          FileName := '.\Results\FieldSettings_' + TableName + '.ini';

          FieldSettings.SaveToFile(FileName);
          Memo1.Lines.Add('Saved field settings for table: ' + TableName + ' to ' + FileName);
        finally
          FieldSettings.Free;
          FieldTypeList.Free;
          sleep(0);
        end;
      finally
        sleep(0);
      end;
//     ShowMessage(TableName);
     Sleep(0);
    end;
  finally
    If (PartsList.Count>0) then PartsList.Free;
    If (FieldTypeList.Count>0) Then FieldTypeList.Free;
    If (TableList.Count>0) Then TableList.Free;
  end;

  Memo1.Lines.Add('All field settings generated successfully!');
end;

end.
