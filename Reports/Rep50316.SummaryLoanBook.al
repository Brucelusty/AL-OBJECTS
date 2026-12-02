report 50316 "Summary Loan Book"
{
    ApplicationArea = All;
    Caption = 'Summary Loan Book';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Summary Loan Book.rdlc';
    dataset
    {
        dataitem(Memberclass; "Member class")
        {
            column(Code; Code)
            {
            }
            column(Description; Description)
            {
            }
            column(NoOfApplications; NoOfApplications)
            {
            }
            column(AmountDisbursed; AmountDisbursed)
            {
            }
            column(AmountInArrears; AmountInArrears)
            {
            }
            column(AmountPaid; AmountPaid)
            {
            }
            column(LoanBalance; LoanBalance)
            {
            }
            column(Datefilter; Datefilter)
            {
            }

            trigger OnAfterGetRecord()

            begin
                DateFilter := Format(SearchDate);
                NoOfApplications := Legacy.GetNoOfApplicationsPerClass(Code, CalcDate('-CM', SearchDate), CalcDate('CM', SearchDate));
                AmountDisbursed := Legacy.GetDisbursedAmountPerClass(Code, SearchDate);
                LoanBalance := Legacy.GetTotalOutstandingBalancePerClass(Code, SearchDate);
                AmountInArrears := Legacy.GetLoansArrearsPerClass(Code, SearchDate);
                AmountPaid := Legacy.GetAmountPaidPerClass(code, SearchDate);
                AmountPaid := AmountPaid * -1;



            end;
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                field("Date"; SearchDate)
                {
                    ApplicationArea = Basic;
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
        Company: Record "Company Information";
        Legacy: Codeunit Legacy;
        NoOfApplications: Integer;
        AmountInArrears: Decimal;
        LoanBalance: Decimal;
        SearchDate: Date;
        AmountDisbursed: Decimal;
        AmountPaid: Decimal;
        Datefilter: Text;
}
