
Report 50344 "Collateral Security Loans"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Collateral Loans.rdl';

    dataset
    {
        dataitem(Members; Members)
        {
            RequestFilterFields = "No.";
            column(ReportForNavId_1; 1)
            {
            }
            column(No_Member; "No.")
            {
            }
            column(Name_Member; Name)
            {
            }
            column(CompName; Company.Name)
            {
            }
            column(CompAddress; Company.Address)
            {
            }
            column(CompPic; Company.Picture)
            {
            }
            dataitem("Loan Security"; "Loan Security")
            {
                DataItemLink = "Member No" = field("No.");
                DataItemTableView = where(Substituted = const(false), "Outstanding Principal" = filter(> 0), "Guarantor Type" = filter(Collateral));
                column(ReportForNavId_4; 4)
                {
                }
                column(CurrentCommitted_LoanGuarantorsandSecurity; "Current Committed")
                {
                }
                column(LoanNo_LoanGuarantors; "Loan No.")
                {
                }
                column(SACCOAccountNo_LoanGuarantors; "Account No.")
                {
                }
                column(Name_LoanGuarantors; Name)
                {
                }
                column(LoanBalance_LoanGuarantors; "Guarantor Loan Balance")
                {
                }
                column(Shares_LoanGuarantors; "Guarantor Deposits")
                {
                }
                column(NoOfLoansGuaranteed_LoanGuarantors; "Loans Guaranteed")
                {
                }
                column(Substituted_LoanGuarantors; Sub)
                {
                }
                column(Date_LoanGuarantors; Date)
                {
                }
                column(SharesRecovery_LoanGuarantors; '')
                {
                }
                column(NewUpload_LoanGuarantors; '')
                {
                }
                column(AmountGuaranteed_LoanGuarantors; "Amount Guaranteed")
                {
                }
                column(StaffPayrollNo_LoanGuarantors; "Staff/Payroll No.")
                {
                }
                column(AccountNo_LoanGuarantors; "Account No.")
                {
                }
                column(SelfGuarantee_LoanGuarantors; "Self Guarantee")
                {
                }
                column(IDNo_LoanGuarantors; "ID No.")
                {
                }
                column(OutstandingBalance_LoanGuarantors; "Outstanding Principal")
                {
                }
                column(MemberGuaranteed_LoanGuarantors; "Member Guaranteed")
                {
                }
                column(PercentageGuaranteed_LoanGuarantors; '')
                {
                }
                column(TotalGuaranteed_LoanGuarantors; "Total Guaranteed")
                {
                }
                column(AvailableShares_LoanGuarantors; "Available Guarantorship")
                {
                }
                column(Signature_LoanGuarantors; '')
                {
                }
                column(MemberNo_LoanGuarantors; "Member No")
                {
                }
                column(LoanType_LoanGuarantors; "Loan Type")
                {
                }
                column(GuaranteedBalance_LoanGuarantors; '')
                {
                }
                column(LoaneeName_LoanGuarantors; "Loanee Name")
                {
                }
                column(lNAME; LOANEE)
                {
                }
                column(MemberNo; MemberNo)
                {
                }
                column(StaffNo; StaffNo)
                {
                }

                column(LoanPrdtName; LoanPrdtName)
                {
                }
                column(Rno; Rno)
                {
                }
                column(Category; Category)
                {
                }
                column(loanDisDate; loanDisDate)
                {
                }
                column(Loan_Type_Name; TemplateLoanTypeName)
                {
                }
                column(Phone; Phone)
                {
                }
                column(TemplateMno; Rno)
                {
                }
                column(TemplateNameOfMember; Name)
                {
                }
                column(TemplateTotalSavings; TemplateTotalSavings)
                {
                }
                column(TemplateLoanNo; "Loan No.")
                {
                }
                column(TemplateAmountApproved; TemplateAmountApproved)
                {
                }
                column(TemplateIssuedDate; TemplateIssuedDate)
                {
                }
                column(TemplateLoanType; TemplateLoanType)
                {
                }
                column(TemplateLoanPeriod; TemplateLoanPeriod)
                {
                }
                column(TemplateLoanBalance; TemplateLoanBalance)
                {
                }
                column(TemplatePrincipal; TemplatePrincipal)
                {
                }
                column(TemplateInterest; TemplateInterest)
                {
                }
                column(TemplateValuationDate; TemplateValuationDate)
                {
                }
                column(TemplateCollateral; TemplateCollateral)
                {
                }
                column(TemplateCollateralValue; TemplateCollateralValue)
                {
                }
                column(TemplateCommittedValue; TemplateCommittedValue)
                {
                }
                column(TemplateChargeRegistration; TemplateChargeRegistration)
                {
                }
                column(TemplateLoanArrears; TemplateLoanArrears)
                {
                }
                column(TemplateDaysInArrears; TemplateDaysInArrears)
                {
                }
                column(TemplateAgingOfArrears; TemplateAgingOfArrears)
                {
                }
                column(TemplateRemarksPerforming; TemplateRemarksPerforming)
                {
                }
                column(TemplateRemarksCharged; TemplateRemarksCharged)
                {
                }

                trigger OnAfterGetRecord()
                var
                    Coll: Record "Loan Collateral Register";
                    SasraCategorization: Record "Sasra Categorization";
                    Savings: Record "Savings Accounts";
                begin
                    Rno := Rno + 1;
                    Sub := '';
                    Phone := '';
                    Clear(TemplateAmountApproved);
                    Clear(TemplateIssuedDate);
                    Clear(TemplateLoanType);
                    Clear(TemplateLoanPeriod);
                    Clear(TemplateLoanBalance);
                    Clear(TemplatePrincipal);
                    Clear(TemplateInterest);
                    Clear(TemplateValuationDate);
                    Clear(TemplateCollateral);
                    Clear(TemplateCollateralValue);
                    Clear(TemplateCommittedValue);
                    Clear(TemplateChargeRegistration);
                    Clear(TemplateLoanArrears);
                    Clear(TemplateDaysInArrears);
                    Clear(TemplateAgingOfArrears);
                    Clear(TemplateRemarksPerforming);
                    Clear(TemplateRemarksCharged);

                    Savings.Reset();
                    Savings.SetRange("Member No.", "Loan Security"."Member No");
                    Savings.SetRange("Product Category", Savings."Product Category"::"Deposit Contribution");
                    Savings.SetAutoCalcFields("Balance (LCY)");
                    if Savings.FindFirst()
                     then
                        TemplateTotalSavings := Savings."Balance (LCY)";

                    if Substituted then
                        Sub := 'Yes';

                    Category := '';

                    if Coll.Get("Loan Security"."Collateral Reg. No.") then
                        if not Coll.IsEmpty() then begin
                            TemplateValuationDate := Coll."Last Valuation Date";
                            TemplateCollateral := Coll."Collateral Details";
                            TemplateCollateralValue := Coll."Charged Value";
                            TemplateChargeRegistration := Coll."No.";
                        end;

                    TemplateCommittedValue := "Current Committed";
                    if (TemplateChargeRegistration = '') and ("Collateral Reg. No." <> '') then
                        TemplateChargeRegistration := "Collateral Reg. No.";
                    if TemplateChargeRegistration <> '' then
                        TemplateRemarksCharged := 'Charged';

                    if Loanss.Get("Loan No.") then begin
                        Loanss.CalcFields(Loanss."Outstanding Principal", Loanss."Outstanding Interest", Loanss."SASRA Arrears", "Loans Category-SACCO", "Loans Category-SASRA");
                        LoanPrdtName := Loanss."Loan Product Type";
                        loanDisDate := Loanss."Disbursement Date";
                        Category := Format(Loanss."Loans Category-SACCO");

                        TemplateAmountApproved := Loanss."Approved Amount";
                        TemplateIssuedDate := Loanss."Disbursement Date";
                        TemplateLoanType := Loanss."Loan Product Type Name";
                        TemplateLoanPeriod := Loanss.Installments;
                        TemplatePrincipal := Loanss."Outstanding Principal";
                        TemplateInterest := Loanss."Outstanding Interest";
                        TemplateLoanBalance := TemplatePrincipal + TemplateInterest;
                        TemplateLoanArrears := Loanss."SASRA Arrears";
                        TemplateAgingOfArrears := Format(Loanss."Loans Category-SASRA");
                        TemplateLoanTypeName := Loanss."Loan Product Type Name";

                        if Loanss."Loans Category-SASRA" = Loanss."Loans Category-SASRA"::Perfoming then
                            TemplateRemarksPerforming := 'Performing';
                    end;

                    SasraCategorization.Reset();
                    SasraCategorization.SetRange("Loan No.", "Loan No.");
                    if SasraCategorization.FindLast() then
                        TemplateDaysInArrears := SasraCategorization."Days in Arrears";

                    if Loanss.Get("Loan No.") then begin
                        LOANEE := Loanss."Member Name";
                        MemberNo := Loanss."Member No.";
                        StaffNo := Loanss."Staff No";
                        if Loanss.Posted = false then CurrReport.Skip;
                    end;
                    if Member.Get("Loan Security"."Member No") then
                        Phone := Member."Mobile Phone No.";
                end;
            }

            trigger OnAfterGetRecord()
            var
                LSecurity: Record "Loan Security";
            begin
                LSecurity.Reset();
                LSecurity.SetRange("Member No", Members."No.");
                LSecurity.setrange("Guarantor Type", LSecurity."Guarantor Type"::Collateral);
                if not LSecurity.FindFirst() then
                    CurrReport.Skip();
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
        Company.Get;
        Company.CalcFields(Company.Picture);
    end;

    var
        Phone: Code[15];
        Member: Record Members;
        loanDisDate: Date;
        Loanss: Record Loans;
        Cust: Record Customer;
        Shares: Decimal;
        Cust2: Record Customer;
        LoanGaurantors: Record "Loan Security";
        LCount: Integer;
        A: Decimal;
        T: Decimal;
        LoanApps: Record Loans;
        Lamount: Decimal;
        LGBalance: Decimal;
        "Account No": Code[10];
        LOANEE: Text[80];
        MemberNo: Code[20];
        StaffNo: Code[20];
        LoanPrdtName: Text;
        PrdtFactory: Record "Product Setup";
        Rno: Integer;
        Company: Record "Company Information";
        Sub: Text;
        Category: Text;
        TemplateTotalSavings: Decimal;
        TemplateAmountApproved: Decimal;
        TemplateIssuedDate: Date;
        TemplateLoanType: Text[100];
        TemplateLoanPeriod: Integer;
        TemplateLoanBalance: Decimal;
        TemplatePrincipal: Decimal;
        TemplateInterest: Decimal;
        TemplateValuationDate: Date;
        TemplateCollateral: Text[200];
        TemplateCollateralValue: Decimal;
        TemplateCommittedValue: Decimal;
        TemplateChargeRegistration: Code[20];
        TemplateLoanArrears: Decimal;
        TemplateDaysInArrears: Integer;
        TemplateAgingOfArrears: Text[30];
        TemplateRemarksPerforming: Text[30];
        TemplateRemarksCharged: Text[30];
        TemplateLoanTypeName: Text[50];
}

