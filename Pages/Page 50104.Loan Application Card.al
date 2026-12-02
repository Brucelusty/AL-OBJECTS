
/// <summary>
/// Page Loan Application Card (ID 52188529).
/// </summary>
Page 50104 "Loan Application Card"
{
    DeleteAllowed = false;
    PageType = Card;
    SourceTable = Loans;
    PromotedActionCategories = 'New,Process,Report,LoanTopUp & Clearances,Attachment,Post Loan,Approval Request,Loan Security,Loan Charges,Others,Loan Appraisal Report New';

    layout
    {
        area(content)
        {
            group(General)
            {
                field(LoanNo; Rec."Loan No.")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(MemberNo; Rec."Member No.")
                {
                    ApplicationArea = Basic;
                    Editable = ApplicationDetailsEdit;
                    ShowMandatory = true;

                    LookupPageID = "Member Listing";

                    trigger OnValidate()
                    begin
                        /*
                        //Check share capital requirement
                        SavAcc.RESET;
                        SavAcc.SETRANGE(SavAcc."Member No.","Member No.");
                        SavAcc.SETRANGE(SavAcc."Product Category",SavAcc."Product Category"::"Share Capital");
                        IF SavAcc.FIND('-') THEN BEGIN
                          SavAcc.CALCFIELDS(SavAcc."Balance (LCY)");
                          //Check Minimum savings per product
                          IF SavAcc."Balance (LCY)"<GenSetup."Minimum Share Capital" THEN
                             ERROR(Text019,SavAcc."Balance (LCY)",GenSetup."Minimum Share Capital");
                        END ELSE
                             ERROR(Text019,SavAcc."Balance (LCY)",GenSetup."Minimum Share Capital");
                             */

                    end;
                }
                field(MemberName; Rec."Member Name")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Member Class"; Rec."Member Class")
                {
                    ApplicationArea = Basic;

                }
                field("Group  Code"; Rec."Group Code")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                    Visible = false;
                }
                field(StaffNo; Rec."Staff No")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(MinuteNos; Rec."Minute Nos.")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field("Employer Code"; Rec."Employer Code")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Employer Name"; Rec."Employer Name")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(GlobalDimension1Code; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                    Visible = false;

                    trigger OnValidate()
                    begin
                        if Rec."Global Dimension 1 Code" = 'MICRO' then infoVisible := true else infoVisible := false;
                    end;
                }
                field(BookingBranch; Rec."Booking Branch")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field(ApplicationDate; Rec."Application Date")
                {
                    ApplicationArea = Basic;
                    Editable = true;

                    trigger OnValidate()
                    begin
                        Rec.TestField(Posted, false);
                    end;
                }
                field(LoanProductType; Rec."Loan Product Type")
                {
                    ApplicationArea = Basic;
                    Editable = ApplicationDetailsEdit;
                    ShowMandatory = true;
                }

                field("Salary Appraisal No."; Rec."Salary Appraisal No.")
                {
                    ApplicationArea = Basic;
                    Editable = ApplicationDetailsEdit;
                    ShowMandatory = true;
                }
                field("Relationship Officer"; Rec."Relationship Officer")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                    ShowMandatory = true;
                }

                field(TopUpType; Rec."Top Up Type")
                {
                    ApplicationArea = Basic;
                    Visible = false;

                    trigger OnValidate()
                    begin
                        if Rec."Top Up Type" = Rec."top up type"::"Add to Existing Loan" then
                            AddToExisting := true
                        else
                            AddToExisting := false;
                    end;
                }
                field(TopUpLoanNo; Rec."Top Up Loan No.")
                {
                    ApplicationArea = Basic;
                    Editable = AddToExisting;
                    Visible = false;
                }
                field(LoanProductTypeName; Rec."Loan Product Type Name")
                {
                    ApplicationArea = Basic;
                }
                field(InterestCalculationMethod; Rec."Interest Calculation Method")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(Installments; Rec.Installments)
                {
                    ApplicationArea = Basic;
                }
                field(AnnualInterest; Rec."Annual Interest %")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(RegistrationFee; Rec."Registration Fee")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Use Special Multiplier"; Rec."Use Special Multiplier")
                {
                    ApplicationArea = Basic;
                    Editable = ApplicationDetailsEdit;
                }
                field(AmountApplied; Rec."Requested Amount")
                {
                    ApplicationArea = Basic;
                    Caption = 'Amount Applied';
                    Editable = ApplicationDetailsEdit;

                    trigger OnValidate()
                    begin
                        Rec.TestField(Posted, false);
                    end;
                }
                field(SystemRecommendedAmount; Rec."Recommended Amount")
                {
                    ApplicationArea = Basic;
                    Caption = 'System Recommended Amount';
                    Editable = false;
                }
                field(ApprovedAmount; Rec."Approved Amount")
                {
                    ApplicationArea = Basic;
                    Caption = 'Approved Amount';
                    Editable = ApplicationDetailsEdit;
                }
                field(AmountToDisburse; Rec."Amount To Disburse")
                {
                    ApplicationArea = Basic;
                    Editable = ApplicationDetailsEdit;
                }
                field(Source; Rec.Source)
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field("Business Income Amount"; Rec."Business Income Amount")
                {
                    ApplicationArea = Basic;
                    Visible = true;
                    ToolTip = 'The average income earned by a member with a business in the last six months';
                }
                field("Purpose of Loan"; Rec."Purpose of Loan")
                {
                    ApplicationArea = Basic;
                }
                field("Main Sector Code"; Rec."Main Sector Code")
                {
                    ApplicationArea = Basic;
                    Editable = ApplicationDetailsEdit;
                }
                field("Main Sector Description"; Rec."Main Sector Description")
                {
                    ApplicationArea = Basic;
                    Editable = ApplicationDetailsEdit;
                }
                field("Sub-Sector Level 1 Code"; Rec."Sub-Sector Level 1 Code")
                {
                    ApplicationArea = Basic;
                    Editable = ApplicationDetailsEdit;
                }
                field("Sub-Sector Level 1 Description"; Rec."Sub-Sector Level 1 Description")
                {
                    ApplicationArea = Basic;
                    Editable = ApplicationDetailsEdit;
                }

                field("Sub-Sector Level 2 Code"; Rec."Sub-Sector Level 2 Code")
                {
                    ApplicationArea = Basic;
                    Editable = ApplicationDetailsEdit;
                }
                field("Sub-Sector Level 2 Description"; Rec."Sub-Sector Level 2 Description")
                {
                    ApplicationArea = Basic;
                    Editable = ApplicationDetailsEdit;
                }
                field("Property Code"; Rec."Property Code")
                {
                    ApplicationArea = Basic;


                }
                field(RecoveryMode; Rec."Repay Mode")
                {
                    ApplicationArea = Basic;
                }
                field(DepositBoostingOption; Rec."Deposit Boosting Option")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field("Deposit Boosting"; Rec."Deposit Boosting")
                {
                    ApplicationArea = Basic;
                    Editable = true;
                    Visible = true;
                }
                field(ShareFinancing; Rec."Share Capital Boosting")
                {
                    ApplicationArea = Basic;
                    Caption = 'Share Financing';
                    Visible = true;

                    trigger OnValidate()
                    begin
                        if xRec."Share Capital Boosting" <> 0 then
                            if Rec."Share Capital Boosting" <= 0 then
                                Error('Share Financing Cannot be equal to Zero');
                    end;
                }
                field("Deposit Boosting Commission"; Rec."Deposit Boosting Commission")
                {
                    ApplicationArea = Basic;
                    Editable = true;
                }
                field(Repayment; Rec.Repayment)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(LoanPrincipleRepayment; Rec."Loan Principle Repayment")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(LoanInterestRepayment; Rec."Loan Interest Repayment")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(AppraisalFee; Rec."Appraisal Fee")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                    Visible = false;
                }
                field(DiscountedAmount; Rec."Discounted Amount")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field("Self Guarantee"; Rec."Self Guarantee")
                {
                    ApplicationArea = Basic;
                }
                field(TypeofDisbursement; Rec."Type of Disbursement")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(CapturedBy; Rec."Captured By")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(RepaymentFrequency; Rec."Repayment Frequency")
                {
                    ApplicationArea = Basic;
                }
                field(DisbursementDate; Rec."Disbursement Date")
                {
                    ApplicationArea = Basic;
                }
                field(RepaymentStartDate; Rec."Repayment Start Date")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                    Visible = true;
                }
                field(ScheduleStartDate; Rec."Schedule Start Date")
                {
                    ApplicationArea = Basic;
                }
                field(CompletionDate; Rec."Completion Date")
                {
                    ApplicationArea = Basic;
                }
                field("Standing Order Recovery"; Rec."Standing Order Recovery")
                {
                    ApplicationArea = Basic;
                    visible = false;
                }
                field("Standing Order Amount"; Rec."Standing Order Amount")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Approved By"; Rec."Approved By")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(RecommendedbyType; Rec."Recommended by Type")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field(RecommendedBy; Rec."Recommended By")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field(RecommendedByName; Rec."Recommended By Name")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field(TotalGuaranteed; Rec."Total Guaranteed")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Top Up Amount"; Rec."Top Up Amount")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("External Clearance"; Rec."External Clearance")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Net To Be Disbursed"; Rec."Net To Be Disbursed")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
            }
            group(Disbursement)
            {
                field(ModeofDisbursement; Rec."Mode of Disbursement")
                {
                    ApplicationArea = Basic;
                    trigger OnValidate()
                    begin
                        UpdateFields;
                    end;
                }
                field(DisbursementAccountNo; Rec."Disbursement Account No")
                {
                    ApplicationArea = Basic;
                    trigger OnLookup(var Text: Text): Boolean
                    var
                        Members: Record Members;
                        Accounts: Record "Savings Accounts";
                        Customer: Record Customer;
                        Vendor: Record Vendor;
                        GLAcc: Record "G/L Account";
                        Bank: Record "Bank Account";
                    begin
                        // if "Mode of Disbursement" = "Mode of Disbursement"::"Transfer to Fosa" then begin
                        //     "Disbursement Account No" := '';

                        // Accounts.Reset();
                        // Accounts.SetRange("Member No.", "Member No.");
                        // Accounts.SetFilter("Product Category", '%1|%2|%3|%4',
                        // Accounts."Product Category"::"Ordinary Savings",
                        // Accounts."Product Category"::Business,
                        // Accounts."Product Category"::"Holiday Savings",
                        // Accounts."Product Category"::"School Fee");
                        // if Page.RunModal(Page::"Member Accounts List", Accounts) = Action::LookupOK then
                        //     "Disbursement Account No" := Accounts."No.";
                        // end
                        // else 
                        begin
                            Rec."Disbursement Account No" := '';
                            Bank.Reset();
                            if Page.RunModal(Page::"Bank Account List", Bank) = Action::LookupOK then
                                Rec."Disbursement Account No" := Bank."No.";
                        end;

                        Rec.Validate("Disbursement Account No");
                    end;

                }
                field(ChequeNo; Rec."Cheque No.")
                {
                    ApplicationArea = Basic;
                    Editable = ChkBool;
                }
                field("EFT/RTGS No."; Rec."EFT/RTGS No.")
                {
                    ApplicationArea = Basic;
                    Editable = EFTBool;
                }
                field(BatchNo; Rec."Batch No.")
                {
                    ApplicationArea = Basic;
                    Editable = ApprovedEdit;
                }
            }
            group(BankDetails)
            {

                field("Bank Code"; Rec."Bank Code")
                {
                    ApplicationArea = Basic;
                    Editable = true;
                }
                field("Bank Name"; Rec."Bank Name")
                {
                    ApplicationArea = Basic;
                }

                field("Bank Branch"; Rec."Bank Branch")
                {
                    ApplicationArea = Basic;
                }

                field("External STO Amount"; Rec."External STO Amount")
                {
                    ApplicationArea = Basic;
                    Editable = ApprovedEdit;
                }
            }
            part(Control46; "Loan Charges")
            {
                Editable = false;
                SubPageLink = "Loan No." = field("Loan No.");
            }
            part(Control47; "Loan Repayment Property")
            {
                SubPageLink = "Loan No" = field("Loan No."), "Member No." = field("Member No.");
            }
            part(Control48; "Loan Repay Mode")
            {
                SubPageLink = "Loan No." = field("Loan No.");
                Visible = false;
            }
        }
        area(factboxes)
        {
            part(Control3; "Picture & Signature")
            {
                SubPageLink = "Member No." = field("Member No.");
            }
            part(Control63; "Info Base")
            {
                SubPageLink = "Member No." = field("Member No.");
            }
        }
    }

    actions
    {
        area(navigation)
        {

            action("Attachment")
            {
                ApplicationArea = Basic;
                Image = Link;
                Promoted = true;
                PromotedCategory = category5;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    DMSint: Record "DMS Endpoints";
                begin

                    DMSint.RESET;
                    DMSint.SETRANGE(DMSint."Link Type", DMSint."Link Type"::Loans);
                    IF DMSint.FIND('-') THEN BEGIN
                        HYPERLINK(DMSint."Path" + Rec."Loan No.");
                    END;
                end;
            }
            action("Loan Security")
            {
                ApplicationArea = Basic;
                Image = SelectChart;
                Promoted = true;
                PromotedCategory = category8;
                RunObject = Page "Loan Security";
                RunPageLink = "Loan No." = field("Loan No.");
            }
            action("Schedule of Properties")
            {
                ApplicationArea = Basic;
                Image = VATEntries;
                Promoted = true;
                PromotedCategory = Category10;
                visible = false;
                RunObject = Page "Schedule of Properties";
                RunPageLink = "Loan No." = field("Loan No.");
            }
            action("Loan Top Up")
            {
                ApplicationArea = Basic;
                Image = SettleOpenTransactions;
                Promoted = true;
                PromotedCategory = Category4;
                RunObject = Page "Loan Top Up";
                RunPageLink = "Loan No." = field("Loan No."),
                              "Member No." = field("Member No.");
            }
            action("Loan Witness")
            {
                ApplicationArea = Basic;
                Image = SetPriorities;
                Promoted = true;
                visible = false;
                PromotedCategory = Category10;
                RunObject = Page "Loan Witness";
                RunPageLink = "Loan No." = field("Loan No.");
            }
            action("Salary Details")
            {
                ApplicationArea = Basic;
                Image = Calculate;
                Promoted = true;
                PromotedCategory = Category10;
                RunObject = Page "Salary Details";
                RunPageLink = "Loan No" = field("Loan No.");
            }
            action("Other Clearances")
            {
                ApplicationArea = Basic;
                Image = ClearFilter;
                Promoted = true;
                PromotedCategory = Category4;
                RunObject = Page "Other Commitments Clearance";
                RunPageLink = "Loan Application No." = field("Loan No.");
            }
            action("Loan Repayment Property")
            {
                ApplicationArea = Basic;
                Image = CostLedger;
                Promoted = true;
                PromotedCategory = Category4;
                RunObject = Page "Loan Repayment Property";
                RunPageLink = "Loan No" = field("Loan No."), "Member No." = field("Member No.");
            }
            action("Loan Repay Modes")
            {
                ApplicationArea = Basic;
                Image = Replan;
                Promoted = true;
                PromotedCategory = Category4;
                Visible = false;
                RunObject = Page "Loan Repay Mode";
                RunPageLink = "Loan No." = field("Loan No.");
            }
            action("Loan Charges")
            {
                ApplicationArea = Basic;
                Image = Costs;
                Promoted = true;
                PromotedCategory = category9;
                RunObject = Page "Loan Charges";
                RunPageLink = "Loan No." = field("Loan No."),
                              "Loan Product Type" = field("Loan Product Type");
            }
            action("Post Loan")
            {
                ApplicationArea = Basic;
                Image = PostApplication;
                Promoted = true;
                PromotedCategory = Category6;
                PromotedIsBig = true;


                trigger OnAction()
                var
                    NetAmt: Decimal;
                begin
                    Rec.TestField(Posted, false);
                    Rec.TestField(Status, Rec.Status::Approved);
                    // if "Mode of Disbursement" = "Mode of Disbursement"::"Transfer to Fosa" then
                    //  TestField("Disbursement Account No");

                    if Confirm('Are you sure you want to post this loan?') then begin
                        SaccoActivities.PostLoan(Rec."Loan No.", Rec."Loan No.", Rec."Disbursement Account No", false, NetAmt, Rec."Disbursement Date");
                    end;
                end;
            }
            action("Get Adjusted Approved Amount")
            {
                ApplicationArea = Basic;
                Image = ValidateEmailLoggingSetup;
                Promoted = true;
                PromotedCategory = Category9;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    myInt: Integer;
                begin
                    Rec.TestField(Posted, false);
                    Rec.TestField(Status, Rec.Status::Open);

                    if Confirm('Are you sure you want to Get Adjusted Approved Amount for this loan?') then begin
                        GetAdjustedApprovedAmount();
                    end;
                end;
            }
        }
        area(reporting)
        {
            action("Loan Appraisal Report")
            {
                ApplicationArea = Basic;
                Image = AnalysisView;

                trigger OnAction()
                Var
                    AppraisalNew: Record "Member Salary Appraisal";
                begin

                    Commit;
                    //MemberActivities.SetLoanAppraisal("Loan No.");
                    Commit;

                    AppraisalNew.Reset;
                    AppraisalNew.SetRange("Appraisal No.", Rec."Salary Appraisal No.");
                    if AppraisalNew.FindFirst then
                        Report.Run(Report::"Loan Salary Appraisal", true, false, AppraisalNew);
                end;
            }
            action("Loan Payment Voucher")
            {
                ApplicationArea = Basic;
                Image = AnalysisView;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    Commit;
                    MemberActivities.SetLoanAppraisal(Rec."Loan No.");
                    Commit;

                    Appraisal.Reset;
                    Appraisal.SetRange("Loan No.", Rec."Loan No.");
                    if Appraisal.FindFirst then
                        Report.Run(Report::"Loan PV", true, false, Appraisal);
                end;
            }
            action("Loan Schedule Report")
            {
                ApplicationArea = Basic;
                Image = Link;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;

                trigger OnAction()
                begin

                    SaccoActivities.GenerateRepaymentSchedule(Rec);
                    Commit;

                    LoanRec.Reset;
                    LoanRec.SetRange("Loan No.", Rec."Loan No.");
                    if LoanRec.FindFirst then
                        Report.Run(50011, true, false, LoanRec);
                end;
            }
            action("Revised Member Statement")
            {
                ApplicationArea = Basic;
                Image = Customer;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;

                trigger OnAction()
                var
                    Members: Record Members;
                begin
                    Members.Reset;
                    Members.SetRange("No.", Rec."Member No.");
                    if Members.FindFirst then
                        Report.Run(50188, true, false, Members);
                end;
            }
            action("Member Statement")
            {
                ApplicationArea = Basic;
                Image = StyleSheet;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;

                trigger OnAction()
                var
                    Members: Record Members;
                begin
                    Members.Reset;
                    Members.SetRange("No.", Rec."Member No.");
                    if Members.FindFirst then
                        Report.Run(50018, true, false, Members);
                end;
            }
            action("Loan Appraisal Report New")
            {
                ApplicationArea = Basic;
                Image = AnalysisView;
                Promoted = true;
                PromotedCategory = Report;
                PromotedIsBig = true;
                trigger OnAction()
                begin

                    Commit;
                    MemberActivities.SetLoanAppraisal(Rec."Loan No.");
                    Commit;
                    if Rec."Appraised By" = '' then begin
                        Rec."Appraised By" := UserId;
                        Rec."Appraised On" := CurrentDateTime;
                    end;

                    Appraisal.Reset;
                    Appraisal.SetRange("Loan No.", Rec."Loan No.");
                    if Appraisal.FindFirst then
                        Report.Run(Report::"Loan Appraisal New", true, false, Appraisal);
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
                    PromotedCategory = Category7;
                    Visible = SendBool;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        NextofKinError: label 'You must specify next of Kin for this application.';
                        NextofKIN: Record "Service Item";
                        ProductFactory: Record "Service Item";
                        SavingsAccountRegistration: Record "Service Item";
                        DocumentType: Enum "Custom Document Type";
                        CalwideApprovals: Codeunit "Calwide Approvals";
                        TopUp: Record "Loan Top Up";
                        Lns: Record Loans;
                    begin

                        CheckControls;

                        SendNotifications;


                        UpdateSmsCharge;
                        Rec.CalcFields("Top Up Amount", "External Clearance", "Loan Charges");

                        //check if topup amount and the outstanding Balance are similar
                        TopUp.Reset;
                        TopUp.SetRange("Loan No.", Rec."Loan No.");
                        TopUp.SetRange("Member No.", Rec."Member No.");
                        if TopUp.FindFirst then begin
                            if Lns.Get(TopUp."Loan Top Up") then begin
                                Lns.CalcFields("Total Outstanding Balance");
                                if Lns."Total Outstanding Balance" > TopUp."Total Top Up" then
                                    error('Top Up amount is less than the Loan outstanding Balance, please update before proceeding');
                            end;
                        end;
                        //
                        Rec."Net To Be Disbursed" := Rec."Approved Amount" - Rec."Top Up Amount" - Rec."External Clearance" - Rec."Deposit Boosting" - Rec."Share Capital Boosting" - Rec."Loan Charges";
                        Rec.Modify();
                        Commit();
                        VarVariant := Rec;
                        CalwideApprovals.CreateCustomTracker(VarVariant, Rec."Loan No.", Rec."Requested Amount", Documenttype::"Loan Application", Rec."Global Dimension 1 Code", Rec."Booking Branch", Rec.Source);
                        SendGuarantorApprovalNotifications();
                    end;
                }
                action(CancelApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Cancel Approval Re&quest';
                    Image = Cancel;
                    Promoted = true;
                    PromotedCategory = Category7;
                    Visible = CancelBool;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        CalwideApprovals: Codeunit "Calwide Approvals";
                        DocumentType: Option Quote,"Order",Invoice,"Credit Memo","Blanket Order","Return Order","Member Application","Loan Application";
                    begin
                        Rec.TestField(Status, Rec.Status::Pending);

                        VarVariant := Rec;
                        CalwideApprovals.CancelTracker(VarVariant, Rec."Loan No.");
                    end;
                }
                action(Approvals)
                {
                    ApplicationArea = Basic;
                    Caption = 'Approvals';
                    Image = Approvals;
                    Promoted = true;
                    PromotedCategory = Category7;

                    trigger OnAction()
                    var
                        ApprovalEntries: Page "Approval Entries";
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        RecRef: RecordRef;
                        DocType: Enum "Approval Document Type";
                        ApprovalTracker: Record "Approval Tracker";
                    begin
                        VarVariant := Rec;
                        RecRef.GetTable(VarVariant);
                        DocType := Doctype::"Loan Application";


                        ApprovalTracker.Reset;
                        ApprovalTracker.SetRange("Table ID", RecRef.Number);
                        ApprovalTracker.SetRange("Document No.", Rec."Loan No.");
                        ApprovalTracker.SetRange("Document Type", DocType);
                        if ApprovalTracker.FindFirst then
                            approvalsMgmt.OpenApprovalEntriesPage(ApprovalTracker.RecordId);
                    end;
                }
                action("Reopen Document")
                {
                    ApplicationArea = Basic;
                    Promoted = true;
                    PromotedCategory = Category10;

                    trigger OnAction()
                    begin

                        if (Rec.Status <> Rec.Status::Open) and (Rec.Status <> Rec.Status::Pending) then begin

                            if not Confirm('Are you sure you want to re-open document?') then exit;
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
        UpdateFields;
    end;

    trigger OnAfterGetRecord()
    begin
        UpdateFields;
    end;

    trigger OnOpenPage()
    begin
        UpdateFields;
    end;

    var
        OpenApprovalEntriesExistForCurrUser: Boolean;
        OpenApprovalEntriesExist: Boolean;
        VarVariant: Variant;
        LoanAmount: Decimal;
        InterestRate: Decimal;
        RepayPeriod: Integer;
        LBalance: Decimal;
        RunDate: Date;
        InstalNo: Decimal;
        RepayInterval: DateFormula;
        TotalMRepay: Decimal;
        LInterest: Decimal;
        LPrincipal: Decimal;
        RepayCode: Code[40];
        GrPrinciple: Integer;
        GrInterest: Integer;
        QPrinciple: Decimal;
        QCounter: Integer;
        InPeriod: DateFormula;
        InitialInstal: Integer;
        InitialGraceInt: Integer;
        Found: Boolean;
        SourceType: Option "New Member","New Account","Loan Approval","Deposit Confirmation","Cash Withdrawal Confirm","Loan Application","Loan Appraisal","Loan Guarantors","Loan Rejected","Loan Posted","Loan defaulted","Salary Processing","Teller Cash Deposit","Teller Cash Withdrawal","Teller Cheque Deposit","Fixed Deposit Maturity","InterAccount Transfer","Account Status","Status Order","EFT Effected"," ATM Application Failed","ATM Collection",MSACCO,"Member Changes","Cashier Below Limit","Cashier Above Limit","Chq Book","Bankers Cheque","Teller Cheque Transfer","Defaulter Loan Issued",Bonus,Dividend,Bulk,"Standing Order","Loan Bill Due","POS Deposit","Mini Bonus","Leave Application","Loan Witness";
        TotalOffset: Decimal;
        Vend: Record Vendor;
        GLAcc: Record "G/L Account";
        CompInfo: Record "Company Information";
        EndDateSalo: Date;
        TotalLoans: Decimal;
        "******************************************************Controls": Integer;
        ApplicationDetailsEdit: Boolean;
        DisbursementEdit: Boolean;
        ApprovedEdit: Boolean;
        Temp: Record "User Setup";
        MicroDef: Text;
        initDF: DateFormula;
        AddToExisting: Boolean;
        infoVisible: Boolean;
        MemberActivities: Codeunit "Member Activities";
        LoanSecurity: Record "Loan Security";
        LoanRec: Record Loans;
        Appraisal: Record "Loan Appraisal";
        SendBool: Boolean;
        CancelBool: Boolean;
        SaccoActivities: Codeunit "Sacco Activities";
        ProductSetup: Record "Product Setup";
        ChkBool: Boolean;
        EFTBool: Boolean;

    procedure GetAdjustedApprovedAmount()
    var
        PCharges: Record "Loan Charges";
        LProduct: Record "Product Setup";
        LoanAmount1: Decimal;
        PChrgAmt: Decimal;
        GL: Code[20];
        EDuty: Decimal;
        Members: Record Members;
        Continue: Boolean;
        Value: Decimal;
        otherComm: Record "Other Committments Clearance";
    begin

        if not Rec.Posted then begin

            Rec.Testfield("Top Up Amount");
            Rec.CalcFields("Top Up Amount", "Loan Charges");
            Rec."Requested Amount" := Rec."Top Up Amount";
            PChrgAmt := 0;
            LoanAmount1 := Rec."Top Up Amount";

            PChrgAmt := Rec."Loan Charges";

            Rec."Requested Amount" := PChrgAmt + LoanAmount1;
            Rec.Validate("Requested Amount");
        end;
    end;


    local procedure UpdateFields()
    begin
        if Rec.Status = Rec.Status::Open then begin
            ApplicationDetailsEdit := true;
            SendBool := true;
            CancelBool := false;

        end
        else begin
            ApplicationDetailsEdit := true;
            SendBool := false;
            CancelBool := false;
        end;

        if Rec.Status = Rec.Status::Pending then begin
            CancelBool := true;
        end;
        if Rec.Status = Rec.Status::Approved then
            ApprovedEdit := true
        else
            ApprovedEdit := false;

        if Rec."Mode of Disbursement" = Rec."Mode of Disbursement"::Cheque then
            ChkBool := true
        else
            ChkBool := false;
        if Rec."Mode of Disbursement" = Rec."Mode of Disbursement"::"EFT/RTGS" then
            EFTBool := true
        else
            EFTBool := false;

    end;

    local procedure SendNotifications()
    var
        MemberActivities: Codeunit "Member Activities";
        Msg: Text;
        Member: Record Members;
        SMSSource: Enum "SMS Source Enum";
        ProductSetup: Record "Product Setup";
        SenderAddress: Text;
        SenderName: Text;
        CompanyInfo: Record "Company Information";

    begin


        Member.Get(Rec."Member No.");
        ProductSetup.Get(Rec."Loan Product Type");
        //TestField("Disbursement Account No");
        CompanyInfo.get;
        CompInfo.get;

        IF NOT Rec."SMS Sent" THEN BEGIN
            Msg := 'Dear ' + Member.Name + ', Your ' + ProductSetup.Description + ' of KES ' + FORMAT(Rec."Requested Amount") + 'has been processed awaiting approval.';
            MemberActivities.SendSms(SMSSource::"Loan Application", Member."Mobile Phone No.", Msg, Rec."Loan No.", Rec."Disbursement Account No", true, FALSE);
        END;




        /*

                if SMTPSetup.Get then begin

                    CompanyInfo.Get;
                    SenderName := CompanyInfo.Name;
                    SenderAddress := SMTPSetup."User ID";
                    if SenderName = '' then
                        SenderName := COMPANYNAME;

                            if SaccoActivities.ValidEmailAddress(SenderAddress) then begin
                                 SMTP.CreateMessage(SenderName, SenderAddress, Member."E-Mail", 'LOAN APPLICATION: ' + UpperCase(SenderName), '', true);


                                 //SMTP.AppendBody('<img src="data:image/png;base64,'+MemberActivities.Base64Header+'" alt="Red dot" />');
                                 //SMTP.AppendBody('<br><br>');
                                 SMTP.AppendBody('Dear ' + Member.Name);
                                 SMTP.AppendBody('<br><br>');
                                 SMTP.AppendBody('We have received your ' + ProductSetup.Description + ' of KES ' + Format("Requested Amount") + '. If Approved it will be disbursed into your Account.');
                                 SMTP.AppendBody('<br><br>');
                                 LoanSecurity.Reset;
                                 LoanSecurity.SetRange("Loan No.", "Loan No.");
                                 LoanSecurity.SetRange("SMS Sent", false);
                                 LoanSecurity.SetFilter("Account No.", '<>%1', '');
                                 if LoanSecurity.FindFirst then begin
                                     SMTP.AppendBody('<b>LOAN SECURITY</b>');
                                     SMTP.AppendBody('<table>');
                                     SMTP.AppendBody('<tr>');
                                     SMTP.AppendBody('<th>Security Type</th>');
                                     SMTP.AppendBody('<th>Account No.</th>');
                                     SMTP.AppendBody('<th>Collateral No.</th>');
                                     SMTP.AppendBody('<th>Name</th>');
                                     SMTP.AppendBody('<th>Amount Guaranteed</th>');
                                     SMTP.AppendBody('</tr>');

                                     repeat

                                         SMTP.AppendBody('<tr>');
                                         SMTP.AppendBody('<td>' + Format(LoanSecurity."Guarantor Type") + '</td>');
                                         SMTP.AppendBody('<td>' + LoanSecurity."Account No." + '</td>');
                                         SMTP.AppendBody('<td>' + LoanSecurity."Collateral Reg. No." + '</td>');
                                         SMTP.AppendBody('<td>' + LoanSecurity.Name + '</td>');
                                         SMTP.AppendBody('<td>' + Format(LoanSecurity."Amount Guaranteed") + '</td>');
                                         SMTP.AppendBody('</tr>');

                                     until LoanSecurity.Next = 0;
                                     SMTP.AppendBody('</table>');

                                 end;

                                 SMTP.AppendBody('<br><br>');
                                 SMTP.AppendBody('Kind Regards,');
                                 SMTP.AppendBody('<br>');
                                 SMTP.AppendBody('<hr>');


                                 if SMTP.TrySend then; 


                             end;
                end;*/

    end;

    local procedure SendGuarantorApprovalNotifications()
    var
        Member: Record Members;
        ProductSetup: Record "Product Setup";
        SaccoSetup: Record "Sacco Setup";
        MessageText: Text;
        SMSSource: Enum "SMS Source Enum";
    begin
        ProductSetup.Get(Rec."Loan Product Type");
        SaccoSetup.Get();

        LoanSecurity.Reset();
        LoanSecurity.SetRange("Loan No.", Rec."Loan No.");
        LoanSecurity.SetRange("Self Guarantee", false);
        LoanSecurity.SetRange(Substituted, false);
        LoanSecurity.SetRange("SMS Sent", false);
        LoanSecurity.SetFilter("Account No.", '<>%1', '');

        if LoanSecurity.FindSet() then
            repeat
                if (LoanSecurity."Member No" <> Rec."Member No.") and Member.Get(LoanSecurity."Member No") then
                    if Member."Mobile Phone No." <> '' then begin
                        MessageText := StrSubstNo(
                            'Dear %1, you have guaranteed %2 %3 loan of KES %4, with KES %5 guaranteed. Call %6 if in dispute.',
                            Member.Name,
                            Rec."Member Name",
                            ProductSetup.Description,
                            Format(Rec."Requested Amount"),
                            Format(LoanSecurity."Amount Guaranteed"),
                            SaccoSetup."Sacco Contacts");

                        MemberActivities.SendSms(
                            SMSSource::"Loan Guarantors",
                            Member."Mobile Phone No.",
                            MessageText,
                            Rec."Loan No.",
                            Rec."Disbursement Account No",
                            true,
                            false);

                        LoanSecurity."SMS Sent" := true;
                        LoanSecurity.Modify();
                    end;
            until LoanSecurity.Next() = 0;
    end;

    local procedure CheckControls()
    var
        ScheduleofProperties: Record "Schedule of Properties";
        TopUp: Record "Loan Top Up";
        Loans: Record Loans;
        Legacy: Codeunit Legacy;

    begin

        Rec.TestField("Main Sector Code");
        Rec.TestField("Sub-Sector Level 1 Code");
        Rec.TestField("Sub-Sector Level 2 Code");

        ProductSetup.Reset;
        ProductSetup.SetRange("Product ID", Rec."Loan Product Type");
        ProductSetup.SetRange("Schedule of Property Mandatory", true);
        //ProductSetup.SETRANGE("No Guarantee",FALSE);
        if ProductSetup.FindFirst then begin
            ScheduleofProperties.Reset;
            ScheduleofProperties.SetRange("Loan No.", Rec."Loan No.");
            ScheduleofProperties.SetFilter("Estimated Value", '>0');
            if not ScheduleofProperties.FindFirst then
                Error('Capture Schedule of Properties');

        end;

        Rec.TestField("Repay Mode");
        Rec.CalcFields("Total Guaranteed");

        ProductSetup.Get(Rec."Loan Product Type");

        if ProductSetup."Appraise Security" then
            if (Rec."Total Guaranteed" < Rec."Requested Amount") then
                Error('Loan Not Fully Guaranteed');


        // TopUp.Reset();
        // TopUp.SetRange("Loan No.", "Loan No.");
        // TopUp.Setfilter("Principle Top Up", '>0');
        // if TopUp.FindFirst() then begin
        //     repeat
        //         Loans.get(TopUp."Loan Top Up");
        //         Loans.CalcFields("Total Outstanding Balance");
        //         if (TopUp."Interest Top Up" + TopUp."Principle Top Up") > Loans."Total Outstanding Balance" then
        //             Error('Top Up Amounts needs to be re-calculated. Current Balance has changed');
        //     until TopUp.next = 0;
        // end;

        if Rec."Salary Appraisal No." = '' then
            Error('Loan Not Appraised');
    end;

    local procedure UpdateSmsCharge()
    var
        LoanChrgs: Record "Loan Charges";
        LoanGuarantors: Record "Loan Security";
        GuarantorsCount: Integer;
    begin
        LoanChrgs.Reset();
        LoanChrgs.SetRange("Loan No.", Rec."Loan No.");
        LoanChrgs.SetRange("Loan Product Type", Rec."Loan Product Type");
        LoanChrgs.SetRange("Is Sms Charge", true);
        if LoanChrgs.FindFirst() then begin

            LoanGuarantors.Reset();
            LoanGuarantors.SetRange("Self Guarantee", false);
            LoanGuarantors.SetRange("Loan No.", Rec."Loan No.");
            if LoanGuarantors.FindFirst() then
                GuarantorsCount := LoanGuarantors.Count();

            LoanChrgs.Amount += (GuarantorsCount + 2) * LoanChrgs.Amount;
            LoanChrgs."Excise Duty" += (GuarantorsCount + 2) * LoanChrgs.Amount;
            LoanChrgs.Modify();

        end;
    end;
}

