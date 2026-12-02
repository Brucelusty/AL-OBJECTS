table 50387 "Relationship Types"
{
    Caption = 'Relationship Types';
    DataClassification = ToBeClassified;
    //LookupPageId = "Relationship Types";

    fields
    {
        field(1; RelationshipCode; Code[30])
        {
            Caption = 'RelationshipCode';
        }
        field(2; Description; Text[30])
        {
            Caption = 'Description';
        }
    }
    keys
    {
        key(PK; RelationshipCode)
        {
            Clustered = true;
        }
    }
}
