table 50253 "Member Salary Appraisal"
{
    Caption = 'Member Salary Appraisal';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Appraisal No."; Code[20])
        {
            Caption = 'Appraisal No.';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(2; "Date"; Date)
        {
            Caption = 'Date';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(3; "Last Modified By"; Code[20])
        {
            Caption = 'Last Modified By';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(4; "Basic Pay"; Decimal)
        {
            Caption = 'Basic Pay';
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(5; "House Allowance"; Decimal)
        {
            Caption = 'House Allowance';
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(6; "Commuter Allowance"; Decimal)
        {
            Caption = 'Commuter Allowance';
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(7; "Other Allowances"; Decimal)
        {
            Caption = 'Other Allowances';
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(8; "Gross Pay"; Decimal)
        {
            Caption = 'Gross Pay';
            Editable = false;
            DataClassification = ToBeClassified;
        }
        field(9; Tax; Decimal)
        {
            Caption = 'Tax';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(10; "BOSA Loans"; Decimal)
        {
            Caption = 'BOSA Loans';
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(11; Pension; Decimal)
        {
            Caption = 'Pension';
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(12; NHIF; Decimal)
        {
            Caption = 'NHIF';
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(13; NSSF; Decimal)
        {
            Caption = 'NSSF';
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(14; "BOSA Savings"; Decimal)
        {
            Caption = 'BOSA Savings';
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(15; "Other Deductions"; Decimal)
        {
            Caption = 'Other Deductions';
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(16; "1/3 of Gross Pay"; Decimal)
        {
            Caption = '1/3 of Gross Pay';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(17; "External Clearance"; Decimal)
        {
            Caption = 'External Clearance';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(18; "External Clearance Charges"; Decimal)
        {
            Caption = 'External Clearance Charges';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(19; "Top Up Loan"; Decimal)
        {
            Caption = 'Top Up Loan';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(20; "Top Up Commission"; Decimal)
        {
            Caption = 'Top Up Commission';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(21; "Upfront Interest"; Decimal)
        {
            Caption = 'Upfront Interest';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(22; Insurance; Decimal)
        {
            Caption = 'Insurance';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(23; "FOSA Loans"; Decimal)
        {
            Caption = 'FOSA Loans';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(24; STO; Decimal)
        {
            Caption = 'STO';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(25; "Net Salary"; Decimal)
        {
            Caption = 'Net Salary';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(26; "Percentage of Net Salary"; Decimal)
        {
            Caption = 'Percentage of Net Salary';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(27; "BOSA Loan To Run At"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(28; "Member Category"; Code[20])
        {
            Caption = 'Member Category';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(29; Qualification; Decimal)
        {
            Caption = 'Qualification';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(30; Period; Integer)
        {
            Caption = 'Period';
            DataClassification = ToBeClassified;

            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(31; "Monthly Repayment"; Decimal)
        {

            Caption = 'Monthly Repayment';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(32; "Principal Repayment"; Decimal)
        {
            Caption = 'Principal Repayment';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(33; "Interest Repayment"; Decimal)
        {
            Caption = 'Interest Repayment';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(80; "Total Loan to Pay"; Decimal)
        {
            Caption = 'Total Loan to Pay';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(81; "Total Yearly Interest"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }

        field(34; "To Deduct"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }

        field(35; "Max. Monthly Deduction"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(36; "Net Salary After Fosa Ded"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(37; "Loan Product Type"; Code[20])
        {
            DataClassification = ToBeClassified;
            Caption = 'Recommended Loan Product Type';
            TableRelation = "Product Setup" where("Product Class" = const(credit));

            trigger OnValidate()
            var
                PSetup: Record "Product Setup";
            begin
                if PSetup.Get("Loan Product Type") then begin
                    "Annual Interest %" := PSetup."Interest Rate (Max.)";

                    Period := PSetup."Default Installments";
                    // if Multiplier = 0 then
                    Multiplier := PSetup."Deposit Multiplier";
                    GetValues();
                end;
            end;


        }
        field(38; "Requested Amount"; Decimal)
        {
            DataClassification = ToBeClassified;

            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(39; "Total Charges"; Decimal)
        {
            DataClassification = ToBeClassified;
        }

        field(41; "Member No."; Code[20])
        {
            Caption = 'Member No.';
            DataClassification = ToBeClassified;
            TableRelation = Members;
            trigger OnValidate()
            var
                Members: Record Members;
            begin
                Name := '';
                if Members.get("Member No.") then
                    Name := Members.Name;

                if Members."Member Status" <> Members."Member Status"::Active then Message('The Member is not Active');

                if Members.Pensioner then begin
                    "Member Type" := "Member Type"::Pensioner;
                    if "Appraisal Type" <> "Appraisal Type"::Business then
                        "Appraisal Type" := "Appraisal Type"::Pensioner
                end
                else
                    if Members."Member Category" = Members."Member Category"::"Staff Members" then begin

                        "Member Type" := "Member Type"::Staff;
                        if "Appraisal Type" <> "Appraisal Type"::Business then
                            "Appraisal Type" := "Appraisal Type"::Staff;
                    end
                    else
                        "Member Type" := "Member Type"::Member;




            end;
        }
        field(42; "No. Series"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(43; "Captured By"; Code[50])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(44; "Status"; Option)
        {
            OptionMembers = Open,Approved,Rejected;
            Editable = false;
        }

        field(45; "Annual Interest %"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(46; "Name"; Text[200])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(47; "Net Loan Take Home"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(48; "Recommended Amount"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(49; "Member Type"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = Member,Pensioner,Staff;

            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(50; "Multiplier"; Integer)
        {
            DataClassification = ToBeClassified;

            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(51; "Share Deposits"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;

            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }

        field(52; "BOSA Loan balance"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;

            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(53; "Maximum Credit"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;

            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(54; "Deposit Multiplier"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;

            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }

        field(55; "FOSA Loan To Run At"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(56; "Net Salary Multiplier %"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(57; "Appraisal Type"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = Normal,Staff,Pensioner,Business;

            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(58; "Appraisal Completed"; Boolean)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }


        field(85; "Deposit Boosting"; Decimal)
        {
            DataClassification = ToBeClassified;

            trigger OnValidate()

            begin
                //GetLoanCharges();
                GetValues();
            end;
        }

        field(90; "Share Capital Boosting"; Decimal)
        {
            DataClassification = ToBeClassified;

            trigger OnValidate()

            begin
                GetValues();
                // GetLoanCharges("Share Capital Boosting");
            end;
        }
        field(91; "Product Description"; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Product Setup".Description where("Product ID" = field("Loan Product Type")));
            Editable = false;
        }

        field(94; "Business Gross Pay"; Decimal)
        {
            Caption = 'Business Gross Pay';
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }


        field(95; "FOSA Loan balance"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;

            trigger OnValidate()
            var
                myInt: Integer;
            begin
                GetValues();
            end;
        }
        field(96; "Repay Mode"; Enum "Repay Mode Enum")
        {
            DataClassification = ToBeClassified;
            ValuesAllowed = " ", Salary, "Check Off", "Dividends", "Pension", Allowance, Property, "Personal Funds", "Direct Debits", "M-Pesa", "Bank STO";

        }
        field(97; "Qualification As Per Deposits"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(98; "Qualification as Per Income"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(99; "Qualification as Per Guarantor"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(100; "No. of Guarantors"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(102; "SMS Sent"; Boolean)
        {
            DataClassification = ToBeClassified;
        }

    }
    keys
    {
        key(PK; "Appraisal No.")
        {
            Clustered = true;
        }
    }


    trigger OnInsert()
    var
        NSetup: Record "Sales & Receivables Setup";
        NoSeriesMgt: Codeunit NoSeriesManagement;
        UserSetup: Record "user setup";


    begin


        if "Appraisal No." = '' then begin
            NSetup.Get;
            NSetup.TestField("Appraisal Nos");
            NoSeriesMgt.InitSeries(NSetup."Appraisal Nos", xRec."No. Series", 0D, "Appraisal No.", "No. Series");

        end;



        UserSetup.Get(UserId);
        UserSetup.TestField("Global Dimension 2 Code");
        "Date" := Today;
        "Captured By" := UserId;
    end;

    /// <summary>
    /// GetValues.
    /// </summary>
    procedure GetValues()
    var
        Avg: Decimal;
        myInt: Integer;
        Payroll: Codeunit "Payroll Processing";
        Loans: Record Loans;
        RepAmt: Decimal;
        Legacy: Codeunit Legacy;
        MAct: Codeunit "Member Activities";
        SAct: Codeunit "Sacco Activities";
        PSetup: Record "Product Setup";
        ProductSetup: Record "Product Setup";
        LOanTopUp: Record "Appraisal Top Up";
        PVA: Decimal;
        RatesCeilings: Record "Payroll Rates";
        InsRelief: Decimal;
        OtherCommitementsClearance: Record "Other Committments Clearance";
        MonthlyInterest: Decimal;
        IntDue: Decimal;
        EndMonth: Date;
        TDays: Integer;
        Days: Integer;
        CurrDay: Integer;
        LSecurity: Record "Loan Security";
        Savings: Record "Savings Accounts";
        BusinessIncome: Record "Business Monthly Income";
        STOH: Record "Standing Order Header";
        LC: record "Loan Charges";
        Math: Codeunit Math;

    begin
        RatesCeilings.Get();

        "Gross Pay" := "Basic Pay" + "House Allowance" + "Commuter Allowance" + "Other Allowances";
        Tax := Payroll.fnGetEmployeePaye("Gross Pay" - NSSF);
        InsRelief := round(RatesCeilings."Insurance Relief" / 100 * (Pension + NHIF));
        Tax -= InsRelief;
        Tax -= RatesCeilings."Tax Relief";
        if Tax <= 0 then Tax := 0;
        "FOSA Loans" := 0;
        "BOSA Loans" := 0;
        "Captured By" := UserId;
        STO := 0;

        if "Appraisal Type" = "Appraisal Type"::Pensioner then begin
            Tax := 0;
            //NSSF := 0;
            //NHIF := 0;
        end;

        //Get STO DEDUCTIONS
        STOH.Reset();
        STOH.SetRange("Member No.", "Member No.");
        STOH.SetRange(Status, STOH.Status::Approved);
        if STOH.FindSet() then begin
            repeat
                STO += STOH.Amount;
            until STOH.Next() = 0;
        end;


        Loans.Reset();
        Loans.SetRange("Member No.", "Member No.");
        Loans.SetFilter("Outstanding Principal", '>0');
        if Loans.FindFirst() then begin
            repeat

                Loans.CalcFields("Total Outstanding Balance");
                RepAmt := Loans.Repayment;
                if RepAmt > Loans."Total Outstanding Balance" then
                    RepAmt := Loans."Total Outstanding Balance";


                LOanTopUp.Reset();
                LOanTopUp.SetRange("Loan No.", "Appraisal No.");
                LOanTopUp.SetRange("Member No.", "Member No.");
                LOanTopUp.SetRange("Loan Top Up", Loans."Loan No.");
                if LOanTopUp.FindFirst() then begin
                    RepAmt := 0;
                end;

                if ProductSetup.Get(Loans."Loan Product Type") then begin
                    if ProductSetup."Repay Mode" <> ProductSetup."Repay Mode"::Dividends then begin

                        if "Member Type" = "Member Type"::Pensioner then begin
                            "FOSA Loans" += RepAmt;
                        end
                        else begin

                            if ProductSetup."Loan Source" = ProductSetup."Loan Source"::BOSA then
                                "BOSA Loans" += RepAmt;
                            if ProductSetup."Loan Source" = ProductSetup."Loan Source"::fOSA then
                                "FOSA Loans" += RepAmt;
                        end;
                    end;

                end;

            until Loans.Next() = 0;
        end;

        if "BOSA Savings" = 0 then begin
            if Savings.get(Legacy.GetDepositAccount("Member No.")) then begin
                ProductSetup.Get(Savings."Product Type");

                //if "BOSA Savings" = 0 then
                //  "BOSA Savings" := ProductSetup."Mandatory Contribution";


            end;
        end;

        "1/3 of Gross Pay" := round("Gross Pay" / 3);
        "To Deduct" := "BOSA Loans" + "BOSA Savings" + tax + Pension + nssf + NHIF + "Other Deductions" + "1/3 of Gross Pay";
        if "Appraisal Type" = "Appraisal Type"::Business then
            "BOSA Loan To Run At" := "Percentage of Net Salary" else
            "BOSA Loan To Run At" := "Gross Pay" - "To Deduct";



        if Multiplier = 0 then
            Multiplier := 5;


        "Net Salary" := "1/3 of Gross Pay" + "BOSA Loan To Run At";
        "Net Salary Multiplier %" := ProductSetup."Appraisal % on Amount";
        if "Net Salary Multiplier %" = 0 then
            "Net Salary Multiplier %" := 60;



        "Percentage of Net Salary" := round("Net Salary Multiplier %" / 100 * "Net Salary");
        "Net Salary After Fosa Ded" := "Percentage of Net Salary" - "FOSA Loans";

        "FOSA Loan To Run At" := "Net Salary After Fosa Ded";


        if "Annual Interest %" > 0 then
            If Period > 0 then
                PVA := ((1 - Power((1 + ("Annual Interest %" / 1200)), -Period)) / ("Annual Interest %" / 1200));



        "Share Deposits" := MAct.GetAccountBalance(Legacy.GetDepositAccount("Member No."));
        "Deposit Multiplier" := "Share Deposits" * Multiplier;
        "BOSA Loan balance" := Legacy.GetTotalBosaLoanPrincipalBalance("Member No.");
        "FOSA Loan balance" := Legacy.GetTotalFosaLoanPrincipalBalance("Member No.");
        "Maximum Credit" := "Deposit Multiplier" - "BOSA Loan balance";
        if ProductSetup.Get(Loans."Loan Product Type") then
            if "Maximum Credit" > ProductSetup."Maximum Loan Amount" then "Maximum Credit" := ProductSetup."Maximum Loan Amount";

        LOanTopUp.Reset();
        LOanTopUp.SetRange("Loan No.", "Appraisal No.");
        LOanTopUp.SetRange("Member No.", "Member No.");
        if LOanTopUp.FindFirst() then begin
            repeat
                if Loans.Get(LOanTopUp."Loan Top Up") then
                    if PSetup.Get(Loans."Loan Product Type") then
                        if PSetup."Loan Source" = PSetup."Loan Source"::BOSA then
                            "Maximum Credit" += LoanTopUp."Principle Top Up";

            until LOanTopUp.Next() = 0;
        end;



        "Recommended Amount" := "Requested Amount";
        if "Appraisal Type" = "Appraisal Type"::Business then begin

            If "Recommended Amount" > "Maximum Credit" then
                "Recommended Amount" := "Maximum Credit";

            if "Recommended Amount" < 0 then
                "Recommended Amount" := 0;
        end;


        if ProductSetup.get("Loan Product Type") then begin
            if ProductSetup."Appraisal % on Amount" > 0 then
                "Net Salary Multiplier %" := ProductSetup."Appraisal % on Amount";

            "Percentage of Net Salary" := round("Net Salary Multiplier %" / 100 * "Net Salary");
            "Net Salary After Fosa Ded" := "Percentage of Net Salary" - "FOSA Loans";

            "FOSA Loan To Run At" := "Net Salary After Fosa Ded";



            PVA := Period;

            //testfield("Annual Interest %");

            if "Annual Interest %" = 0 then begin
                PVA := (Period * 100) / ((Period * 12 / 12) + 100);
            end
            else begin
                if ProductSetup."Interest Calculation Method" = ProductSetup."Interest Calculation Method"::Amortised then
                    PVA := ((1 - Power((1 + ("Annual Interest %" / 1200)), -Period)) / ("Annual Interest %" / 1200))
                else
                    PVA := (Period * 100) / ((Period * ("Annual Interest %" / 12)) + 100);
            end;

            //RecomAppraisal :=GetAppraisalFee(PrincIntQual);
            "Qualification as Per Guarantor" := 0;
            if ProductSetup."Appraise Security" then begin

                LSecurity.Reset;
                LSecurity.SetRange("Loan No.", "Appraisal No.");
                if LSecurity.Find('-') then begin
                    repeat
                        "Qualification as Per Guarantor" += LSecurity."Amount Guaranteed";
                        "No. of Guarantors" += 1;
                    until LSecurity.Next = 0;
                end;

            end;
            if ProductSetup."Loan Source" = ProductSetup."Loan Source"::BOSA then
                Qualification := ROUND(("BOSA Loan To Run At") * PVA, 1, '<');
            if ProductSetup."Loan Source" = ProductSetup."Loan Source"::FOSA then
                Qualification := ROUND(("FOSA Loan To Run At") * PVA, 1, '<');

            "Recommended Amount" := "Requested Amount";
            //"Qualification as Per Guarantor" := "Amount Guaranteed";
            "Qualification as Per Income" := Qualification;
            "Qualification As Per Deposits" := "Deposit Multiplier";

            if ProductSetup."Appraise Salary" then begin
                if "Recommended Amount" > "Qualification as Per Income" then
                    "Recommended Amount" := "Qualification as Per Income";
            end;

            if ProductSetup."Appraise Deposits" then begin
                if "Qualification As Per Deposits" < 0 then
                    "Qualification As Per Deposits" := 0;

                if ProductSetup."Deposit Multiplier" > 0 then begin
                    if "Recommended Amount" > "Qualification As Per Deposits" then
                        "Recommended Amount" := "Qualification As Per Deposits";
                end;
            end;

            if ProductSetup."Appraise Security" then begin
                if (ProductSetup."Minimum Guarantors" > 0) and (ProductSetup."Guarantorship Type" = ProductSetup."guarantorship type"::Amount) then begin
                    if "Recommended Amount" > "Qualification as Per Guarantor" then
                        "Recommended Amount" := "Qualification as Per Guarantor";
                end;
            end;

            /*if "Recommended Amount" > Qualification then
                "Recommended Amount" := Qualification;
                */

            /*if ProductSetup."Loan Source" = ProductSetup."Loan Source"::BOSA then begin
                If "Recommended Amount" > "Maximum Credit" then
                    "Recommended Amount" := "Maximum Credit";
            end;*/

            if "Recommended Amount" < 0 then
                "Recommended Amount" := 0;


            if "Appraisal Type" = "Appraisal Type"::Business then begin

                "Recommended Amount" := "Requested Amount";
                TestField("Annual Interest %");
                TestField(Period);
                "Monthly Repayment" := ROUND(("Annual Interest %" / 12 / 100) / (1 - Power((1 + ("Annual Interest %" / 12 / 100)), -Period)) * "Recommended Amount", 1, '>');
                "Interest Repayment" := ROUND("Recommended Amount" / 100 / 12 * "Annual Interest %", 0.05, '>');
                "Principal Repayment" := "Monthly Repayment" - "Interest Repayment";

                "BOSA Loans" := 0;
                "FOSA Loans" := 0;
                RepAmt := 0;
                Loans.Reset();
                Loans.SetRange("Member No.", "Member No.");
                Loans.SetFilter("Outstanding Principal", '>0');
                Loans.SetRange("Repay Mode", Loans."Repay Mode"::Business);
                if Loans.FindFirst() then begin
                    repeat
                        Loans.CalcFields("Total Outstanding Balance");
                        RepAmt := Loans.Repayment;
                        if RepAmt > Loans."Total Outstanding Balance" then
                            RepAmt := Loans."Total Outstanding Balance";
                        "FOSA Loans" += RepAmt;
                    until Loans.Next() = 0;
                end;


                "Net Salary Multiplier %" := ProductSetup."Business Appraisal % on Amount";
                Avg := 0;

                BusinessIncome.Reset();
                BusinessIncome.SetRange("Appraisal No.", "Appraisal No.");
                if BusinessIncome.FindFirst() then begin
                    BusinessIncome.CalcSums("Gross Monthly Income");
                    Avg := Round(BusinessIncome."Gross Monthly Income" / BusinessIncome.Count);
                    "Business Gross Pay" := Avg;
                end;
                "Percentage of Net Salary" := round("Net Salary Multiplier %" / 100 * "Business Gross Pay");

                "Recommended Amount" := "Requested Amount";
                if "Percentage of Net Salary" < ("FOSA Loans" + "Monthly Repayment") then
                    "Recommended Amount" := 0;

            end;

            if ProductSetup."Interest Due on Disbursement" <> ProductSetup."interest due on disbursement"::" " then begin

                MonthlyInterest := ROUND("Recommended Amount" * "Annual Interest %" / 1200, 0.01, '=');
                IntDue := 0;
                EndMonth := CalcDate('CM', TODAY);
                TDays := Date2dmy(EndMonth, 1);
                Days := TDays - Date2dmy(TODAY, 1) + 1;
                CurrDay := Date2DMY(Today, 1);


                if ProductSetup."Interest Due on Disbursement" = ProductSetup."interest due on disbursement"::"Total Loan Interest - Straight Line" then
                    IntDue := ROUND(MonthlyInterest * Period);
                if ProductSetup."Interest Due on Disbursement" = ProductSetup."interest due on disbursement"::"Full Interest" then
                    IntDue := ROUND(MonthlyInterest);
                if ProductSetup."Interest Due on Disbursement" = ProductSetup."interest due on disbursement"::"Prorated Interest" then
                    IntDue := ROUND(MonthlyInterest * Days / TDays);
                if ProductSetup."Interest Due on Disbursement" = ProductSetup."interest due on disbursement"::"Full Interest Before Cutoff" then begin
                    ProductSetup.TestField("Interest Due Cutoff Day");
                    if CurrDay <= ProductSetup."Interest Due Cutoff Day" then
                        IntDue := MonthlyInterest;
                end;
                if ProductSetup."Interest Due on Disbursement" = ProductSetup."interest due on disbursement"::"Prorated Interest After CutOff" then begin
                    ProductSetup.TestField("Interest Due Cutoff Day");
                    if CurrDay > ProductSetup."Interest Due Cutoff Day" then
                        IntDue := ROUND(MonthlyInterest * Days / TDays);
                end;
                if ProductSetup."Interest Due on Disbursement" = ProductSetup."interest due on disbursement"::"Full/Prorated Interest Based on CutOff" then begin
                    ProductSetup.TestField("Interest Due Cutoff Day");
                    if CurrDay <= ProductSetup."Interest Due Cutoff Day" then
                        IntDue := MonthlyInterest;
                    if CurrDay > ProductSetup."Interest Due Cutoff Day" then
                        IntDue := ROUND(MonthlyInterest * Days / TDays);
                end;

                if IntDue > 0 then begin
                    "Upfront Interest" := IntDue;
                end;
            end;

        end
        else begin
        end;



        if "Appraisal Type" = "Appraisal Type"::Business then begin
            "Recommended Amount" := "Requested Amount";

            if "Loan Product Type" <> '' then begin
                TestField("Annual Interest %");
                TestField(Period);
            end;

            "Monthly Repayment" := ROUND(("Annual Interest %" / 12 / 100) / (1 - Power((1 + ("Annual Interest %" / 12 / 100)), -Period)) * "Recommended Amount", 1, '>');
            "Interest Repayment" := ROUND("Recommended Amount" / 100 / 12 * "Annual Interest %", 0.05, '>');


            "Principal Repayment" := "Monthly Repayment" - "Interest Repayment";
        end;



        "Top Up Loan" := 0;
        "Top Up Commission" := 0;
        LOanTopUp.Reset();
        LOanTopUp.SetRange("Loan No.", "Appraisal No.");
        LOanTopUp.SetRange("Member No.", "Member No.");
        if LOanTopUp.FindFirst() then begin
            LOanTopUp.CalcSums("Total Top Up", Commision);
            "Top Up Commission" := LOanTopUp.Commision;
            "Top Up Loan" := LOanTopUp."Total Top Up";
        end;
        "Total Charges" := 0;
        Insurance := 0;
        "Total Charges" := GetLoanCharges(Insurance);



        LC.Reset();
        LC.SetRange("Loan No.", "Appraisal No.");
        if LC.Find('-') then begin
            LC.CalcSums(Amount, "Excise Duty");
            "Total Charges" := LC.Amount + LC."Excise Duty";

        end;

        "Total Charges" := Math.Ceiling("Total Charges");
        // "Total Charges" += GetLoanCharges("Share Capital Boosting");
        // "Total Charges" += GetLoanCharges("Deposit Boosting");





        "External Clearance" := 0;
        OtherCommitementsClearance.RESET;
        OtherCommitementsClearance.SETRANGE("Loan Application No.", "Appraisal No.");
        IF OtherCommitementsClearance.FINDFIRST THEN begin
            OtherCommitementsClearance.CalcSums(Amount);
            "External Clearance" := OtherCommitementsClearance.Amount;
        end;
        //"Recommended Amount" := "Requested Amount";


        "Net Loan Take Home" := "Recommended Amount" - "External Clearance" - "Top Up Loan" - "Upfront Interest" - "Total Charges" - "Share Capital Boosting" - "Deposit Boosting";

        if "Loan Product Type" <> '' then begin

            if "Annual Interest %" > 0 then begin

                if ProductSetup."Interest Calculation Method" = ProductSetup."Interest Calculation Method"::Amortised then begin
                    TestField("Annual Interest %");
                    TestField(Period);


                    "Monthly Repayment" := ROUND(("Annual Interest %" / 12 / 100) / (1 - Power((1 + ("Annual Interest %" / 12 / 100)), -Period)) * "Recommended Amount", 1, '>');
                    "Interest Repayment" := ROUND("Recommended Amount" / 100 / 12 * "Annual Interest %", 0.05, '>');


                    "Principal Repayment" := "Monthly Repayment" - "Interest Repayment";

                    //HERE AGAIN
                    //"Total Yearly Interest" := "Interest Repayment" * Period;
                    "Total Loan to Pay" := "Monthly Repayment" * period;


                end;

                if ProductSetup."Interest Calculation Method" = ProductSetup."Interest Calculation Method"::"Straight Line" then begin
                    TestField(Period);
                    "Principal Repayment" := ROUND("Recommended Amount" / Period, 1, '>');
                    "Interest Repayment" := ROUND(("Annual Interest %" / 12 / 100) * "Recommended Amount", 1, '>');
                    "Monthly Repayment" := "Principal Repayment" + "Interest Repayment";
                end;

                if ProductSetup."Interest Calculation Method" = ProductSetup."Interest Calculation Method"::"Reducing Balance" then begin
                    TestField(Period);
                    "Principal Repayment" := ROUND("Recommended Amount" / Period, 1, '>');
                    "Interest Repayment" := ROUND(("Annual Interest %" / 12 / 100) * "Recommended Amount", 1, '>');
                    "Monthly Repayment" := "Principal Repayment" + "Interest Repayment";
                end;

                if ProductSetup."Interest Calculation Method" = ProductSetup."Interest Calculation Method"::"Reducing Flat" then begin
                    TestField(Period);
                    //"Monthly Repayment":=ROUND(("Annual Interest %"/12/100) / (1 - POWER((1 + ("Annual Interest %"/12/100)),- Period)) * "Recommended Amount",1,'>');
                    "Principal Repayment" := ROUND("Recommended Amount" / Period, 1.0, '>');
                    //AmortisedInt:="Monthly Repayment"*Period-"Approved Amount";
                    "Interest Repayment" := ROUND((("Recommended Amount" * "Annual Interest %" / 12 / 100) + ("Principal Repayment" * "Annual Interest %" / 12 / 100)) / 2, 1.0, '>');
                    //"Interest Repayment":=AmortisedInt/Period;
                    "Monthly Repayment" := "Principal Repayment" + "Interest Repayment";
                end;
            end else begin
                "Principal Repayment" := "Recommended Amount" / Period;
                "Monthly Repayment" := "Principal Repayment";
                "Interest Repayment" := 0;
            end;




            if "Appraisal Type" = "Appraisal Type"::Business then begin
                "Recommended Amount" := "Requested Amount";

                TestField("Annual Interest %");
                TestField(Period);

                "Monthly Repayment" := ROUND(("Annual Interest %" / 12 / 100) / (1 - Power((1 + ("Annual Interest %" / 12 / 100)), -Period)) * "Recommended Amount", 1, '>');
                "Interest Repayment" := ROUND("Recommended Amount" / 100 / 12 * "Annual Interest %", 0.05, '>');


                "Principal Repayment" := "Monthly Repayment" - "Interest Repayment";
            end;



            if Period = 1 then begin
                if "Upfront Interest" > 0 then begin
                    "Interest Repayment" := 0;
                    "Monthly Repayment" := "Principal Repayment";

                end;
            end;


            "Max. Monthly Deduction" := "Monthly Repayment";
            BusinessIncome.Reset();
            BusinessIncome.SetRange("Appraisal No.", "Appraisal No.");
            if BusinessIncome.FindFirst() then begin
                repeat
                    BusinessIncome."Monthly Repayment" := "Monthly Repayment" + "FOSA Loans";
                    BusinessIncome."Deficit/Surplus" := BusinessIncome."Gross Monthly Income" - BusinessIncome."Monthly Repayment";
                    BusinessIncome.Modify();
                until BusinessIncome.Next() = 0;
            end;

        end;

        Loans.Reset();
        Loans.SetRange("Salary Appraisal No.", "Appraisal No.");
        if Loans.FindFirst() then begin
            Loans.Validate("Recommended Amount", "Recommended Amount");
            Loans.Validate("Net To Be Disbursed", "Net Loan Take Home");
        end;


    end;



    procedure GetLoanCharges(Var Ins: Decimal) Tcharges: Decimal;
    var
        PCharges: Record "Loan Product Charges.";
        PChAmt: Decimal;
        GL: Code[20];
        EDuty: Decimal;
        Members: Record Members;
        Continue: Boolean;
        LoanCharges: Record "Loan Charges";
        GenSetup: Record "Sacco Setup";
        MemberActivities: Codeunit "Member Activities";
        Value: Decimal;
        otherComm: Record "Other Committments Clearance";
    begin
        Tcharges := 0;

        LoanCharges.Reset;
        LoanCharges.SetRange("Loan No.", "Appraisal No.");
        if LoanCharges.FindFirst then
            LoanCharges.DeleteAll;


        Ins := 0;
        "External Clearance Charges" := 0;


        GenSetup.Get;

        PCharges.Reset;
        PCharges.SetRange(PCharges."Product Code", "Loan Product Type");
        PCharges.Setrange(PCharges."Charge Type", PCharges."Charge Type"::General);
        if PCharges.Find('-') then begin
            repeat
                PChAmt := 0;
                GL := '';
                EDuty := 0;
                MemberActivities.GetLoanChargeAmount("Loan Product Type", PCharges."Charge Code", PCharges."Charge Type", "Recommended Amount", PChAmt, EDuty, GL);

                LoanCharges.Init;
                LoanCharges."Loan No." := "Appraisal No.";
                LoanCharges."Loan Product Type" := "Loan Product Type";
                LoanCharges."Charge Code" := PCharges."Charge Code";
                LoanCharges.Description := PCharges.Description;
                LoanCharges."Charge %" := PCharges.Percentage;
                LoanCharges.Amount := PChAmt;
                LoanCharges."Excise Duty" := EDuty;
                LoanCharges."Total Charge" := PChAmt + EDuty;
                LoanCharges."Account Type" := PCharges."Account Type";
                LoanCharges."Account No." := PCharges."Account No.";
                LoanCharges."Posting Type" := PCharges."Posting Type";
                LoanCharges."Is Sms Charge" := PCharges."Is Sms Alert";

                if EDuty > 0 then begin
                    GenSetup.TestField("Excise Duty GL");
                    LoanCharges."Duty GL" := GenSetup."Excise Duty GL";
                end;
                LoanCharges.Insert;
                Tcharges += LoanCharges."Total Charge";

            until PCharges.Next = 0;
        end;

        PCharges.Reset;
        PCharges.SetRange(PCharges."Product Code", "Loan Product Type");
        PCharges.Setrange(PCharges."Charge Type", PCharges."Charge Type"::"Deposit Financing");
        if PCharges.Find('-') then begin
            repeat
                PChAmt := 0;
                GL := '';
                EDuty := 0;
                MemberActivities.GetLoanChargeAmount("Loan Product Type", PCharges."Charge Code", PCharges."Charge Type", "Deposit Boosting", PChAmt, EDuty, GL);

                LoanCharges.Init;
                LoanCharges."Loan No." := "Appraisal No.";
                LoanCharges."Loan Product Type" := "Loan Product Type";
                LoanCharges."Charge Code" := PCharges."Charge Code";
                LoanCharges.Description := PCharges.Description;
                LoanCharges."Charge %" := PCharges.Percentage;
                LoanCharges.Amount := PChAmt;
                LoanCharges."Excise Duty" := EDuty;
                LoanCharges."Total Charge" := PChAmt + EDuty;
                LoanCharges."Account Type" := PCharges."Account Type";
                LoanCharges."Account No." := PCharges."Account No.";
                LoanCharges."Posting Type" := PCharges."Posting Type";
                LoanCharges."Is Sms Charge" := PCharges."Is Sms Alert";

                if EDuty > 0 then begin
                    GenSetup.TestField("Excise Duty GL");
                    LoanCharges."Duty GL" := GenSetup."Excise Duty GL";
                end;
                LoanCharges.Insert;
                Tcharges += LoanCharges."Total Charge";

            until PCharges.Next = 0;
        end;

        PCharges.Reset;
        PCharges.SetRange(PCharges."Product Code", "Loan Product Type");
        PCharges.SetRange(PCharges."Charge Type", PCharges."charge type"::"Share Financing");
        if PCharges.Find('-') then begin
            repeat

                if "Share Capital Boosting" > 0 then begin

                    PChAmt := 0;
                    GL := '';
                    EDuty := 0;
                    MemberActivities.GetLoanChargeAmount("Loan Product Type", PCharges."Charge Code", PCharges."Charge Type", "Share Capital Boosting", PChAmt, EDuty, GL);

                    LoanCharges.Init;
                    LoanCharges."Loan No." := "Appraisal No.";
                    LoanCharges."Loan Product Type" := "Loan Product Type";
                    LoanCharges."Charge Code" := PCharges."Charge Code";
                    LoanCharges.Description := PCharges.Description;
                    LoanCharges."Charge %" := PCharges.Percentage;
                    LoanCharges.Amount := PChAmt;
                    LoanCharges."Excise Duty" := EDuty;
                    LoanCharges."Total Charge" := PChAmt + EDuty;
                    LoanCharges."Account Type" := PCharges."Account Type";
                    LoanCharges."Account No." := PCharges."Account No.";
                    LoanCharges."Posting Type" := PCharges."Posting Type";


                    if EDuty > 0 then begin
                        GenSetup.TestField("Excise Duty GL");
                        LoanCharges."Duty GL" := GenSetup."Excise Duty GL";
                    end;
                    LoanCharges.Insert;
                end;
            until PCharges.Next = 0;

        end;


        Members.get("Member No.");
        PCharges.Reset;
        PCharges.SetRange(PCharges."Product Code", "Loan Product Type");
        PCharges.Setfilter(PCharges."Charge Type", '%1|%2|%3', PCharges."charge type"::Insurance, PCharges."charge type"::"External Clearance", PCharges."charge type"::Non_Individual);
        if PCharges.Find('-') then begin
            repeat
                //Message('%1: ', PCharges."Product Code");
                Continue := false;
                Value := "Requested Amount";


                if Members."Account Category" = Members."Account Category"::Individual then begin
                    if Members.Type = Members.Type::Group then begin
                        if PCharges."Charge Type" = PCharges."Charge Type"::Non_Individual then
                            Continue := true;
                    end
                    else
                        // if Members.Type = Members.Type::Member then begin

                        if PCharges."Charge Type" = PCharges."Charge Type"::Insurance then
                            Continue := true;
                    // end;

                end
                else begin

                    if PCharges."Charge Type" = PCharges."Charge Type"::Insurance then
                        Continue := true;

                    if PCharges."Charge Type" = PCharges."Charge Type"::Non_Individual then
                        Continue := true;
                end;

                if PCharges."Charge Type" = PCharges."Charge Type"::"External Clearance" then
                    Continue := true;


                //Message('0-');


                //Message('Value B4 %1', Value);
                if Continue then begin


                    if PCharges."Charge Type" = PCharges."Charge Type"::"External Clearance" then begin
                        otherComm.Reset();
                        otherComm.SetRange("Loan Application No.", "Appraisal No.");
                        if otherComm.FindFirst() then begin
                            otherComm.CalcSums(Amount);
                            Value := otherComm.Amount;
                        end;
                    end;

                    PChAmt := 0;
                    GL := '';
                    EDuty := 0;

                    //Message('Value %1', Value);

                    MemberActivities.GetLoanChargeAmount("Loan Product Type", PCharges."Charge Code", PCharges."Charge Type", Value, PChAmt, EDuty, GL);
                    //Message('1-');
                    if PCharges."Charge Type" = PCharges."Charge Type"::Insurance then begin
                        //Message('Test');
                        // if "Member Type" <> "Member Type"::Staff then begin

                        // PChAmt := PChAmt * Period / 10;

                        Ins := PChAmt;

                        //Message('PCharges."Charge Type" %1 \ PCHamt %2', PCharges."Charge Type", PChAmt);
                        //end;
                    end;


                    LoanCharges.Init;
                    LoanCharges."Loan No." := "Appraisal No.";
                    LoanCharges."Loan Product Type" := "Loan Product Type";
                    LoanCharges."Charge Code" := PCharges."Charge Code";
                    LoanCharges.Description := PCharges.Description;
                    LoanCharges."Charge %" := PCharges.Percentage;
                    LoanCharges.Amount := PChAmt;
                    LoanCharges."Excise Duty" := EDuty;
                    LoanCharges."Total Charge" := PChAmt + EDuty;
                    LoanCharges."Account Type" := PCharges."Account Type";
                    LoanCharges."Account No." := PCharges."Account No.";
                    LoanCharges."Posting Type" := PCharges."Posting Type";


                    if EDuty > 0 then begin
                        GenSetup.TestField("Excise Duty GL");
                        LoanCharges."Duty GL" := GenSetup."Excise Duty GL";
                    end;
                    LoanCharges.Insert;

                    Tcharges += LoanCharges."Total Charge";


                    if PCharges."Charge Type" = PCharges."Charge Type"::"External Clearance" then begin
                        "External Clearance Charges" := LoanCharges."Total Charge";
                    end;


                end;
            until PCharges.Next = 0;
        end;

    end;




    var
        MemberAge: Integer;
}
