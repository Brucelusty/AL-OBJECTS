/// <summary>
/// TableExtension Customer Posting Group (ID 52188437) extends Record Customer Posting Group.
/// </summary>
tableextension 50012 "Customer Posting Group" extends "Customer Posting Group"
{
    fields
    {
        field(52188423; "Customer Type"; Enum "Customer Type Enum")
        {
            Caption = 'Customer Type ';
            DataClassification = ToBeClassified;
        }
        field(52188424; "Payables Account"; Code[20])
        {
            Caption = 'Payables Account';
            DataClassification = ToBeClassified;
        }
    }
}
