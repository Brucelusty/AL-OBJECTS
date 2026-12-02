page 50346 "HR Tranport Application Card"
{
    Caption = 'HR Tranport Application Card';
    PageType = Card;
    SourceTable = "HR Transport Application";

    layout
    {
        area(content)
        {
            group(General)
            {
                field("Code"; Rec."Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Code field.';
                }
                field("Employee No"; Rec."Employee No")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Employee No field.';
                }
                field("Employee Name"; Rec."Employee Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Employee Name field.';
                }
                field("Start Date"; Rec."Start Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Start Date field.';
                }
                field("End Date"; Rec."End Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the End Date field.';
                }
                field("Estimated Start Time"; Rec."Estimated Start Time")
                {
                    ApplicationArea = all;
                }
                field("Estimated End Time"; Rec."Estimated End Time")
                {
                    ApplicationArea = all;
                }
                field("Purpose "; Rec."Purpose")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Purpose  field.';
                }
                field(Vehicle; Rec.Vehicle)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Vehicle field.';
                }
            }
        }
    }
}
