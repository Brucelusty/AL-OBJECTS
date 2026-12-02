report 50261 "Monthly Contribution Changes"
{
    Caption = 'Monthly Contribution Changes';
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/MonthlyContributionChanges.rdlc';
    UsageCategory = ReportsAndAnalysis;
    dataset
    {
        dataitem(Vendor; "Savings Accounts")
        {
            DataItemTableView = where("Contribution Updated By" = filter(<> ''));
            RequestFilterFields = "Product Category", "Contribution Updated By";
            column(No; "No.")
            {

            }
            column(Name; Name)
            {

            }
            column(ProductType; "Product Type")
            {

            }
            column(ProductName; "Product Name")
            {

            }
            column(ProductCategory; "Product Category")
            {

            }
            column(Old_Amount; "Old Amount")
            {

            }
            column(MonthlyContribution; "Monthly Contribution")
            {

            }
            column(Repay_Mode; "Repay Mode")
            {

            }
            column("Change_Balance"; "Change Balance")
            {

            }
            column(Current_Balance; "Current Balance")
            {

            }
            column(Cummulative_Contribution; "Cummulative Contribution")
            {

            }
            column(MonthlyContributionDate; "Monthly Contribution Date")
            {

            }
            column(ContributionUpdatedBy; "Contribution Updated By")
            {

            }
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
