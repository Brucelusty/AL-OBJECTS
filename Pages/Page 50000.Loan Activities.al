
Page 50000 "Loan Activities"
{
    PageType = CardPart;
    SourceTable = "Sacco Cues";

    layout
    {
        area(content)
        {
            cuegroup(Loans)
            {
                Caption = 'Loans';
                field(LoansApplication; Rec."Loans - Application")
                {
                    ApplicationArea = Basic;
                    Image = Document;
                    Style = Subordinate;
                    StyleExpr = true;
                }
                field(LoansPending; Rec."Loans - Pending")
                {
                    ApplicationArea = Basic;
                    Style = Ambiguous;
                    StyleExpr = true;
                }
                field(LoansApproved; Rec."Loans - Approved")
                {
                    ApplicationArea = Basic;
                    Style = Favorable;
                    StyleExpr = true;
                }
                field(LoansRejected; Rec."Loans - Rejected")
                {
                    ApplicationArea = Basic;
                    Style = Unfavorable;
                    StyleExpr = true;
                }
                field(EligibleLoanTopUps; Rec."Eligible Loan Top-Ups")
                {
                    ApplicationArea = All;
                    Caption = 'Eligible Loan Top-Ups';
                    ToolTip = 'Shows the number of loans eligible for a top-up. Open to view and notify eligible members.';
                    DrillDownPageId = "Loan Top-Up Eligibility";
                    Style = Favorable;
                    StyleExpr = true;
                }

                actions
                {

                    action("Loan Application List")
                    {
                        ApplicationArea = Basic;
                        RunObject = Page "Loan Application List";
                    }
                    action("Loan Posted List")
                    {
                        ApplicationArea = Basic;
                        RunObject = Page "Loan Posted List";
                    }
                    action("Members List")
                    {
                        ApplicationArea = Basic;
                        RunObject = Page "Member List";
                    }
                    action("Group List")
                    {
                        ApplicationArea = Basic;
                        RunObject = Page "Group List";
                    }
                    action("Member Accounts List")
                    {
                        ApplicationArea = Basic;
                        RunObject = Page "Member Accounts List";
                    }
                }
            }
        }
    }

    actions
    {
    }

    trigger OnOpenPage()
    begin
        Rec.Reset;
        if not Rec.Get then begin
            Rec.Init;
            Rec.Insert;
        end;

        Rec.SetFilter("User Filter", UserId);
    end;
}

