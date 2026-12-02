table 50382 SubCounty
{
    Caption = 'Subcounty';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; Code; Code[10])
        {
            Caption = 'Subcounty Code';
            DataClassification = CustomerContent;
        }
        field(2; Name; Text[50])
        {
            Caption = 'Subcounty Name';
            DataClassification = CustomerContent;
        }
        field(3; CountyCode; Code[10])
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