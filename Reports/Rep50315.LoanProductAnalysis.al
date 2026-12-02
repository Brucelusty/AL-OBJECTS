report 50315 "Loan Product Analysis"
{
    ApplicationArea = All;
    Caption = 'Loan Product Analysis';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/PAR Analysis.rdlc';
    dataset
    {
        dataitem("Product Setup"; "Product Setup")
        {
            RequestFilterFields = "Product ID", "Loan Source";
            DataItemTableView = where("Product Class" = const(Credit));
            column(Product_ID; "Product ID")
            {
            }
            column(Description; Description)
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
            column(NoOfApplications; NoOfApplications)
            {
            }
            column(LoanBalance; LoanBalance)
            {
            }
            column(AmountinArrears; AmountinArrears)
            {
            }
            column(PAR; PAR)
            {
            }
            trigger OnAfterGetRecord()
            begin
                NoOfApplications := Legacy.GetNoOfApplicationsPerProduct("Product ID", CalcDate('-CM', SearchDate), CalcDate('CM', SearchDate));
                LoanBalance := Legacy.GetTotalOutstandingBalancePerProduct("Product ID", SearchDate);
                AmountinArrears := Legacy.GetLoansArrearsPerProduct("Product ID", SearchDate);
                if AmountinArrears > 0 then PAR := (AmountinArrears / LoanBalance) * 100;

            end;

            trigger OnPreDataItem()
            begin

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
        AmountinArrears: Decimal;
        LoanBalance: Decimal;
        SearchDate: Date;
        PAR: Decimal;
}
