
Page 50191 "Sacco Setup"
{
    ApplicationArea = Basic;
    DeleteAllowed = false;
    PageType = Card;
    SourceTable = "Sacco Setup";
    UsageCategory = Tasks;

    layout
    {
        area(content)
        {
            group(General)
            {
                field(MembershipAge; Rec."Membership Age")
                {
                    ApplicationArea = Basic;
                }
                field(MemberPictureMandatory; Rec."Member Picture Mandatory")
                {
                    ApplicationArea = Basic;
                }
                field(GuarantorsMultiplier; Rec."Guarantors Multiplier")
                {
                    ApplicationArea = Basic;
                }
                field(StaffCanGuaranteeLoan; Rec."Staff Can Guarantee Loan")
                {
                    ApplicationArea = Basic;
                }
                field(SelfGuarantee; Rec."Self Guarantee %")
                {
                    ApplicationArea = Basic;
                }
                //nich

                field("Next of Kin Mandatory"; Rec."Next of Kin Mandatory")
                {
                    ApplicationArea = Basic;
                }
                field("Nominee Mandatory"; Rec."Nominee Mandatory")
                {
                    ApplicationArea = Basic;
                }
                field("Kin % Allocation Mandatory"; Rec."Kin % Allocation Mandatory")
                {
                    ApplicationArea = Basic;
                }
                field("BBF Expense Account"; Rec."BBF Payment Account")
                {
                    ApplicationArea = Basic;
                }
                field("BEF Paying Bank"; Rec."BEF Paying Bank")
                {
                    ApplicationArea = Basic;
                    Caption = 'BFF Paying Bank';
                }
                field("Allow Self Approval"; Rec."Allow Self Approval")
                {
                    ApplicationArea = Basic;
                }
                field(ExciseDuty; Rec."Excise Duty (%)")
                {
                    ApplicationArea = Basic;
                }
                field(ExciseDutyGL; Rec."Excise Duty GL")
                {
                    ApplicationArea = Basic;
                }
                field(DormancyPeriod; Rec."Dormancy Period")
                {
                    ApplicationArea = Basic;
                }
                field("Sacco Contacts"; Rec."Sacco Contacts")
                {
                    ApplicationArea = Basic;
                }
                field("Bank Name"; Rec."Bank Name")
                {
                    ApplicationArea = Basic;
                }
                field("Bank Account No,"; Rec."Bank Account No,")
                {
                    ApplicationArea = Basic;
                }
                field("Bank Account Name"; Rec."Bank Account Name")
                {
                    ApplicationArea = Basic;
                }
                field("Registration Comm. Expense"; Rec."Registration Comm. Expense")
                {
                    ApplicationArea = Basic;
                }
                field("File Keeping Period"; Rec."File Keeping Period")
                {
                    ApplicationArea = Basic;
                }
            }
            group("Credit Management")
            {
                field(LoanInterestAutomation; Rec."Loan Interest Automation")
                {
                    ApplicationArea = Basic;
                }
                field(LoanInterestDate; Rec."Loan Interest Date")
                {
                    ApplicationArea = Basic;
                }
                field(SpecificLoanInterestDay; Rec."Specific Loan Interest Day")
                {
                    ApplicationArea = Basic;
                }
                field("Loan Insurance Date"; Rec."Loan Insurance Date")
                {
                    ApplicationArea = Basic;
                }
                field("Specific Loan Insurance Day"; Rec."Specific Loan Insurance Day")
                {
                    ApplicationArea = Basic;
                }
                field(CalcLoanInterestOn; Rec."Calc. Loan Interest On")
                {
                    ApplicationArea = Basic;
                }
                field(CollateralofLimitToUse; Rec."Collateral % of Limit To Use")
                {
                    ApplicationArea = Basic;
                }
                field(MaximumValuationPeriod; Rec."Maximum Valuation Period")
                {
                    ApplicationArea = Basic;
                }
                field(PenaltyDaysFromExpPayDay; Rec."Penalty Days From Exp. Pay Day")
                {
                    ApplicationArea = Basic;
                }
                field(MinimumAmttoPenalize; Rec."Minimum Amt to Penalize")
                {
                    ApplicationArea = Basic;
                }
                field(LoanReschedulingFee; Rec."Loan Rescheduling Fee")
                {
                    ApplicationArea = Basic;
                }
                field(LoanRestructureFee; Rec."Loan Restructure Fee")
                {
                    ApplicationArea = Basic;
                }
                field("Checkoff Control"; Rec."Checkoff Control")
                {
                    ApplicationArea = Basic;
                }
                field("Duplum Interest Period"; Rec."Duplum Interest Period")
                {
                    ApplicationArea = Basic;
                }

                field("Email File Path"; Rec."Email File Path")
                {
                    ApplicationArea = Basic;
                }
                field("Reminder SMs Date"; Rec."Reminder SMs Date")
                {
                    ApplicationArea = Basic;
                }
                field("Pause Defaulter Offset"; Rec."Pause Defaulter Offset")
                {
                    ApplicationArea = Basic;
                    Caption = 'Stop Defaulter Recovery';
                    Visible = false;
                }
                field("Remove Loan Restriction"; Rec."Remove Loan Restriction")
                {
                    ApplicationArea = Basic;
                }
                field("Commission %"; Rec."Commission %")
                {
                    ApplicationArea = Basic;
                }
                field("Arrears Grace Period"; Rec."Arrears Grace Period")
                {
                    ApplicationArea = Basic;
                }
            }
            group("Savings Management")
            {
                field(TellerCanSelfTransact; Rec."Teller Can Self-Transact")
                {
                    ApplicationArea = Basic;
                }
                field(ChequeRejectPeriod; Rec."Cheque Reject Period")
                {
                    ApplicationArea = Basic;
                }
                field(ExternalSTOAccountNo; Rec."External STO Account No.")
                {
                    ApplicationArea = Basic;
                }
                field(IncomeControlAccount; Rec."Income Control Account")
                {
                    ApplicationArea = Basic;
                }
                field(ByPassChequeClearingDays; Rec."By Pass Cheque Clearing Days")
                {
                    ApplicationArea = Basic;
                }
                field(FDInterestAccrual; Rec."FD Interest Accrual")
                {
                    ApplicationArea = Basic;
                }
                field("Maximum ATM Limit"; Rec."Maximum ATM Limit")
                {
                    ApplicationArea = Basic;
                }
                field("ATM Card No Characters"; Rec."ATM Card No Characters")
                {
                    ApplicationArea = Basic;
                }
                field("Internal STO Charge"; Rec."Internal STO Charge")
                {
                    ApplicationArea = Basic;
                }

                field("External STO Charge"; Rec."External STO Charge")
                {
                    ApplicationArea = Basic;
                }
                field("Charge Activation Fee"; Rec."Charge Activation Fee")
                {
                    ApplicationArea = Basic;
                }
                field("Activation Fee Charge"; Rec."Activation Fee Charge")
                {
                    ApplicationArea = Basic;
                }

            }
            group(Dividends)
            {
                field(DividendYearDate; Rec."Dividend Year Date")
                {
                    ApplicationArea = Basic;
                }
                field(DividendProcessingAccount; Rec."Dividend Processing Account")
                {
                    ApplicationArea = Basic;
                }
                field(DividendCharge; Rec."Dividend Charge")
                {
                    ApplicationArea = Basic;
                }
                field(DividendProcessingCharge; Rec."Dividend Processing Charge")
                {
                    ApplicationArea = Basic;
                }
                field(DividendActivityCode; Rec."Dividend Activity Code")
                {
                    ApplicationArea = Basic;
                }
            }
            group("Member Exit")
            {
                field(MemberExitNoticePeriod; Rec."Member Exit Notice Period")
                {
                    ApplicationArea = Basic;
                }
                field(MemberExitCharge; Rec."Member Exit Charge")
                {
                    ApplicationArea = Basic;
                }
                field(ActivateEarlyExitCharge; Rec."Activate Early Exit Charge")
                {
                    ApplicationArea = Basic;
                }
                field(EarlyMemberExitCharge; Rec."Early Member Exit Charge")
                {
                    ApplicationArea = Basic;
                }
                field(MemberExitTransferAccount; Rec."Member Exit Transfer Account")
                {
                    ApplicationArea = Basic;
                }
                field("Exit Min. Balance"; Rec."Exit Min. Balance")
                {
                    ApplicationArea = Basic;
                }
            }
            group(Notifications)
            {
                field(SendReceiptEmail; Rec."Send Receipt Email")
                {
                    ApplicationArea = Basic;
                }
                field(SendReceiptSMS; Rec."Send Receipt SMS")
                {
                    ApplicationArea = Basic;
                }
                field("SMS ClientID"; Rec."SMS ClientID")
                {
                    ApplicationArea = Basic;
                    visible = false;
                }
                field("SMS PassKey"; Rec."SMS PassKey")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field("SMS Sender"; Rec."SMS Sender")
                {
                    ApplicationArea = Basic;
                }
                field("SMS ServiceID"; Rec."SMS ServiceID")
                {
                    ApplicationArea = Basic;
                }
                field("AGM Msg"; Rec."AGM Msg")
                {
                    ApplicationArea = Basic;
                }
                field("Activate SMS"; Rec."Activate SMS")
                {
                    ApplicationArea = Basic;
                }
                field("Specific Document No. Exclude"; Rec."Specific Document No. Exclude")
                {
                    ApplicationArea = Basic;
                }

            }
            group(AdminSignatures)
            {
                Caption = 'Administrative Signatures';
                field("Chairman Signature"; Rec."Chairman Signature")
                {
                    ApplicationArea = Basic;
                }
                field("Secretary Signature"; Rec."Secretary Signature")
                {
                    ApplicationArea = Basic;
                }
                field("Credit Chair Signature"; Rec."Credit Chair Signature")
                {
                    ApplicationArea = Basic;
                }
            }
        }
    }

    actions
    {
    }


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
        SaccoPermissions.SetRange("General Setups", true);
        if not SaccoPermissions.FindFirst then
            Error('You do not have the following permission: "General Setups"');
    end;
}

