table 50385 "Unit Stations"
{
    Caption = 'Unit Stations';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; Station; Text[100])
        {
            Caption = 'Station';
        }
        field(2; Employer; Code[30])
        {
            Caption = 'Employer';
            TableRelation = Customer where(Type = filter(Checkoff));
        }

    }
    keys
    {
        key(PK; Station, Employer)
        {
            Clustered = true;
        }
    }
}
