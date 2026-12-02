
Report 50001 "Member Register"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Member Register.rdlc';
    UsageCategory = ReportsandAnalysis;

    dataset
    {
        dataitem(Members; Members)
        {
            RequestFilterFields = "No.", Name, "ID No.", "Mobile Phone No.", "Company No.", "Payroll/Staff No.", "Date Filter", "Member Status", "Relationship Officer Name", "Branch Code", Status;
            column(Employer_Code; "Employer Code")
            {
            }
            column(SalaryProcessing; SalaryProcessing)
            {

            }
            column(Employer_Name; "Employer Name")
            {
            }
            column(Member_Category; "Member Category")
            {
            }
            column(Member_Status; "Member Status")
            {
            }
            column(E_Mail; "E-Mail")
            {
            }
            column(KRA_PIN; "KRA PIN")
            {
            }
            column(Member_Class; "Member Class")
            {
            }
            column(Status_Members; Members.Status)
            {
            }
            column(BranchCode; Members."Global Dimension 2 Code")
            {
            }
            column(CompanyName; Company.Name)
            {
            }
            column(CompanyPicture; Company.Picture)
            {
            }
            column(No_Members; "No.")
            {
            }
            column(Old_Member_No; Members."Old Member No.")
            {
            }
            column(Name_Members; Name)
            {
            }
            column(CompanyName_Members; Members."Company Name")
            {
            }
            column(PayrollStaffNo_Members; "Payroll/Staff No.")
            {
            }
            column(RegistrationDate_Members; Members."Registration Date")
            {
            }
            column(IDNo_Members; Members."ID No.")
            {
            }
            column(MobilePhoneNo_Members; Members."Mobile Phone No.")
            {
            }
            column(ShareDeposit; ShareDeposit)
            {
            }
            column(OrdinaryShares; OrdinaryShares)
            {
            }
            column(ShareCapital; ShareCapital)
            {
            }
            column(AssetShares; AssetShares)
            {
            }
            column(Housing; Housing)
            {
            }
            column(MDFShares; MDFShares)
            {
            }
            column(FosaAvailBal; FosaAvailBal)
            {
            }
            column(FosaBookBal; FosaBookBal)
            {
            }
            column(RelationshipOfficerName_Members; Members."Relationship Officer Name")
            {
            }
            column(LoanBalance; LoanBalance)
            {
            }
            column(FreeShares; FreeShares)
            {
            }
            column(Micro; Micro)
            {
            }
            column(DateofBirth_Members; Members."Date of Birth")
            {
            }
            column(Age; Age)
            {
            }

            trigger OnAfterGetRecord()
            var
                Emp: Record customer;
                Log: Record "File Movement Log";
                Loans: Record Loans;
            begin
                MemberNo := "No.";
                TCont := 0;
                Age := 0;

                SalaryProcessing := '';
                SavingsAccounts.Reset();
                SavingsAccounts.SetRange("Member No.", "No.");
                SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Ordinary Savings");
                if SavingsAccounts.FindFirst() then begin
                    if SavingsAccounts."Salary Processing" then
                        SalaryProcessing := 'Yes';
                end;


                if "Member Status" = "Member Status"::" " then begin
                    "Member Status" := "Member Status"::Active;
                    Modify();
                end;

                if Members."Date of Birth" <> 0D then begin
                    Age := Date2dmy(Today, 3) - Date2dmy(Members."Date of Birth", 3);
                end;

                if Members."Employer Code" = '004' then begin
                    if not Members.Pensioner then begin
                        Members.Pensioner := true;
                        Members.Modify();
                    end;

                    Loans.Reset();
                    Loans.SetRange("Member No.", "No.");
                    if Loans.FindFirst() then begin
                        repeat
                            Loans."Repay Mode" := Loans."Repay Mode"::Pension;
                            Loans.Source := Loans.Source::FOSA;
                            Loans."Global Dimension 1 Code" := 'FOSA';
                            Loans.Modify();
                        until Loans.Next() = 0;
                    end;
                end;

                if Emp.Get("Employer Code") then begin

                    if Members."Employer Name" <> Emp.Name then begin
                        Members."Employer Name" := Emp.Name;
                        Members.modify;
                        Commit();
                    end;
                    if Emp."Account Type" <> Emp."Account Type"::Employer then begin
                        Emp."Account Type" := Emp."Account Type"::Employer;
                        Emp.Modify();
                        Commit();
                    end;
                    if Emp."Advice Method" <> Emp."Advice Method"::Changes then begin
                        Emp."Advice Method" := Emp."Advice Method"::Changes;
                        Emp.Modify();
                        Commit();
                    end;
                end;

                ShareCapital := 0;
                ShareDeposit := 0;
                LoanBalance := 0;

                /*
                     if Employee.Get(Members."Relationship Officer") then begin
                    if Members."Relationship Officer Name" <> Employee."First Name" + ' ' + Employee."Last Name" then begin
                        Members."Relationship Officer Name" := Employee."First Name" + ' ' + Employee."Last Name";
                        Members.Modify;
                    end;
                end;

          
                if ("Relationship Officer Name" = '') or ("Branch Manager Name" = '') then begin


                    if UserSetup.Get("Captured By") then begin
                        UserSetup.TestField("Global Dimension 2 Code");

                        UserSetup.TestField("Staff No");
                        "Relationship Officer" := UserSetup."Staff No";

                        HREmployees.Get("Relationship Officer");
                        "Relationship Officer Name" := HREmployees."First Name" + ' ' + HREmployees."Last Name";

                        UserSetup.Reset;
                        UserSetup.SetRange("Global Dimension 2 Code", "Global Dimension 2 Code");
                        UserSetup.SetRange("Branch Manager", true);
                        if UserSetup.FindFirst then begin
                            "Branch Manager" := UserSetup."Staff No";
                            HREmployees.Get("Branch Manager");
                            "Branch Manager Name" := HREmployees."First Name" + ' ' + HREmployees."Last Name";
                        end;

                        Modify;
                    end;

                end;
                */

                ShareCapital := MemberActivities.GetAccountBalance(Legacy.GetShareCapitalAccount("No."));
                OrdinaryShares := MemberActivities.GetAccountBalance(Legacy.GetOrdinaryAccount("No."));
                ShareDeposit := MemberActivities.GetAccountBalance(Legacy.GetDepositAccount("No."));

                LoanBalance := Legacy.GetTotalLoanOutstandingBalanceAsAT("No.");


                if WithoutLoans then begin
                    if LoanBalance > 0 then
                        CurrReport.Skip();
                end;


            end;

            trigger OnPreDataItem()
            begin
                Company.Get;
                //Company.CalcFields(Picture);

                DFilter := Members.GetFilter("Date Filter");
            end;
        }
    }

    requestpage
    {

        layout
        {

            area(content)
            {
                group(CustomFilters)
                {

                    field("Members Without Loans"; WithoutLoans)
                    {
                    }
                }
            }
        }

        actions
        {
        }
    }

    labels
    {
    }

    var
        ProductFactory: Record "Product Setup";
        Loans: Record Loans;
        Cust: Record Members;
        ClolumHeader: Code[10];
        ColumnValue: Decimal;
        MemberNo: Code[10];
        PayrollNo: Code[10];
        Name: Text;
        Interest: Decimal;
        Amount: Decimal;
        Turn: Integer;
        CulumnA: array[50] of Code[10];
        Company: Record "Company Information";
        i: Integer;
        EDcode: Code[10];
        SaccoCode: Code[10];
        NarationCode: Text;
        IntCode: Integer;
        ActionCode: Code[10];
        TransCode: Integer;
        ChAdvice: Record "Monthly Advice";
        AccCont: Decimal;
        AccBalance: Decimal;
        HeaderNo: Code[20];
        TCont: Decimal;
        SavingsAccounts: Record "Savings Accounts";
        SDate: Date;
        EDate: Date;
        AdvDate: Date;
        EmpCode: Code[20];
        DFilter: Text;
        ReportCategry: Option Savings,Loans;
        ShareDeposit: Decimal;
        OrdinaryShares: Decimal;
        ShareCapital: Decimal;
        AssetShares: Decimal;
        Housing: Decimal;
        FosaBookBal: Decimal;
        MDFShares: Decimal;
        FosaAvailBal: Decimal;
        MemberActivities: Codeunit "Member Activities";
        LoanBalance: Decimal;
        Employee: Record Employee;
        UserSetup: Record "User Setup";
        HREmployees: Record Employee;
        FreeShares: Decimal;
        SkyMbanking: Codeunit "Sky Mbanking";
        Micro: Decimal;
        Age: Integer;
        WithoutLoans: Boolean;
        Legacy: Codeunit Legacy;
        SalaryProcessing: Text;

}

