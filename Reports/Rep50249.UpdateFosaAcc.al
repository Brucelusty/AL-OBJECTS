report 50249 "Update Fosa Acc"
{
    ApplicationArea = All;
    Caption = 'Update Fosa Acc';
    UsageCategory = ReportsAndAnalysis;
    ProcessingOnly = true;
    dataset
    {

        dataitem(Vendor; "Savings Accounts")
        {
            DataItemTableView = where("Customer Posting Group" = filter(''),
             "Product Type" = const('0102'));
            RequestFilterFields = "No.", "Product Type";

            trigger OnAfterGetRecord()
            begin
                if "Product Type" = '0102' then begin
                    //"Vendor Posting Group" := '0102';
                    "Creditor Type" := "Creditor Type"::FOSA;
                    Modify();
                end;

            end;
        }
    }
    trigger OnPreReport()
    begin
        if Vendor.Count > 10 then
            Error('You can only update 10 vendor at atime');
    end;

}
