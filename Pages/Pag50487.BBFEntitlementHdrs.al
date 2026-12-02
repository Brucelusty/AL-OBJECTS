Page 50487 "BBF Entitlement Headers"
{
    DeleteAllowed = false;
    PageType = Card;
    Caption = 'BEF Claim Header';
    SourceTable = "BBF Entitlement Header";

    layout
    {
        area(content)
        {
            group(General)
            {
                field(RecID; Format(Rec.RecordId))
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field(No; Rec."No.")
                {
                    ApplicationArea = Basic;
                }
                field(MemberNo; Rec."Member No")
                {
                    ApplicationArea = Basic;
                }
                field("Is Couple"; Rec."Is Couple")
                {
                    ApplicationArea = Basic;

                }
                field(Date; Rec.Date)
                {
                    ApplicationArea = Basic;
                }
                field(CapturedBy; Rec."Captured By")
                {
                    ApplicationArea = Basic;
                    Editable = true;
                    Enabled = false;
                }
                field(Amount; Rec.Amount)
                {
                    ApplicationArea = Basic;

                }
                field(AccountName; Rec."Account Name")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(Type; Rec.Type)
                {
                    ApplicationArea = Basic;
                }
                field("Claim Type"; Rec."Claim Type")
                {
                    Caption = 'BEF Claim Type';

                    trigger OnValidate()
                    begin
                        Rec."Date of Demise" := 0D;
                        Rec."Death Certificate No." := '';

                        if Rec."Claim Type" = Rec."Claim Type"::Death then
                            DemiseDet := true
                        else
                            DemiseDet := false;
                        if Rec."Claim Type" = Rec."Claim Type"::"Medical Claim" then
                            DischargeDet := true
                        else
                            DischargeDet := false;
                    end;
                }
                field("Date of Discharge"; Rec."Date of Discharge")
                {
                    ApplicationArea = Basic;
                    Enabled = DischargeDet;
                }
                field("Date of Demise"; Rec."Date of Demise")
                {
                    ApplicationArea = Basic;
                    Enabled = DemiseDet;
                }
                field("Death Certificate No."; Rec."Death Certificate No.")
                {
                    ApplicationArea = Basic;
                    Enabled = DemiseDet;
                }
                field(GlobalDimension1Code; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = Basic;

                }
                field(GlobalDimension2Code; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = Basic;

                }
                field(ResponsibilyCenter; Rec."Responsibility Center")
                {
                    ApplicationArea = Basic;

                }
                field(PaymentReleaseDate; Rec."Payment Release Date")
                {
                    ApplicationArea = Basic;
                }
                field("Paying Bank"; Rec."Paying Bank")
                {
                    Editable = PayingBank;
                    ApplicationArea = All;
                }
                field("Paying Bank Name"; Rec."Paying Bank Name")
                {
                    Editable = false;
                }
                field("Pay Mode"; Rec."Pay Mode")
                {
                    ApplicationArea = All;
                }
                field("Cheque No."; Rec."Cheque No.")
                {
                    ApplicationArea = All;
                }
                field(Posted; Rec.Posted)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
            }
            group("Collector Details")
            {
                field("Collector Name"; Rec."Collector Name")
                {
                    ApplicationArea = All;
                }
                field("Collector ID"; Rec."Collector ID")
                {
                    ApplicationArea = All;
                }
                field("Collector Mobile No."; Rec."Collector Mobile No.")
                {
                    ApplicationArea = All;
                }
                field("Collector Relationship"; Rec."Collector Relationship")
                {
                    ApplicationArea = All;
                }

            }
            part(Control11; "BBF Entitlement Lines")
            {
                SubPageLink = "Header No" = field("No.");

            }
        }
    }

    actions
    {
        area(processing)
        {
            group(Functions)
            {
                Caption = '&Functions';
                action(Post)
                {
                    ApplicationArea = Basic;
                    Image = PostBatch;
                    Promoted = true;
                    PromotedCategory = Process;
                    PromotedIsBig = true;

                    trigger OnAction()
                    var
                        MActivities: Codeunit "Member Activities";
                    begin
                        MActivities.PostSinkClaims(Rec);
                    end;
                }
                action("Mandatory Requirements")
                {
                    // ApplicationArea = Basic;
                    // Image = RegisteredDocs;
                    // Promoted = true;
                    // PromotedCategory = "Report";
                    // PromotedIsBig = true;
                    // RunObject = Page "Required Documents";
                    // RunPageLink = "Loan No." = field("No.");
                }

                action(Print)
                {
                    Image = PrintForm;
                    Promoted = true;
                    PromotedCategory = "Report";
                    PromotedIsBig = true;
                    Caption = 'BBF Report';

                    ApplicationArea = All;

                    trigger OnAction()
                    var
                        BBF: Record "BBF Entitlement Header";
                    begin
                        BBF.Reset;
                        BBF.SetRange("No.", Rec."No.");
                        if BBF.FindFirst then
                            REPORT.Run(Report::"BBF Report", true, false, BBF);
                    end;
                }
                action(PrintBBF)
                {
                    Image = PrintForm;
                    Promoted = true;
                    PromotedCategory = "Report";
                    PromotedIsBig = true;
                    Caption = 'BBF Claim Report';
                    visible = false;

                    ApplicationArea = All;

                    trigger OnAction()
                    var
                        BBF: Record "BBF Entitlement Header";
                    begin
                        BBF.Reset;
                        BBF.SetRange("No.", Rec."No.");
                        if BBF.FindFirst then
                            REPORT.Run(Report::"BBF Claim Report", true, false, BBF);
                    end;
                }


                action(ReOpenDocument)
                {
                    ApplicationArea = Basic;
                    Caption = 'ReOpen Document';
                    Image = ReOpen;
                    Promoted = true;
                    PromotedCategory = Category9;

                    trigger OnAction()
                    var
                        MsgOnDoc: label 'Document has been Opened. Please send approval request before you can continue.';
                    begin

                        if Rec.Posted = false then begin
                            Rec.Status := Rec.Status::Open;
                            Rec.Modify;
                            Message(MsgOnDoc);
                        end;
                    end;
                }
                action(CancelDocument)
                {
                    ApplicationArea = Basic;
                    Caption = 'Cancel Document';
                    Image = Cancel;
                    Promoted = true;
                    PromotedCategory = Category4;
                    PromotedIsBig = true;

                    trigger OnAction()
                    var
                        Text000: label 'Are you sure you want to cancel this Document?';
                        Text001: label 'You have selected not to Cancel the Document';
                    begin
                    end;
                }


            }
            group(RequestApproval)
            {
                Caption = 'Request Approval';
                action(SendApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Send A&pproval Request';
                    Image = SendApprovalRequest;
                    Promoted = true;
                    PromotedCategory = Category9;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        CalwideApprovals: Codeunit "Calwide Approvals";
                        DocumentType: Enum "Custom Document Type";
                    begin


                        Rec.TestField(Amount);
                        Rec.TestField("Collector ID");
                        Rec.TestField("Collector Name");
                        Rec.TestField("Collector Mobile No.");

                        VarVariant := Rec;
                        CalwideApprovals.CreateCustomTracker(VarVariant, Rec."No.", 0, DocumentType::"BBF Claims", Rec."Global Dimension 1 Code", Rec."Global Dimension 2 Code", 0);
                    end;
                }
                action(CancelApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Cancel Approval Re&quest';
                    Enabled = OpenApprovalEntriesExist;
                    Image = Cancel;
                    Promoted = true;
                    PromotedCategory = Category9;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        CalwideApprovals: Codeunit "Calwide Approvals";
                    begin
                        Rec.TestField(Status, Rec.Status::Pending);

                        VarVariant := Rec;
                        CalwideApprovals.CancelTracker(VarVariant, Rec."No.");
                    end;
                }
            }
            group(Navigate)
            {
                Caption = 'Navigate';
                action(Approvals)
                {
                    ApplicationArea = Basic;
                    Caption = 'Approvals';
                    Image = Approvals;
                    Promoted = true;
                    PromotedCategory = Category9;

                    trigger OnAction()
                    var
                        ApprovalEntries: Page "Approval Entries";
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                    begin

                        ApprovalsMgmt.OpenApprovalEntriesPage(Rec.RecordId)
                    end;
                }
            }
            group(Approval)
            {
                Caption = 'Approval';
                action(Approve)
                {
                    ApplicationArea = Basic;
                    Caption = 'Approve';
                    Image = Approve;
                    Promoted = true;
                    PromotedCategory = Category4;
                    PromotedIsBig = true;
                    Visible = OpenApprovalEntriesExistForCurrUser;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                    begin
                        ApprovalsMgmt.ApproveRecordApprovalRequest(Rec.RecordId)
                    end;
                }
                action(Reject)
                {
                    ApplicationArea = Basic;
                    Caption = 'Reject';
                    Image = Reject;
                    Promoted = true;
                    PromotedCategory = Category4;
                    PromotedIsBig = true;
                    Visible = OpenApprovalEntriesExistForCurrUser;


                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                    begin
                        ApprovalsMgmt.RejectRecordApprovalRequest(Rec.RecordId)
                    end;
                }
                action(Delegate)
                {
                    ApplicationArea = Basic;
                    Caption = 'Delegate';
                    Image = Delegate;
                    Promoted = true;
                    PromotedCategory = Category4;
                    Visible = OpenApprovalEntriesExistForCurrUser;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                    begin
                        ApprovalsMgmt.DelegateRecordApprovalRequest(Rec.RecordId)
                    end;
                }
                action(Comment)
                {
                    ApplicationArea = Basic;
                    Caption = 'Comments';
                    Image = ViewComments;
                    Promoted = true;
                    PromotedCategory = Category4;
                    RunObject = Page "Approval Comments";
                    RunPageLink = "Table ID" = const(39005498),
                                  "Document No." = field("No. Series");
                    Visible = OpenApprovalEntriesExistForCurrUser;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        SetControlAppearance;
        if (Rec.Status = Rec.Status::Approved) or (Rec.Status = Rec.Status::Pending) then
            CurrPage.Editable := false;
        if Rec.Status = Rec.Status::Approved then
            PayingBank := false
        else
            PayingBank := true;

        if Rec."Claim Type" = Rec."Claim Type"::Death then
            DemiseDet := true
        else
            DemiseDet := false;
        if Rec."Claim Type" = Rec."Claim Type"::"Medical Claim" then
            DischargeDet := true
        else
            DischargeDet := false;

    end;

    trigger OnOpenPage()
    begin
        SetControlAppearance;
        if (Rec.Status = Rec.Status::Approved) or (Rec.Status = Rec.Status::Pending) then
            CurrPage.Editable := false;

        if Rec.Status = Rec.Status::Approved then
            PayingBank := false
        else
            PayingBank := true;

        if Rec."Claim Type" = Rec."Claim Type"::Death then
            DemiseDet := true
        else
            DemiseDet := false;

        if Rec."Claim Type" = Rec."Claim Type"::"Medical Claim" then
            DischargeDet := true
        else
            DischargeDet := false;



    end;

    var
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
        CustomApprovals: Codeunit "Calwide Approvals";
        "NOT OpenApprovalEntriesExist": Boolean;
        OpenApprovalEntriesExistForCurrUser: Boolean;
        OpenApprovalEntriesExist: Boolean;
        VarVariant: Variant;
        PayingBank: Boolean;
        ErrMssg001: label 'Please provide mandatory documet %1';
        DemiseDet: Boolean;
        DischargeDet: Boolean;

    local procedure SetControlAppearance()
    var
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
    begin
        OpenApprovalEntriesExistForCurrUser := ApprovalsMgmt.HasOpenApprovalEntriesForCurrentUser(Rec.RecordId);
        OpenApprovalEntriesExist := ApprovalsMgmt.HasOpenApprovalEntries(Rec.RecordId);
    end;
}
