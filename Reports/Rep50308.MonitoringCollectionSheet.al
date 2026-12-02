namespace Masterways.Masterways;
using Microsoft.Foundation.Company;

report 50308 "Monitoring Collection Sheet"
{
    ApplicationArea = All;
    Caption = 'Monitoring Collection Sheet';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Monitoring Collection Sheet.rdlc';
    dataset
    {
        dataitem(Loans; Loans)
        {
            CalcFields = "Outstanding Principal", "Outstanding Interest", "Interest Paid";
            RequestFilterFields = "Loan No.", "Member No.", "Loan Product Type", "Loans Category-SASRA", "Outstanding Principal";
            column(MemberNo; "Member No.")
            {
            }
            column(MemberName; "Member Name")
            {
            }
            column(MemberClass; "Member Class")
            {
            }
            column(ApprovedAmount; "Approved Amount")
            {
            }
            column(RepaymentStartDate; "Repayment Start Date")
            {
            }
            column(Installments; Installments)
            {
            }
            column(Repayment; Repayment)
            {
            }
            column(OutstandingPrincipal; "Outstanding Principal")
            {
            }
            column(OutstandingInterest; "Outstanding Interest")
            {
            }
            column(TotalArrears; "Total Arrears")
            {
            }
            column(TotalOutstandingBalance; "Total Outstanding Balance")
            {
            }
            column(PrincipalPaid; "Principal Paid")
            {
            }
            column(InterestPaid; "Interest Paid")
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
            column(Loan_No_; "Loan No.")
            {
            }
            column(Repayment_Start_Date; "Repayment Start Date")
            {
            }
            column(Main_Shares; "Main Shares")
            { }
            column(PhoneNo; PhoneNo)
            { }

            trigger OnAfterGetRecord()
            begin
                "Main Shares" := 0;

                SavingsAccounts.Reset;
                SavingsAccounts.SetRange("Member No.", Loans."Member No.");
                SavingsAccounts.SetFilter("Product Category", '%1', SavingsAccounts."Product Category"::"Deposit Contribution");
                if SavingsAccounts.FindFirst then begin
                    SavingsAccounts.CalcFields("Balance (LCY)");
                    "Main Shares" := SavingsAccounts."Balance (LCY)";
                    PhoneNo := SavingsAccounts."Mobile Phone No.";
                end;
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
        company: record "Company Information";
        SavingsAccounts: Record "Savings Accounts";
        "Main Shares": Decimal;
        PhoneNo: code[20];


}
