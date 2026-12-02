pageextension 50046 "Self Service ext" extends "Team Member Activities"
{
    layout
    {
        addbefore("Current Time Sheet")
        {

            cuegroup("Employee Overtime")
            {
                Caption = 'Overtime Application';
                field("Overtime Applications"; Rec."Overtime - Application")
                {
                    //TableRelation = "HR Overtime Header" where(Status = const(Open));
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "HR Overtime List";
                    ToolTip = 'Specifies the number of overtime hours currently applied';
                }
            }
        }
    }
}
