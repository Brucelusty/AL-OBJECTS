tableextension 50005 "Fixed Assets" extends "Fixed Asset"
{
    fields
    {
        field(52188423; Custodian; Text[200])
        {
            Caption = 'Custodian';
            DataClassification = ToBeClassified;
        }
        field(52188424; "Year of Purchase"; Date)
        {
            Caption = 'Year of Purchase';
            DataClassification = ToBeClassified;
        }
        field(52188425; "Depart. / Section"; Code[200])
        {
            DataClassification = ToBeClassified;
        }
        field(52188426; "Acquisition Cost"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(52188427; "Asset Type"; Option)
        {
            OptionMembers = Owned,Leased;
        }

        field(52188433; "Active Life Time"; Integer)
        {

        }

    }
}
