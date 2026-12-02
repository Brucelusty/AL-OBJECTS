
Page 50110 "Checkoff Import"
{
    PageType = ListPart;
    SourceTable = "Monthly Checkoff Buffer";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(Payroll; Rec.Payroll)
                {
                    ApplicationArea = Basic;
                }
                field(MemberNo; Rec."Member No.")
                {
                    ApplicationArea = Basic;
                    LookupPageID = "Member Listing";
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = Basic;
                }
                field("Savings Amount"; Rec."Savings Amount")
                {
                    ApplicationArea = Basic;
                }
                field("Share Capital"; Rec."Share Capital")
                {
                    ApplicationArea = Basic;
                }
                field("Loan Amount"; Rec."Loan Amount")
                {
                    ApplicationArea = Basic;
                }
                field(SearchCode; Rec."Search Code")
                {
                    ApplicationArea = Basic;
                }
                field(MemberNotFound; Rec."Member Not Found")
                {
                    ApplicationArea = Basic;
                }
                field(LoanNotFound; Rec."Loan Not Found")
                {
                    ApplicationArea = Basic;
                }
                field(Amount; Rec.Amount)
                {
                    ApplicationArea = Basic;
                }
                field(Processed; Rec.Processed)
                {
                    ApplicationArea = Basic;
                }
                field(Balance; Rec.Balance)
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

