Page 50316 "Sky Mobile Transactions"
{
    ApplicationArea = Basic;
    DeleteAllowed = false;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    PageType = List;
    SourceTable = "Sky Transactions.";
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = Basic;
                }
                field(TransactionID; Rec."Transaction ID")
                {
                    ApplicationArea = Basic;
                }
                field(TransactionDate; Rec."Transaction Date")
                {
                    ApplicationArea = Basic;
                }
                field(TransactionTime; Rec."Transaction Time")
                {
                    ApplicationArea = Basic;
                }
                field(MemberAccount; Rec."Member Account")
                {
                    ApplicationArea = Basic;
                }
                field(TransactionType; Rec."Transaction Type")
                {
                    ApplicationArea = Basic;
                }
                field(TransactionName; Rec."Transaction Name")
                {
                    ApplicationArea = Basic;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = Basic;
                }
                field(Amount; Rec.Amount)
                {
                    ApplicationArea = Basic;
                }
                field(NeedsChange; Rec."Needs Change")
                {
                    ApplicationArea = Basic;
                }
                field(Remarks; Rec.Remarks)
                {
                    ApplicationArea = Basic;
                }
                field(Posted; Rec.Posted)
                {
                    ApplicationArea = Basic;
                }
                field(Keyword; Rec.Keyword)
                {
                    ApplicationArea = Basic;
                }
                field(PaybillMemberID; Rec."Paybill Member ID")
                {
                    ApplicationArea = Basic;
                }
                field(DatePosted; Rec."Date Posted")
                {
                    ApplicationArea = Basic;
                }
                field(TimePosted; Rec."Time Posted")
                {
                    ApplicationArea = Basic;
                }
                field(PostedBy; Rec."Posted By")
                {
                    ApplicationArea = Basic;
                }
                field(OldTransactionDate; Rec."Old Transaction Date")
                {
                    ApplicationArea = Basic;
                }
                field(Reversed; Rec.Reversed)
                {
                    ApplicationArea = Basic;
                }
                field(DateReversed; Rec."Date Reversed")
                {
                    ApplicationArea = Basic;
                }
                field(TimeReversed; Rec."Time Reversed")
                {
                    ApplicationArea = Basic;
                }
                field(ReversedBy; Rec."Reversed By")
                {
                    ApplicationArea = Basic;
                }
                field(ReversalID; Rec."Reversal ID")
                {
                    ApplicationArea = Basic;
                }
                field(SessionID; Rec."Session ID")
                {
                    ApplicationArea = Basic;
                }
                field(LoanNo; Rec."Loan No.")
                {
                    ApplicationArea = Basic;
                }
                field(VendorCommission; Rec."Vendor Commission")
                {
                    ApplicationArea = Basic;
                }
                field(SaccoFee; Rec."Sacco Fee")
                {
                    ApplicationArea = Basic;
                }
                field(MobileNo; Rec."Mobile No.")
                {
                    ApplicationArea = Basic;
                }
                field(StatementMaxRows; Rec."Statement Max Rows")
                {
                    ApplicationArea = Basic;
                }
                field(StatementStartDate; Rec."Statement Start Date")
                {
                    ApplicationArea = Basic;
                }
                field(StatementEndDate; Rec."Statement End Date")
                {
                    ApplicationArea = Basic;
                }
                field(AccounttoCheck; Rec."Account to Check")
                {
                    ApplicationArea = Basic;
                }
                field(ChangedBy; Rec."Changed By")
                {
                    ApplicationArea = Basic;
                }
                field(DateChanged; Rec."Date Changed")
                {
                    ApplicationArea = Basic;
                }
            }
        }
    }

    actions
    {
        area(processing)
        {

            action("Update Paybill")
            {
                ApplicationArea = Basic;
                RunObject = Page "Sky Update Paybill ID";
                RunPageLink = "Entry No." = field("Entry No.");
            }


            action("Corect Transactions")
            {
                ApplicationArea = Basic;

                trigger OnAction()
                var
                    StatusChangePermissions: Record "Sky Permissions";
                    MobileWithdrawalsBuffer: Record "Mobile Withdrawal Buffer";
                    MTRans: Codeunit "Sky MBanking";
                begin
                    StatusChangePermissions.Reset;
                    StatusChangePermissions.SetRange("User ID", UserId);
                    StatusChangePermissions.SetRange("Update Paybill Transaction", true);
                    if not StatusChangePermissions.FindFirst then
                        Error('You do not have the following permission: "Update Paybill Transaction"');

                    //        TestField(Posted, false);
                    if Confirm('Are you sure you want to correct this mpesa withdrawal?') then begin
                        Rec.TestField(Amount, 0);
                        //MARK BUFFER AS POSTED
                        MobileWithdrawalsBuffer.Reset;
                        MobileWithdrawalsBuffer.SetRange(MobileWithdrawalsBuffer."Reference No", Rec."Entry No.");
                        MobileWithdrawalsBuffer.SetRange(MobileWithdrawalsBuffer.Source, MobileWithdrawalsBuffer.Source::"M-PESA");
                        MobileWithdrawalsBuffer.SetRange(MobileWithdrawalsBuffer."Account No", Rec."Member Account");
                        if MobileWithdrawalsBuffer.Find('-') then begin
                            Rec.Amount := MobileWithdrawalsBuffer.Amount;
                            Rec.SkipCharge := true;
                            Rec.Posted := false;
                            Rec.Modify();
                            Message('updated');
                        end;
                    end;
                end;
            }
            action("Mark As Needs Change")
            {
                ApplicationArea = Basic;

                trigger OnAction()
                var
                    StatusChangePermissions: Record "Sky Permissions";
                begin
                    StatusChangePermissions.Reset;
                    StatusChangePermissions.SetRange("User ID", UserId);
                    StatusChangePermissions.SetRange("Update Paybill Transaction", true);
                    if not StatusChangePermissions.FindFirst then
                        Error('You do not have the following permission: "Update Paybill Transaction"');

                    Rec.TestField(Posted, false);
                    if Confirm('Are you sure you want to mark/unmark this transaction as needs change?') then begin

                        if Rec."Needs Change" then
                            Rec."Needs Change" := false
                        else
                            Rec."Needs Change" := true;
                        Rec.Modify;
                    end;
                end;
            }
            action("Update Loan Accounts")
            {
                ApplicationArea = Basic;

                trigger OnAction()
                var
                    StatusChangePermissions: Record "Sky Permissions";
                    SKy: Codeunit "Sky MBanking";
                begin
                    StatusChangePermissions.Reset;
                    StatusChangePermissions.SetRange("User ID", UserId);
                    StatusChangePermissions.SetRange("Update Paybill Transaction", true);
                    if not StatusChangePermissions.FindFirst then
                        Error('You do not have the following permission: "Update Paybill Transaction"');

                    Rec.TestField(Posted, false);
                    if Confirm('Are you sure you want to update loan accounts?') then begin

                        SKy.UpdateLoanAccounts();
                        Message('Updated');
                    end;
                end;
            }
        }
    }
    trigger onopenpage()
    // Var
    //     SkyTrans: Record "Sky Transactions.";
    begin
        //     SkyTrans.Reset();
        //     SkyTrans.setrange("Transaction ID", 'RGE6IHIOFO');
        //     if SkyTrans.FindFirst() then begin
        //         SkyTrans.Reversed := true;
        //         SkyTrans."Date Reversed" := Today;
        //         SkyTrans.Modify();
        //     end;
    end;
}

