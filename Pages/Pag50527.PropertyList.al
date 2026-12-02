namespace Masterways.Masterways;

page 50527 "Property List"
{
    ApplicationArea = All;
    Caption = 'Property List';
    PageType = List;
    SourceTable = "Property Codes";
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Code"; Rec."Code")
                {
                    ToolTip = 'Specifies the value of the Code field.', Comment = '%';
                }
            }
        }
    }
}
