page 50506 "Cheque Dispatch List"
{
    ApplicationArea = All;
    Caption = 'Cheque Dispatch List';
    PageType = List;
    CardPageId = "Cheque Dispatch Card";
    SourceTable = "Cheque Dispatch";
    UsageCategory = Lists;
    SourceTableView = where(Status = filter(<> Dispatched));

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
