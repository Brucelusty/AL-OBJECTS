report 50310 "Offset Slip"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Offset Slip.rdl';

    dataset
    {
        dataitem("Membership closure"; "Member Exit")
        {
            DataItemTableView = SORTING("No.");
            RequestFilterFields = "No.";
            column(StaffNo_Membershipclosure; "Membership closure".EmployerCode)
            {
            }
            column(FORMAT_TODAY_0_4_; Format(Today, 0, 4))
            {
            }
#pragma warning disable AL0667
            column(CurrReport_PAGENO; CurrReport.PageNo)
#pragma warning restore AL0667
            {
            }
            column(USERID; UserId)
            {
            }
            column(CompanyInfo__Address_2_; Company."Address 2")
            {
            }
            column(CompanyInfo_Address; Company.Address)
            {
            }
            column(Company_Name; Company.Name)
            {
            }
            column(Company_Picture; Company.Picture)
            {
            }
            column(Members__No__; "Membership closure"."Member No.")
            {
            }
            column(No_Membershipclosure; "Membership closure"."No.")
            {
            }
            column(Members_Name; "Membership closure"."Member Name")
            {
            }
            column(Members_ID; "Membership closure"."ID No.")
            {
            }
            column(Amount; Amount)
            {
            }
            column(product; Product)
            {
            }
            column(Interests; "Membership closure"."Total Interest")
            {
            }
            column(Loan; "Membership closure"."Total Loan Outstanding")
            {
            }
            column(Refund; "Membership closure"."Total Refundable")
            {
            }
            column(DepositRefundable_Membershipclosure; "Membership closure"."Total Refundable")
            {
            }
            column(WithdrawalFee; WithdrawalFee)
            {
            }

            column(MembershipFee; MembershipFee)
            {
            }
            column(OffsetFee; OffsetFee)
            {
            }
            column(RejoiningFee; RejoiningFee)
            {
            }
            column(ChargeAmount; ChargeAmount)
            {
            }
            column(MemberStatus; MemberStatus)
            {
            }
            column(ApprovedBy; ApprovedBy)
            {
            }
            column(EmployerCode; EmployerCode)
            {
            }
            column(ShareCapitalAmount; ShareCapitalAmount)
            {
            }
            column(LienAmount; LienAmount)
            {
            }
            column(DepositAmount; DepositAmount)
            {

            }

            column(Withheld_Amount; "Retained Shares Deductable")
            {

            }
            column(Destination_Account; "Transfer Account")
            {

            }
            column(AmountTrans; Amount)
            {

            }
            column(TransferAmount; TransferAmount)
            {

            }
            column(Destination_Name; "Transfer Account Name")
            {

            }
            dataitem(Loans; Loans)
            {
                DataItemLink = "Member No." = FIELD("Member No.");
                DataItemTableView = WHERE("Total Outstanding Balance" = FILTER(> 0));
                column(LoanNo_Loans; Loans."Loan No.")
                {
                }
                column(LoanProductType_Loans; Loans."Loan Product Type")
                {
                }
                column(LoanProductTypeName_Loans; Loans."Loan Product Type Name")
                {
                }
                column(OutstandingPenalty_Loans; Loans."Outstanding Penalty")
                {
                }
                column(TotalOutstandingBalance_Loans; Loans."Total Outstanding Balance")
                {
                }
                column(OutstandingBalance_Loans; Loans."Outstanding Principal")
                {
                }
                column(OutstandingInterest_Loans; Loans."Outstanding Interest")
                {
                }


            }


            trigger OnAfterGetRecord()
            begin

                if not "Membership closure".Posted then begin
                    "Membership closure".ValidateAmounts;
                    "Membership closure".Modify;
                end;

                if Members.Get("Membership closure"."Member No.") then begin
                    MemberStatus := Format(Members.Status);
                    EmployerCode := Members."Employer Code";
                end;



                ShareCapitalAmount := 0;
                LienAmount := 0;
                DepositAmount := 0;

                Account.Reset;
                Account.SetRange("Member No.", "Membership closure"."Member No.");
                Account.SetRange("Product Category", Account."Product Category"::"Share Capital");
                if Account.Find('-') then begin
                    Account.CalcFields("Balance (LCY)");
                    ShareCapitalAmount := Account."Balance (LCY)";
                end;


                Account.Reset;
                Account.SetRange("Member No.", "Membership closure"."Member No.");
                Account.SetRange("Product Category", Account."Product Category"::"Deposit Contribution");
                if Account.Find('-') then begin
                    Account.CalcFields("Balance (LCY)");
                    DepositAmount := Account."Balance (LCY)";
                end;


                WithdrawalFee := 0;
                NetPayable := 0;
                FWithdrawal := 0;
                UBFRefund := 0;
                OffsetFee := 0;
                RejoiningFee := 0;
                MembershipFee := 0;

                TotalLoan := "Membership closure"."Total Principal" + "Membership closure"."Total Interest" + "Membership closure"."Total Penalty";


                OffsetFee := 0;// Round(GenSetUp."Closure Loan Offset Fee %" / 100 * (TotalLoan - "Membership closure"."Defaulter Loan"));

                WithdrawalFee := "Membership closure"."Exit Charge" + "Duty on Exit Charge"; //GetWithdrawalFee();





            end;

            trigger OnPreDataItem()
            begin
                if Company.Get() then
                    Company.CalcFields(Company.Picture);

                GenSetUp.Get();
            end;
        }
    }

    requestpage
    {

        layout
        {
        }

        actions
        {
        }
    }

    labels
    {
    }

    var
        WithdrawalFee: Decimal;
        ProductName: text[100];
        TransferAmount: Decimal;
        NetRefund: Decimal;
        FWithdrawal: Decimal;
        NetPayable: Decimal;
        FOSAInterest: Decimal;
        FExpenses: Decimal;
        CICLoan: Decimal;
        InsFund: Decimal;
        UnpaidDividends: Decimal;
        Account: Record "Savings Accounts";
        Company: Record "Company Information";
        UBFRefund: Decimal;
        GenSetUp: Record "Sacco Setup";
        Vend: Record Vendor;
        CurrReport_PAGENOCaptionLbl: Label 'Page';
        ACCOUNT_CLOSURE_SLIPCaptionLbl: Label 'ACCOUNT CLOSURE SLIP';
        Member_No_CaptionLbl: Label 'Member No.';
        Current_Oustanding_LoanCaptionLbl: Label 'Current Oustanding Loan';
        Deposit_ContributionCaptionLbl: Label 'Deposit Contribution';
        Other_DeductionsCaptionLbl: Label 'Other Deductions';
        Insurance_Fund_CaptionLbl: Label 'Insurance Fund ';
        ADD__Unpaid_DividendsCaptionLbl: Label 'ADD: Unpaid Dividends';
        LESS_CaptionLbl: Label 'LESS:';
        ADD_CaptionLbl: Label 'ADD:';
        Net_RefundCaptionLbl: Label 'Net Refund';
        Withdrawal_FeesCaptionLbl: Label 'Withdrawal Fees';
        Batch_No_CaptionLbl: Label 'Batch No.';
        //Prepared_By__________________________________________________________________________________________________________________Lbl: Label 'Prepared By: ....................................................................................................................................................................';
        //Approved_By__________________________________________________________________________________________________________________Lbl: Label 'Approved By: ....................................................................................................................................................................';
        //Signature_Date_______________________________________________________________________________________________________________Lbl: Label 'Signature/Date: ....................................................................................................................................................................';
        //Signature_Date____________________________________________________________________________________________________________000Lbl: Label 'Signature/Date: ....................................................................................................................................................................';
        Member_StatusCaptionLbl: Label 'Member Status';
        FOSA_Accrued_InterestCaptionLbl: Label 'FOSA Accrued Interest';
        FOSA_Current_Oustanding_LoanCaptionLbl: Label 'FOSA Current Oustanding Loan';
        Shares_CapitalCaptionLbl: Label 'Shares Capital';
        Funeral_ExpensesCaptionLbl: Label 'Funeral Expenses';
        Under_Excess_InsuranceCaptionLbl: Label 'Under/Excess Insurance';
        Capital_ReserveCaptionLbl: Label 'Capital Reserve';
        Insurance__CIC_CaptionLbl: Label 'Insurance (CIC)';
        TotalCaptionLbl: Label 'Total';
        TotalCaption_Control1102760055Lbl: Label 'Total';
        UBF_Refund_CaptionLbl: Label 'UBF Refund ';

        Product: Code[20];
        Amount: Decimal;
        MemberwithdrawalNotice: Record "Member Exit Notice";

        TransactionCharges: Record "Transaction Charges";
        TCharges: Decimal;
        ChargeAmount: Decimal;

        Refund: Decimal;
        OffsetFee: Decimal;
        LoanType: Record "Product Setup";
        RejoiningFee: Decimal;
        TotalLoan: Decimal;
        ProductFact: Record "Product Setup";
        SavProduct: Text;
        MembershipFee: Decimal;
        Members: Record Members;
        Cust: Record Customer;
        MemberStatus: Text;
        EmployerCode: Text;
        ApprovedBy: Text;
        PostedBy: Text;
        ApprovalEntries: Record "Approval Entry";
        ShareCapitalAmount: Decimal;
        LienAmount: Decimal;
        DepositAmount: Decimal;

}

