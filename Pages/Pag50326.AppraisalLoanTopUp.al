page 50326 "Appraisal Loan Top Up"
{

    PageType = List;
    SourceTable = "Appraisal Top Up";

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
                field(Commision; Rec.Commision)
                {
                    ApplicationArea = Basic;
                }
                field(TotalTopUp; Rec."Total Top Up")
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


