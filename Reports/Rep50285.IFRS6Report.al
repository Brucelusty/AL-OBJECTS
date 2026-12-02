report 50285 "IFRS6 Report"
{
    ApplicationArea = All;
    Caption = 'IFRS6 Report';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/IFRS6 Report.RDLC';
    dataset
    {
        dataitem(Loans; Loans)
        {
            DataItemTableView = where(posted = const(true));

            column(LoanNo; "Loan No.")
            {
            }
            column(Repayment_Frequency; "Repayment Frequency") { }
            column(MemberNo; "Member No.")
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
            column(MemberName; "Member Name")
            {
            }
            column(EmployerName; "Employer Name")
            {
            }
            column(LoansCategorySASRA; "Loans Category-SASRA")
            {
            }
            column(RepaymentFrequency; "Repayment Frequency")
            {
            }
            column(LoanProductType; "Loan Product Type")
            {
            }
            column(DisbursementDate; "Disbursement Date")
            {
            }
            column(Repayment; Repayment)
            {
            }
            column(ApprovedAmount; "Approved Amount")
            {
            }

            column(OutstandingPrincipal; "Outstanding Principal")
            {
            }
            column(PrincipalArrears; "Principal Arrears")
            {
            }
            column(TotalArrears; "Total Arrears")
            {
            }
            column(LastPayDate; "Last Pay Date")
            {
            }
            column(AnnualInterest; "Annual Interest %")
            {
            }
            column(CompletionDate; "Completion Date")
            {
            }
            column(Deposits; MemberActivities.GetAccountBalance(Legacy.GetOrdinaryAccount("Member No.")))
            {
            }
            column(Installments; Installments)
            {
            }
            column(MemberStatus; MemberStatus) { }
            trigger OnAfterGetRecord()
            var
                Members: Record Members;
            begin
                Members.Reset();
                Members.SetRange("No.", "Member No.");
                if Members.FindFirst() then MemberStatus := Format(Members."Member Status")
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

    trigger OnPreReport()
    begin
        Company.Get;
        Company.CalcFields(Company.Picture);
    end;

    var
        MemberActivities: codeunit "Member Activities";
        Legacy: Codeunit Legacy;
        MemberStatus: text;
        Company: Record "Company Information";
}
