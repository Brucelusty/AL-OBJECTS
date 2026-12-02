tableextension 50009 "Team Member Cue ext" extends "Team Member Cue"
{
    fields
    {
        field(30; "Overtime - Application"; Integer)
        {
            Caption = 'Overtime Application';
            CalcFormula = count("HR Overtime Header" where(Status = const(Open),
                            "Created By" = field("User ID Filter")));
            FieldClass = FlowField;
        }
        field(31; "Transport Application"; Integer)
        {
            Caption = 'Transport Application';
            CalcFormula = count("HR Transport Application" where(Code = filter(<> '')));
            FieldClass = FlowField;
        }
        field(32; "Leave - Application"; Integer)
        {
            Caption = 'Leave - Application';
            CalcFormula = count("HR Leave Application." where(Status = const(New),
                                                               "Applicant User ID" = field("User ID Filter")));
            FieldClass = FlowField;
        }
        field(33; "Leave - Pending"; Integer)
        {
            Caption = 'Leave - Pending';
            CalcFormula = count("HR Leave Application." where(Status = const("Pending Approval"),
                                                               "Applicant User ID" = field("User ID Filter")));
            FieldClass = FlowField;
        }
        field(34; "Leave - Approved"; Integer)
        {
            Caption = 'Leave - Approved';
            CalcFormula = count("HR Leave Application." where(Status = const(Approved),
                                                               "Applicant User ID" = field("User ID Filter")));
            FieldClass = FlowField;
        }
        field(35; "Leave - Rejected"; Integer)
        {
            Caption = 'Leave - Rejected';
            CalcFormula = count("HR Leave Application." where(Status = const(Rejected),
                                                               "Applicant User ID" = field("User ID Filter")));
            FieldClass = FlowField;
        }
        field(36; "Salary Advance Application"; Integer)
        {
            Caption = 'Salary Advance - Application';
            CalcFormula = count("PR Salary Advance" where(Status = filter(open),
                                                               "Created By" = field("User ID Filter")));
            FieldClass = FlowField;
        }
    }
}
