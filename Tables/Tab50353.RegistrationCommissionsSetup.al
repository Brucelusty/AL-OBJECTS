table 50353 "Registration Commissions Setup"
{
    Caption = 'Registration Commissions Setup';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Primary Key"; code[20])
        {
            Editable = false;
        }

        field(3; "Minimum No. Members"; Integer)
        {

        }
        field(4; "Minimum Reg. Fee"; Decimal)
        {

        }
        field(5; "Minimum Deposits"; Decimal)
        {

        }
        field(6; "Commission Amount"; Decimal)
        {

        }
        field(7; "Minimum Share Capital"; Decimal)
        {

        }
        field(8; "Commission Bank"; code[20])
        {
            TableRelation = "Bank Account";
        }


    }
    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}
