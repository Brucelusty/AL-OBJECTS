Report 50066 "Defaulter Notice-1"
{
    // DefaultLayout = RDLC;
    // RDLCLayout = './Layouts/Defaulter Notice-1.rdlc';
    DefaultLayout = Word;
    WordLayout = './Layouts/Defaulter Notice-1.docx';
    UsageCategory = ReportsAndAnalysis;

    dataset
    {
        dataitem(Loans; Loans)
        {
            RequestFilterFields = "Loan No.";
            column(ReportForNavId_2; 2)
            {
            }
            column(CompanyInformation_Name; CompanyInformation.Name)
            {
            }
            column(CompanyInformation_Letter_Header; CompanyInformation."Letter Head")
            {
            }
            column(CompanyInformation_Letter_Footer; CompanyInformation."Letter Footer")
            {
            }
            column(Credit_Signature; SaccoSetup."Credit Chair Signature")
            {
            }
            column(CompanyAddress; CompanyAddress)
            {
            }
            column(CompPhone; CompanyInformation."Phone No.")
            {
            }
            column(CompanyTelephone; CompanyTelephone)
            {
            }
            column(PhoneNo_Members; Members."Mobile Phone No.")
            {
            }
            column(No_Members; Members."No.")
            {
            }
            column(Name_Members; Members.Name)
            {
            }
            column(CompName; CompName)
            {
            }
            column(OutstandingBalance_Loans; Loans."Outstanding Principal")
            {
            }
            column(LoanNo_Loans; Loans."Loan No.")
            {
            }
            column(ApplicationDate_Loans; Loans."Application Date")
            {
            }
            column(LoanProductType_Loans; Loans."Loan Product Type Name")
            {
            }
            column(MemberNo_Loans; Loans."Member No.")
            {
            }
            column(RequestedAmount_Loans; Loans."Requested Amount")
            {
            }
            column(ApprovedAmount_Loans; Loans."Approved Amount")
            {
            }
            column(Interest_Loans; Loans."Annual Interest %")
            {
            }
            column(MemberName_Loans; Loans."Member Name")
            {
            }
            column(OutstandingInterest_Loans; Loans."Outstanding Interest")
            {
            }
            column(OutstandingBills_Loans; Loans."Total Arrears")
            {
            }
            column(OutstandingAppraisal_Loans; Loans."Outstanding Appraisal")
            {
            }
            column(Installments_Loans; Loans.Installments)
            {
            }
            column(LoanProductTypeName_Loans; Loans."Loan Product Type Name")
            {
            }
            column(DisbursementDate_Loans; Loans."Disbursement Date")
            {
            }
            column(IssuedDate; Format(IssuedDate, 0, '<Day,2>-<Month,2>-<Year4>'))
            {
            }
            column(LastPayDate; LastPayDate)
            {
            }
            column(PrincipalArrears_Loans; Loans."Principal Arrears")
            {
            }
            column(OutstandingPenalty_Loans; Loans."Outstanding Penalty")
            {
            }
            column(TotalOutstandingBalance_Loans; Loans."Total Outstanding Balance")
            {
            }
            column(DefAmount; DefAmount)
            {
            }
            column(PostAddress; PostAddress)
            { }
            column(PhysicalAddress; PhysicalAddress)
            { }
            column(ID_No_; "ID No.")
            { }
            column(AsAt; Format(AsAt, 0, '<Day,2>-<Month,2>-<Year4>'))
            {
            }
            column(CRSign; saccoSetup."Credit Chair Signature")
            { }
            column(MonthsInArrears; MonthsInArrears)
            { }
            dataitem("Loan Guarantors and Security"; "Loan Security")
            {
                DataItemLink = "Loan No." = field("Loan No.");
                DataItemTableView = where("Guarantor Type" = filter(Guarantor), Substituted = const(false));
                column(ReportForNavId_19; 19)
                {
                }
                column(PhoneNo; Cust."Mobile Phone No.")
                {
                }
                column(LoanNo_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."Loan No.")
                {
                }
                column(SavingsAccountNoMemberNo_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."Account No.")
                {
                }
                column(Name_LoanGuarantorsandSecurity; "Loan Guarantors and Security".Name)
                {
                }
                column(LoanBalance_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."Guarantor Loan Balance")
                {
                }
                column(Shares_LoanGuarantorsandSecurity; 0)
                {
                }
                column(NoOfLoansGuaranteed_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."Loans Guaranteed")
                {
                }
                column(Substituted_LoanGuarantorsandSecurity; "Loan Guarantors and Security".Substituted)
                {
                }
                column(Date_LoanGuarantorsandSecurity; "Loan Guarantors and Security".Date)
                {
                }
                column(AmountGuaranteed_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."Amount Guaranteed")
                {
                }
                column(StaffPayrollNo_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."Staff/Payroll No.")
                {
                }
                column(AccountNo_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."Account No.")
                {
                }
                column(SelfGuarantee_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."Self Guarantee")
                {
                }
                column(IDNo_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."ID No.")
                {
                }
                column(OutstandingBalance_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."Outstanding Principal")
                {
                }
                column(MemberGuaranteed_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."Member Guaranteed")
                {
                }
                column(TotalGuaranteed_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."Total Guaranteed")
                {
                }
                column(AvailableShares_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."Available Guarantorship")
                {
                }
                column(MemberNo_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."Member No")
                {
                }
                column(LoanType_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."Loan Type")
                {
                }
                column(LoaneeName_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."Loanee Name")
                {
                }
                column(GuarantorType_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."Guarantor Type")
                {
                }
                column(CollateralRegNo_LoanGuarantorsandSecurity; "Loan Guarantors and Security"."Collateral Reg. No.")
                {
                }

                trigger OnAfterGetRecord()
                begin
                    if Cust.Get("Loan Guarantors and Security"."Member No") then;
                end;
            }

            trigger OnAfterGetRecord()
            var
                GracePeriod: DateFormula;
            begin
                DaysInArrear := 0;
                MonthsInArrears := 0;

                Members.Get(Loans."Member No.");
                PostAddress := Members.Address;
                PhysicalAddress := Members."Address 2";

                IssuedDate := CalcDate('14D', Today);
                Loans.CalcFields("Outstanding Principal");

                AmtPaid := Loans."Approved Amount" - Loans."Outstanding Principal";

                LedgerEntries.Reset;
                LedgerEntries.SetRange("Member No.", "Member No.");
                LedgerEntries.SetRange("Loan No.", "Loan No.");
                LedgerEntries.SetFilter("Transaction Type", '%1|%2', LedgerEntries."transaction type"::"Loan Disbursement", LedgerEntries."transaction type"::"Principal Repayment");
                if LedgerEntries.FindLast then begin
                    LastPayDate := LedgerEntries."Posting Date";
                end;

                AsAt := Today;
                SActivities.GetDefaultedAmount(Loans."Loan No.", AsAt, ExpectedAmt, AmtPaid, DefAmount, DaysInArrear, ArrearsDate, false, GracePeriod);
                DefInterest := SActivities.GetInterestArrears(Loans."Loan No.", AsAt);
                DefAmount += DefInterest;

                MonthsInArrears := DaysToMonths(DaysInArrear);
            end;


            trigger OnPreDataItem()
            begin

                CompName := COMPANYNAME;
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

    trigger OnPreReport()
    begin
        if CompanyInformation.Get then
            CompanyInformation.CalcFields("Letter Head", "Letter Footer");
        SaccoSetup.Get();
        SaccoSetup.CalcFields("Credit Chair Signature");
        CompanyAddress := CompanyInformation.Address + ' -Post Code: ' + CompanyInformation."Post Code" + ' -City:' + CompanyInformation.City + ' Region: ' + CompanyInformation."Country/Region Code";
        CompanyTelephone := 'Tel: ' + CompanyInformation."Phone No." + ' -Office Tel: ' + CompanyInformation."Phone No. 2";
        CommunicationOnline := 'E-mail: ' + CompanyInformation."E-Mail" + '- Website: ' + CompanyInformation."Home Page";
    end;

    procedure DaysToMonths(DaysInArrear: Integer): Integer
    var
        Months: Integer;
    begin
        // Approximate conversion: 30 days = 1 month
        Months := Round(DaysInArrear / 30, 1);
        exit(Months);
    end;

    var
        CompName: Text[100];
        LastPayDate: Date;
        LedgerEntries: Record "Credit Ledger Entry";
        IssuedDate: Date;
        CompanyInformation: Record "Company Information";
        CompanyAddress: Text;
        CompanyTelephone: Text;
        CommunicationOnline: Text;
        Members: Record Members;
        RSchedule: Record "Loan Repayment Schedule";
        AmtPaid: Decimal;
        ExpAmt: Decimal;
        SActivities: codeunit "Sacco Activities";
        AsAt: Date;

        MonthsInArrears: Integer;
        ExpectedAmt: Decimal;
        DefAmount: Decimal;
        DaysInArrear: Integer;
        ArrearsDate: Date;
        PostAddress: Text;
        PhysicalAddress: Text;
        SaccoSetup: Record "Sacco Setup";
        Cust: record Members;
        DefInterest: Decimal;
}

