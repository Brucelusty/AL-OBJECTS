namespace Masterways.Masterways;

page 50532 "G/L Receipts"
{
    Caption = 'G/L Receipts';
    ApplicationArea = Basic;
    CardPageID = "G/L Receipt Card";
    DeleteAllowed = false;
    Editable = false;
    PageType = List;
    SourceTable = "Receipt Header";
    UsageCategory = Lists;
    SourceTableView = where(Posted = const(false), "Customer Type" = filter(Customer | "G/L Account"));

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(No; Rec."No.")
                {
                    ApplicationArea = Basic;
                }
                field(PostingDate; Rec."Posting Date")
                {
                    ApplicationArea = Basic;
                }
                field(Cashier; Rec.Cashier)
                {
                    ApplicationArea = Basic;
                }
                field(DatePosted; Rec."Date Posted")
                {
                    ApplicationArea = Basic;
                }
                field(Posted; Rec.Posted)
                {
                    ApplicationArea = Basic;
                }
                field(AmountRecieved; Rec."Amount Recieved")
                {
                    ApplicationArea = Basic;
                }
                field("Cheque No."; Rec."Cheque No.")
                {
                    ApplicationArea = Basic;
                }

            }
        }
    }

    actions
    {
    }
    trigger OnOPenPage()
    var
        myInt: Integer;
    begin
        Rec.SetRange(Cashier, UserId);
    end;
}
