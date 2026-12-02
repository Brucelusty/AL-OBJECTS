Page 50392 "IBT Lines"
{
    PageType = ListPart;
    SourceTable = "IBT Lines";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(Date; Rec.Date)
                {
                    ApplicationArea = Basic;
                }
                field(PayMode; Rec."Pay Mode")
                {
                    ApplicationArea = Basic;
                }
                field(RecievingAccount; Rec."Recieving Account")
                {
                    ApplicationArea = Basic;
                }
                field(RecievingAccountName; Rec."Recieving Account Name")
                {
                    ApplicationArea = Basic;
                }
                field(RecievinAccountCurrencyCode; Rec."Recievin Account Currency Code")
                {
                    ApplicationArea = Basic;
                }
                field(RecievingAccountBalance; Rec."Recieving Account Balance")
                {
                    ApplicationArea = Basic;
                }
                field(ReceivinAccountBalanceLCY; Rec."Receivin Account Balance (LCY)")
                {
                    ApplicationArea = Basic;
                }
                field(RecievingAccountBankNo; Rec."Recieving Account Bank No.")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(AmounttoReceive; Rec."Amount to Receive")
                {
                    ApplicationArea = Basic;
                }
                field(AmounttoReceiveLCY; Rec."Amount to Receive (LCY)")
                {
                    ApplicationArea = Basic;
                }
                field(ExchangeRate; Rec."Exchange Rate")
                {
                    ApplicationArea = Basic;
                }
                field(ExternalDocNo; Rec."External Doc No.")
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

