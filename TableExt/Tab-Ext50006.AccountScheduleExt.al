tableextension 50006 "Account Schedule Ext" extends "Acc. Schedule Name"
{
    fields
    {
        field(52188423; "User Group Code"; Code[20])
        {
            Caption = 'User Group Code';
            DataClassification = ToBeClassified;
            TableRelation = "Security Group Member Buffer"."Security Group Code";
        }
    }
}
