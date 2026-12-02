namespace Masterways.Masterways;

report 50330 "Available Guarantorship"
{
    ApplicationArea = All;
    Caption = 'Available Guarantorship';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Available Guarantorship.rdlc';
    dataset
    {
        dataitem(members; members)
        {
            column(No; "No.")
            {
            }
            column(Name; Name)
            {
            }
            column(MemberClass; "Member Class")
            {
            }
            column(MemberStatus; "Member Status")
            {
            }
            column(MobilePhoneNo; "Mobile Phone No.")
            {
            }
            column(AvailableGuarantorship; AvailableGuarantorship)
            {
            }

            trigger OnAfterGetRecord()
            var
                MemberActivities: Codeunit "Member Activities";
                Savings: Record "Savings Accounts";
                Legacy: Codeunit Legacy;
                Setup: Record "Sacco Setup";
            begin
                AvailableGuarantorship := (MemberActivities.GetAccountBalance(Legacy.GetDepositAccount("No.")) * Setup."Guarantors Multiplier") - MemberActivities.GetMemberCommittedDeposits(Legacy.GetDepositAccount("No."), true);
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

    var
        AvailableGuarantorship: Decimal;
}
