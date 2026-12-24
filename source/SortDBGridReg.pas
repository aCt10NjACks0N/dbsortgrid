{ Registers TSortDBGrid in the Data Controls page of the tool palette. Only the design-time package uses this unit. }
unit SortDBGridReg;

interface

procedure Register;

implementation

{$R SortDBGridReg.dcr}

uses
  System.Classes, SortDBGrid;

procedure Register;
begin
  RegisterComponents('Data Controls', [TSortDBGrid]);
end;

end.
