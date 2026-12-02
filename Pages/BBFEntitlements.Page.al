Page 50488 "BBF Entitlements"
{
    PageType = List;
    SourceTable = "BBF Entitlement";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Code"; Rec.Code)
                {
                    ApplicationArea = Basic;
                }
                field(Entitlement; Rec.Entitlement)
                {
                    ApplicationArea = Basic;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = Basic;
                    Editable = true;
                }
                field(Amount; Rec.Amount)
                {
                    ApplicationArea = Basic;
                }
                field("Alt Amount"; Rec."Alt Amount")
                {
                    ApplicationArea = Basic;
                }

                field(MaxNo; Rec."Max No.")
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
