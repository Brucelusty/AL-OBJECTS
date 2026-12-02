Table 50429 "Bulk SMS Header"
{

    fields
    {
        field(1; No; Code[20])
        {
            NotBlank = false;
        }
        field(2; "Date Entered"; Date)
        {
        }
        field(3; "Time Entered"; Time)
        {
        }
        field(4; "Entered By"; Code[40])
        {
        }
        field(5; "SMS Type"; Option)
        {
            OptionCaption = 'Everyone,Branch,Product,Branch & Product';
            OptionMembers = Everyone,Branch,Product,"Branch & Product";
        }
        field(6; "SMS Status"; Option)
        {
            OptionMembers = Pending,Sent,Cancelled;
        }
        field(7; "Status Date"; Date)
        {
        }
        field(8; "Status Time"; Time)
        {
        }
        field(9; "Status By"; Code[40])
        {
        }
        field(10; Message_; Text[2000])
        {
        }
        field(11; "No. Series"; Code[10])
        {
            Caption = 'No. Series';
            Editable = false;
            TableRelation = "No. Series";
        }
        field(12; "Message to Use"; Option)
        {
            OptionCaption = ' ,Header Message,Line Message';
            OptionMembers = " ","Header Message","Line Message";
        }
        field(13; Status; Option)
        {
            OptionCaption = 'Open,Pending,Approved,Rejected';
            OptionMembers = Open,Pending,Approved,Rejected;
        }
        field(14; "Approval Status"; Option)
        {
            OptionCaption = 'Open,Pending,Approved,Rejected';
            OptionMembers = Open,Pending,Approved,Rejected;
        }
        field(5700; "Responsibility Center"; Code[10])
        {
            Caption = 'Responsibility Center';
        }
        field(5701; "Global Dimension 2 Code"; Code[20])
        {
            CaptionClass = '1,1,2';
            Caption = 'Branch Code';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(2));

            trigger OnValidate()
            begin
                //ValidateShortcutDimCode(2,"Last Date Modified");
            end;
        }
        field(5702; Product; Code[20])
        {
            TableRelation = "Product Setup" where("Product Class" = const(Savings));
        }
        field(5703; "Charge SMS Fee"; Boolean)
        {
        }
        field(5704; "Active Members Only"; Boolean)
        {
        }
        field(5705; "Product Balance Filter"; Text[30])
        {
            DataClassification = ToBeClassified;
        }

        field(50117; "Member Category"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = Member,"Staff Members","Board Members",Delegates,"Non-Member"," ";
        }


        field(50118; "Entries"; Integer)
        {
            CalcFormula = count("Bulk SMS Lines" where("No" = field("No")));
            FieldClass = FlowField;
        }
    }

    keys
    {
        key(Key1; No)
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }

    trigger OnInsert()
    begin


        if No = '' then begin
            NoSetup.Get;
            NoSetup.TestField(NoSetup."BULK SMS Nos");
            NoSeriesMgt.InitSeries(NoSetup."BULK SMS Nos", xRec."No. Series", 0D, No, "No. Series");
        end;

        "Date Entered" := Today;
        "Time Entered" := Time;
        "Entered By" := UserId;
        "Member Category" := "Member Category"::" ";
    end;

    var
        NoSetup: Record "Sales & Receivables Setup";
        NoSeriesMgt: Codeunit NoSeriesManagement;

    procedure ImportTelephoneFromExcel()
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
        BulkSMSLines: Record "Bulk SMS Lines";
        Buffer: Record "Bulk SMS Lines";
        FromFolder: Text;
        UploadInStream: InStream;
        BlobOutStream: OutStream;
        BlobInStream: InStream;
    begin
        if not UploadIntoStream(OpenExcelFile, FromFolder, ExcelFileFilter, FileName, UploadInStream) then
            exit;

        TempBlob.CreateOutStream(BlobOutStream);
        CopyStream(BlobOutStream, UploadInStream);

        Buffer.Reset();
        Buffer.SetRange("No", Rec."No");
        if Buffer.FindFirst() then
            Buffer.DeleteAll();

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

                BulkSMSLines.Init();
                BulkSMSLines."No" := Rec."No";

                case TempExcelBuffer."Column No." of
                    1:
                        begin
                            Evaluate(BulkSMSLines."Phone No.", TempExcelBuffer."Cell Value as Text");
                            BulkSMSLines.Insert();
                        end;
                    2:
                        begin
                            Evaluate(BulkSMSLines."Sms Message", TempExcelBuffer."Cell Value as Text");
                            BulkSMSLines.Modify();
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

