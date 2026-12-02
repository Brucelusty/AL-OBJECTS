table 50447 UPG_STO
{
    Caption = 'UPG_STO';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "No."; Code[200])
        {
            Caption = 'No.';
            DataClassification = ToBeClassified;
        }
        field(2; "Source Account No."; Code[200])
        {
            Caption = 'Source Account No.';
            DataClassification = ToBeClassified;
        }
        field(3; "Standing Order Type"; Text[30])
        {
            Caption = 'Standing Order Type';
            DataClassification = ToBeClassified;
        }
        field(4; "Destination Account No."; Code[200])
        {
            Caption = 'Destination Account No.';
            DataClassification = ToBeClassified;
        }
        field(5; "Effective/Start Date"; Date)
        {
            Caption = 'Effective/Start Date';
            DataClassification = ToBeClassified;
        }
        field(6; "End Date"; Date)
        {
            Caption = 'End Date';
            DataClassification = ToBeClassified;
        }
        field(7; "Duration"; Text[200])
        {
            Caption = 'Duration';
            DataClassification = ToBeClassified;
        }
        field(8; Frequency; Text[200])
        {
            Caption = 'Frequency';
            DataClassification = ToBeClassified;
        }
        field(9; Status; Text[200])
        {
            Caption = 'Status';
            DataClassification = ToBeClassified;
        }
        field(10; Description; Text[200])
        {
            Caption = 'Description';
            DataClassification = ToBeClassified;
        }
        field(11; Amount; Decimal)
        {
            Caption = 'Amount';
            DataClassification = ToBeClassified;
        }
        field(12; "Bank Code"; Code[200])
        {
            Caption = 'Bank Code';
            DataClassification = ToBeClassified;
        }
        field(13; "None Salary"; Boolean)
        {
            Caption = 'None Salary';
            DataClassification = ToBeClassified;
        }
        field(14; "Responsibility Center"; Code[200])
        {
            Caption = 'Responsibility Center';
            DataClassification = ToBeClassified;
        }
        field(15; "Bank Name"; Code[200])
        {
            Caption = 'Bank Name';
            DataClassification = ToBeClassified;
        }
        field(16; "Bank Branch"; Code[200])
        {
            Caption = 'Bank Branch';
            DataClassification = ToBeClassified;
        }
        field(17; "Destination Account"; Code[200])
        {
            Caption = 'Destination Account';
            DataClassification = ToBeClassified;
        }
        field(18; Priority; Integer)
        {
            Caption = 'Priority';
            DataClassification = ToBeClassified;
        }
    }
    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }


    procedure ImportBankStatementLinesFromExcel()
    var
        TempExcelBuffer: Record "Excel Buffer" temporary;
        TempBlob: Codeunit "Temp Blob";
        FileName: Text;
        SheetName: Text;
        OpenExcelFile: Label 'Open Excel File';
        ExcelFileFilter: Label 'Excel Files (*.xls*)|*.xls*|All Files (*.*)|*.*';
        ReadingFile: Label 'Reading File';
        NoOfLines: Label 'No. of Lines';
        CurrentLine: Label 'Current Line No.';
        Window: Dialog;
        WindowLastUpdated: DateTime;
        Counter: Integer;
        Total: Integer;
        FromFolder: Text;
        STO: Record UPG_STO;
        UploadInStream: InStream;
        BlobOutStream: OutStream;
        BlobInStream: InStream;
    begin
        if not UploadIntoStream(OpenExcelFile, FromFolder, ExcelFileFilter, FileName, UploadInStream) then
            exit;

        TempBlob.CreateOutStream(BlobOutStream);
        CopyStream(BlobOutStream, UploadInStream);

        TempBlob.CreateInStream(BlobInStream);
        SheetName := TempExcelBuffer.SelectSheetsNameStream(BlobInStream);

        TempBlob.CreateInStream(BlobInStream);
        TempExcelBuffer.OpenBookStream(BlobInStream, SheetName);
        TempExcelBuffer.ReadSheet();
        TempExcelBuffer.SetFilter("Row No.", '>%1', 1);

        Total := TempExcelBuffer.Count();
        Counter := 0;

        Window.Open(
            ReadingFile + ' @1@@@@@@@@@@@@@@@@@@@@@@@@\' +
            CurrentLine + ' #2#######\' +
            NoOfLines + ' #3#######');

        Window.Update(3, Total);
        WindowLastUpdated := CurrentDateTime();

        if TempExcelBuffer.Find('-') then
            repeat
                Counter += 1;

                case TempExcelBuffer."Column No." of
                    1:
                        begin
                            STO.Init();
                            Evaluate(STO."No.", TempExcelBuffer."Cell Value as Text");
                        end;
                    2:
                        Evaluate(STO."Source Account No.", TempExcelBuffer."Cell Value as Text");
                    3:
                        Evaluate(STO."Standing Order Type", TempExcelBuffer."Cell Value as Text");
                    4:
                        Evaluate(STO."Destination Account No.", TempExcelBuffer."Cell Value as Text");
                    5:
                        Evaluate(STO."Effective/Start Date", TempExcelBuffer."Cell Value as Text");
                    6:
                        Evaluate(STO."End Date", TempExcelBuffer."Cell Value as Text");
                    7:
                        Evaluate(STO.Duration, TempExcelBuffer."Cell Value as Text");
                    8:
                        Evaluate(STO.Frequency, TempExcelBuffer."Cell Value as Text");
                    9:
                        Evaluate(STO.Status, TempExcelBuffer."Cell Value as Text");
                    10:
                        Evaluate(STO.Description, TempExcelBuffer."Cell Value as Text");
                    11:
                        Evaluate(STO.Amount, TempExcelBuffer."Cell Value as Text");
                    12:
                        Evaluate(STO."Bank Code", TempExcelBuffer."Cell Value as Text");
                    13:
                        Evaluate(STO."None Salary", TempExcelBuffer."Cell Value as Text");
                    14:
                        Evaluate(STO."Responsibility Center", TempExcelBuffer."Cell Value as Text");
                    15:
                        Evaluate(STO."Bank Name", TempExcelBuffer."Cell Value as Text");
                    16:
                        Evaluate(STO."Bank Branch", TempExcelBuffer."Cell Value as Text");
                    17:
                        Evaluate(STO."Destination Account No.", TempExcelBuffer."Cell Value as Text");
                    18:
                        begin
                            Evaluate(STO.Priority, TempExcelBuffer."Cell Value as Text");
                            STO.Insert();
                        end;
                end;

                if CurrentDateTime() - WindowLastUpdated > 100 then begin
                    Window.Update(1, Round(Counter / Total * 10000, 1));
                    Window.Update(2, Counter);
                    WindowLastUpdated := CurrentDateTime();
                end;
            until TempExcelBuffer.Next() = 0;

        Window.Close();
    end;
}
