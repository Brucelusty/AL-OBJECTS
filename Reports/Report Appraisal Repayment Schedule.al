
Report 50193 "Appraisal Repayment Schedule"
{
    DefaultLayout = RDLC;
#pragma warning disable AL0835
    RDLCLayout = './Layouts/Loan Repayment Schedule.rdlc';
#pragma warning restore AL0835

    dataset
    {
        dataitem(Loans; "Member Salary Appraisal")
        {
            column(ReportForNavId_1; 1)
            {
            }
            column(CompName; CompInfo.Name)
            {
            }
            column(CompLogo; CompInfo.Picture)
            {
            }
            column(LoanNo; Loans."Appraisal No.")
            {
            }
            column(LoanProductType; Loans."Loan Product Type")
            {
            }
            column(InsuranceAmount; InsAmount)
            {
            }
            column(MemberNo; Loans."Member No.")
            {
            }
            column(ApprovedAmount; Loans."Recommended Amount")
            {
            }
            column(LoanAmt; LoanAmt)
            {
            }
            column(AnnualInterest; Loans."Annual Interest %")
            {
            }
            column(MemberName; Loans."Name")
            {
            }
            column(Installments; Loans.Period)
            {
            }
            column(DisbursementDate; Loans.Date)
            {
            }
            column(LoanProductTypeName; Loans."Loan Product Type")
            {
            }
            dataitem(Schedule; "Loan Repayment Schedule")
            {
                DataItemLink = "Loan No." = field("Appraisal No.");
                column(ReportForNavId_11; 11)
                {
                }
                column(RepaymentDate; Schedule."Repayment Date")
                {
                }
                column(LoanAmount; Schedule."Loan Amount")
                {
                }
                column(MonthlyPrincipal; Schedule."Monthly Principal")
                {
                }
                column(MonthlyInterest; Schedule."Monthly Interest")
                {
                }
                column(MonthlyAppraisal; Schedule."Monthly Appraisal")
                {
                }
                column(MonthlyRepayment; Schedule."Monthly Repayment" + InsAmount)
                {
                }
                column(LoanBalance; Schedule."Loan Balance")
                {
                }
                column(LineNo; Schedule."Line No.")
                {
                }
                trigger OnAfterGetRecord()
                var
                    ProductSetup: Record "Product Setup";
                    IntDen: Integer;
                    Months: Integer;
                    LoanBalance: Decimal;
                begin

                    LoanBalance := Schedule."Loan Balance";
                    if LoanBalance < 0 then
                        LoanBalance := 0;

                    InsAmount := 0;

                    ProductSetup.Get(Loans."Loan Product Type");
                    ProductSetup.TestField("Insurance Rate (Min.)");
                    Loans.TestField(Period);
                    Months := 12;

                    Months := 12;

                    case ProductSetup."Repayment Frequency" of
                        ProductSetup."Repayment Frequency"::Daily:
                            IntDen := 365;
                        ProductSetup."Repayment Frequency"::Weekly:
                            IntDen := 52;
                        ProductSetup."Repayment Frequency"::Monthly:
                            IntDen := 12;
                        ProductSetup."Repayment Frequency"::Quarterly:
                            IntDen := 4;
                        ProductSetup."Repayment Frequency"::"Tri-Annual":
                            IntDen := 3;
                        ProductSetup."Repayment Frequency"::"Bi-Annual":
                            IntDen := 2;
                        ProductSetup."Repayment Frequency"::Bonus:
                            IntDen := 1;
                    end;

                    InsAmount :=
                      Round(Months / 12 * LoanBalance * ProductSetup."Insurance Rate (Min.)" / IntDen / 100, 0.01, '=');

                end;
            }

            trigger OnAfterGetRecord()
            var
                CLedger: Record "Credit Ledger Entry";
                RSchedule: Record "Loan Repayment Schedule";
                LastDate: Date;
                LoanBalance: Decimal;
                BalDate: Date;
                Days: Integer;
                TDays: Integer;
                IntDen: Integer;
                Months: Integer;
                ProductSetup: Record "Product Setup";
                SaccoSetup: Record "Sacco Setup";
                RepSchedule: Record "Loan Repayment Schedule";
            begin

                LoanAmt := Loans."Recommended Amount";
                LoanRepaymentSchedule.Reset;
                LoanRepaymentSchedule.SetRange("Loan No.", Loans."Appraisal No.");
                LoanRepaymentSchedule.SetFilter("Loan Amount", '>0');
                if LoanRepaymentSchedule.FindFirst then
                    LoanAmt := LoanRepaymentSchedule."Loan Amount";

                LoanBalance := LoanAmt;

                /*if LoanBalance < 0 then
                    LoanBalance := 0;

                //IntAmount := LoanBalance * Loans."Annual Interest %" / 1200;
                ProductSetup.Get(Loans."Loan Product Type");
                ProductSetup.TestField("Insurance Rate (Min.)");
                Loans.TestField(Period);
                Months := 12;



                // Interest denominator mapping
                case ProductSetup."Repayment Frequency" of
                    ProductSetup."Repayment Frequency"::Daily:
                        IntDen := 365;
                    ProductSetup."Repayment Frequency"::Weekly:
                        IntDen := 52;
                    ProductSetup."Repayment Frequency"::Monthly:
                        IntDen := 12;
                    ProductSetup."Repayment Frequency"::Quarterly:
                        IntDen := 4;
                    ProductSetup."Repayment Frequency"::"Tri-Annual":
                        IntDen := 3;
                    ProductSetup."Repayment Frequency"::"Bi-Annual":
                        IntDen := 2;
                    ProductSetup."Repayment Frequency"::Bonus:
                        IntDen := 1;
                end;

                InsAmount := ROUND(Months / 12 * LoanBalance * ProductSetup."Insurance Rate (Min.)" / IntDen / 100, 0.01, '=');
*/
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

    trigger OnInitReport()
    begin
        CompInfo.Get;
        CompInfo.CalcFields(Picture);
    end;

    var
        CompInfo: Record "Company Information";
        LoanRepaymentSchedule: Record "Loan Repayment Schedule";
        LoanAmt: Decimal;
        InsAmount: Decimal;
}

