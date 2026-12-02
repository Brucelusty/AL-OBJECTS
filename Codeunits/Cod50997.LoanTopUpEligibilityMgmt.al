codeunit 50997 "Loan Top-Up Eligibility Mgmt"
{
    trigger OnRun()
    begin
        RefreshEligibility();
    end;

    procedure RefreshEligibility()
    var
        Loan: Record Loans;
        Eligibility: Record "Loan Top-Up Eligibility";
    begin
        Loan.Reset();
        Loan.SetRange(Posted, true);
        Loan.SetFilter("Total Outstanding Balance", '>0');
        Loan.SetFilter("Approved Amount", '>0');
        if Loan.FindSet() then
            repeat
                if IsEligible(Loan) then
                    InsertEligibility(Loan);
            until Loan.Next() = 0;

        Eligibility.Reset();
        if Eligibility.FindSet() then
            repeat
                if not Loan.Get(Eligibility."Loan No.") then
                    Eligibility.Delete(true)
                else
                    if not IsEligible(Loan) then
                        Eligibility.Delete(true);
            until Eligibility.Next() = 0;
    end;

    procedure SendEligibilitySMS(var Eligibility: Record "Loan Top-Up Eligibility"): Boolean
    var
        Member: Record Members;
        SMS: Codeunit "Member Activities";
        SMSSource: Enum "SMS Source Enum";
        MobileNo: Text[200];
        MessageText: Text[300];
        SmsTopUpEligible: Label 'Dear %1, your %2 loan is eligible for a top-up. Contact us or visit a branch to apply.';
    begin
        if Eligibility."SMS Sent" then
            exit(true);
        if not Member.Get(Eligibility."Member No.") then
            exit(false);

        MobileNo := Member."Mobile Phone No.";
        if MobileNo = '' then
            MobileNo := Member."Phone No.";
        if MobileNo = '' then
            exit(false);

        MessageText := CopyStr(StrSubstNo(SmsTopUpEligible, Member.Name, Eligibility."Loan Product Type Name"), 1, MaxStrLen(MessageText));
        SMS.SendSms(SMSSource::"Loan Top-Up Eligible", MobileNo, MessageText,
            Eligibility."Loan No.", Eligibility."Member No.", true, false);

        Eligibility."SMS Sent" := true;
        Eligibility."SMS Sent At" := CurrentDateTime;
        Eligibility.Modify(true);
        exit(true);
    end;

    local procedure InsertEligibility(Loan: Record Loans)
    var
        Member: Record Members;
        Eligibility: Record "Loan Top-Up Eligibility";
        PrincipalRepaidPct: Decimal;
        InterestPaidPct: Decimal;
        PrincipalRepaid: Decimal;
        TotalInterestPaid: Decimal;
        TotalExpectedInterest: Decimal;
        EligibilityExists: Boolean;
        SendSMS: Boolean;
        SMSSent: Boolean;
        SMSSentAt: DateTime;
    begin
        EligibilityExists := Eligibility.Get(Loan."Loan No.");
        if EligibilityExists then begin
            SendSMS := Eligibility."Send SMS";
            SMSSent := Eligibility."SMS Sent";
            SMSSentAt := Eligibility."SMS Sent At";
        end;

        Eligibility.Init();
        Eligibility."Loan No." := Loan."Loan No.";
        Eligibility."Member No." := Loan."Member No.";
        Eligibility."Loan Product Type" := Loan."Loan Product Type";
        Eligibility."Loan Product Type Name" := Loan."Loan Product Type Name";
        Eligibility."Approved Amount" := Loan."Approved Amount";
        Eligibility."Outstanding Principal" := Loan."Outstanding Principal";
        Eligibility."Outstanding Balance" := Loan."Total Outstanding Balance";
        Eligibility."Eligibility Date" := Today;
        Eligibility."Send SMS" := SendSMS;
        Eligibility."SMS Sent" := SMSSent;
        Eligibility."SMS Sent At" := SMSSentAt;

        if Member.Get(Loan."Member No.") then begin
            Eligibility."Member Name" := Member.Name;
            Eligibility."Mobile Phone No." := Member."Mobile Phone No.";
            if Eligibility."Mobile Phone No." = '' then
                Eligibility."Mobile Phone No." := Member."Phone No.";
        end;

        PrincipalRepaid := Loan."Approved Amount" - Loan."Outstanding Principal";
        TotalInterestPaid := Loan."Interest Paid" + Loan."Prev. Interest Paid";
        if Loan."Approved Amount" > 0 then
            PrincipalRepaidPct := Round(PrincipalRepaid / Loan."Approved Amount" * 100, 0.01);
        if IsSuperLoan(Loan) then
            TotalExpectedInterest := GetTwelveMonthInterest(Loan)
        else
            TotalExpectedInterest := GetScheduledInterest(Loan);
        if TotalExpectedInterest > 0 then
            InterestPaidPct := Round(TotalInterestPaid / TotalExpectedInterest * 100, 0.01);

        Eligibility."Principal Repaid Pct" := PrincipalRepaidPct;
        Eligibility."Interest Paid Pct" := InterestPaidPct;
        if EligibilityExists then
            Eligibility.Modify(true)
        else
            Eligibility.Insert(true);
    end;

    local procedure IsEligible(Loan: Record Loans): Boolean
    var
        SaccoSetup: Record "Sacco Setup";
        SaccoActivities: Codeunit "Sacco Activities";
        PrincipalRepaid: Decimal;
        MinimumPrincipalRequired: Decimal;
        TotalInterestPaid: Decimal;
        TotalExpectedInterest: Decimal;
        ExpectedAmount: Decimal;
        AmountPaid: Decimal;
        DefaultAmount: Decimal;
        DaysInArrears: Integer;
        ArrearsDate: Date;
    begin
        if not Loan.Posted then
            exit(false);

        Loan.CalcFields("Total Outstanding Balance", "Outstanding Principal", "Interest Paid");
        if (Loan."Total Outstanding Balance" <= 0) or (Loan."Approved Amount" <= 0) then
            exit(false);
        if IsMasterpesaLoan(Loan) then
            exit(false);

        SaccoSetup.Get();
        SaccoActivities.GetDefaultedAmount(
            Loan."Loan No.", Today, ExpectedAmount, AmountPaid, DefaultAmount,
            DaysInArrears, ArrearsDate, true, SaccoSetup."Arrears Grace Period");
        if DaysInArrears > 0 then
            exit(false);

        PrincipalRepaid := Loan."Approved Amount" - Loan."Outstanding Principal";
        TotalInterestPaid := Loan."Interest Paid" + Loan."Prev. Interest Paid";

        if IsSuperLoan(Loan) then begin
            MinimumPrincipalRequired := Loan."Approved Amount" / 3;
            if PrincipalRepaid < MinimumPrincipalRequired then
                exit(false);
            TotalExpectedInterest := GetTwelveMonthInterest(Loan);
            exit(TotalInterestPaid >= TotalExpectedInterest);
        end;

        MinimumPrincipalRequired := Loan."Approved Amount" / 2;
        if Loan."Outstanding Principal" > MinimumPrincipalRequired then
            exit(false);
        TotalExpectedInterest := GetScheduledInterest(Loan);
        exit(TotalInterestPaid >= TotalExpectedInterest / 2);
    end;

    local procedure IsSuperLoan(Loan: Record Loans): Boolean
    begin
        exit(UpperCase(Format(Loan."Loan Product Type")) in ['SUPERT', 'SUPJIJ']);
    end;

    local procedure GetTwelveMonthInterest(Loan: Record Loans): Decimal
    var
        LoanTopUp: Record "Loan Top Up";
    begin
        exit(LoanTopUp.GetTwelveMonthInterestDue(Loan."Loan No."));
    end;

    local procedure GetScheduledInterest(Loan: Record Loans): Decimal
    var
        Schedule: Record "Loan Repayment Schedule";
    begin
        Schedule.SetRange("Loan No.", Loan."Loan No.");
        if Schedule.FindSet() then begin
            Schedule.CalcSums("Monthly Interest");
            exit(Schedule."Monthly Interest");
        end;
        exit(0);
    end;

    local procedure IsMasterpesaLoan(Loan: Record Loans): Boolean
    var
        ProductSetup: Record "Product Setup";
    begin
        if Loan."Mobile Loan" then
            exit(true);
        if ProductSetup.Get(Loan."Loan Product Type") then
            if ProductSetup."Available on Mobile" then
                exit(true);
        if StrPos(UpperCase(Loan."Loan Product Type Name"), 'MOBILE') > 0 then
            exit(true);
        exit(false);
    end;
}
