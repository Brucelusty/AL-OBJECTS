/// <summary>
/// Table Employement Sectors (ID 52188779).
/// </summary>
table 50354 "Employement Sectors"
{
    Caption = 'Employement Sectors';
    DataClassification = ToBeClassified;
    DrillDownPageId = 50503;
    LookupPageId = 50503;

    fields
    {
        field(1; "Code"; Code[10])
        {
            Caption = 'Code';
        }
        field(2; Description; Text[30])
        {
            Caption = 'Description';
        }
    }
    keys
    {
        key(PK; "Code", Description)
        {
            Clustered = true;
        }
    }
}
