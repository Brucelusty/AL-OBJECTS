
Report 50044 "Loan Guarantors Reports"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Loan Guarators Reports.rdlc';

    dataset
    {
        dataitem(Members; Members)
        {
            RequestFilterFields = "No.";
            DataItemTableView = sorting("No.") order(ascending) where(type = filter('Group|Member'));
            column(ReportForNavId_1102755000; 1102755000)
            {
            }
            column(No_Members; "No.")
            {
            }
            column(Name_SACCOAccount; Name)
            {
            }
            column(MemberNo_SACCOAccount; '')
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
            dataitem(Loans; Loans)
            {
                DataItemLink = "Member No." = field("No.");
                DataItemTableView = where("Total Outstanding Balance" = filter(> 0));
                column(ReportForNavId_1102755001; 1102755001)
                {
                }
                column(CurrentLoansCategorySASRA_Loans; "Loans Category-SACCO")
                {
                }
                column(LoanNo_Loans; "Loan No.")
                {
                }
                column(ApplicationDate_Loans; "Application Date")
                {
                }
                column(LoanProductType_Loans; "Loan Product Type")
                {
                }
                column(RequestedAmount_Loans; "Requested Amount")
                {
                }
                column(LoanProductTypeNam; "Loan Product Type Name")
                {
                }
                column(ApprovedAmount_Loans; "Approved Amount")
                {
                }
                dataitem("Loan Security"; "Loan Security")
                {
                    DataItemLink = "Loan No." = field("Loan No.");
                    column(ReportForNavId_1102755002; 1102755002)
                    {
                    }
                    column(MemberNo_LoanGuarantors; GNo)
                    {
                    }
                    column(Name_LoanGuarantors; GDetails)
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
                    column(AmontGuaranteed_LoanGuarantors; "Current Committed")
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
                    column(Mobile_Phone_No_; GPhoneNo)
                    {
                    }
                    column(OutstandingBalance_LoanGuarantors; "Outstanding Principal")
                    {
                    }
                    column(MemberGuaranteed_LoanGuarantors; "Member Guaranteed")
                    {
                    }

                    trigger OnAfterGetRecord()
                    var
                        Guarantors: Record Members;
                    begin
                        GNo := "Loan Security"."Member No";
                        GDetails := "Loan Security".Name;
                        if Guarantors.get("Loan Security"."Member No") then
                            GPhoneNo := Guarantors."Member No.";


                        Sub := '';
                        if Substituted then
                            Sub := 'Yes';


                        if "Loan Security"."Guarantor Type" = "Loan Security"."guarantor type"::Collateral then begin
                            GNo := "Loan Security"."Collateral Reg. No.";
                            GDetails := "Loan Security"."Security Details";
                        end;
                    end;
                }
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
        Company: Record "Company Information";
        GDetails: Text;
        GNo: Code[20];
        Sub: Text;
        GPhoneNo: Code[20];
}

