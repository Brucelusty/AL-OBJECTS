codeunit 50035 "Send Custom Notifications"
{

    procedure CreditDefaulterSMS(Var LoanNo: code[50])
    var
        LoanDetails: Record Loans;
        MemberDetails: Record Members;
        MemberEmail: Text;
        MobileNo: Text;
        LoanDefaulter: Record "SACCO Categorization";
        SMSSource: Enum "SMS Source Enum";
        SMS: Codeunit "Member Activities";
        smsDefaulted: Label 'Dear %1, Your %2 repayment of Ksh %3 is OVERDUE. Make IMMEDIATE PAYMENTS to avoid further accruals. To pay use PAYBILL NO.(836700) ACC. NO (Member No.) or contact 0793690065 for any enquiries.';
        NotificationState: Record "Loan SMS Notification State";
        SentSMS: Boolean;

    begin
        IF LoanDetails.GET(LoanNo) THEN
            IF MemberDetails.GET(LoanDetails."Member No.") THEN begin
                MemberEmail := MemberDetails."E-Mail";
                MobileNo := MemberDetails."Mobile Phone No.";

                IF EmptyVal(MobileNo) THEN MobileNo := MemberDetails."Phone Number 2";
            end;
        if MemberDetails."Member Class" in ['M', 'C', 'S', 'E'] then
            exit;

        if NotificationState.Get(LoanNo) then begin
            if NotificationState."Last Defaulter SMS Date" <> 0D then
                if (Date2DMY(NotificationState."Last Defaulter SMS Date", 2) = Date2DMY(Today, 2)) and
                   (Date2DMY(NotificationState."Last Defaulter SMS Date", 3) = Date2DMY(Today, 3)) then
                    exit;
        end else begin
            NotificationState.Init();
            NotificationState."Loan No." := LoanNo;
            NotificationState.Insert();
        end;

        LoanDefaulter.RESET;
        LoanDefaulter.SETRANGE("Loan No.", LoanNo);
        LoanDefaulter.SETFILTER("Principal Arrears", '>0');
        IF LoanDefaulter.FIND('-') THEN
            REPEAT
                //send SMS
                if (NOT EMPTY(MobileNo)) and not SentSMS THEN begin
                    SMS.SENDSMS(SMSSource::"Loan defaulted", MobileNo, STRSUBSTNO(smsDefaulted, Memberdetails.Name, LoanDetails."Loan Product Type Name", FORMAT(LoanDefaulter."Principal Arrears")),
                    LoanDetails."Loan No.", LoanDetails."Member No.", True, FALSE);
                    SentSMS := true;
                end;
            until LoanDefaulter.Next() = 0;

        if SentSMS then begin
            NotificationState."Defaulter SMS Sent" := true;
            NotificationState."Last Defaulter SMS Date" := Today;
        end;
        if LoanDefaulter.IsEmpty then begin
            NotificationState."Defaulter SMS Sent" := false;
            NotificationState."Last Defaulter SMS Date" := 0D;
        end;
        NotificationState.Modify();
    end;

    procedure CreditPaymentDue(LoanNumber: code[20])
    var
        LoanDetails: Record Loans;
        MemberDetails: Record Members;
        MemberEmail: Text;
        SMSSource: Enum "SMS Source Enum";
        SMS: Codeunit "Member Activities";
        MobileNo: Text;
        TotalArrears: Decimal;
        RepaymentSchedule: Record "Loan Repayment Schedule";
        AmountPaid: Decimal;
        SmsPaymentDue: Label 'Dear %1, loan repayment of KES %2 is due on %3. Current loan balance is KES %4. PAYBILL 836700 ACC. NO: Member No. Please pay.';
    begin
        IF LoanDetails.GET(LoanNumber) THEN
            IF MemberDetails.GET(LoanDetails."Member No.") then
                if MemberDetails."Member Class" = 'A' then begin
                    LoanDetails.CalcFields("Total Outstanding Balance");
                    MemberEmail := MemberDetails."E-Mail";
                    MobileNo := MemberDetails."Mobile Phone No.";

                    IF EmptyVal(MobileNo) THEN MobileNo := MemberDetails."Phone No.";

                    if LoanDetails."Total Outstanding Balance" > 0 then begin
                        //send sms
                        if ((NOT EMPTYVal(MobileNo))) THEN
                            SMS.SENDsms(smsSOURCE::"Loan Reminder",
                            MobileNo, STRSUBSTNO(
                                smsPaymentDue,
                                MemberDetails.Name,
                                Format(LoanDetails.Repayment),
                                Format(CalcDate('<CM>', Today)),
                                Format(LoanDetails."Total Outstanding Balance")),
                            LoanDetails."Loan No.", Format(LoanDetails."Total Outstanding Balance"), true, FALSE);
                    end
                end;

    end;


    procedure LoanPaymentSms(LoanNumber: code[20])
    var
        LoanDetails: Record Loans;
        MemberDetails: Record Members;
        MemberEmail: Text;
        SMSSource: Enum "SMS Source Enum";
        SMS: Codeunit "Member Activities";
        MobileNo: Text;
        TotalArrears: Decimal;
        RepaymentSchedule: Record "Loan Repayment Schedule";
        AmountPaid: Decimal;
        LRS: Record "Loan Repayment Schedule";
        NextPayDate: Date;
        SmsPaymentMade: Label 'Dear %1, we have received your loan payment of KES %2 on %3. Loan balance is KES %4. Next payment is due on %5.';
    begin
        IF LoanDetails.GET(LoanNumber) THEN
            LoanDetails.SetRange("Date Filter", Today);
        LoanDetails.CalcFields("Total Outstanding Balance", "Last Amount Paid");
        IF MemberDetails.GET(LoanDetails."Member No.") then begin
            MemberEmail := MemberDetails."E-Mail";
            MobileNo := MemberDetails."Mobile Phone No.";

            IF EmptyVal(MobileNo) THEN MobileNo := MemberDetails."Phone No.";
            //get Next Payment Date
            LRS.Reset();
            LRS.SetRange("Loan No.", LoanNumber);
            LRS.SetFilter("Repayment Date", '>=%1', Today);
            LRS.SetCurrentKey("Repayment Date"); // Ensure records are sorted by date
            if LRS.FindFirst() then
                NextPayDate := LRS."Repayment Date"
            else
                NextPayDate := 0D;

            //send sms
            if ((NOT EMPTYVal(MobileNo))) THEN
                SMS.SENDsms(smsSOURCE::"Loan Payment",
                MobileNo, STRSUBSTNO(smsPaymentMade, MemberDetails.Name, Format(LoanDetails."Last Amount Paid" * -1), FORMAT(Today), FORMAT(LoanDetails."Total Outstanding Balance"),
                FORMAT(NextPayDate)), LoanDetails."Loan No.", LoanDetails."Member No.", true, FALSE);

        end;

    end;

    [EventSubscriber(ObjectType::Table, Database::"Credit Ledger Entry", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsertCreditLedgerEntry(var Rec: Record "Credit Ledger Entry"; RunTrigger: Boolean)
    var
        NotificationState: Record "Loan SMS Notification State";
        PaymentDocument: Code[20];
    begin
        if Rec.IsTemporary() or (Rec."Loan No." = '') then
            exit;

        ProcessLoanSMSNotifications(Rec."Loan No.");

        if Rec."Transaction Type" = Rec."Transaction Type"::"Principal Repayment" then
            if (Rec.Amount < 0) and not Rec.Reversed then begin
                PaymentDocument := Rec."Document No.";
                if PaymentDocument = '' then
                    PaymentDocument := CopyStr(Format(Rec."Entry No."), 1, MaxStrLen(PaymentDocument));

                NotificationState.LockTable();
                if NotificationState.Get(Rec."Loan No.") then
                    if NotificationState."Payment SMS Document" = PaymentDocument then
                        exit;

                LoanPaymentSms(Rec."Loan No.");

                if NotificationState.Get(Rec."Loan No.") then begin
                    NotificationState."Payment SMS Document" := PaymentDocument;
                    NotificationState.Modify();
                end;
            end;
    end;

    local procedure ProcessLoanSMSNotifications(LoanNo: Code[20])
    var
        Loan: Record Loans;
        NotificationState: Record "Loan SMS Notification State";
        IsTopUpEligible: Boolean;
    begin
        if not Loan.Get(LoanNo) then
            exit;
        if not Loan.Posted then
            exit;

        Loan.CalcFields("Total Outstanding Balance", "Outstanding Principal", "Interest Paid");

        NotificationState.LockTable();
        if not NotificationState.Get(LoanNo) then begin
            NotificationState.Init();
            NotificationState."Loan No." := LoanNo;
            NotificationState.Insert();
        end;

        if Loan."Total Outstanding Balance" <= 0 then begin
            if not NotificationState."Clearance SMS Sent" then
                if SendLoanClearanceSMS(Loan) then
                    NotificationState."Clearance SMS Sent" := true;
        end;

        IsTopUpEligible := IsEligibleForTopUp(Loan);
        if IsTopUpEligible then begin
            NotificationState."Top-Up Eligibility Active" := true;
            if not NotificationState."Top-Up SMS Sent" then
                if SendTopUpEligibilitySMS(Loan) then
                    NotificationState."Top-Up SMS Sent" := true;
        end else
            if NotificationState."Top-Up Eligibility Active" then begin
                NotificationState."Top-Up Eligibility Active" := false;
                NotificationState."Top-Up SMS Sent" := false;
            end;

        NotificationState.Modify();
    end;

    local procedure SendLoanClearanceSMS(Loan: Record Loans): Boolean
    var
        Member: Record Members;
        SMS: Codeunit "Member Activities";
        SMSSource: Enum "SMS Source Enum";
        MobileNo: Text[200];
        MessageText: Text[300];
        SmsLoanCleared: Label 'Dear %1, your %2 loan %3 has been fully cleared. Thank you.';
    begin
        if not Member.Get(Loan."Member No.") then
            exit(false);

        MobileNo := Member."Mobile Phone No.";
        if EmptyVal(MobileNo) then
            MobileNo := Member."Phone No.";
        if EmptyVal(MobileNo) then
            exit(false);

        MessageText := CopyStr(StrSubstNo(SmsLoanCleared, Member.Name, Loan."Loan Product Type Name", Loan."Loan No."), 1, MaxStrLen(MessageText));
        SMS.SendSms(SMSSource::"Loan Clearance", MobileNo, MessageText, Loan."Loan No.", Loan."Member No.", true, false);
        exit(true);
    end;

    local procedure SendTopUpEligibilitySMS(Loan: Record Loans): Boolean
    var
        Member: Record Members;
        SMS: Codeunit "Member Activities";
        SMSSource: Enum "SMS Source Enum";
        MobileNo: Text[200];
        MessageText: Text[300];
        SmsTopUpEligible: Label 'Dear %1, your %2 loan is now eligible for a top-up. Contact us or visit a branch to apply.';
    begin
        if not Member.Get(Loan."Member No.") then
            exit(false);

        MobileNo := Member."Mobile Phone No.";
        if EmptyVal(MobileNo) then
            MobileNo := Member."Phone No.";
        if EmptyVal(MobileNo) then
            exit(false);

        MessageText := CopyStr(StrSubstNo(SmsTopUpEligible, Member.Name, Loan."Loan Product Type Name"), 1, MaxStrLen(MessageText));
        SMS.SendSms(SMSSource::"Loan Top-Up Eligible", MobileNo, MessageText, Loan."Loan No.", Loan."Member No.", true, false);
        exit(true);
    end;

    local procedure IsEligibleForTopUp(Loan: Record Loans): Boolean
    var
        LoanRepaymentSchedule: Record "Loan Repayment Schedule";
        LoanTopUp: Record "Loan Top Up";
        SaccoSetup: Record "Sacco Setup";
        SaccoActivities: Codeunit "Sacco Activities";
        TotalExpectedInterest: Decimal;
        TotalInterestPaid: Decimal;
        MinimumPrincipalRequired: Decimal;
        PrincipalRepaid: Decimal;
        ExpectedAnnualInterest: Decimal;
        ExpectedAmount: Decimal;
        AmountPaid: Decimal;
        DefaultAmount: Decimal;
        DaysInArrears: Integer;
        ArrearsDate: Date;
    begin
        if (Loan."Total Outstanding Balance" <= 0) or (Loan."Approved Amount" <= 0) then
            exit(false);

        SaccoSetup.Get();
        SaccoActivities.GetDefaultedAmount(
            Loan."Loan No.", Today, ExpectedAmount, AmountPaid, DefaultAmount,
            DaysInArrears, ArrearsDate, true, SaccoSetup."Arrears Grace Period");
        if DaysInArrears > 0 then
            exit(false);

        PrincipalRepaid := Loan."Approved Amount" - Loan."Outstanding Principal";
        TotalInterestPaid := Loan."Interest Paid" + Loan."Prev. Interest Paid";

        if Loan."Loan Product Type" in ['SUPERT', 'SUPJIJ'] then begin
            MinimumPrincipalRequired := Loan."Approved Amount" / 3;
            if PrincipalRepaid < MinimumPrincipalRequired then
                exit(false);

            ExpectedAnnualInterest := LoanTopUp.GetTwelveMonthInterestDue(Loan."Loan No.");
            exit(TotalInterestPaid >= ExpectedAnnualInterest);
        end;

        MinimumPrincipalRequired := Loan."Approved Amount" / 2;
        if Loan."Outstanding Principal" > MinimumPrincipalRequired then
            exit(false);

        LoanRepaymentSchedule.SetRange("Loan No.", Loan."Loan No.");
        if LoanRepaymentSchedule.FindFirst() then begin
            LoanRepaymentSchedule.CalcSums("Monthly Interest");
            TotalExpectedInterest := LoanRepaymentSchedule."Monthly Interest";
        end;

        exit(TotalInterestPaid >= TotalExpectedInterest / 2);
    end;


    procedure SendGuarantorArrearsNotifications(LoanNo: code[30])
    var
        LoanHeader: Record loans;
        LoanRepaymentSchedule: Record "Loan Repayment Schedule";
    begin
        // Month 1 Arrears
        LoanHeader.Reset();
        LoanHeader.SetRange("Loan No.", LoanNo);
        LoanHeader.SetRange("Last Pay Date", CalcDate('-1M-1D', Today));
        if LoanHeader.FindSet() then begin
            repeat
                SendNotification(LoanHeader, 1, Today);
            until LoanHeader.Next() = 0;
        end;

        // Month 2 Arrears
        LoanHeader.Reset();
        LoanHeader.SetRange("Last Pay Date", CalcDate('-2M-3D', Today));
        if LoanHeader.FindSet() then begin
            repeat
                LoanRepaymentSchedule.Reset();
                LoanRepaymentSchedule.SetRange("Loan No.", LoanHeader."Loan No.");
                LoanRepaymentSchedule.SetRange("Repayment Date", CalcDate('-2M-3D', Today));
                if LoanRepaymentSchedule.FindFirst() then
                    SendNotification(LoanHeader, 2, LoanRepaymentSchedule."Repayment Date");
            until LoanHeader.Next() = 0;
        end;

        // Month 3 Arrears
        LoanHeader.Reset();
        LoanHeader.SetRange("Last Pay Date", CalcDate('-3M-3D', Today));
        if LoanHeader.FindSet() then begin
            repeat
                LoanRepaymentSchedule.Reset();
                LoanRepaymentSchedule.SetRange("Loan No.", LoanHeader."Loan No.");
                LoanRepaymentSchedule.SetRange("Repayment Date", CalcDate('-3M-3D', Today));
                if LoanRepaymentSchedule.FindFirst() then
                    SendNotification(LoanHeader, 3, LoanRepaymentSchedule."Repayment Date");
            until LoanHeader.Next() = 0;
        end;
    end;


    procedure SendNotification(Loan: Record Loans; ArrearsStage: Integer; DueDate: Date)
    var
        Guarantor: Record "Loan Security";
        Member: Record Members;
        NotificationLog: Record "Loan Notification Log";
        SMS: Codeunit "Member Activities";
        MessageText: Text;
        GuaMember: Record Members;
        SMSSource: Enum "SMS Source Enum";
        SentAny: Boolean;
    begin

        NotificationLog.Reset();
        NotificationLog.SetRange("Loan No.", Loan."Loan No.");
        NotificationLog.SetRange("Arrears Stage", ArrearsStage);
        if NotificationLog.FindFirst() then
            exit;

        Member.Get(Loan."Member No.");
        Guarantor.SetRange("Loan No.", Loan."Loan No.");

        if Guarantor.FindSet() then begin
            repeat
                GuaMember.Get(Guarantor."Member No");

                // Different messages based on arrears stage
                case ArrearsStage of
                    1:
                        MessageText := StrSubstNo('Dear %1, %2 , whom you guaranteed a loan of KES %3, has failed to repay their first loan instalment due on %4 Kindly note.',
                            Guarantor.Name, Member.Name, Format(Loan."Approved Amount"), Format(DueDate));
                    2:

                        MessageText := StrSubstNo('Dear %1, %2 has failed to repay second loan instalment. You remain listed as guarantor for %3. Please stay informed.',
                            Guarantor.Name, Member.Name, Format(Loan."Approved Amount"));
                    3:
                        MessageText := StrSubstNo('Dear %1, %2 has failed to repay the third loan instalment. As guarantor for KES %3, the recovery process will commence immediately.',
                            Guarantor.Name, Member.Name, Format(Loan."Approved Amount"));
                end;

                SMS.SendSMS(SMSSource::"Loan Payment", GuaMember."Mobile Phone No.", MessageText, Loan."Loan No.", Loan."Member No.", true, false);
                SentAny := true;
            until Guarantor.Next() = 0;

            if SentAny then begin
                NotificationLog.Init();
                NotificationLog."Loan No." := Loan."Loan No.";
                NotificationLog."Arrears Stage" := ArrearsStage;
                NotificationLog."Date Sent" := Today();
                NotificationLog.Insert();
            end;
        end;
    end;

    procedure EMPTY(TheString: Text): Boolean
    begin
        EXIT(STRLEN(DELCHR(TheString, '<>')) <= 0);
    end;

    local procedure EmptyVal(value: Text): Boolean
    begin
        EXIT(EMPTY(Value));
    end;

    Procedure SendShareCapitalNotification(AccountNo: code[20])
    var
        ProductSetup: Record "Product Setup";
        ShareCap: Record "Savings Accounts";
        ShareCapMsg: Label 'Dear %1,  Kindly top up your share capital balance of %2 by 30th November 2025 to meet the required minimum. Contact us on 0793690065';
        MemberDetails: Record Members;
        SMSSource: Enum "SMS Source Enum";
        SMS: Codeunit "Member Activities";
        MobileNo: Text;
    begin
        ShareCap.Reset();
        ShareCap.SetRange("No.", AccountNo);
        if ShareCap.FindFirst() then begin
            ShareCap.CalcFields("Balance (LCY)");

            ProductSetup.get(ShareCap."Product Type");
            if ShareCap."Balance (LCY)" < ProductSetup."Mandatory Contribution" then
                IF MemberDetails.GET(ShareCap."Member No.") then begin

                    MobileNo := MemberDetails."Mobile Phone No.";
                    //send sms
                    if ((NOT EMPTYVal(MobileNo))) THEN
                        SMS.SENDsms(smsSOURCE::"Loan Payment", MobileNo, STRSUBSTNO(ShareCapMsg, MemberDetails.Name, Format(ProductSetup."Mandatory Contribution" - ShareCap."Balance (LCY)")),
                        MemberDetails."No.", MemberDetails."Member No.", true, false);


                end;


        end;
    end;


}
