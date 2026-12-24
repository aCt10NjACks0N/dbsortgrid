{ TSortDBGrid: a TDBGrid that sorts its dataset when a column title is clicked and fits column widths to their contents.

  Title clicks:
    Click         sort by the column, ascending; click again for descending
    Shift+click   add the column to the sort, or reverse it when it is already part of the sort
    Ctrl+click    remove the sort and restore the original order

  The dataset itself does the sorting, in memory, through its own index support. Recognized without any configuration:
    FireDAC, Devart data access components (UniDAC, PgDAC, MyDAC, ODAC, SDAC, LiteDAC, IBDAC), TClientDataSet and dbGo (ADO).
  Handle OnApplySort for any other dataset.

  NOTE: No database library is referenced by this unit. The dataset is recognized by the name of its class and is accessed through RTTI.

  Released under the MIT License. See the LICENSE file. }
unit SortDBGrid;

interface

uses
  Winapi.Windows, Winapi.Messages, System.Types, System.SysUtils, System.Classes, System.Rtti, Data.DB, Vcl.Graphics, Vcl.Controls, Vcl.Grids,
  Vcl.DBGrids;

type
  /// <summary>One field of a sort order.</summary>
  TSortItem = record
    FieldName: string;
    Descending: Boolean;
  end;

  TSortItems = TArray<TSortItem>;

  /// <summary>What FitColumns measures: the titles, the data, or both.</summary>
  TSortDBGridFitMode = (sfmTitles, sfmData, sfmBoth);

  /// <summary>Dataset libraries that TSortDBGrid can sort without help from the application.</summary>
  TSortDataSetKind = (sdkUnknown, sdkDevart, sdkFireDAC, sdkClientDataSet, sdkADO);

  TBeforeSortEvent = procedure(Sender: TObject; const SortFieldNames: string; var AllowSort: Boolean) of object;
  TApplySortEvent = procedure(Sender: TObject; const SortFieldNames: string; var Handled: Boolean) of object;

  TSortDBGrid = class(TDBGrid)
  private const
    WM_DATASET_OPENED = WM_USER + 101; // NOTE: WM_USER + 100 is used by TCustomDBGrid.
  private
    FItems: TSortItems;
    FSortedDataSet: TDataSet;    // dataset that FItems belongs to; nil while the sort has not been applied to any dataset
    FApplied: Boolean;           // FItems is in effect in FSortedDataSet
    FAppliedByEvent: Boolean;    // FItems was applied by OnApplySort
    FAppliedIndex: string;       // value that the grid assigned to the index property of the dataset
    FSavedIndexFieldNames: string;
    FSavedIndexName: string;
    FClientIndexNo: Integer;
    FSorting: Boolean;
    FOpenPending: Boolean;       // the dataset was opened; the sort and the column fit are still to be done
    FPressedTitle: Integer;      // grid column whose title the mouse was pressed on, or -1
    FTitleClicked: Boolean;
    FClickShift: TShiftState;
    FRtti: TRttiContext;
    FSortEnabled: Boolean;
    FMultiColumnSort: Boolean;
    FSortCaseSensitive: Boolean;
    FSortIndicators: Boolean;
    FFitOnOpen: Boolean;
    FFitStretch: Boolean;
    FFitMode: TSortDBGridFitMode;
    FFitMaxRows: Integer;
    FBeforeSort: TBeforeSortEvent;
    FAfterSort: TNotifyEvent;
    FOnApplySort: TApplySortEvent;
    function ActiveDataSet: TDataSet;
    function ArrowAreaWidth(WithNumber: Boolean): Integer;
    procedure AssignIndex(DataSet: TDataSet; Kind: TSortDataSetKind; const Items: TSortItems);
    function BuildIndexFieldNames(DataSet: TDataSet; Kind: TSortDataSetKind; const Items: TSortItems): string;
    procedure ChangeSort(const Items: TSortItems);
    procedure CreateClientIndex(DataSet: TDataSet; const IndexName: string; const Items: TSortItems);
    function CurrentItems: TSortItems;
    procedure DeleteClientIndex(DataSet: TDataSet; const IndexName: string);
    procedure DrawSortArrow(Column: TColumn; ACol, ARow: Integer; const ARect: TRect; AState: TGridDrawState);
    function FindProperty(DataSet: TDataSet; const Name: string): TRttiProperty;
    procedure ForgetSort;
    function GetIndexValue(DataSet: TDataSet; Kind: TSortDataSetKind): string;
    function GetSortFieldNames: string;
    function IsSortCurrent: Boolean;
    procedure MeasureColumns(var Widths: TArray<Integer>);
    procedure PostDataSetOpened;
    function ReadProperty(DataSet: TDataSet; const Name: string): string;
    procedure ReorderSelectedRows(const Bookmarks: TArray<TBookmark>);
    procedure RestoreIndex;
    procedure SetFitMaxRows(Value: Integer);
    procedure SetSortCaseSensitive(Value: Boolean);
    procedure SetSortedDataSet(Value: TDataSet);
    procedure SetSortFieldNames(const Value: string);
    procedure SetSortIndicators(Value: Boolean);
    procedure SortByTitle(Column: TColumn; Shift: TShiftState);
    procedure StretchWidths(var Widths: TArray<Integer>; ExtraWidth: Integer);
    function UsableWidth: Integer;
    procedure WriteProperty(DataSet: TDataSet; const Name, Value: string);
    procedure WMDataSetOpened(var Message: TMessage); message WM_DATASET_OPENED;
  protected
    procedure ColumnMoved(FromIndex, ToIndex: Longint); override;
    procedure CreateWnd; override;
    procedure DrawCell(ACol, ARow: Longint; ARect: TRect; AState: TGridDrawState); override;
    procedure LinkActive(Value: Boolean); override;
    procedure Loaded; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure TitleClick(Column: TColumn); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    /// <summary>Returns True when the grid can sort its dataset by this field.</summary>
    function CanSortField(Field: TField): Boolean;
    /// <summary>Removes the sort and restores the order the dataset had before the grid sorted it.</summary>
    procedure ClearSort;
    /// <summary>Sets the column widths from the titles and the data, as selected by the Fit properties.</summary>
    procedure FitColumns;
    /// <summary>Sorts by one field. With AddToSort the field is added to the present sort instead of replacing it.</summary>
    procedure SortByField(const FieldName: string; Descending: Boolean = False; AddToSort: Boolean = False);
    /// <summary>Returns the library the dataset belongs to, or sdkUnknown when it can be sorted only by OnApplySort.</summary>
    class function DataSetKind(DataSet: TDataSet): TSortDataSetKind; static;
    /// <summary>Converts text such as 'city;name DESC' to a list of sort items.</summary>
    class function ParseSort(const Text: string): TSortItems; static;
    /// <summary>Converts a list of sort items to text such as 'city;name DESC'.</summary>
    class function SortToText(const Items: TSortItems): string; static;
  published
    /// <summary>Fits the columns every time the dataset is opened.</summary>
    property FitOnOpen: Boolean read FFitOnOpen write FFitOnOpen default False;
    property FitMode: TSortDBGridFitMode read FFitMode write FFitMode default sfmBoth;
    /// <summary>Largest number of rows that FitColumns measures, counted around the current row.</summary>
    property FitMaxRows: Integer read FFitMaxRows write SetFitMaxRows default 100;
    /// <summary>Widens the narrowest columns until the columns fill the grid.</summary>
    property FitStretch: Boolean read FFitStretch write FFitStretch default True;
    /// <summary>Allows Shift+click to sort by more than one column.</summary>
    property MultiColumnSort: Boolean read FMultiColumnSort write FMultiColumnSort default True;
    /// <summary>NOTE: ADO decides about upper and lower case itself and ignores this property.</summary>
    property SortCaseSensitive: Boolean read FSortCaseSensitive write SetSortCaseSensitive default False;
    /// <summary>Allows the user to sort by clicking the titles. dgTitleClick must also be set in Options.</summary>
    property SortEnabled: Boolean read FSortEnabled write FSortEnabled default True;
    /// <summary>The sort order as text, for example 'city;name DESC'. When it is set while the dataset is closed, it is applied on open.</summary>
    property SortFieldNames: string read GetSortFieldNames write SetSortFieldNames;
    /// <summary>Shows an arrow in the title of every sorted column.</summary>
    property SortIndicators: Boolean read FSortIndicators write SetSortIndicators default True;
    property BeforeSort: TBeforeSortEvent read FBeforeSort write FBeforeSort;
    property AfterSort: TNotifyEvent read FAfterSort write FAfterSort;
    /// <summary>Lets the application do the sorting. SortFieldNames is empty when the sort is to be removed.</summary>
    property OnApplySort: TApplySortEvent read FOnApplySort write FOnApplySort;
  end;

implementation

uses
  System.Math, Data.DBConsts, Vcl.Themes;

const
  TextTypes = [ftString, ftFixedChar, ftWideString, ftFixedWideChar, ftMemo, ftWideMemo, ftFmtMemo, ftOraClob];
  MemoTypes = [ftMemo, ftWideMemo, ftFmtMemo, ftOraClob];
  UnsortableTypes = [ftUnknown, ftBlob, ftGraphic, ftParadoxOle, ftDBaseOle, ftTypedBinary, ftCursor, ftADT, ftArray, ftReference, ftDataSet,
    ftOraBlob, ftInterface, ftIDispatch, ftConnection, ftParams, ftStream, ftObject];
  CellPadding = 8; // free space around a cell's text, in pixels at 96 dpi

resourcestring
  SCannotSortField = 'The grid cannot sort by the field ''%s''';
  SCannotSortDataSet = 'The grid cannot sort a dataset of the class %s';

type
  { A second link to the dataset of the grid. It makes the dataset buffer more rows than the grid shows, so that they can be measured without
    moving the current row, firing scroll events or posting an edit. }
  TMeasureLink = class(TDataLink);

{ Construction }

constructor TSortDBGrid.Create(AOwner: TComponent);
begin
  FPressedTitle := -1;
  FSortEnabled := True;
  FMultiColumnSort := True;
  FSortIndicators := True;
  FFitMode := sfmBoth;
  FFitMaxRows := 100;
  FFitStretch := True;
  FRtti := TRttiContext.Create;
  inherited Create(AOwner);
end;

destructor TSortDBGrid.Destroy;
begin
  // The dataset can outlive the grid, for example in a data module.
  if (FSortedDataSet <> nil) and not (csDestroying in FSortedDataSet.ComponentState) then
    RestoreIndex;
  SetSortedDataSet(nil);
  inherited Destroy;
end;

procedure TSortDBGrid.CreateWnd;
begin
  inherited CreateWnd;
  if FOpenPending then
    PostDataSetOpened;
end;

procedure TSortDBGrid.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FSortedDataSet) then
  begin
    FSortedDataSet := nil;
    ForgetSort;
  end;
end;

{ Conversion between text and sort items }

class function TSortDBGrid.ParseSort(const Text: string): TSortItems;
var
  Position: Integer;

  function NextPart: string;
  var
    Start: Integer;
    Quoted: Boolean;
  begin
    Start := Position;
    Quoted := False;
    while (Position <= Length(Text)) and (Quoted or (Text[Position] <> ';')) do
    begin
      if Text[Position] = '"' then
        Quoted := not Quoted;
      Inc(Position);
    end;
    Result := Trim(Copy(Text, Start, Position - Start));
    Inc(Position);
  end;

var
  Part: string;
  Item: TSortItem;
begin
  Result := nil;
  Position := 1;
  while Position <= Length(Text) do
  begin
    Part := NextPart;
    Item.Descending := Part.EndsWith(' DESC', True);
    if Item.Descending then
      Part := Trim(Copy(Part, 1, Length(Part) - 5))
    else if Part.EndsWith(' ASC', True) then
      Part := Trim(Copy(Part, 1, Length(Part) - 4));
    if (Length(Part) > 1) and (Part[1] = '"') and (Part[Length(Part)] = '"') then
      Part := StringReplace(Copy(Part, 2, Length(Part) - 2), '""', '"', [rfReplaceAll]);
    if Part <> '' then
    begin
      Item.FieldName := Part;
      Result := Result + [Item];
    end;
  end;
end;

class function TSortDBGrid.SortToText(const Items: TSortItems): string;
var
  Item: TSortItem;
  Name: string;
begin
  Result := '';
  for Item in Items do
  begin
    Name := Item.FieldName;
    if (Name <> Trim(Name)) or (Pos(';', Name) > 0) or (Pos('"', Name) > 0) or Name.EndsWith(' DESC', True) or Name.EndsWith(' ASC', True) then
      Name := '"' + StringReplace(Name, '"', '""', [rfReplaceAll]) + '"';
    if Result <> '' then
      Result := Result + ';';
    Result := Result + Name;
    if Item.Descending then
      Result := Result + ' DESC';
  end;
end;

{ Access to the dataset }

class function TSortDBGrid.DataSetKind(DataSet: TDataSet): TSortDataSetKind;
var
  C: TClass;
begin
  Result := sdkUnknown;
  if DataSet = nil then
    Exit;
  C := DataSet.ClassType;
  while (C <> nil) and (C <> TDataSet) do
  begin
    if C.ClassNameIs('TFDDataSet') then
      Exit(sdkFireDAC);
    if C.ClassNameIs('TMemDataSet') and SameText(C.UnitName, 'MemDS') then
      Exit(sdkDevart);
    if C.ClassNameIs('TCustomClientDataSet') then
      Exit(sdkClientDataSet);
    if C.ClassNameIs('TCustomADODataSet') then
      Exit(sdkADO);
    C := C.ClassParent;
  end;
end;

function TSortDBGrid.ActiveDataSet: TDataSet;
begin
  if (DataLink <> nil) and DataLink.Active then
    Result := DataLink.DataSet
  else
    Result := nil;
end;

function TSortDBGrid.FindProperty(DataSet: TDataSet; const Name: string): TRttiProperty;
begin
  Result := FRtti.GetType(DataSet.ClassType).GetProperty(Name);
end;

function TSortDBGrid.ReadProperty(DataSet: TDataSet; const Name: string): string;
var
  Prop: TRttiProperty;
begin
  Prop := FindProperty(DataSet, Name);
  if Prop <> nil then
    Result := Prop.GetValue(DataSet).AsString
  else
    Result := '';
end;

procedure TSortDBGrid.WriteProperty(DataSet: TDataSet; const Name, Value: string);
var
  Prop: TRttiProperty;
begin
  Prop := FindProperty(DataSet, Name);
  if Prop = nil then
    DatabaseErrorFmt('%s.%s is not available', [DataSet.ClassName, Name], Self);
  Prop.SetValue(DataSet, Value);
end;

function TSortDBGrid.GetIndexValue(DataSet: TDataSet; Kind: TSortDataSetKind): string;
begin
  case Kind of
    sdkDevart, sdkFireDAC:
      Result := ReadProperty(DataSet, 'IndexFieldNames');
    sdkClientDataSet:
      Result := ReadProperty(DataSet, 'IndexName');
    sdkADO:
      Result := ReadProperty(DataSet, 'Sort');
  else
    Result := '';
  end;
end;

function TSortDBGrid.CanSortField(Field: TField): Boolean;
var
  Kind: TSortDataSetKind;
begin
  Result := False;
  if (Field = nil) or (Field.DataSet = nil) or (Field.DataType in UnsortableTypes) then
    Exit;
  Kind := DataSetKind(Field.DataSet);
  case Kind of
    sdkDevart:
      Result := (Pos('''', Field.FieldName) = 0) or (Pos('"', Field.FieldName) = 0);
    sdkFireDAC:
      Result := (Field.FieldKind in [fkData, fkInternalCalc]) and (Pos(';', Field.FieldName) = 0) and (Pos(':', Field.FieldName) = 0);
    sdkClientDataSet:
      Result := (Field.FieldKind in [fkData, fkInternalCalc]) and not (Field.DataType in MemoTypes) and (Pos(';', Field.FieldName) = 0);
    sdkADO:
      Result := (Field.FieldKind = fkData) and not (Field.DataType in MemoTypes) and (Pos(']', Field.FieldName) = 0);
  end;
  // The application may be able to sort what the dataset cannot.
  if not Result then
    Result := Assigned(FOnApplySort);
end;

function TSortDBGrid.BuildIndexFieldNames(DataSet: TDataSet; Kind: TSortDataSetKind; const Items: TSortItems): string;
var
  Item: TSortItem;
  Part, Suffix, Separator: string;
  IgnoreCase: Boolean;
begin
  Result := '';
  Separator := ';';
  for Item in Items do
  begin
    IgnoreCase := not FSortCaseSensitive and (DataSet.FieldByName(Item.FieldName).DataType in TextTypes);
    Part := Item.FieldName;
    Suffix := '';
    case Kind of
      sdkDevart:
        begin
          if Pos('''', Part) = 0 then
            Part := '''' + Part + ''''
          else
            Part := '"' + Part + '"';
          if Item.Descending then
            Suffix := ' DESC';
          if IgnoreCase then
            Suffix := Suffix + ' CIS';
        end;
      sdkFireDAC:
        begin
          if Item.Descending then
            Suffix := 'D';
          if IgnoreCase then
            Suffix := Suffix + 'N';
          if Suffix <> '' then
            Suffix := ':' + Suffix;
        end;
      sdkADO:
        begin
          Separator := ', ';
          Part := '[' + Part + ']';
          if Item.Descending then
            Suffix := ' DESC';
        end;
    end;
    if Result <> '' then
      Result := Result + Separator;
    Result := Result + Part + Suffix;
  end;
end;

procedure TSortDBGrid.CreateClientIndex(DataSet: TDataSet; const IndexName: string; const Items: TSortItems);
var
  Item: TSortItem;
  Fields, DescFields, CaseInsFields: string;

  procedure Add(var List: string);
  begin
    if List <> '' then
      List := List + ';';
    List := List + Item.FieldName;
  end;

begin
  for Item in Items do
  begin
    Add(Fields);
    if Item.Descending then
      Add(DescFields);
    if not FSortCaseSensitive and (DataSet.FieldByName(Item.FieldName).DataType in TextTypes) then
      Add(CaseInsFields);
  end;
  FRtti.GetType(DataSet.ClassType).GetMethod('AddIndex').Invoke(DataSet,
    [IndexName, Fields, TValue.From<TIndexOptions>([]), DescFields, CaseInsFields, 0]);
end;

procedure TSortDBGrid.DeleteClientIndex(DataSet: TDataSet; const IndexName: string);
begin
  FRtti.GetType(DataSet.ClassType).GetMethod('DeleteIndex').Invoke(DataSet, [IndexName]);
end;

procedure TSortDBGrid.AssignIndex(DataSet: TDataSet; Kind: TSortDataSetKind; const Items: TSortItems);
var
  IndexName, OldIndex: string;
begin
  case Kind of
    sdkDevart, sdkFireDAC:
      WriteProperty(DataSet, 'IndexFieldNames', BuildIndexFieldNames(DataSet, Kind, Items));
    sdkADO:
      WriteProperty(DataSet, 'Sort', BuildIndexFieldNames(DataSet, Kind, Items));
    sdkClientDataSet:
      begin
        // IndexFieldNames of TClientDataSet sorts only ascending and case-sensitive, so a temporary index is used.
        OldIndex := '';
        if IsSortCurrent then
          OldIndex := FAppliedIndex;
        Inc(FClientIndexNo);
        IndexName := Format('SortDBGrid_%p_%d', [Pointer(Self), FClientIndexNo]);
        CreateClientIndex(DataSet, IndexName, Items);
        WriteProperty(DataSet, 'IndexName', IndexName);
        if OldIndex <> '' then
          DeleteClientIndex(DataSet, OldIndex);
      end;
  end;
  FAppliedIndex := GetIndexValue(DataSet, Kind);
end;

procedure TSortDBGrid.RestoreIndex;
var
  Kind: TSortDataSetKind;
  OldIndex: string;
begin
  if not FApplied or FAppliedByEvent or (FSortedDataSet = nil) then
    Exit;
  Kind := DataSetKind(FSortedDataSet);
  if (Kind = sdkADO) and (FSortedDataSet.State = dsInactive) then
  begin
    FApplied := False; // ADO has dropped its sort together with the recordset
    Exit;
  end;
  if not IsSortCurrent then
  begin
    ForgetSort; // the application has set another index in the meantime, which is left alone
    Exit;
  end;
  OldIndex := FAppliedIndex;
  FApplied := False;
  if Kind = sdkADO then
    WriteProperty(FSortedDataSet, 'Sort', FSavedIndexFieldNames)
  else if FSavedIndexName <> '' then
    WriteProperty(FSortedDataSet, 'IndexName', FSavedIndexName)
  else
    WriteProperty(FSortedDataSet, 'IndexFieldNames', FSavedIndexFieldNames);
  if (Kind = sdkClientDataSet) and (FSortedDataSet.State <> dsInactive) then
    DeleteClientIndex(FSortedDataSet, OldIndex);
end;

{ Sorting }

function TSortDBGrid.IsSortCurrent: Boolean;
begin
  Result := FApplied and (FSortedDataSet <> nil) and
    (FAppliedByEvent or (GetIndexValue(FSortedDataSet, DataSetKind(FSortedDataSet)) = FAppliedIndex));
end;

function TSortDBGrid.CurrentItems: TSortItems;
begin
  // When the application has set another index on the dataset, the sort of the grid is no longer in effect.
  if FApplied and not IsSortCurrent then
    Result := nil
  else
    Result := FItems;
end;

procedure TSortDBGrid.ForgetSort;
begin
  FItems := nil;
  FApplied := False;
  FAppliedByEvent := False;
end;

procedure TSortDBGrid.SetSortedDataSet(Value: TDataSet);
begin
  if FSortedDataSet = Value then
    Exit;
  if FSortedDataSet <> nil then
    FSortedDataSet.RemoveFreeNotification(Self);
  FSortedDataSet := Value;
  if FSortedDataSet <> nil then
    FSortedDataSet.FreeNotification(Self);
end;

procedure TSortDBGrid.ChangeSort(const Items: TSortItems);
var
  DataSet: TDataSet;
  Kind: TSortDataSetKind;
  Item: TSortItem;
  Allow, Handled: Boolean;
  Row: TBookmark;
  Bookmarks: TArray<TBookmark>;
  I: Integer;
begin
  DataSet := ActiveDataSet;
  if (DataSet = nil) or FSorting or ((Items = nil) and (CurrentItems = nil)) then
    Exit;
  for Item in Items do
    if not CanSortField(DataSet.FieldByName(Item.FieldName)) then
      DatabaseErrorFmt(SCannotSortField, [Item.FieldName], Self);

  Allow := True;
  if Assigned(FBeforeSort) then
    FBeforeSort(Self, SortToText(Items), Allow);
  if not Allow then
    Exit;

  // Post or cancel a pending edit first. When posting fails, the exception leaves the sort as it was.
  DataSet.CheckBrowseMode;
  Kind := DataSetKind(DataSet);
  Handled := False;
  FSorting := True;
  try
    if Assigned(FOnApplySort) then
      FOnApplySort(Self, SortToText(Items), Handled);
    if Handled then
      RestoreIndex // of a sort that was done without the event
    else
    begin
      if (Items <> nil) and (Kind = sdkUnknown) then
        DatabaseErrorFmt(SCannotSortDataSet, [DataSet.ClassName], Self);
      Row := nil;
      if not DataSet.IsEmpty then
        Row := DataSet.Bookmark;
      if SelectedRows.Count > 1 then
      begin
        SetLength(Bookmarks, SelectedRows.Count);
        for I := 0 to High(Bookmarks) do
          Bookmarks[I] := SelectedRows[I];
      end;

      if Items = nil then
        RestoreIndex
      else
      begin
        if not IsSortCurrent then
        begin
          if Kind = sdkADO then
            FSavedIndexFieldNames := ReadProperty(DataSet, 'Sort')
          else
            FSavedIndexFieldNames := ReadProperty(DataSet, 'IndexFieldNames');
          FSavedIndexName := '';
          if Kind in [sdkFireDAC, sdkClientDataSet] then
            FSavedIndexName := ReadProperty(DataSet, 'IndexName');
        end;
        AssignIndex(DataSet, Kind, Items);
      end;

      // FireDAC, Devart and TClientDataSet stay on the current row; ADO goes to the first one.
      if (Row <> nil) and (DataSet.CompareBookmarks(DataSet.Bookmark, Row) <> 0) and DataSet.BookmarkValid(Row) then
        DataSet.GotoBookmark(Row);
      if Bookmarks <> nil then
        ReorderSelectedRows(Bookmarks);
    end;
    SetSortedDataSet(DataSet);
    FItems := Copy(Items);
    FApplied := Items <> nil;
    FAppliedByEvent := Handled;
  finally
    FSorting := False;
    InvalidateTitles;
  end;
  if Assigned(FAfterSort) then
    FAfterSort(Self);
end;

procedure TSortDBGrid.ReorderSelectedRows(const Bookmarks: TArray<TBookmark>);
var
  DataSet: TDataSet;
  Row, Item: TBookmark;
begin
  // TBookmarkList finds rows by binary search, so its items must be in the order of the dataset.
  DataSet := DataLink.DataSet;
  DataSet.DisableControls;
  try
    Row := DataSet.Bookmark;
    SelectedRows.Clear;
    for Item in Bookmarks do
      if DataSet.BookmarkValid(Item) then
      begin
        DataSet.GotoBookmark(Item);
        SelectedRows.CurrentRowSelected := True;
      end;
    DataSet.GotoBookmark(Row);
  finally
    DataSet.EnableControls;
  end;
end;

procedure TSortDBGrid.ClearSort;
begin
  if ActiveDataSet = nil then
    ForgetSort
  else
    ChangeSort(nil);
end;

procedure TSortDBGrid.SortByField(const FieldName: string; Descending, AddToSort: Boolean);
var
  Items: TSortItems;
  Item: TSortItem;
  I: Integer;
begin
  Item.FieldName := FieldName;
  Item.Descending := Descending;
  Items := nil;
  if AddToSort then
    Items := Copy(CurrentItems);
  for I := 0 to High(Items) do
    if SameText(Items[I].FieldName, FieldName) then
    begin
      Items[I].Descending := Descending;
      SetSortFieldNames(SortToText(Items));
      Exit;
    end;
  SetSortFieldNames(SortToText(Items + [Item]));
end;

procedure TSortDBGrid.SortByTitle(Column: TColumn; Shift: TShiftState);
var
  Items: TSortItems;
  Add, Descending: Boolean;
  I: Integer;
begin
  if ssCtrl in Shift then
  begin
    ClearSort;
    Exit;
  end;
  if (Column = nil) or not CanSortField(Column.Field) then
    Exit;
  Items := CurrentItems;
  Add := FMultiColumnSort and (ssShift in Shift);
  Descending := False;
  // A plain click on one of several sorted columns starts a new, ascending sort.
  if Add or (Length(Items) = 1) then
    for I := 0 to High(Items) do
      if SameText(Items[I].FieldName, Column.Field.FieldName) then
        Descending := not Items[I].Descending;
  SortByField(Column.Field.FieldName, Descending, Add);
end;

function TSortDBGrid.GetSortFieldNames: string;
begin
  Result := SortToText(CurrentItems);
end;

procedure TSortDBGrid.SetSortFieldNames(const Value: string);
begin
  // NOTE: At design time the dataset is not sorted, because its changed index would be saved in the form file.
  if (ActiveDataSet <> nil) and ([csDesigning, csLoading] * ComponentState = []) then
  begin
    FOpenPending := FOpenPending and FFitOnOpen; // the new sort replaces one that is waiting to be applied
    ChangeSort(ParseSort(Value));
  end
  else
  begin
    ForgetSort;
    SetSortedDataSet(nil);
    FItems := ParseSort(Value);
  end;
end;

procedure TSortDBGrid.SetSortCaseSensitive(Value: Boolean);
begin
  if FSortCaseSensitive = Value then
    Exit;
  FSortCaseSensitive := Value;
  if IsSortCurrent then
    ChangeSort(FItems);
end;

procedure TSortDBGrid.SetSortIndicators(Value: Boolean);
begin
  if FSortIndicators = Value then
    Exit;
  FSortIndicators := Value;
  InvalidateTitles;
end;

{ Opening and closing the dataset }

procedure TSortDBGrid.LinkActive(Value: Boolean);
begin
  if not (csDesigning in ComponentState) and not FSorting then
  begin
    if Value then
    begin
      // A sort belongs to one dataset. It is not carried over when the grid is connected to another one.
      if (FSortedDataSet <> nil) and (FSortedDataSet <> DataLink.DataSet) then
      begin
        ForgetSort;
        SetSortedDataSet(nil);
      end;
      if FFitOnOpen or ((FItems <> nil) and not FApplied) then
        PostDataSetOpened;
    end
    else
    begin
      FOpenPending := False;
      // NOTE: The dataset must not keep the sort while it is closed. If the application opens it with another query that does not return the
      // sorted field, the dataset would raise an exception.
      if (FSortedDataSet <> nil) and not (csDestroying in FSortedDataSet.ComponentState) then
        RestoreIndex;
    end;
  end;
  inherited LinkActive(Value);
end;

procedure TSortDBGrid.Loaded;
begin
  inherited Loaded;
  if not (csDesigning in ComponentState) and (ActiveDataSet <> nil) and (FFitOnOpen or (FItems <> nil)) then
    PostDataSetOpened;
end;

procedure TSortDBGrid.PostDataSetOpened;
begin
  // The work is done from a message, after the dataset has finished opening and has fired its events, but before the grid is painted.
  FOpenPending := True;
  if HandleAllocated then
    PostMessage(Handle, WM_DATASET_OPENED, 0, 0);
end;

procedure TSortDBGrid.WMDataSetOpened(var Message: TMessage);
var
  DataSet: TDataSet;
  Items: TSortItems;
  Item: TSortItem;
  AtFirstRow: Boolean;
begin
  if not FOpenPending then
    Exit;
  FOpenPending := False;
  DataSet := ActiveDataSet;
  if DataSet = nil then
    Exit;
  if (FItems <> nil) and not FApplied then
  begin
    // The query may have changed. Fields that are no longer there are left out.
    Items := nil;
    for Item in FItems do
      if CanSortField(DataSet.FindField(Item.FieldName)) then
        Items := Items + [Item];
    FItems := nil;
    if Items <> nil then
    begin
      AtFirstRow := DataSet.Bof;
      ChangeSort(Items);
      if AtFirstRow and (ActiveDataSet = DataSet) then
        DataSet.First;
    end;
  end;
  if FFitOnOpen then
    FitColumns;
end;

{ Mouse }

procedure TSortDBGrid.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Cell: TGridCoord;
begin
  FPressedTitle := -1;
  // A press on the line between two titles resizes a column. It must not sort, and neither must a double click there.
  if (Button = mbLeft) and (dgTitles in Options) and not (csDesigning in ComponentState) and not Sizing(X, Y) then
  begin
    Cell := MouseCoord(X, Y);
    if (Cell.X >= IndicatorOffset) and (Cell.Y >= 0) and (Cell.Y < FixedRows) then
      FPressedTitle := Cell.X;
  end;
  inherited MouseDown(Button, Shift, X, Y);
end;

procedure TSortDBGrid.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Cell: TGridCoord;
begin
  // NOTE: TCustomDBGrid also calls TitleClick after a column has been dragged. Only a press and release on the same title is a click.
  Cell := MouseCoord(X, Y);
  FTitleClicked := (Button = mbLeft) and (FPressedTitle >= 0) and (Cell.X = FPressedTitle) and (Cell.Y >= 0) and (Cell.Y < FixedRows);
  FClickShift := Shift;
  try
    inherited MouseUp(Button, Shift, X, Y);
  finally
    FTitleClicked := False;
    FPressedTitle := -1;
  end;
end;

procedure TSortDBGrid.ColumnMoved(FromIndex, ToIndex: Longint);
begin
  FTitleClicked := False; // the mouse button was released at the end of a drag
  inherited ColumnMoved(FromIndex, ToIndex);
end;

procedure TSortDBGrid.TitleClick(Column: TColumn);
begin
  if FTitleClicked and FSortEnabled and (dgTitleClick in Options) then
    SortByTitle(Column, FClickShift);
  inherited TitleClick(Column);
end;

{ Painting }

function TSortDBGrid.ArrowAreaWidth(WithNumber: Boolean): Integer;
begin
  Result := ScaleValue(12);
  if WithNumber then
    Inc(Result, ScaleValue(7));
end;

procedure TSortDBGrid.DrawCell(ACol, ARow: Longint; ARect: TRect; AState: TGridDrawState);
var
  Column: TColumn;
begin
  inherited DrawCell(ACol, ARow, ARect, AState);
  if not FSortIndicators or (FItems = nil) or not (dgTitles in Options) or (ARow >= FixedRows) or (ACol < IndicatorOffset) or
    (csLoading in ComponentState) or (ACol - IndicatorOffset >= Columns.Count) then
    Exit;
  Column := Columns[ACol - IndicatorOffset];
  if Column.Showing and (Column.Field <> nil) and (Column.Depth = ARow) then
    DrawSortArrow(Column, ACol, ARow, ARect, AState);
end;

procedure TSortDBGrid.DrawSortArrow(Column: TColumn; ACol, ARow: Integer; const ARect: TRect; AState: TGridDrawState);
var
  Index, I, SavedDC, HalfWidth, CenterX, CenterY, Top: Integer;
  Area, TitleRect: TRect;
  NumberText: string;
  ArrowColor: TColor;
begin
  if not IsSortCurrent then
    Exit;
  Index := -1;
  for I := 0 to High(FItems) do
    if SameText(FItems[I].FieldName, Column.Field.FieldName) then
      Index := I;
  if Index < 0 then
    Exit;

  // The arrow is at the end of the title that the caption does not start from.
  TitleRect := ARect;
  TitleRect.Inflate(-1, -1);
  Area := TitleRect;
  Area.Inflate(-1, -1);
  if Column.Title.Alignment = taRightJustify then
    Area.Right := Min(Area.Right, Area.Left + ArrowAreaWidth(Length(FItems) > 1))
  else
    Area.Left := Max(Area.Left, Area.Right - ArrowAreaWidth(Length(FItems) > 1));
  if Area.IsEmpty then
    Exit;

  if IsCustomStyleActive and (seFont in StyleElements) then
    ArrowColor := StyleServices(Self).GetStyleFontColor(sfGridItemFixedNormal)
  else
    ArrowColor := Column.Title.Font.Color;

  SavedDC := SaveDC(Canvas.Handle);
  try
    IntersectClipRect(Canvas.Handle, Area.Left, Area.Top, Area.Right, Area.Bottom);
    // Clear the end of a caption that reaches into the area.
    Canvas.Brush.Color := Column.Title.Color;
    DrawCellBackground(TitleRect, Column.Title.Color, AState, ACol - IndicatorOffset, ARow - FixedRows);

    HalfWidth := ScaleValue(4);
    CenterX := Area.Left + ScaleValue(6);
    CenterY := (Area.Top + Area.Bottom) div 2;
    Top := CenterY - HalfWidth div 2;
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := ArrowColor;
    Canvas.Pen.Style := psSolid;
    Canvas.Pen.Width := 1;
    Canvas.Pen.Color := ArrowColor;
    if FItems[Index].Descending then
      Canvas.Polygon([Point(CenterX - HalfWidth, Top), Point(CenterX + HalfWidth, Top), Point(CenterX, Top + HalfWidth)])
    else
      Canvas.Polygon([Point(CenterX - HalfWidth, Top + HalfWidth), Point(CenterX + HalfWidth, Top + HalfWidth), Point(CenterX, Top)]);

    if Length(FItems) > 1 then
    begin
      NumberText := IntToStr(Index + 1);
      Canvas.Font := Column.Title.Font;
      Canvas.Font.Color := ArrowColor;
      Canvas.Font.Height := MulDiv(Canvas.Font.Height, 3, 4);
      Canvas.Brush.Style := bsClear;
      Canvas.TextOut(Area.Left + ArrowAreaWidth(False), CenterY - Canvas.TextHeight(NumberText) div 2, NumberText);
    end;
  finally
    RestoreDC(Canvas.Handle, SavedDC);
    Canvas.Refresh; // the canvas must select its pen, brush and font again
  end;
end;

{ Fitting the columns }

procedure TSortDBGrid.SetFitMaxRows(Value: Integer);
begin
  FFitMaxRows := Max(Value, 1);
end;

procedure TSortDBGrid.FitColumns;
var
  Widths: TArray<Integer>;
  I, Total, Usable: Integer;
begin
  if (ActiveDataSet = nil) or (Columns.Count = 0) then
    Exit;
  HandleNeeded;
  if not HandleAllocated then
    Exit;

  MeasureColumns(Widths);
  if FFitStretch then
  begin
    Total := 0;
    for I := 0 to High(Widths) do
      Inc(Total, Widths[I]);
    Usable := UsableWidth;
    if Total < Usable then
      StretchWidths(Widths, Usable - Total);
  end;

  BeginLayout;
  try
    for I := 0 to High(Widths) do
      if Columns[I].Showing and (Columns[I].Field <> nil) then
        Columns[I].Width := Widths[I];
  finally
    EndLayout;
  end;
end;

procedure TSortDBGrid.MeasureColumns(var Widths: TArray<Integer>);
var
  Link: TMeasureLink;
  Column: TColumn;
  I, Row, SavedRow, Padding, TitlePadding: Integer;
begin
  SetLength(Widths, Columns.Count);
  Padding := ScaleValue(CellPadding);
  Link := nil;
  try
    if FFitMode in [sfmData, sfmBoth] then
    begin
      Link := TMeasureLink.Create;
      Link.BufferCount := FFitMaxRows;
      Link.DataSource := DataSource;
    end;
    for I := 0 to Columns.Count - 1 do
    begin
      Column := Columns[I];
      Widths[I] := 0;
      if not Column.Showing then
        Continue;
      if Column.Field = nil then
      begin
        Widths[I] := Column.Width;
        Continue;
      end;
      if (dgTitles in Options) and (FFitMode in [sfmTitles, sfmBoth]) then
      begin
        // Leave room for the arrow in every column that can be sorted, so that sorting does not hide a part of the caption.
        TitlePadding := Padding;
        if FSortIndicators and FSortEnabled and CanSortField(Column.Field) then
          Inc(TitlePadding, ArrowAreaWidth(FMultiColumnSort));
        Canvas.Font := Column.Title.Font;
        Widths[I] := Canvas.TextWidth(Column.Title.Caption) + TitlePadding;
      end;
      if Link <> nil then
      begin
        Canvas.Font := Column.Font;
        SavedRow := Link.ActiveRecord;
        try
          for Row := 0 to Link.RecordCount - 1 do
          begin
            Link.ActiveRecord := Row;
            Widths[I] := Max(Widths[I], Canvas.TextWidth(Column.Field.DisplayText) + Padding);
          end;
        finally
          Link.ActiveRecord := SavedRow;
        end;
      end;
      Widths[I] := Max(Widths[I], Padding);
    end;
  finally
    Link.Free;
  end;
end;

function TSortDBGrid.UsableWidth: Integer;
var
  I, LineWidth: Integer;
begin
  LineWidth := 0;
  if dgColLines in Options then
    LineWidth := GridLineWidth;
  Result := ClientWidth;
  // Keep room for the vertical scroll bar when it is not visible yet. ClientWidth does not include a visible one.
  if GetWindowLong(Handle, GWL_STYLE) and WS_VSCROLL = 0 then
    Dec(Result, GetSystemMetrics(SM_CXVSCROLL));
  if dgIndicator in Options then
    Dec(Result, ColWidths[0] + LineWidth);
  for I := 0 to Columns.Count - 1 do
    if Columns[I].Showing then
      Dec(Result, LineWidth);
end;

procedure TSortDBGrid.StretchWidths(var Widths: TArray<Integer>; ExtraWidth: Integer);
var
  Order: TArray<Integer>;
  I, J, Current, Level, Step: Integer;
begin
  // List the columns that may grow, narrowest first.
  Order := nil;
  for I := 0 to High(Widths) do
    if Columns[I].Showing and (Columns[I].Field <> nil) then
      Order := Order + [I];
  for I := 1 to High(Order) do
  begin
    Current := Order[I];
    J := I - 1;
    while (J >= 0) and (Widths[Order[J]] > Widths[Current]) do
    begin
      Order[J + 1] := Order[J];
      Dec(J);
    end;
    Order[J + 1] := Current;
  end;

  // Raise the narrowest columns together to the width of the next wider column, until the extra width is used up.
  Level := 1; // number of columns that have reached the same width
  while (ExtraWidth > 0) and (Level <= Length(Order)) do
  begin
    Step := ExtraWidth div Level;
    if Level < Length(Order) then
      Step := Min(Step, Widths[Order[Level]] - Widths[Order[0]]);
    for I := 0 to Level - 1 do
      Inc(Widths[Order[I]], Step);
    Dec(ExtraWidth, Step * Level);
    if ExtraWidth < Level then
    begin
      // Fewer pixels than columns are left.
      for I := 0 to ExtraWidth - 1 do
        Inc(Widths[Order[I]]);
      Exit;
    end;
    Inc(Level);
  end;
end;

end.
