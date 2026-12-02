table 50998 "Loan Top-Up Eligibility"
{
    Caption = 'Loan Top-Up Eligibility';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Loan No."; Code[20])
        {
            Caption = 'Loan No.';
            TableRelation = Loans."Loan No.";
        }
        field(2; "Member No."; Code[20])
        {
            Caption = 'Member No.';
            TableRelation = Members."No.";
        }
        field(3; "Member Name"; Text[100])
        {
            Caption = 'Member Name';
        }
        field(4; "Mobile Phone No."; Text[50])
        {
            Caption = 'Mobile Phone No.';
        }
        field(5; "Loan Product Type"; Code[20])
        {
            Caption = 'Loan Product Type';
        }
        field(6; "Loan Product Type Name"; Text[100])
        {
            Caption = 'Loan Product';
        }
        field(7; "Approved Amount"; Decimal)
        {
            Caption = 'Approved Amount';
            DecimalPlaces = 2 : 2;
        }
        field(8; "Outstanding Principal"; Decimal)
        {
            Caption = 'Outstanding Principal';
            DecimalPlaces = 2 : 2;
        }
        field(9; "Outstanding Balance"; Decimal)
        {
            Caption = 'Outstanding Balance';
            DecimalPlaces = 2 : 2;
        }
        field(10; "Principal Repaid Pct"; Decimal)
        {
            Caption = 'Principal Repaid %';
            DecimalPlaces = 2 : 2;
        }
        field(11; "Interest Paid Pct"; Decimal)
        {
            Caption = 'Interest Paid %';
            DecimalPlaces = 2 : 2;
        }
        field(12; "Eligibility Date"; Date)
        {
            Caption = 'Eligibility Date';
        }
        field(13; "Send SMS"; Boolean)
        {
            Caption = 'Send SMS';
        }
        field(14; "SMS Sent"; Boolean)
        {
            Caption = 'SMS Sent';
            Editable = false;
        }
        field(15; "SMS Sent At"; DateTime)
        {
            Caption = 'SMS Sent At';
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Loan No.")
        {
            Clustered = true;
        }
    }
}
