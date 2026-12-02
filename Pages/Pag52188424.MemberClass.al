page 50587 "Member Class"
{
    ApplicationArea = All;
    Caption = 'Member Class';
    PageType = List;
    SourceTable = "Member Class";
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Code"; Rec."Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Code field.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Description field.';
                }
                field("Is Client"; Rec."Is Client")
                { }
            }
        }
    }
}
