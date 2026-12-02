table 50943 "Loan Insurance Upload"
{
    Caption = 'Loan Insurance Upload';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Batch No."; Code[20])
        {
            Caption = 'Batch No.';
        }

        field(2; "Loan No."; Code[20])
        {
            Caption = 'Loan No.';
        }

        field(3; "Member No."; Code[20])
        {
            Caption = 'Member No.';
        }

        field(4; "Excel Outstanding Balance"; Decimal)
        {
            Caption = 'Excel Outstanding Balance';
        }

        field(5; "System Outstanding Balance"; Decimal)
        {
            Caption = 'System Outstanding Balance';
            Editable = false;
        }

        field(6; "Insurance Amount"; Decimal)
        {
            Caption = 'Insurance Amount';
            Editable = false;
        }

        field(7; Processed; Boolean)
        {
            Caption = 'Processed';
            Editable = false;
        }

        field(8; "Error Message"; Text[250])
        {
            Caption = 'Error Message';
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Batch No.", "Loan No.")
        {
            Clustered = true;
        }
    }
}