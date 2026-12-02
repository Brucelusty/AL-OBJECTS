
Page 50235 "Status Change Permissions"
{
    PageType = Card;
    SourceTable = "User Setup";

    layout
    {
        area(content)
        {
            group(General)
            {
                field(UserID; Rec."User ID")
                {
                    ApplicationArea = Basic;
                }
                field(UsePOSPrinter; Rec."Use POS Printer")
                {
                    ApplicationArea = Basic;
                }
                field(Payroll; Rec.Payroll)
                {
                    ApplicationArea = Basic;
                }
                field(AllowBanktoBankTrans; Rec."Allow Bank to Bank Trans")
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

