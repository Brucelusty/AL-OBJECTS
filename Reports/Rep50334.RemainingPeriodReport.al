namespace ALProject.ALProject;

report 50334 "Remaining Period Report"

{
    Caption = 'Remaining Period Report';
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Loans Remaining Period.rdlc';

    dataset
    {
        dataitem(Loans; Loans)
        {
            DataItemTableView = where(posted = const(true), "Total Outstanding Balance" = filter(> 0));
            CalcFields = "Outstanding Principal", "Outstanding Interest", "Total Outstanding Balance";

            column(MemberNo; "Member No.")
            {
            }
            column(MemberName; "Member Name")
            {
            }
            column(LoanNo; "Loan No.")
            {
            }
            column(ApprovedAmount; "Approved Amount")
            {
            }
            column(OutstandingPrincipal; "Outstanding Principal")
            {
            }
            column(OutstandingInterest; "Outstanding Interest")
            {
            }
            column(Installments; Installments)
            {
            }
            column(MobilePhoneNo; MobilePhoneNo)
            {
            }
            column(RemainingInstallments; RemainingInstallments)
            {
            }
            column(Total_Outstanding_Balance; "Total Outstanding Balance")
            {
            }
            column(Total_Arrears; "Total Arrears")
            {
            }

            trigger OnAfterGetRecord()
            var
                MemberRec: Record Members;
                LoanSchedule: Record "Loan Repayment Schedule";
            begin
                if MemberRec.get(Loans."Member No.") then
                    MobilePhoneNo := MemberRec."Mobile Phone No.";

                RemainingInstallments := 0;

                LoanSchedule.Reset();
                LoanSchedule.SetRange("Loan No.", "Loan No.");
                LoanSchedule.SetFilter("Repayment Date", '>=%1', Today);
                if LoanSchedule.FindSet() then
                    repeat
                        RemainingInstallments += 1;
                    until LoanSchedule.Next() = 0;
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(GroupName)
                {
                }
            }
        }
        actions
        {
            area(Processing)
            {
            }
        }
    }

    var
        MobilePhoneNo: code[20];
        RemainingInstallments: Integer;
}
