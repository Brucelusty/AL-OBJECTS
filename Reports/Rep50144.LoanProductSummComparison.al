report 50144 "Loan Product Summ. Comparison"
{
    DefaultLayout = RDLC;
    ApplicationArea = All;
    Caption = 'Loan Product Summary Comparison';
    UsageCategory = ReportsAndAnalysis;
    RDLCLayout = './Layouts/LoanProductSummaryComparison.rdl';
    dataset
    {
        dataitem(productsetup; "product setup")
        {
            DataItemTableView = where("Product Class" = filter(Credit));
            column(ProductID; productsetup."Product ID")
            {

            }
            column(ProductDescription; productsetup.Description)
            {

            }
            column(CurrentMonthOutstandingBalance; CurrentMonthOutstandingBalance)
            {

            }

            column(CurrentMonthPreviousYearOutstandingBalance; CurrentMonthPreviousYearOutstandingBalance)
            {

            }
            column(VarianceAnnual; VarianceAnnual)
            {

            }
            column(Contribution; Contribution)
            {

            }
            column(TotalOutstandingBalance; TotalOutstandingBalance)
            {

            }
            column(CurrentSearchDate; SearchDate)
            {
            }
            column(PreviousSearchDate; CALCDATE('-1Y', SearchDate))
            {
            }

            trigger OnAfterGetRecord()
            begin
                CurrentMonthOutstandingBalance := 0;
                CurrentMonthPreviousYearOutstandingBalance := 0;
                VarianceAnnual := 0;
                Contribution := 0;

                LoanListing.RESET;
                LoanListing.SETFILTER("Date Filter", '%1..%2', CalcDate('-CM', SearchDate), CalcDate('CM', SearchDate));
                LoanListing.SetRange("Loan Product Type", productsetup."Product ID");
                IF LoanListing.FindFirst() then begin
                    repeat
                        LoanListing.CalcFields("Total Outstanding Balance");
                        CurrentMonthOutstandingBalance += LoanListing."Total Outstanding Balance";
                    until LoanListing.NEXT = 0;
                end;
                LoanListing.RESET;
                LoanListing.SETFILTER("Date Filter", '%1..%2', CalcDate('-CM-1Y', SearchDate), CalcDate('CM-1Y', SearchDate));
                LoanListing.SetRange("Loan Product Type", productsetup."Product ID");
                IF LoanListing.FindFirst() then begin
                    repeat
                        LoanListing.CalcFields("Total Outstanding Balance");
                        CurrentMonthPreviousYearOutstandingBalance += LoanListing."Total Outstanding Balance";
                    until LoanListing.NEXT = 0;
                end;
                LoanListing.RESET;
                LoanListing.SETFILTER("Date Filter", '%1..%2', CalcDate('-CM', SearchDate), CalcDate('CM', SearchDate));
                IF LoanListing.FindFirst() then begin
                    repeat
                        LoanListing.CalcFields("Total Outstanding Balance");
                        TotalOutstandingBalance += LoanListing."Total Outstanding Balance";
                    until LoanListing.NEXT = 0;
                end;

                VarianceAnnual := CurrentMonthOutstandingBalance - CurrentMonthPreviousYearOutstandingBalance;
                IF TotalOutstandingBalance > 0 THEN
                    Contribution := ROUND((CurrentMonthOutstandingBalance / TotalOutstandingBalance) * 100, 0.01);

            end;

        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group(Date)
                {
                    Caption = 'Select Month';
                    field(SearchDate; SearchDate)
                    {
                        ApplicationArea = Basic;
                        Caption = 'Select Month';
                    }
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
        LoanListing: Record Loans;
        SearchDate: Date;
        CurrentMonthOutstandingBalance: Decimal;
        PreviousYearDecemberOutstandingBalance: Decimal;
        CurrentMonthPreviousYearOutstandingBalance: Decimal;
        VarianceAnnual: Decimal;
        Contribution: Decimal;
        TotalOutstandingBalance: Decimal;

}
