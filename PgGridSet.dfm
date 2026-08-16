object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Form1'
  ClientHeight = 736
  ClientWidth = 831
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCreate = FormCreate
  DesignSize = (
    831
    736)
  TextHeight = 15
  object Label1: TLabel
    Left = 8
    Top = 8
    Width = 42
    Height = 15
    Caption = 'Schema'
  end
  object Button1: TButton
    Left = 230
    Top = 8
    Width = 75
    Height = 25
    Caption = 'Process'
    TabOrder = 0
    OnClick = Button1Click
  end
  object Edit1: TEdit
    Left = 56
    Top = 8
    Width = 137
    Height = 23
    TabOrder = 1
    Text = 'color_data'
  end
  object Memo1: TMemo
    Left = 0
    Top = 43
    Width = 832
    Height = 474
    Anchors = [akLeft, akTop, akRight]
    Lines.Strings = (
      'Generate wwDbGrid Data')
    TabOrder = 2
  end
  object wwDBGrid1: TwwDBGrid
    Left = 0
    Top = 523
    Width = 832
    Height = 205
    Selected.Strings = (
      'pk'#9'21'#9'PK'#9'F'#9
      'status'#9'9'#9'Status'#9'F'#9
      'firstdate'#9'20'#9'First Date'#9'T'#9
      'lastdate'#9'20'#9'Last Date'#9'T'#9
      'version'#9'10'#9'Version'#9'T'#9
      'fluo_pink'#9'5'#9'fluo_pink'#9'F'#9)
    IniAttributes.Delimiter = ';;'
    IniAttributes.UnicodeIniFile = False
    TitleColor = clBtnFace
    FixedCols = 0
    ShowHorzScrollBar = True
    Anchors = [akLeft, akTop, akRight, akBottom]
    DataSource = wwDataSource1
    TabOrder = 3
    TitleAlignment = taLeftJustify
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -12
    TitleFont.Name = 'Segoe UI'
    TitleFont.Style = []
    TitleLines = 1
    TitleButtons = False
  end
  object Button2: TButton
    Left = 328
    Top = 8
    Width = 75
    Height = 25
    Caption = 'Grid'
    TabOrder = 4
    OnClick = Button2Click
  end
  object Button3: TButton
    Left = 416
    Top = 8
    Width = 75
    Height = 25
    Caption = 'Main'
    TabOrder = 5
    OnClick = Button3Click
  end
  object PgConnection1: TPgConnection
    Username = 'pgadmin'
    Server = '10.211.55.2'
    Database = 'postgres'
    Schema = 'color_data'
    Connected = True
    Left = 32
    Top = 376
    EncryptedPassword = '8FFF90FF8CFF8BFF98FF8DFF9AFF8CFF'
  end
  object PgQuery1: TPgQuery
    Connection = PgConnection1
    SQL.Strings = (
      
        'SELECT table_name FROM information_schema.tables WHERE table_sch' +
        'ema = '#39'color_data'#39' AND table_type = '#39'BASE TABLE'#39';')
    Left = 112
    Top = 376
  end
  object PgQuery2: TPgQuery
    Connection = PgConnection1
    SQL.Strings = (
      
        'SELECT table_name FROM information_schema.tables WHERE table_sch' +
        'ema = '#39'color_data'#39' AND table_type = '#39'BASE TABLE'#39';')
    Left = 192
    Top = 376
  end
  object PgTable1: TPgTable
    TableName = 'color_data.ink_set'
    DataTypeMap = <
      item
        DBType = 523
        FieldType = ftString
      end
      item
        DBType = 517
        FieldType = ftString
      end
      item
        DBType = 511
        FieldType = ftInteger
      end
      item
        DBType = 521
        FieldType = ftTimeStamp
      end
      item
        DBType = 509
        FieldType = ftDate
      end
      item
        DBType = 518
        FieldType = ftTime
      end
      item
        DBType = 513
        FieldType = ftFloat
      end
      item
        FieldName = 'fluo_pink'
        FieldType = ftBoolean
      end>
    Connection = PgConnection1
    Active = True
    Left = 272
    Top = 376
  end
  object wwDataSource1: TwwDataSource
    DataSet = PgTable1
    Enabled = False
    Left = 368
    Top = 376
  end
end
