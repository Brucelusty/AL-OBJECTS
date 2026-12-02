
Page 50176 "Loan Posted List"
{
    ApplicationArea = Basic;
    CardPageID = "Loan Posted Card";
    DeleteAllowed = false;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;

    PageType = List;
    SourceTable = Loans;
    SourceTableView = where(Posted = const(true));
    UsageCategory = History;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(LoanNo; Rec."Loan No.")
                {
                    ApplicationArea = Basic;
                }
                field(ApplicationDate; Rec."Application Date")
                {
                    ApplicationArea = Basic;
                }
                field(DisbursementDate; Rec."Disbursement Date")
                {
                    ApplicationArea = Basic;
                }
                field(LoanProductType; Rec."Loan Product Type")
                {
                    ApplicationArea = Basic;
                }
                field(LoanProductTypeName; Rec."Loan Product Type Name")
                {
                    ApplicationArea = Basic;
                }
                field(AnnualInterest; Rec."Annual Interest %")
                {
                    ApplicationArea = Basic;
                }
                field(Installments; Rec.Installments)
                {
                    ApplicationArea = Basic;
                }
                field("Employer Code"; Rec."Employer Code")
                {
                    ApplicationArea = Basic;
                }
                field("Employer Name"; Rec."Employer Name")
                {
                    ApplicationArea = Basic;
                }

                field("Staff No"; Rec."Staff No")
                {
                    ApplicationArea = Basic;
                }
                field(MemberNo; Rec."Member No.")
                {
                    ApplicationArea = Basic;
                }
                field(RequestedAmount; Rec."Requested Amount")
                {
                    ApplicationArea = Basic;
                }
                field(ApprovedAmount; Rec."Approved Amount")
                {
                    ApplicationArea = Basic;
                }
                field("Top Up Amount"; Rec."Top Up Amount")
                {
                    editable = false;
                    ApplicationArea = Basic;
                }
                field(Loan; Rec."Schedule Repayment")
                {
                    ApplicationArea = Basic;
                }
                field(MemberName; Rec."Member Name")
                {
                    ApplicationArea = Basic;
                }
                field(Source; Rec.Source)
                {
                    ApplicationArea = Basic;
                }
                field(Repayment; Rec.Repayment)
                {
                    ApplicationArea = Basic;
                }
                field("Principal Repayment"; Rec."Principal Repayment")
                {
                    ApplicationArea = Basic;
                }
                field(OutstandingPrincipal; Rec."Outstanding Principal")
                {
                    ApplicationArea = Basic;
                }
                field(OpenAt; Rec."Booking Branch")
                {
                    ApplicationArea = Basic;
                    Caption = 'Open At';
                }
                field(OutstandingInterest; Rec."Outstanding Interest")
                {
                    ApplicationArea = Basic;
                }
                field("Loans Category-SASRA"; Rec."Loans Category-SASRA")
                {
                    ApplicationArea = all;
                }
                field(StopInterestDue; Rec."Stop Interest Due")
                {
                    ApplicationArea = Basic;
                }
                field(RelationshipOfficer; Rec."Relationship Officer")
                {
                    ApplicationArea = Basic;
                }
                field(LoanRestructured; Rec."Loan Restructured")
                {
                    ApplicationArea = Basic;
                }
                field(LoanRescheduled; Rec."Loan Rescheduled")
                {
                    ApplicationArea = Basic;
                }
                field("Loan Suspended"; Rec."Loan Suspended")
                {
                    ApplicationArea = Basic;
                }
                field("Loan Suspension Start Date"; Rec."Loan Suspension Start Date")
                {
                    ApplicationArea = Basic;
                }
                field("Loan Suspension End Date"; Rec."Loan Suspension End Date")
                {
                    ApplicationArea = Basic;
                }

                field("Debt Collector Type"; Rec."Debt Collector Type")
                {
                    ApplicationArea = Basic;
                }
                field("Debt Collector"; Rec."Debt Collector")
                {
                    ApplicationArea = Basic;
                }
                field("Debt Collector Name"; Rec."Debt Collector Name")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Debt Coll. Date"; Rec."Debt Coll. Date")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(Posted; Rec.Posted)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
            }
        }
        area(factboxes)
        {
            part(Control10; "Loans Statistics FactBox")
            {
                SubPageLink = "Loan No." = field("Loan No.");
            }
        }
    }

    actions
    {
    }

    trigger OnInit()
    begin

        UserSetup.Get(UserId);
        if not UserSetup."View Staff Accounts" then begin
            Rec.FilterGroup(2);
            Rec.SetFilter("Member Category", '<>%1', Rec."member category"::"Staff Members");
        end;
    end;

    var
        UserSetup: Record "User Setup";
}

