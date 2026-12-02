page 50553 "UPG_XML Library"
{
    Caption = 'UPG_XML Library';
    PageType = Card;

    layout
    {
        area(content)
        {
            group(General)
            {
            }
        }
    }


    actions
    {
        area(navigation)
        {
            group(Additional)
            {
                Image = Employee;

                action("Reverse Register")
                {
                    Image = ViewComments;
                    //RunObject = Page "Update Bank Details";
                    trigger OnAction()
                    var
                        myInt: Integer;
                        GLRegister: Record "G/L Register";
                        ReversalEntry: Record "Auto Reversal Entry";
                        CLEdger: Record "Credit Ledger Entry";
                    begin

                        GLRegister.Reset;
                        GLRegister.SetRange("Creation Date", DMY2Date(03, 10, 2023));
                        GLRegister.SetRange("User ID", 'PORTSACCO\ROBERT.KARIOKI');
                        GLRegister.SetRange("Journal Batch Name", 'RKARIOKI');
                        GLRegister.SetFilter("No.", '%1..%2', 600710, 611685);
                        if GLRegister.FindFirst then begin
                            repeat
                                CLEdger.Reset();
                                CLEdger.SetRange("Entry No.", GLRegister."From Entry No.", GLRegister."To Entry No.");
                                CLEdger.SetRange("Transaction Type", CLEdger."Transaction Type"::"Interest Due");
                                CLEdger.SetRange(Reversed, false);
                                if CLEdger.FindFirst() then
                                    ReversalEntry.ReverseRegister(GLRegister."No.");
                            until GLRegister.Next() = 0;
                        end;
                        Message('Done');
                    end;
                }

                action("Update PRD Details")
                {
                    Image = ViewComments;
                    RunObject = Page "Update PRD Details";
                }

                action("Update Branch Codes")
                {
                    Image = ViewComments;
                    RunObject = Page "Update Branch Codes";
                }
                action("Import FA Lines")
                {
                    Image = ViewComments;
                    RunObject = xmlport "Import FA Lines";
                }
                action("Interest Refund")
                {
                    Image = ViewComments;
                    RunObject = report "Interest Refund";
                }
                action("Member Balances")
                {
                    Image = ViewComments;
                    RunObject = page "Member Balances";
                }
                action("Import Member Balances")
                {
                    Image = ViewComments;
                    RunObject = xmlport "Import Member Balances";
                }

                action("Transfer MLedger Balances")
                {
                    Image = ViewComments;
                    RunObject = Report "Transfer MLedger Balances";
                }
                action(GenerateMemberBalances)
                {
                    Image = ViewComments;
                    RunObject = Report "Generate Old Balances";
                }
                action(DivLedger)
                {
                    Image = ViewComments;
                    RunObject = Page "Dividend Ledger Entry";
                }
                action(MLedger)
                {
                    Image = ViewComments;
                    RunObject = Page "Member Ledger Entry";
                }
                action(IntDueCorrection)
                {
                    Image = ViewComments;
                    RunObject = Report "Interest Due Correction";
                }
                action("Div Interest Correction")
                {
                    Image = ViewComments;
                    RunObject = Report "Div Interest Correction";
                }

                action(UpdatePension)
                {
                    Image = ViewComments;
                    trigger OnAction()
                    var
                        myInt: Integer;
                        PeriodTrans: Record "Payroll Period Transactions";
                        EmployeeTRans: Record "Payroll Employee Transactions";
                    begin
                        PeriodTrans.Reset();
                        PeriodTrans.SetRange("Transaction Code", 'D001');
                        PeriodTrans.SetRange(Updated, false);
                        if PeriodTrans.FindFirst() then begin
                            repeat
                                PeriodTrans.Balance += PeriodTrans.Amount;
                                PeriodTrans.Updated := true;
                                PeriodTrans.Modify();
                                EmployeeTRans.Reset();
                                EmployeeTRans.SetRange("Employee Code", PeriodTrans."Employee Code");
                                EmployeeTRans.SetRange("Transaction Code", PeriodTrans."Transaction Code");
                                EmployeeTRans.SetRange("Payroll Period", DMY2Date(01, 01, 2023), Today);
                                if EmployeeTRans.FindFirst() then begin
                                    EmployeeTRans.Balance := PeriodTrans.Balance;
                                    EmployeeTRans.Modify();
                                end;
                            until PeriodTrans.Next() = 0;
                            Message('Updated: %1', PeriodTrans.Count);
                        end;
                    end;
                }
                action(P9OLD)
                {
                    Image = ViewComments;
                    RunObject = Page P9OLD;
                }
                action(P9NEW)
                {
                    Image = ViewComments;
                    RunObject = Page P9NEW;
                }

                action("Update Pension")
                {
                    Image = ViewComments;
                    trigger OnAction()
                    var
                        STO: Record "Standing Order Header";
                        BanK: Record "Bank Account";
                        GLEntry: Record "G/L Entry";
                        Members: Record Members;
                    begin
                        Members.Reset();
                        Members.SetRange(Pensioner, true);
                        if Members.FindFirst() then begin
                            repeat

                                STO.Reset();
                                STO.SetRange("Member No.", Members."No.");
                                STO.Setfilter("Income Type", '<>%1', STO."Income Type"::Pension);
                                if STO.FindFirst() then begin
                                    repeat
                                        STO."Income Type" := STO."Income Type"::Pension;
                                        STO.Modify();
                                    until STO.Next = 0;
                                    Message('UPdated');
                                end;
                            until Members.Next() = 0;
                        end;

                    end;
                }
                action("Update Bank 14")
                {
                    Image = ViewComments;
                    trigger OnAction()
                    var
                        BLedger: Record "Bank Account Ledger Entry";
                        STO: Record "Standing Order Header";
                        BanK: Record "Bank Account";
                        GLEntry: Record "G/L Entry";
                    begin

                        BLedger.Reset();
                        BLedger.SetRange("Bank Account No.", 'BNK_014');
                        BLedger.SetFilter("External Document No.", 'STO*');
                        if BLedger.FindFirst() then begin
                            if Confirm('Proceed: ' + Format(BLedger.count) + '?') Then begin
                                repeat

                                    if STO.Get(BLedger."External Document No.") then begin
                                        BanK.get(BLedger."Bank Account No.");
                                        Bank.CalcFields("GL Account");
                                        BLedger.Description := STO."Source Account No." + ': ' + STO."Source Account Name";
                                        BLedger.Modify();

                                        GLEntry.Reset();
                                        GLEntry.SetRange("G/L Account No.", BanK."GL Account");
                                        GLEntry.SetRange("Entry No.", BLedger."Entry No.");
                                        GLEntry.SetRange(Amount, BLedger."Amount (LCY)");
                                        if GLEntry.FindFirst() then begin
                                            GLEntry.Description := BLedger.Description;
                                            GLEntry.Modify();
                                        end;
                                    end;

                                until BLedger.Next() = 0;
                                Message('UPdated');
                            end;
                        end;

                    end;
                }
                action("Update STO Next Date")
                {
                    Image = ViewComments;
                    trigger OnAction()
                    var
                        STO: Record "Standing Order Header";
                        BanK: Record "Bank Account";
                        GLEntry: Record "G/L Entry";
                    begin
                        STO.Reset();
                        STO.SetRange("Income Type", STO."Income Type"::Business);
                        STO.SetRange(Status, STO.Status::Approved);
                        STO.setfilter("Effective/Start Date", '<%1', DMY2Date(01, 01, 2023));
                        if STO.FindFirst() then begin
                            repeat
                                if STO."Effective/Start Date" <> 0D then begin
                                    STO."Next Run Date" := DMY2Date(Date2DMY(STO."Effective/Start Date", 1), 01, 2023);
                                    STO.Modify();
                                end;
                            until STO.Next = 0;
                            Message('UPdated');
                        end;

                    end;
                }
            }
            group(HR)
            {
                Caption = 'HR';
                Image = Employee;
                action("Loan Interest Reversal")
                {
                    Image = ViewComments;
                    RunObject = Report "Loan Interest Reversal";
                }
                action("FA LEDGER")
                {
                    Image = ViewComments;
                    RunObject = Page "FA LEDGER";
                }
                action("Update Junior")
                {
                    Image = ViewComments;
                    RunObject = Page "Update Junior";
                }
                action("VendorsListing")
                {
                    Image = ViewComments;
                    RunObject = Page VendorsListing;
                }
                action("Bank Ledger")
                {
                    Image = ViewComments;
                    RunObject = Page "Bank Ledger";
                }
                action("Payslip Data")
                {
                    Image = ViewComments;
                    RunObject = Page "Payslip Data";
                }
                action("UPGX HR Employee Transfer")
                {
                    Image = ViewComments;
                    RunObject = Page "UPGX HR Employee Transfer";
                }
                action("FDR Import")
                {
                    Image = ViewComments;
                    RunObject = Page "FDR Import";
                }

                action("Transaction Codes")
                {
                    Image = ViewComments;
                    RunObject = Page "Transaction Codes";
                }
                action("Employee Transactions")
                {
                    Image = ViewComments;
                    RunObject = Page "Employee Transactions";
                }
            }
            group(TestCodeunits)
            {
                Caption = 'Test Codeunits';
                Image = Employee;
                action("Upload Pictures")
                {
                    Image = ViewComments;
                    RunObject = Report "Upload Pictures";
                }
                action("HR EMPLOYEE")
                {
                    Image = ViewComments;
                    RunObject = Page "HR EMPLOYEE";
                }
                action("Member Updates")
                {
                    Image = ViewComments;
                    RunObject = Page "Member Updates";
                }
                action("Banks Import")
                {
                    Image = ViewComments;
                    RunObject = Page "Bank Accounts Listing";
                }
                action("Coop ATM Charges Import")
                {
                    Image = ViewComments;
                    RunObject = Page "Coop ATM Charges Import";
                }
                action(CalwidePortal)
                {
                    Image = ViewComments;
                    RunObject = codeunit "Calwide Portal";
                }
                action(TestXML)
                {
                    Image = ViewComments;
                    RunObject = xmlport Test;
                }
                action("SACCO Loan Categorization")
                {
                    Image = ViewComments;
                    RunObject = Report "SACCO Loan Categorization";
                }
                action("Update Bosa Status")
                {
                    Image = ViewComments;
                    RunObject = Report "Update Bosa Status";
                }
            }
            group(Registry)
            {
                Caption = 'Registry';
                Image = Employee;
                action(ImportMembers)
                {
                    Image = ViewComments;
                    RunObject = xmlport "UPG_Import Members";
                }
                action(ImportMemberAccounts)
                {
                    Image = ViewComments;
                    RunObject = xmlport "Import Sacco accounts";
                }
                action(ImportMemberBalances)
                {
                    Image = ViewComments;
                    RunObject = xmlport "UPG_Member Balances";
                }
                //aziz
                action(ImportVendorBalances)
                {
                    Image = ViewComments;
                    RunObject = page UPG_Vendors;
                }
                action(ImportCustomerBalances)
                {
                    Image = ViewComments;
                    RunObject = page UPG_Customer;
                }

                action(CreateSavingsAccounts)
                {
                    Image = ViewComments;
                    //RunObject = report "Create Savings Accounts";
                }

                action(ImportResponsibilityCenter)
                {
                    Image = ViewComments;
                    RunObject = page "UPG_Resp. Center";
                }
                action(ImportSTO)
                {
                    Image = ViewComments;
                    RunObject = page UPG_STO;
                }
                action(ImportNoSeriesLine)
                {
                    Image = ViewComments;
                    RunObject = page "UPG_No Series Line";
                }
                action(ImportBudgetLines)
                {
                    Image = ViewComments;
                    RunObject = page UPG_BudgetLines;
                }
                action(ImportFixedAssets)
                {
                    Image = ViewComments;
                    RunObject = page "UPG_Fixed Assets";
                }
                action(ImportAccScheduleLine)
                {
                    Image = ViewComments;
                    RunObject = page UPG_AccScheduleLine;
                }

            }

            group(Credit)
            {
                Caption = 'Credit';
                Image = Invoice;
                action(ImportLoans)
                {
                    Image = ViewComments;
                    RunObject = xmlport "Export Loans New";
                }
                action(GenerateRepaymentSchedules)
                {
                    Image = ViewComments;
                    RunObject = report "Generate Repayment Schedule";
                }
                action(ImportLoanGuarantors)
                {
                    Image = ViewComments;
                    RunObject = xmlport UPG_LoanGuarantors;
                }
                action(ImportLoanCollateral)
                {
                    Image = ViewComments;
                    RunObject = xmlport "UPG_Loan Collateral";
                }
            }
            group(Setup)
            {
                Caption = 'Setups';
                Image = Employee;
                action(ImportLoanProductSetup)
                {
                    Image = ViewComments;
                    RunObject = xmlport "UPG_Product Setup";
                }
                action(ImportChartOfAccounts)
                {
                    Image = ViewComments;
                    RunObject = xmlport UPG_ChartOfAccounts;
                }

                /* 
                action(UpdateProductSetup)
                {
                    Image = ViewComments;

                    trigger OnAction()

                    var
                        ProductSetup: Record "Product Setup";

                    begin

                        if Confirm('Are you sure you want to UPDATE ?') then begin

                            ProductSetup.ModifyAll("Global Dimension 1 Code", 'BOSA');
                        end;
                    end;


                }
                */

                /* 
                action(ClearAllData)
                {
                    Image = ViewComments;
                    RunObject = xmlport UPG_ChartOfAccounts;

                    trigger OnAction()

                    var
                        GLEntry: Record "g/l entry";
                        Register: Record "g/l register";
                        CLedger: Record "Credit Ledger Entry";
                        DCLedger: Record "Credit Ledger Entry";
                        VLEntry: Record "Savings Ledger Entry";
                        DVLEntry: Record "Savings Ledger Entry";
                        BLEntry: Record "Bank Account Ledger Entry";
                        GL: Record "g/l account";
                        Bank: Record "Bank Account";
                        Customer: Record "Customer";
                        Vendor: Record "Vendor";

                    begin

                        if Confirm('Are you sure you want to Clear All DATA ?') then begin

                            GLEntry.DeleteAll();
                            Register.DeleteAll();
                            CLedger.DeleteAll();
                            DCLedger.DeleteAll();
                            VLEntry.DeleteAll();
                            DVLEntry.DeleteAll();
                            BLEntry.DeleteAll();
                            GL.DeleteAll();
                            Bank.DeleteAll();
                            Customer.DeleteAll();
                            Vendor.DeleteAll();

                            Message('Deleted');
                        end;
                    end;


                }
                */
            }


            group(DataMigration)
            {
                Image = Invoice;


                action(CreateMembers)
                {
                    Image = ViewComments;

                    trigger OnAction()

                    var
                        UPGMembers: Record "OLD Member";
                        Member: Record Members;
                        Employer: Record Customer;
                        dWindow: Dialog;
                        CurrentRecordNo: Integer;
                        NoOfRecords: Integer;
                        SActivities: Codeunit "Sacco Activities";
                        MNo: Code[20];
                        SalesSetup: Record "Sales & Receivables Setup";
                        NoSeriesMgt: Codeunit NoSeriesManagement;
                    begin

                        if Confirm('Are you sure you want to Migrate Data ?') then begin


                            CurrentRecordNo := 0;
                            NoOfRecords := 0;

                            UPGMembers.Reset();
                            //UPGMembers.SetRange(Created, false);
                            UPGMembers.SetFilter("No.", '<>%1', '');
                            if UPGMembers.FindFirst() then begin
                                NoOfRecords := UPGMembers.Count;
                                SActivities.ProgressInit(dWindow, CurrentRecordNo, NoOfRecords);
                                repeat
                                    CurrentRecordNo += 1;
                                    SActivities.ProgressBarProcessing(dWindow, CurrentRecordNo, NoOfRecords, '');


                                    if not Member.get(UPGMembers."No.") then begin

                                        MNo := '';
                                        Member.Init;
                                        SalesSetup.Get;
                                        //SalesSetup.TestField("Member Nos.");
                                        //NoSeriesMgt.InitSeries(SalesSetup."Member Nos.", Member."No. Series", 0D, Member."No.", Member."No. Series");
                                        //MNo := NoSeriesMgt.GetNextNo(SalesSetup."Member Nos.", PDate, true);
                                        Member."No." := UPGMembers."No.";
                                        Member.TestField("No.");
                                        Member.Type := Member.Type::Member;
                                        Member."Account Category" := Member."Account Category"::Individual;
                                        if UPGMembers."Ownership Type" = UPGMembers."Ownership Type"::"Joint Account" then
                                            Member."Account Category" := Member."Account Category"::Joint;
                                        if UPGMembers."Ownership Type" = UPGMembers."Ownership Type"::"Group/Business" then begin

                                            Member."Account Category" := Member."Account Category"::Business;
                                            if UPGMembers."Group Type" = UPGMembers."Group Type"::Microfinance then
                                                Member."Account Category" := Member."Account Category"::MicroGroup;
                                            if UPGMembers."Group Type" = UPGMembers."Group Type"::Welfare then
                                                Member."Account Category" := Member."Account Category"::Chamaa;

                                        end;
                                        Member."Post Code" := UPGMembers."Post Code";
                                        Member."Address 2" := UPGMembers."Address 2";
                                        Member.City := UPGMembers.City;
                                        Member."Phone No." := UPGMembers."Phone No.";
                                        Member."Mobile Phone No." := UPGMembers."Mobile Phone No";
                                        //Member."Employment Section" := UPGMembers.CATE;
                                        Member."First Name" := UpperCase(UPGMembers."First NAME");
                                        Member.Surname := UpperCase(UPGMembers."Last Name");
                                        Member."Middle Name" := UpperCase(UPGMembers."Second Name");
                                        Member."Employer Code" := UPGMembers."Employer Code";
                                        Member."Employer Name" := UPGMembers."Employer Name";
                                        Member.Nationality := UPGMembers.Nationality;
                                        Member."KRA PIN" := UPGMembers."Business P.I.N";
                                        Member."Global Dimension 1 Code" := UPGMembers."Global Dimension 1 Code";
                                        Member."Global Dimension 2 Code" := UPGMembers."Global Dimension 2 Code";
                                        Member."Recruited By" := UPGMembers."Recruited By";
                                        Member."Relationship Officer" := UPGMembers."Contact Person";
                                        Member."Old Member No." := UPGMembers."Old Account No";
                                        Member.Name := UPGMembers.Name;
                                        Member."Registration Date" := UPGMembers."Registration Date";
                                        //Member."Account Type" := Member."Account Type"::Members;
                                        Member."ID No." := UPGMembers."ID No.";
                                        Member."Date of Birth" := UPGMembers."Date of Birth";

                                        if UPGMembers.Gender = UPGMembers.Gender::Male then
                                            Member.Gender := Member.Gender::Male;
                                        if UPGMembers.Gender = UPGMembers.Gender::Female then
                                            Member.Gender := Member.Gender::Female;

                                        if UPGMembers."Marital Status" = UPGMembers."Marital Status"::Single then
                                            Member."Marital Status" := Member."Marital Status"::Single;
                                        if UPGMembers."Marital Status" = UPGMembers."Marital Status"::Married then
                                            Member."Marital Status" := Member."Marital Status"::Married;
                                        if UPGMembers."Marital Status" = UPGMembers."Marital Status"::Divorced then
                                            Member."Marital Status" := Member."Marital Status"::Divorced;
                                        if UPGMembers."Marital Status" = UPGMembers."Marital Status"::Widow then
                                            Member."Marital Status" := Member."Marital Status"::Widowed;
                                        if UPGMembers."Marital Status" = UPGMembers."Marital Status"::WidowER then
                                            Member."Marital Status" := Member."Marital Status"::Widowed;

                                        Member."Employer Code" := UPGMembers."Employer Code";
                                        Member."Employer Name" := UPGMembers."Employer Name";

                                        Member."Payroll/Staff No." := UPGMembers."Payroll No./Check No.";
                                        Member."Member Category" := Member."Member Category"::Member;
                                        Member."Captured By" := UPGMembers."Created By";
                                        Member."Post Code" := UPGMembers."Post Code";
                                        Member.Address := UPGMembers."Home Address";
                                        Member."Address 2" := UPGMembers."Address 2";
                                        Member.City := UPGMembers.City;
                                        //                                        Member."Country/Region Code" := UPGMembers.COU;
                                        Member."E-Mail" := UPGMembers."E-Mail";
                                        IF UPGMembers."E-Mail (Personal)" <> '' then
                                            Member."E-Mail" := UPGMembers."E-Mail (Personal)";

                                        if UPGMembers.Status = UPGMembers.Status::Active then
                                            Member."Member Status" := Member."Member Status"::Active;

                                        //if UPGMembers.Status = UPGMembers.Status:: then
                                        //  Member."Member Status" := Member."Member Status"::Closed;

                                        if UPGMembers.Status = UPGMembers.Status::Deceased then
                                            Member."Member Status" := Member."Member Status"::Deceased;

                                        if UPGMembers.Status = UPGMembers.Status::Dormant then
                                            Member."Member Status" := Member."Member Status"::Dormant;

                                        if UPGMembers.Status = UPGMembers.Status::Withdrawal then
                                            Member."Member Status" := Member."Member Status"::"Withdrawal Application";

                                        if UPGMembers.Status = UPGMembers.Status::Withdrawal then
                                            Member."Member Status" := Member."Member Status"::Withdrawn;

                                        //Member."Bank Code" := UPGMembers.BANK;
                                        //Member."Bank Name" := UPGMembers."Bank Name";
                                        //Member."Branch Code" := UPGMembers."Bank Branch Code";
                                        //Member."Branch Name" := UPGMembers."Branch Name";
                                        //Member."Bank Account No." := UPGMembers."Bank Account No.";
                                        //Member."Salutation Code" := UPGMembers."Salutation Code";
                                        //Member."Group No." := UPGMembers."Group No.";

                                        //Member."Relationship Officer" := UPGMembers."Relationship Officer";
                                        //Member."Relationship Officer Name" := UPGMembers."Relationship Officer Name";
                                        //Member."Branch Manager" := UPGMembers."Branch Manager";
                                        //Member."Branch Manager Name" := UPGMembers."Branch Manager Name";

                                        //Group

                                        /*
                                        Member."Group Account" := UPGMembers."Group Account";
                                        Member."Other Type Of Business" := UPGMembers."Other Type Of Business";
                                        Member."Business Reg. No." := UPGMembers."Business Reg. No.";
                                        Member."Incorporation No." := UPGMembers."Incorporation No.";
                                        Member."Date of Bus. Incorporation" := UPGMembers."Date of Bus. Incorporation";
                                        Member."Business/Group Location" := UPGMembers."Business/Group Location";
                                        Member."Group Type" := UPGMembers."Group Type";
                                        Member."Other Group Type" := UPGMembers."Other Group Type";
                                        Member."Date of Bus. Reg." := UPGMembers."Date of Bus. Reg.";
                                        Member."Group Category" := UPGMembers."Group Category";
                                        Member."Type of Business" := UPGMembers."Type of Business";
                                        */


                                        Member.Insert();
                                    end;

                                until UPGMembers.Next() = 0;
                                SActivities.ProgressClose(dWindow);
                            end;
                        end;
                    end;
                }


                action(CreateMemberSavingsAccounts)
                {
                    Image = ViewComments;

                    trigger OnAction()

                    var
                        UPGMembers: Record "SACCO Account";
                        Savings: Record Vendor;
                        Employer: Record Customer;
                        dWindow: Dialog;
                        CurrentRecordNo: Integer;
                        NoOfRecords: Integer;
                        SActivities: Codeunit "Sacco Activities";
                        MNo: Code[20];
                        SalesSetup: Record "Sales & Receivables Setup";
                        NoSeriesMgt: Codeunit NoSeriesManagement;
                        ProductSetup: Record "Product Setup";
                    begin

                        if Confirm('Are you sure you want to Migrate Data ?') then begin


                            CurrentRecordNo := 0;
                            NoOfRecords := 0;

                            UPGMembers.Reset();
                            UPGMembers.SetFilter("No.", '<>%1', '');
                            if UPGMembers.FindFirst() then begin
                                NoOfRecords := UPGMembers.Count;
                                SActivities.ProgressInit(dWindow, CurrentRecordNo, NoOfRecords);
                                repeat
                                    CurrentRecordNo += 1;
                                    SActivities.ProgressBarProcessing(dWindow, CurrentRecordNo, NoOfRecords, '');



                                    if ProductSetup.Get(UPGMembers."Product Type") then begin


                                        //if ProductSetup."Product ID" = '0101' then
                                        //  UPGMembers."No." := '0102-' + UPGMembers."Member No.";

                                        if Savings.Get(UPGMembers."No.") then begin
                                            if ProductSetup."Product Class" = ProductSetup."Product Class"::Credit then
                                                Savings.Delete();
                                        end
                                        else begin

                                            Savings.Init;
                                            Savings."No." := UPGMembers."No.";
                                            Savings."Member No." := UPGMembers."Member No.";
                                            Savings.Name := UPGMembers.Name;
                                            Savings."ATM No." := UPGMembers."ATM No.";
                                            Savings."Signing Instructions" := UPGMembers."Signing Instructions";
                                            Savings."Signing Instructions Narration" := UPGMembers."Signing Instructions Narration";
                                            Savings."Group No." := UPGMembers."Group Account No";
                                            Savings."Mobile Phone No." := UPGMembers."Mobile Phone No";
                                            Savings."Product Type" := UPGMembers."Product Type";
                                            Savings."Product Name" := UPGMembers."Product Name";
                                            Savings."Product Category" := ProductSetup."Product Category";
                                            Savings."Vendor Posting Group" := UPGMembers."Customer Posting Group";
                                            Savings."Monthly Contribution" := UPGMembers."Monthly Contribution";
                                            Savings."Creditor Type" := Savings."Creditor type"::FOSA;
                                            Savings."Registration Date" := UPGMembers."Registration Date";
                                            Savings."Transactional Mobile No" := UPGMembers."MPESA Mobile No";
                                            Savings."Salary Processing" := UPGMembers."Salary Processing";
                                            Savings.Insert;
                                        end;

                                    end;

                                //UPGMembers."New Member No." := UPGMembers."No.";



                                until UPGMembers.Next() = 0;
                                SActivities.ProgressClose(dWindow);
                            end;
                        end;
                    end;
                }

                action(CreateLoans)
                {
                    Image = ViewComments;

                    trigger OnAction()

                    var
                        UPGLoans: Record "Old Loans";
                        Loans: Record Loans;
                        Employer: Record Customer;
                        Member: Record Members;
                        dWindow: Dialog;
                        LNo: Code[20];
                        LoanProduct: Record "Product Setup";
                        CurrentRecordNo: Integer;
                        NoOfRecords: Integer;
                        SActivities: Codeunit "Sacco Activities";
                        SalesSetup: Record "Sales & Receivables Setup";
                        NoSeriesMgt: Codeunit NoSeriesManagement;
                    begin

                        if Confirm('Are you sure you want to Migrate Data ?') then begin


                            CurrentRecordNo := 0;
                            NoOfRecords := 0;

                            UPGLoans.Reset();
                            UPGLoans.SetRange(Posted, true);
                            UPGLoans.SetFilter("Loan  no.", '<>%1', '');
                            if UPGLoans.FindFirst() then begin
                                NoOfRecords := UPGLoans.Count;
                                SActivities.ProgressInit(dWindow, CurrentRecordNo, NoOfRecords);
                                repeat
                                    CurrentRecordNo += 1;
                                    SActivities.ProgressBarProcessing(dWindow, CurrentRecordNo, NoOfRecords, '');

                                    //LoanProduct.get(UPGLoans."Loan Product Type");
                                    if LoanProduct.get(UPGLoans."Loan Product Type") then begin

                                        Loans.Init;
                                        Loans."Loan No." := UPGLoans."Loan  No.";
                                        Loans."Application Date" := UPGLoans."Application Date";
                                        Loans."Loan Product Type" := UPGLoans."Loan Product Type";
                                        Loans."Loan Product Type Name" := LoanProduct.Description;

                                        Member.Reset();
                                        Member.SetRange("No.", UPGLoans."Member No.");
                                        if Member.FindFirst() then begin

                                            Loans."Member No." := Member."No.";
                                            Loans."Member Name" := Member.Name;
                                            Loans."Requested Amount" := UPGLoans."Requested Amount";
                                            Loans."Approved Amount" := UPGLoans."Approved Amount";
                                            //Loans.Status := Loans.Status::Approved;
                                            //Loans."Disbursement Account No" := UPGLoans."Account No";// loanAccountNum;
                                            Loans."Disbursement Date" := UPGLoans."Issued Date";
                                            if Loans."Disbursement Date" = 0D then
                                                Loans."Disbursement Date" := UPGLoans."Application Date";

                                            Loans.Installments := UPGLoans.Installments;
                                            Loans."Repayment Start Date" := UPGLoans."Repayment Start Date";
                                            Loans."Repayment Frequency" := LoanProduct."Repayment Frequency";

                                            Loans."Interest Calculation Method" := LoanProduct."Interest Calculation Method";
                                            Loans.Source := UPGLoans."Source";
                                            Loans."Global Dimension 1 Code" := LoanProduct."Global Dimension 1 Code";
                                            //Loans."Captured By" := UPGLoans.ca
                                            Loans."Annual Interest %" := LoanProduct."Interest Rate (Min.)";
                                            Loans."Repay Mode" := LoanProduct."Repay Mode";
                                            Loans."Repayment Start Date" := UPGLoans."Repayment Start Date";
                                            Loans."Schedule Start Date" := UPGLoans."Repayment Start Date";
                                            Loans.Posted := UPGLoans.Posted;
                                            Loans."Main Sector Code" := UPGLoans."Sasra Main";
                                            Loans."Sub-Sector Level 1 Code" := UPGLoans."Sasra Sub I";
                                            Loans."Sub-Sector Level 2 Code" := UPGLoans."Sasra Sub II";
                                            Loans.Insert();
                                            //UPGLoans."New Loan No." := Loans."Loan No.";
                                        end;
                                    end;


                                until UPGLoans.Next() = 0;
                                SActivities.ProgressClose(dWindow);
                            end;
                        end;
                    end;


                }

                action(CreateLoanGuarantors)
                {
                    Image = ViewComments;

                    trigger OnAction()

                    var
                        UPGLoanGuarantors: Record "Loan Guarantors";
                        LoanSecurity: Record "Loan Security";
                        Member: Record Members;
                        Savings: Record Vendor;
                        dWindow: Dialog;
                        LNo: Code[20];
                        LoanProduct: Record "Product Setup";
                        CurrentRecordNo: Integer;
                        NoOfRecords: Integer;
                        SActivities: Codeunit "Sacco Activities";
                        SalesSetup: Record "Sales & Receivables Setup";
                        Loans: Record Loans;
                        NoSeriesMgt: Codeunit NoSeriesManagement;
                    begin

                        if Confirm('Are you sure you want to Migrate Data ?') then begin


                            CurrentRecordNo := 0;
                            NoOfRecords := 0;

                            UPGLoanGuarantors.Reset();
                            UPGLoanGuarantors.SetFilter("Loan no", '<>%1', '');
                            UPGLoanGuarantors.SetFilter("SACCO Account No.", '<>%1', '');
                            if UPGLoanGuarantors.FindFirst() then begin
                                NoOfRecords := UPGLoanGuarantors.Count;
                                SActivities.ProgressInit(dWindow, CurrentRecordNo, NoOfRecords);
                                repeat
                                    CurrentRecordNo += 1;
                                    SActivities.ProgressBarProcessing(dWindow, CurrentRecordNo, NoOfRecords, '');

                                    Member.Reset();
                                    Member.SetRange("No.", UPGLoanGuarantors."Member No");
                                    if Member.FindFirst() then begin
                                        Savings.Reset();
                                        ;
                                        Savings.SetRange("No.", UPGLoanGuarantors."SACCO Account No.");
                                        if Savings.FindFirst() then begin
                                            LoanSecurity.Reset();
                                            LoanSecurity.SetRange("Loan No.", UPGLoanGuarantors."Loan No");
                                            LoanSecurity.SetRange("Account No.", Savings."No.");
                                            if not LoanSecurity.FindFirst() then begin

                                                if Loans.Get(UPGLoanGuarantors."Loan No") then begin

                                                    LoanSecurity.Init;
                                                    LoanSecurity."Loan No." := UPGLoanGuarantors."Loan No";
                                                    LoanSecurity."Guarantor Type" := LoanSecurity."Guarantor Type"::Guarantor;
                                                    LoanSecurity."Account No." := Savings."No.";
                                                    LoanSecurity.Name := Savings.Name;
                                                    LoanSecurity."Guarantor Loan Balance" := UPGLoanGuarantors."Loan Balance";
                                                    LoanSecurity."Guarantor Deposits" := UPGLoanGuarantors.Shares;
                                                    LoanSecurity.Substituted := UPGLoanGuarantors.Substituted;
                                                    LoanSecurity."Amount Guaranteed" := UPGLoanGuarantors."Amount Guaranteed";
                                                    LoanSecurity."Staff/Payroll No." := UPGLoanGuarantors."Staff/Payroll No.";
                                                    //LoanSecurity.Status := LoanSecurity.Status::Approved;
                                                    //LoanSecurity."Disbursement Account No" := UPGLoanGuarantors."Account No";// loanAccountNum;
                                                    LoanSecurity."Member No" := Savings."Member No.";
                                                    if LoanSecurity."Member No" = Loans."Member No." then
                                                        LoanSecurity."Self Guarantee" := true;
                                                    LoanSecurity.Insert();

                                                end;

                                            end;
                                        end;
                                    end;
                                until UPGLoanGuarantors.Next() = 0;
                                SActivities.ProgressClose(dWindow);
                            end;
                        end;
                    end;


                }



                action(CreateLoanSecurity)
                {
                    Image = ViewComments;

                    trigger OnAction()

                    var
                        UPGLoanCollateral: Record "UPG_Loan Collateral";
                        LoanSecurity: Record "Loan Security";
                        CollateralRegister: Record "Loan Collateral Register";
                        Member: Record Members;
                        Savings: Record Vendor;
                        dWindow: Dialog;
                        LNo: Code[20];
                        LoanProduct: Record "Product Setup";
                        CurrentRecordNo: Integer;
                        NoOfRecords: Integer;
                        SActivities: Codeunit "Sacco Activities";
                        SalesSetup: Record "Sales & Receivables Setup";
                        Loans: Record Loans;
                        NoSeriesMgt: Codeunit NoSeriesManagement;
                    begin

                        if Confirm('Are you sure you want to Migrate Data ?') then begin


                            CurrentRecordNo := 0;
                            NoOfRecords := 0;

                            UPGLoanCollateral.Reset();
                            UPGLoanCollateral.SetRange(Created, false);
                            UPGLoanCollateral.SetFilter("Loan no.", '<>%1', '');
                            if UPGLoanCollateral.FindFirst() then begin
                                NoOfRecords := UPGLoanCollateral.Count;
                                SActivities.ProgressInit(dWindow, CurrentRecordNo, NoOfRecords);
                                repeat
                                    CurrentRecordNo += 1;
                                    SActivities.ProgressBarProcessing(dWindow, CurrentRecordNo, NoOfRecords, '');

                                    if Loans.Get(UPGLoanCollateral."Loan No.") then begin

                                        if Member.get(Loans."Member No.") then begin
                                            LoanSecurity.Reset();
                                            LoanSecurity.SetRange("Loan No.", UPGLoanCollateral."Loan No.");
                                            if not LoanSecurity.FindFirst() then begin

                                                begin

                                                    SalesSetup.Get;
                                                    SalesSetup.TestField("Member Nos.");
                                                    //NoSeriesMgt.InitSeries(SalesSetup."Member Nos.", Member."No. Series", 0D, Member."No.", Member."No. Series");

                                                    CollateralRegister.Init();
                                                    CollateralRegister."No." := NoSeriesMgt.GetNextNo(SalesSetup."Loan Security Nos.", Today, true);
                                                    CollateralRegister."Account No." := Member."No.";
                                                    CollateralRegister."Account Name" := Member.Name;
                                                    if UPGLoanCollateral.Type = 'Title Deed' then
                                                        CollateralRegister."Collateral Type" := CollateralRegister."Collateral Type"::"Title Deed";
                                                    if UPGLoanCollateral.Type = 'Log Book' then
                                                        CollateralRegister."Collateral Type" := CollateralRegister."Collateral Type"::"Motor Vehicle";
                                                    CollateralRegister."Collateral Value" := UPGLoanCollateral.Value;
                                                    CollateralRegister."Collateral Limit" := CollateralRegister."Collateral Value";
                                                    CollateralRegister.Status := CollateralRegister.Status::Approved;
                                                    CollateralRegister."Inward/Outward" := CollateralRegister."Inward/Outward"::"In-Store";
                                                    CollateralRegister.Remarks := UPGLoanCollateral.Remarks;
                                                    CollateralRegister."Collateral Details" := UPGLoanCollateral."Title Deed No." + ' ' + UPGLoanCollateral."Motor Vehicle Registration No";
                                                    CollateralRegister."Charged Value" := CollateralRegister."Collateral Value";
                                                    if CollateralRegister.Insert() then begin


                                                        LoanSecurity.Init;
                                                        LoanSecurity."Loan No." := UPGLoanCollateral."Loan No.";
                                                        LoanSecurity."Guarantor Type" := LoanSecurity."Guarantor Type"::Collateral;
                                                        LoanSecurity."Account No." := Member."No.";
                                                        LoanSecurity.Name := Member.Name;
                                                        LoanSecurity."Collateral Reg. No." := CollateralRegister."No.";
                                                        LoanSecurity."Amount Guaranteed" := UPGLoanCollateral."Guarantee Value";
                                                        //LoanSecurity.Status := LoanSecurity.Status::Approved;
                                                        //LoanSecurity."Disbursement Account No" := UPGLoanCollateral."Account No";// loanAccountNum;
                                                        LoanSecurity."Member No" := Member."No.";
                                                        LoanSecurity.Insert();
                                                        UPGLoanCollateral.Created := true;
                                                        UPGLoanCollateral.Modify();

                                                    end;

                                                end;

                                            end;
                                        end;
                                    end;
                                until UPGLoanCollateral.Next() = 0;
                                SActivities.ProgressClose(dWindow);
                            end;
                        end;
                    end;


                }


                action(CreateSignatory)
                {
                    Image = ViewComments;

                    trigger OnAction()

                    var
                        SignatoryApp: Record "Account Signatories";
                        LoanSecurity: Record "Loan Security";
                        Signatory: Record "Account Signatories.";
                        Member: Record Members;
                        Savings: Record Vendor;
                        dWindow: Dialog;
                        LNo: Code[20];
                        LoanProduct: Record "Product Setup";
                        CurrentRecordNo: Integer;
                        NoOfRecords: Integer;
                        SActivities: Codeunit "Sacco Activities";
                        SalesSetup: Record "Sales & Receivables Setup";
                        Loans: Record Loans;
                        NoSeriesMgt: Codeunit NoSeriesManagement;
                    begin

                        if Confirm('Are you sure you want to Migrate Data ?') then begin


                            CurrentRecordNo := 0;
                            NoOfRecords := 0;

                            SignatoryApp.Reset();
                            SignatoryApp.SetFilter("Account No", '<>%1', '');
                            SignatoryApp.SetFilter(Names, '<>%1', '');
                            if SignatoryApp.FindFirst() then begin
                                NoOfRecords := SignatoryApp.Count;
                                SActivities.ProgressInit(dWindow, CurrentRecordNo, NoOfRecords);
                                repeat
                                    CurrentRecordNo += 1;
                                    SActivities.ProgressBarProcessing(dWindow, CurrentRecordNo, NoOfRecords, '');



                                    Signatory.Init;
                                    Signatory.Code := SignatoryApp."Account No";
                                    //Signatory."Member No." := SignatoryApp."Account No";
                                    Signatory."ID No." := SignatoryApp."ID No.";
                                    Signatory.Name := UpperCase(SignatoryApp.Names);
                                    Signatory."Date Of Birth" := SignatoryApp."Date Of Birth";
                                    Signatory."Staff/Payroll" := SignatoryApp."Staff/Payroll";
                                    //Signatory."Salesperson Code":=SignatoryApp."Salesperson Code";
                                    //Signatory."Phone No." := SignatoryApp."Phone No.";
                                    Signatory.Signatory := SignatoryApp.Signatory;
                                    Signatory."Must Sign" := SignatoryApp."Must Sign";
                                    Signatory."Must be Present" := SignatoryApp."Must be Present";
                                    SignatoryApp.CalcFields(SignatoryApp.Signature, SignatoryApp.Picture);
                                    Signatory.Picture := SignatoryApp.Picture;
                                    Signatory.Signature := SignatoryApp.Signature;
                                    Signatory."Expiry Date" := SignatoryApp."Expiry Date";
                                    //Signatory."Mobile No.":=SignatoryApp."Mobile No.";
                                    Signatory.Type := Signatory.Type::Signatory;
                                    Signatory.Insert;


                                until SignatoryApp.Next() = 0;
                                SActivities.ProgressClose(dWindow);

                            end;
                        end;
                    end;

                }


                action(CreateNOK)
                {
                    Image = ViewComments;

                    trigger OnAction()

                    var
                        NOKApp: Record "Next of Kin BOSA";
                        NOK: Record "Next of Kin.";
                        Nominee: Record Nominee;
                        Signatory: Record "Account Signatories.";
                        Member: Record Members;
                        Savings: Record Vendor;
                        dWindow: Dialog;
                        LNo: Code[20];
                        LoanProduct: Record "Product Setup";
                        CurrentRecordNo: Integer;
                        NoOfRecords: Integer;
                        SActivities: Codeunit "Sacco Activities";
                        SalesSetup: Record "Sales & Receivables Setup";
                        Loans: Record Loans;
                        NoSeriesMgt: Codeunit NoSeriesManagement;
                    begin

                        if Confirm('Are you sure you want to Migrate Data ?') then begin


                            CurrentRecordNo := 0;
                            NoOfRecords := 0;

                            NOKApp.Reset();
                            NOKApp.SetFilter("Account No", '<>%1', '');
                            NOKApp.SetFilter(Name, '<>%1', '');
                            if NOKApp.FindFirst() then begin
                                NoOfRecords := NOKApp.Count;
                                SActivities.ProgressInit(dWindow, CurrentRecordNo, NoOfRecords);
                                repeat
                                    CurrentRecordNo += 1;
                                    SActivities.ProgressBarProcessing(dWindow, CurrentRecordNo, NoOfRecords, '');

                                    if NOKApp.Type = NOKApp.Type::"Benevolent Beneficiary" then begin

                                        Nominee.Reset;
                                        Nominee.SetRange(Nominee."No.", NOKApp."Account No");
                                        Nominee.SetRange(Nominee.Name, NOKApp.Name);
                                        Nominee.SetRange(Nominee."ID No.", NOKApp."ID No.");
                                        if not Nominee.Find('-') then begin

                                            Nominee.Init;
                                            Nominee."No." := NOKApp."Account No";
                                            Nominee."ID No." := NOKApp."ID No.";
                                            Nominee.Name := UpperCase(NOKApp.Name);
                                            Nominee.Relationship := NOKApp.Relationship;
                                            Nominee.Beneficiary := NOKApp.Beneficiary;
                                            Nominee."Date of Birth" := NOKApp."Date of Birth";
                                            Nominee."Mobile Phone No." := NOKApp.Telephone;
                                            Nominee.Email := NOKApp.Email;
                                            Nominee."%Allocation" := NOKApp."%Allocation";
                                            //Nominee.Spouse := NOKApp.Spouse;
                                            Nominee.Insert;

                                        end;
                                    end
                                    else begin

                                        NOK.Reset;
                                        NOK.SetRange(NOK."No.", NOKApp."Account No");
                                        NOK.SetRange(NOK.Name, NOKApp.Name);
                                        NOK.SetRange(NOK."ID No.", NOKApp."ID No.");
                                        if not NOK.Find('-') then begin

                                            NOK.Init;
                                            NOK."No." := NOKApp."Account No";
                                            NOK."ID No." := NOKApp."ID No.";
                                            NOK.Name := UpperCase(NOKApp.Name);
                                            NOK.Relationship := NOKApp.Relationship;
                                            NOK.Beneficiary := NOKApp.Beneficiary;
                                            NOK."Date of Birth" := NOKApp."Date of Birth";
                                            NOK."Mobile Phone No." := NOKApp.Telephone;
                                            NOK.Email := NOKApp.Email;
                                            NOK."%Allocation" := NOKApp."%Allocation";
                                            //NOK.Spouse := NOKApp.Spouse;
                                            NOK.Insert;

                                        end;
                                    end;

                                until NOKApp.Next() = 0;
                                SActivities.ProgressClose(dWindow);
                            end;
                        end;
                    end;

                }

                action(CreateCustomersVendors)
                {
                    Image = ViewComments;

                    trigger OnAction()

                    var
                        UPGCustomers: Record UPG_Customers;
                        UPGVendors: Record UPG_Vendors;
                        Customer: Record Customer;
                        Vendor: Record Vendor;
                        dWindow: Dialog;
                        CurrentRecordNo: Integer;
                        NoOfRecords: Integer;
                        SActivities: Codeunit "Sacco Activities";
                        MNo: Code[20];
                        SalesSetup: Record "Sales & Receivables Setup";
                        NoSeriesMgt: Codeunit NoSeriesManagement;
                    begin

                        if Confirm('Are you sure you want to Migrate Data ?') then begin


                            CurrentRecordNo := 0;
                            NoOfRecords := 0;

                            UPGCustomers.Reset();
                            //UPGMembers.SetRange(Created, false);
                            UPGCustomers.SetFilter("No.", '<>%1', '');
                            if UPGCustomers.FindFirst() then begin
                                NoOfRecords := UPGCustomers.Count;
                                SActivities.ProgressInit(dWindow, CurrentRecordNo, NoOfRecords);
                                repeat
                                    CurrentRecordNo += 1;
                                    SActivities.ProgressBarProcessing(dWindow, CurrentRecordNo, NoOfRecords, '');


                                    If not Customer.get(UPGCustomers."No.") then begin
                                        Customer.Init();
                                        Customer."No." := UPGCustomers."No.";
                                        Customer."Customer Posting Group" := UPGCustomers."Posting group";
                                        Customer."Phone No." := UPGCustomers.Phone;
                                        Customer.Contact := UPGCustomers.Contact;
                                        Customer.Name := UPGCustomers.Name;
                                        //Customer.Type := Customer.Type::" ";
                                        Customer.Insert();

                                    end;

                                until UPGCustomers.Next() = 0;
                                SActivities.ProgressClose(dWindow);
                            end;



                            CurrentRecordNo := 0;
                            NoOfRecords := 0;

                            UPGVendors.Reset();
                            UPGVendors.SetFilter("No,", '<>%1', '');
                            if UPGVendors.FindFirst() then begin
                                NoOfRecords := UPGVendors.Count;
                                SActivities.ProgressInit(dWindow, CurrentRecordNo, NoOfRecords);
                                repeat
                                    CurrentRecordNo += 1;
                                    SActivities.ProgressBarProcessing(dWindow, CurrentRecordNo, NoOfRecords, '');


                                    If not Vendor.get(UPGVendors."No,") then begin
                                        Vendor.Init();
                                        Vendor."No." := UPGVendors."No,";
                                        Vendor."Vendor Posting Group" := UPGVendors."Posting group";
                                        Vendor."Phone No." := UPGVendors.Phone;
                                        Vendor.Contact := UPGVendors.Contact;
                                        Vendor.Name := UPGVendors.Name;
                                        Vendor."Creditor Type" := Vendor."Creditor Type"::Supplier;
                                        Vendor.Insert();

                                    end;

                                until UPGVendors.Next() = 0;
                                SActivities.ProgressClose(dWindow);
                            end;

                        end;
                    end;
                }

                action(CreateSTO)
                {
                    Image = ViewComments;

                    trigger OnAction()

                    var
                        UPGsto: Record UPG_STO;
                        STOHeader: Record "Standing Order Header";
                        STOLines: Record "Standing Order Lines";
                        dWindow: Dialog;
                        Loans: Record Loans;
                        CurrentRecordNo: Integer;
                        NoOfRecords: Integer;
                        SActivities: Codeunit "Sacco Activities";
                        MNo: Code[20];
                        SalesSetup: Record "Sales & Receivables Setup";
                        NoSeriesMgt: Codeunit NoSeriesManagement;
                        ProductSetup: Record "Product Setup";
                        Vendor: Record Vendor;

                    begin

                        if Confirm('Are you sure you want to Migrate Data ?') then begin


                            CurrentRecordNo := 0;
                            NoOfRecords := 0;

                            UPGsto.Reset();
                            //UPGsto.SetRange(Created, false);
                            UPGsto.SetFilter("No.", '<>%1', '');
                            UPGsto.SetFilter("Effective/Start Date", '<>%1', 0D);
                            if UPGsto.FindFirst() then begin
                                NoOfRecords := UPGsto.Count;
                                SActivities.ProgressInit(dWindow, CurrentRecordNo, NoOfRecords);
                                STOHeader.DeleteAll();
                                STOLines.DeleteAll();
                                repeat
                                    CurrentRecordNo += 1;
                                    SActivities.ProgressBarProcessing(dWindow, CurrentRecordNo, NoOfRecords, '');


                                    If (not STOHeader.get(UPGsto."No.")) and (Vendor.get(UPGsto."Source Account No.")) then begin

                                        ProductSetup.Get(Vendor."Product Type");
                                        if Vendor."Product Category" <> ProductSetup."Product Category" then begin
                                            Vendor."Product Category" := ProductSetup."Product Category";
                                            Vendor.Modify();
                                        end;

                                        if (Vendor."Product Category" = Vendor."Product Category"::"Ordinary Savings") or (Vendor."Product Category" = Vendor."Product Category"::Business) then begin

                                            STOHeader.Code := UPGsto."No.";
                                            STOHeader."Source Account Type" := STOHeader."Source Account Type"::Savings;
                                            STOHeader.validate("Source Account No.", UPGsto."Source Account No.");
                                            STOHeader.Description := UPGsto.Description;
                                            STOHeader.Amount := UPGsto.Amount;
                                            STOHeader."Allow Partial Deduction" := true;
                                            STOHeader."Income Type" := STOHeader."Income Type"::Salary;
                                            if UPGsto."None Salary" then
                                                STOHeader."Income Type" := STOHeader."Income Type"::Business;
                                            STOHeader."Created By" := '';
                                            if UPGsto.Status = 'Open' then
                                                STOHeader.Status := STOHeader.Status::Open;
                                            if UPGsto.Status = 'Pending' then
                                                STOHeader.Status := STOHeader.Status::Pending;
                                            if UPGsto.Status = 'Approved' then
                                                STOHeader.Status := STOHeader.Status::Approved;
                                            if UPGsto.Status = 'Rejected' then
                                                STOHeader.Status := STOHeader.Status::Rejected;
                                            if UPGsto.Status = 'Stopped' then
                                                STOHeader.Status := STOHeader.Status::Stopped;

                                            if UPGsto.Duration = '' then
                                                UPGsto.Duration := '999M';


                                            if StrLen(UPGsto.Duration) < 2 then
                                                UPGsto.Duration := '999M';

                                            if UPGsto.Frequency = '' then
                                                UPGsto.Frequency := '1M';


                                            if StrLen(UPGsto.Frequency) < 2 then
                                                UPGsto.Frequency := '1M';

                                            STOHeader."Effective/Start Date" := UPGsto."Effective/Start Date";
                                            Evaluate(STOHeader."Frequency (Months)", UPGsto.Frequency);
                                            Evaluate(STOHeader."Duration (Months)", UPGsto.Duration);
                                            STOHeader.Validate("Duration (Months)");
                                            STOHeader."End Date" := UPGsto."End Date";

                                            STOLines.Init();
                                            STOLines."Document No." := UPGsto."No.";
                                            if UPGsto."Standing Order Type" = 'External' then begin

                                                STOLines."Destination Account Type" := STOLines."Destination Account Type"::External;
                                                STOLines."Destination Account No." := UPGsto."Destination Account No.";
                                                STOLines."Bank Account No." := UPGsto."Destination Account";
                                                STOLines."Bank Code" := UPGsto."Bank Code";
                                                STOLines."Bank Name" := UPGsto."Bank Name";
                                                STOLines.Amount := STOHeader.Amount;
                                                STOLines."Loan No." := '';
                                                STOHeader.insert;
                                                STOLines.Insert();

                                            end


                                            else begin

                                                if ProductSetup.Get(CopyStr(UPGsto."Destination Account No.", 1, 4)) then begin
                                                    if ProductSetup."Product Class" = ProductSetup."Product Class"::Savings then begin
                                                        if Vendor.get(UPGsto."Destination Account No.") then begin

                                                            STOLines."Destination Account Type" := STOLines."Destination Account Type"::Internal;
                                                            STOLines."Destination Account No." := UPGsto."Destination Account No.";
                                                            STOLines.Validate("Destination Account No.");
                                                            STOLines.Amount := STOHeader.Amount;
                                                            STOLines."Loan No." := '';
                                                            STOHeader.insert;
                                                            STOLines.Insert();
                                                        end;

                                                    end;
                                                end


                                                else begin

                                                    if ProductSetup.Get(CopyStr(UPGsto."Destination Account No.", 1, 3)) then begin
                                                        if ProductSetup."Product Class" = ProductSetup."Product Class"::Savings then begin
                                                            if Vendor.get(UPGsto."Destination Account No.") then begin

                                                                STOLines."Destination Account Type" := STOLines."Destination Account Type"::Internal;
                                                                STOLines."Destination Account No." := UPGsto."Destination Account No.";
                                                                STOLines.Validate("Destination Account No.");
                                                                STOLines.Amount := STOHeader.Amount;

                                                                STOLines."Loan No." := '';
                                                                STOHeader.insert;
                                                                STOLines.Insert();
                                                            end;

                                                        end;


                                                        if ProductSetup."Product Class" = ProductSetup."Product Class"::Credit then begin

                                                            Loans.Reset();
                                                            Loans.SetRange("Member No.", Vendor."Member No.");
                                                            Loans.SetRange("Loan Product Type", ProductSetup."Product ID");
                                                            Loans.setfilter("Outstanding Principal", '>0');
                                                            if Loans.FindFirst() then begin
                                                                //Error('TEST');
                                                                STOLines."Destination Account Type" := STOLines."Destination Account Type"::Credit;

                                                                STOLines."Destination Account No." := STOHeader."Member No.";
                                                                STOLines.Validate("Destination Account No.");
                                                                STOLines."Loan No." := Loans."Loan No.";
                                                                STOLines.Amount := STOHeader.Amount;

                                                                STOHeader.insert;
                                                                STOLines.Insert();

                                                            end;
                                                        end;
                                                    end;

                                                end;
                                            end;
                                        end;
                                    end;


                                until UPGsto.Next() = 0;
                                SActivities.ProgressClose(dWindow);
                            end;


                        end;
                    end;
                }

            }







            group(DataPosting)
            {
                Image = Invoice;


                action(PostSavings)
                {
                    Image = ViewComments;

                    trigger OnAction()

                    var
                        UPGMembers: Record "UPG_Member Balances";
                        AccNo: Code[20];
                        Member: Record Members;
                        Employer: Record Customer;
                        Savings: Record Vendor;
                        dWindow: Dialog;
                        CurrentRecordNo: Integer;
                        NoOfRecords: Integer;
                        SActivities: Codeunit "Sacco Activities";
                        MNo: Code[20];
                        SalesSetup: Record "Sales & Receivables Setup";
                        UserSetup: Record "User Setup";
                        NoSeriesMgt: Codeunit NoSeriesManagement;
                        PGroup: Record "Vendor Posting Group";
                        AcctType: Enum "Gen. Journal Account Type";
                        TransType: Enum "Transaction Type Enum";
                        ProductSetup: Record "Product Setup";
                        pSetup: Record "Product Setup";
                        pAmt: Decimal;
                        PDate: Date;


                    begin

                        if Confirm('Are you sure you want to Post Data ?') then begin


                            CurrentRecordNo := 0;
                            NoOfRecords := 0;
                            UserSetup.Get(UserId);
                            PDate := DMY2Date(30, 11, 2022);
                            SActivities.JournalInit(UserSetup."CashRec Journal Template", UserSetup."CashRec Journal Batch");


                            pSetup.Reset();
                            pSetup.SetRange("Product ID", '0101');
                            pSetup.SetRange("Product Class", pSetup."Product Class"::Savings);
                            IF pSetup.FindFirst() THEN begin
                                repeat

                                    Savings.Reset();
                                    Savings.SetRange("Product Type", pSetup."Product ID");
                                    if Savings.FindFirst() THEN begin
                                        NoOfRecords := Savings.Count;
                                        SActivities.ProgressInit(dWindow, CurrentRecordNo, NoOfRecords);
                                        pAmt := 0;
                                        CurrentRecordNo := 0;
                                        repeat
                                            CurrentRecordNo += 1;
                                            SActivities.ProgressBarProcessing(dWindow, CurrentRecordNo, NoOfRecords, '');
                                            AccNo := Savings."No.";
                                            Savings.CalcFields("Balance (LCY)");


                                            if Savings."Balance (LCY)" = 0 then
                                                if UPGMembers.Get(AccNo) then begin


                                                    pAmt += UPGMembers."FOSA Shares";


                                                    SActivities.JournalInsert(UserSetup."CashRec Journal Template", UserSetup."CashRec Journal Batch", 'OPENING BAL', PDate, Accttype::Savings, Savings."No.", CopyStr('Opening Balance:' + Savings."Product Name", 1, 50), AcctType::"G/L Account",
                                                        '', UPGMembers."FOSA Shares" * -1, 'ExtDoc', '', TransType::" ", Savings."Global Dimension 1 Code", Savings."Global Dimension 2 Code", TRUE);


                                                end;
                                        until Savings.Next() = 0;

                                        if pAmt <> 0 then
                                            SActivities.JournalInsert(UserSetup."CashRec Journal Template", UserSetup."CashRec Journal Batch", 'OPENING BAL', PDate, Accttype::"G/L Account", '22124', CopyStr('Opening Balance:' + Savings."Product Name", 1, 50), AcctType::"G/L Account",
                                                '', pAmt, 'ExtDoc', '', TransType::" ", Savings."Global Dimension 1 Code", Savings."Global Dimension 2 Code", TRUE);

                                        SActivities.ProgressClose(dWindow);

                                    end;
                                until pSetup.Next() = 0;
                            end;


                        end;
                    end;
                }



                action(PostLoans)
                {
                    Image = ViewComments;

                    trigger OnAction()

                    var
                        UPGLoans: Record SaccoLoans;
                        PSetup: Record "Product Setup";
                        Member: Record Members;
                        Loans: Record Loans;
                        dWindow: Dialog;
                        CurrentRecordNo: Integer;
                        NoOfRecords: Integer;
                        SActivities: Codeunit "Sacco Activities";
                        MNo: Code[20];
                        SalesSetup: Record "Sales & Receivables Setup";
                        UserSetup: Record "User Setup";
                        NoSeriesMgt: Codeunit NoSeriesManagement;
                        AcctType: Enum "Gen. Journal Account Type";
                        TransType: Enum "Transaction Type Enum";
                        pAmt: Decimal;
                        iAmt: Decimal;
                        pdate: Date;

                    begin
                        pdate := DMY2Date(30, 11, 2022);
                        if Confirm('Are you sure you want to Post Data ?') then begin


                            CurrentRecordNo := 0;
                            NoOfRecords := 0;
                            UserSetup.Get(UserId);
                            SActivities.JournalInit(UserSetup."General Journal Template", UserSetup."General Journal Batch");



                            pSetup.Reset();
                            pSetup.SetRange("Product Class", pSetup."Product Class"::Credit);
                            IF pSetup.FindFirst() THEN begin
                                repeat
                                    Loans.Reset();
                                    Loans.SetRange("Loan Product Type", pSetup."Product ID");
                                    if Loans.FindFirst() THEN begin
                                        NoOfRecords := Loans.Count;
                                        SActivities.ProgressInit(dWindow, CurrentRecordNo, NoOfRecords);
                                        pAmt := 0;
                                        iAmt := 0;
                                        CurrentRecordNo := 0;
                                        repeat
                                            CurrentRecordNo += 1;
                                            SActivities.ProgressBarProcessing(dWindow, CurrentRecordNo, NoOfRecords, '');

                                            UPGLoans.Get(Loans."Loan No.");
                                            pAmt += UPGLoans."Outstanding Balance";
                                            iAmt += UPGLoans."Oustanding Interest";

                                            SActivities.JournalInsert(UserSetup."General Journal Template", UserSetup."General Journal Batch", 'OPENING BAL', PDate, Accttype::Credit, Loans."Member No.", CopyStr('Opening Balance:' + Loans."Loan Product Type Name", 1, 50), AcctType::"G/L Account",
                                                '', UPGLoans."Outstanding Balance", 'ExtDoc', loans."Loan No.", TransType::"Loan Disbursement", Loans."Global Dimension 1 Code", Loans."Booking Branch", TRUE);


                                            SActivities.JournalInsert(UserSetup."General Journal Template", UserSetup."General Journal Batch", 'OPENING BAL', PDate, Accttype::Credit, Loans."Member No.", CopyStr('Opening Balance:' + Loans."Loan Product Type Name", 1, 50), AcctType::"G/L Account",
                                                '', UPGLoans."Oustanding Interest", 'ExtDoc', loans."Loan No.", TransType::"Interest Due", Loans."Global Dimension 1 Code", Loans."Booking Branch", TRUE);



                                        until Loans.Next() = 0;

                                        if pAmt <> 0 then
                                            SActivities.JournalInsert(UserSetup."General Journal Template", UserSetup."General Journal Batch", 'OPENING BAL', PDate, Accttype::"G/L Account", '22124', CopyStr('Principal Opening Balance:' + Loans."Loan Product Type Name", 1, 50), AcctType::"G/L Account",
                                                '', pAmt * -1, 'ExtDoc', '', TransType::" ", Loans."Global Dimension 1 Code", Loans."Booking Branch", TRUE);
                                        if iAmt <> 0 then
                                            SActivities.JournalInsert(UserSetup."General Journal Template", UserSetup."General Journal Batch", 'OPENING BAL', PDate, Accttype::"G/L Account", '22124', CopyStr('Interest Opening Balance:' + Loans."Loan Product Type Name", 1, 50), AcctType::"G/L Account",
                                                '', iAmt * -1, 'ExtDoc', '', TransType::" ", Loans."Global Dimension 1 Code", Loans."Booking Branch", TRUE);

                                        SActivities.ProgressClose(dWindow);

                                    end;
                                until pSetup.Next() = 0;
                            end;
                        end;
                    end;
                }





            }


        }
    }


    trigger OnInit()
    begin
        RestrictAccess
    end;


    procedure RestrictAccess()
    var
        SaccoPermissions: Record "User Setup";
    begin
        SaccoPermissions.Reset;
        SaccoPermissions.SetRange("User ID", UserId);
        SaccoPermissions.SetRange("General Setups", true);
        if not SaccoPermissions.FindFirst then
            Error('You do not have the following permission: "General Setups"');
    end;


}
