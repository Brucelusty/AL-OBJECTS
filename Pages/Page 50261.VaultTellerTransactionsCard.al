#pragma warning disable AA0005, AA0008, AA0018, AA0021, AA0072, AA0137, AA0201, AA0206, AA0218, AA0228, AL0424, AW0006 // ForNAV settings
Page 50261 "Treasury/Teller Trans. Card"
{
    DeleteAllowed = false;
    PageType = Card;
    SourceTable = "Treasury/Teller Transactions";

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';
                field("Code"; Rec.Code)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(TransactionType; Rec."Transaction Type")
                {
                    ApplicationArea = Basic;
                    Editable = TransType;
                }
                field(From; Rec."From Account")
                {
                    ApplicationArea = Basic;
                    Caption = 'From';
                    Editable = FrAccount;
                }
                field(FromTill; Rec."From Till")
                {
                    ApplicationArea = Basic;
                }
                field(FromBalance; Rec."From Balance")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                    Visible = true;
                }
                field(FromBank; Rec."From Bank")
                {
                    ApplicationArea = Basic;
                }
                field("To"; Rec."To Account")
                {
                    ApplicationArea = Basic;
                    Caption = 'To';
                    Editable = ToAccount;
                }
                field(ToTill; Rec."To Till")
                {
                    ApplicationArea = Basic;
                }
                field(ToBank; Rec."To Bank")
                {
                    ApplicationArea = Basic;
                }
                field(ToBalance; Rec."To Balance")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                    Visible = TreasuryEditable;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(Amount; Rec.Amount)
                {
                    ApplicationArea = Basic;
                    Editable = Amnt;
                }
                field(CurrencyCode; Rec."Currency Code")
                {
                    ApplicationArea = Basic;
                    Editable = Currr;
                    Visible = false;
                }
                field(ChequeDocumentNo; Rec."External Document No.")
                {
                    ApplicationArea = Basic;
                    Caption = 'Cheque/Document No.';
                    Editable = ExternDoc;
                }
                field(Issued; Rec.Issued)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(DateIssued; Rec."Date Issued")
                {
                    ApplicationArea = Basic;
                    Editable = true;
                }
                field(TimeIssued; Rec."Time Issued")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(IssuedBy; Rec."Issued By")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(Received; Rec.Received)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(DateReceived; Rec."Date Received")
                {
                    ApplicationArea = Basic;
                }
                field(TimeReceived; Rec."Time Received")
                {
                    ApplicationArea = Basic;
                }
                field(ReceivedBy; Rec."Received By")
                {
                    ApplicationArea = Basic;
                }
                field(Posted; Rec.Posted)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(TotalCashonTreasuryTellerCoinage; Rec."Total Cash on Treasury Coinage")
                {
                    ApplicationArea = Basic;
                    Caption = 'Total Cash on Treasury/Teller Coinage';
                }
                field(CapturedBy; Rec."Captured By")
                {
                    ApplicationArea = Basic;
                }
                field(Type; Rec.Type)
                {
                    ApplicationArea = Basic;
                    Editable = Typee;
                }
                field(ExcessShortageAmount; Rec."Excess/Shortage Amount")
                {
                    ApplicationArea = Basic;
                    Editable = Excess;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
            }
            part(Control34; Coinage)
            {
                SubPageLink = No = field(Code);
            }
        }
    }

    actions
    {
        area(processing)
        {
            action("Validate Tills")
            {
                ApplicationArea = Basic;
                Image = Interaction;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    SaccoActivities: Codeunit "Sacco Activities";
                begin
                    Rec.Testfield(Posted, False);
                    Rec.Validate("From Account");
                    Rec.Validate("To Account");
                    Rec.Modify;


                end;
            }
            action("Issue/Return")
            {
                ApplicationArea = Basic;
                Caption = 'Issue/Return';
                Image = Interaction;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    SaccoActivities: Codeunit "Sacco Activities";
                begin
                    /*
                    IF "Transaction Type"="Transaction Type"::"Inter Teller Transfers" THEN BEGIN
                      IF Status<>Status::Approved THEN
                        ERROR('Transaction must be approved');
                    END;
                    */

                    if Rec."External Document No." = '' then
                        Error(Error002);

                    SaccoActivities.PostTreasuryTellerIssue(Rec);

                end;
            }
            separator(Action31)
            {
            }
            action(Receive)
            {
                ApplicationArea = Basic;
                Caption = 'Receive';
                Image = ReceiveLoaner;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    SaccoActivities: Codeunit "Sacco Activities";
                begin
                    //IF Status<>Status::Approved THEN
                    //  ERROR('Transaction must be approved');

                    SaccoActivities.PostTreasuryTellerReceive(Rec);
                end;
            }
            action("Coinage Report")
            {
                ApplicationArea = Basic;
                Image = Report2;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    TreasuryTellerTransactions.Reset;
                    TreasuryTellerTransactions.SetRange(Code, Rec.Code);
                    if TreasuryTellerTransactions.FindFirst then
                        Report.Run(Report::"End of Day Coinage Report", true, false, TreasuryTellerTransactions);
                end;
            }
            action("EOD Report")
            {
                ApplicationArea = Basic;
                Image = Report2;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    TreasuryTellerTransactions.Reset;
                    TreasuryTellerTransactions.SetRange(Code, Rec.Code);
                    if TreasuryTellerTransactions.FindFirst then
                        Report.Run(Report::"EOD Report", true, false, TreasuryTellerTransactions);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        UpdateControls;
        SetControlAppearance;
    end;

    trigger OnInit()
    begin
        UpdateControls;
    end;

    trigger OnOpenPage()
    begin
        if Rec.Posted = true then
            CurrPage.Editable := false;
    end;

    var
        TransType: Boolean;
        FrAccount: Boolean;
        ToAccount: Boolean;
        Amnt: Boolean;
        Currr: Boolean;
        ExternDoc: Boolean;
        Excess: Boolean;
        Cnage: Boolean;
        Typee: Boolean;
        OpenApprovalEntriesExistForCurrUser: Boolean;
        OpenApprovalEntriesExist: Boolean;
        VarVariant: Variant;
        BUser: Record "Banking User Setup";
        TreasuryEditable: Boolean;
        DocMustbeOpen: label 'This application request must be open';
        DocMustbePending: label 'This application request must be Pending';
        Error001: label 'Kindly ensure Amount is Equal to Coinage Amount';
        Error002: label 'Document No./Cheque No. Must have a value';
        TreasuryTellerTransactions: Record "Treasury/Teller Transactions";

    local procedure UpdateControls()
    begin
        if (Rec.Issued = Rec.Issued::Yes) or (Rec.Received = Rec.Received::Yes) then begin
            TransType := false;
            FrAccount := false;
            ToAccount := false;
            Amnt := false;
            Excess := false;
            Currr := false;
            Cnage := false;
            ExternDoc := false;
            Typee := false;
        end else begin
            TransType := true;
            FrAccount := true;
            ToAccount := true;
            Amnt := true;
            Excess := true;
            Currr := true;
            Cnage := true;
            ExternDoc := true;
            Typee := true;

        end;

        TreasuryEditable := true;
        BUser.Reset;
        BUser.SetRange("User Name", UserId);
        BUser.SetRange(Type, BUser.Type::Cashier);
        if BUser.FindFirst then
            TreasuryEditable := false;
    end;

    local procedure SetControlAppearance()
    var
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
    begin

        OpenApprovalEntriesExistForCurrUser := ApprovalsMgmt.HasOpenApprovalEntriesForCurrentUser(Rec.RecordId);
        OpenApprovalEntriesExist := ApprovalsMgmt.HasOpenApprovalEntries(Rec.RecordId);
    end;
}

