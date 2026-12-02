
Table 50030 "Loan Top Up"
{

    fields
    {
        field(1; "Loan No."; Code[20])
        {
            Caption = 'Account No.';
            DataClassification = SystemMetadata;
        }
        field(50000; Type; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = "Account Use","Top Up";
        }
        field(50002; "Member No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50003; "Loan Type"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50004; "Principle Top Up"; Decimal)
        {
            DataClassification = ToBeClassified;

            trigger OnValidate()
            begin

                Commision := GetCommission;
                if Loans.Get("Loan No.") then begin
                    "Total Top Up" := "Principle Top Up" + "Interest Top Up" + "Penalty Top Up" + "Appraisal Top Up" + Commision;
                end;
            end;
        }
        field(50005; "Interest Top Up"; Decimal)
        {
            DataClassification = ToBeClassified;

            trigger OnValidate()
            begin
                if Loans.Get("Loan No.") then begin
                    "Total Top Up" := "Principle Top Up" + "Interest Top Up" + "Penalty Top Up" + "Appraisal Top Up" + Commision;
                end;
            end;
        }
        field(50006; "Total Top Up"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50007; Commision; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50008; "Loan Top Up"; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = Loans where("Member No." = field("Member No."),
                                 "Total Outstanding Balance" = filter(> 0));

            trigger OnValidate()
            var
                LoanToTopUp: Record Loans;
                LoanRepaymentSchedule: Record "Loan Repayment Schedule";
                CurrentLoanSetup: Record "Product Setup";
                ExpectedAnnualInterest: Decimal;
                TotalExpectedInterest: Decimal;
                LoansRec: Record Loans;
                LoanTopUpRec: Record "Loan Top Up";
            begin
                if not LoanToTopUp.Get("Loan Top Up") then
                    exit;

                CalculateOutstandingBalances(LoanToTopUp);

                if not ProductSetup.Get(LoanToTopUp."Loan Product Type") then
                    exit;
                LoansRec.get("Loan No.");
                if not CurrentLoanSetup.Get(LoansRec."Loan Product Type") then
                    exit;

                // Only validate eligibility if not a refinance loan
                if not CurrentLoanSetup."Loan Refinance" then
                    ValidateLoanTopUpEligibility(LoanToTopUp, LoanRepaymentSchedule, LoanTopUpRec);

                NormalizeNegativeBalances(LoanToTopUp);
                PopulateTopUpFields(LoanToTopUp, CurrentLoanSetup);
            end;
        }
        field(50009; "Penalty Top Up"; Decimal)
        {
            DataClassification = ToBeClassified;

            trigger OnValidate()
            begin
                "Total Top Up" := "Principle Top Up" + "Interest Top Up" + "Penalty Top Up" + "Appraisal Top Up" + Commision;
            end;
        }
        field(50010; "Appraisal Top Up"; Decimal)
        {
            DataClassification = ToBeClassified;

            trigger OnValidate()
            begin
                "Total Top Up" := "Principle Top Up" + "Interest Top Up" + "Penalty Top Up" + "Appraisal Top Up" + Commision;
            end;
        }
        field(50011; "Commission GL"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50012; "Uncharged Interest"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
    }

    keys
    {
        key(Key1; "Loan No.", "Member No.", "Loan Top Up")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }

    var
        Loans: Record Loans;
        ProductSetup: Record "Product Setup";
        SaccoActivities: Codeunit "Sacco Activities";
        MemberActivities: Codeunit "Member Activities";
        LastPayDate: Date;
        days: Integer;

    local procedure GetCommission(): Decimal
    var
        PCharges: Record "Loan Product Charges.";
        Amt: Decimal;
        MainProduct: Record "Product Setup";
        MainLoan: Record Loans;
        Loantypes: Record "Product Setup";
    begin



        Amt := 0;


        Loans.Get("Loan Top Up");
        if ProductSetup.Get(Loans."Loan Product Type") then;
        MainLoan.Get("Loan No.");
        if MainProduct.Get(MainLoan."Loan Product Type") then;


        PCharges.Reset;
        PCharges.SetRange(PCharges."Product Code", ProductSetup."Product ID");
        PCharges.SetRange(PCharges."Charge Type", PCharges."charge type"::"Top up");
        if PCharges.Find('-') then begin
            repeat
                PCharges.TestField(PCharges."Account No.");
                "Commission GL" := PCharges."Account No.";
                if (PCharges."Charge Method" = PCharges."charge method"::"% of Amount") and (PCharges."Charging Option" = PCharges."charging option"::"On Approved Amount") then begin
                    Amt := (Loans."Approved Amount" * (PCharges.Percentage / 100));
                end else
                    if (PCharges."Charge Method" = PCharges."charge method"::"% of Amount") and (PCharges."Charging Option" = PCharges."charging option"::"On Net Amount") then begin
                        Amt := (("Principle Top Up" + /*"Interest Top Up" + */"Penalty Top Up" + "Appraisal Top Up" + "Uncharged Interest") * (PCharges.Percentage / 100))
                    end else
                        Amt := PCharges."Charge Amount";

                if PCharges.Minimum > 0 then
                    if Amt < PCharges.Minimum then
                        Amt := PCharges.Minimum;

                if PCharges.Maximum > 0 then
                    if Amt > PCharges.Maximum then
                        Amt := PCharges.Maximum;
            //Message('Comm: %1', Amt);
            until PCharges.Next = 0;
        end;

        Amt := ROUND(Amt, 0.5, '=');

        exit(Amt);
    end;

    local procedure ChargeInterest(LoanRec: Record Loans; Amt: Decimal)
    var
        BUser: Record "User Setup";
        JTemplate: Code[10];
        JBatch: Code[10];
        Loantypes: Record "Product Setup";
        SaccoTrans: Codeunit "Sacco Activities";
        AcctType: Enum "Gen. Journal Account Type";
        BalAcctType: Enum "Gen. Journal Account Type";
        TransType: Enum "Transaction Type Enum";
    begin

        BUser.Get(UserId);
        BUser.TestField("General Journal Template");
        BUser.TestField("General Journal Batch");
        JTemplate := BUser."General Journal Template";
        JBatch := BUser."General Journal Batch";

        if ProductSetup.Get(Loans."Loan Product Type") then begin
            SaccoTrans.JournalInit(JTemplate, JBatch);

            SaccoTrans.JournalInsert(JTemplate, JBatch, LoanRec."Loan No.", Today, Accttype::Customer, LoanRec."Member No.", 'Top Up Interest Due',
                    Accttype::"G/L Account", ProductSetup."Loan Interest Income [G/L]", Amt, "Loan No.", LoanRec."Loan No.", Transtype::"Interest Due",
                    LoanRec."Global Dimension 1 Code", LoanRec."Booking Branch", true);
            SaccoTrans.JournalPost(JTemplate, JBatch);
        end;
    end;

    /// <summary>
    /// GetTwelveMonthInterestDue.
    /// </summary>
    /// <param name="LoanNo">Code[20].</param>
    /// <returns>Return value of type Decimal.</returns>
    procedure GetTwelveMonthInterestDue(LoanNo: Code[20]): Decimal
    var
        LRE: Record "Credit Ledger Entry";
        FirstInterestPostingDate: Date;
        EndDate: Date;
        InterestDue: Decimal;
        ActualInterestDue: Decimal;
        MonthsPassed: Integer;
        RemainingMonths: Integer;
        MonthlyInterestAmount: Decimal;
        ProjectedInterestDue: Decimal;
        PostingDay: Integer;

    begin

        LRE.Reset();
        LRE.SetRange("Loan No.", LoanNo);
        LRE.SetRange(Reversed, false);
        LRE.SetRange("Transaction Type", LRE."Transaction Type"::"Interest Due");
        LRE.SetFilter("User ID", '<>%1', '');
        LRE.SetFilter("Amount (LCY)", '<>%1', 0);

        LRE.SetCurrentKey("Posting Date");
        if LRE.FindFirst() then begin
            FirstInterestPostingDate := LRE."Posting Date";

            EndDate := CalcDate('<+11M>', FirstInterestPostingDate);

            // Check if 12 full months have passed - if not, skip this code
            if Today >= EndDate then begin
                LRE.Reset();
                LRE.SetRange("Loan No.", LoanNo);
                LRE.SetRange(Reversed, false);
                LRE.SetRange("Transaction Type", LRE."Transaction Type"::"Interest Due");
                LRE.SetFilter("User ID", '<>%1', '');
                LRE.SetFilter("Amount (LCY)", '<>%1', 0);
                LRE.SetFilter("Posting Date", '%1..%2', FirstInterestPostingDate, EndDate);

                if LRE.FindSet() then begin
                    LRE.CalcSums(Amount);
                    InterestDue := LRE.Amount;
                end;
            end else begin
                // If Today < EndDate, the next logic
                LRE.Reset();
                LRE.SetRange("Loan No.", LoanNo);
                LRE.SetRange(Reversed, false);
                LRE.SetRange("Transaction Type", LRE."Transaction Type"::"Interest Due");
                LRE.SetFilter("User ID", '<>%1', '');
                LRE.SetFilter("Amount (LCY)", '<>%1', 0);
                LRE.SetFilter("Posting Date", '%1..%2', FirstInterestPostingDate, CalcDate('<-CM>', Today));

                ActualInterestDue := 0;
                if LRE.FindFirst() then begin
                    repeat
                        PostingDay := Date2DMY(LRE."Posting Date", 1);
                        if PostingDay = 1 then
                            ActualInterestDue += LRE.Amount;
                    until LRE.Next() = 0;
                    //LRE.CalcSums(Amount);
                    //ActualInterestDue := LRE.Amount;
                end;

                MonthsPassed := (Date2DMY(Today, 2) - Date2DMY(FirstInterestPostingDate, 2)) +
                               ((Date2DMY(Today, 3) - Date2DMY(FirstInterestPostingDate, 3)) * 12);


                RemainingMonths := 12 - (MonthsPassed + 1);

                if Loans.Get(LoanNo) then begin
                    Loans.CalcFields("Outstanding Principal");
                    MonthlyInterestAmount := Loans."Outstanding Principal" * Loans."Annual Interest %" / 12 / 100;
                end;

                ProjectedInterestDue := MonthlyInterestAmount * RemainingMonths;


                InterestDue := ActualInterestDue + ProjectedInterestDue;
            end;

        end;
        exit(InterestDue);
    end;

    local procedure CalculateOutstandingBalances(var Loan: Record Loans)
    begin
        Loan.CalcFields(
            "Outstanding Principal",
            "Outstanding Interest",
            "Outstanding Appraisal",
            "Outstanding Penalty",
            "Interest Due Date",
            "Interest Paid",
            "Principal Paid"
        );
    end;

    local procedure ValidateLoanTopUpEligibility(var Loan: Record Loans; var LRS: Record "Loan Repayment Schedule"; var LoanTopUp: Record "Loan Top Up")
    begin
        if IsSuperLoanType(Loan."Loan Product Type") then
            ValidateSuperLoanCriteria(Loan, LoanTopUp)
        else
            ValidateStandardLoanCriteria(Loan, LRS);
    end;

    local procedure IsSuperLoanType(LoanProductType: Code[20]): Boolean
    begin
        exit(LoanProductType in ['SUPERT', 'SUPJIJ']);
    end;

    local procedure ValidateSuperLoanCriteria(var Loan: Record Loans; var LoanTopUp: Record "Loan Top Up")
    var
        ExpectedAnnualInterest: Decimal;
        PrincipalRepaid: Decimal;
        PrincipalShortfall: Decimal;
        InterestShortfall: Decimal;
        MinimumPrincipalRequired: Decimal;
    begin
        // Validate 1/3 principal repayment requirement
        MinimumPrincipalRequired := Loan."Approved Amount" / 3;
        PrincipalRepaid := Loan."Approved Amount" - Loan."Outstanding Principal";

        if PrincipalRepaid < MinimumPrincipalRequired then begin
            PrincipalShortfall := MinimumPrincipalRequired - PrincipalRepaid;
            Error('At least 1/3 of the principal amount must be repaid for Super Timiza/Super Jijenge loans. You need to pay %1', PrincipalShortfall);
        end;

        // Validate full year interest payment requirement
        ExpectedAnnualInterest := LoanTopUp.GetTwelveMonthInterestDue(Loan."Loan No.");
        InterestShortfall := ExpectedAnnualInterest - (Loan."Interest Paid" + Loan."Prev. Interest Paid");

        if InterestShortfall > 0 then
            Error('Full interest for one year must be paid before top-up can be granted for Super Timiza/Super Jijenge loans. Pay Kes. %1', InterestShortfall);
    end;

    local procedure ValidateStandardLoanCriteria(var Loan: Record Loans; var LRS: Record "Loan Repayment Schedule")
    var
        TotalExpectedInterest: Decimal;
        MinimumPrincipalRequired: Decimal;
        PrincipalRepaid: Decimal;
        PrincipalShortfall: Decimal;
        TotalInterestPaid: Decimal;
        MinimumInterestRequired: Decimal;
        InterestShortfall: Decimal;
    begin
        // Validate 50% principal repayment requirement
        MinimumPrincipalRequired := Loan."Approved Amount" / 2;

        if Loan."Outstanding Principal" > MinimumPrincipalRequired then begin
            PrincipalRepaid := Loan."Approved Amount" - Loan."Outstanding Principal";
            PrincipalShortfall := MinimumPrincipalRequired - PrincipalRepaid;
            Error('At least 50%% of the principal amount must be repaid. Pay Kes. %1', PrincipalShortfall);
        end;

        // Validate 50% interest repayment requirement
        TotalExpectedInterest := CalculateTotalExpectedInterest(LRS);
        MinimumInterestRequired := TotalExpectedInterest / 2;
        TotalInterestPaid := Loan."Interest Paid" + Loan."Prev. Interest Paid";

        if TotalInterestPaid < MinimumInterestRequired then begin
            InterestShortfall := MinimumInterestRequired - TotalInterestPaid;
            Error('At least 50%% of the interest amount must be repaid. You need to pay Kes. %1', InterestShortfall);
        end;
    end;

    local procedure CalculateTotalExpectedInterest(var LRS: Record "Loan Repayment Schedule"): Decimal
    begin
        LRS.Reset();
        LRS.SetRange("Loan No.", "Loan Top Up");
        if LRS.FindSet() then begin
            LRS.CalcSums("Monthly Interest");
            exit(LRS."Monthly Interest");
        end;
        exit(0);
    end;

    local procedure NormalizeNegativeBalances(var Loan: Record Loans)
    begin
        if Loan."Outstanding Interest" < 0 then
            Loan."Outstanding Interest" := 0;

        if Loan."Outstanding Penalty" < 0 then
            Loan."Outstanding Penalty" := 0;

        if Loan."Outstanding Appraisal" < 0 then
            Loan."Outstanding Appraisal" := 0;
    end;

    local procedure PopulateTopUpFields(var Loan: Record Loans; var CurrentSetup: Record "Product Setup")
    begin
        "Loan Type" := Loan."Loan Product Type";
        "Principle Top Up" := Loan."Outstanding Principal";
        "Interest Top Up" := Loan."Outstanding Interest";
        "Penalty Top Up" := Loan."Outstanding Penalty";
        "Appraisal Top Up" := Loan."Outstanding Appraisal";
        "Uncharged Interest" := 0;

        if ProductSetup."Skip Int Due On Top Up" then
            "Uncharged Interest" := 0;

        Validate("Principle Top Up");

        CalculateCommission(CurrentSetup);
        CalculateTotalTopUp();
    end;

    local procedure CalculateCommission(var CurrentSetup: Record "Product Setup")
    begin
        if not CurrentSetup."Loan Refinance" then
            Commision := GetCommission()
        else
            Commision := 0;
    end;

    local procedure CalculateTotalTopUp()
    begin
        "Total Top Up" := "Principle Top Up" +
                         "Interest Top Up" +
                         "Penalty Top Up" +
                         "Appraisal Top Up" +
                         Commision +
                         "Uncharged Interest";
    end;


}

