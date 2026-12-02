namespace Masterways.Masterways;

query 50000 "Savings Ledger Sum Query"

{
    Caption = 'Savings Ledger Sum Query';
    QueryType = Normal;
    UsageCategory = ReportsAndAnalysis;
    DataAccessIntent = ReadOnly;

    elements
    {
        dataitem(SavingsLedgerEntry; "Savings Ledger Entry")
        {
            column(Customer_No; "Account No.")
            {
            }
            column(Posting_Date; "Posting Date")
            {
            }
            column(Sum_Amount; Amount)
            {
                Method = Sum;
                ReverseSign = true;
                Caption = 'Balance';
            }

            dataitem(Savings_Accounts; "Savings Accounts")
            {
                DataItemLink = "No." = SavingsLedgerEntry."Account No.";
                DataItemTableFilter = "Product Type" = filter(<> 'R01');
                column(Member_No; "Member No.")
                {
                }
                column(Name; Name)
                {

                }

                dataitem(Product_Factory; "Product setup")
                {
                    DataItemLink = "Product ID" = Savings_Accounts."Product Type";
                    column(Product_ID; "Product ID")
                    {

                    }
                    column(Product_Description; Description)
                    {
                    }
                }
            }
        }
    }

    trigger OnBeforeOpen()
    begin

    end;
}
