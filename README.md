# TSortDBGrid

A `TDBGrid` for Delphi VCL that sorts when a column title is clicked and fits the column widths to their contents. It is one unit, [SortDBGrid.pas](source/SortDBGrid.pas), without dependencies on any database library.

| Click on a title | Result |
|---|---|
| Click | Sorts by the column, ascending. Click again for descending. |
| Shift+click | Adds the column to the sort, or reverses it when it is already part of the sort. |
| Ctrl+click | Removes the sort and restores the original order. |

The dataset sorts in memory, so the query is not run again. The current row, the selected rows and the sort itself are kept, also when the dataset is closed and opened again.

## Supported datasets

| Library | Cannot be sorted |
|---|---|
| FireDAC | Calculated and lookup fields; field names with `;` or `:` |
| Devart (UniDAC and others based on `TMemDataSet`) | - |
| `TClientDataSet` | Calculated, lookup and memo fields |
| dbGo (ADO), client-side cursor | Calculated, lookup and memo fields |

Blob fields cannot be sorted in any of them. For another dataset, handle `OnApplySort`:

```pascal
procedure TForm1.GridApplySort(Sender: TObject; const SortFieldNames: string; var Handled: Boolean);
begin
  // SortFieldNames is, for example, 'City;Name DESC', and is empty when the sort is removed.
  MyDataSet.SortedFields := SortFieldNames;
  Handled := True;
end;
```

## Properties, events and methods

| Name | Default | Purpose |
|---|---|---|
| `SortEnabled` | True | Title clicks sort. `dgTitleClick` must also be set in `Options`. |
| `MultiColumnSort` | True | Shift+click adds columns. |
| `SortCaseSensitive` | False | Text sort. ADO decides this itself. |
| `SortIndicators` | True | Arrows in the titles. |
| `SortFieldNames` | | The sort as text. Can be set at design time, or saved and restored by the application. |
| `FitOnOpen` | False | Fits the columns each time the dataset is opened. |
| `FitMode` | sfmBoth | Measures titles, data or both. |
| `FitMaxRows` | 100 | Number of rows to measure, around the current row. |
| `FitStretch` | True | Widens the narrowest columns until the grid is filled. |
| `BeforeSort`, `AfterSort`, `OnApplySort` | | Events. |
| `SortByField`, `ClearSort`, `FitColumns`, `CanSortField` | | Methods. |

NOTE: The grid removes its sort from the dataset when the dataset is closed, because a dataset cannot open a query that lacks a field it is sorted by. It cannot do this between `DisableControls` and `EnableControls`. Call `ClearSort` before you replace the query there.

## Installation

Developed and tested with Delphi 13, Win32 and Win64.

1. Open `packages\SortDBGrid.groupproj`.
2. Build `SortDBGridRT`, then right-click `SortDBGridDT` and choose Install. The component appears on the Data Controls page.
3. Add the `source` folder to the library path for each platform.

The project in `demo` needs no database.

## License

MIT, see [LICENSE](LICENSE).
