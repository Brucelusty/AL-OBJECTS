
Page 50177 "Loan Posted Card"
{
    DeleteAllowed = false;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    PageType = Card;
    SourceTable = Loans;
    PromotedActionCategories = 'New,Process,Report,Member Card,Defaulter Notices,Loan Security,Salary Details';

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
                field("Member Class"; Rec."Member Class")
                {
                    ApplicationArea = Basic;
                }
                field(FormSerialNo; Rec."Form Serial No")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                }
                field(MemberName; Rec."Member Name")
                {
                    ApplicationArea = Basic;
                    Editable = false;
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
                field(MinuteNos; Rec."Minute Nos.")
                {
                    ApplicationArea = Basic;
                    Visible = false;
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
                }
                field(ApplicationDate; Rec."Application Date")
                {
                    ApplicationArea = Basic;
                    Editable = false;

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
                field(PurposeofLoan; Rec."Purpose of Loan")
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
                field(OutstandingPrincipal; Rec."Outstanding Principal")
                {
                    ApplicationArea = Basic;
                }
                field(OutstandingInterest; Rec."Outstanding Interest")
                {
                    ApplicationArea = Basic;
                }
                field("Outstanding Insurance"; Rec."Outstanding Insurance")
                {
                    ApplicationArea = Basic;
                }
                field("Interest to Date"; IntToDate)
                {
                    ApplicationArea = Basic;
                }
                field("Prev. Interest Paid"; Rec."Prev. Interest Paid")
                {
                    ApplicationArea = Basic;
                }
                field(OutstandingPenalty; Rec."Outstanding Penalty")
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
                    Caption = 'Deposit Boosting';
                    Editable = false;
                    Visible = false;
                }
                field(ShareFinancing; Rec."Share Capital Boosting")
                {
                    ApplicationArea = Basic;
                    Caption = 'Share Financing';
                    Visible = false;

                    trigger OnValidate()
                    begin
                        if xRec."Share Capital Boosting" <> 0 then
                            if Rec."Share Capital Boosting" <= 0 then
                                Error('Share Financing Cannot be equal to Zero');
                    end;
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
                field(Status; Rec.Status)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(LoanRejectionReason; Rec."Loan Rejection Reason")
                {
                    ApplicationArea = Basic;
                    Editable = DisbursementEdit;

                    trigger OnValidate()
                    begin
                        CurrPage.Update;
                    end;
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
                field("Rescheduled Date"; LoanApp."Date Rescheduled")
                {
                    ApplicationArea = Basic;
                    Caption = '<rescheduled date>';
                }
                field(TotalGuaranteed; Rec."Total Guaranteed")
                {
                    ApplicationArea = Basic;
                }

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

                field(Posted; Rec.Posted)
                {
                    ApplicationArea = Basic;
                    Visible = true;
                    Editable = false;
                }
            }
            group(CheckoffDetails)
            {
                Caption = 'Checkoff Details';
                visible = Rec."Repay Mode" = Rec."Repay Mode"::"Check Off";

                field("Interest Checkoff Amount"; Rec."Interest Checkoff Amount")
                {
                    ApplicationArea = Basic;
                }

                field("Adj. Checkoff Amount"; Rec."Adj. Checkoff Amount")
                {
                    ApplicationArea = Basic;
                    Caption = 'Checkoff Amount';
                }
                field("Stop Interest Advice"; Rec."Stop Interest Advice")
                {
                    ApplicationArea = Basic;
                }
            }
            group(Disbursement)
            {
                field(ModeofDisbursement; Rec."Mode of Disbursement")
                {
                    ApplicationArea = Basic;
                }
                field(DisbursementAccountNo; Rec."Disbursement Account No")
                {
                    ApplicationArea = Basic;
                }
                field(ChequeNo; Rec."Cheque No.")
                {
                    ApplicationArea = Basic;
                }
                field(BatchNo; Rec."Batch No.")
                {
                    ApplicationArea = Basic;
                    Editable = ApprovedEdit;
                }

            }
            part(Control9; "Loans Summary")
            {
                SubPageLink = "Member No." = field("Member No.");
            }
        }
        area(factboxes)
        {
            part(Control8; "Loans Statistics FactBox")
            {
                SubPageLink = "Loan No." = field("Loan No.");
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
            action("Mark UnPosted")
            {
                ApplicationArea = Basic;
                Visible = false;
                trigger OnAction()
                var
                    myInt: Integer;
                    Det: REcord "Credit Ledger Entry";
                begin
                    Det.reset;
                    Det.SetRange("Loan No.", Rec."Loan No.");
                    if det.FindFirst() then
                        Error('Ledger Entry Exists');

                    If Confirm('Are you sure you want to Mark this Loan As Unposted?') then begin

                        Rec.Posted := false;
                        Rec.Modify;
                        Message('Updated');
                    end;
                end;
            }
            action("Loan Security")
            {
                ApplicationArea = Basic;
                RunObject = Page "Loan Security";
                RunPageLink = "Loan No." = field("Loan No.");
            }
            action("Salary Details")
            {
                ApplicationArea = Basic;
                Visible = false;
                RunObject = Page "Salary Details";
                RunPageLink = "Loan No" = field("Loan No.");
            }
            action("Member Card")
            {
                ApplicationArea = Basic;
                Promoted = true;
                PromotedCategory = Category4;
                PromotedIsBig = true;
                RunObject = Page "Member Card";
                RunPageLink = "No." = field("Member No.");
            }
            action("Loan Repayment Property")
            {
                ApplicationArea = Basic;
                Image = CostLedger;
                Promoted = true;
                PromotedCategory = Category4;
                RunObject = Page "Loan Repayment Property";
                RunPageLink = "Loan No" = field("Loan No.");
            }
            action("Loan Repay Modes")
            {
                ApplicationArea = Basic;
                Image = Replan;
                Visible = false;
                Promoted = true;
                PromotedCategory = Category4;
                RunObject = Page "Loan Repay Mode";
                RunPageLink = "Loan No." = field("Loan No.");
            }
        }
        area(reporting)
        {
            action("Loan Appraisal Report")
            {
                ApplicationArea = Basic;
                Image = AnalysisView;

                trigger OnAction()
                begin

                    Appraisal.Reset;
                    Appraisal.SetRange("Loan No.", Rec."Loan No.");
                    if Appraisal.FindFirst then
                        Report.Run(50304, true, false, Appraisal);
                end;
            }
            action("Loan Schedule Report")
            {
                ApplicationArea = Basic;

                trigger OnAction()
                begin

                    LoanRec.Reset;
                    LoanRec.SetRange("Loan No.", Rec."Loan No.");
                    if LoanRec.FindFirst then
                        Report.Run(Report::"Loan Repayment Schedule", true, false, LoanRec);
                end;
            }
            action("Repayment Schedule")
            {
                ApplicationArea = Basic;
                Visible = false;
                trigger OnAction()

                begin

                    LoanRec.Reset;
                    LoanRec.SetRange("Loan No.", Rec."Loan No.");
                    if LoanRec.FindFirst then
                        Report.Run(Report::"Static Loan Repayment Schedule", true, false, LoanRec);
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
            group("Defaulter Notices")
            {
                Image = ResourcePlanning;
            }
            action("Defaulter 1st Notice")
            {
                ApplicationArea = Basic;
                Caption = 'Defaulter 1st Notice';
                Image = DefaultFault;
                Promoted = true;
                PromotedCategory = category5;

                trigger OnAction()
                begin
                    LoanApp.Reset;
                    LoanApp.SetRange(LoanApp."Loan No.", Rec."Loan No.");
                    if LoanApp.Find('-') then begin
                        Report.Run(Report::"Defaulter Notice-1", true, false, LoanApp)
                    end;
                    //def:=TODAY;
                    //MODIFY;
                end;
            }
            action("Defaulter 2nd Notice")
            {
                ApplicationArea = Basic;
                Caption = 'Defaulter 2nd Notice';
                Image = FaultDefault;
                Promoted = true;
                PromotedCategory = category5;
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    LoanApp.Reset;
                    LoanApp.SetRange(LoanApp."Loan No.", Rec."Loan No.");
                    if LoanApp.Find('-') then begin
                        Report.Run(Report::"Defaulter Notice-2", true, false, LoanApp)
                    end;
                    //"BDE Type":=TODAY;
                    //MODIFY;
                end;
            }
            action("Defaulter Final Notice")
            {
                ApplicationArea = Basic;
                Caption = 'Defaulter Final Notice';
                Image = LimitedCredit;
                Promoted = true;
                PromotedCategory = category5;
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    LoanApp.Reset;
                    LoanApp.SetRange(LoanApp."Loan No.", Rec."Loan No.");
                    if LoanApp.Find('-') then begin
                        Report.Run(Report::"Defaulter Notice-3", true, false, LoanApp)
                    end;
                    //"Loan Group":=TODAY;
                    //MODIFY;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin

        IntToDate := SaccoActivities.GetInterestDue(Rec, Today);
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
        LoanSecurity: Record "Shipment Method";
        LoanRec: Record Loans;
        Appraisal: Record "Loan Appraisal";
        SendBool: Boolean;
        CancelBool: Boolean;
        SaccoActivities: Codeunit "Sacco Activities";
        IntToDate: Decimal;
        LoanApp: Record Loans;
}

