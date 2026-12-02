
/// <summary>
/// Table Property Codes (ID 52188536).
/// </summary>
Table 50111 "Member Property Codes"
{
    DrillDownPageID = "Property Codes";
    LookupPageID = "Property Codes";

    fields
    {
        field(1; Category; Code[100])
        {
        }
        field(2; "Member No."; Code[20])
        {
        }
        field(3; "Property Code"; Code[20])
        {
            TableRelation = "Property Codes";

        }
        field(4; Benevolent; Decimal)
        {
        }
        field(5; "Deposit Contribution"; Decimal)
        {
        }
        field(6; "Registration Fee"; Decimal)
        {
        }
        field(7; "Share Capital"; Decimal)
        {
        }
        field(8; NHIF; Decimal)
        {
        }
        field(9; "Inua Savings"; Decimal)
        { }
        field(10; "Junior Savings"; Decimal)
        { }
        field(11; "Pays Insurance"; Boolean)
        {
        }


    }

    keys
    {
        key(Key1; "Property Code", "Member No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }
}

