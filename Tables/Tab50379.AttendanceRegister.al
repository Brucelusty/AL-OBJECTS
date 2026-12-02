table 50379 "Attendance Register"
{
    Caption = 'Attendance Register';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Header No."; Code[20])
        {
            Caption = 'Header No.';
            TableRelation = "Meeting Attendance Header"."No.";

        }
        field(2; "Member No"; Code[20])
        {
            Caption = 'Member No';
            TableRelation = Members where("Member Status" = filter(Active | Inactive | Dormant));
            trigger OnValidate()
            var
                myInt: Integer;
                Mem: Record Members;
                SAct: Codeunit "Sacco Activities";
                OTPLines: Record "Meeting Attendance Lines";
            begin

                OTPLines.reset;
                OTPLines.SetRange("Header No.", Rec."Header No.");
                OTPLines.SetRange("Member No", Rec."Member No");
                if OTPLines.FindFirst() then begin
                    Mem.Reset();
                    Mem.SetRange("No.", "Member No");
                    if Mem.FindFirst() then begin
                        "Member Name" := Mem.Name;
                        "ID No." := Mem."ID No.";
                        "Mobile Phone No." := Mem."Mobile Phone No.";
                        "Regstration Date" := Mem."Registration Date";
                        Status := Mem."Member Status";
                        Rights();

                        "Defaulted Amount" := SAct.GetTotalArrears(Mem."No.");
                        if "Defaulted Amount" > 0 then "Is Defaulter" := true;
                    end;
                end else
                    Error('Member cannot be admitted without receiving an OTP');


            end;
        }
        field(3; "ID No."; Code[15])
        {

            trigger OnValidate()
            var
                myInt: Integer;
                Mem: Record Members;
            begin


                Mem.Reset();
                Mem.SetRange("ID No.", "ID No.");
                if Mem.FindFirst() then begin
                    "Member Name" := Mem.Name;
                    "Member No" := Mem."No.";
                    "Mobile Phone No." := Mem."Mobile Phone No.";
                    "Regstration Date" := Mem."Registration Date";
                    Status := Mem."Member Status";
                end;
            end;
        }
        field(4; "Member Name"; Text[100])
        {
            Caption = 'Member Name';
            Editable = false;
        }
        field(5; "Mobile Phone No."; Text[20])
        {
            Caption = 'Mobile Phone No.';
            Editable = false;
        }
        field(6; "Regstration Date"; Date)
        {
            Caption = 'Registration Date';
            Editable = false;
        }
        field(7; "FOSA Account"; Code[20])
        {
            Caption = 'FOSA Account';
            FieldClass = FlowField;
            CalcFormula = lookup("Savings Accounts"."No." where("Member No." = field("Member No"), "Product Category" = filter("Ordinary Savings")));
            Editable = false;
        }
        field(9; "Date Attended."; DateTime)
        {
            Editable = false;
        }
        field(10; "Captured By"; Code[100])
        {
            Editable = false;
        }
        field(11; "Is Defaulter"; Boolean)
        {
            Editable = false;
        }
        field(12; "Defaulted Amount"; Decimal)
        {
            Editable = false;
        }
        field(20; Attended; Boolean)
        {
            Caption = 'Attended';
        }
        field(21; "Ticket No."; Integer)
        {
            Caption = 'OTP';

            trigger OnValidate()
            var
                AGMOTP: Record "AGM OTP SMS";
            begin
                AGMOTP.Reset();
                AGMOTP.SetRange("Meeting No", "Header No.");
                AGMOTP.SetRange("Member No", "Member No");

                if AGMOTP.FindFirst() then begin
                    "Date Attended." := CurrentDateTime;
                    if "Ticket No." <> AGMOTP."OTP Value" then
                        Error('OTP is not a Match for the OTP sent to Member %1', AGMOTP."Member Name");
                end;
            end;
        }
        field(22; Status; Enum "Member Status Enum")
        {
            Caption = 'Status';
            Editable = false;
        }
        field(23; Reason; Text[100])
        {
            Caption = 'Reason For Attendance';
        }
    }
    keys
    {
        key(PK; "Header No.", "Member No")
        {
            Clustered = true;
        }
    }
    procedure Rights()
    var
        UserSetup: Record "User Setup";
    begin

        "Captured By" := userid;


        UserSetup.Get(UserId);
        // if not UserSetup."Capture AGM" thens
        //     ErrorInfo();
    end;

    procedure ErrorInfo()
    begin
        Error('You do not have rights to capture AGM attendance.');
    end;
}
