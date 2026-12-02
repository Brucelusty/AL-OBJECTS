Page 50317 "Sky SMS Messages"
{
    ApplicationArea = Basic;
    DeleteAllowed = false;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    PageType = List;
    SourceTable = "Sky SMS Messages";
    SourceTableView = sorting(date_created)
                      order(descending)
                      where(msg_category = filter(<> 'MOBILE_PIN'));
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(msgid; Rec.msg_id)
                {
                    ApplicationArea = Basic;
                }
                field(msgstatuscode; Rec.msg_status_code)
                {
                    ApplicationArea = Basic;
                }
                field(msgstatusdescription; Rec.msg_status_description)
                {
                    ApplicationArea = Basic;
                }
                field(sender; Rec.sender)
                {
                    ApplicationArea = Basic;
                }
                field(receiver; Rec.receiver)
                {
                    ApplicationArea = Basic;
                }
                field(msg; Rec.msg)
                {
                    ApplicationArea = Basic;
                }
                field(msgtype; Rec.msg_type)
                {
                    ApplicationArea = Basic;
                }
                field(msgpriority; Rec.msg_priority)
                {
                    ApplicationArea = Basic;
                }
                field(SMSDate; Rec."SMS Date")
                {
                    ApplicationArea = Basic;
                }
                field(AccountToCharge; Rec."Account To Charge")
                {
                    ApplicationArea = Basic;
                }
                field(Posted; Rec.Posted)
                {
                    ApplicationArea = Basic;
                }
                field(datecreated; Rec.date_created)
                {
                    ApplicationArea = Basic;
                }
                field(Finalized; Rec.Finalized)
                {
                    ApplicationArea = Basic;
                }
                field(InsufficientBalance; Rec."Insufficient Balance")
                {
                    ApplicationArea = Basic;
                }
            }
        }
    }

    actions
    {
    }
}

