unit MainForm;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Datasnap.DBClient, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Grids, Vcl.DBGrids, SortDBGrid;

type
  TFormMain = class(TForm)
    PanelTop: TPanel;
    LabelHelp: TLabel;
    LabelSort: TLabel;
    ButtonFit: TButton;
    ButtonClear: TButton;
    CheckBoxCaseSensitive: TCheckBox;
    Grid: TSortDBGrid;
    DataSource: TDataSource;
    DataSet: TClientDataSet;
    DataSetId: TIntegerField;
    DataSetCity: TStringField;
    DataSetName: TStringField;
    DataSetJoined: TDateField;
    DataSetBalance: TCurrencyField;
    procedure ButtonClearClick(Sender: TObject);
    procedure ButtonFitClick(Sender: TObject);
    procedure CheckBoxCaseSensitiveClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure GridAfterSort(Sender: TObject);
  end;

var
  FormMain: TFormMain;

implementation

{$R *.dfm}

procedure TFormMain.FormCreate(Sender: TObject);
const
  Cities: array [0 .. 4] of string = ('Oslo', 'lima', 'Quito', 'Accra', 'oslo');
  Names: array [0 .. 6] of string = ('banana', 'Cherry', 'apple', 'Banana', 'cherry', 'Damson plum', 'elderberry');
var
  I: Integer;
begin
  DataSet.CreateDataSet;
  DataSet.DisableControls;
  try
    for I := 1 to 200 do
      DataSet.AppendRecord([I, Cities[I mod 5], Names[I mod 7], EncodeDate(2020, 1, 1) + I * 7919 mod 2000, I * 7919 mod 10007 / 10]);
    DataSet.MergeChangeLog;
    DataSet.First;
  finally
    DataSet.EnableControls;
  end;
end;

procedure TFormMain.ButtonClearClick(Sender: TObject);
begin
  Grid.ClearSort;
end;

procedure TFormMain.ButtonFitClick(Sender: TObject);
begin
  Grid.FitColumns;
end;

procedure TFormMain.CheckBoxCaseSensitiveClick(Sender: TObject);
begin
  Grid.SortCaseSensitive := CheckBoxCaseSensitive.Checked;
end;

procedure TFormMain.GridAfterSort(Sender: TObject);
begin
  LabelSort.Caption := 'Sort: ' + Grid.SortFieldNames;
end;

end.
