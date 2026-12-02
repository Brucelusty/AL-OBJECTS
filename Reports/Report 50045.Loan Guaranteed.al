
Report 50045 "Loan Guaranteed"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Loan Guaranteed.rdlc';

    dataset
    {
        dataitem(Members; Members)
        {
            RequestFilterFields = "No.";
            DataItemTableView = sorting("No.") order(ascending) where(type = filter('Group|Member'));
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
                DataItemTableView = where(Substituted = const(false), "Outstanding Principal" = filter(> 0));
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

                trigger OnAfterGetRecord()
                begin
                    Rno := Rno + 1;
                    Sub := '';

                    if Substituted then
                        Sub := 'Yes';

                    Category := '';

                    //"Loan Security"."Guarantor Deposits":=0;
                    if Loanss.Get("Loan No.") then begin
                        Loanss.CalcFields(Loanss."Outstanding Principal", "Loans Category-SACCO");
                        LoanPrdtName := Loanss."Loan Product Type";
                        Category := Format(Loanss."Loans Category-SACCO");
                    end;

                    if Loanss.Get("Loan No.") then begin
                        LOANEE := Loanss."Member Name";
                        MemberNo := Loanss."Member No.";
                        StaffNo := Loanss."Staff No";
                        if Loanss.Posted = false then CurrReport.Skip;
                    end;
                end;
            }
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
        Loanss: Record Loans;
        Cust: Record Members;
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
}

