Page 50787 "HR Bank Accounts List"
{
    PageType = List;
    SourceTable = "HR Employee Bank Accounts";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(EmployeeCode; Rec."Employee Code")
                {
                    ApplicationArea = Basic;
                }
                field(BankCode; Rec."Bank  Code")
                {
                    ApplicationArea = Basic;
                }
                field(BankName; Rec."Bank Name")
                {
                    ApplicationArea = Basic;
                }
                field(BranchCode; Rec."Branch Code")
                {
                    ApplicationArea = Basic;
                }
                field(BranchName; Rec."Branch Name")
                {
                    ApplicationArea = Basic;
                }
                field(ACNumber; Rec."A/C  Number")
                {
                    ApplicationArea = Basic;
                }
                field(PercentagetoTransfer; Rec."Percentage to Transfer")
                {
                    ApplicationArea = Basic;
                }
                field(OldACNumber; Rec."Old A/C  Number")
                {
                    ApplicationArea = Basic;
                }
                field(MemberNo; Rec."Member No")
                {
                    ApplicationArea = Basic;
                }
            }
        }
        area(factboxes)
        {
            systempart(Control10; Outlook)
            {
            }
            systempart(Control11; Notes)
            {
            }
        }
    }

    actions
    {
    }
}

