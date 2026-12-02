Page 50782 "HR Overtime List"
{
    CardPageID = "HR Overtime Card";
    DeleteAllowed = false;
    PageType = List;
    SourceTable = "HR Overtime Header";
    SourceTableView = where(Converted = const(false));

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(ApplicationCode; Rec."Application Code")
                {
                    ApplicationArea = Basic;
                    Style = Attention;
                    StyleExpr = true;
                }
                field(ApplicationDate; Rec."Application Date")
                {
                    ApplicationArea = Basic;
                }
                field(StaffName; Rec."Staff Name")
                {
                    ApplicationArea = Basic;
                }
                field(TotalOvertimeHours; Rec."Total Overtime Hours")
                {
                    ApplicationArea = Basic;
                }
                field(ConvertTo; Rec."Convert To?")
                {
                    ApplicationArea = Basic;
                }
                field(Converted; Rec.Converted)
                {
                    ApplicationArea = Basic;
                }
            }
        }
        area(factboxes)
        {
            systempart(Control6; Outlook)
            {
            }
        }
    }

    actions
    {
    }

    trigger OnOpenPage()
    var
        HRSetup: Record "HR Setup.";
        UserSetup: Record "User Setup";
    begin

        UserSetup.Reset();
        UserSetup.SetRange("User ID", UserId);
        UserSetup.SetRange("Is HR", true);
        if UserSetup.IsEmpty() then begin
            Rec.FilterGroup(50);
            Rec.SetFilter("Created By", UserId);
            Rec.FilterGroup(0);
        end;
    end;
}

