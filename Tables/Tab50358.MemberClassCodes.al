table 50358 "Member Class Codes"
{
    Caption = 'Member Class Codes';
    DataClassification = ToBeClassified;

    fields
    {

        field(1; "Member Class"; Code[20])
        {
            TableRelation = "Member Class";
        }
        field(2; "Member No."; code[20])
        { }
        field(3; Benevolent; Decimal)
        { }
        field(4; "Deposit Contribution"; Decimal)
        { }
        field(5; "Registration Fee"; Decimal)
        { }
        field(6; "Share Capital"; Decimal)
        { }
        field(7; NHIF; Decimal)
        { }
        field(8; "Inua Savings"; Decimal)
        { }
        field(9; "Junior Savings"; Decimal)
        { }
    }
    keys
    {
        key(PK; "Member Class", "Member No.")
        {
            Clustered = true;
        }
    }
}
