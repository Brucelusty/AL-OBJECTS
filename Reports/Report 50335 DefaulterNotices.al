report 50335 DefaulterNotices
{
    ApplicationArea = All;
    Caption = 'Generate Defaulter Notices';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = rdlc;
    RDLCLayout = './Layouts/GenerateDefaulterNotices.rdlc';
    ProcessingOnly = true;
    dataset
    {
        dataitem(Loans; Loans)
        {
            DataItemTableView = where("Outstanding Principal" = filter(> 0));
            RequestFilterFields = "Loan No.", "Member No.", "Loans Category-SASRA", "Loan Product Type", "Disbursement Date";
            trigger OnAfterGetRecord()
            var
                CNotifications: Codeunit "Custom Notifications";
                Members: Record members;
            begin
                Members.Reset();
                Members.SetRange("No.", Loans."Member No.");
                Members.SetFilter("Member Status", '%1|%2', Members."Member Status"::Active, Members."Member Status"::Dormant);
                if Members.FindFirst() then
                    CNotifications.GenerateDefaulterNotices(Loans."Loan No.");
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
