/// <summary>
/// Report Generate Monthly Advice New (ID 52188721).
/// </summary>
report 50296 "Generate Monthly Advice New"
{
    Caption = 'Generate Monthly Advice New';
    ApplicationArea = All;
    UsageCategory = Tasks;
    ProcessingOnly = true;
    dataset
    {
        dataitem(MonthlyAdviceHeader; "Monthly Advice Header")
        {
            column(ReportForNavId_1; 1)
            {
            }
            column(No; "No.")
            {
            }
            column(EmployerCode; "Employer Code")
            {
            }
            column(EmployerName; "Employer Name")
            {
            }
            column(StartDate; "Start Date")
            {
            }
            column(EndDate; "End Date")
            {
            }
            column(Description; Description)
            {
            }
            trigger onpredataItem()
            var
                myInt: Integer;
                JAdvise: Record "Masterways Advice2";
            begin
                JAdvise.Reset();
                JAdvise.DeleteAll();
            end;

            trigger OnAfterGetRecord()
            var
                myInt: Integer;
                MAdvH: Record "Monthly Advice Header";
            begin

                StartDate := "Start Date";
                EndDate := "End Date";
                NewMonthlyCheckoffAdvice("No.", "Employer Code", "Repay Mode", "Member Class");



                MAdvH.Get("No.");
                if MAdvH."Member Class" = 'C' then
                    InsertJumboAdvice("No.")
                else
                    InsertAdviceLinesClassCodes("No.");

            end;



            trigger OnPostDataItem()
            var
                myInt: Integer;
            begin

            end;
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group(GroupName)
                {
                }
            }
        }
        actions
        {
            area(processing)
            {
            }
        }
    }


    var
        Employer: Record Customer;
        StartDate: Date;
        EndDate: Date;
        Memb: Record Members;
        Loans: Record Loans;
        MemberActivities: Codeunit "Member Activities";
        SaccoActivities: Codeunit "Sacco Activities";
        AsAt: Date;
        ExpectedAmt: Decimal;
        AmtPaid: Decimal;
        DefAmount: Decimal;
        DaysInArrear: Integer;
        ArrearsDate: Date;
        RSchedule: Record "Loan Repayment Schedule";
        dWindow: Dialog;
        CurrentRecordNo: Integer;
        NoOfRecords: Integer;


    /// <summary>
    /// MonthlyCheckoffAdvice.
    /// </summary>
    /// <param name="HeaderNo">Code[20].</param>
    /// <param name="EmpCode">Code[20].</param>
    procedure MonthlyCheckoffAdvice(HeaderNo: Code[20]; EmpCode: Code[20]; RepayMode: Enum "Repay Mode Enum")
    var
        Loans: Record Loans;
        LRec: Record Loans;
        LSchedule: Record "Loan Repayment Schedule";
        LSchedule11: Record "Loan Repayment Schedule";
        LRepayProperty: Record "Loan Repayment Property";
        Employer: Record Customer;
        iEntryNo: Integer;
        SavingsAccounts: Record "Savings Accounts";
        Memb: Record Members;
        InterestAmount: Decimal;
        Mdays: Integer;
        CheckoffLoan: Boolean;
        CheckoffAdvice: Record "Monthly Advice";
        MHeader: Record "Monthly Advice Header";
        PSetup: Record "Product Setup";
        VLedger: Record "Savings Ledger Entry";
        j: Integer;

    begin

        if (Employer.Get(EmpCode)) or (EmpCode = '') then begin

            if EmpCode <> '' then
                if Employer."Advice Method" = Employer."advice method"::" " then
                    Error('Kindly Specify Employer Advice Type');

            CheckoffAdvice.Reset;
            CheckoffAdvice.SetRange("Advice Header No.", HeaderNo);
            if CheckoffAdvice.Find('-') then begin
                CheckoffAdvice.DeleteAll;
            end;

            AsAt := StartDate - 1;
            MHeader.get(HeaderNo);

        end;

        if (Employer.Get(EmpCode)) then begin

            for j := 1 to 2 do begin

                Loans.Reset;
                //Loans.SetRange("Member No.", Memb."No.");
                if EmpCode <> '' then
                    Loans.SetRange("Employer Code", EmpCode);
                if j = 1 then begin
                    Loans.SetFilter(Loans."Outstanding Principal", '<=0');
                    Loans.SetFilter("Last Principal Pay Date", '%1..%2', StartDate, EndDate);
                end
                else begin
                    Loans.SetFilter(Loans."Outstanding Principal", '>0');
                end;
                // if MHeader."Member Class" <> '' then
                Loans.SetRange("Member Class", MHeader."Member Class");
                // Loans.SetRange("Repay Mode", Loans."Repay Mode"::"Check Off");
                Loans.SetRange("Repay Mode", RepayMode);
                Loans.SetFilter("Disbursement Date", '<%1', StartDate);
                Loans.setrange("Property Recovery", false);
                If (MHeader."Advice Type" <> MHeader."Advice Type"::"External Members") then
                    if Loans.Find('-') then begin
                        dWindow.Open('Generating Advice:                  #1#########\'
                                            + 'Total Loans:              #2#########\'
                                            + 'Counter:                    #3#########\'
                                            + 'Progress:                   @4@@@@@@@@@\'
                                            + 'Press Esc to abort');


                        NoOfRecords := Loans.Count;
                        repeat
                            dWindow.Update(2, NoOfRecords);
                            dWindow.Update(1, Loans."Member Name");
                            CurrentRecordNo += 1;
                            dWindow.Update(3, CurrentRecordNo);
                            dWindow.Update(4, ROUND(CurrentRecordNo / NoOfRecords * 10000, 1));


                            Memb.Get(Loans."Member No.");

                            if (Memb."Member Status" <> Memb."Member Status"::Withdrawn) and (Memb."Member Status" <> Memb."Member Status"::Deceased) then begin


                                CheckoffLoan := false;
                                Loans.CalcFields("Schedule Interest", "Schedule Principal");
                                Loans.CalcFields("Outstanding Principal", "Outstanding Interest", "Outstanding Penalty", "Outstanding Appraisal", "Total Outstanding Balance");

                                DefAmount := 0;
                                CheckoffAdvice.Reset();
                                CheckoffAdvice.SetRange("Advice Header No.", HeaderNo);
                                CheckoffAdvice.SetRange("Loan No.", Loans."Loan No.");
                                if not checkoffAdvice.FindFirst() then begin


                                    CheckoffAdvice.Init;
                                    CheckoffAdvice."No." := iEntryNo;
                                    CheckoffAdvice."Advice Header No." := HeaderNo;
                                    CheckoffAdvice."Account No." := Loans."Member No.";
                                    CheckoffAdvice."Product Type" := Loans."Loan Product Type";
                                    CheckoffAdvice."Product Name" := Loans."Loan Product Type Name";
                                    CheckoffAdvice.Validate("Product Type");
                                    CheckoffAdvice."Loan No." := Loans."Loan No.";
                                    CheckoffAdvice."ID No." := Memb."ID No.";
                                    CheckoffAdvice."Member No." := Loans."Member No.";
                                    CheckoffAdvice."Employer Code" := Memb."Employer Code";
                                    CheckoffAdvice.Validate(CheckoffAdvice."Member No.");
                                    CheckoffAdvice.Name := Memb.Name;
                                    CheckoffAdvice."Principal Arrears" := 0;
                                    CheckoffAdvice."Schedule Balance" := Loans."Schedule Interest" + Loans."Schedule Principal";
                                    CheckoffAdvice."Property Code" := Loans."Property Code";


                                    //Loans.TestField(Repayment);
                                    if Loans."Outstanding Appraisal" > 0 then
                                        CheckoffAdvice.Appraisal := Loans."Outstanding Appraisal";

                                    if Loans."Outstanding Penalty" > 0 then
                                        CheckoffAdvice.Penalty := Loans."Outstanding Penalty";

                                    if Loans."Outstanding Interest" > 0 then
                                        CheckoffAdvice.Interest := Loans."Outstanding Interest";

                                    //check schedule
                                    LSchedule.Reset();
                                    LSchedule.SetFilter("Repayment Date", '%1..%2', StartDate, EndDate);
                                    LSchedule.SetRange("Loan No.", Loans."Loan No.");
                                    if LSchedule.FindFirst() then begin


                                        CheckoffAdvice.Principal := LSchedule."Monthly Principal";
                                        if Loans."Outstanding Interest" > 0 then
                                            CheckoffAdvice.Interest := Loans."Outstanding Interest";
                                        CheckoffAdvice.Amount := Round(LSchedule."Monthly Repayment", 1, '>');


                                        //check for overpayments of principal amount
                                        LSchedule11.Reset();
                                        LSchedule11.SetFilter("Repayment Date", '%1..%2', CalcDate('-1M', StartDate), CalcDate('-1M', EndDate));
                                        LSchedule11.SetRange("Loan No.", Loans."Loan No.");
                                        if LSchedule11.FindFirst() then begin
                                            if Loans."Outstanding Principal" < LSchedule11."Loan Balance" then begin
                                                CheckoffAdvice.Principal := LSchedule."Monthly Principal" - (LSchedule11."Loan Balance" - Loans."Outstanding Principal");
                                                CheckoffAdvice.Amount := LSchedule."Monthly Principal" - (LSchedule11."Loan Balance" - Loans."Outstanding Principal") + Loans."Outstanding Interest";
                                            end;

                                        end;


                                    end;

                                    if Loans."Adjusted Repayment" > 0 then begin
                                        CheckoffAdvice.Amount := Loans."Adjusted Repayment";
                                        CheckoffAdvice.Principal := CheckoffAdvice.Amount - CheckoffAdvice.Interest;
                                    end;

                                    if Loans."Total Outstanding Balance" < Loans.Repayment then begin
                                        CheckoffAdvice.Principal := Loans."Outstanding Principal";
                                        if Loans."Outstanding Interest" > 0 then
                                            CheckoffAdvice.Interest := Loans."Outstanding Interest";
                                        CheckoffAdvice.Amount := Loans."Total Outstanding Balance";

                                    end;


                                    CheckoffAdvice."Advice Type" := CheckoffAdvice."Advice Type"::"Loan Adjustments/Stoppage";
                                    CheckoffAdvice."Loan Period" := 0;

                                    CheckoffAdvice."Amount On" := CheckoffAdvice.Amount;
                                    CheckoffAdvice."Amount Off" := Loans."Old Repayment";

                                    CheckoffAdvice."Advice Date" := EndDate;
                                    CheckoffAdvice."Payroll No" := Memb."Payroll/Staff No.";
                                    CheckoffAdvice."Loan Balance" := Loans."Total Outstanding Balance";
                                    LSchedule.Reset();
                                    LSchedule.SetRange("Loan No.", Loans."Loan No.");
                                    LSchedule.Setfilter("Repayment Date", '>%1', EndDate);
                                    if LSchedule.FindFirst() then begin
                                        LSchedule.CalcSums("Monthly Interest");
                                        CheckoffAdvice."Loan Balance" += LSchedule."Monthly Interest";
                                    end;

                                    if Employer."Advice Method" = Employer."advice method"::Everything then
                                        CheckoffAdvice."Advice Method" := CheckoffAdvice."advice method"::Everything
                                    else
                                        if Employer."Advice Method" = Employer."advice method"::Changes then
                                            CheckoffAdvice."Advice Method" := CheckoffAdvice."advice method"::Changes;


                                    if MHeader."Loan Source" <> MHeader."Loan Source"::" " then begin

                                        PSetup.Get(Loans."Loan Product Type");
                                        if MHeader."Loan Source" = MHeader."Loan Source"::BOSA then
                                            If PSetup."Loan Source" <> PSetup."Loan Source"::BOSA then
                                                CheckoffAdvice.Amount := 0;
                                        if MHeader."Loan Source" = MHeader."Loan Source"::FOSA then
                                            If PSetup."Loan Source" <> PSetup."Loan Source"::FOSA then
                                                CheckoffAdvice.Amount := 0;
                                        if MHeader."Loan Source" = MHeader."Loan Source"::MICRO then
                                            If PSetup."Loan Source" <> PSetup."Loan Source"::MICRO then
                                                CheckoffAdvice.Amount := 0;
                                    end;

                                    if CheckoffAdvice.Amount > 0 then
                                        CheckoffAdvice.Insert;

                                end;
                            end;

                        until Loans.Next = 0;
                        dWindow.Close();

                    end;
            end;


            //     //Property Loans
            LRepayProperty.Reset();
            LRepayProperty.SetFilter(Amount, '>0');
            if LRepayProperty.FindFirst() then begin
                dWindow.Open('Generating Advice Property Loans:                  #1#########\'
                                               + 'Total Loans:              #2#########\'
                                               + 'Counter:                    #3#########\'
                                               + 'Progress:                   @4@@@@@@@@@\'
                                               + 'Press Esc to abort');
                NoOfRecords := LRepayProperty.Count;
                repeat
                    //Property Loans
                    Loans.Reset;
                    Loans.SetRange(Posted, true);
                    Loans.SetRange("Loan No.", LRepayProperty."Loan No");

                    if Loans.Find('-') then begin

                        NoOfRecords := LRepayProperty.Count;
                        dWindow.Update(2, NoOfRecords);
                        dWindow.Update(1, Loans."Member Name");
                        CurrentRecordNo += 1;
                        dWindow.Update(3, CurrentRecordNo);
                        dWindow.Update(4, ROUND(CurrentRecordNo / NoOfRecords * 10000, 1));

                        Memb.Get(Loans."Member No.");
                        Memb.SetRange("Member Class", MHeader."Member Class");
                        if (Memb."Member Status" <> Memb."Member Status"::Withdrawn) and (Memb."Member Status" <> Memb."Member Status"::Deceased) then begin


                            CheckoffLoan := false;
                            Loans.CalcFields("Schedule Interest", "Schedule Principal");
                            Loans.CalcFields("Outstanding Principal", "Outstanding Insurance", "Outstanding Interest", "Outstanding Penalty", "Outstanding Appraisal", "Total Outstanding Balance");

                            DefAmount := 0;

                            CheckoffAdvice.Init;
                            CheckoffAdvice."No." := iEntryNo;
                            CheckoffAdvice."Advice Header No." := HeaderNo;
                            CheckoffAdvice."Account No." := Loans."Member No.";
                            CheckoffAdvice."Product Type" := Loans."Loan Product Type";
                            CheckoffAdvice."Product Name" := Loans."Loan Product Type Name";
                            CheckoffAdvice.Validate("Product Type");
                            CheckoffAdvice."Loan No." := Loans."Loan No.";
                            CheckoffAdvice."ID No." := Memb."ID No.";
                            CheckoffAdvice."Member No." := Loans."Member No.";
                            CheckoffAdvice."Employer Code" := Memb."Employer Code";
                            CheckoffAdvice.Validate(CheckoffAdvice."Member No.");
                            CheckoffAdvice.Name := Memb.Name;
                            CheckoffAdvice."Principal Arrears" := 0;
                            CheckoffAdvice."Sort Order" := CheckoffAdvice."Member No." + '-01-P';
                            CheckoffAdvice."Property Code" := LRepayProperty."Property Code";

                            //Loans.TestField(Repayment);
                            if LRepayProperty."Pays Insurance" then
                                if Loans."Outstanding Insurance" > 0 then
                                    CheckoffAdvice."Outstanding Insurance" := Loans."Outstanding Insurance";

                            if Loans."Outstanding Appraisal" > 0 then
                                CheckoffAdvice.Appraisal := Loans."Outstanding Appraisal";

                            if Loans."Outstanding Penalty" > 0 then
                                CheckoffAdvice.Penalty := Loans."Outstanding Penalty";

                            if Loans."Outstanding Interest" > 0 then
                                CheckoffAdvice.Interest := Loans."Outstanding Interest";


                            CheckoffAdvice."Interest Arrears" := SaccoActivities.GetInterestArrearsPerDate(Loans."Loan No.", CalcDate('-CM', MHeader."Start Date"), Today);
                            CheckoffAdvice."Principal Arrears" := SaccoActivities.GetPrincipalArrearsPerDate(Loans."Loan No.", CalcDate('-CM', MHeader."Start Date"), Today);

                            // CheckoffAdvice.Principal := Loans."Loan Principle Repayment";
                            // CheckoffAdvice.Interest := Loans."Loan Interest Repayment";
                            // CheckoffAdvice.Amount := Round(Loans.Repayment, 1, '>');

                            //check schedule
                            LSchedule.Reset();
                            LSchedule.SetFilter("Repayment Date", '%1..%2', StartDate, EndDate);
                            LSchedule.SetRange("Loan No.", Loans."Loan No.");
                            if LSchedule.FindFirst() then begin


                                CheckoffAdvice.Principal := LSchedule."Monthly Principal"; //Loans."Loan Principle Repayment";
                                if Loans."Outstanding Interest" > 0 then
                                    CheckoffAdvice.Interest := Loans."Outstanding Interest"; //Loans."Loan Interest Repayment";
                                CheckoffAdvice.Amount := Round(LSchedule."Monthly Repayment", 1, '>');


                                //check for overpayments of principal amount
                                LSchedule11.Reset();
                                LSchedule11.SetFilter("Repayment Date", '%1..%2', CalcDate('-1M', StartDate), CalcDate('-1M', EndDate));
                                LSchedule11.SetRange("Loan No.", Loans."Loan No.");
                                if LSchedule11.FindFirst() then begin
                                    if Loans."Outstanding Principal" < LSchedule11."Loan Balance" then begin
                                        CheckoffAdvice.Principal := LSchedule."Monthly Principal" - (LSchedule11."Loan Balance" - Loans."Outstanding Principal");
                                        CheckoffAdvice.Amount := Loans."Outstanding Interest";

                                    end;

                                end;
                            end;

                            if Loans."Adjusted Repayment" > 0 then begin
                                CheckoffAdvice.Amount := Loans."Adjusted Repayment";
                                CheckoffAdvice.Principal := CheckoffAdvice.Amount - CheckoffAdvice.Interest;
                            end;


                            CheckoffAdvice."Advice Type" := CheckoffAdvice."Advice Type"::"New Loans";
                            CheckoffAdvice."Loan Period" := Loans.Installments;

                            //check schedule
                            LSchedule.Reset();
                            LSchedule.SetFilter("Repayment Date", '%1..%2', StartDate, EndDate);
                            LSchedule.SetRange("Loan No.", Loans."Loan No.");
                            if LSchedule.FindFirst() then begin

                                CheckoffAdvice.Principal := LSchedule."Monthly Principal" * LRepayProperty."Distribution %" / 100;
                                if Loans."Outstanding Interest" > 0 then
                                    CheckoffAdvice.Interest := Loans."Outstanding Interest" * LRepayProperty."Distribution %" / 100;
                                //Loans."Loan Interest Repayment";
                                CheckoffAdvice.Amount := Loans.Repayment * LRepayProperty."Distribution %" / 100;

                                //check for overpayments of principal amount
                                LSchedule11.Reset();
                                LSchedule11.SetFilter("Repayment Date", '%1..%2', CalcDate('-1M', StartDate), CalcDate('-1M', EndDate));
                                LSchedule11.SetRange("Loan No.", Loans."Loan No.");
                                if LSchedule11.FindFirst() then begin
                                    if Loans."Outstanding Principal" < LSchedule11."Loan Balance" then CheckoffAdvice.Principal := (LSchedule."Monthly Principal" - (LSchedule11."Loan Balance" - Loans."Outstanding Principal")) * LRepayProperty."Distribution %" / 100;

                                end;

                            end;



                            CheckoffAdvice."Amount On" := CheckoffAdvice.Amount + CheckoffAdvice."Outstanding Insurance";
                            CheckoffAdvice."Amount Off" := 0;

                            CheckoffAdvice."Advice Date" := EndDate;
                            CheckoffAdvice."Payroll No" := Memb."Payroll/Staff No.";
                            CheckoffAdvice."Loan Balance" := Loans."Total Outstanding Balance";
                            LSchedule.Reset();
                            LSchedule.SetRange("Loan No.", Loans."Loan No.");
                            LSchedule.Setfilter("Repayment Date", '>%1', EndDate);
                            if LSchedule.FindFirst() then begin
                                LSchedule.CalcSums("Monthly Interest");
                                CheckoffAdvice."Loan Balance" += LSchedule."Monthly Interest";
                            end;

                            if Employer."Advice Method" = Employer."advice method"::Everything then
                                CheckoffAdvice."Advice Method" := CheckoffAdvice."advice method"::Everything
                            else
                                if Employer."Advice Method" = Employer."advice method"::Changes then
                                    CheckoffAdvice."Advice Method" := CheckoffAdvice."advice method"::Changes;


                            if MHeader."Loan Source" <> MHeader."Loan Source"::" " then begin

                                PSetup.Get(Loans."Loan Product Type");
                                if MHeader."Loan Source" = MHeader."Loan Source"::BOSA then
                                    If PSetup."Loan Source" <> PSetup."Loan Source"::BOSA then
                                        CheckoffAdvice.Amount := 0;
                                if MHeader."Loan Source" = MHeader."Loan Source"::FOSA then
                                    If PSetup."Loan Source" <> PSetup."Loan Source"::FOSA then
                                        CheckoffAdvice.Amount := 0;
                                if MHeader."Loan Source" = MHeader."Loan Source"::MICRO then
                                    If PSetup."Loan Source" <> PSetup."Loan Source"::MICRO then
                                        CheckoffAdvice.Amount := 0;
                            end;

                            if CheckoffAdvice.Amount > 0 then
                                if CheckoffAdvice.Principal > 0 then
                                    CheckoffAdvice.Insert;


                        end;
                    end;
                until LRepayProperty.Next() = 0;
            end;

        end;



        If (MHeader."Advice Type" = MHeader."Advice Type"::"New Savings") or
        (MHeader."Advice Type" = MHeader."Advice Type"::"Savings Adjustments") or
        (MHeader."Advice Type" = MHeader."Advice Type"::"Savings Balance Adjustments") or
         (MHeader."Advice Type" = MHeader."Advice Type"::"Full Advice") then begin


            MRC.Reset();
            MRC.SetRange(code, MHeader."Member Class");
            MRC.SetRange("Is Client", false);
            if MRC.FindFirst() then begin

                MClass.Reset();
                MClass.SetRange("Member Class", MRC.code);
                if MClass.FindFirst() then begin
                    repeat

                        if Memb.Get(MClass."Member No.") then
                            if (Memb."Member Status" <> Memb."Member Status"::Withdrawn) and (Memb."Member Status" <> Memb."Member Status"::Deceased) then begin


                                if MClass.Benevolent > 0 then begin
                                    SavingsAccounts.Reset();
                                    SavingsAccounts.SetRange("Member No.", MClass."Member No.");
                                    SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Benevolent Fund");
                                    if SavingsAccounts.FindFirst() then begin
                                        InsertAdviceLines(MClass."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", MClass.Benevolent, '');

                                    end;

                                end;
                                if MClass."Share Capital" > 0 then begin
                                    SavingsAccounts.Reset();
                                    SavingsAccounts.SetRange("Member No.", MClass."Member No.");
                                    SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Share Capital");
                                    if SavingsAccounts.FindFirst() then begin
                                        InsertAdviceLines(MClass."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", MClass."Share Capital", '');

                                    end;

                                end;
                                if MClass."Deposit Contribution" > 0 then begin
                                    SavingsAccounts.Reset();
                                    SavingsAccounts.SetRange("Member No.", MClass."Member No.");
                                    SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Deposit Contribution");
                                    if SavingsAccounts.FindFirst() then begin
                                        InsertAdviceLines(MClass."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", MClass."Deposit Contribution", '');

                                    end;

                                end;
                                if MClass."Registration Fee" > 0 then begin
                                    SavingsAccounts.Reset();
                                    SavingsAccounts.SetRange("Member No.", MClass."Member No.");
                                    SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Registration Fee");
                                    if SavingsAccounts.FindFirst() then begin
                                        InsertAdviceLines(MClass."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", MClass."Registration Fee", '');

                                    end;

                                end;
                                if MClass."Inua Savings" > 0 then begin
                                    SavingsAccounts.Reset();
                                    SavingsAccounts.SetRange("Member No.", MClass."Member No.");
                                    SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::Business);
                                    if SavingsAccounts.FindFirst() then begin
                                        InsertAdviceLines(MClass."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", MClass."Inua Savings", '');

                                    end;

                                end;
                                if MClass.NHIF > 0 then begin
                                    SavingsAccounts.Reset();
                                    SavingsAccounts.SetRange("Member No.", MClass."Member No.");
                                    SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::Health);
                                    if SavingsAccounts.FindFirst() then begin
                                        InsertAdviceLines(MClass."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", MClass.NHIF, '');

                                    end;

                                end;

                            end;

                    until Mclass.Next() = 0;
                end;
            end else begin
                PCodes.Reset();
                PCodes.SetCurrentKey("Property Code");
                PCodes.SetAscending("Property Code", true);
                if PCodes.FindFirst() then begin
                    repeat

                        if Memb.Get(PCodes."Member No.") then
                            if (Memb."Member Status" <> Memb."Member Status"::Withdrawn) and (Memb."Member Status" <> Memb."Member Status"::Deceased) then begin


                                if PCodes.Benevolent > 0 then begin
                                    SavingsAccounts.Reset();
                                    SavingsAccounts.SetRange("Member No.", PCodes."Member No.");
                                    SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Benevolent Fund");
                                    if SavingsAccounts.FindFirst() then begin
                                        InsertAdviceLines(PCodes."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", PCodes.Benevolent, PCodes."Property Code");

                                    end;

                                end;
                                if PCodes."Share Capital" > 0 then begin
                                    SavingsAccounts.Reset();
                                    SavingsAccounts.SetRange("Member No.", PCodes."Member No.");
                                    SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Share Capital");
                                    if SavingsAccounts.FindFirst() then begin
                                        InsertAdviceLines(PCodes."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", PCodes."Share Capital", PCodes."Property Code");

                                    end;

                                end;
                                if PCodes."Deposit Contribution" > 0 then begin
                                    SavingsAccounts.Reset();
                                    SavingsAccounts.SetRange("Member No.", PCodes."Member No.");
                                    SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Deposit Contribution");
                                    if SavingsAccounts.FindFirst() then begin
                                        InsertAdviceLines(PCodes."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", PCodes."Deposit Contribution", PCodes."Property Code");

                                    end;

                                end;
                                if PCodes."Registration Fee" > 0 then begin
                                    SavingsAccounts.Reset();
                                    SavingsAccounts.SetRange("Member No.", PCodes."Member No.");
                                    SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Registration Fee");
                                    if SavingsAccounts.FindFirst() then begin
                                        InsertAdviceLines(PCodes."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", PCodes."Registration Fee", PCodes."Property Code");

                                    end;

                                end;
                                if PCodes."Inua Savings" > 0 then begin
                                    SavingsAccounts.Reset();
                                    SavingsAccounts.SetRange("Member No.", PCodes."Member No.");
                                    SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::Business);
                                    if SavingsAccounts.FindFirst() then begin
                                        InsertAdviceLines(PCodes."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", PCodes."Inua Savings", PCodes."Property Code");

                                    end;

                                end;
                                if PCodes.NHIF > 0 then begin
                                    SavingsAccounts.Reset();
                                    SavingsAccounts.SetRange("Member No.", PCodes."Member No.");
                                    SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::Health);
                                    if SavingsAccounts.FindFirst() then begin
                                        InsertAdviceLines(PCodes."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", PCodes.NHIF, PCodes."Property Code");

                                    end;

                                end;

                            end;

                    until PCodes.Next() = 0;

                end;

            end;

        end;
    end;


    procedure NewMonthlyCheckoffAdvice(HeaderNo: Code[20]; EmpCode: Code[20]; RepayMode: Enum "Repay Mode Enum"; ClassCode: Code[20])
    var
        Loans: Record Loans;
        LRec: Record Loans;
        LSchedule: Record "Loan Repayment Schedule";
        LSchedule11: Record "Loan Repayment Schedule";
        LRepayProperty: Record "Loan Repayment Property";
        Employer: Record Customer;
        iEntryNo: Integer;
        SavingsAccounts: Record "Savings Accounts";
        Memb: Record Members;
        InterestAmount: Decimal;
        Mdays: Integer;
        CheckoffLoan: Boolean;
        CheckoffAdvice: Record "Monthly Advice";
        MHeader: Record "Monthly Advice Header";
        PSetup: Record "Product Setup";
        VLedger: Record "Savings Ledger Entry";
        j: Integer;
        MemberClass: Record "Member Class";
        MemberProperty: Record "Member Property Codes";

    begin

        if (Employer.Get(EmpCode)) or (EmpCode = '') then begin

            if EmpCode <> '' then
                if Employer."Advice Method" = Employer."advice method"::" " then
                    Error('Kindly Specify Employer Advice Type');

            CheckoffAdvice.Reset;
            CheckoffAdvice.SetRange("Advice Header No.", HeaderNo);
            if CheckoffAdvice.Find('-') then begin
                CheckoffAdvice.DeleteAll;
            end;

            AsAt := StartDate - 1;
            MHeader.get(HeaderNo);

        end;

        if (Employer.Get(EmpCode)) then begin

            MRC.get(ClassCode);

            Memb.Reset();
            Memb.SetRange("Employer Code", EmpCode);
            // Memb.SetRange("No.", '00165');
            if Memb.FindFirst() then begin
                dWindow.Open('Generating Advice:                  #1#########\'
                                    + 'Total Members:             #2#########\'
                                    + 'Counter:                    #3#########\'
                                    + 'Progress:                   @4@@@@@@@@@\'
                                    + 'Press Esc to abort');


                NoOfRecords := Memb.Count;
                repeat
                    dWindow.Update(2, NoOfRecords);
                    dWindow.Update(1, Memb."Name");
                    CurrentRecordNo += 1;
                    dWindow.Update(3, CurrentRecordNo);
                    dWindow.Update(4, ROUND(CurrentRecordNo / NoOfRecords * 10000, 1));


                    //165
                    if MRC."Is Client" then begin
                        PCodes.Reset();
                        PCodes.SetRange("Member No.", Memb."No.");
                        if PCodes.FindFirst() then begin
                            repeat
                                if (Memb."Member Status" <> Memb."Member Status"::Withdrawn) and (Memb."Member Status" <> Memb."Member Status"::Deceased) then begin


                                    if PCodes.Benevolent > 0 then begin
                                        SavingsAccounts.Reset();
                                        SavingsAccounts.SetRange("Member No.", PCodes."Member No.");
                                        SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Benevolent Fund");
                                        if SavingsAccounts.FindFirst() then begin
                                            InsertAdviceLines(PCodes."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", PCodes.Benevolent, PCodes."Property Code");

                                        end;

                                    end;
                                    if PCodes."Share Capital" > 0 then begin
                                        SavingsAccounts.Reset();
                                        SavingsAccounts.SetRange("Member No.", PCodes."Member No.");
                                        SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Share Capital");
                                        if SavingsAccounts.FindFirst() then begin
                                            InsertAdviceLines(PCodes."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", PCodes."Share Capital", PCodes."Property Code");

                                        end;

                                    end;
                                    if PCodes."Deposit Contribution" > 0 then begin
                                        SavingsAccounts.Reset();
                                        SavingsAccounts.SetRange("Member No.", PCodes."Member No.");
                                        SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Deposit Contribution");
                                        if SavingsAccounts.FindFirst() then begin
                                            InsertAdviceLines(PCodes."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", PCodes."Deposit Contribution", PCodes."Property Code");

                                        end;

                                    end;
                                    if PCodes."Registration Fee" > 0 then begin
                                        SavingsAccounts.Reset();
                                        SavingsAccounts.SetRange("Member No.", PCodes."Member No.");
                                        SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Registration Fee");
                                        if SavingsAccounts.FindFirst() then begin
                                            InsertAdviceLines(PCodes."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", PCodes."Registration Fee", PCodes."Property Code");

                                        end;

                                    end;
                                    if PCodes."Inua Savings" > 0 then begin
                                        SavingsAccounts.Reset();
                                        SavingsAccounts.SetRange("Member No.", PCodes."Member No.");
                                        SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::Business);
                                        if SavingsAccounts.FindFirst() then begin
                                            InsertAdviceLines(PCodes."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", PCodes."Inua Savings", PCodes."Property Code");

                                        end;

                                    end;
                                    if PCodes."Junior Savings" > 0 then begin
                                        SavingsAccounts.Reset();
                                        SavingsAccounts.SetRange("Member No.", PCodes."Member No.");
                                        SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Junior Savings");
                                        if SavingsAccounts.FindFirst() then begin
                                            InsertAdviceLines(PCodes."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", PCodes."Junior Savings", PCodes."Property Code");

                                        end;

                                    end;
                                    if PCodes.NHIF > 0 then begin
                                        SavingsAccounts.Reset();
                                        SavingsAccounts.SetRange("Member No.", PCodes."Member No.");
                                        SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::Health);
                                        if SavingsAccounts.FindFirst() then begin
                                            InsertAdviceLines(PCodes."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", PCodes.NHIF, PCodes."Property Code");

                                        end;

                                    end;
                                    if PCodes."Junior Savings" > 0 then begin
                                        SavingsAccounts.Reset();
                                        SavingsAccounts.SetRange("Member No.", PCodes."Member No.");
                                        SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Junior Savings");
                                        if SavingsAccounts.FindFirst() then begin
                                            InsertAdviceLines(PCodes."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", PCodes."Junior Savings", PCodes."Property Code");

                                        end;

                                    end;



                                    //Property Loans
                                    Loans.Reset;
                                    Loans.SetRange("Member Class", ClassCode);
                                    Loans.SetRange("Member No.", Memb."No.");
                                    Loans.Setfilter("Outstanding Principal", '>0');
                                    Loans.SetRange("Repay Mode", RepayMode);
                                    if not Memb."Checkoff Exempt" then
                                        if Loans.FindFirst() then begin
                                            repeat

                                                Loans.CalcFields("Schedule Interest", "Schedule Principal");
                                                Loans.CalcFields("Outstanding Principal", "Outstanding Insurance", "Outstanding Interest", "Outstanding Penalty", "Outstanding Appraisal", "Total Outstanding Balance");
                                                if Loans."Outstanding Interest" < 0 then
                                                    Loans."Outstanding Interest" := 0;
                                                LRepayProperty.Reset();
                                                LRepayProperty.SetRange("Loan No", Loans."Loan No.");
                                                if LRepayProperty.FindFirst() then begin
                                                    repeat

                                                        CheckoffAdvice.Init;
                                                        CheckoffAdvice."No." := iEntryNo;
                                                        CheckoffAdvice."Advice Header No." := HeaderNo;
                                                        CheckoffAdvice."Account No." := Loans."Member No.";
                                                        CheckoffAdvice."Product Type" := Loans."Loan Product Type";
                                                        CheckoffAdvice."Product Name" := Loans."Loan Product Type Name";
                                                        CheckoffAdvice.Validate("Product Type");
                                                        CheckoffAdvice."Loan No." := Loans."Loan No.";
                                                        CheckoffAdvice."ID No." := Memb."ID No.";
                                                        CheckoffAdvice."Member No." := Loans."Member No.";
                                                        CheckoffAdvice."Employer Code" := Memb."Employer Code";
                                                        CheckoffAdvice.Validate(CheckoffAdvice."Member No.");
                                                        CheckoffAdvice.Name := Memb.Name;
                                                        CheckoffAdvice."Principal Arrears" := 0;
                                                        CheckoffAdvice."Sort Order" := CheckoffAdvice."Member No." + '-01-P';
                                                        CheckoffAdvice."Property Code" := LRepayProperty."Property Code";
                                                        CheckoffAdvice."Advice Type" := CheckoffAdvice."Advice Type"::"New Loans";
                                                        CheckoffAdvice."Loan Period" := Loans.Installments;
                                                        //Loans.TestField(Repayment);
                                                        if PCodes."Pays Insurance" then
                                                            CheckoffAdvice."Outstanding Insurance" := Loans."Outstanding Insurance";

                                                        if Loans."Outstanding Appraisal" > 0 then
                                                            CheckoffAdvice.Appraisal := Loans."Outstanding Appraisal";

                                                        if Loans."Outstanding Penalty" > 0 then
                                                            CheckoffAdvice.Penalty := Loans."Outstanding Penalty";

                                                        if Loans."Outstanding Interest" > 0 then begin
                                                            if LRepayProperty.Amount > Loans."Outstanding Interest" then
                                                                CheckoffAdvice.Interest := Round((Loans."Outstanding Interest" * LRepayProperty."Distribution %" / 100), 1, '>')
                                                            else
                                                                CheckoffAdvice.Interest := Round((LRepayProperty.Amount * LRepayProperty."Distribution %" / 100), 1, '>');
                                                        end;


                                                        if LRepayProperty."Interest Amount" > 0 then CheckoffAdvice.Interest := Round(LRepayProperty."Interest Amount", 1, '>');
                                                        // CheckoffAdvice."Interest Arrears" := SaccoActivities.GetInterestArrearsPerDate(Loans."Loan No.", CalcDate('-CM', MHeader."Start Date"), Today);
                                                        // CheckoffAdvice."Principal Arrears" := SaccoActivities.GetPrincipalArrearsPerDate(Loans."Loan No.", CalcDate('-CM', MHeader."Start Date"), Today);

                                                        if LRepayProperty."Stop Interest Advice" then CheckoffAdvice.Interest := 0;

                                                        CheckoffAdvice.Principal := Round((LRepayProperty.Amount - CheckoffAdvice.Interest), 1, '>');

                                                        if Loans."Outstanding Principal" < CheckoffAdvice.Principal then
                                                            CheckoffAdvice.Principal := Loans."Outstanding Principal";
                                                        if Loans."Outstanding Interest" < CheckoffAdvice.Interest then
                                                            CheckoffAdvice.Interest := Loans."Outstanding Interest";

                                                        CheckoffAdvice.Amount := CheckoffAdvice.Principal + CheckoffAdvice.Interest + CheckoffAdvice."Outstanding Insurance";


                                                        CheckoffAdvice."Amount On" := CheckoffAdvice.Amount;
                                                        CheckoffAdvice."Amount Off" := 0;

                                                        CheckoffAdvice."Advice Date" := EndDate;
                                                        CheckoffAdvice."Payroll No" := Memb."Payroll/Staff No.";
                                                        CheckoffAdvice."Loan Balance" := Loans."Total Outstanding Balance";

                                                        LSchedule.Reset();
                                                        LSchedule.SetRange("Loan No.", Loans."Loan No.");
                                                        LSchedule.Setfilter("Repayment Date", '>%1', EndDate);
                                                        if LSchedule.FindFirst() then begin
                                                            LSchedule.CalcSums("Monthly Interest");
                                                            CheckoffAdvice."Loan Balance" += LSchedule."Monthly Interest";
                                                        end;

                                                        if Employer."Advice Method" = Employer."advice method"::Everything then
                                                            CheckoffAdvice."Advice Method" := CheckoffAdvice."advice method"::Everything
                                                        else
                                                            if Employer."Advice Method" = Employer."advice method"::Changes then
                                                                CheckoffAdvice."Advice Method" := CheckoffAdvice."advice method"::Changes;



                                                        if CheckoffAdvice.Amount > 0 then CheckoffAdvice.Insert;

                                                    until LRepayProperty.Next() = 0;
                                                end;
                                            Until Loans.Next() = 0;
                                        end;

                                end;
                            until PCodes.Next() = 0;
                        end;

                    end
                    else begin

                        MClass.Reset();
                        MClass.SetRange("Member Class", ClassCode);
                        MClass.SetRange("Member No.", Memb."No.");
                        if MClass.FindFirst() then begin
                            repeat

                                if not Memb."Checkoff Exempt" then
                                    if (Memb."Member Status" <> Memb."Member Status"::Withdrawn) and (Memb."Member Status" <> Memb."Member Status"::Deceased) then begin


                                        if MClass.Benevolent > 0 then begin
                                            SavingsAccounts.Reset();
                                            SavingsAccounts.SetRange("Member No.", MClass."Member No.");
                                            SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Benevolent Fund");
                                            if SavingsAccounts.FindFirst() then begin
                                                InsertAdviceLines(MClass."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", MClass.Benevolent, '');

                                            end;

                                        end;
                                        if MClass."Share Capital" > 0 then begin
                                            SavingsAccounts.Reset();
                                            SavingsAccounts.SetRange("Member No.", MClass."Member No.");
                                            SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Share Capital");
                                            if SavingsAccounts.FindFirst() then begin
                                                InsertAdviceLines(MClass."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", MClass."Share Capital", '');

                                            end;

                                        end;
                                        if MClass."Deposit Contribution" > 0 then begin
                                            SavingsAccounts.Reset();
                                            SavingsAccounts.SetRange("Member No.", MClass."Member No.");
                                            SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Deposit Contribution");
                                            if SavingsAccounts.FindFirst() then begin
                                                InsertAdviceLines(MClass."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", MClass."Deposit Contribution", '');

                                            end;

                                        end;
                                        if MClass."Registration Fee" > 0 then begin
                                            SavingsAccounts.Reset();
                                            SavingsAccounts.SetRange("Member No.", MClass."Member No.");
                                            SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Registration Fee");
                                            if SavingsAccounts.FindFirst() then begin
                                                InsertAdviceLines(MClass."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", MClass."Registration Fee", '');

                                            end;

                                        end;
                                        if MClass."Inua Savings" > 0 then begin
                                            SavingsAccounts.Reset();
                                            SavingsAccounts.SetRange("Member No.", MClass."Member No.");
                                            SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::Business);
                                            if SavingsAccounts.FindFirst() then begin
                                                InsertAdviceLines(MClass."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", MClass."Inua Savings", '');

                                            end;

                                        end;
                                        if MClass.NHIF > 0 then begin
                                            SavingsAccounts.Reset();
                                            SavingsAccounts.SetRange("Member No.", MClass."Member No.");
                                            SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::Health);
                                            if SavingsAccounts.FindFirst() then begin
                                                InsertAdviceLines(MClass."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", MClass.NHIF, '');

                                            end;

                                        end;
                                        if MClass."Junior Savings" > 0 then begin
                                            SavingsAccounts.Reset();
                                            SavingsAccounts.SetRange("Member No.", MClass."Member No.");
                                            SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Junior Savings");
                                            if SavingsAccounts.FindFirst() then begin
                                                InsertAdviceLines(MClass."Member No.", MHeader."No.", SavingsAccounts."No.", SavingsAccounts."Product Type", SavingsAccounts."Product Name", MClass."Junior Savings", '');

                                            end;

                                        end;

                                        Loans.Reset;
                                        Loans.SetRange("Member Class", ClassCode);
                                        Loans.SetRange("Member No.", Memb."No.");
                                        Loans.Setfilter("Outstanding Principal", '>0');
                                        Loans.SetRange("Repay Mode", RepayMode);
                                        if Loans.Find('-') then begin
                                            repeat

                                                Loans.CalcFields("Schedule Interest", "Schedule Principal");
                                                Loans.CalcFields("Outstanding Principal", "Outstanding Insurance", "Outstanding Interest", "Outstanding Penalty", "Outstanding Appraisal", "Total Outstanding Balance");


                                                CheckoffAdvice.Init;
                                                CheckoffAdvice."No." := iEntryNo;
                                                CheckoffAdvice."Advice Header No." := HeaderNo;
                                                CheckoffAdvice."Account No." := Loans."Member No.";
                                                CheckoffAdvice."Product Type" := Loans."Loan Product Type";
                                                CheckoffAdvice."Product Name" := Loans."Loan Product Type Name";
                                                CheckoffAdvice.Validate("Product Type");
                                                CheckoffAdvice."Loan No." := Loans."Loan No.";
                                                CheckoffAdvice."ID No." := Memb."ID No.";
                                                CheckoffAdvice."Member No." := Loans."Member No.";
                                                CheckoffAdvice."Employer Code" := Memb."Employer Code";
                                                CheckoffAdvice.Validate(CheckoffAdvice."Member No.");
                                                CheckoffAdvice.Name := Memb.Name;
                                                CheckoffAdvice."Principal Arrears" := 0;
                                                CheckoffAdvice."Sort Order" := CheckoffAdvice."Member No.";
                                                CheckoffAdvice."Property Code" := '';

                                                //Loans.TestField(Repayment);
                                                if Loans."Outstanding Insurance" > 0 then
                                                    CheckoffAdvice."Outstanding Insurance" := Loans."Outstanding Insurance";

                                                if Loans."Outstanding Appraisal" > 0 then
                                                    CheckoffAdvice.Appraisal := Loans."Outstanding Appraisal";

                                                if Loans."Outstanding Penalty" > 0 then
                                                    CheckoffAdvice.Penalty := Loans."Outstanding Penalty";

                                                // if Loans."Outstanding Interest" > 0 then
                                                //     CheckoffAdvice.Interest := Loans."Outstanding Interest";


                                                CheckoffAdvice."Interest Arrears" := SaccoActivities.GetInterestArrearsPerDate(Loans."Loan No.", CalcDate('-CM', MHeader."Start Date"), Today);
                                                CheckoffAdvice."Principal Arrears" := SaccoActivities.GetPrincipalArrearsPerDate(Loans."Loan No.", CalcDate('-CM', MHeader."Start Date"), Today);

                                                // CheckoffAdvice.Principal := Loans."Loan Principle Repayment";
                                                // CheckoffAdvice.Interest := Loans."Loan Interest Repayment";
                                                // CheckoffAdvice.Amount := Round(Loans.Repayment, 1, '>');

                                                //check schedule
                                                LSchedule.Reset();
                                                LSchedule.SetFilter("Repayment Date", '%1..%2', StartDate, EndDate);
                                                LSchedule.SetRange("Loan No.", Loans."Loan No.");
                                                if LSchedule.FindFirst() then begin


                                                    CheckoffAdvice.Principal := Round((LSchedule."Monthly Principal"), 1, '>'); //Loans."Loan Principle Repayment";


                                                    //check for overpayments of principal amount
                                                    /*LSchedule11.Reset();
                                                    LSchedule11.SetFilter("Repayment Date", '%1..%2', CalcDate('-1M', StartDate), CalcDate('-1M', EndDate));
                                                    LSchedule11.SetRange("Loan No.", Loans."Loan No.");
                                                    if LSchedule11.FindFirst() then begin
                                                        if Loans."Outstanding Principal" < LSchedule11."Loan Balance" then begin
                                                            CheckoffAdvice.Principal := LSchedule."Monthly Principal" - (LSchedule11."Loan Balance" - Loans."Outstanding Principal");
                                                        end;

                                                    end;*/
                                                end;
                                                CheckoffAdvice.Interest := Round(Loans."Outstanding Interest", 1, '>');
                                                if Loans."Stop Interest Advice" then CheckoffAdvice.Interest := 0;

                                                if Loans."Interest Checkoff Amount" > 0 then CheckoffAdvice.Interest := Round(Loans."Interest Checkoff Amount", 1, '>');
                                                if Loans."Adj. Checkoff Amount" > 0 then begin
                                                    CheckoffAdvice.Principal := Round((Loans."Adj. Checkoff Amount" - CheckoffAdvice.Interest), 1, '>');
                                                end;


                                                if Loans."Adjusted Repayment" > 0 then begin
                                                    CheckoffAdvice.Principal := Round((loans."Adj. Checkoff Amount" - CheckoffAdvice.Interest), 1, '>');
                                                end;

                                                if Loans."Outstanding Principal" < CheckoffAdvice.Principal then
                                                    CheckoffAdvice.Principal := Loans."Outstanding Principal";
                                                if Loans."Outstanding Interest" < CheckoffAdvice.Interest then
                                                    CheckoffAdvice.Interest := Loans."Outstanding Interest";

                                                CheckoffAdvice.Amount := CheckoffAdvice.Principal + CheckoffAdvice.Interest + CheckoffAdvice."Outstanding Insurance";

                                                CheckoffAdvice."Advice Type" := CheckoffAdvice."Advice Type"::"New Loans";
                                                CheckoffAdvice."Loan Period" := Loans.Installments;


                                                CheckoffAdvice."Amount On" := CheckoffAdvice.Amount;
                                                CheckoffAdvice."Amount Off" := 0;

                                                CheckoffAdvice."Advice Date" := EndDate;
                                                CheckoffAdvice."Payroll No" := Memb."Payroll/Staff No.";
                                                CheckoffAdvice."Loan Balance" := Loans."Total Outstanding Balance";
                                                LSchedule.Reset();
                                                LSchedule.SetRange("Loan No.", Loans."Loan No.");
                                                LSchedule.Setfilter("Repayment Date", '>%1', EndDate);
                                                if LSchedule.FindFirst() then begin
                                                    LSchedule.CalcSums("Monthly Interest");
                                                    CheckoffAdvice."Loan Balance" += LSchedule."Monthly Interest";
                                                end;

                                                if Employer."Advice Method" = Employer."advice method"::Everything then
                                                    CheckoffAdvice."Advice Method" := CheckoffAdvice."advice method"::Everything
                                                else
                                                    if Employer."Advice Method" = Employer."advice method"::Changes then
                                                        CheckoffAdvice."Advice Method" := CheckoffAdvice."advice method"::Changes;

                                                if CheckoffAdvice.Amount > 0 then
                                                    CheckoffAdvice.Insert;

                                            Until Loans.Next() = 0;
                                        end;

                                    end;

                            until Mclass.Next() = 0;
                        end;

                    end;
                until Memb.Next() = 0;

                dWindow.Close();
            end;


        end;


    end;

    procedure InsertAdviceLines(MemberNo: code[20]; HeaderNo: code[20]; AccNo: code[50]; productType: code[20]; ProductName: Text[50]; Amount: Decimal; PropCode: code[20])
    var
        CheckoffAdvice: Record "Monthly Advice";
        SavingsAccounts: Record "Savings Accounts";
        MHeader: Record "Monthly Checkoff Header";
        Memb: Record Members;

    begin

        Memb.get(MemberNo);
        if Memb."Checkoff Exempt" then
            Amount := 0;

        SavingsAccounts.Get(AccNo);
        CheckoffAdvice.Init;
        CheckoffAdvice."Advice Header No." := HeaderNo;
        CheckoffAdvice."Account No." := AccNo;
        CheckoffAdvice."Product Type" := productType;
        CheckoffAdvice.Validate("Product Type");
        CheckoffAdvice."Product Name" := ProductName;
        CheckoffAdvice."Loan No." := '';
        CheckoffAdvice."ID No." := Memb."ID No.";
        CheckoffAdvice."Member No." := Memb."No.";
        CheckoffAdvice."Employer Code" := Memb."Employer Code";
        CheckoffAdvice.Validate(CheckoffAdvice."Member No.");
        CheckoffAdvice.Name := Memb.Name;

        CheckoffAdvice."Advice Type" := CheckoffAdvice."Advice Type"::"Full Advice";

        CheckoffAdvice."Advice Date" := EndDate;
        CheckoffAdvice."Payroll No" := Memb."Payroll/Staff No.";
        CheckoffAdvice."Amount Off" := SavingsAccounts."Old Amount";
        CheckoffAdvice."Amount On" := Amount;
        CheckoffAdvice.Amount := Round(Amount, 1, '>');
        CheckoffAdvice."Change Balance" := SavingsAccounts."Change Balance";
        CheckoffAdvice."Current Balance" := SavingsAccounts."Current Balance";
        CheckoffAdvice."Cummulative Contribution" := SavingsAccounts."Cummulative Contribution";
        CheckoffAdvice."Property Code" := PropCode;


        if Employer."Advice Method" = Employer."advice method"::Everything then
            CheckoffAdvice."Advice Method" := CheckoffAdvice."advice method"::Everything
        else
            if Employer."Advice Method" = Employer."advice method"::Changes then
                CheckoffAdvice."Advice Method" := CheckoffAdvice."advice method"::Changes;


        CheckoffAdvice.Insert;


    end;

    Procedure InsertJumboAdvice(HeaderNo: code[20])
    var
        JumboAdvise: Record "Masterways Advice2";
        MAdv: Record "Monthly Advice";
        MAdvH: Record "Monthly Advice Header";
        MemberProperty: Record "Member Property Codes";
        ProductSetup: Record "Product Setup";
        Members: Record Members;

    begin

        MemberProperty.Reset();
        if MemberProperty.FindFirst() then begin


            // MAdvH.Get(HeaderNo);
            MAdvH.Reset();
            MAdvH.SetRange("No.", HeaderNo);
            if MAdvH.FindFirst() then begin



                repeat


                    if Members.get(MemberProperty."Member No.") then begin


                        JumboAdvise.INIT;
                        JumboAdvise."Member No" := Members."No.";
                        JumboAdvise."Payroll No" := Members."Payroll/Staff No.";
                        JumboAdvise."Member Name" := Members.Name;
                        JumboAdvise."Employer Code" := Members."Employer Code";
                        JumboAdvise."Checkoff No" := MAdvH."No.";
                        //JumboAdvise."Account No" := MAdv."Account No.";
                        JumboAdvise."Member Class" := MAdvH."Member Class";
                        JumboAdvise."Property Code" := MemberProperty."Property Code";


                        ProductSetup.Reset();
                        if ProductSetup.FindFirst() then begin
                            repeat

                                MAdv.Reset();
                                MAdv.SetRange("Advice Header No.", HeaderNo);
                                MAdv.SetFilter("Amount On", '>0');
                                MAdv.SetRange("Member No.", MemberProperty."Member No.");
                                MAdv.SetRange("Property Code", MemberProperty."Property Code");
                                MAdv.SetRange("Product Type", ProductSetup."Product ID");
                                if MAdv.FindSet() then begin
                                    //MAdv.CalcSums(Amount, "Amount On");
                                    JumboAdvise.INSURANCE += GetLoansInsuranceByProperty(MAdv."Loan No.");

                                    if MAdv."Product Type" = 'JIJENGE' then JumboAdvise.JIJENGE_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'JIJENGE' then JumboAdvise.JIJENGE_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'JISORT' then JumboAdvise.JISORT_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'JISORT' then JumboAdvise.JISORT_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'TIMIZA' then JumboAdvise.TIMIZA_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'TIMIZA' then JumboAdvise.TIMIZA_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'CHWA' then JumboAdvise.CHWA_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'CHWA' then JumboAdvise.CHWA_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'CHWA' then JumboAdvise.CHWA_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'CHWA' then JumboAdvise.CHWA_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'SCHOOL' then JumboAdvise.SCHOOL_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'SCHOOL' then JumboAdvise.SCHOOL_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'SPECIAL' then JumboAdvise.SPECIAL_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'SPECIAL' then JumboAdvise.SPECIAL_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'DHARURA' then JumboAdvise.DHARURA_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'DHARURA' then JumboAdvise.DHARURA_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'SUPDHA' then JumboAdvise.SUPERDHARURA_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'SUPDHA' then JumboAdvise.SUPERDHARURA_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'SUPDIG' then JumboAdvise.SUPERDIGITAL_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'SUPDIG' then JumboAdvise.SUPERDIGITAL_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'SUPJIJ' then JumboAdvise.SUPERJIJENGE_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'SUPJIJ' then JumboAdvise.SUPERJIJENGE_P := MAdv.Principal;



                                    if MAdv."Product Type" = 'SUPSOCC' then JumboAdvise.SUPERSPECIALO_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'SUPSOCC' then JumboAdvise.SUPERSPECIALO_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'SUPSTFSAL' then JumboAdvise.SUPERSTAFFSALARYA_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'SUPSTFSAL' then JumboAdvise.SUPERSTAFFSALARYA_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'STFSALADV' then JumboAdvise.STAFFSALARY_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'STFSALADV' then JumboAdvise.STAFFSALARY_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'SUPERT' then JumboAdvise.SUPERT_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'SUPERT' then JumboAdvise.SUPERT_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'SUPERFAN' then JumboAdvise.SUPERFAN_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'SUPERFAN' then JumboAdvise.SUPERFAN_P := MAdv.Principal;


                                    if MAdv."Product Type" = 'DARAJA' then JumboAdvise.DARAJA_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'DARAJA' then JumboAdvise.DARAJA_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'FURAHIA' then JumboAdvise.HOLIDAY_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'FURAHIA' then JumboAdvise.HOLIDAY_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'IPF' then JumboAdvise."IPF LOAN_I" := MAdv.Interest;
                                    if MAdv."Product Type" = 'IPF' then JumboAdvise."IPF LOAN_P" := MAdv.Principal;

                                    if MAdv."Product Type" = 'KARIBU' then JumboAdvise.KARIBU_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'KARIBU' then JumboAdvise.KARIBU_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'REFINANCE' then JumboAdvise.REFINANCE_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'REFINANCE' then JumboAdvise.REFINANCE_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'S03' then JumboAdvise.BENEVOLENT := MAdv.Amount;
                                    if MAdv."Product Type" = 'S02' then JumboAdvise.Deposits := MAdv.Amount;
                                    if MAdv."Product Type" = 'S04' then JumboAdvise."Nhif Contribution" := MAdv.Amount;
                                    if MAdv."Product Type" = 'S01' then JumboAdvise.SHARES := MAdv.Amount;
                                    if MAdv."Product Type" = 'S05' then JumboAdvise."Junior Savings" := MAdv.Amount;
                                    if MAdv."Product Type" = 'S06' then JumboAdvise."Inua Savings" := MAdv.Amount;
                                    JumboAdvise."Loan No." := MAdv."Loan No.";

                                end;

                            until ProductSetup.Next() = 0;
                        END;

                        // IF JumboAdvise."Property Code" <> '' THEN
                        JumboAdvise.INSERT();

                        JumboAdvise.TOTAL_DISTRIBUTED := GetTotalDistributedPCode(HeaderNo, Members."No.", MemberProperty."Property Code");
                        if JumboAdvise.TOTAL_DISTRIBUTED > 0 then JumboAdvise.Modify();

                    end;

                until MemberProperty.Next() = 0;
            end;
        end;


    end;



    Procedure InsertAdviceLinesClassCodes(HeaderNo: code[20])
    var
        JumboAdvise: Record "Masterways Advice2";
        MAdv: Record "Monthly Advice";
        MAdvH: Record "Monthly Advice Header";
        MemberClass: Record "Member Class Codes";
        ProductSetup: Record "Product Setup";
        Members: Record Members;
    begin
        MAdvH.Reset();
        MAdvH.SetRange("No.", HeaderNo);
        if MAdvH.FindFirst() then begin
            MemberClass.Reset();
            MemberClass.SetRange("Member Class", MAdvH."Member Class");

            if MemberClass.FindFirst() then begin


                repeat

                    if Members.get(MemberClass."Member No.") then begin


                        JumboAdvise.INIT;
                        JumboAdvise."Member No" := Members."No.";
                        JumboAdvise."Payroll No" := Members."Payroll/Staff No.";
                        JumboAdvise."Member Name" := Members.Name;
                        JumboAdvise."Employer Code" := Members."Employer Code";
                        JumboAdvise."Checkoff No" := MAdvH."No.";
                        //JumboAdvise."Account No" := MAdv."Account No.";
                        JumboAdvise."Member Class" := MAdvH."Member Class";
                        JumboAdvise.INSURANCE := GetLoansInsurance(MemberClass);

                        ProductSetup.Reset();
                        if ProductSetup.FindFirst() then begin
                            repeat

                                MAdv.Reset();
                                MAdv.SetRange("Advice Header No.", HeaderNo);
                                MAdv.SetFilter("Amount On", '>0');
                                MAdv.SetRange("Member No.", MemberClass."Member No.");
                                // MAdv.SetRange("Property Code", MemberProperty."Property Code");
                                MAdv.SetRange("Product Type", ProductSetup."Product ID");
                                if MAdv.FindSet() then begin
                                    //MAdv.CalcSums(Amount, "Amount On");

                                    if MAdv."Product Type" = 'JIJENGE' then JumboAdvise.JIJENGE_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'JIJENGE' then JumboAdvise.JIJENGE_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'JISORT' then JumboAdvise.JISORT_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'JISORT' then JumboAdvise.JISORT_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'TIMIZA' then JumboAdvise.TIMIZA_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'TIMIZA' then JumboAdvise.TIMIZA_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'CHWA' then JumboAdvise.CHWA_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'CHWA' then JumboAdvise.CHWA_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'CHWA' then JumboAdvise.CHWA_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'CHWA' then JumboAdvise.CHWA_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'SCHOOL' then JumboAdvise.SCHOOL_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'SCHOOL' then JumboAdvise.SCHOOL_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'SPECIAL' then JumboAdvise.SPECIAL_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'SPECIAL' then JumboAdvise.SPECIAL_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'DHARURA' then JumboAdvise.DHARURA_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'DHARURA' then JumboAdvise.DHARURA_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'SUPDHA' then JumboAdvise.SUPERDHARURA_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'SUPDHA' then JumboAdvise.SUPERDHARURA_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'SUPDIG' then JumboAdvise.SUPERDIGITAL_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'SUPDIG' then JumboAdvise.SUPERDIGITAL_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'SUPJIJ' then JumboAdvise.SUPERJIJENGE_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'SUPJIJ' then JumboAdvise.SUPERJIJENGE_P := MAdv.Principal;



                                    if MAdv."Product Type" = 'SUPSOCC' then JumboAdvise.SUPERSPECIALO_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'SUPSOCC' then JumboAdvise.SUPERSPECIALO_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'SUPSTFSAL' then JumboAdvise.SUPERSTAFFSALARYA_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'SUPSTFSAL' then JumboAdvise.SUPERSTAFFSALARYA_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'STFSALADV' then JumboAdvise.STAFFSALARY_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'STFSALADV' then JumboAdvise.STAFFSALARY_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'SUPERT' then JumboAdvise.SUPERT_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'SUPERT' then JumboAdvise.SUPERT_P := MAdv.Principal;



                                    if MAdv."Product Type" = 'DARAJA' then JumboAdvise.DARAJA_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'DARAJA' then JumboAdvise.DARAJA_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'FURAHIA' then JumboAdvise.HOLIDAY_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'FURAHIA' then JumboAdvise.HOLIDAY_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'IPF' then JumboAdvise."IPF LOAN_I" := MAdv.Interest;
                                    if MAdv."Product Type" = 'IPF' then JumboAdvise."IPF LOAN_P" := MAdv.Principal;

                                    if MAdv."Product Type" = 'KARIBU' then JumboAdvise.KARIBU_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'KARIBU' then JumboAdvise.KARIBU_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'REFINANCE' then JumboAdvise.REFINANCE_I := MAdv.Interest;
                                    if MAdv."Product Type" = 'REFINANCE' then JumboAdvise.REFINANCE_P := MAdv.Principal;

                                    if MAdv."Product Type" = 'S03' then JumboAdvise.BENEVOLENT := MAdv.Amount;
                                    if MAdv."Product Type" = 'S02' then JumboAdvise.Deposits := MAdv.Amount;
                                    if MAdv."Product Type" = 'S04' then JumboAdvise."Nhif Contribution" := MAdv.Amount;
                                    if MAdv."Product Type" = 'S01' then JumboAdvise.SHARES := MAdv.Amount;
                                    if MAdv."Product Type" = 'S05' then JumboAdvise."Junior Savings" := MAdv.Amount;
                                    if MAdv."Product Type" = 'S06' then JumboAdvise."Inua Savings" := MAdv.Amount;

                                    JumboAdvise."Loan No." := MAdv."Loan No.";
                                    // JumboAdvise.TOTAL_DISTRIBUTED := 

                                end;

                            until ProductSetup.Next() = 0;
                        END;

                        // IF JumboAdvise."Payroll No" <> '' THEN BEGIN
                        JumboAdvise.INSERT();
                        JumboAdvise.TOTAL_DISTRIBUTED := GetTotalDistributed(HeaderNo, Members."No.");
                        JumboAdvise.Modify();

                    end;

                until MemberClass.Next() = 0;
            end;
        end;
    end;

    local procedure GetLoansInsurance(Member: Record "Member Class Codes"): Decimal
    var
        Loans: Record Loans;
        InsAmt: Decimal;
    begin
        InsAmt := 0;

        Loans.Reset();
        Loans.SetRange("Member No.", Member."Member No.");
        Loans.SetRange("Member Class", Member."Member Class");
        Loans.SetFilter("Outstanding Insurance", '>0');
        Loans.SetLoadFields("Outstanding Insurance");
        Loans.SetRange("Repay Mode", Loans."Repay Mode"::"Check Off");
        if Loans.FindFirst() then begin
            repeat
                Loans.CalcFields("Outstanding Insurance");
                InsAmt += Loans."Outstanding Insurance";
            until Loans.Next() = 0;
        end;

        exit(InsAmt); // no insurance found
    end;

    local procedure GetLoansInsuranceByProperty(LoanNo: Code[20]): Decimal
    var
        Loans: Record Loans;
        InsAmt: Decimal;
        LoanRepaymentProperty: Record "Loan Repayment Property";
    begin
        InsAmt := 0;

        LoanRepaymentProperty.Reset();
        LoanRepaymentProperty.SetRange("Loan No", LoanNo);
        LoanRepaymentProperty.SetRange("Pays Insurance", true);
        if LoanRepaymentProperty.FindFirst() then begin
            Loans.Reset();
            Loans.SetRange("Loan No.", LoanRepaymentProperty."Loan No");
            Loans.SetFilter("Outstanding Insurance", '>0');
            Loans.SetLoadFields("Outstanding Insurance");
            Loans.SetRange("Repay Mode", Loans."Repay Mode"::"Check Off");
            if Loans.FindFirst() then begin
                repeat
                    Loans.CalcFields("Outstanding Insurance");
                    InsAmt += Loans."Outstanding Insurance";
                until Loans.Next() = 0;
            end;
        end;

        exit(InsAmt); // no insurance found
    end;

    procedure GetTotalDistributed(HeaderNo: code[20]; MNo: Code[20]): Decimal
    var
        TotalDist: Decimal;
        ReceiptLine: Record "Masterways Advice2";
    begin
        ReceiptLine.Reset();
        ReceiptLine.SetRange("Checkoff No", HeaderNo);
        ReceiptLine.SetRange("Member No", MNo);
        if ReceiptLine.FindFirst() then
            TotalDist :=
                ReceiptLine.Deposits +
                ReceiptLine.JIJENGE_P +
                ReceiptLine.JIJENGE_I +
                ReceiptLine.TIMIZA_P +
                ReceiptLine.TIMIZA_I +
                ReceiptLine.CHWA_P +
                ReceiptLine.CHWA_I +
                ReceiptLine.SCHOOL_P +
                ReceiptLine.SCHOOL_I +
                ReceiptLine.SPECIAL_P +
                ReceiptLine.SPECIAL_I +
                ReceiptLine.INSURANCE +
                ReceiptLine.LPF +
                ReceiptLine.TOPUP +
                ReceiptLine.BENEVOLENT +
                ReceiptLine.DHARURA_P +
                ReceiptLine.DHARURA_I +
                ReceiptLine.DIGITAL_P +
                ReceiptLine.DIGITAL_I +
                ReceiptLine.SHORTCALL_P +
                ReceiptLine.SHORTCALL_I +
                ReceiptLine.REGISTER +
                ReceiptLine.RECOVERIES +

                ReceiptLine.SHARES +
                ReceiptLine.SUPERSTAFFSALARYA_P +
                ReceiptLine.SUPERSTAFFSALARYA_I +
                ReceiptLine.SUPERT_P +
                ReceiptLine.SUPERT_I +
                ReceiptLine.SUPERFAN_I +
                ReceiptLine.SUPERFAN_P +
                ReceiptLine.SUPERJIJENGE_P +
                ReceiptLine.SUPERJIJENGE_I +

                ReceiptLine.JISORT_P +
                ReceiptLine.JISORT_I +
                ReceiptLine.SUPERDIGITAL_P +
                ReceiptLine.SUPERDIGITAL_I +
                ReceiptLine.SUPERSPECIALO_P +
                ReceiptLine.SUPERSPECIALO_I +
                ReceiptLine.STAFFSALARY_P +
                ReceiptLine.STAFFSALARY_I +
                ReceiptLine.RENT_P +
                ReceiptLine.RENT_I +
                ReceiptLine.SUPERDHARURA_P +
                ReceiptLine.SUPERDHARURA_I +
                ReceiptLine."IPF LOAN_P" +
                ReceiptLine."IPF LOAN_I" +
                ReceiptLine.DARAJA_P +
                ReceiptLine.DARAJA_I +
                ReceiptLine.HOLIDAY_P +
                ReceiptLine.HOLIDAY_I +
                ReceiptLine.KARIBU_P +
                ReceiptLine.KARIBU_I +
                ReceiptLine."Inua Savings" +
                ReceiptLine."Junior Savings" +
                ReceiptLine.INSURANCE +
                ReceiptLine.REFINANCE_I +
                ReceiptLine.REFINANCE_P +
                ReceiptLine."Nhif Contribution";
        exit(TotalDist);
    end;

    local procedure GetTotalDistributedPCode(HeaderNo: Code[20]; No: Code[20]; PropertyCode: Code[20]): Decimal
    var
        TotalDist: Decimal;
        ReceiptLine: Record "Masterways Advice2";
    begin
        ReceiptLine.Reset();
        ReceiptLine.SetRange("Checkoff No", HeaderNo);
        ReceiptLine.SetRange("Member No", No);
        ReceiptLine.SetRange("Property Code", PropertyCode);
        if ReceiptLine.FindFirst() then
            TotalDist :=
                ReceiptLine.Deposits +
                ReceiptLine.JIJENGE_P +
                ReceiptLine.JIJENGE_I +
                ReceiptLine.TIMIZA_P +
                ReceiptLine.TIMIZA_I +
                ReceiptLine.CHWA_P +
                ReceiptLine.CHWA_I +
                ReceiptLine.SCHOOL_P +
                ReceiptLine.SCHOOL_I +
                ReceiptLine.SPECIAL_P +
                ReceiptLine.SPECIAL_I +
                ReceiptLine.INSURANCE +
                ReceiptLine.LPF +
                ReceiptLine.TOPUP +
                ReceiptLine.BENEVOLENT +
                ReceiptLine.DHARURA_P +
                ReceiptLine.DHARURA_I +
                ReceiptLine.DIGITAL_P +
                ReceiptLine.DIGITAL_I +
                ReceiptLine.SHORTCALL_P +
                ReceiptLine.SHORTCALL_I +
                ReceiptLine.REGISTER +
                ReceiptLine.RECOVERIES +

                ReceiptLine.SHARES +
                ReceiptLine.SUPERSTAFFSALARYA_P +
                ReceiptLine.SUPERSTAFFSALARYA_I +
                ReceiptLine.SUPERT_P +
                ReceiptLine.SUPERT_I +
                ReceiptLine.SUPERFAN_I +
                ReceiptLine.SUPERFAN_P +
                ReceiptLine.SUPERJIJENGE_P +
                ReceiptLine.SUPERJIJENGE_I +

                ReceiptLine.JISORT_P +
                ReceiptLine.JISORT_I +
                ReceiptLine.SUPERDIGITAL_P +
                ReceiptLine.SUPERDIGITAL_I +
                ReceiptLine.SUPERSPECIALO_P +
                ReceiptLine.SUPERSPECIALO_I +
                ReceiptLine.STAFFSALARY_P +
                ReceiptLine.STAFFSALARY_I +
                ReceiptLine.RENT_P +
                ReceiptLine.RENT_I +
                ReceiptLine.SUPERDHARURA_P +
                ReceiptLine.SUPERDHARURA_I +
                ReceiptLine."IPF LOAN_P" +
                ReceiptLine."IPF LOAN_I" +
                ReceiptLine.DARAJA_P +
                ReceiptLine.DARAJA_I +
                ReceiptLine.HOLIDAY_P +
                ReceiptLine.HOLIDAY_I +
                ReceiptLine.KARIBU_P +
                ReceiptLine.KARIBU_I +
                ReceiptLine."Inua Savings" +
                ReceiptLine."Junior Savings" +
                ReceiptLine."Nhif Contribution";
        exit(TotalDist);
    end;



    var
        MRC: Record "Member Class";
        MClass: Record "Member Class Codes";
        PCodes: Record "Member Property Codes";
        JJp: Decimal;
        JJI: Decimal;
        Tp: Decimal;
        TI: Decimal;
        CP: Decimal;
        SCHp: Decimal;
        SCHI: Decimal;
        Ci: Decimal;
        SPp: Decimal;
        SPi: Decimal;
        Insurance: Decimal;
        LPF: Decimal;
        Topup: Decimal;
        Benevolent: Decimal;
        DhaP: Decimal;
        DhaI: Decimal;
        DGp: Decimal;
        DGI: Decimal;
        ShortcallP: Decimal;
        ShortcallI: Decimal;
        SHARES: Decimal;
        TOTAL_DISTRIBUTED: Decimal;
        RENT_P: Decimal;
        RENT_I: Decimal;
        REGISTER: Decimal;
        Recovevr: Decimal;
        SUPERSTAFFSALARYA_P: Decimal;
        SUPERSTAFFSALARYA_I: Decimal;
        SUPERT_P: Decimal;
        SUPERT_I: Decimal;
        SUPERFAN_P: Decimal;
        SUPERFAN_I: Decimal;
        SUPERJIJENGE_P: Decimal;
        SUPERJIJENGE_I: Decimal;
        JISORT_P: Decimal;
        JISORT_I: Decimal;
        SUPERDHARURA_P: Decimal;
        SUPERDHARURA_I: Decimal;
        SUPERDIGITAL_P: Decimal;
        SUPERSPECIALO_P: Decimal;
        SUPERSPECIALO_I: Decimal;
        SUPERDIGITAL_I: Decimal;
        epositsContribution: Decimal;
        SharesContribution: Decimal;
        NhifContribution: Decimal;
        STAFFSALARY_P: Decimal;
        STAFFSALARY_I: Decimal;




}

