table 50364 "Reversal Reasons"
{
    Caption = 'Reversal Reasons';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = '';
            AutoIncrement = true;
        }
        Field(2; "Reversed By"; code[60])
        {

        }
        field(3; "Reversal Date"; date)
        {

        }
        field(4; "Reversal Reason"; text[250])
        {

        }

    }
    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
    }
}
