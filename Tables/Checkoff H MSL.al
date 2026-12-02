table 50361 "Checkoff Header-Distributed"
{

    fields
    {
        field(1; "No."; Code[50])
        {

            trigger OnValidate()
            begin

                IF "No." <> xRec."No." THEN BEGIN
                    NoSetup.GET();
                    NoSeriesMgt.TestManual(NoSetup."Checkoff No.");
                    "No. Series" := '';
                END;
            end;
        }
        field(2; "No. Series"; Code[50])
        {
        }
        field(3; Posted; Boolean)
        {
            Editable = false;
        }
        field(6; "Posted By"; Code[60])
        {
            Editable = false;
        }
        field(7; "Date Entered"; Date)
        {
        }
        field(9; "Entered By"; Text[60])
        {
        }
        field(10; Remarks; Text[150])
        {
        }
        field(11; "Member Class"; code[20])
        {
            TableRelation = "Member Class";
        }
        field(19; "Date Filter"; Date)
        {
            FieldClass = FlowFilter;
        }
        field(20; "Time Entered"; Time)
        {
        }
        field(21; "Posting date"; Date)
        {

            trigger OnValidate()
            begin
                Remarks := FnGetCheckOffDescription;
                Remarks := StrSubstNo(Remarks + '- ' + "Member Class");
            end;
        }
        field(22; "Account Type"; Option)
        {
            OptionCaption = 'G/L Account,Customer,Vendor,Bank Account,Fixed Asset';
            OptionMembers = "G/L Account",Customer,Vendor,"Bank Account","Fixed Asset";
        }
        field(23; "Account No"; Code[30])
        {
            TableRelation = IF ("Account Type" = CONST("G/L Account")) "G/L Account"
            ELSE
            IF ("Account Type" = CONST(Customer)) Customer
            ELSE
            IF ("Account Type" = CONST(Vendor)) Vendor
            ELSE
            IF ("Account Type" = CONST("Bank Account")) "Bank Account"
            ELSE
            IF ("Account Type" = CONST("Fixed Asset")) "Fixed Asset";

            trigger OnValidate()
            var
                "GL Account": Record "G/L Account";
                BANKACC: Record "Bank Account";
                CustDeb: Record Customer;
            begin
                IF "Account Type" = "Account Type"::Customer THEN BEGIN
                    CustDeb.RESET;
                    CustDeb.SETRANGE(CustDeb."No.", "Account No");
                    IF CustDeb.FIND('-') THEN BEGIN
                        "Employer Name" := CustDeb.Name;
                        "Account No" := CustDeb."No.";
                    END;
                END;

                IF "Account Type" = "Account Type"::"G/L Account" THEN BEGIN
                    "GL Account".RESET;
                    "GL Account".SETRANGE("GL Account"."No.", "Account No");
                    IF "GL Account".FIND('-') THEN BEGIN
                        "Account Name" := "GL Account".Name;
                    END;
                END;

                IF "Account Type" = "Account Type"::"Bank Account" THEN BEGIN
                    BANKACC.RESET;
                    BANKACC.SETRANGE(BANKACC."No.", "Account No");
                    IF BANKACC.FIND('-') THEN BEGIN
                        "Account Name" := BANKACC.Name;

                    END;
                END;
            end;
        }
        field(24; "Document No"; Code[50])
        {
        }
        field(25; Amount; Decimal)
        {

            trigger OnValidate()
            begin
                /*
              IF Amount<>"Scheduled Amount" THEN
              ERROR('The Amount must be equal to the Scheduled Amount');
                  */

            end;
        }
        field(27; "Total Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = Count("Checkoff Lines-Distributed" WHERE("Checkoff No" = FIELD("No.")));

        }
        field(28; "Account Name"; Code[50])
        {
        }
        field(29; "Employer Code"; Code[30])
        {
            TableRelation = Customer."No.";
        }
        field(30; "Un Allocated amount-surplus"; Decimal)
        {
        }
        field(31; "Employer Name"; Text[100])
        {
        }
        field(32; "Loan CutOff Date"; Date)
        {
        }
        field(33; test; Code[30])
        {
        }
        field(34; "Employer No.(Old)"; Code[50])
        {
            TableRelation = IF ("Account Type" = CONST(Customer)) Customer."Our Account No.";
        }
        field(35; "Total Scheduled"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = Sum("Checkoff Lines-Distributed".TOTAL_DISTRIBUTED WHERE("Checkoff No" = FIELD("No.")));

        }
        field(36; "Total Journal Amount"; Decimal)
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = Sum("Gen. Journal Line"."Credit Amount"
                      WHERE("Journal Template Name" = CONST('GENERAL'),
                            "Journal Batch Name" = CONST('CHECKOFF'),
                            "Document No." = FIELD("Document No")));
        }
    }

    keys
    {
        key(Key1; "No.")
        {
        }
    }

    fieldgroups
    {
    }

    trigger OnDelete()
    begin
        IF Posted = TRUE THEN
            ERROR('You cannot delete a Posted Check Off');
    end;

    trigger OnInsert()
    begin

        IF "No." = '' THEN BEGIN
            NoSetup.GET();
            NoSetup.TESTFIELD(NoSetup."Checkoff No.");
            NoSeriesMgt.InitSeries(NoSetup."Checkoff No.", xRec."No. Series", 0D, "No.", "No. Series");
        END;

        "Date Entered" := TODAY;
        "Posting date" := TODAY;
        "Time Entered" := TIME;
        "Entered By" := UPPERCASE(USERID);
        FnGetCheckOffDescription();
    end;

    trigger OnModify()
    begin

        IF Posted = TRUE THEN
            ERROR('You cannot modify a Posted Check Off');
    end;

    trigger OnRename()
    begin
        IF Posted = TRUE THEN
            ERROR('You cannot rename a Posted Check Off');
    end;

    var

        cust: Record Customer;

        NoSetup: Record "Sales & Receivables Setup";
        NoSeriesMgt: Codeunit NoSeriesManagement;
        UserSetup: Record "User Setup";

    local procedure FnGetCheckOffDescription() rtVal: Text
    begin
        CASE DATE2DMY("Posting date", 2) OF
            1:
                rtVal := 'JANUARY';
            2:
                rtVal := 'FEBRUARY';
            3:
                rtVal := 'MARCH';
            4:
                rtVal := 'APRIL';
            5:
                rtVal := 'MAY';
            6:
                rtVal := 'JUNE';
            7:
                rtVal := 'JULY';
            8:
                rtVal := 'AUGUST';
            9:
                rtVal := 'SEPTEMBER';
            10:
                rtVal := 'OCTOBER';
            11:
                rtVal := 'NOVEMBER';
            12:
                rtVal := 'DECEMBER';

        END;
        EXIT('CHECKOFF ' + rtVal);
    end;
}

