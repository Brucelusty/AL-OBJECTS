namespace Masterways.Masterways;

using Microsoft.Finance.GeneralLedger.Reversal;

tableextension 50013 "Reverse EXT" extends "Reversal Entry"
{
    fields
    {
        field(52188423; "Reversal Reason"; Text[250])
        {
            Caption = 'Reason For Reversal';
            DataClassification = ToBeClassified;
        }
    }
}
