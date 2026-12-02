report 50343 "GUARANTORS FINAL DEMAND NOTICE"
{
    Caption = 'GUARANTORS FINAL DEMAND NOTICE';
    DefaultLayout = Word;
    WordLayout = './Layouts/Guarantors Final Demand Notice.docx';

    dataset
    {
        dataitem("Loan Guarantors and Security"; "Loan Security")
        {
            DataItemTableView = WHERE("Amount Guaranteed" = FILTER(> 0),
                                       Name = FILTER(<> ''),
                                       "Guarantor Type" = CONST(Guarantor),
                                       Substituted = CONST(false),
                                       "Self Guarantee" = CONST(false));
            RequestFilterFields = "Loan No.", "Member No", "Account No.";
            column(CompanyLogo; CompanyInfo.Picture)
            {
            }
            column(CompanyEmail; CompanyInfo."E-Mail")
            {
            }
            column(CompanyPhone; CompanyInfo."Phone No.")
            {
            }
            column(CompanyName; CompanyInfo.Name)
            {
            }
            column(CompanyInformation_Letter_Header; CompanyInfo."Letter Head")
            {
            }
            column(CompanyInformation_Letter_Footer; CompanyInfo."Letter Footer")
            {
            }
            column(Credit_Signature; SaccoSetup."Credit Chair Signature")
            {
            }
            column(LoanNo; "Loan Guarantors and Security"."Loan No.")
            {
            }
            column(SavingsAccountNo; "Loan Guarantors and Security"."Account No.")
            {
            }
            column(GuarantorName; "Loan Guarantors and Security".Name)
            {
            }
            column(LoanBalance; "Loan Guarantors and Security"."Outstanding Principal")
            {
            }
            column(AvailableGuarantorship; "Loan Guarantors and Security"."Available Guarantorship")
            {
            }
            column(NoOfLoansGuaranteed; "Loan Guarantors and Security"."No Of Loans Gua.")
            {
            }
            column(Substituted; "Loan Guarantors and Security".Substituted)
            {
            }
            column(GuarantorDate; "Loan Guarantors and Security".Date)
            {
            }
            column(SharesRecovery; '')
            {
            }
            column(NewUpload; '')
            {
            }
            column(AmountGuaranteed; "Loan Guarantors and Security"."Amount Guaranteed")
            {
            }
            column(StaffPayrollNo; "Loan Guarantors and Security"."Staff/Payroll No.")
            {
            }
            column(AccountNo; "Loan Guarantors and Security"."Account No.")
            {
            }
            column(SelfGuarantee; "Loan Guarantors and Security"."Self Guarantee")
            {
            }
            column(IDNo; "Loan Guarantors and Security"."ID No.")
            {
            }
            column(OutstandingBalance; "Loan Guarantors and Security"."Outstanding Principal")
            {
            }
            column(MemberGuaranteed; "Loan Guarantors and Security"."Member Guaranteed")
            {
            }
            column(PercentageGuaranteed; '')
            {
            }
            column(TotalGuaranteed; "Loan Guarantors and Security"."Total Guaranteed")
            {
            }
            column(AvailableShares; "Loan Guarantors and Security"."Available Guarantorship")
            {
            }
            column(GuarantorSignature; "Loan Guarantors and Security".Signature)
            {
            }
            column(MemberNo; "Loan Guarantors and Security"."Member No")
            {
            }
            column(LoanType; "Loan Guarantors and Security"."Loan Type")
            {
            }
            column(GuaranteedBalance; "Loan Guarantors and Security"."Current Committed")
            {
            }
            column(LoaneeName; "Loan Guarantors and Security"."Loanee Name")
            {
            }
            column(GuarantorType; "Loan Guarantors and Security"."Guarantor Type")
            {
            }
            column(CollateralRegNo; "Loan Guarantors and Security"."Collateral Reg. No.")
            {
            }
            column(CurrentDate; Format(Today, 0, 4))
            {
            }
            column(GuarantorFullName; GuarantorName)
            {
            }
            column(GuarantorEmployer; GuarantorEmployerCode)
            {
            }
            column(GuarantorPhone; GuarantorPhone)
            {
            }
            column(GuarEmail; GuarantorEmail)
            {
            }
            column(GuarantorEmail; GuarantorEmail)
            {
            }
            column(GuarantorStaffNo; GuarantorStaffNo)
            {
            }
            column(GuarStaffNo; GuarantorStaffNo)
            {
            }
            column(Signature; SignatureImage.Signature)
            {
            }
            column(IstNoticeDate; '')
            {
            }
            column(date; Today)
            {
            }
            column(GuarTel; GuarantorPhone)
            {
            }
            dataitem(Loans; Loans)
            {
                DataItemLink = "Loan No." = FIELD("Loan No.");
                RequestFilterFields = "Loan No.";
                column(LoanOutstandingPrincipal; Loans."Outstanding Principal")
                {
                }
                column(LoanNumber; Loans."Loan No.")
                {
                }
                column(StaffNoLoan; Loans."Staff No")
                {
                }
                column(LoanApplicationDate; Loans."Application Date")
                {
                }
                column(LoanProductType_Loans; Loans."Loan Product Type")
                {
                }
                column(LoanMemberNo; Loans."Member No.")
                {
                }
                column(LoanRequestedAmount; Loans."Requested Amount")
                {
                }
                column(LoanApprovedAmount; Loans."Approved Amount")
                {
                }
                column(LoanInterestRate; Loans."Annual Interest %")
                {
                }
                column(MemberName_Loans; Loans."Member Name")
                {
                }
                column(LoanOutstandingInterest; Loans."Outstanding Interest")
                {
                }
                column(LoanOutstandingBills; '')
                {
                }
                column(TotalLoans; Loans."Total Outstanding Balance")
                {
                }
                column(LoanInstallments; Loans.Installments)
                {
                }
                column(LoanProductTypeName; Loans."Loan Product Type Name")
                {
                }
                column(LoanDisbursementDate; Loans."Disbursement Date")
                {
                }
                column(NoticeIssuedDate; NoticeIssueDate)
                {
                }
                column(LastPaymentDate; LastPaymentDate)
                {
                }
                column(TotalOutstandingAmount; Loans."Outstanding Interest" + Loans."Outstanding Principal")
                {
                }
                column(FirstNoticeDate; '')
                {
                }
                column(TotalLoanBalance; Loans."Outstanding Interest" + Loans."Outstanding Principal")
                {
                }
                column(LoanEmployerCode; Loans."Employer Code")
                {
                }
                column(LoanStaffNo; Loans."Staff No")
                {
                }
                column(MonthsInArrears; MonthsInArrears)
                {
                }

                trigger OnAfterGetRecord()
                var
                    GracePeriod: DateFormula;
                begin
                    NoticeIssueDate := FinalDemandDate;
                    FindLastPaymentDate();
                    MonthsInArrears := 0;
                    DaysInArrear := 0;

                    AsAt := Today;
                    SActivities.GetDefaultedAmount("Loan Guarantors and Security"."Loan No.", AsAt, ExpectedAmt, AmtPaid, DefAmount, DaysInArrear, ArrearsDate, false, GracePeriod);

                    MonthsInArrears := DaysToMonths(DaysInArrear);
                end;
            }

            trigger OnAfterGetRecord()
            begin


                if MemberRec.Get("Loan Guarantors and Security"."Member No") then begin
                    GuarantorName := MemberRec.Name;
                    GuarantorEmployerCode := MemberRec."Employer Code";
                    GuarantorStaffNo := MemberRec."Payroll/Staff No.";
                    GuarantorEmail := MemberRec."E-Mail";
                    GuarantorPhone := MemberRec."Mobile Phone No.";
                end;


            end;

            trigger OnPreDataItem()
            begin
                if SelectedLoanNo <> '' then
                    SetRange("Loan No.", SelectedLoanNo);

                if SelectedGuarantorMemberNo <> '' then
                    SetRange("Member No", SelectedGuarantorMemberNo);

                if SelectedGuarantorAccountNo <> '' then
                    SetRange("Account No.", SelectedGuarantorAccountNo);

                if SaccoSetup.Get() then
                    SaccoSetup.CalcFields("Credit Chair Signature");

                if not CompanyInfoLoaded then begin
                    CompanyInfo.Get();
                    CompanyInfo.CalcFields(Picture, "Letter Head", "Letter Footer");
                    CompanyInfoLoaded := true;
                end;
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(content)
            {
                group(NoticeSelection)
                {
                    Caption = 'Notice Selection';

                    field(SelectedLoanNo; SelectedLoanNo)
                    {
                        ApplicationArea = All;
                        Caption = 'Loan No.';
                        ToolTip = 'Specifies the defaulted loan to print notice for.';
                        TableRelation = Loans."Loan No.";

                        trigger OnValidate()
                        begin
                            Clear(SelectedGuarantorMemberNo);
                            Clear(SelectedGuarantorAccountNo);
                        end;
                    }

                    field(SelectedGuarantorMemberNo; SelectedGuarantorMemberNo)
                    {
                        ApplicationArea = All;
                        Caption = 'Guarantor Member No.';
                        ToolTip = 'Specifies the guarantor to send the notice to.';
                        TableRelation = Members."No.";

                        trigger OnValidate()
                        begin
                            Clear(SelectedGuarantorAccountNo);
                        end;
                    }

                    field(SelectedGuarantorAccountNo; SelectedGuarantorAccountNo)
                    {
                        ApplicationArea = All;
                        Caption = 'Guarantor Account No.';
                        ToolTip = 'Specifies the guarantor savings account to target if a member has multiple accounts.';
                        TableRelation = "Savings Accounts"."No.";
                    }
                }

                field(FinalDemandDate; FinalDemandDate)
                {
                    ApplicationArea = All;
                    Caption = 'Final Demand Date';
                    ToolTip = 'Specifies the date printed on the guarantors final demand notice.';
                }
            }
        }

        actions
        {
        }

        trigger OnOpenPage()
        begin
            if FinalDemandDate = 0D then
                FinalDemandDate := Today;
        end;
    }

    labels
    {
    }

    var
        LastPaymentDate: Date;
        NoticeIssueDate: Date;
        FinalDemandDate: Date;

        LedgerEntries: Record "Credit Ledger Entry";
        MemberRec: Record Members;
        SaccoSetup: Record "Sacco Setup";
        SignatureImage: Record "Member Images";
        CompanyInfo: Record "Company Information";

        GuarantorName: Text[100];
        GuarantorStaffNo: Code[50];
        GuarantorPhone: Code[40];
        GuarantorEmail: Text[80];
        GuarantorEmployerCode: Code[30];

        CompanyInfoLoaded: Boolean;

        SelectedLoanNo: Code[20];
        SelectedGuarantorMemberNo: Code[20];
        SelectedGuarantorAccountNo: Code[20];

        SActivities: codeunit "Sacco Activities";
        AsAt: Date;
        ExpectedAmt: Decimal;
        DefAmount: Decimal;
        DaysInArrear: Integer;
        ArrearsDate: Date;
        PostAddress: Text;
        PhysicalAddress: Text;
        AmtPaid: Decimal;
        IssuedDate: Date;
        DefInterest: Decimal;
        MonthsInArrears: Integer;

    local procedure FindLastPaymentDate()
    begin
        LedgerEntries.Reset();
        LedgerEntries.SetRange("Member No.", Loans."Member No.");
        LedgerEntries.SetRange("Loan No.", Loans."Loan No.");
        LedgerEntries.SetFilter(
            "Transaction Type",
            '%1|%2',
            LedgerEntries."Transaction Type"::"Loan Disbursement",
            LedgerEntries."Transaction Type"::"Principal Repayment"
        );
        if LedgerEntries.FindLast() then
            LastPaymentDate := LedgerEntries."Posting Date"
        else
            Clear(LastPaymentDate);
    end;

    procedure DaysToMonths(DaysInArrear: Integer): Integer
    var
        Months: Integer;
    begin
        // Approximate conversion: 30 days = 1 month
        Months := Round(DaysInArrear / 30, 1);
        exit(Months);
    end;
}

