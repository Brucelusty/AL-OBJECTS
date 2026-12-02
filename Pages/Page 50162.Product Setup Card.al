
Page 50162 "Product Setup Card"
{
    PageType = Card;
    SourceTable = "Product Setup";
    PromotedActionCategories = 'Product Charges,Product Sub. Type';
    layout
    {
        area(content)
        {
            group(General)
            {
                field(ProductID; Rec."Product ID")
                {
                    ApplicationArea = Basic;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = Basic;

                    trigger OnValidate()
                    begin
                        Rec."USSD Product Name" := Rec.Description;
                    end;
                }
                field(USSDProductName; Rec."USSD Product Name")
                {
                    ApplicationArea = Basic;
                }
                field(AccountNoPrefix; Rec."Account No. Prefix")
                {
                    ApplicationArea = Basic;
                }
                field(AccountNoSuffix; Rec."Account No. Suffix")
                {
                    ApplicationArea = Basic;
                }
                field(ProductClass; Rec."Product Class")
                {
                    ApplicationArea = Basic;

                    trigger OnValidate()
                    begin
                        UpdateControls;
                    end;
                }
                field(SearchCode; Rec."Search Code")
                {
                    ApplicationArea = Basic;
                }
                field(GlobalDimension1Code; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = Basic;
                }
                field(MinCustomerAge; Rec."Min. Customer Age")
                {
                    ApplicationArea = Basic;
                }
                field(MaxCustomerAge; Rec."Max.Customer Age")
                {
                    ApplicationArea = Basic;
                }
                field(InterestRateMin; Rec."Interest Rate (Min.)")
                {
                    ApplicationArea = Basic;
                }
                field(InterestRateMax; Rec."Interest Rate (Max.)")
                {
                    ApplicationArea = Basic;
                }
                field("Insurance Rate (Min.)"; Rec."Insurance Rate (Min.)")
                {
                    ApplicationArea = Basic;
                }
                field(ProductPostingGroup; Rec."Product Posting Group")
                {
                    ApplicationArea = Basic;
                }
                field(DontShowonStatement; Rec."Dont Show on Statement")
                {
                    ApplicationArea = Basic;
                }
                field(MbankingKeyWord; Rec."Mbanking Key Word")
                {
                    ApplicationArea = Basic;
                }
                field(DepositMultiplier; Rec."Deposit Multiplier")
                {
                    ApplicationArea = Basic;
                }
                field("Special Multiplier"; Rec."Special Multiplier")
                {
                    ApplicationArea = Basic;
                }


            }
            group("Savings Setup")
            {
                Visible = SavingsBool;
                field(ProductCategory; Rec."Product Category")
                {
                    ApplicationArea = Basic;
                }
                field(SavingsType; Rec."Savings Type")
                {
                    ApplicationArea = Basic;
                }
                field(MandatoryContribution; Rec."Mandatory Contribution")
                {
                    ApplicationArea = Basic;
                }
                field(CanOffsetLoan; Rec."Can Offset Loan")
                {
                    ApplicationArea = Basic;
                }

                field(AutoOpenMemberAccount; Rec."Auto Open Member Account")
                {
                    ApplicationArea = Basic;
                }
                field(AutoOpenGroupAccount; Rec."Auto Open Group Account")
                {
                    ApplicationArea = Basic;
                }

                field(AllowMultipleAccounts; Rec."Allow Multiple Accounts")
                {
                    ApplicationArea = Basic;
                }
                field("Withdrawal Frequency"; Rec."Withdrawal Frequency")
                {
                    ApplicationArea = Basic;
                }

                field(DividendCalcMethod; Rec."Dividend Calc. Method")
                {
                    ApplicationArea = Basic;
                }
                field("Dividend Capitalization %"; Rec."Dividend Capitalization %")
                {
                    ApplicationArea = Basic;
                }
                field(DormancyPeriod; Rec."Dormancy Period")
                {
                    ApplicationArea = Basic;
                }
                field("Dormancy Period Notification"; Rec."Dormancy Period Notification")
                {
                    ApplicationArea = Basic;
                }
                field(MinimumContribution; Rec."Minimum Contribution")
                {
                    ApplicationArea = Basic;
                }
                field(EarnsInterest; Rec."Earns Interest")
                {
                    ApplicationArea = Basic;
                }
                field(InterestExpenseAccount; Rec."Interest Expense Account")
                {
                    ApplicationArea = Basic;
                }
                field(InterestPayableAccount; Rec."Interest Payable Account")
                {
                    ApplicationArea = Basic;
                }
                field(InterestCalcMinBalance; Rec."Interest Calc Min Balance")
                {
                    ApplicationArea = Basic;
                }
                field(WithdrawalInterval; Rec."Withdrawal Interval")
                {
                    ApplicationArea = Basic;
                }
                field("Allow Fuuza"; Rec."Allow Fuuza")
                {
                    ApplicationArea = Basic;
                }
                field("Fuuza Daily Interest %"; Rec."Fuuza Daily Interest %")
                {
                    ApplicationArea = Basic;
                }
                field(StatementCharge; Rec."Statement Charge")
                {
                    ApplicationArea = Basic;
                }
                field(MaximumNoofWithdrawal; Rec."Maximum No. of Withdrawal")
                {
                    ApplicationArea = Basic;
                }
                field(MinimumAccountBalance; Rec."Minimum Account Balance")
                {
                    ApplicationArea = Basic;
                }
                field(MaxTellerWiithdrawable; Rec."Max Teller Wiithdrawable")
                {
                    ApplicationArea = Basic;
                }
                field(WithholdingTaxAccount; Rec."Withholding Tax Account")
                {
                    ApplicationArea = Basic;
                }
                field(WithHoldingTax; Rec."WithHolding Tax")
                {
                    ApplicationArea = Basic;
                }
                field(AllowOverdraft; Rec."Allow Overdraft")
                {
                    ApplicationArea = Basic;
                }
                field(OverDraftInterest; Rec."Over Draft Interest %")
                {
                    ApplicationArea = Basic;
                }
                field(OverDraftInterestAccount; Rec."Over Draft Interest Account")
                {
                    ApplicationArea = Basic;
                }
                field(AllowMultipleOverDraft; Rec."Allow Multiple Over Draft")
                {
                    ApplicationArea = Basic;
                }
                field(MobileTransaction; Rec."Mobile Transaction")
                {
                    ApplicationArea = Basic;
                }
                field(MonthlyMaintenanceFee; Rec."Monthly Maintenance Fee")
                {
                    ApplicationArea = Basic;
                }
                field(MaintenanceFeeGL; Rec."Maintenance Fee [G/L]")
                {
                    ApplicationArea = Basic;
                }
            }
            group("Credit Setup")
            {
                Visible = CreditBool;
                field("Loan Refinance"; Rec."Loan Refinance")
                {
                    ApplicationArea = Basic;
                }
                field(GracePeriodPrincipal; Rec."Grace Period - Principal")
                {
                    ApplicationArea = Basic;
                }
                field(GracePeriodInterest; Rec."Grace Period - Interest")
                {
                    ApplicationArea = Basic;
                }
                field(LoanAccountGL; Rec."Loan Account [G/L]")
                {
                    ApplicationArea = Basic;
                }
                field(LoanInterestIncomeGL; Rec."Loan Interest Income [G/L]")
                {
                    ApplicationArea = Basic;
                }
                field(LoanInterestReceivableGL; Rec."Loan Interest Receivable [G/L]")
                {
                    ApplicationArea = Basic;
                }
                field("Insurance Income [G/L]"; Rec."Insurance Income [G/L]")
                {
                    ApplicationArea = Basic;
                }
                field("Insurance Receivable [G/L]"; Rec."Insurance Receivable [G/L]")
                {
                    ApplicationArea = Basic;
                }
                field(GuarantorshipType; Rec."Guarantorship Type")
                {
                    ApplicationArea = Basic;
                }
                field(MaximumGuarantors; Rec."Maximum Guarantors")
                {
                    ApplicationArea = Basic;
                }
                field(MinimumGuarantors; Rec."Minimum Guarantors")
                {
                    ApplicationArea = Basic;
                }
                field(LoanApplicationPeriod; Rec."Loan Application Period")
                {
                    ApplicationArea = Basic;
                }
                field(MinimumLoanAmount; Rec."Minimum Loan Amount")
                {
                    ApplicationArea = Basic;
                }
                field(MaximumLoanAmount; Rec."Maximum Loan Amount")
                {
                    ApplicationArea = Basic;
                }
                field(InterestCalculationMethod; Rec."Interest Calculation Method")
                {
                    ApplicationArea = Basic;
                }
                field(DefaultInstallments; Rec."Default Installments")
                {
                    ApplicationArea = Basic;
                }
                field("Mobile Installments Type"; Rec."Mobile Installments Type")
                {
                    ApplicationArea = Basic;
                }
                field(ExternalEFTCharges; Rec."External EFT Charges")
                {
                    ApplicationArea = Basic;
                }
                field(PenaltyPercentage; Rec."Penalty Percentage")
                {
                    ApplicationArea = Basic;
                }
                field(LoanPenaltyIncomeGL; Rec."Loan Penalty Income [G/L]")
                {
                    ApplicationArea = Basic;
                }
                field(LoanPenaltyReceivableGL; Rec."Loan Penalty Receivable [G/L]")
                {
                    ApplicationArea = Basic;
                }
                field(InterestAccountingMethod; Rec."Interest Accounting Method")
                {
                    ApplicationArea = Basic;
                }
                field(PenaltyAccountingMethod; Rec."Penalty Accounting Method")
                {
                    ApplicationArea = Basic;
                }
                field(AppraisalProduct; Rec."Appraisal Product")
                {
                    ApplicationArea = Basic;
                }
                field(AllowMultipleRunningLoans; Rec."Allow Multiple Running Loans")
                {
                    ApplicationArea = Basic;
                }
                field(LoanSource; Rec."Loan Source")
                {
                    ApplicationArea = Basic;
                }
                field(RecoveryPriority; Rec."Recovery Priority")
                {
                    ApplicationArea = Basic;
                }
                field(RepayMode; Rec."Repay Mode")
                {
                    ApplicationArea = Basic;
                }
                field(SuspendInterestAccountGL; Rec."Suspend Interest Account [G/L]")
                {
                    ApplicationArea = Basic;
                }
                field(RepaymentFrequency; Rec."Repayment Frequency")
                {
                    ApplicationArea = Basic;
                }
                field(NatureofLoanType; Rec."Nature of Loan Type")
                {
                    ApplicationArea = Basic;
                }
                field(InterestRecoveredUpfront; Rec."Interest Recovered Upfront")
                {
                    ApplicationArea = Basic;
                }
                field(EmailLoanSchedule; Rec."Email Loan Schedule")
                {
                    ApplicationArea = Basic;
                }
                field(RequiresBatching; Rec."Requires Batching")
                {
                    ApplicationArea = Basic;
                }
                field("Appraisal % on Amount"; Rec."Appraisal % on Amount")
                {
                    ApplicationArea = Basic;
                }
                field("Business Appraisal % on Amount"; Rec."Business Appraisal % on Amount")
                {
                    ApplicationArea = Basic;
                }
                field("Deposit %"; Rec."Deposit %")
                {
                    ApplicationArea = Basic;
                    Caption = 'Qualification on Deposits %';
                }
                field(DisbursementProduct; Rec."Disbursement Product")
                {
                    ApplicationArea = Basic;
                }
                field(IncomeType; Rec."Income Type")
                {
                    ApplicationArea = Basic;
                }
                field(CutoffDay; Rec."Cutoff Day")
                {
                    ApplicationArea = Basic;
                }
                field(InterestDueonDisbursement; Rec."Interest Due on Disbursement")
                {
                    ApplicationArea = Basic;
                }
                field(InterestDueCutoffDay; Rec."Interest Due Cutoff Day")
                {
                    ApplicationArea = Basic;
                }
                field(BonusAppraisalStartDate; Rec."Bonus Appraisal Start Date")
                {
                    ApplicationArea = Basic;
                }
                field(CRBProductCode; Rec."CRB Product Code")
                {
                    ApplicationArea = Basic;
                }
                field(PreEarnedReceivableGL; Rec."Pre-Earned Receivable [G/L]")
                {
                    ApplicationArea = Basic;
                }
                field(PreEarnedInterest; Rec."Pre-Earned Interest")
                {
                    ApplicationArea = Basic;
                }
                field(RecoverRegistrationFee; Rec."Recover Registration Fee")
                {
                    ApplicationArea = Basic;
                }
                field(AvailableonMobile; Rec."Available on Mobile")
                {
                    ApplicationArea = Basic;
                }
                field(AvailableonPortal; Rec."Available on Portal")
                {
                    ApplicationArea = Basic;
                }
                field("Back Office Available Online"; Rec."Back Office Available Online")
                {
                    ApplicationArea = Basic;
                }
                field(SkipIntDueOnTopUp; Rec."Skip Int Due On Top Up")
                {
                    ApplicationArea = Basic;
                }
                field(ScheduleofPropertyMandatory; Rec."Schedule of Property Mandatory")
                {
                    ApplicationArea = Basic;
                }
                field(AutoSendSMSAlerts; Rec."Auto Send SMS Alerts")
                {
                    ApplicationArea = Basic;
                }
                field("Appraise Deposits"; Rec."Appraise Deposits")
                {
                    ApplicationArea = Basic;
                }
                field("Appraise Salary"; Rec."Appraise Salary")
                {
                    ApplicationArea = Basic;
                }
                field("Appraise Security"; Rec."Appraise Security")
                {
                    ApplicationArea = Basic;
                }

                field("Restrict to Emp. Code"; Rec."Restrict to Emp. Code")
                {
                    ApplicationArea = Basic;
                }
                field("Restrict to Member Code"; Rec."Restrict to Member Code")
                {
                    ApplicationArea = Basic;
                    LookupPageId = "Member Listing";
                }
                field("Skip Salary Cutoff Date"; Rec."Skip Salary Cutoff Date")
                {
                    ApplicationArea = Basic;
                }
                field("Payroll Transaction Code"; Rec."Payroll Transaction Code")
                {
                    ApplicationArea = Basic;
                }

            }

            group("Agency")
            {
                Visible = SavingsBool;
                field("Maximum Agency Deposit"; Rec."Maximum Agency Deposit")
                {
                    ApplicationArea = Basic;
                }
                field("Maximum Agency Withdrawable"; Rec."Maximum Agency Withdrawable")
                {
                    ApplicationArea = Basic;
                }
                field("Allowed Transaction"; Rec."Allowed Transaction")
                {
                    ApplicationArea = Basic;
                }

            }
            group("Others")
            {

                field("Advice Sorting Order"; Rec."Advice Sorting Order")
                {
                    ApplicationArea = Basic;
                }

                field("Recovery Priority"; Rec."Recovery Priority")
                {
                    ApplicationArea = Basic;
                }

            }
        }

    }

    actions
    {
        area(processing)
        {
            action("Product Charges")
            {
                ApplicationArea = Basic;
                Caption = 'Product Charges';
                Image = ChangeBatch;
                Promoted = true;
                PromotedCategory = category5;
                RunObject = Page "Loan Product Charges";
                RunPageLink = "Product Code" = field("Product ID");
            }
            action("Product Sub. Type")
            {
                ApplicationArea = Basic;
                Caption = 'Product Sub. Type';
                Image = CreateDocument;
                Promoted = true;
                PromotedCategory = category7;
                RunObject = Page "Loan Sub. Type";
                RunPageLink = "Loan Type" = field("Product ID");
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
        CreditBool: Boolean;
        SavingsBool: Boolean;

    local procedure UpdateControls()
    begin

        CreditBool := false;
        SavingsBool := false;

        if Rec."Product Class" = Rec."product class"::Credit then
            CreditBool := true;
        if Rec."Product Class" = Rec."product class"::Savings then
            SavingsBool := true;
    end;



    trigger OnInit()
    begin
        RestrictAccess
    end;


    procedure RestrictAccess()
    var
        SaccoPermissions: Record "User Setup";
    begin
        SaccoPermissions.Reset;
        SaccoPermissions.SetRange("User ID", UserId);
        SaccoPermissions.SetRange("Credit Setups", true);
        if not SaccoPermissions.FindFirst then
            Error('You do not have the following permission: "Credit Setups"');
    end;
}

