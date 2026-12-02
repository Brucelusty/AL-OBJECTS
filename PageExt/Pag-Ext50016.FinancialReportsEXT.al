namespace Masterways.Masterways;

using Microsoft.Finance.FinancialReports;

pageextension 50016 "Financial Reports EXT" extends "Financial Reports"
{
    actions
    {
        addafter(Print)
        {
            action(PrintCustom)
            {

                ApplicationArea = Basic, Suite;
                Caption = '&Print Custom';
                Ellipsis = true;
                Image = Print;
                Promoted = true;
                PromotedOnly = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Scope = Repeater;

                trigger OnAction();
                var
                    AccountSchedule: Report "SASRA Account Schedules";
                    IsHandled: Boolean;
                begin
                    AccountSchedule.SetFinancialReportName(Rec.Name);
                    AccountSchedule.Run();

                end;
            }
        }

    }
}
