table 50386 "Unit Designation"
{
    Caption = 'Unit Designation';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; Designation; Text[100])
        {
            Caption = 'Designation';
        }
    }
    keys
    {
        key(PK; Designation)
        {
            Clustered = true;
        }
    }
}
