
Page 50116 "Collateral List"
{
    ApplicationArea = Basic;
    CardPageID = "Collateral Card";
    DeleteAllowed = false;
    Editable = false;
    PageType = List;
    SourceTable = "Loan Collateral Register";
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(No; Rec."No.")
                {
                    ApplicationArea = Basic;
                }
                field(AccountNo; Rec."Account No.")
                {
                    ApplicationArea = Basic;
                }
                field(AccountName; Rec."Account Name")
                {
                    ApplicationArea = Basic;
                }
                field(Collateral; Rec.Collateral)
                {
                    ApplicationArea = Basic;
                }
            }
        }
    }

    actions
    {
    }
}

