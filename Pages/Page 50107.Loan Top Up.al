
Page 50107 "Loan Top Up"
{
    PageType = List;
    SourceTable = "Loan Top Up";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(LoanTopUp; Rec."Loan Top Up")
                {
                    ApplicationArea = Basic;
                }
                field(MemberNo; Rec."Member No.")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(LoanType; Rec."Loan Type")
                {
                    ApplicationArea = Basic;
                }
                field(PrincipleTopUp; Rec."Principle Top Up")
                {
                    ApplicationArea = Basic;
                }
                field(InterestTopUp; Rec."Interest Top Up")
                {
                    ApplicationArea = Basic;
                }
                field(PenaltyTopUp; Rec."Penalty Top Up")
                {
                    ApplicationArea = Basic;
                }
                field(TotalTopUp; Rec."Total Top Up")
                {
                    ApplicationArea = Basic;
                }
                field(Commision; Rec.Commision)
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

