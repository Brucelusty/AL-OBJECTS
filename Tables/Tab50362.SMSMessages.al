table 50362 SMSMessages
{
    Caption = 'SMSMessages';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; originator_id; Guid)
        {
        }
        field(2; "Partner ID"; Integer)
        {
        }
        field(3; "Message ID"; Integer)
        {
        }
        field(4; Message; Text[1000])
        {
        }
        field(5; date_created; DateTime)
        {
        }
        field(6; "Status"; Option)
        {
            OptionMembers = Pending,Sent,Failed,"Pending Verification","Sent To Server";
        }
        field(7; Mobile; code[15])
        {
        }
        field(8; "SMS ID"; Integer)
        {
        }
        field(9; Shortcode; code[20])
        {
        }
        field(10; "Date Sent"; Date)
        {
        }
        field(11; "API Key"; code[60])
        {
        }


    }
    keys
    {
        key(Key1; originator_id)
        {
            Clustered = true;
        }
        key(key2; date_created)
        {
        }
    }
}
