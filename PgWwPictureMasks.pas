unit PgWwPictureMasks;

interface

uses
  System.Classes, System.SysUtils,
  Data.DB,
  PgAccess,
  vcl.Dialogs, vcl.Grids,
  vcl.wwdatsrc, vcl.wwdbgrid, vcl.wwdbigrd;

type
  IPgPictureMaskBuilder = interface
    ['{B31E32E5-4B26-47C6-B963-35208F229D24}']

    procedure BuildMasks(
      APgTable: TPgTable;
      AMasks: TStrings);

    procedure ApplyMasks(
      AGrid: TwwDBGrid;
      const AMasks: TStrings);

    procedure BuildAndApply(
      APgTable: TPgTable;
      AGrid: TwwDBGrid);

    procedure BuildDisplayLabels(
      APgTable: TPgTable);

    procedure ConfigureFieldVisibility(APgTable: TPgTable);

  end;

function CreatePgPictureMaskBuilder: IPgPictureMaskBuilder;

implementation

type
  TPgPictureMaskBuilder = class(
    TInterfacedObject,
    IPgPictureMaskBuilder)
  private
    function MaskForField(AField: TField): string;
    function StringMask(AField: TStringField): string;
    function NumericMask(AField: TField): string;
  public
    procedure BuildMasks(
      APgTable: TPgTable;
      AMasks: TStrings);

    procedure ApplyMasks(
      AGrid: TwwDBGrid;
      const AMasks: TStrings);

    procedure BuildAndApply(
      APgTable: TPgTable;
      AGrid: TwwDBGrid);

    procedure BuildDisplayLabels(
      APgTable: TPgTable);

    procedure ConfigureFieldVisibility(APgTable: TPgTable);

  end;

function CreatePgPictureMaskBuilder: IPgPictureMaskBuilder;
begin
  Result := TPgPictureMaskBuilder.Create;
end;

function TPgPictureMaskBuilder.StringMask(
  AField: TStringField): string;
begin
  if AField.Size > 0 then
    Result := Format('*%d{@}', [AField.Size])
  else
    Result := '*@';
end;

function TPgPictureMaskBuilder.NumericMask(
  AField: TField): string;
begin
  // Optional minus sign, digits and optional two-decimal fraction.
  Result := '[-]*{#}[.*2{#}]';
end;

procedure TPgPictureMaskBuilder.ConfigureFieldVisibility(
  APgTable: TPgTable);
const
  HiddenFields: array[0..4] of string = (
    'pk',
    'firstdate',
    'lastdate',
    'status',
    'version'
  );
var
  I: Integer;
  Field: TField;
begin
  // Begin with every field visible.
  for I := 0 to APgTable.FieldCount - 1 do
    APgTable.Fields[I].Visible := True;

  // Hide the specified fields.
  for I := Low(HiddenFields) to High(HiddenFields) do
  begin
    Field := APgTable.FindField(HiddenFields[I]);

    if Assigned(Field) then
      Field.Visible := False;
  end;
end;

procedure TPgPictureMaskBuilder.BuildDisplayLabels(
  APgTable: TPgTable);
var
  I: Integer;
  Field: TField;
begin
  for I := 0 to APgTable.FieldCount - 1 do
  begin
    Field := APgTable.Fields[I];

    Field.DisplayLabel := UpperCase(
      StringReplace(
        Field.FieldName,
        '_',
        ' ',
        [rfReplaceAll]
      )
    );
  end;
end;

function TPgPictureMaskBuilder.MaskForField(
  AField: TField): string;
begin
  Result := '';

  case AField.DataType of
    ftString,
    ftWideString:
      begin
        if AField is TStringField then
          Result := StringMask(TStringField(AField))
        else
          Result := '*@';
      end;

    ftSmallint,
    ftInteger,
    ftWord,
    ftLargeint,
    ftAutoInc,
    ftShortint,
    ftByte,
    ftLongWord:
      Result := '[-]*{#}';

    ftSingle,
    ftFloat,
    ftExtended,
    ftCurrency,
    ftBCD,
    ftFMTBcd:
      Result := NumericMask(AField);

    ftDate:
      Result := '*2{#};/*2{#};/*4{#}';

    ftTime:
      Result := '*2{#}:*2{#}[:*2{#}]';

    ftDateTime,
    ftTimeStamp:
      Result :=
        '*2{#};/*2{#};/*4{#} ' +
        '*2{#}:*2{#}[:*2{#}]';

    ftGuid:
      Result :=
        '*8{!};-*4{!};-*4{!};-*4{!};-*12{!}';

    ftBoolean:
      Result := ''; // Prefer a checkbox, not a picture mask.
  end;
end;

procedure TPgPictureMaskBuilder.BuildMasks(
  APgTable: TPgTable;
  AMasks: TStrings);
var
  FieldIndex: Integer;
  Field: TField;
  Mask: string;
begin
  if not Assigned(APgTable) then
    raise EArgumentNilException.Create('APgTable');

  if not Assigned(AMasks) then
    raise EArgumentNilException.Create('AMasks');

  if not APgTable.Active then
    raise EDatabaseError.Create(
      'The TPgTable must be open before masks can be built.');

  AMasks.BeginUpdate;
  try
    AMasks.Clear;

    for FieldIndex := 0 to APgTable.FieldCount - 1 do
    begin
      Field := APgTable.Fields[FieldIndex];
      Mask := MaskForField(Field);


      if Mask <> '' then
        AMasks.Values[Field.FieldName] := Mask;
    end;
  finally
    AMasks.EndUpdate;
  end;
end;

procedure TPgPictureMaskBuilder.ApplyMasks(
  AGrid: TwwDBGrid;
  const AMasks: TStrings);
var
  I: Integer;
  FieldName: string;
  Mask: string;
begin
  if not Assigned(AGrid) then
    raise EArgumentNilException.Create('AGrid');

  if not Assigned(AMasks) then
    raise EArgumentNilException.Create('AMasks');

  // TPgTable is not an InfoPower dataset, so store masks in the grid.
  //AGrid.PictureMaskFromDataSet := False;
  AGrid.Selected.Clear;
  AGrid.UseTFields :=true;

  for I := 0 to AMasks.Count - 1 do
  begin
    FieldName := AMasks.Names[I];
    Mask := AMasks.ValueFromIndex[I];

    if (FieldName <> '') and (Mask <> '') then
    begin
      AGrid.SetPictureMask(FieldName, Mask);
      AGrid.SetPictureAutoFill(FieldName, True);
    end;
  end;
end;

procedure TPgPictureMaskBuilder.BuildAndApply(
  APgTable: TPgTable;
  AGrid: TwwDBGrid);
var
  Masks: TStringList;
begin
  Masks := TStringList.Create;
  try
    BuildDisplayLabels(APgTable);
    ConfigureFieldVisibility(APgTable);

    AGrid.UseTFields := True;
    AGrid.Selected.Clear;
    AGrid.ApplySelected;

    BuildMasks(APgTable, Masks);
    ApplyMasks(AGrid, Masks);

    AGrid.Invalidate;
  finally
    Masks.Free;
  end;
end;

end.
