object FormMain: TFormMain
  Left = 0
  Top = 0
  Caption = 'TSortDBGrid demo'
  ClientHeight = 441
  ClientWidth = 684
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  TextHeight = 15
  object PanelTop: TPanel
    Left = 0
    Top = 0
    Width = 684
    Height = 81
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object LabelHelp: TLabel
      Left = 12
      Top = 12
      Width = 480
      Height = 15
      Caption =
        'Click a title to sort, Shift+click to add a column, Ctrl+click ' +
        'to restore the original order.'
    end
    object LabelSort: TLabel
      Left = 356
      Top = 48
      Width = 24
      Height = 15
      Caption = 'Sort:'
    end
    object ButtonFit: TButton
      Left = 12
      Top = 43
      Width = 90
      Height = 25
      Caption = 'Fit columns'
      TabOrder = 0
      OnClick = ButtonFitClick
    end
    object ButtonClear: TButton
      Left = 108
      Top = 43
      Width = 90
      Height = 25
      Caption = 'Clear sort'
      TabOrder = 1
      OnClick = ButtonClearClick
    end
    object CheckBoxCaseSensitive: TCheckBox
      Left = 216
      Top = 47
      Width = 121
      Height = 17
      Caption = 'Case-sensitive sort'
      TabOrder = 2
      OnClick = CheckBoxCaseSensitiveClick
    end
  end
  object Grid: TSortDBGrid
    Left = 0
    Top = 81
    Width = 684
    Height = 360
    Align = alClient
    DataSource = DataSource
    TabOrder = 1
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -12
    TitleFont.Name = 'Segoe UI'
    TitleFont.Style = []
    FitOnOpen = True
    AfterSort = GridAfterSort
  end
  object DataSource: TDataSource
    DataSet = DataSet
    Left = 512
    Top = 168
  end
  object DataSet: TClientDataSet
    Aggregates = <>
    Params = <>
    Left = 584
    Top = 168
    object DataSetId: TIntegerField
      FieldName = 'Id'
    end
    object DataSetCity: TStringField
      FieldName = 'City'
    end
    object DataSetName: TStringField
      FieldName = 'Name'
      Size = 40
    end
    object DataSetJoined: TDateField
      FieldName = 'Joined'
    end
    object DataSetBalance: TCurrencyField
      FieldName = 'Balance'
    end
  end
end
