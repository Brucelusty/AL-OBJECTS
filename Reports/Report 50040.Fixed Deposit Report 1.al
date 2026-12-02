
Report 50040 "Fixed Deposit Report 1"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Fixed Deposit Report 1.rdlc';

    dataset
    {
        dataitem(Vendor; Vendor)
        {
            DataItemTableView = where(Balance = filter(<> 0));
            column(ReportForNavId_1000000000; 1000000000)
            {
            }
            column(No_Vendor; Vendor."No.")
            {
            }
            column(Name_Vendor; Vendor.Name)
            {
            }
            column(GlobalDimension2Code_Vendor; Vendor."Global Dimension 2 Code")
            {
            }
            column(Balance_Vendor; Vendor.Balance)
            {
            }
            column(AccountCategory_Vendor; Vendor."Product Category")
            {
            }
            column(No; "Line No")
            {
            }

            trigger OnAfterGetRecord()
            begin
                "Line No" := "Line No" + 1;
            end;

            trigger OnPreDataItem()
            begin
                "Line No" := 0;
            end;
        }
    }

    requestpage
    {

        layout
        {
        }

        actions
        {
        }
    }

    labels
    {
    }

    var
        "Line No": Integer;
}

