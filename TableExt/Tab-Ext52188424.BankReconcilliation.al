tableextension 50014 "Bank Reconcilliation " extends "Bank Acc. Reconciliation"
{

    fields
    {


        field(50101; "Notes Line 1"; Text[2000])
        {
        }
        field(50102; "Notes Line 2"; Text[2000])
        {
        }
        field(50103; "Notes Line 3"; Text[2000])
        {
        }
        field(50104; "Notes Line 4"; Text[2000])
        {
        }
        field(50105; "Notes Line 5"; Text[2000])
        {
        }
        field(50106; "Notes Line 6"; Text[2000])
        {
        }
        field(50107; "Type"; Option)
        {
            OptionMembers = Auto,Manual;
        }

        field(50108; "Entry No."; Integer)
        {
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
        LineNo: Integer;
        BankAccReconciliationLine: Record "Bank Acc. Reconciliation Line";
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

        LineNo := 0;
        BankAccReconciliationLine.Reset();
        BankAccReconciliationLine.SetRange("Bank Account No.", "Bank Account No.");
        BankAccReconciliationLine.SetRange("Statement No.", "Statement No.");
        if BankAccReconciliationLine.FindLast() then
            LineNo := BankAccReconciliationLine."Statement Line No.";

        if TempExcelBuffer.Find('-') then
            repeat
                Counter += 1;

                case TempExcelBuffer."Column No." of
                    1:
                        begin
                            LineNo += 1;
                            BankAccReconciliationLine.Init();
                            BankAccReconciliationLine."Statement Type" := "Statement Type";
                            BankAccReconciliationLine."Bank Account No." := "Bank Account No.";
                            BankAccReconciliationLine."Statement No." := "Statement No.";
                            BankAccReconciliationLine."Statement Line No." := LineNo;
                            Evaluate(BankAccReconciliationLine."Transaction Date", TempExcelBuffer."Cell Value as Text");
                        end;
                    2:
                        Evaluate(BankAccReconciliationLine."Document No.", TempExcelBuffer."Cell Value as Text");
                    3:
                        Evaluate(BankAccReconciliationLine.Description, CopyStr(TempExcelBuffer."Cell Value as Text", 1, 100));
                    4:
                        begin
                            Evaluate(BankAccReconciliationLine."Statement Amount", TempExcelBuffer."Cell Value as Text");
                            BankAccReconciliationLine.Validate("Statement Amount");
                            BankAccReconciliationLine.Insert();
                        end;
                end;

                if CurrentDateTime() - WindowLastUpdated > 1000 then begin
                    Window.Update(1, Round(Counter / Total * 10000, 1));
                    Window.Update(2, Counter);
                    WindowLastUpdated := CurrentDateTime();
                end;
            until TempExcelBuffer.Next() = 0;

        Window.Close();
    end;

}



