report 50400 "Update Member Changes Approval"
{
    Caption = 'Update Member Changes Approval';
    ProcessingOnly = true;
    UsageCategory = Administration;
    ApplicationArea = All;

    dataset
    {
        dataitem("Member Changes"; "Member Changes")
        {
            DataItemTableView = sorting(Code);

            trigger OnPreDataItem()
            begin

                "Member Changes".SetRange("Entered By", 'MSL\MERCY');
                "Member Changes".SetRange("Approval Status", "Member Changes"."Approval Status"::Pending);
            end;

            trigger OnAfterGetRecord()
            begin

                "Approval Status" := "Approval Status"::Approved;
                Modify(true);

                UpdatedCount += 1;
            end;

            trigger OnPostDataItem()
            begin
                Message('Processing complete. %1 member change record(s) updated to Approved.', UpdatedCount);
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    label(InfoLabel)
                    {
                        ApplicationArea = All;
                        Caption = 'This report will update all Pending member changes entered by MSL\MERCY to Approved.';
                    }
                }
            }
        }
    }

    var
        UpdatedCount: Integer;
}