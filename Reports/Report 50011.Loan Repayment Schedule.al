report 50011 "Loan Repayment Schedule"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Loan Repayment Schedule.fixed.rdlc';

    dataset
    {
        dataitem(Loans; Loans)
        {
            column(ReportForNavId_1; 1) { }
            column(CompName; CompInfo.Name) { }
            column(CompLogo; CompInfo.Picture) { }
            column(LoanNo; Loans."Loan No.") { }
            column(LoanProductType; Loans."Loan Product Type") { }
            column(MemberNo; Loans."Member No.") { }
            column(ApprovedAmount; Loans."Approved Amount") { }
            column(LoanAmt; LoanAmt) { }
            column(AnnualInterest; Loans."Annual Interest %") { }
            column(MemberName; Loans."Member Name") { }
            column(Installments; Loans.Installments) { }
            column(DisbursementDate; Loans."Disbursement Date") { }
            column(LoanProductTypeName; Loans."Loan Product Type Name") { }

            dataitem(Schedule; "Loan Repayment Schedule")
            {
                DataItemLink = "Loan No." = field("Loan No.");

                column(ReportForNavId_11; 11) { }
                column(RepaymentDate; Schedule."Repayment Date") { }
                column(LoanAmount; Schedule."Loan Amount") { }
                column(MonthlyPrincipal; Schedule."Monthly Principal") { }
                column(MonthlyInterest; Schedule."Monthly Interest") { }
                column(MonthlyInsurance; MonthlyInsurance) { }
                column(MonthlyAppraisal; Schedule."Monthly Appraisal") { }
                column(MonthlyRepayment; Schedule."Monthly Repayment" + MonthlyInsurance) { }
                column(LoanBalance; Schedule."Loan Balance") { }
                column(LineNo; Schedule."Line No.") { }

                trigger OnAfterGetRecord()
                var
                    BalanceToUse: Decimal;
                begin
                    MonthlyInsurance := 0;

                    if IsLegacyPeriod then begin

                        if OutstandingBal > 0 then begin

                            BalanceToUse := Schedule."Loan Balance" + Schedule."Monthly Principal";

                            if BalanceToUse > 0 then
                                CalculateInsurance(BalanceToUse);
                        end;
                    end else if Loans."Disbursement Date" >= DMY2Date(01, 02, 2026) then begin
                        BalanceToUse := Schedule."Loan Balance";
                        if BalanceToUse < 0 then
                            BalanceToUse := 0;

                        if BalanceToUse > 0 then
                            CalculateInsurance(BalanceToUse);
                    end;
                end;
            }

            trigger OnAfterGetRecord()
            begin
                LoanAmt := Loans."Approved Amount";

                IsLegacyPeriod := (Loans."Disbursement Date" >= DMY2Date(01, 05, 2024)) and
                                  (Loans."Disbursement Date" <= DMY2Date(31, 08, 2025));

                if IsLegacyPeriod then begin
                    Loans.SetRange("Date Filter");
                    Loans.CalcFields("Outstanding Principal");
                    OutstandingBal := Loans."Outstanding Principal";
                end else
                    OutstandingBal := 0;
            end;
        }
    }

    trigger OnInitReport()
    begin
        CompInfo.Get();
        CompInfo.CalcFields(Picture);
    end;

    local procedure CalculateInsurance(BalanceToUse: Decimal)
    var
        ProductSetup: Record "Product Setup";
        IntDen: Integer;
        Months: Integer;
    begin
        ProductSetup.Get(Loans."Loan Product Type");
        ProductSetup.TestField("Insurance Rate (Min.)");
        Loans.TestField(Installments);

        Months := 12;

        case Loans."Repayment Frequency" of
            Loans."Repayment Frequency"::Daily:
                IntDen := 365;
            Loans."Repayment Frequency"::Weekly:
                IntDen := 52;
            Loans."Repayment Frequency"::Monthly:
                IntDen := 12;
            Loans."Repayment Frequency"::Quarterly:
                IntDen := 4;
            Loans."Repayment Frequency"::"Tri-Annual":
                IntDen := 3;
            Loans."Repayment Frequency"::"Bi-Annual":
                IntDen := 2;
            Loans."Repayment Frequency"::Yearly:
                IntDen := 1;
            Loans."Repayment Frequency"::Bonus:
                IntDen := 1;
        end;

        MonthlyInsurance :=
          Round(Months / 12 * BalanceToUse * ProductSetup."Insurance Rate (Min.)" / IntDen / 100, 0.01, '=');
    end;

    var
        CompInfo: Record "Company Information";
        LoanAmt: Decimal;
        MonthlyInsurance: Decimal;
        OutstandingBal: Decimal;
        IsLegacyPeriod: Boolean;
}