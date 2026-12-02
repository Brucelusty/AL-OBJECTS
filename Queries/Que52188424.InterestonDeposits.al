namespace ALProject.ALProject;

query 50001 InterestonDeposits
{
    Caption = 'Interest on Deposits';
    QueryType = Normal;

    elements
    {
        dataitem(Members; Members)
        {
            column(No; "No.") { }
            column(Name; Name) { }
            column(BankCode; "Bank Code") { }
            column(BranchCode; "Branch Code") { }
            column(BankAccountNo; "Bank Account No.") { }
            column(MobilePhoneNo; "Mobile Phone No.") { }

            dataitem(Div; "Dividends Progression")
            {
                DataItemLink = "Member No" = Members."No.";
                DataItemTableFilter = "Product Type" = const('S02');

                column(Start_Date; "Start Date") { }
                column(End_Date; "End Date") { }
                column(QualifyingShares; "Qualifying Shares") { }
                column(GrossDividends; "Gross Dividends") { }
                column(WithholdingTax; "Witholding Tax") { }
                column(NetDividends; "Net Dividends") { }
            }
        }
    }
}
