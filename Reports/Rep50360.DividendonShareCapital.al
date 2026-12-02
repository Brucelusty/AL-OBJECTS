report 50360 "Dividend on Share Capital"
{
    Caption = 'Dividend on Share Capital';
    DefaultLayout = RDLC;
    RDLCLayout = '.\Layouts\Dividend on Share Capital.rdlc';
    dataset
    {
        dataitem(Members; Members)
        {
            column(No; "No.")
            {
            }
            column(Name; Name)
            {
            }
            column(PhoneNo; "Phone No.")
            {
            }
            column(BankCode; "Bank Code")
            {
            }
            column(BranchCode; "Branch Code")
            {
            }
            column(BankAccountNo; "Bank Account No.")
            {
            }
            dataitem(DividendsProgression; "Dividends Progression")
            {
                DataItemTableView = where("Product Type" = filter('S01'));
                DataItemLink = "Member No" = field("NO.");
                column(Sharecapital; Shares)
                {
                }
                column(Gross_Dividends; "Gross Dividends")
                {
                }
                column(Witholding_Tax; "Witholding Tax")
                {
                }
                column(Net_Dividends; "Net Dividends")
                {
                }
            }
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
}
