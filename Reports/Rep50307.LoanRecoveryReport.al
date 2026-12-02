namespace Masterways.Masterways;
using Microsoft.Foundation.Company;

report 50307 "Loan Recovery Report"
{
    ApplicationArea = All;
    Caption = 'Loan Recovery Report';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Loans Recovery Report.rdlc';

    dataset
    {
        dataitem(Loans; Loans)
        {
            CalcFields = "Outstanding Principal", "Outstanding Interest", "Interest Paid";
            RequestFilterFields = "Loan No.", "Member No.", "Loan Product Type", "Loans Category-SASRA", "Outstanding Principal";
            column(PrincipalPaid; "Principal Paid")
            {
            }
            column(LoanNo; "Loan No.")
            {
            }
            column(MemberName; "Member Name")
            {
            }
            column(MemberNo; "Member No.")
            {
            }
            column(OutstandingPrincipal; "Outstanding Principal")
            {
            }
            column(Outstanding_Interest; "Outstanding Interest")
            {
            }
            column(LoanPrincipleRepayment; "Loan Principle Repayment")
            {
            }
            column(Total_Outstanding_Balance; "Total Outstanding Balance")
            {
            }
            column(Loan_Product_Type; "Loan Product Type")
            {
            }
            column(Schedule_Principal; "Schedule Principal")
            {
            }
            column(Schedule_Interest; "Schedule Interest")
            {
            }
            column(Booking_Branch; "Booking Branch")
            {
            }
            column(Approved_Amount; "Approved Amount")
            {
            }
            column(Last_Pay_Date; "Last Pay Date")
            {
            }
            column(Repayment; Repayment)
            {
            }
            column(Installments; Installments)
            {
            }
            column(Interest_Paid; "Interest Paid")
            {
            }
            column(Picture; Company.Picture)
            {
            }
            column(Address; Company.Address)
            {
            }
            column(Company_Name; Company.Name)
            {
            }
            column(Total_Arrears; "Total Arrears")
            { }
            column(RemInst; RemInst)
            { }
            column(MClass; MClass)
            { }
            trigger OnAfterGetRecord()
            var
                Cust: Record Members;
            begin
                if "Member Class" = '' then begin
                    if Cust.Get(Loans."Member No.") then
                        MClass := Cust."Member No.";
                end;
                if "Total Outstanding Balance" > 0 then
                    RemInst := Round("Total Outstanding Balance" / Repayment, 1, '<');
            end;



        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group(GroupName)
                {
                }
            }
        }
        actions
        {
            area(processing)
            {
            }
        }
    }

    var
        Company: Record "Company Information";
        RemInst: Integer;
        MClass: Code[20];
}
