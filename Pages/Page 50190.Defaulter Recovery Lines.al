
Page 50190 "Defaulter Recovery Lines"
{
    PageType = ListPart;
    SourceTable = "Defaulter Recovery Lines";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(LoanNo; Rec."Loan No.")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(GuarantorMemberNo; Rec."Guarantor Member No.")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(GuarantorSavingsAccount; Rec."Guarantor Savings Account")
                {
                    ApplicationArea = Basic;
                }
                field(GuarantorName; Rec."Guarantor Name")
                {
                    ApplicationArea = Basic;
                }
                field(WithdrawableSavings; Rec."Withdrawable Savings")
                {
                    ApplicationArea = Basic;
                }

                field("Loan Balance After Offset"; Rec."Loan Balance After Offset")
                {
                    ApplicationArea = Basic;
                }
                field("Committed Loan Balance"; Rec."Committed Loan Balance")
                {
                    ApplicationArea = Basic;
                }
                field(NonWithdrableSavings; Rec."Non-Withdrable Savings")
                {
                    ApplicationArea = Basic;
                }
                field(AmountGuaranteed; Rec."Amount Guaranteed")
                {
                    ApplicationArea = Basic;
                }
                field(LoanAllocation; Rec."Loan Allocation")
                {
                    ApplicationArea = Basic;
                }
                field(AmounttoRecover; Rec."Amount to Recover")
                {
                    ApplicationArea = Basic;
                }
                field(AmountRecovered; Rec."Amount Recovered")
                {
                    ApplicationArea = Basic;
                }
            }
        }
    }

    actions
    {
    }
}

