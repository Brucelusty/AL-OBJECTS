
Table 50242 "Monthly Advice Header"
{

    fields
    {
        field(1; "No."; Code[20])
        {
            DataClassification = ToBeClassified;
            Editable = false;

            trigger OnValidate()
            begin
                if "No." <> xRec."No." then begin
                    NoSetup.Get();
                    NoSeriesMgt.TestManual(NoSetup."Advice Nos");
                    "No. Series" := '';
                end;
            end;
        }
        field(2; "No. Series"; Code[10])
        {
            DataClassification = ToBeClassified;
        }
        field(3; "Date Entered"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(4; "Time Entered"; Time)
        {
            DataClassification = ToBeClassified;
        }
        field(5; "Entered By"; Code[50])
        {
            DataClassification = ToBeClassified;
        }
        field(6; "Start Date"; Date)
        {
            DataClassification = ToBeClassified;

            trigger OnValidate()
            var
                Text000: Label '<Month Text>';
            begin
                Description := FORMAT("Start Date", 0, Text000) + ' ' + 'CHECKOFF ADVICE';
                Description := Description.ToUpper();
            end;
        }
        field(7; "End Date"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(8; "Repay Mode"; Enum "Repay Mode Enum")
        {
            DataClassification = ToBeClassified;
            ValuesAllowed = " ", Salary, "Check Off", "Dividends", "Pension", Allowance, Property, "Personal Funds", "Direct Debits", "M-Pesa", "Bank STO";
        }
        field(13; "Employer Code"; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = Customer where("Account Type" = const(Employer));

            trigger OnValidate()
            begin
                if Customer.Get("Employer Code") then begin
                    "Employer Name" := Customer.Name;
                    if Customer."Advice Method" = Customer."Advice Method"::" " then
                        Error('Advice Type Not Specified for this Employer');
                end else
                    "Employer Name" := '';
            end;
        }
        field(14; "Employer Name"; Text[50])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(15; "Total Count"; Integer)
        {
            Editable = false;
            CalcFormula = count("Monthly Checkoff Lines" where("Checkoff Header" = field("No.")));
            FieldClass = FlowField;
        }
        field(16; Description; Text[50])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(17; Posted; Boolean)
        {
            DataClassification = ToBeClassified;
            editable = false;
        }
        field(18; Status; Option)
        {
            DataClassification = ToBeClassified;
            OptionCaption = 'Open,Pending,Approved,Rejected';
            OptionMembers = Open,Pending,Approved,Rejected;
        }
        field(21; "CHK Buffer Amount"; Decimal)
        {
            Editable = false;
            CalcFormula = sum("Monthly Checkoff Buffer".Amount where("Checkoff No" = field("No.")));
            DecimalPlaces = 2 : 2;
            FieldClass = FlowField;
        }
        field(22; "Member Class"; code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = "Member Class";
        }

        field(25; "Advice Type"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = " ","Loan Adjustments/Stoppage","New Loans","Savings Adjustments","New Savings","Loan Balance Adjustments","Savings Balance Adjustments","Full Advice","External Members","Full External Members";
            OptionCaption = ' ,Loan Adjustments/Stoppage,New Loans,Savings Adjustments,New Savings,Loan Balance Adjustments,Savings Balance Adjustments,Full Advice,Recent External Members,Full External Members';
        }
        field(26; "Loan Source"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = " ",FOSA,BOSA,MICRO;
        }


        field(27; "PRD Code"; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = Customer where("Account Type" = const(Employer));

            trigger OnValidate()
            begin

            end;
        }


        field(28; "Employer Email"; Text[200])
        {
            DataClassification = ToBeClassified;

            trigger OnValidate()
            begin

            end;
        }

        field(29; "Variance Advice"; Boolean)
        {
        }

    }

    keys
    {
        key(Key1; "No.")
        {
            Clustered = true;
        }
    }




    fieldgroups
    {
        fieldgroup(DropDown; "No.", "End Date", "Employer Code", "Employer Name")
        {
        }
    }


    trigger OnInsert()
    begin
        if "No." = '' then begin
            NoSetup.Get();
            NoSetup.TestField(NoSetup."Advice Nos");
            NoSeriesMgt.InitSeries(NoSetup."Advice Nos", xRec."No. Series", 0D, "No.", "No. Series");
        end;

        "Date Entered" := Today;
        "Time Entered" := Time;
        "Entered By" := UserId;
        "Loan Source" := "Loan Source"::BOSA;
        "Advice Type" := "Advice Type"::"Full Advice";
    end;

    var
        NoSetup: Record "Sales & Receivables Setup";
        NoSeriesMgt: Codeunit NoSeriesManagement;
        Customer: Record Customer;
        UserSetup: Record "User Setup";
}

