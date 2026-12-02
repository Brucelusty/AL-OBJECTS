Page 50310 "Coop ATM Charges"
{
    PageType = List;
    SourceTable = "Coop ATM Charges";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(Minimum; Rec.Minimum)
                {
                    ApplicationArea = Basic;
                }
                field(Maximum; Rec.Maximum)
                {
                    ApplicationArea = Basic;
                }
                field(BankCommission; Rec."Bank Commission")
                {
                    ApplicationArea = Basic;
                }
                field(SaccoCommission; Rec."Sacco Commission")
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

