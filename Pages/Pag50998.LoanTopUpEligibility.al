page 50998 "Loan Top-Up Eligibility"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Loan Top-Up Eligibility";
    Caption = 'Eligible Loan Top-Ups';
    Editable = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ModifyAllowed = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Loan No."; Rec."Loan No.")
                {
                    ToolTip = 'Specifies the eligible loan.';
                }
                field("Member No."; Rec."Member No.")
                {
                    ToolTip = 'Specifies the eligible member.';
                }
                field("Member Name"; Rec."Member Name")
                {
                    ToolTip = 'Specifies the member name.';
                }
                field("Mobile Phone No."; Rec."Mobile Phone No.")
                {
                    ToolTip = 'Specifies the member mobile phone number.';
                }
                field("Loan Product Type Name"; Rec."Loan Product Type Name")
                {
                    ToolTip = 'Specifies the loan product.';
                }
                field("Approved Amount"; Rec."Approved Amount") { }
                field("Outstanding Principal"; Rec."Outstanding Principal") { }
                field("Outstanding Balance"; Rec."Outstanding Balance") { }
                field("Principal Repaid Pct"; Rec."Principal Repaid Pct") { }
                field("Interest Paid Pct"; Rec."Interest Paid Pct") { }
                field("Eligibility Date"; Rec."Eligibility Date") { }
                field("Send SMS"; Rec."Send SMS")
                {
                    ToolTip = 'Tick to send an eligibility SMS to this member.';

                    trigger OnValidate()
                    var
                        EligibilityMgmt: Codeunit "Loan Top-Up Eligibility Mgmt";
                    begin
                        if not Rec."Send SMS" then
                            exit;
                        if EligibilityMgmt.SendEligibilitySMS(Rec) then
                            Message('Eligibility SMS sent to member %1.', Rec."Member Name")
                        else begin
                            Rec."Send SMS" := false;
                            Rec.Modify(true);
                            Error('A valid member mobile phone number was not found.');
                        end;
                    end;
                }
                field("SMS Sent"; Rec."SMS Sent") { }
                field("SMS Sent At"; Rec."SMS Sent At") { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Refresh)
            {
                ApplicationArea = All;
                Caption = 'Refresh Eligible Loans';
                Image = Refresh;
                ToolTip = 'Refresh the eligible loan top-up list.';

                trigger OnAction()
                var
                    EligibilityMgmt: Codeunit "Loan Top-Up Eligibility Mgmt";
                begin
                    EligibilityMgmt.RefreshEligibility();
                    CurrPage.Update(false);
                end;
            }
            action(OpenMember)
            {
                ApplicationArea = All;
                Caption = 'Open Member';
                Image = Customer;

                trigger OnAction()
                var
                    Member: Record Members;
                begin
                    if Member.Get(Rec."Member No.") then
                        Page.Run(Page::"Member Card", Member);
                end;
            }
            action(OpenLoan)
            {
                ApplicationArea = All;
                Caption = 'Open Loan';
                Image = Document;

                trigger OnAction()
                var
                    Loan: Record Loans;
                begin
                    if Loan.Get(Rec."Loan No.") then
                        Page.Run(Page::"Loan Posted Card", Loan);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        EligibilityMgmt: Codeunit "Loan Top-Up Eligibility Mgmt";
    begin
        EligibilityMgmt.RefreshEligibility();
    end;
}
