
Table 50051 "Account Transfers"
{
    DrillDownPageID = "Account Transfers List";
    LookupPageID = "Account Transfers List";

    fields
    {
        field(1; No; Code[10])
        {
            DataClassification = ToBeClassified;

            trigger OnValidate()
            begin
                if No <> xRec.No then begin
                    NoSetup.Get(0);
                    NoSeriesMgt.TestManual(No);
                    Remarks := '';
                end;
            end;
        }
        field(2; "Transaction Date"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(3; "Transaction Type"; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = "Transaction Charges".Code where(Type = const(Transfers));
        }
        field(4; Posted; Boolean)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(5; "No. Series"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(7; Remarks; Code[200])
        {
            DataClassification = ToBeClassified;
        }
        field(8; Status; Option)
        {
            DataClassification = ToBeClassified;
            Editable = true;
            OptionCaption = 'Open,Pending Approval,Approved,Rejected';
            OptionMembers = Open,"Pending Approval",Approved,Rejected;
        }
        field(9; "Created By"; Code[80])
        {
            DataClassification = ToBeClassified;
            Editable = false;
            TableRelation = "User Setup";
        }
        field(10; "Transaction Time"; Time)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(11; "Global Dimension 1 Code"; Code[20])
        {
            CaptionClass = '1,1,1';
            Caption = 'Global Dimension 1 Code';
            DataClassification = ToBeClassified;
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(1));

            trigger OnValidate()
            begin
                //ValidateShortcutDimCode(1,"Global Dimension 1 Code");
            end;
        }
        field(12; "Global Dimension 2 Code"; Code[20])
        {
            CaptionClass = '1,1,2';
            Caption = 'Global Dimension 2 Code';
            DataClassification = ToBeClassified;
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(2));

            trigger OnValidate()
            begin
                //ValidateShortcutDimCode(2,"Global Dimension 2 Code");
            end;
        }
        field(13; "Total Debits"; Decimal)
        {
            CalcFormula = sum("Source Account Transfer"."Source Amount" where("No." = field(No)));
            FieldClass = FlowField;
        }
        field(14; "Total Credits"; Decimal)
        {
            CalcFormula = sum("Destination Account Transfers"."Destination Amount" where("No." = field(No)));
            FieldClass = FlowField;
        }
        field(15; "Member No"; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = if ("Transfer Type" = const(Self)) Customer;

            trigger OnValidate()
            begin
                Validate("Transfer Type");
            end;
        }
        field(16; "Transfer Type"; Option)
        {
            DataClassification = ToBeClassified;
            OptionCaption = 'Self,Other';
            OptionMembers = Self,Other;

            trigger OnValidate()
            begin
                TransDestin.Reset;
                TransDestin.SetRange(TransDestin."No.", No);
                if TransDestin.Find('-') then
                    TransDestin.DeleteAll;

                TransSource.Reset;
                TransSource.SetRange(TransSource."No.", No);
                if TransSource.Find('-') then
                    TransSource.DeleteAll;
            end;
        }
        field(17; "Send SMS"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(18; "Responsibility Center"; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = "Responsibility Center";
        }

        field(50013; "Document Attached"; Boolean)
        {
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                if "Document Attached" then
                    "Document Attached By" := UserId;
            end;
        }
        field(50014; "Document Attached By"; Code[50])
        {
            DataClassification = ToBeClassified;
        }
        field(50015; "Portal Transfer"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50016; "Dimension Set ID"; Integer) { }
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
            NoSetup.TestField(NoSetup."Account Transfer Nos");
            NoSeriesMgt.InitSeries(NoSetup."Account Transfer Nos", xRec."No. Series", 0D, No, "No. Series");
        end;

        "Transaction Date" := Today;
        "Transaction Time" := Time;
        "Created By" := UserId;


        UserSetup.Reset;
        UserSetup.SetRange(UserSetup."User ID", UserId);
        if UserSetup.Find('-') then begin
            UserSetup.TestField(UserSetup."Global Dimension 1 Code");
            UserSetup.TestField(UserSetup."Global Dimension 2 Code");


            "Global Dimension 1 Code" := UserSetup."Global Dimension 1 Code";
            "Global Dimension 2 Code" := UserSetup."Global Dimension 2 Code";
        end;
    end;

    var
        NoSetup: Record "Sales & Receivables Setup";
        NoSeriesMgt: Codeunit NoSeriesManagement;
        UserSetup: Record "User Setup";
        SavingsREC: Record Vendor;
        TransSource: Record "Source Account Transfer";
        TransDestin: Record "Destination Account Transfers";
        Members: Record Members;
}

