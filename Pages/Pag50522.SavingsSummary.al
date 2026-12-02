namespace Masterways.Masterways;

page 50522 "Savings Summary"
{
    ApplicationArea = All;
    Caption = 'Savings Summary';
    PageType = ListPart;
    SourceTable = "Savings Accounts";
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;


    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Product Name"; Rec."Product Name")
                {
                    ToolTip = 'Specifies the value of the Product Name field.', Comment = '%';
                }
                field("Balance (LCY)"; Rec."Balance (LCY)")
                {
                    ToolTip = 'Specifies the value of the Balance (LCY) field.', Comment = '%';
                }

            }
        }
    }
}
