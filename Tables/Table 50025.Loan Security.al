
/// <summary>
/// Table Loan Security (ID 52188450).
/// </summary>
Table 50025 "Loan Security"
{
    DrillDownPageID = "Loan Security";
    LookupPageID = "Loan Security";

    fields
    {
        field(1; "Loan No."; Code[20])
        {
            Caption = 'Code';
            NotBlank = true;
        }

        field(50002; "Account No."; Code[20])
        {
            DataClassification = ToBeClassified;

            TableRelation = IF ("Guarantor Type" = CONST(Guarantor)) "Savings Accounts"."No." WHERE(Status = FILTER(Active | Dormant | Inactive),
                                                                                                   "Balance (LCY)" = FILTER(> 0), "Product Category" = filter("Deposit Contribution"))

            ELSE
            IF ("Guarantor Type" = CONST(Collateral)) Members."No." WHERE("Member Status" = FILTER(Active | Dormant))
            ELSE
            IF ("Guarantor Type" = FILTER(Lien)) "Savings Accounts"."No." WHERE("Lien Placed" = FILTER(<> 0));


            ValidateTableRelation = false;


            trigger OnValidate()
            begin

                "SMS Sent" := false;

                GenSetUp.Get;

                "Self Guarantee" := false;
                SelfGuaranteedA := 0;
                Date := Today;


                Staff_Board := false;

                //Set Member Guaranteed
                if LoansR.Get("Loan No.") then begin
                    "Member Guaranteed" := LoansR."Member No.";
                    "Loanee Name" := LoansR."Member Name";
                    if Members.Get(LoansR."Member No.") then
                        if (Members."Member Category" = Members."member category"::"Board Members") or
                          (Members."Member Category" = Members."member category"::"Staff Members") then
                            Staff_Board := true;
                end;

                if "Guarantor Type" = "guarantor type"::Guarantor then begin

                    //Evaluate guarantor basic info
                    if Savings.Get("Account No.") then begin
                        if Members."No." = Savings."Member No." then
                            "Self Guarantee" := true;

                        Members.TestField("Block Guarantorship", false);

                        LoansR.Reset;
                        LoansR.SetRange("Member No.", Savings."Member No.");
                        LoansR.SetFilter("Outstanding Principal", '>0');
                        LoansR.SetFilter("Loans Category-SASRA", '<>%1&<>%2', LoansR."loans category-sasra"::Perfoming, LoansR."loans category-sasra"::Watch);
                        if LoansR.FindFirst then
                            Message('Member has defaulted loan %1', LoansR."Loan Product Type");

                        // if Savings.Status <> Savings.Status::Active then
                        //     Error('Member No. %1 is not an Active Member', Savings."No.");

                        Members.Get(Savings."Member No.");

                        if Employer.Get(Members."Employer Code") then begin

                            if Employer."Cannot Guarantee" then
                                Error('Members under %1 are not allowed to Guarantee', Employer.Name);
                        end;

                        Savings.CalcFields(Savings."Balance (LCY)");
                        "Member Deposits" := Savings."Balance (LCY)";
                        Name := Savings.Name;
                        "Staff/Payroll No." := Savings."Payroll/Staff No.";
                        "Guarantor Deposits" := Savings."Balance (LCY)";
                        "Current Guarantor Deposits" := Savings."Balance (LCY)";
                        "ID No." := Members."ID No.";

                        if GenSetUp."Guarantors Multiplier" > 0 then
                            "Guarantor Deposits" := Savings."Balance (LCY)";


                        DimVal.Reset();
                        DimVal.SetRange(Code, Members."Global Dimension 2 Code");
                        DimVal.SetFilter("Guarantor Multiplier", '>0');
                        if DimVal.FindFirst() then begin
                            "Guarantor Deposits" := Savings."Balance (LCY)";
                        end;


                        "Member No" := Savings."Member No.";


                        //"Available Guarantorship"=CalculateAvailableShares(Savings,"Guarantor Deposits","Application Amount Guaranteed","Total Guarantor Commitment","Available Guarantorship");


                        CalculateAvailableShares(Savings, "Guarantor Deposits", "Application Amount Guaranteed", "Total Guarantor Commitment", "Available Guarantorship");

                        if "Available Guarantorship" < 0 then
                            "Available Guarantorship" := 0;

                    end;

                end
                else
                    if "Guarantor Type" = "guarantor type"::Collateral then begin
                        if Members.Get("Account No.") then begin

                            Name := Members.Name;
                            "Staff/Payroll No." := Members."Payroll/Staff No.";
                            "ID No." := Members."ID No.";
                            "Member No" := "Account No.";

                        end;
                    end
                    else begin
                        if Savings.Get("Account No.") then begin
                            if Savings.Status <> Savings.Status::Active then
                                Error('Member No. %1 is not an Active Member', Savings."No.");

                            Name := Savings.Name;
                            "Staff/Payroll No." := Savings."Payroll/Staff No.";
                            "Guarantor Deposits" := MemberActivities.GetAccountBalance(Savings."No.");
                            "Current Guarantor Deposits" := "Guarantor Deposits";
                            "ID No." := Savings."ID No.";
                            "Member No" := Savings."Member No.";
                            "Application Amount Guaranteed" := MemberActivities.GetMemberCommittedLien("Account No.", false);
                            "Total Guarantor Commitment" := "Application Amount Guaranteed" + MemberActivities.GetMemberCommittedLien("Account No.", true);
                            "Available Guarantorship" := "Guarantor Deposits";// - "Total Guarantor Commitment";

                            if "Available Guarantorship" < 0 then
                                "Available Guarantorship" := 0;

                            //"Amount Guaranteed":=Savings."Lien Placed";

                        end;
                    end;



                if LoanApp.Get("Loan No.") then begin

                    if not GenSetUp."Staff Can Guarantee Loan" then
                        if LoanApp."Member No." <> "Member No" then begin
                            if not Staff_Board then begin
                                if Members.Get("Member No") then
                                    if (Members."Member Category" = Members."member category"::"Board Members") or
                                      (Members."Member Category" = Members."member category"::"Staff Members") then
                                        Error('Staff/Board cannot Guarantee a Loan');
                            end;
                        end;

                    LoanSec.Reset;
                    LoanSec.SetRange("Loan No.", LoanApp."Loan No.");
                    LoanSec.SetFilter("Account No.", '<>%1', "Account No.");
                    LoanSec.SetFilter("Amount Guaranteed", '>%1', 0);
                    if not LoanSec.FindFirst then begin
                        if LoanApp."Member No." = "Member No" then begin
                            if Savings.Get("Account No.") then begin
                                Savings.CalcFields("Balance (LCY)");
                                if Savings."Product Category" = Savings."product category"::"Deposit Contribution" then begin
                                    "Available Guarantorship" := Savings."Balance (LCY)" * GenSetUp."Guarantors Multiplier";

                                    CalcFields("Security Amount");
                                    if "Security Amount" = 0 then
                                        if GenSetUp."Self Guarantee %" > 0 then
                                            "Available Guarantorship" := Savings."Balance (LCY)" * GenSetUp."Self Guarantee %" * 0.01;
                                end;

                            end;
                        end;
                    end;


                    Loans.Reset;
                    Loans.SetRange("Member No.", LoanApp."Member No.");
                    Loans.SetFilter("Outstanding Principal", '>0');
                    if Loans.Find('-') then begin
                        repeat
                            //MESSAGE('0');
                            Loans.CalcFields("Outstanding Principal");
                            LoanTopUp.Reset;
                            LoanTopUp.SetRange("Loan No.", "Loan No.");
                            LoanTopUp.SetRange("Member No.", LoanApp."Member No.");
                            LoanTopUp.SetRange("Loan Top Up", Loans."Loan No.");
                            if LoanTopUp.FindFirst then begin
                                //MESSAGE('1');;
                                //MESSAGE('y%1',Loans."Outstanding Balance");
                                if Loans."Member No." = "Member No" then begin
                                    "Available Guarantorship" += LoanTopUp."Principle Top Up";
                                end
                                else begin
                                    //  MESSAGE('t1');
                                    LoanSec.Reset;
                                    LoanSec.SetRange("Loan No.", LoanTopUp."Loan Top Up");
                                    LoanSec.SetFilter("Account No.", '%1', "Account No.");
                                    if LoanSec.FindFirst then begin
                                        "Available Guarantorship" += LoanSec."Current Committed";

                                    end;
                                end;
                            end;
                        until Loans.Next = 0;
                    end;


                end;
            end;
        }
        field(50003; Name; Text[200])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50004; "Guarantor Loan Balance"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50005; "Guarantor Deposits"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50006; "Loans Guaranteed"; Integer)
        {
            CalcFormula = count("Loan Security" where("Account No." = field("Account No."),
                                                       Substituted = const(false),
                                                       "Outstanding Principal" = filter(> 0)));
            Editable = false;
            FieldClass = FlowField;
        }
        field(50007; Substituted; Boolean)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50008; "Member Deposits"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }

        field(50011; "Amount Guaranteed"; Decimal)
        {
            DataClassification = ToBeClassified;

            trigger OnValidate()
            var
                Emp: Record Customer;
                Members: Record Members;
                CheckControl: Boolean;
                SaccoSetup: Record "Sacco Setup";
            begin
                "SMS Sent" := false;
                CheckControl := false;
                Members.get("Member no");
                // if Members."Employer Code" = '' then begin
                //     CheckControl := true;
                // end
                // else begin
                //     if Emp.get(Members."Employer Code") then begin
                //         if not Emp."Remove Loan Restriction" then begin

                //             CheckControl := true;
                //         end;
                //     end
                //     else begin
                //         CheckControl := true;
                //     end;
                // end;
                SaccoSetup.Get;
                if SaccoSetup."Remove Loan Restriction" = true then checkcontrol := true;

                if CheckControl then begin

                    if "Amount Guaranteed" > "Available Guarantorship" then
                        Error('You cannot guarantee more than the available guarantorship of %1', "Available Guarantorship");
                end;

                "Current Committed" := "Amount Guaranteed";

            end;
        }
        field(50012; "Staff/Payroll No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50014; "Self Guarantee"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50015; "ID No."; Code[50])
        {
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                if "Guarantor Type" = "Guarantor Type"::Guarantor then begin
                    Savings.Reset();
                    Savings.SetRange("ID No.", "ID No.");
                    Savings.SetRange("Product Category", Savings."Product Category"::"Deposit Contribution");
                    if Savings.FindFirst() then begin
                        if Confirm(Savings.Name + ' ??') then begin
                            Validate("Account No.", Savings."No.");
                        end;
                    end;
                end;

            end;
        }
        field(50016; "Outstanding Principal"; Decimal)
        {
            CalcFormula = sum("Credit Ledger Entry".Amount where("Loan No." = field("Loan No."),
                                                                "Transaction Type" = filter("Loan Disbursement" | "Principal Repayment"),
                                                                "User ID" = filter(<> ''),
                                                                Amount = filter(<> 0),
                                                                "Amount (LCY)" = filter(<> 0)));
            FieldClass = FlowField;
        }
        field(50017; "Member Guaranteed"; Code[50])
        {
            DataClassification = ToBeClassified;
        }
        field(50019; "Total Guaranteed"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50020; "Available Guarantorship"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50022; "Member No"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50023; "Loan Type"; Code[20])
        {
            CalcFormula = lookup(Loans."Loan Product Type" where("Loan No." = field("Loan No.")));
            FieldClass = FlowField;
        }
        field(50025; "Loanee Name"; Text[150])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50026; "Guarantor Type"; Option)
        {
            DataClassification = ToBeClassified;
            OptionCaption = 'Guarantor,Collateral,Lien';
            OptionMembers = Guarantor,Collateral,Lien;
        }
        field(50027; "Collateral Reg. No."; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = if ("Guarantor Type" = const(Collateral)) "Loan Collateral Register" where(Status = const(Approved),
                                                                                                      "Inward/Outward" = const("In-Store"),
                                                                                                      "Account No." = field("Member No"));

            trigger OnValidate()
            begin


                if SecReg.Get("Collateral Reg. No.") then begin
                    TestField("Guarantor Type", "guarantor type"::Collateral);
                    SaccoSetup.Get;
                    if SaccoSetup."Collateral % of Limit To Use" <= 0 then
                        SaccoSetup."Collateral % of Limit To Use" := 100;

                    if SaccoSetup."Collateral % of Limit To Use" > 100 then
                        SaccoSetup."Collateral % of Limit To Use" := 100;

                    "Guarantor Deposits" := ROUND(SecReg."Charged Value" * SaccoSetup."Collateral % of Limit To Use" / 100);
                    "Collateral Value" := SecReg."Collateral Value";
                    "Collateral Details" := SecReg."Collateral Details";
                    "Application Amount Guaranteed" := MemberActivities.GetCommittedCollateral("Collateral Reg. No.", false);
                    "Total Guarantor Commitment" := "Application Amount Guaranteed" + MemberActivities.GetCommittedCollateral("Collateral Reg. No.", true);
                    "Available Guarantorship" := "Guarantor Deposits" - "Total Guarantor Commitment";

                    "Security Details" := SecReg."Collateral Description";


                    if "Available Guarantorship" < 0 then
                        "Available Guarantorship" := 0;

                    if SecReg."Insurance Expiry Date" <> 0D then
                        if SecReg."Insurance Expiry Date" <= Today then
                            Error('Collateral Insurance Date has passed');

                    if SecReg."Valuation Type" = SecReg."valuation type"::" " then begin
                        //IF SecReg."Next Valuation Date" <= TODAY THEN
                        // ERROR('Next Valuation Date has passed. Kindly Revaluate');

                        /*
                        Loans.GET("Loan No");
                
                        IF Loans."Expected Date of Completion" = 0D THEN BEGIN
                            MemberActivities.GenerateRepaymentSchedule(Loans);
                            RSchedule.RESET;
                            RSchedule.SETRANGE("Loan No.",Loans."Loan No.");
                            IF RSchedule.FINDLAST THEN BEGIN
                                Loans."Expected Date of Completion":=RSchedule."Repayment Date";
                                Loans.MODIFY;
                            END;
                        END;
                
                        IF SecReg."Next Valuation Date" < Loans."Expected Date of Completion" THEN
                          MESSAGE('Note that the Expected Date of Loan Completion exceeds the Next Valuation Date');
                        */

                    end;

                end;

                /*
                LoanSec.RESET;
                LoanSec.SETFILTER("Outstanding Balance",'>0');
                LoanSec.SETRANGE("Collateral Reg. No.","Collateral Reg. No.");
                IF LoanSec.FIND('-') THEN BEGIN
                  LoanSec.CALCFIELDS("Outstanding Balance");
                  ERROR(Text004,LoanSec."Loan No",LoanSec."Outstanding Balance");
                END;
                */

            end;
        }
        field(50028; "Collateral Value"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50029; "SMS Sent"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50033; "Current Committed"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50034; "Application Amount Guaranteed"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50035; "Total Guarantor Commitment"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50040; "Total Loan Guarantorship"; Decimal)
        {
            CalcFormula = sum("Loan Security"."Amount Guaranteed" where("Loan No." = field("Loan No."),
                                                                       Substituted = const(false)));
            FieldClass = FlowField;
        }
        field(50041; Date; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(50042; "Defaulter Release"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50043; "Defaulter Recovered"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50044; Released; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50045; "Security Amount"; Decimal)
        {
            CalcFormula = sum("Loan Security"."Amount Guaranteed" where("Loan No." = field("Loan No."),
                                                                         "Guarantor Type" = const(Collateral)));
            FieldClass = FlowField;
        }
        field(50046; "Security Details"; Text[200])
        {
            CalcFormula = lookup("Loan Collateral Register"."Collateral Details" where("No." = field("Collateral Reg. No.")));
            FieldClass = FlowField;
            Editable = false;
        }
        field(50047; "Total Committed"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50048; "Sub. No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50049; "Def. Loan No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }

        field(50050; "Substituted Member"; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = Members;
        }
        field(50051; Picture; Blob)
        {
            DataClassification = ToBeClassified;
        }

        field(50052; Signature; Blob)
        {
            DataClassification = ToBeClassified;
        }

        field(50055; "Current Guarantor Deposits"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50056; "Old Member No."; code[20])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50057; "Collateral Details"; Text[100])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50059; "Gua. Arrears"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50060; "Gua. Employer Code"; code[20])
        {
            // DataClassification = ToBeClassified;
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup(Members."Employer Code" where("No." = field("Member No")));
        }
        field(50061; "Gua. Status"; code[20])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50062; "Gua. Loan Balance"; Decimal)
        {
            CalcFormula = sum("Credit Ledger Entry".Amount where("Member No." = field("Member No"),
                                                                "Transaction Type" = filter("Loan Disbursement" | "Principal Repayment"),
                                                                "User ID" = filter(<> ''),
                                                                Amount = filter(<> 0),
                                                                "Amount (LCY)" = filter(<> 0)));
            FieldClass = FlowField;
            Editable = false;
        }
        field(50063; "Cap Guarantorship"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50064; "Deposit Multiplier"; Decimal)
        {
            DataClassification = ToBeClassified;
        }

        field(50065; "Mobile Loan"; Boolean)
        {
            CalcFormula = lookup("Loans"."Mobile Loan" where("Loan No." = field("Loan No.")));
            FieldClass = FlowField;
            Editable = false;
        }
        field(50066; "No of Loans Gua."; Integer)
        {
            CalcFormula = count("Loan Security" where("Member No" = field("Member No")));
            FieldClass = FlowField;
            Editable = false;
        }
        field(50067; "CurrentOutstandingP"; Decimal)
        {
        }
        field(50068; "Has Existing Loan"; Boolean)
        {
        }
        field(50069; "Is Defaulter"; Boolean)
        {
        }
        field(50070; "Available Self Guarantee"; Decimal)
        {

        }
        field(50071; "Relax Checks"; Boolean)
        {
            trigger OnValidate()
            begin
                "Relaxed By" := UserId();
            end;
        }
        field(50072; "Relaxed By"; Text[100])
        {
        }
        field(50073; "Mobile No."; Code[250])
        {
        }
        field(50074; Notified; Boolean)
        {
        }


        field(50075; "Loanee No."; Code[50])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
    }

    keys
    {
        key(Key1; "Loan No.", "Account No.", "Collateral Reg. No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }

    trigger OnDelete()
    var
        ShipmentTermsTranslation: Record "Shipment Method Translation";
    begin
    end;

    var
        GenSetUp: Record "Sacco Setup";
        SelfGuaranteedA: Decimal;
        Staff_Board: Boolean;
        LoansR: Record Loans;
        Members: Record Members;
        Savings: Record "Savings Accounts";
        Employer: Record Customer;
        MemberActivities: Codeunit "Member Activities";
        LoanApp: Record Loans;
        LoanSec: Record "Loan Security";
        Loans: Record Loans;
        LoanTopUp: Record "Loan Top Up";
        SecReg: Record "Loan Collateral Register";
        SaccoSetup: Record "Sacco Setup";
        DepAmt: Decimal;
        GuaranteedInApplication: Decimal;
        Committed: Decimal;
        Available: Decimal;
        EmployerFactor: Decimal;

        DimVal: Record "Dimension Value";


    /// <summary>
    /// CalculateAvailableShares.
    /// </summary>
    /// <param name="Savings">Record "Savings Accounts".</param>
    /// <param name="DepAmt">VAR Decimal.</param>
    /// <param name="GuaranteedInApplication">VAR Decimal.</param>
    /// <param name="Committed">VAR Decimal.</param>
    /// <param name="Available">VAR Decimal.</param>
    procedure GetSelfGuaranteeCommitment(DepositAccount: Code[20]; ActiveLoan: Boolean): Decimal
    var
        Cust: Record Members;
        PFact: Record "Product Setup";
        Savings: Record "Savings Accounts";
        LRec: Record Loans;
        LoanSecurity: Record "Loan Security";
        LSecurity: Record "Loan Security";
        TopUp: Record "Loan Top Up";
        MyCommittedAmount: Decimal;
        Loans: Record Loans;
    begin

        MyCommittedAmount := 0;
        LoanSecurity.Reset;
        LoanSecurity.SetRange("Guarantor Type", LoanSecurity."guarantor type"::Guarantor);
        LoanSecurity.SetRange("Account No.", DepositAccount);
        LoanSecurity.SetRange(Substituted, false);
        //COMMENTED TO INCLUDE ALL LOANS
        /*if ActiveLoan then
            LoanSecurity.SetFilter("Outstanding Principal", '>0')
        else
            LoanSecurity.SetFilter("Outstanding Principal", '<=0');*/

        LoanSecurity.SetRange("Mobile Loan", false);
        if LoanSecurity.Find('-') then begin
            repeat
                if Loans.Get(LoanSecurity."Loan No.") then begin
                    Savings.Get(DepositAccount);

                    LoanSecurity.CalcFields("Outstanding Principal");
                    // MESSAGE('T - %1\%2', LoanSecurity."Outstanding Principal", LoanSecurity."Loan No.");
                    if ActiveLoan then begin
                        LSecurity.Reset();
                        LSecurity.SetRange("Account No.", DepositAccount);
                        if LSecurity.FindFirst() then begin

                            TopUp.Reset;
                            TopUp.SetRange("Loan No.", LSecurity."Loan No.");
                            TopUp.SetRange("Member No.", LSecurity."Member No");
                            if not TopUp.Find('-') then begin
                                if Loans."Member No." = Savings."Member No." then
                                    MyCommittedAmount += LoanSecurity."Current Committed"
                            end;
                        end;
                    end
                    else begin
                        LRec.Reset;
                        LRec.SetRange("Loan No.", LoanSecurity."Loan No.");
                        LRec.SetFilter(Status, '<>%1&<>%2', LRec.Status::Deffered, LRec.Status::Rejected);
                        LRec.SetRange(Posted, false);
                        if LRec.FindFirst then
                            if Loans."Member No." = Savings."Member No." then
                                MyCommittedAmount += LoanSecurity."Current Committed";
                    end;

                end;
            until LoanSecurity.Next = 0;
        end;

        exit(MyCommittedAmount);
    end;





    local procedure GetMobileLoanBalances(MemberNo: Code[20]) Bal: Decimal
    var
        Loans: Record Loans;
    begin
        Bal := 0;
        Loans.Reset();
        Loans.SetRange("Member No.", MemberNo);
        Loans.SetRange("Mobile Loan", true);
        Loans.SetFilter("Total Outstanding Balance", '>0');
        Loans.SetAutoCalcFields("Total Outstanding Balance");
        if Loans.FindFirst() then
            repeat
                Bal += Loans."Total Outstanding Balance";
            until Loans.Next() = 0;

        exit(bal);
    end;

    procedure PortalCalculateAvailableShares(Savings: Record "Savings Accounts"; var MultiDepAmt: Decimal; var GuaranteedInApplication: Decimal; var Committed: Decimal; var Available: Decimal; SelfGuarantee: Boolean; var AvailableSelf: Decimal; var FreeDeposits: Decimal)
    var
        LRec: Record Loans;
        LoanTopUp: Record "Loan Top Up";
        LoanG: Record "Loan Security";
        LSecurity: Record "Loan Security";
        ProductSetup: Record "Product Setup";
        EmployerMultiplier: Decimal;
        SProduct: Record "Product Setup";
        Cust: Record Members;
        GuarantorLoans: Decimal;
        CurrentLiabilityTotal: Decimal;
        TotalCommited: Decimal;
        TotalCurrentLiability: Decimal;
        SelfGuaranteeCommitment: Decimal;
        DepositsLessSelfGuarantee: Decimal;
        CommitedMobileLoan: Decimal;
        Employer: Record Customer;
        AppraisalTopUp: Record "Appraisal Top Up";
        Topupcommitment: decimal;
        SelfGuarantorshipAmount: Decimal;
    begin


        GenSetUp.Get;
        CommitedMobileLoan := 0;
        SelfGuarantorshipAmount := 0;
        SelfGuaranteeCommitment := 0;
        Topupcommitment := 0;
        AvailableSelf := 0;
        Available := 0;
        FreeDeposits := 0;
        TotalCommited := 0;


        Savings.CalcFields(Savings."Balance (LCY)");
        MultiDepAmt := Savings."Balance (LCY)";



        if GenSetUp."Guarantors Multiplier" > 0 then
            MultiDepAmt := Savings."Balance (LCY)" * GenSetUp."Guarantors Multiplier";
        //MESSAGE('%1',SelfGuarantee);

        cust.get(Savings."Member No.");

        DimVal.Reset();
        DimVal.SetRange(Code, cust."Global Dimension 2 Code");
        DimVal.SetFilter("Guarantor Multiplier", '>0');
        if DimVal.FindFirst() then begin
            MultiDepAmt := Savings."Balance (LCY)" * DimVal."Guarantor Multiplier";
        end;

        SProduct.Get(Savings."Product Type");

        GuaranteedInApplication := MemberActivities.GetMemberCommittedDeposits(Savings."No.", true);

        Committed := MemberActivities.GetMemberCommittedDeposits(Savings."No.", true); //commited to other members

        SelfGuaranteeCommitment := MemberActivities.PortalGetSelfGuaranteeCommitment(Savings."No.", true); //commited to other members

        if SelfGuarantee then
            Committed += GetMobileLoanBalances("Member No");

        TotalCommited := Committed + GuaranteedInApplication;

        if not SelfGuarantee then begin
            MultiDepAmt := (Savings."Balance (LCY)" - SelfGuaranteeCommitment) * GenSetUp."Guarantors Multiplier";
            EmployerMultiplier := 1;
            if Employer.Get(cust."Employer Code") then
                EmployerMultiplier := Employer."Guarantor Multiplier";

            MultiDepAmt := (Savings."Balance (LCY)" - SelfGuaranteeCommitment) * EmployerMultiplier;

        end;


        //MESSAGE('GuaranteedIn %1 |CommittedDeposits %2 ',GuaranteedInApplication,MemberActivities.GetMemberCommittedDeposits('0004056',TRUE));
        DepositsLessSelfGuarantee := Savings."Balance (LCY)" - SelfGuaranteeCommitment;

        if SelfGuarantee then begin
            //If you have a self guaranteed loan then use deposits with  GenSetUp."Self Guarantee %" 
            GenSetUp.TestField("Self Guarantee %");
            if Savings."Balance (LCY)" > TotalCommited then begin
                MultiDepAmt := (Savings."Balance (LCY)" - TotalCommited) * GenSetUp."Self Guarantee %" / 100;
            end else
                MultiDepAmt := 0;
        end;
        //MESSAGE('available %1',Available);
        //NEW CALCULATION
        SelfGuaranteedA := 0;
        GuarantorLoans := 0;


        LoansR.Reset;
        LoansR.SetRange("Member No.", Savings."Member No.");
        LoansR.SetFilter("Outstanding Principal", '>0');
        //LoansR.SetFilter("Loans Category-SASRA", '<>%1', LoansR."loans category-sasra"::Perfoming);
        if LoansR.FindFirst then begin
            repeat
                LoansR.CalcFields("Principal Arrears", "Outstanding Principal", "Outstanding Interest");
                GuarantorLoans += LoansR."Outstanding Principal";

            //GuarantorLoans += LoansR."Outstanding Interest" + LoansR."Outstanding Principal";
            until LoansR.Next() = 0;
        end;
        if Employer.Get(cust."Employer Code") then
            EmployerFactor := Employer."Guarantor Multiplier";

        Savings.CalcFields(Savings."Balance (LCY)", "ID No.", "Payroll/Staff No.", "Employer Code");

        LSecurity.Reset;
        LSecurity.SetRange("Guarantor Type", LSecurity."guarantor type"::Guarantor);
        LSecurity.SetRange("Account No.", Savings."No.");
        LSecurity.SetRange(Substituted, false);
        LSecurity.SetFilter("Outstanding Principal", '>0');
        LSecurity.SetRange("Self Guarantee", True);
        if LSecurity.FindFirst() then begin
            repeat
                SelfGuarantorshipAmount += LSecurity."Current Committed";

            until LSecurity.Next() = 0;
        end;


        AppraisalTopUp.Reset;
        AppraisalTopUp.Setrange("Loan No.", Rec."Loan No.");
        if AppraisalTopUp.FindFirst() then begin
            repeat
                LSecurity.Reset;
                LSecurity.SetRange("Loan No.", AppraisalTopUp."Loan Top Up");
                LSecurity.SetRange("Guarantor Type", LSecurity."guarantor type"::Guarantor);
                LSecurity.SetRange("Account No.", Savings."No.");
                LSecurity.SetRange(Substituted, false);
                LSecurity.SetFilter("Amount Guaranteed", '>0');
                LSecurity.SetRange("Self Guarantee", True);
                if LSecurity.FindFirst() then begin
                    repeat
                        Topupcommitment += LSecurity."Current Committed";
                    until LSecurity.Next() = 0;
                end;
            until AppraisalTopUp.next = 0;
        end;
        TotalCurrentLiability := 0;

        LSecurity.Reset;
        LSecurity.SetRange("Guarantor Type", LSecurity."guarantor type"::Guarantor);
        LSecurity.SetRange("Member No", Savings."Member No.");
        LSecurity.SetRange(Substituted, false);
        LSecurity.SetFilter("Outstanding Principal", '>%1', 0);
        if LSecurity.FindFirst() then begin
            repeat
                TotalCurrentLiability += LSecurity."Current Committed";
            until LSecurity.Next() = 0;
        end;


        Available := ((Savings."Balance (LCY)" - SelfGuarantorshipAmount) * EmployerFactor) - (GuaranteedInApplication);


        AvailableSelf := (Savings."Balance (LCY)" - GuaranteedInApplication - GuarantorLoans + Topupcommitment) * 0.97087;


        //"Available Self Guarantee" := ("Guarantor Deposits" - "Total Guarantor Commitment" - GuarantorLoans) * 0.97;

        //message(format(GuaranteedInApplication));
        //Message(format(Savings."Balance (LCY)"));


        FreeDeposits := Savings."Balance (LCY)" - TotalCurrentLiability;
    end;



    procedure CalculateAvailableShares(Savings: Record "Savings Accounts"; var DepAmt: Decimal; var GuaranteedInApplication: Decimal; var Committed: Decimal; var Available: Decimal)
    var
        LRec: Record Loans;
        LoanTopUp: Record "Loan Top Up";
        LoanG: Record "Loan Security";
        ProductSetup: Record "Product Setup";
        SProduct: Record "Product Setup";
        Cust: Record Members;
    begin


        GenSetUp.Get;

        Savings.CalcFields(Savings."Balance (LCY)");
        DepAmt := Savings."Balance (LCY)";



        if GenSetUp."Guarantors Multiplier" > 0 then
            DepAmt := Savings."Balance (LCY)" * GenSetUp."Guarantors Multiplier";
        //MESSAGE('%1',"Self Guarantee");

        cust.get(Savings."Member No.");

        DimVal.Reset();
        DimVal.SetRange(Code, cust."Global Dimension 2 Code");
        DimVal.SetFilter("Guarantor Multiplier", '>0');
        if DimVal.FindFirst() then begin
            DepAmt := Savings."Balance (LCY)" * DimVal."Guarantor Multiplier";
        end;

        if "Self Guarantee" then begin
            GenSetUp.TestField("Self Guarantee %");
            CalcFields("Security Amount");
            if "Security Amount" > 0 then
                DepAmt := Savings."Balance (LCY)"
            else
                DepAmt := Savings."Balance (LCY)" * GenSetUp."Self Guarantee %" / 100;
            //MESSAGE('Balanace %1 | Guarantee %2',Savings."Balance (LCY)",GenSetUp."Self Guarantee %");

        end;

        SProduct.Get(Savings."Product Type");

        GuaranteedInApplication := MemberActivities.GetMemberCommittedDeposits(Savings."No.", FALSE);
        Committed := GuaranteedInApplication + MemberActivities.GetMemberCommittedDeposits(Savings."No.", true);
        //MESSAGE('GuaranteedIn %1 |CommittedDeposits %2 ',GuaranteedInApplication,MemberActivities.GetMemberCommittedDeposits('0004056',TRUE));

        LRec.Reset;
        LRec.SetRange("Member No.", Savings."Member No.");
        LRec.SetFilter("Outstanding Principal", '>0');
        if LRec.FindFirst then begin
            repeat
                LoanG.Reset;
                LoanG.SetRange("Loan No.", LRec."Loan No.");
                LoanG.SetRange("Self Guarantee", true);
                if not LoanG.FindFirst then begin
                    LRec.CalcFields("Outstanding Principal");

                    ProductSetup.Get(LRec."Loan Product Type");
                    if LRec."Mobile Loan" then begin

                        if ProductSetup."Deposit Multiplier" > 0 then
                            Committed += ROUND(LRec."Approved Amount" / ProductSetup."Deposit Multiplier");
                    end
                    else begin
                        if SProduct."Product ID" = ProductSetup."Appraisal Product" then
                            if LRec."Approved Amount" > 0 then
                                Committed += ROUND(LRec."Loanee Guaranteed" / LRec."Approved Amount" * LRec."Outstanding Principal");
                    end;
                end;
            until LRec.Next = 0;
        end;


        //IF Savings."Member No."= '0008199' THEN
        //MESSAGE('cDepAmt %1\Committed %2',DepAmt,Committed);


        //MESSAGE('DepAmt %1\Committed %2',DepAmt,Committed);
        if "Self Guarantee" then
            Available := DepAmt else
            Available := DepAmt - Committed;
        //MESSAGE('available %1',Available);
    end;

}

