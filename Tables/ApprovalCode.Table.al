Table 50279 "Approval Code"
{
    Caption = 'Approval Code';
    DrillDownPageID = "Approval Code";
    LookupPageID = "Approval Code";

    fields
    {
        field(1; "Code"; Code[20])
        {
            Caption = 'Code';
            NotBlank = true;
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(3; "Linked To Table Name"; Text[50])
        {
            Caption = 'Linked To Table Name';
        }
        field(4; "Linked To Table No."; Integer)
        {
            Caption = 'Linked To Table No.';

            trigger OnValidate()
            var
                AllObj: Record AllObj;
            begin
                AllObj.SetRange("Object Type", AllObj."Object Type"::Table);
                AllObj.SetRange("Object ID", "Linked To Table No.");

                if AllObj.FindFirst() then
                    "Linked To Table Name" := AllObj."Object Name"
                else
                    "Linked To Table Name" := '';
            end;
        }
    }

    keys
    {
        key(Key1; "Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }

}

