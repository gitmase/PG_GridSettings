object PgTableSetup: TPgTableSetup
  Left = 0
  Top = 0
  Caption = 'File Reader/Writer'
  ClientHeight = 400
  ClientWidth = 550
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnClose = FormClose
  OnCreate = FormCreate
  TextHeight = 15
  object lblStatus: TLabel
    Left = 250
    Top = 24
    Width = 32
    Height = 15
    Caption = 'Ready'
  end
  object btnReadFile: TButton
    Left = 16
    Top = 16
    Width = 100
    Height = 32
    Caption = 'Read File'
    TabOrder = 0
    OnClick = btnReadFileClick
  end
  object btnSaveFile: TButton
    Left = 130
    Top = 16
    Width = 100
    Height = 32
    Caption = 'Save File'
    TabOrder = 1
    OnClick = btnSaveFileClick
  end
  object ProgressBar: TProgressBar
    Left = 16
    Top = 60
    Width = 518
    Height = 18
    TabOrder = 2
    Visible = False
  end
  object pnlLog: TMemo
    Left = 8
    Top = 84
    Width = 518
    Height = 295
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 3
  end
  object dlgOpen: TOpenDialog
    Left = 320
    Top = 16
  end
  object dlgSave: TSaveDialog
    Left = 370
    Top = 16
  end
end
