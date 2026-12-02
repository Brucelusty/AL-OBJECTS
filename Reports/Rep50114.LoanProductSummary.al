report 50114 "Loan Product Summary"
{
    DefaultLayout = RDLC;
    ApplicationArea = All;
    Caption = 'Loan Product Summary';
    UsageCategory = ReportsAndAnalysis;
    RDLCLayout = './Layouts/LoanProductSummary.rdl';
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
            column(TotalOutstandingBalance; TotalOutstandingBalance)
            {

            }

            trigger OnAfterGetRecord()
            begin
                TotalOutstandingBalance := 0;

                LoanListing.RESET;
                LoanListing.SETFILTER("Disbursement Date", '..%1', SearchDate);
                LoanListing.SetRange("Loan Product Type", productsetup."Product ID");
                IF LoanListing.FindFirst() then begin
                    repeat
                        LoanListing.CalcFields("Total Outstanding Balance");
                        TotalOutstandingBalance += LoanListing."Total Outstanding Balance";
                    until LoanListing.NEXT = 0;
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
        TotalOutstandingBalance: Decimal;

}
