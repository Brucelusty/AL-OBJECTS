table 50357 "Property Codes"
{
    Caption = 'Property Codes';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Code"; code[50])
        {
            Caption = '';
        }
        field(2; Description; Text[50])
        {

        }
    }
    keys
    {
        key(PK; "code")
        {
            Clustered = true;
        }
    }
}
