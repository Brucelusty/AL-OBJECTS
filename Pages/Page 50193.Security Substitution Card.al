
Page 50193 "Security Substitution Card"
{
    DeleteAllowed = false;
    PageType = Card;
    SourceTable = "Security Sub.";
    Caption = 'Guarantor/Collateral Substitution';
    PromotedActionCategories = 'New,Process,Report,Post Changes,Approval Request';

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
                field(Status; Rec.Status)
                {
                    ApplicationArea = Basic;
                }
                field(PostedBy; Rec."Posted By")
                {
                    ApplicationArea = Basic;
                }
                field(CapturedBy; Rec."Captured By")
                {
                    ApplicationArea = Basic;
                }
                field(Date; Rec.Date)
                {
                    ApplicationArea = Basic;
                }
                field(LoanNo; Rec."Loan No.")
                {
                    ApplicationArea = Basic;
                }
                field(Posted; Rec.Posted)
                {
                    ApplicationArea = Basic;
                }
                field(GlobalDimension1Code; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(GlobalDimension2Code; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
            }

            part(Control9; "Security Sub. Lines")
            {
                SubPageLink = "Loan No." = field("Loan No."),
                              "Header No." = field("No.");
            }

        }
    }

    actions
    {
        area(navigation)
        {
            group(ActionGroup22)
            {
                action("Post Changes")
                {
                    ApplicationArea = Basic;
                    Image = Process;
                    Promoted = true;
                    PromotedCategory = category4;

                    trigger OnAction()
                    var
                        Text002: label 'Are you sure you want to convert this application to membership?';
                        SecuritySubLines: Record "Security Sub. Lines";
                        LoanSecurity: Record "Loan Security";
                    begin
                        Rec.TestField(Posted, false);
                        Rec.TestField(Status, Rec.Status::Approved);

                        if Confirm('Are you sure you want to post this change?') then begin

                            CalculateGuarantorshipSummary;

                            SecuritySubLines.Reset;
                            SecuritySubLines.SetRange(SecuritySubLines."Header No.", Rec."No.");
                            SecuritySubLines.SetRange(SecuritySubLines."Loan No.", Rec."Loan No.");
                            if SecuritySubLines.Find('-') then begin
                                repeat

                                    LoanSecurity.Reset;
                                    LoanSecurity.SetRange(LoanSecurity."Loan No.", SecuritySubLines."Loan No.");
                                    LoanSecurity.SetRange(LoanSecurity."Account No.", SecuritySubLines."Account No.");
                                    if LoanSecurity.Find('-') then begin
                                        repeat
                                            LoanSecurity."Substituted Member" := SecuritySubLines."Substituted Member";
                                            LoanSecurity.Substituted := SecuritySubLines.Substituted;
                                            LoanSecurity."Amount Guaranteed" := SecuritySubLines."Amount Guaranteed";
                                            LoanSecurity."Current Committed" := SecuritySubLines."Current Committed";
                                            LoanSecurity.Modify;
                                        until LoanSecurity.Next = 0;
                                    end
                                    else begin

                                        LoanSecurity.Init;
                                        LoanSecurity."Loan No." := SecuritySubLines."Loan No.";
                                        LoanSecurity."Substituted Member" := SecuritySubLines."Substituted Member";
                                        LoanSecurity."Guarantor Type" := SecuritySubLines."Guarantor Type";
                                        LoanSecurity.Validate("Account No.", SecuritySubLines."Account No.");
                                        LoanSecurity.Validate("Collateral Reg. No.", SecuritySubLines."Collateral Reg. No.");
                                        LoanSecurity.Validate("Amount Guaranteed", SecuritySubLines."Amount Guaranteed");
                                        LoanSecurity."Current Committed" := SecuritySubLines."Current Committed";
                                        LoanSecurity.Insert;
                                    end;

                                until SecuritySubLines.Next = 0;


                                Rec."Posted By" := UserId;
                                Rec.Posted := true;

                                Rec.Modify;
                                Message('Changes successfully updated');


                            end;


                        end;
                    end;
                }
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
                    PromotedCategory = category5;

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
                        CalwideApprovals.CreateCustomTracker(VarVariant, Rec."No.", 0, Documenttype::"Guarantor Sub.", Rec."Global Dimension 1 Code", Rec."Global Dimension 2 Code", 0);
                    end;
                }
                action(CancelApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Cancel Approval Re&quest';
                    Image = Cancel;
                    Promoted = true;
                    PromotedCategory = category5;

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
                    PromotedCategory = Category5;

                    trigger OnAction()
                    var
                        ApprovalEntries: Page "Approval Entries";
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        RecRef: RecordRef;
                        DocumentType: Enum "Custom Document Type";
                        VarVariant: Variant;
                        ApprovalTracker: Record "Approval Tracker";
                    begin
                        VarVariant := Rec;
                        RecRef.GetTable(VarVariant);
                        DocumentType := Documenttype::"Guarantor Sub.";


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
        UpdateControl;
    end;

    trigger OnAfterGetRecord()
    begin
        UpdateControl;
    end;

    trigger OnOpenPage()
    begin
        UpdateControl;
    end;

    var
        UserSetup: Record "User Setup";
        ProductSetup: Record "Product Setup";
        Members: Record Members;
        MemberActivities: Codeunit "Member Activities";
        Source: Enum "SMS Source Enum";

    local procedure UpdateControl()
    begin


        if Rec.Status = Rec.Status::Open then
            CurrPage.Editable := true
        else
            CurrPage.Editable := false;
    end;

    local procedure CheckControls()
    begin
        Rec.Date := Today;
        Rec."Captured By" := UserId;
        Rec.Modify;


        Rec.TestField("Member No.");
        Rec.TestField("Loan No.");

        UserSetup.Get(UserId);
        UserSetup.TestField("Global Dimension 2 Code");

        if Rec."Global Dimension 2 Code" <> UserSetup."Global Dimension 2 Code" then begin
            Rec."Global Dimension 2 Code" := UserSetup."Global Dimension 2 Code";
            Rec.Modify;
        end;

        CalculateGuarantorshipSummary;
    end;


    procedure CalculateGuarantorshipSummary()
    var
        RequestedAmount: Decimal;
        ApprovedAmount: Decimal;
        TotalGuaranteed: Decimal;
        GuarantorshipBalance: Decimal;
        Loans: Record Loans;
        LoanSec: Record "Security Sub. Lines";
    begin

        RequestedAmount := 0;
        ApprovedAmount := 0;
        TotalGuaranteed := 0;
        GuarantorshipBalance := 0;

        if Loans.Get(Rec."Loan No.") then begin
            RequestedAmount := Loans."Requested Amount";
            ApprovedAmount := Loans."Approved Amount";
        end;

        LoanSec.Reset;
        LoanSec.SetRange("Header No.", Rec."No.");
        LoanSec.SetRange("Loan No.", Rec."Loan No.");
        LoanSec.SetRange(Substituted, false);
        if LoanSec.Find('-') then begin
            repeat
                TotalGuaranteed += LoanSec."Amount Guaranteed";
            until LoanSec.Next = 0;
        end;

        ProductSetup.Get(Loans."Loan Product Type");

        if ProductSetup."Minimum Guarantors" > 0 then begin
            if ProductSetup."Guarantorship Type" = ProductSetup."guarantorship type"::Amount then begin

                /*GuarantorshipBalance := ApprovedAmount - TotalGuaranteed;
                if GuarantorshipBalance > 0 then
                    Error('Loan Not Fully Guaranteed. \Approved Amt: %1\TotalGuaranteed %2', ApprovedAmount, TotalGuaranteed);
                */
            end;
        end;
    end;


    procedure SendLoanSMS(LoanSec: Record "Security Sub. Lines")
    var
        CompInfo: Record "Company Information";
        Loans: Record Loans;
    begin

        CompInfo.Get();
        Loans.Get(Rec."Loan No.");

        LoanSec.Reset;
        LoanSec.SetRange("Header No.", Rec."No.");
        LoanSec.SetRange("Loan No.", Rec."Loan No.");
        LoanSec.SetRange("New Security", true);
        if LoanSec.Find('-') then begin
            repeat

                if Members.Get(LoanSec."Member No") then begin

                    CompInfo.Get;
                    MemberActivities.SendSms(Source::"Loan Guarantors", Members."Mobile Phone No.", 'Your have guaranteed  ' + LoanSec."Loanee Name" + ' ' + Loans."Loan Product Type Name" + ' Loan of ' + Format(Loans."Approved Amount") +
                   '. If in dispute call' + ' ' + CompInfo."Phone No.", Rec."Loan No.", Loans."Disbursement Account No", true, false);

                end;
            until LoanSec.Next = 0;
        end;
    end;
}

