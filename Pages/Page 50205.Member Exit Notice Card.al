
Page 50205 "Member Exit Notice Card"
{
    caption = 'Member Withdrawal Notice Card';
    DeleteAllowed = false;
    PageType = Card;
    SourceTable = "Member Exit Notice";

    layout
    {
        area(content)
        {
            group(General)
            {
                field(No; Rec."No.")
                {
                    ApplicationArea = Basic;
                }
                field(MemberNo; Rec."Member No.")
                {
                    ApplicationArea = Basic;
                    LookupPageID = "Member Listing";
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = Basic;
                }
                field(WithdrawaNoticelDate; Rec."Withdrawa Noticel Date")
                {
                    ApplicationArea = Basic;
                }
                field("Withdrawal Type"; Rec."Withdrawal Type")
                {
                    ApplicationArea = Basic;
                    trigger onvalidate()
                    begin
                        if Rec."Withdrawal Type" = Rec."Withdrawal Type"::"Account CLosure" then begin
                            AccClosureBool := true;
                            ExitGua := false;
                        end else begin
                            AccClosureBool := false;
                            ExitGua := true;
                        end;
                    end;
                }

                field("Closure Type"; Rec."Closure Type")
                {
                    ApplicationArea = Basic;
                    Enabled = ExitGua;
                    trigger OnValidate()
                    begin

                        if Rec."Closure Type" = Rec."Closure Type"::"Withdrawal - Death" then
                            BeneficiaryBool := true
                        else
                            BeneficiaryBool := false;
                    end;
                }

                field(Reasonforwithdrawal; Rec."Reason for withdrawal")
                {
                    ApplicationArea = Basic;
                }
                field(MaturityDate; Rec."Maturity Date")
                {
                    ApplicationArea = Basic;
                }


                field("Letter of Withdrawal"; Rec."Letter of Withdrawal")
                {
                    ApplicationArea = Basic;
                }


                field("Loans Offset"; Rec."Loans Offset")
                {
                    ApplicationArea = Basic;
                }


                field("Guarantor Substituted"; Rec."Guarantor Substituted")
                {
                    ApplicationArea = Basic;
                }


                field(Status; Rec.Status)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Member Exit Stage"; Rec."Member Exit Stage")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(GlobalDimension1Code; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = Basic;
                }
                field(GlobalDimension2Code; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = Basic;
                }
                field(EnteredBy; Rec."Entered By")
                {
                    ApplicationArea = Basic;
                }
                field(DateEntered; Rec."Date Entered")
                {
                    ApplicationArea = Basic;
                }
                field(TimeEntered; Rec."Time Entered")
                {
                    ApplicationArea = Basic;
                }
            }

            group("Acc Closure")
            {
                Visible = AccClosureBool;
                field("Account To Close"; Rec."Account To Close")
                {
                    ApplicationArea = Basic;
                    LookupPageId = "Member Accounts List";
                }
                field("Account Balance"; Rec."Account Balance")
                {
                    ApplicationArea = Basic;
                }
                field("Transfer Account"; Rec."Transfer Account")
                {
                    ApplicationArea = Basic;
                    LookupPageId = "Member Accounts List";
                }
                field("Transaction Type"; Rec."Transaction Type")
                {
                    ApplicationArea = Basic;
                }

            }

            part(Control19; "Member Exit Loans")
            {

                SubPageLink = "Member No." = field("Member No.");
            }

            part(Control17; "Exit Loan Guarantors")
            {
                Visible = ExitGua;

                SubPageLink = "Member No" = field("Member No.");
            }
            part(Control18; "Member Exit Beneficiary")
            {
                Visible = BeneficiaryBool;

                SubPageLink = "Exit No." = field("No.");
            }
        }


    }

    actions
    {
        area(processing)
        {
            group(Process)
            {
                action(CreateMemberExit)
                {
                    ApplicationArea = Basic;
                    Caption = 'Create Member Exit';
                    Image = SendApprovalRequest;
                    Promoted = true;
                    PromotedOnly = true;

                    PromotedCategory = Process;

                    trigger OnAction()
                    var
                        MemberExit: Record "Member Exit";

                    begin
                        if Rec."Closure Type" = Rec."Closure Type"::"Withdrawal - Normal" then begin

                            if Today < Rec."Maturity Date" then exit;
                        end;
                        Rec.TestField(Status, Rec.Status::Approved);
                        if Rec."Exit No." = '' then
                            if Confirm('Are you sure you want to create this Exit Card?') then begin
                                MemberExit.Init();
                                MemberExit."No." := '';
                                MemberExit.Insert(true);
                                MemberExit.Validate("Member No.", Rec."Member No.");
                                MemberExit.Validate("Closing Date", today);
                                MemberExit.Validate("Notice No.", Rec."No.");
                                MemberExit.Validate("Closure Type", rec."Closure Type");
                                MemberExit.Modify();
                                Rec."Exit No." := MemberExit."No.";
                                Rec.Modify();
                            end;

                        MemberExit.Reset();
                        MemberExit.SetRange("No.", Rec."Exit No.");
                        if MemberExit.FindFirst() then
                            Page.Run(50125, MemberExit);


                    end;
                }
                action(CloseAcc)
                {
                    ApplicationArea = Basic;
                    Caption = 'Close Acc';
                    Image = CloseDocument;
                    Promoted = true;
                    PromotedOnly = true;
                    PromotedCategory = Process;

                    trigger OnAction()
                    var
                        MA: Codeunit "Member Activities";
                    begin

                        if Rec."Withdrawal Type" = Rec."Withdrawal Type"::"Account Closure" then MA.CloseAccs(Rec);

                    end;
                }

            }
            group("Request Approval")
            {
                Caption = 'Request Approval';
                action(SendApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Send A&pproval Request';
                    Image = SendApprovalRequest;
                    Promoted = true;
                    PromotedOnly = true;

                    PromotedCategory = Process;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        NextofKinError: label 'You must specify next of Kin for this application.';
                        NextofKIN: Record "Service Item";
                        ProductFactory: Record "Service Item";
                        SavingsAccountRegistration: Record "Service Item";
                        DocumentType: Enum "Custom Document Type";
                        VarVariant: Variant;
                        CalwideApprovals: Codeunit "Calwide Approvals";
                    begin

                        CheckControls;

                        VarVariant := Rec;
                        CalwideApprovals.CreateCustomTracker(VarVariant, Rec."No.", 0, Documenttype::"Member Exit Notice", Rec."Global Dimension 1 Code", Rec."Global Dimension 2 Code", 0);
                    end;
                }
                action(CancelApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Cancel Approval Re&quest';
                    Image = Cancel;
                    Promoted = true;
                    PromotedOnly = true;
                    PromotedCategory = Process;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        CalwideApprovals: Codeunit "Calwide Approvals";
                        VarVariant: Variant;
                    begin
                        Rec.TestField(Status, Rec.Status::Pending);

                        VarVariant := Rec;
                        CalwideApprovals.CancelTracker(VarVariant, Rec."No.");
                    end;
                }
                action(Approvals)
                {
                    ApplicationArea = Basic;
                    Caption = 'Approvals';
                    Image = Approvals;
                    Promoted = true;
                    PromotedOnly = true;
                    PromotedCategory = Process;

                    trigger OnAction()
                    var
                        ApprovalEntries: Page "Approval Entries";
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        RecRef: RecordRef;
                        DocumentType: Option Quote,"Order",Invoice,"Credit Memo","Blanket Order","Return Order"," ","Member Application","Loan Application","Savings Application",FDR,"Def. Recovery","Loan Changes","Guarantor Sub.","Member Exit","Member Exit Notice";
                        VarVariant: Variant;
                        ApprovalTracker: Record "Approval Tracker";
                    begin
                        VarVariant := Rec;
                        RecRef.GetTable(VarVariant);
                        DocumentType := Documenttype::"Member Exit Notice";


                        ApprovalTracker.Reset;
                        ApprovalTracker.SetRange("Table ID", RecRef.Number);
                        ApprovalTracker.SetRange("Document No.", Rec."No.");
                        ApprovalTracker.SetRange("Document Type", DocumentType);
                        if ApprovalTracker.FindFirst then
                            approvalsMgmt.OpenApprovalEntriesPage(ApprovalTracker.RecordId);
                    end;
                }
                action("Reopen Document")
                {
                    ApplicationArea = Basic;
                    Promoted = true;
                    PromotedOnly = true;
                    PromotedCategory = Process;


                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        CalwideApprovals: Codeunit "Calwide Approvals";
                        VarVariant: Variant;
                    begin

                        if Rec.Status = Rec.Status::Pending then begin
                            VarVariant := Rec;
                            CalwideApprovals.CancelTracker(VarVariant, Rec."No.");
                        end
                        else begin

                            if not Confirm('Are you sure you want to re-open this document?') then
                                exit;

                            Rec.Status := Rec.Status::Open;
                            Rec.Modify;
                        end;
                    end;
                }
            }


        }
    }

    var
        BeneficiaryBool: Boolean;
        AccClosureBool: Boolean;
        ExitGua: Boolean;
        LoansBool: Boolean;


    trigger OnOpenPage()
    var
        myInt: Integer;
    begin
        UpdateControl();
    end;

    local procedure UpdateControl()
    begin

        if Rec."Closure Type" = Rec."Closure Type"::"Withdrawal - Death" then
            BeneficiaryBool := true
        else
            BeneficiaryBool := false;

        if Rec."Withdrawal Type" = Rec."Withdrawal Type"::"Account CLosure" then
            AccClosureBool := true
        else
            AccClosureBool := false;

        if Rec."Withdrawal Type" = Rec."Withdrawal Type"::"Account CLosure" then
            ExitGua := false
        else
            ExitGua := true;

        if Rec.Status = Rec.Status::Open then
            CurrPage.Editable := true
        else
            CurrPage.Editable := false;
    end;

    local procedure CheckControls()
    begin
        if Rec."Withdrawal Type" <> Rec."Withdrawal Type"::"Account Closure" then
            if Rec."Closure Type" = Rec."Closure Type"::" " then
                Error('Enter Closure Type');

        Rec.TestField("Member No.");
        //If Closure Type is Quick Withdrawal can be done within the same day
        // TestField("Withdrawa Noticel Date");
        Rec.TestField("Reason for withdrawal");
        Rec.CheckBalances();
    end;
}

