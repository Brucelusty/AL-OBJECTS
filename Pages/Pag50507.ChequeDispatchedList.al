page 50507 "Cheque Dispatched List"
{
    ApplicationArea = All;
    Caption = 'Cheque Dispatched List';
    PageType = List;
    SourceTable = "Cheque Dispatch";
    UsageCategory = Lists;
    CardPageId = "Cheque Dispatch Card";
    Editable = false;
    DeleteAllowed = false;
    InsertAllowed = false;
    DelayedInsert = false;
    SourceTableView = where(Status = filter(Dispatched));

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("No."; Rec."No.")
                {
                    ToolTip = 'Specifies the value of the No. field.';
                    Editable = false;
                }
                field("Payee Name"; Rec."Payee Name")
                {
                    ToolTip = 'Specifies the value of the Payee Name field.';
                }
                field("Dispatch Date"; Rec."Dispatch Date")
                {
                    ToolTip = 'Specifies the value of the Dispatch Date field.';
                }
                field(Purpose; Rec.Purpose)
                {
                    ToolTip = 'Specifies the value of the Purpose field.';
                }
                field(Status; Rec.Status)
                {
                    ToolTip = 'Specifies the value of the Status field.';
                }
            }
        }
    }

}
