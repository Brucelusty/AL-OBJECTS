table 50262 "Sacco Journal Header"
{
    Caption = 'Sacco Journal Header';
    DataClassification = ToBeClassified;
    LookupPageId = "Sacco Journals List";
    DrillDownPageId = "Sacco Journals List";

    fields
    {
        field(1; "Document No."; Code[20])
        {
            Caption = 'Document No.';
            DataClassification = ToBeClassified;
        }
        field(2; "Captured By"; Code[50])
        {
            Caption = 'Captured By';
            DataClassification = ToBeClassified;
        }
        field(3; "Posting Type"; Option)
        {
            Caption = 'Posting Type';
            OptionMembers = "Use Line Document No","User Header Document No.";

            trigger OnValidate()
            var
                SJournLine: Record "Sacco Journal Line";
            begin

                if "Posting Type" = "Posting Type"::"User Header Document No." then begin

                    SJournLine.Reset();
                    SJournLine.SetRange("Batch No.", "Document No.");
                    if SJournLine.FindFirst() then SJournLine."Document No." := "Document No.";

                end;

            end;
        }
        field(4; Posted; Boolean)
        {
            Caption = 'Posted';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(5; "Date Posted"; Date)
        {
            Caption = 'Date Posted';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(6; "No. Series"; Code[20])
        {
        }
        field(7; "Date"; Date)
        {
            Editable = false;
        }
        field(8; "Time"; Time)
        {
        }
        field(9; "Status"; Enum "Approval Status Enum")
        {
        }
        field(10; "Responsibility Center"; Code[20])
        {
            TableRelation = "Responsibility Center";
        }
        field(11; "Posting Date"; Date)
        {
        }
    }
    keys
    {
        key(PK; "Document No.")
        {
            Clustered = true;
        }
    }



    trigger OnInsert()

    begin
        if "Document No." = '' then begin
            NoSetup.Get;
            NoSetup.TestField(NoSetup."Sacco Journal Nos");
            NoSeriesMgt.InitSeries(NoSetup."Sacco Journal Nos", xRec."No. Series", 0D, "Document NO.", "No. Series");
        end;

        "Date" := Today;
        "Time" := Time;
        "Captured By" := UserId;

    end;


    procedure ImportJournalLinesFromExcel()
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
        Buffer: Record "Sacco Journal Line";
        UploadInStream: InStream;
        BlobOutStream: OutStream;
        BlobInStream: InStream;
    begin
        // ðŸ”¹ Upload file (Cloud-safe)
        if not UploadIntoStream(OpenExcelFile, FromFolder, ExcelFileFilter, FileName, UploadInStream) then
            exit;

        // ðŸ”¹ Move to TempBlob
        TempBlob.CreateOutStream(BlobOutStream);
        CopyStream(BlobOutStream, UploadInStream);

        // ðŸ”¹ Clear existing lines
        Buffer.Reset();
        Buffer.SetRange("Batch No.", "Document No.");
        if Buffer.FindFirst() then
            Buffer.DeleteAll();

        // ðŸ”¹ Read Excel from stream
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
                            Buffer.Init();
                            Evaluate(Buffer."Line No.", TempExcelBuffer."Cell Value as Text");
                        end;

                    2:
                        begin
                            Evaluate(Buffer."Posting Date", TempExcelBuffer."Cell Value as Text");
                            Buffer.Validate("Posting Date");
                        end;

                    3:
                        begin
                            Evaluate(Buffer."Document No.", TempExcelBuffer."Cell Value as Text");
                            Buffer.Validate("Document No.");
                        end;

                    4:
                        begin
                            Evaluate(Buffer."Account Type", TempExcelBuffer."Cell Value as Text");
                            Buffer.Validate("Account Type");
                        end;

                    5:
                        begin
                            Evaluate(Buffer."Account No.", TempExcelBuffer."Cell Value as Text");
                            Buffer.Validate("Account No.");
                        end;

                    6:
                        begin
                            Evaluate(Buffer.Description, TempExcelBuffer."Cell Value as Text");
                            Buffer.Validate(Description);
                        end;

                    7:
                        begin
                            Evaluate(Buffer."Debit Amount", TempExcelBuffer."Cell Value as Text");
                            Buffer.Validate("Debit Amount");
                        end;

                    8:
                        begin
                            Evaluate(Buffer."Credit Amount", TempExcelBuffer."Cell Value as Text");
                            Buffer.Validate("Credit Amount");
                        end;

                    9:
                        begin
                            Evaluate(Buffer."Transaction Type", TempExcelBuffer."Cell Value as Text");
                            Buffer.Validate("Transaction Type");
                        end;

                    10:
                        begin
                            Evaluate(Buffer."Loan No", TempExcelBuffer."Cell Value as Text");
                            Buffer.Validate("Loan No");
                        end;

                    11:
                        Evaluate(Buffer."External Document No.", TempExcelBuffer."Cell Value as Text");

                    12:
                        begin
                            Evaluate(Buffer."Shortcut Dimension 1 Code", TempExcelBuffer."Cell Value as Text");
                            Buffer.Validate("Shortcut Dimension 1 Code");
                        end;

                    13:
                        begin
                            Evaluate(Buffer."Shortcut Dimension 2 Code", TempExcelBuffer."Cell Value as Text");
                            Buffer.Validate("Shortcut Dimension 2 Code");
                            Buffer."Batch No." := "Document No.";
                        end;

                    14:
                        begin
                            Buffer."Batch No." := TempExcelBuffer."Cell Value as Text";
                            Buffer.Insert();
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

    var
        NoSetup: Record "Sales & Receivables Setup";
        NoSeriesMgt: Codeunit NoSeriesManagement;
        UserSetup: Record "User Setup";
}
