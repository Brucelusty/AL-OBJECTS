namespace Masterways.Masterways;

#pragma warning disable N0301
report 50326 "Create Credit Accounts"
#pragma warning restore N0301
{
    ApplicationArea = All;
    Caption = 'Create Credit Accounts';
    UsageCategory = ReportsAndAnalysis;
    ProcessingOnly = true;
    dataset
    {
        dataitem(Loans; Loans)
        {

            trigger OnAfterGetRecord()
            var
                SA: Codeunit "Sacco Activities";
            begin
                SA.CreateCreditAccount(Loans);

            end;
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
