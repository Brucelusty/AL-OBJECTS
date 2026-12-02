namespace ALProject.ALProject;

report 50064 "Share Capital balance"
{
    ApplicationArea = All;
    Caption = 'Share Capital balance';
    UsageCategory = ReportsAndAnalysis;
    ProcessingOnly = true;
    dataset
    {
        dataitem(Members; Members)
        {
            DataItemTableView = where("Member Status" = filter(Active | Inactive | Dormant));


            dataitem(SavingsAccounts; "Savings Accounts")
            {
                DataItemLink = "Member No." = field("No.");
                DataItemTableView = where("Product Category" = const("Share Capital"), "Balance (LCY)" = filter(< 50000));
                trigger OnAfterGetRecord()
                var
                    CustomNotification: Codeunit "Send Custom Notifications";
                begin
                    CustomNotification.SendShareCapitalNotification(SavingsAccounts."No.");
                end;


            }
            trigger OnPreDataItem()
            begin
                Members.SetFilter("Registration Date", '<%1', DMY2Date(01, 03, 2025));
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
