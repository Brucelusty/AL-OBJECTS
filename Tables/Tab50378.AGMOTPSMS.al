table 50378 "AGM OTP SMS"
{
    Caption = 'AGM OTP SMS';
    DataClassification = ToBeClassified;
    fields
    {
        field(1; "Member No"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(2; Source; Enum "SMS Source Enum")
        {
            DataClassification = ToBeClassified;
        }
        field(3; "Entry No."; Integer)
        {
            AutoIncrement = true;
            DataClassification = ToBeClassified;
            InitValue = 0;
        }
        field(4; "Member Name"; Text[80])
        {
            DataClassification = ToBeClassified;
        }
        field(5; "Phone No."; code[30])
        {
            DataClassification = ToBeClassified;
        }
        field(6; "SMS Message"; Text[250])
        {
            DataClassification = ToBeClassified;
        }
        field(7; Sent; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(8; "OTP Value"; Integer)
        {
            DataClassification = ToBeClassified;
        }
        field(9; "Meeting No"; code[20])
        {
            DataClassification = ToBeClassified;
        }

    }

    keys
    {
        key(PK; "Entry No.", "Member No")
        {
            Clustered = true;
        }
    }
}
