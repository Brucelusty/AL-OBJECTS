/// <summary>
/// Page Employement Sector List (ID 52188928).
/// </summary>
page 50503 "Employement Sector List"
{
    ApplicationArea = All;
    Caption = 'Employement Sector List';
    PageType = List;
    SourceTable = "Employement Sectors";
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Code"; Rec."Code")
                {
                    ToolTip = 'Specifies the value of the Code field.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies the value of the Description field.';
                }
            }
        }
    }
}
