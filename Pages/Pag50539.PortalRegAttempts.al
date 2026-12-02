page 50539 "Portal Reg. Attempts"
{
    ApplicationArea = All;
    Caption = 'Portal Registration Attempts';
    PageType = List;
    DelayedInsert = false;
    DeleteAllowed = false;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    SourceTable = "Portal Registration Attempt";
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Access Key"; Rec."Access Key")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Access Key field.', Comment = '%';
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Name field.', Comment = '%';
                }
                field("Phone No."; Rec."Phone No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Phone No. field.', Comment = '%';
                }
                field("E-mail"; Rec."E-mail")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the E-mail field.', Comment = '%';
                }
                field("Member Type"; Rec."Member Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Member Type field.', Comment = '%';
                }
                field("Date"; Rec."Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Date field.', Comment = '%';
                }
                field(OTP; Rec.OTP)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the OTP field.', Comment = '%';
                }
                field("Nature of Business"; Rec."Nature of Business")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Nature of Business field.', Comment = '%';
                }
                field("Type Of Organization"; Rec."Type Of Organization")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Type Of Organization field.', Comment = '%';
                }

            }
        }
    }
}
