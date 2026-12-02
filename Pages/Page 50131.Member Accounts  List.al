
Page 50131 "Member Accounts List"
{
    ApplicationArea = Basic;
    CardPageID = "Member Account Card";
    PageType = List;
    SourceTable = "Savings Accounts";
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
                field(OldAccountNo; Rec."Old Account No.")
                {
                    ApplicationArea = Basic;
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = Basic;
                }
                field(ProductCategory; Rec."Product Category")
                {
                    ApplicationArea = Basic;
                }
                field(ProductType; Rec."Product Type")
                {
                    ApplicationArea = Basic;
                }
                field(ProductName; Rec."Product Name")
                {
                    ApplicationArea = Basic;
                }
                field(MemberNo; Rec."Member No.")
                {
                    ApplicationArea = Basic;
                    LookupPageID = "Member Listing";
                }
                field("Posting Group"; Rec."Customer Posting Group")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Piggy Bank Issued"; Rec."Piggy Bank Issued")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(LastTransactionDate; Rec."Last Transaction Date")
                {
                    ApplicationArea = Basic;
                }
                field(OldMemberNo; Rec."Old Member No.")
                {
                    ApplicationArea = Basic;
                }
                field(Blocked; Rec.Blocked)
                {
                    ApplicationArea = Basic;
                }
                field(MonthlyContribution; Rec."Monthly Contribution")
                {
                    ApplicationArea = Basic;
                }
                field(TransactionalMobileNo; Rec."Transactional Mobile No")
                {
                    ApplicationArea = Basic;
                }
                field(BalanceLCY; Rec."Balance (LCY)")
                {
                    ApplicationArea = Basic;
                    LookupPageId = "Savings Ledger Entries";
                }

                field("Member ID"; Rec."Member ID")
                {
                    ApplicationArea = Basic;
                }
                field("Member Staff No."; Rec."Member Staff No.")
                {
                    ApplicationArea = Basic;
                }
                field(IDNo; Rec."ID No.")
                {
                    ApplicationArea = Basic;
                }
                field(MobilePhoneNo; Rec."Transactional Mobile No")
                {
                    ApplicationArea = Basic;
                }
                field(PayrollStaffNo; Rec."Payroll/Staff No.")
                {
                    ApplicationArea = Basic;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = Basic;
                }
                field("Loans Guaranteed"; Rec."Loans Guaranteed")
                {
                    ApplicationArea = Basic;
                }
                field(Duplicates; Rec.Duplicates)
                {
                    ApplicationArea = Basic;
                }
            }
        }
        area(factboxes)
        {
            part(Control16; "Savings Statistics FactBox")
            {
                SubPageLink = "No." = field("No.");
            }
        }
    }


    actions
    {

        area(navigation)
        {
            action("Member Loans")
            {
                ApplicationArea = Basic;
                Promoted = true;
                Image = EntryStatistics;
                PromotedCategory = Process;
                PromotedIsBig = true;
                RunObject = Page "Loans Statistics";
                RunPageLink = "Member No." = field("Member No.");
            }
            action("MLoan Analysis")
            {
                ApplicationArea = Basic;
                Promoted = true;
                Image = EntryStatistics;
                PromotedCategory = Process;
                PromotedIsBig = true;
                trigger OnAction()
                var
                    myInt: Integer;
                    Accounts: Record vendor;

                begin
                    Accounts.Reset();
                    Accounts.SetRange("Member No.", Rec."Member No.");
                    Accounts.SetRange("Product Category", Accounts."Product Category"::"Ordinary Savings");
                    if Accounts.FindFirst() then
                        Report.Run(Report::"MLoan Member Analysis", true, false, Accounts);
                end;
            }

            action("Fuuza Limit")
            {
                ApplicationArea = Basic;
                Promoted = true;
                Image = EntryStatistics;
                PromotedCategory = Process;
                PromotedIsBig = true;
                trigger OnAction()
                var
                    myInt: Integer;
                    Accounts: Record vendor;
                    Sky: Codeunit "Sky MBanking";

                begin

                    Message('Fuuza Limit is : %1', Sky.GetFuuzaLimit(Rec."No.", today));
                    if Rec."Transactional Mobile No" <> '' then
                        Message('%1', Sky.GetSavingsAccountList(CopyStr(Rec."Transactional Mobile No", 2, StrLen(Rec."Transactional Mobile No")), 'OVER_WITHDRAWABLE'));

                end;
            }


        }
    }

    trigger OnAfterGetRecord()
    var
        myInt: Integer;
    begin

        /*
        if "Member ID" = '' then begin
            CalcFields("ID No.");
            "Member ID" := "ID No.";
            Modify();
            Commit();

        end;
        if "Member Staff No." = '' then begin
            CalcFields("Payroll/Staff No.");
            "Member Staff No." := "Payroll/Staff No.";
            Modify();
            Commit();
        end;
        */

    end;
}

