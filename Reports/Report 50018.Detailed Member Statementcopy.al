
Report 50018 "Detailed Member Statement"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Detailed Member Statement.rdlc';

    dataset
    {
        dataitem(Members; Members)
        {
            RequestFilterFields = "No.", "Date Filter";
            column(ReportForNavId_1; 1)
            {
            }
            column(UserId; UserId)
            {
            }
            column(CompanyInformation_Name; CompanyInformation.Name)
            {
            }
            column(CompanyInformation_Picture; CompanyInformation.Picture)
            {
            }
            column(CompanyAddress; CompanyAddress)
            {
            }
            column(CompanyTelephone; CompanyTelephone)
            {
            }
            column(CommunicationOnline; CommunicationOnline)
            {
            }
            column(MobilePhoneNo_Members; Members."Mobile Phone No.")
            {
            }
            column(PayrollStaffNo_Members; Members."Payroll/Staff No.")
            {
            }
            column(Member_Class; "Member Class")
            { }
            column(IDNo_Members; Members."ID No.")
            {
            }
            column(No_Members; Members."No.")
            {
            }
            column(MSection; MSection)
            {
            }
            column(Name_Members; Members.Name)
            {
            }
            column(Employer_Name; "Employer Name")
            {
            }

            dataitem("Product Setup"; "Product Setup")
            {
                DataItemTableView = where("Product Class" = const(Savings), "Dont Show on Statement" = const(false));
                column(ReportForNavId_4; 4)
                {
                }
                column(ProductID_ProductFactory; "Product ID")
                {
                }
                column(ProductDescription_ProductFactory; Description)
                {
                }
                dataitem(Vendor; "Savings Accounts")
                {
                    DataItemLink = "Product Type" = field("Product ID");
                    column(ReportForNavId_7; 7)
                    {
                    }
                    column(No_SavingsAccounts; "No.")
                    {
                    }
                    column(JuniorAccName; JuniorAccName)
                    { }
                    dataitem("Savings Ledger Entry"; "Savings Ledger Entry")
                    {
                        DataItemLink = "Account No." = field("No.");
                        DataItemTableView = sorting("Posting Date") where(Reversed = const(false));
                        column(ReportForNavId_9; 9)
                        {
                        }
                        column(ProductID; "Product Setup"."Product ID")
                        {
                        }
                        column(CustomerNo_SavingsLedgerEntry; "Savings Ledger Entry"."Account No.")
                        {
                        }
                        column(ProductDescription; "Product Setup".Description)
                        {
                        }
                        column(PostingDate_SavingsLedgerEntry; "Savings Ledger Entry"."Posting Date")
                        {
                        }
                        column(DocumentNo_SavingsLedgerEntry; "Savings Ledger Entry"."Document No.")
                        {
                        }
                        column(Description_SavingsLedgerEntry; "Savings Ledger Entry".Description)
                        {
                        }
                        column(AmountLCY_SavingsLedgerEntry; "Savings Ledger Entry"."Amount (LCY)")
                        {
                        }
                        column(DebitAmountLCY_SavingsLedgerEntry; "Savings Ledger Entry"."Debit Amount (LCY)")
                        {
                        }
                        column(CreditAmountLCY_SavingsLedgerEntry; "Savings Ledger Entry"."Credit Amount (LCY)")
                        {
                        }
                        column(RunBal; RunBal)
                        {
                        }
                        column(BalanceBF; BalanceBF)
                        {
                        }


                        trigger OnAfterGetRecord()
                        begin

                            RunBal += ("Savings Ledger Entry"."Amount (LCY)" * -1);

                        end;

                        trigger OnPreDataItem()
                        begin
                            RunBal := BalanceBF;

                            if DateFilter <> '' then
                                "Savings Ledger Entry".SetFilter("Posting Date", DateFilter);
                        end;
                    }

                    trigger OnAfterGetRecord()
                    begin
                        BalanceBF := 0;
                        if DateFilterBF <> '' then begin
                            SavAcc.Reset;
                            SavAcc.SetRange("No.", "No.");
                            SavAcc.SetFilter("Date Filter", DateFilterBF);
                            if SavAcc.FindFirst then begin
                                SavAcc.CalcFields("Balance (LCY)");
                                BalanceBF := SavAcc."Balance (LCY)";
                            end;
                        end;
                    end;

                    trigger OnPreDataItem()
                    begin

                        SetRange("Member No.", Members."No.");
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    if LoansStatement then
                        CurrReport.Skip;

                    if ProductSpecific <> '' then
                        if "Product Setup"."Product ID" <> ProductSpecific then
                            CurrReport.Skip;
                end;
            }
            dataitem(LoanProduct; "Product Setup")
            {
                DataItemTableView = where("Product Class" = const(Credit));
                column(ReportForNavId_41; 41)
                {
                }
                column(ProductID_LoanProduct; LoanProduct."Product ID")
                {
                }
                column(ProductDescription_LoanProduct; LoanProduct.Description)
                {
                }
                dataitem(Loans; Loans)
                {
                    DataItemLink = "Loan Product Type" = field("Product ID");
                    column(Total_Arrears; "Total Arrears")
                    {
                    }
                    column(Repayment; Repayment)
                    {
                    }
                    column(ReportForNavId_38; 38)
                    {
                    }
                    column(LoanProductType_Loans; Loans."Loan Product Type")
                    {
                    }
                    column(Installments; Installments)
                    { }
                    column(ApprovedAmount_Loans; Loans."Approved Amount")
                    {
                    }
                    column(DisbursementDate_Loans; Loans."Disbursement Date")
                    {
                    }
                    column(LoanProductTypeName_Loans; Loans."Loan Product Type Name")
                    {
                    }
                    column(LoanNo_Loans; Loans."Loan No.")
                    {
                    }
                    dataitem("Credit Ledger Entry"; "Credit Ledger Entry")
                    {
                        DataItemLink = "Loan No." = field("Loan No.");
                        DataItemTableView = sorting("Posting Date") where(Reversed = const(false), "Transaction Type" = filter("Loan Disbursement" | "Principal Repayment" | "Interest Due" | "Interest Paid" | "Penalty Due" | "Penalty Paid" | "Insurance Due" | "Insurance Paid"), "User ID" = filter(<> ''), Amount = filter(<> 0), "Amount (LCY)" = filter(<> 0));
                        column(ReportForNavId_36; 36)
                        {
                        }
                        column(CustomerNo_CreditLedgerEntry; "Credit Ledger Entry"."Account No.")
                        {
                        }
                        column(PostingDate_CreditLedgerEntry; "Credit Ledger Entry"."Posting Date")
                        {
                        }
                        column(DocumentNo_CreditLedgerEntry; "Credit Ledger Entry"."Document No.")
                        {
                        }
                        column(Description_CreditLedgerEntry; "Credit Ledger Entry".Description)
                        {
                        }
                        column(DebitAmountLCY_CreditLedgerEntry; "Credit Ledger Entry"."Debit Amount (LCY)")
                        {
                        }
                        column(CreditAmountLCY_CreditLedgerEntry; "Credit Ledger Entry"."Credit Amount (LCY)")
                        {
                        }
                        column(AmountLCY_CreditLedgerEntry; "Credit Ledger Entry"."Amount (LCY)")
                        {
                        }
                        column(LoanNo_CreditLedgerEntry; "Credit Ledger Entry"."Loan No.")
                        {
                        }
                        column(TransactionType_CreditLedgerEntry; "Credit Ledger Entry"."Transaction Type")
                        {
                        }
                        column(LoansRunBal; RunBal)
                        {
                        }
                        column(RunBalIns; RunBalIns)
                        {
                        }
                        column(LoansBalanceBF; BalanceBF)
                        {
                        }
                        column(PrPaid; PrPaid)
                        {
                        }
                        column(IntPaid; IntPaid)
                        {
                        }
                        column(PrDue; PrDue)
                        {
                        }
                        column(IntDue; IntDue)
                        {
                        }
                        column(InsDue; InsDue)
                        {
                        }
                        column(InsPaid; InsPaid)
                        {
                        }

                        trigger OnAfterGetRecord()
                        begin
                            RunBal += ("Credit Ledger Entry"."Amount (LCY)");

                            IntPaid := 0;
                            PrPaid := 0;
                            IntDue := 0;
                            Prdue := 0;
                            InsDue := 0;
                            InsPaid := 0;

                            if "Credit Ledger Entry"."Transaction Type" = "Credit Ledger Entry"."Transaction Type"::"Interest Paid" then
                                IntPaid := ("Credit Ledger Entry"."Amount (LCY)" * -1);

                            if "Credit Ledger Entry"."Transaction Type" = "Credit Ledger Entry"."Transaction Type"::"Insurance Paid" then begin
                                InsPaid := ("Credit Ledger Entry"."Amount (LCY)" * -1);
                                RunBalIns += "Credit Ledger Entry"."Amount (LCY)";
                            end;

                            if "Credit Ledger Entry"."Transaction Type" = "Credit Ledger Entry"."Transaction Type"::"Principal Repayment" then
                                PrPaid := ("Credit Ledger Entry"."Amount (LCY)" * -1);

                            if "Credit Ledger Entry"."Transaction Type" = "Credit Ledger Entry"."Transaction Type"::"Interest Due" then
                                IntDue := ("Credit Ledger Entry"."Amount (LCY)");

                            if "Credit Ledger Entry"."Transaction Type" = "Credit Ledger Entry"."Transaction Type"::"Insurance Due" then begin
                                InsDue := ("Credit Ledger Entry"."Amount (LCY)");
                                RunBalIns += "Credit Ledger Entry"."Amount (LCY)";
                            end;

                            if "Credit Ledger Entry"."Transaction Type" = "Credit Ledger Entry"."Transaction Type"::"Loan Disbursement" then
                                Prdue := ("Credit Ledger Entry"."Amount (LCY)");
                        end;

                        trigger OnPreDataItem()
                        begin
                            RunBal := BalanceBF;

                            if DateFilter <> '' then
                                "Credit Ledger Entry".SetFilter("Posting Date", DateFilter);
                        end;
                    }

                    trigger OnAfterGetRecord()
                    begin
                        BalanceBF := 0;
                        RunBalIns := 0;

                        if DateFilterBF <> '' then begin
                            LRec.Reset;
                            LRec.SetRange("Loan No.", Loans."Loan No.");
                            LRec.SetFilter("Date Filter", DateFilterBF);
                            if LRec.FindFirst then begin
                                LRec.CalcFields("Total Outstanding Balance", "Outstanding Insurance");
                                BalanceBF := LRec."Total Outstanding Balance";
                                RunBalIns := LRec."Outstanding Insurance";
                            end;
                        end;
                    end;

                    trigger OnPreDataItem()
                    begin

                        Loans.SetRange("Member No.", Members."No.");
                        if not ShowClearedLoans then
                            Loans.SetFilter("Total Outstanding Balance", '>0');
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    if SavingsStatement then
                        CurrReport.Skip;

                    if ProductSpecific <> '' then
                        if LoanProduct."Product ID" <> ProductSpecific then
                            CurrReport.Skip;
                end;
            }

            trigger OnAfterGetRecord()
            begin
                if Members.GetFilter("Date Filter") <> '' then begin
                    DateFilter := Members.GetFilter("Date Filter");
                    if CopyStr(DateFilter, 1, 2) <> '..' then begin
                        DateFilterBF := '..' + Format(CalcDate('-1D', Members.GetRangeMin("Date Filter")));
                    end;
                end;
            end;

            trigger OnPreDataItem()
            begin
                if CompanyInformation.Get then
                    CompanyInformation.CalcFields(CompanyInformation.Picture);
                CompanyAddress := CompanyInformation.Address + ' -Post Code: ' + CompanyInformation."Post Code" + ' -City:' + CompanyInformation.City + ' Region: ' + CompanyInformation."Country/Region Code";
                CompanyTelephone := 'Tel: ' + CompanyInformation."Phone No." + ' -Office Tel: ' + CompanyInformation."Phone No. 2";
                CommunicationOnline := 'E-mail: ' + CompanyInformation."E-Mail" + '- Website: ' + CompanyInformation."Home Page";
            end;
        }
    }

    requestpage
    {

        layout
        {
            area(content)
            {
                group("Product Filters")
                {
                    field(ShowClearedLoans; ShowClearedLoans)
                    {
                    }
                    field("Loans Statement"; LoansStatement)
                    {
                        ApplicationArea = Basic;

                        trigger OnValidate()
                        begin
                            if LoansStatement then begin
                                SavingsStatement := false;
                                ProductSpecific := '';
                                Sbool := false;
                            end;
                        end;
                    }
                    field("Savings Statement"; SavingsStatement)
                    {
                        ApplicationArea = Basic;

                        trigger OnValidate()
                        begin
                            if SavingsStatement then begin
                                LoansStatement := false;
                                ProductSpecific := '';
                                LBool := false;
                            end;
                        end;
                    }
                    field("Product Specific"; ProductSpecific)
                    {
                        ApplicationArea = Basic;
                        TableRelation = "Product Setup" where("Dont Show on Statement" = const(false));

                        trigger OnValidate()
                        begin
                            if ProductSpecific <> '' then begin
                                SavingsStatement := false;
                                LoansStatement := false;
                                LBool := false;
                                Sbool := false;
                            end;
                        end;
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
        MSection: Text;
        ShowClearedLoans: Boolean;
        RunBal: Decimal;
        RunBalIns: Decimal;
        BalanceBF: Decimal;
        DateFilter: Text;
        SavAcc: Record "Savings Accounts";
        DateFilterBF: Text;
        LRec: Record Loans;
        CompanyInformation: Record "Company Information";
        CompanyAddress: Text;
        CompanyTelephone: Text;
        CommunicationOnline: Text;
        LoansStatement: Boolean;
        SavingsStatement: Boolean;
        ProductSpecific: Code[20];
        LBool: Boolean;
        Sbool: Boolean;
        PBool: Boolean;
        PrPaid: Decimal;
        IntPaid: Decimal;
        PrDue: Decimal;
        IntDue: Decimal;
        InsDue: Decimal;
        InsPaid: Decimal;
        JuniorAccName: Text;


}

