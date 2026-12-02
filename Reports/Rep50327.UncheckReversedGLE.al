namespace Masterways.Masterways;

using Microsoft.Finance.GeneralLedger.Ledger;

report 50327 "Uncheck Reversed GLE"
{
    ApplicationArea = All;
    Caption = 'Uncheck Reversed GLE';
    UsageCategory = ReportsAndAnalysis;
    Permissions = TableData "G/L Entry" = rmid;
    ProcessingOnly = true;

    dataset
    {
        dataitem(GLE; "G/L Entry")
        {
            DataItemTableView = where("Document No." = const('BRN23217'));

            column(DocumentNo; "Document No.")
            {
            }
            column(PostingDate; "Posting Date")
            {
            }
            column(Description; Description)
            {
            }

            trigger OnAfterGetRecord()
            begin
                Gle.Reversed := false;
                GLE."Reversed Entry No." := 0;
                GLE.Modify();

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
