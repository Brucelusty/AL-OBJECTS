namespace CentralDB.CentralDB;

page 50548 "Meeting Attendance Header Card"
{
    ApplicationArea = All;
    Caption = 'Meeting Attendance Header Card';
    PageType = Card;
    DeleteAllowed = false;
    SourceTable = "Meeting Attendance Header";

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("No."; Rec."No.")
                {
                    ToolTip = 'Specifies the value of the Code field.', Comment = '%';
                }
                field("Meeting Date"; Rec."Meeting Date")
                {
                    ToolTip = 'Specifies the value of the Meeting Date field.', Comment = '%';
                }
                field(Completed; Rec.Completed)
                {
                    ToolTip = 'Specifies the value of the Completed field.', Comment = '%';
                }
                field("Date Captured"; Rec."Date Captured")
                {
                    ToolTip = 'Specifies the value of the Date Captured field.', Comment = '%';
                }
                field("Date Entered"; Rec."Date Entered")
                {
                    ToolTip = 'Specifies the value of the Date Entered field.', Comment = '%';
                }
                field("Description "; Rec.Description)
                {
                    ToolTip = 'Specifies the value of the Description field.', Comment = '%';
                }
                field("Event Type"; Rec."Event Type")
                {

                }
                field(Count; Rec.Count)
                {
                    ToolTip = 'Specifies the value of the Count field.', Comment = '%';
                }
            }
            part(Control1000000012; "Meeting Attendance lines")
            {
                SubPageLink = "Header No." = field("No.");
            }

        }
    }
    actions
    {
        area(Reporting)
        {
            action("Mark As Completed")
            {
                ApplicationArea = All;
                Caption = 'Send OTP', comment = 'NLB="YourLanguageCaption"';
                Image = Report;
                Promoted = true;
                PromotedCategory = Report;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    Members: Record "Meeting Attendance Lines";
                    Sky: Codeunit "Sky MBanking";
                    MemberActivities: Codeunit "Member Activities";
                    Msg: Text;
                    SMSSource: Enum "SMS Source Enum";
                    SaccoSetup: Record "Sacco Setup";
                    AGMOTP: Record "AGM OTP SMS";
                    Attendees: Record "Meeting Attendance Lines";
                    OTP: Integer;
                    SmsDispatcher: Codeunit SMSDispatcher;
                begin
                    SaccoSetup.Get();
                    Attendees.Reset();
                    Attendees.SetRange("Header No.", Rec."No.");
                    Attendees.SetCurrentKey("Member No");
                    Attendees.SetAscending("Member No", true);
                    if Attendees.FindFirst() then begin
                        repeat

                            OTP := 1000 + Random(9000);
                            Msg := 'Dear ' + Sky.FirstName(Attendees."Member Name") + ',' + SaccoSetup."AGM Msg" + 'Your OTP is' + ' ' + Format(OTP) + '.';
                            SmsDispatcher.SendInstantSMS(SMSSource::PIN, Attendees."Mobile Phone No.", Msg, '', Attendees."Member No", FALSE, 205, FALSE);

                            //insert in AGM Log Table
                            AGMOTP.Init();
                            AGMOTP."Member No" := Attendees."Member No";
                            AGMOTP."Member Name" := Attendees."Member Name";
                            AGMOTP."Phone No." := Attendees."Mobile Phone No.";
                            AGMOTP.Source := SMSSource::AGM;
                            AGMOTP."SMS Message" := Msg;
                            AGMOTP."OTP Value" := OTP;
                            AGMOTP.Sent := True;
                            AGMOTP."Meeting No" := Rec."No.";
                            AGMOTP.Insert();

                            Attendees.Attended := true;
                            Attendees.Modify();
                        until Attendees.Next() = 0;

                    end;




                    Rec.Completed := true;
                    Rec.Modify();

                    Message('Effected');
                end;
            }

            action("Get Members")
            {
                ApplicationArea = All;
                Caption = 'Get Active Members', comment = 'NLB="YourLanguageCaption"';
                Image = Report;
                Promoted = true;
                PromotedCategory = Report;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    Members: Record Members;
                    Attendees: Record "Meeting Attendance Lines";
                begin
                    Attendees.Reset();
                    Attendees.SetRange("Header No.", Rec."No.");
                    if Attendees.FindFirst() then Attendees.DeleteAll();

                    Members.Reset();
                    Members.SetFilter("Member Status", '%1|%2|%3', Members."Member Status"::Active, Members."Member Status"::Inactive, Members."Member Status"::Dormant);
                    if Members.FindFirst() then begin
                        repeat
                            Attendees.Init();
                            Attendees."Header No." := Rec."No.";
                            Attendees."Member No" := Members."No.";
                            Attendees."ID No." := Members."ID No.";
                            Attendees."Member Name" := Members.Name;
                            Attendees."Mobile Phone No." := Members."Mobile Phone No.";
                            Attendees.Status := Members."Member Status";
                            Attendees."Regstration Date" := Members."Registration Date";
                            Attendees.Insert();
                        until Members.Next() = 0;
                    end
                end;
            }
            action(ShareCapital)
            {
                ApplicationArea = All;
                Caption = 'Get Members With Share Capital Balance', comment = 'NLB="YourLanguageCaption"';
                Image = Report;
                Promoted = true;
                PromotedCategory = Report;
                PromotedIsBig = true;
                Visible = false;

                trigger onaction()
                var
                    Attendees: Record "Meeting Attendance Lines";
                begin
                    Attendees.Reset();
                    Attendees.SetRange("Header No.", Rec."No.");
                    if Attendees.FindFirst() then Attendees.DeleteAll();
                    CheckMinimumShares();
                end;

            }

        }
    }

    trigger OnAfterGetRecord()
    var
        myInt: Integer;
    begin
        if Rec.Completed then
            CurrPage.Editable := false;
    end;

    trigger OnAfterGetCurrRecord()
    var
        myInt: Integer;
    begin
        if Rec.Completed then
            CurrPage.Editable := false;
    end;

    local procedure CheckMinimumShares()
    var
        Shares: Record "Savings Accounts";
        Attendees: Record "Meeting Attendance Lines";
        ProductSetup: Record "Product Setup";
        Members: Record Members;
    begin
        Shares.Reset();
        Shares.SetRange("Product Category", Shares."Product Category"::"Share Capital");
        Shares.SetAutoCalcFields("Balance (LCY)");

        if Shares.FindSet() then
            repeat
                if ProductSetup.Get(Shares."Product Type") then
                    if Shares."Balance (LCY)" < ProductSetup."Mandatory Contribution" then
                        if Members.Get(Shares."Member No.") then begin
                            Attendees.Init();
                            Attendees."Header No." := Rec."No.";
                            Attendees."Member No" := Shares."Member No.";
                            Attendees."ID No." := Members."ID No.";
                            Attendees."Member Name" := Members.Name;
                            Attendees."Mobile Phone No." := Members."Mobile Phone No.";
                            Attendees.Status := Members."Member Status";
                            Attendees."Regstration Date" := Members."Registration Date";
                            Attendees.Insert();
                        end;
            until Shares.Next() = 0;
    end;
}

