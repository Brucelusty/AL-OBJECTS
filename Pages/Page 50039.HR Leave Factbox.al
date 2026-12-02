
Page 50039 "HR Leave Factbox"
{
    PageType = CardPart;
    SourceTable = Employee;

    layout
    {
        area(content)
        {
            label(Control1102755011)
            {
                ApplicationArea = Basic;
                CaptionClass = Text1;
                Style = StrongAccent;
                StyleExpr = true;
            }
            field(No; Rec."No.")
            {
                ApplicationArea = Basic;
            }
            field(FirstName; Rec."First Name")
            {
                ApplicationArea = Basic;
            }
            field(MiddleName; Rec."Middle Name")
            {
                ApplicationArea = Basic;
            }
            field(LastName; Rec."Last Name")
            {
                ApplicationArea = Basic;
            }
            field(JobTitle; Rec."Job Title")
            {
                ApplicationArea = Basic;
            }
            field(Status; Rec.Status)
            {
                ApplicationArea = Basic;
            }
            field(EMail; Rec."E-Mail")
            {
                ApplicationArea = Basic;
            }
            field(Text3; Text3)
            {
                ApplicationArea = Basic;
            }
            field(Text2; Text2)
            {
                ApplicationArea = Basic;
                Style = StrongAccent;
                StyleExpr = true;
            }
            field(ReimbursedLeaveDays; Rec."Reimbursed Leave Days")
            {
                ApplicationArea = Basic;
                Importance = Promoted;
            }
            field(AllocatedLeaveDays; Rec."Allocated Leave Days")
            {
                ApplicationArea = Basic;
                Importance = Promoted;
            }
            field(TotalLeaveDays; Rec."Total (Leave Days)")
            {
                ApplicationArea = Basic;
                Importance = Promoted;
            }
            field("Leave Earned"; LeaveEarned)
            {
                ApplicationArea = Basic;
            }
            field(TotalLeaveTaken; Rec."Total Leave Taken")
            {
                ApplicationArea = Basic;
                Editable = false;
                Importance = Promoted;
            }
            field(LeaveBalance; Rec."Leave Balance")
            {
                ApplicationArea = Basic;
                Enabled = false;
                Importance = Promoted;
            }
        }
    }

    actions
    {
    }

    trigger OnAfterGetRecord()
    begin
        Rec.CalcFields(CurrYearStart, CurrYearEnd);
        Rec.SetRange("Date Filter", Rec.CurrYearStart, Rec.CurrYearEnd);

        LeaveTypes.Reset;
        LeaveTypes.SetRange("Is Annual Leave", true);
        LeaveTypes.SetRange("Employee Category", Rec."Employee Category");
        if LeaveTypes.FindFirst then begin
            Rec.SetFilter("Leave Type Filter", LeaveTypes.Code);
            Rec.CalcFields("Reimbursed Leave Days", "Allocated Leave Days", "Total Leave Taken");

            if Rec."Total (Leave Days)" <> Rec."Reimbursed Leave Days" + Rec."Allocated Leave Days" then begin
                Rec."Total (Leave Days)" := Rec."Reimbursed Leave Days" + Rec."Allocated Leave Days";
            end;

            Month := 12;//Date2dmy(Today,2);
            LeaveEarned := ROUND(Rec."Allocated Leave Days" * Month / 12, 1, '<');
            LeaveEarned += Rec."Reimbursed Leave Days";

            if Rec."Leave Balance" <> LeaveEarned - Rec."Total Leave Taken" then begin
                if Rec."Total Leave Taken" < 0 then
                    Rec."Leave Balance" := LeaveEarned + Rec."Total Leave Taken"
                else
                    Rec."Leave Balance" := LeaveEarned - Rec."Total Leave Taken"
            end;

        end;
    end;

    var
        Text1: label 'Employee Details';
        Text2: label 'Employeee Leave Details';
        Text3: label '==============================';
        LeaveTypes: Record "HR Leave Types.";
        Month: Integer;
        LeaveEarned: Integer;
}

