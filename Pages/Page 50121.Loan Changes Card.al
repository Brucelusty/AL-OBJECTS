
Page 50121 "Loan Changes Card"
{
    DeleteAllowed = false;
    PageType = Card;
    SourceTable = "Loan Changes";
    PromotedActionCategories = 'New,Process,Report,Post change,Approval Requests';

    layout
    {
        area(content)
        {
            group(Group)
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
                field(MemberName; Rec."Member Name")
                {
                    ApplicationArea = Basic;
                }
                field(TypeofChange; Rec."Type of Change")
                {
                    ApplicationArea = Basic;

                    trigger OnValidate()
                    begin
                        UpdateControls;
                    end;
                }
                field(LoanNo; Rec."Loan No.")
                {
                    ApplicationArea = Basic;
                }
                field(OutstandingPrincipal; Rec."Outstanding Principal")
                {
                    ApplicationArea = Basic;
                }
                field(OutstandingInterest; Rec."Outstanding Interest")
                {
                    ApplicationArea = Basic;
                }
                field(OutstandingPenalty; Rec."Outstanding Penalty")
                {
                    ApplicationArea = Basic;
                }
                field(OutstandingAppraisal; Rec."Outstanding Appraisal")
                {
                    ApplicationArea = Basic;
                }
                field(TotalOutstanding; Rec."Total Outstanding")
                {
                    ApplicationArea = Basic;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = Basic;
                }
                field(Processed; Rec.Processed)
                {
                    ApplicationArea = Basic;
                }
                field(Remarks; Rec.Remarks)
                {
                    ApplicationArea = Basic;
                }

            }
            group(Rescheduling)
            {
                Caption = 'Rescheduling';
                Visible = ReschdulingBool;
                field(ReschedulingType; Rec."Rescheduling Type")
                {
                    ApplicationArea = Basic;
                }
                field(ChargeType; Rec."Charge Type")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field("Rescheduling Date"; Rec."Rescheduling Date")
                {
                    ApplicationArea = Basic;
                }
                field(NewInterestDue; Rec."New Interest Due")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(Charges; Rec.Charges)
                {
                    ApplicationArea = Basic;
                }
                field(OriginalInstallments; Rec."Original Installments")
                {
                    ApplicationArea = Basic;
                }
                field(MaximunInstallments; Rec."Maximun Installments")
                {
                    ApplicationArea = Basic;
                }
                field(RemainingInstallments; Rec."Remaining Installments")
                {
                    ApplicationArea = Basic;
                }
                field(NewInstallments; Rec."New Installments")
                {
                    ApplicationArea = Basic;
                }
                field(OldRepayment; Rec."Old Repayment")
                {
                    ApplicationArea = Basic;
                }
                field(NewRepayment; Rec."New Repayment")
                {
                    ApplicationArea = Basic;
                }
                field(AdjustedRepayment; Rec."Adjusted Repayment")
                {
                    ApplicationArea = Basic;
                }
                field(NewLoanAmount; Rec."New Loan Amount")
                {
                    ApplicationArea = Basic;
                }
            }
            group(RecoveryMode)
            {
                Caption = 'Recovery Mode';
                Visible = RecoveryBool;
                field(Control39; Rec."Repay Mode")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(NewRecoveryMode; Rec."New Recovery Mode")
                {
                    ApplicationArea = Basic;
                }
            }
            group(DebtCollection)
            {
                Caption = 'Debt Collector';
                Visible = DebtBool;
                field("Debt Coll. Def Amount"; Rec."Debt Coll. Def Amount")
                {
                    Caption = 'Amount Defaulted';
                    ApplicationArea = Basic;
                }
                field("Debt Collector Type"; Rec."Debt Collector Type")
                {
                    ApplicationArea = Basic;
                }
                field("Debt Collector"; Rec."Debt Collector")
                {
                    ApplicationArea = Basic;
                }
                field("Debt Collector Name"; Rec."Debt Collector Name")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
            }
            group(InterestChanges)
            {
                Caption = 'Interest Changes';
                Visible = InterestBool;
                field(InterestRate; Rec."Interest Rate")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(NewInterestRate; Rec."New Interest Rate")
                {
                    ApplicationArea = Basic;
                }
            }
            group(Loansuspension)
            {
                Caption = 'Loan Suspension';
                Visible = LoanSuspensionBool;
                field("Loan Suspended"; Rec."Loan Suspended")
                {
                    ApplicationArea = Basic;
                }
                field("Loan Suspension Start Date"; Rec."Loan Suspension Start Date")
                {
                    ApplicationArea = Basic;
                }
                field("Loan Suspension End Date"; Rec."Loan Suspension End Date")
                {
                    ApplicationArea = Basic;
                }
            }
            group(AdjustCheckoff)
            {
                Caption = 'Update Checkoff Advice';
                Visible = CheckoffBool;
                field("Interest Checkoff Amount"; Rec."Interest Checkoff Amount")
                {
                    ApplicationArea = Basic;
                }
                field("Adj. Checkoff Amount"; Rec."Adj. Checkoff Amount")
                {
                    ApplicationArea = Basic;
                }
                field("Stop Interest Advice"; Rec."Stop Interest Advice")
                {
                    ApplicationArea = Basic;
                }

            }
            group(ProductType)
            {
                Caption = 'Update Product Type';
                Visible = LoanProductVisible;

                field("Loan Product Type"; Rec."Loan Product Type")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Loan Product Type Name"; Rec."Loan Product Type Name")
                {
                    ApplicationArea = Basic;
                    Editable = false;

                }
                field("New Loan Product Type"; Rec."New Loan Product Type")
                {
                    ApplicationArea = Basic;
                }
                field("New Loan Product Type Name"; Rec."New Loan Product Type Name")
                {
                    ApplicationArea = Basic;
                }

            }
        }
    }

    actions
    {
        area(navigation)
        {
            action("Post Change")
            {
                ApplicationArea = Basic;
                Image = ReceiveLoaner;
                Promoted = true;
                PromotedCategory = category4;
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    Rec.TestField(Status, Rec.Status::Approved);
                    Rec.TestField(Processed, false);

                    SaccoActivities.LoanChangesFn(Rec);
                    Message('Process Completed');
                end;
            }
        }
        area(processing)
        {
            group(RequestApproval)
            {
                Caption = 'Request Approval';
                action(SendApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Send A&pproval Request';
                    Image = SendApprovalRequest;
                    Promoted = true;
                    PromotedCategory = Category5;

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
                        //Rec
                        VarVariant := Rec;
                        CalwideApprovals.CreateCustomTracker(VarVariant, Rec."No.", 0, Documenttype::"Loan Changes", Rec."Global Dimension 1 Code", Rec."Global Dimension 2 Code", 0);
                    end;
                }
                action(CancelApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Cancel Approval Re&quest';
                    Image = Cancel;
                    Promoted = true;
                    PromotedCategory = Category4;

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
                    PromotedCategory = Category4;

                    trigger OnAction()
                    var
                        ApprovalEntries: Page "Approval Entries";
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        RecRef: RecordRef;
                        DocumentType: Option Quote,"Order",Invoice,"Credit Memo","Blanket Order","Return Order"," ","Member Application","Loan Application","Savings Application",FDR,"Def. Recovery","Loan Changes";
                        VarVariant: Variant;
                        ApprovalTracker: Record "Approval Tracker";
                    begin
                        VarVariant := Rec;
                        RecRef.GetTable(VarVariant);
                        DocumentType := Documenttype::"Loan Changes";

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

    trigger OnAfterGetCurrRecord()
    begin
        UpdateControls;
    end;

    trigger OnAfterGetRecord()
    begin
        UpdateControls;
    end;

    trigger OnOpenPage()
    begin
        UpdateControls;
    end;

    var
        RecoveryBool: Boolean;
        InterestBool: Boolean;
        ReschdulingBool: Boolean;
        DebtBool: Boolean;
        SaccoActivities: Codeunit "Sacco Activities";
        Loans: Record Loans;
        LoanSuspensionBool: Boolean;
        LoanProductVisible: Boolean;
        CheckoffBool: Boolean;

    local procedure UpdateControls()
    begin

        InterestBool := false;
        ReschdulingBool := false;
        RecoveryBool := false;
        LoanSuspensionBool := false;
        LoanProductVisible := false;
        DebtBool := false;
        CheckoffBool := false;


        if Rec."Type of Change" = Rec."type of change"::"Debt Collector" then
            DebtBool := true;
        if Rec."Type of Change" = Rec."type of change"::"Interest Rate" then
            InterestBool := true;

        if Rec."Type of Change" = Rec."type of change"::"Loan Rescheduling" then
            ReschdulingBool := true;

        if Rec."Type of Change" = Rec."type of change"::"Repay Mode" then
            RecoveryBool := true;

        if Rec."Type of Change" = Rec."Type of Change"::"Update Checkoff Details" then
            CheckoffBool := true;

        LoanSuspensionBool := Rec."Type of Change" = Rec."Type of Change"::"Loan Suspension";
        LoanProductVisible := Rec."Type of Change" = Rec."Type of Change"::"Update Product Type";
        // LoanProductVisible := "Type of of Change"="Type of of Change"


        if Rec.Status = Rec.Status::Open then
            CurrPage.Editable := true
        else
            CurrPage.Editable := false;
    end;

    local procedure CheckControls()
    begin
        Rec.TestField(Processed, false);
        Rec.TestField(Status, Rec.Status::Open);

        if Rec."Type of Change" = Rec."type of change"::"Interest Rate" then begin
            Rec.TestField("New Interest Rate");
        end;
        if Rec."Type of Change" = Rec."type of change"::"Loan Suspension" then begin
            Rec.TestField("Loan Suspension Start Date");
            Rec.TestField("Loan Suspension End Date");
        end;

        if Rec."Type of Change" = Rec."type of change"::"Repay Mode" then begin
            if Rec."New Recovery Mode" = Rec."new recovery mode"::" " then
                Error('New Recovery Mode not captured');
        end;

        if Rec."Type of Change" = Rec."type of change"::"Loan Rescheduling" then begin
            Rec."Rescheduling Type" := Rec."Rescheduling Type"::"Update Existing Loan";

            if Rec."Rescheduling Type" = Rec."rescheduling type"::" " then
                Error('Enter Rescheduling Type');

            Rec.TestField("New Installments");
            Rec.TestField("New Repayment");
            Rec.TestField("Adjusted Repayment");
            Rec.TestField("Rescheduling Date");
        end;
    end;
}

