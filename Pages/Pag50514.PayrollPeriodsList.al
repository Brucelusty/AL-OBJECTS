namespace Masterways.Masterways;

page 50514 "Payroll Periods List"
{
    ApplicationArea = All;
    Caption = 'Payroll Periods List';
    PageType = List;
    SourceTable = "Payroll Periods";
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field(Closed; Rec.Closed)
                {
                    ToolTip = 'Specifies the value of the Closed field.';
                }
                field("Closed By"; Rec."Closed By")
                {
                    ToolTip = 'Specifies the value of the Closed By field.';
                }
                field("Date Closed"; Rec."Date Closed")
                {
                    ToolTip = 'Specifies the value of the Date Closed field.';
                }
                field("Date Opened"; Rec."Date Opened")
                {
                    ToolTip = 'Specifies the value of the Period Name field.';
                }
                field("Opened By"; Rec."Opened By")
                {
                    ToolTip = 'Specifies the value of the Opened By field.';
                }
                field("Period Month"; Rec."Period Month")
                {
                    ToolTip = 'Specifies the value of the Period Month field.';
                }
                field("Period Name"; Rec."Period Name")
                {
                    ToolTip = 'Specifies the value of the Period Name field.';
                }
                field("Period Year"; Rec."Period Year")
                {
                    ToolTip = 'Specifies the value of the Period Year field.';
                }
            }
        }
    }
}
