
Page 50021 "Payroll Posting Group."
{
    ApplicationArea = Basic;
    PageType = List;
    SourceTable = "Payroll Posting Group";
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Code"; Rec.Code)
                {
                    ApplicationArea = Basic;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = Basic;
                }
                field(SalaryAccount; Rec."Salary Account")
                {
                    ApplicationArea = Basic;
                }
                field(IncomeTaxAccount; Rec."Income Tax Account")
                {
                    ApplicationArea = Basic;
                }
                field(NITAExpenseAccount; Rec."NITA Expense Account")
                {
                    ApplicationArea = Basic;
                }
                field(NITAPayableAccount; Rec."NITA Payable Account")
                {
                    ApplicationArea = Basic;
                }
            }
        }
    }

    actions
    {
    }

    trigger OnInit()
    begin
        RestrictAccess
    end;


    procedure RestrictAccess()
    var
        SaccoPermissions: Record "User Setup";
    begin
        SaccoPermissions.Reset;
        SaccoPermissions.SetRange("User ID", UserId);
        SaccoPermissions.SetRange(Payroll, true);
        if not SaccoPermissions.FindFirst then
            Error('You do not have the following permission: "Payroll"');
    end;
}

