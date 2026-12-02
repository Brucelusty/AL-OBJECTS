/// <summary>
/// Report Loan Salary Appraisal (ID 52188617).
/// </summary>
report 50192 "Loan Salary Appraisal"
{
    ApplicationArea = All;
    Caption = 'Loan Salary Appraisal';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Loan Salary Appraisal.rdlc';
    dataset
    {
        dataitem(MemberSalaryAppraisal; "Member Salary Appraisal")
        {
            column(AppraisalNo; "Appraisal No.")
            {
            }
            column(Date; "Date")
            {
            }
            column(LastModifiedBy; "Last Modified By")
            {
            }
            column(BasicPay; "Basic Pay")
            {
            }
            column(HouseAllowance; "House Allowance")
            {
            }
            column(CommuterAllowance; "Commuter Allowance")
            {
            }
            column(OtherAllowances; "Other Allowances")
            {
            }
            column(GrossPay; "Gross Pay")
            {
            }
            column(Tax; Tax)
            {
            }
            column(BOSALoans; "BOSA Loans")
            {
            }
            column(Pension; Pension)
            {
            }
            column(NHIF; NHIF)
            {
            }
            column(NSSF; NSSF)
            {
            }
            column(BOSASavings; "BOSA Savings")
            {
            }
            column(OtherDeductions; "Other Deductions")
            {
            }
            column(AthirdofGrossPay; "1/3 of Gross Pay")
            {
            }
            column(ExternalClearance; "External Clearance")
            {
            }
            column(ExternalClearanceCharges; "External Clearance Charges")
            {
            }
            column(TopUpLoan; "Top Up Loan")
            {
            }
            column(TopUpCommission; "Top Up Commission")
            {
            }
            column(UpfrontInterest; "Upfront Interest")
            {
            }
            column(Insurance; Insurance)
            {
            }
            column(FOSALoans; "Fosa Loan Balance")
            {
            }
            column(STO; STO)
            {
            }
            column(NetSalary; "Net Salary")
            {
            }
            column(PercentageofNetSalary; "Percentage of Net Salary")
            {
            }
            column(LoanToRunAt; "BOSA Loan To Run At")
            {
            }
            column(FOSALoanToRunAt; "FOSA Loan To Run At")
            {
            }
            column(MemberCategory; "Member Category")
            {
            }
            column(Qualification; Qualification)
            {
            }
            column(Period; Period)
            {
            }
            column(MonthlyRepayment; "Monthly Repayment")
            {
            }
            column(PrincipalRepayment; "Principal Repayment")
            {
            }
            column(InterestRepayment; "Interest Repayment")
            {
            }
            column(ToDeduct; "To Deduct")
            {
            }
            column(MaxMonthlyDeduction; "Max. Monthly Deduction")
            {
            }
            column(NetSalaryAfterFosaDed; "Net Salary After Fosa Ded")
            {
            }
            column(LoanProductType; "Loan Product Type")
            {
            }
            column(RequestedAmount; "Requested Amount")
            {
            }
            column(TotalCharges; "Total Charges")
            {
            }
            column(MemberNo; "Member No.")
            {
            }
            column(NoSeries; "No. Series")
            {
            }
            column(CapturedBy; "Captured By")
            {
            }
            column(Status; Status)
            {
            }
            column(AnnualInterest; "Annual Interest %")
            {
            }
            column(Name; Name)
            {
            }
            column(NetLoanTakeHome; "Net Loan Take Home")
            {
            }
            column(RecommendedAmount; "Recommended Amount")
            {
            }
            column(MemberType; "Member Type")
            {
            }
            column(Multiplier; Multiplier)
            {
            }
            column(ShareDeposits; "Share Deposits")
            {
            }
            column(BOSALoanbalance; "BOSA Loan balance")
            {
            }
            column(MaximumCredit; "Maximum Credit")
            {
            }
            //ADDED FIELDS
            column(DepositMultiplier; "Deposit Multiplier")
            {
            }
            column(Deposit_Boosting; "Deposit Boosting")
            {
            }
            column(Share_Capital_Boosting; "Share Capital Boosting")
            {
            }
            column(Appraisal_Type; "Appraisal Type")
            {
            }
            column(Net_Salary; "Net Salary")
            {
            }
            column(FOSA_Loan_To_Run_At; "FOSA Loan To Run At")
            {
            }
            column(Product_Description; "Product Description")
            {
            }
            column(Net_Salary_Multiplier__; "Net Salary Multiplier %")
            {
            }
            column(BOSA_Loan_To_Run_At; "BOSA Loan To Run At")
            {
            }
            column(Total_Loan_to_Pay; "Total Loan to Pay")
            {
            }
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group(GroupName)
                {
                }
            }
        }
        actions
        {
            area(processing)
            {
            }
        }
    }
}
