page 50439 "Self Service"
{
    Caption = 'Self Service';
    PageType = CardPart;
    SourceTable = "Team Member Cue";

    layout
    {
        area(content)
        {
            cuegroup("Employee Overtime")
            {
                Caption = 'Overtime Application';
                field("Overtime Applications"; Rec."Overtime - Application")
                {
                    ApplicationArea = Basic, Suite;
                    Visible = false;
                    DrillDownPageID = "HR Overtime List";
                    ToolTip = 'Specifies the number of overtime hours currently applied';
                }

            }
            cuegroup("Mid-Month Salary")
            {
                Caption = 'Salary Advance Application';
                field("Salary Advance Application"; Rec."Salary Advance Application")
                {
                    ApplicationArea = Basic, Suite;
                    DrillDownPageID = "PR Salary Advance List";
                    ToolTip = 'Specifies the number of salary Advance currently applied';
                }
            }
            cuegroup("Transport Application")
            {
                Caption = 'Transport Application';
                field("Transport Applications"; Rec."Transport Application")
                {
                    ApplicationArea = Basic, Suite;
                    Visible = false;
                    DrillDownPageID = "HR Trasport Application List";

                }
            }
            cuegroup(Leave)
            {
                field(LeaveApplication; Rec."Leave - Application")
                {
                    ApplicationArea = Basic;
                    DrillDownPageID = "HR Leave Applications List";
                    LookupPageID = "HR Leave Applications List";
                }
                field(LeavePending; Rec."Leave - Pending")
                {
                    ApplicationArea = Basic;
                    DrillDownPageID = "HR Leave Applications List";
                    LookupPageID = "HR Leave Applications List";
                }
                field(LeaveApproved; Rec."Leave - Approved")
                {
                    ApplicationArea = Basic;
                    DrillDownPageID = "HR Leave Applications List";
                    LookupPageID = "HR Leave Applications List";
                }
                field(LeaveRejected; Rec."Leave - Rejected")
                {
                    ApplicationArea = Basic;
                    DrillDownPageID = "HR Leave Applications List";
                    LookupPageID = "HR Leave Applications List";
                }
            }

        }
    }



    actions
    {
        area(Processing)
        {

            action("Leave Planner")
            {
                ApplicationArea = Basic;
                Image = Account;
                RunObject = page "HR Leave Planner List";
            }
            action("Leave Balances")
            {
                ApplicationArea = Basic;
                Image = Account;
                trigger OnAction()
                var
                    Employee: Record Employee;
                begin
                    Employee.Reset();
                    Employee.SetRange("Supervisor Code", UserId);
                    if Employee.FindFirst() then begin
                        Report.Run(Report::"HR Leave Balances", true, false, Employee);
                    end;
                end;
            }

            action("Staff Payslip")
            {
                ApplicationArea = Basic;
                Image = Account;
                trigger OnAction()
                var
                    Employee: Record Employee;
                begin
                    Employee.Reset();
                    Employee.SetRange("User ID", UserId);
                    if Employee.FindFirst() then begin
                        Report.Run(Report::"Staff Payslip", true, false, Employee);
                    end;
                end;
            }
            action("P9 Report")
            {
                ApplicationArea = Basic;
                Image = Account;
                Visible = false;
                trigger OnAction()
                var
                    Employee: Record Employee;
                begin
                    Employee.Reset();
                    Employee.SetRange("User ID", UserId);
                    if Employee.FindFirst() then begin
                        Report.Run(Report::"P9 Report", true, false, Employee);
                    end;
                end;
            }

            action("New P9 Report")
            {
                ApplicationArea = Basic;
                Image = Accounts;
                Caption = 'P9 Report';
                trigger OnAction()
                var
                    Employee: Record Employee;
                begin
                    Employee.Reset();
                    Employee.SetRange("User ID", UserId);
                    if Employee.FindFirst() then begin
                        Report.Run(Report::"P9 AA", true, false, Employee);
                    end;
                end;
            }

            action("ClockIn/Out")
            {
                ApplicationArea = Basic;
                image = Timesheet;
                Visible = false;

                RunObject = page "Clock In/Out List";

            }
        }
    }
}
