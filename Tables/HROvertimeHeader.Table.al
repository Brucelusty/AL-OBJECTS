Table 50580 "HR Overtime Header"
{
    DrillDownPageID = "HR Overtime List";
    LookupPageID = "HR Overtime List";

    fields
    {
        field(1; "Staff No."; Code[10])
        {
            Editable = true;
            TableRelation = Employee."No.";

            trigger OnValidate()
            var
                StaffPayrollDtls: Record "Staff Payroll Details";
            begin
                if "Staff No." <> xRec."Staff No." then begin
                    HREmp.Reset;
                    if HREmp.Get("Staff No.") then begin
                        "Staff Name" := HREmp.FullName;
                        "Global Dimension 1 Code" := HREmp."Global Dimension 1 Code";
                        "Global Dimension 2 Code" := HREmp."Global Dimension 2 Code";
                    end else begin
                        "Staff Name" := '';
                        "Global Dimension 1 Code" := '';
                        "Global Dimension 2 Code" := '';
                    end;
                    if StaffPayrollDtls.Get("Staff No.") then
                        "Basic Pay" := StaffPayrollDtls."Basic Pay";
                end;
            end;
        }
        field(2; "Staff Name"; Text[50])
        {
            Editable = false;
        }
        field(3; "Convert To?"; Option)
        {
            OptionCaption = ' ,Convert to Pay,Convert to Leave';
            OptionMembers = " ","Convert to Pay","Convert to Leave";
            Editable = false;
        }
        field(4; "Posted to Payroll"; Boolean)
        {
            Editable = false;
        }
        field(5; "Application Code"; Code[10])
        {
            Editable = false;
        }
        field(6; Status; Enum "Approval Status Enum")
        {

        }
        field(7; "No. series"; Code[10])
        {
        }
        field(8; "Weekend Hours 2"; Decimal)
        {
        }
        field(9; "Application Date"; Date)
        {
            Editable = false;
        }
        field(10; "Responsibility Center"; Code[10])
        {
            TableRelation = "Responsibility Center";
        }
        field(11; "Global Dimension 1 Code"; Code[10])
        {
            CaptionClass = '1,1,1';
            Editable = false;
        }
        field(12; "Global Dimension 2 Code"; Code[10])
        {
            CaptionClass = '1,1,2';
            Editable = false;
        }
        field(13; "WeekDay Hours"; Decimal)
        {
            CalcFormula = sum("HR Overtime Lines"."Overtime Hours" where("Application Code" = field("Application Code"),
                                                                          "Overtime Type" = filter(WeekDay)));
            Editable = false;
            FieldClass = FlowField;
        }
        field(14; "Total Overtime Hours"; Decimal)
        {
            CalcFormula = sum("HR Overtime Lines"."Overtime Hours" where("Application Code" = field("Application Code"),
            "Overtime Type" = filter(<> " ")));
            Editable = false;
            FieldClass = FlowField;
        }
        field(15; Converted; Boolean)
        {
            Editable = false;
        }
        field(16; "Date Posted"; Date)
        {
        }
        field(17; "Time Posted"; Time)
        {
        }
        field(18; "Posted By"; Code[10])
        {
        }
        field(19; "Sunday/Holiday Hours"; Decimal)
        {
            CalcFormula = sum("HR Overtime Lines"."Overtime Hours" where("Application Code" = field("Application Code"),
                                                                          "Overtime Type" = const("Sunday/Holiday")));
            Editable = false;
            FieldClass = FlowField;
        }
        field(20; "Extra Hours"; Decimal)
        {
            CalcFormula = sum("HR Overtime Lines"."Overtime Hours" where("Application Code" = field("Application Code"),
                                                                          "Overtime Type" = const(" ")));
            Editable = false;
            FieldClass = FlowField;
        }
        field(21; "Basic Pay"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(22; "OverTime Amount"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(23; "Created By"; Code[50])
        {
            DataClassification = ToBeClassified;
            TableRelation = "User Setup";
        }
        field(24; "Approver ID"; Text[150])
        {
            DataClassification = ToBeClassified;
        }
        field(25; "Start Date"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(26; "End Date"; Date)
        {
            DataClassification = ToBeClassified;
            trigger OnValidate()

            begin
                // InsertLines();
            end;
        }

    }

    keys
    {
        key(Key1; "Application Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }

    trigger OnInsert()
    var
        HROvertime: Record "HR Overtime Header";
    begin

        UserSetup.Get(UserId);
        if not UserSetup."Is HR" then begin
            HROvertime.Reset();
            HROvertime.SetRange("Created By", UserId);
            HROvertime.SetRange(Status, HROvertime.Status::Open);
            if HROvertime.FindFirst() then
                Error('Please Utilize overtime %1 before reopening another!', HROvertime."Application Code");
        end;

        if "Application Code" = '' then begin
            HRSetup.Get();
            HRSetup.TestField(HRSetup."Overtime Req Nos.");
            NoSeriesMgt.InitSeries(HRSetup."Overtime Req Nos.", xRec."No. series", 0D, "Application Code", "No. series");
        end;
        "Application Date" := Today;
        "Convert To?" := "Convert To?"::"Convert to Pay";
        "Created By" := UserId;
        "Responsibility Center" := UserSetup."Responsibility Center";

        HREmp.RESET;
        HREmp.SETRANGE(HREmp."User ID", USERID);
        IF HREmp.FIND('-') THEN BEGIN
            Validate("Staff No.", HREmp."No.");
        END;

        if UserSetup.Get(UserId) then
            "Responsibility Center" := UserSetup."Responsibility Center";

    end;

    local procedure InsertLines()
    var
        SystemCalendar: Record Date;
        HROvertimeLines: Record "HR Overtime Lines";
    begin
        HROvertimeLines.RESET;
        HROvertimeLines.SetRange("Application Code", "Application Code");
        if HROvertimeLines.Find() then HROvertimeLines.DELETEALL;

        SystemCalendar.RESET;
        SystemCalendar.SETRANGE("Period Type", SystemCalendar."Period Type"::Date);
        SystemCalendar.SETRANGE("Period Start", "Start Date", "End Date");
        IF NOT SystemCalendar.FINDFIRST THEN ERROR('Invalid Date format');
        REPEAT
            HROvertimeLines.INIT;
            HROvertimeLines."Line No." := 0;
            HROvertimeLines."Staff No." := "Staff No.";
            // HROvertimeLines.Day := SystemCalendar."Period Name";
            HROvertimeLines.Date := SystemCalendar."Period Start";
            HROvertimeLines.Validate(HROvertimeLines.Date);
            HROvertimeLines."Application Code" := Rec."Application Code";

            HROvertimeLines.INSERT;
        UNTIL SystemCalendar.NEXT = 0;
    end;


    var
        HREmp: Record Employee;
        HRSetup: Record "HR Setup.";
        NoSeriesMgt: Codeunit NoSeriesManagement;
        OT: Record "HR Overtime Header";
        UserSetup: Record "User Setup";
        HrLeavePeriods: Record "HR Leave Periods.";
        LeaveGjline: Record "HR Leave Journal Line.";
        "LineNo.": Integer;
        "Days Applied": Decimal;
        "Hours Earned": Decimal;
        "Amount Earned": Decimal;


    procedure "Convert Overtime"()
    begin
    end;

    procedure "Convert To Payroll"()
    begin
    end;

    procedure CalculateOverTime() OverTimeAmountEarned: Decimal;
    var
        HROvertimeLines: Record "HR Overtime Lines";
        FactorToUse: Decimal;
        HROvertimeRates: Record "HR Overtime Rates";
        LineAmt: Decimal;
    begin
        HRSetup.Get();

        HROvertimeRates.Reset();
        HROvertimeRates.SetRange("Conversion Type", Rec."Convert To?");
        HROvertimeRates.FindFirst();

        OverTimeAmountEarned := 0;
        HROvertimeLines.Reset();
        HROvertimeLines.SetRange("Application Code", Rec."Application Code");
        HROvertimeLines.SetFilter("Overtime Type", '<>%1', HROvertimeLines."Overtime Type"::" ");
        if HROvertimeLines.FindSet() then begin
            repeat
                FactorToUse := HROvertimeRates."WeekDay Hours Rate";
                if HROvertimeLines."Overtime Type" = HROvertimeLines."Overtime Type"::"Sunday/Holiday" then
                    FactorToUse := HROvertimeRates."Holiday/Sunday Hours Rate";
                LineAmt := HROvertimeLines."Overtime Hours" * ("Basic Pay" / 173) * FactorToUse;
                OverTimeAmountEarned += LineAmt;
                HROvertimeLines."OverTime Amount" := LineAmt;
                HROvertimeLines.Modify();
            until HROvertimeLines.Next() = 0;
        end;
    end;

    procedure HasValidLines()
    var
        HROvertimeLines: Record "HR Overtime Lines";
    begin
        HROvertimeLines.Reset();
        HROvertimeLines.SetRange("Application Code", Rec."Application Code");
        HROvertimeLines.SetFilter("Overtime Hours", '>0');
        HROvertimeLines.FindFirst();

        repeat
            HROvertimeLines.TestField("Overtime Type");
            HROvertimeLines.TestField("Start Time");
            HROvertimeLines.TestField("End Time");
            HROvertimeLines.TestField("Work Done");
        until HROvertimeLines.Next() = 0;
    end;
}

