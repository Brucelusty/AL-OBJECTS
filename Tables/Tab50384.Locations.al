table 50384 Locations
{
    Caption = 'Location';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; Code; Code[10])
        {
            Caption = 'Location Code';
            DataClassification = CustomerContent;
        }
        field(2; Name; Text[50])
        {
            Caption = 'Location Name';
            DataClassification = CustomerContent;
        }
        field(3; SubcountyCode; Code[10])
        {
            Caption = 'Subcounty Code';
            TableRelation = Subcounty.Code;
            DataClassification = CustomerContent;
        }
        field(4; CountyCode; Code[10])
        {
            Caption = 'County Code';
            TableRelation = CountyPortal.Code;
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; Code)
        {
            Clustered = true;
        }
    }
}
