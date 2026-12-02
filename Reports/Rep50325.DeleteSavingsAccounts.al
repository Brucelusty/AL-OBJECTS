report 50325 "Delete Savings Accounts"
{
    ApplicationArea = All;
    Caption = 'Delete Savings Accounts';
    UsageCategory = ReportsAndAnalysis;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Vendor; "Savings Accounts")
        {
            DataItemTableView = where("Product Type" = filter('S04'));

            trigger OnAfterGetRecord()
            begin
                Vendor.DeleteAll();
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
}
