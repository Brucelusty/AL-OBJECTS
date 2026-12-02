table 50383 "CountyPortal"
{
    Caption = 'County';
    DataClassification = ToBeClassified;
    //LookupPageId = County;
    //DrillDownPageId = County;

    fields
    {
        field(1; Code; Code[10])
        {
            Caption = 'County Code';
            DataClassification = CustomerContent;
        }
        field(2; Name; Text[50])
        {
            Caption = 'County Name';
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
