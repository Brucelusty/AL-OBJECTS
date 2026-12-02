namespace Masterways.Masterways;
page 50536 "Reversal Reason"
{
    PageType = Card;
    SourceTable = "Reversal Reasons";
    Caption = 'Enter Reason for Reversal';
    ApplicationArea = All;


    layout
    {
        area(content)
        {
            group(Group)
            {
                field("Reason for Reversal"; ReversalReason)
                {
                    ApplicationArea = All;
                    ToolTip = 'Enter the Reversal Reason here.';
                }
            }
        }
    }

    actions
    {
        area(processing)
        {
            action("Confirm")
            {
                Caption = 'OK';
                ToolTip = 'Enter reasons for reversal.';
                Promoted = true;
                PromotedCategory = Process;
                trigger OnAction()
                begin
                    OKPressed := true;

                    CurrPage.Close;
                end;
            }
        }
    }

    var
        ReversalReason: Text[50];
        OKPressed: Boolean;

    procedure GetMeetingID(): Text[50]
    begin
        exit(ReversalReason);
    end;







}

