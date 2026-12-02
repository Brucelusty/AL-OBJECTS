/*report 50119 "Dividend Processing Ver1"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = LayoutName;

    dataset
    {
        dataitem(Customer; Customer)
        {

            RequestFilterFields = "No.";
            column(No_; "No.")
            {

            }
            trigger OnAfterGetRecord()
            var
                Datefilter2: Text;
            begin
                ShareCapital := 0;
                TotalDeposit := 0;
                InterestOnDeposit := 0;
                ChamaSavings := 0;

                DivProg.Reset();
                DivProg.SetCurrentKey("Member No");
                DivProg.SetRange(DivProg."Member No", Customer."No.");
                DivProg.SetFilter(Date, '>=%1', CalcDate('-1D', StartDate));
                if DivProg.FindSet() then
                    DivProg.DeleteAll();

                Datefilter := '..' + Format(CalcDate('-1D', StartDate));
                // Datefilter3 :='..' + Format(CalcDate('-1D', StartDate));
                Datefilter2 := '..' + FORMAT(CalcDate('12M', StartDate));

                //    IterationFromDate := Customer."Registration Date";
                //  IterationToDate := CalcDate('-1D', StartDate); orginal
                IterationToDate := StartDate;
                if ProcessDividendIOD then begin
                    Cust.Reset();
                    Cust.SetCurrentKey("No.");
                    Cust.SetRange("No.", Customer."No.");
                    Cust.SetFilter("Date Filter", Datefilter2);

                    IF Cust.Find('-') then begin

                        GenSetup.Get();
                        Cust.CalcFields("Shares Retained");
                        //  ShareCapital := Round((GenSetup."Dividend (%)" / 100) * Cust."Shares Retained", 0.01, '<');

                        DivProg.Init();
                        DivProg."Member No" := Cust."No.";
                        //DivProg.Date := CalcDate('-CY-1D', Today);
                        DivProg.Date := Today;
                        //  DivProg."Gross Dividends" := ShareCapital;
                        //DivProg.Shares := Cust."Shares Retained";
                        DivProg."Qualifying Share Capital" := Cust."Shares Retained";
                        // DivProg."Witholding Tax" := Round(ShareCapital * (GenSetup."Withholding Tax (%)" / 100), 0.01, '<');
                        // DivProg."Net Dividends" := DivProg."Gross Dividends" - DivProg."Witholding Tax";
                        // DivProg."Dividend Withholding Tax" := Round(ShareCapital * (GenSetup."Withholding Tax (%)" / 100), 0.01, '<');
                        // DivProg."Dividend Year" := Date2DMY(StartDate, 3);
                        if DivProg."Qualifying Share Capital" <> 0 then
                            DivProg.Insert(true);
                    end;
                    if GetWithdrawnMembers() = false then
                        //for i := 12 DownTo 1 do begin

                        for i := 12 DownTo 1 do begin
                            // if IterationFromDate > 20250701D then begin
                            Cust.Reset();
                            Cust.SetCurrentKey("No.");
                            Cust.SetRange("No.", Customer."No.");
                            Cust.SetFilter(Cust."Date Filter", Datefilter);
                            if Cust.Find('-') then begin
                                //       Message('Begin');
                                GenSetup.Get();
                                Cust.CalcFields(Cust."Current Shares", Cust."Current Shares DIV", "Shares Retained I", "Shares Retained");
                                //  TotalDeposit := Cust."Current Shares";
                                InterestOnDeposit := 0;
                                ShareCapital := 0;
                                TotalDeposit := 0;
                                TotalDeposit := Cust."Current Shares DIV";
                                //Message('%1-iteration Value %2', GenSetup."Interest on Deposits (%)", i);
                                if IterationToDate < 20250701D then begin
                                    InterestOnDeposit := 0;
                                    ShareCapital := 0;
                                    ChamSavingsInterest := 0;
                                end else begin
                                    InterestOnDeposit := round(TotalDeposit * (GenSetup."Interest on Deposits (%)" / 100) * i / 12, 0.01, '<');


                                    ShareCapital := round(Cust."Shares Retained I" * (GenSetup."Dividend (%)" / 100) * i / 12, 0.01, '<');
                                end;
                                //  Message('int %1, date filter %2, shares %3, share Capital %4', i, Datefilter, Cust."Shares Retained", ShareCapital);
                                //   Message('DFiltter %1, share Capital %2, iteration %3', Datefilter, ShareCapital, i);
                                DivProg.Init();
                                DivProg.Date := IterationToDate;
                                DivProg."Gross Interest On Deposit" := InterestOnDeposit;
                                DivProg."Gross Dividends" := ShareCapital;
                                DivProg."Dividend Withholding Tax" := Round(ShareCapital * (GenSetup."Withholding Tax (%)" / 100), 0.01, '<');
                                DivProg."Witholding Tax" := Round(InterestOnDeposit * (GenSetup."Withholding Tax (%)" / 100), 0.01, '<');
                                DivProg."Net Dividends" := DivProg."Gross Dividends" - DivProg."Dividend Withholding Tax";

                                DivProg."Dividend Year" := Date2DMY(StartDate, 3);
                                if Cust.Blocked = cust.Blocked::All then
                                    DivProg.Exited := true
                                else
                                    DivProg.Exited := false;
                                DivProg.Shares := Cust."Current Shares";
                                DivProg."Qualifying Shares" := Round(TotalDeposit * (i / 12), 0.01, '<');
                                DivProg."Net Interest On Deposit" := DivProg."Gross Interest On Deposit" - DivProg."Witholding Tax";
                                DivProg."IOD withholding Tax" := Round(InterestOnDeposit * (GenSetup."Withholding Tax (%)" / 100), 0.01, '<');
                                DivProg."Dividend Year" := Date2DMY(StartDate, 3);
                                if DivProg."Qualifying Shares" <> 0 then
                                    DivProg.Insert();

                            end;
                            IterationFromDate := CalcDate('1D', IterationToDate);
                            IterationToDate := CalcDate('CM', IterationFromDate);
                            Datefilter := Format(IterationFromDate) + '..' + Format(IterationToDate);

                        end;


                    //   end;
                end
                else

                    if ProcessChamaSavings then begin
                        for i := 12 DownTo 1 do begin

                            Cust.Reset();
                            Cust.SetCurrentKey("No.");
                            Cust.SetRange("No.", Customer."No.");
                            Cust.SetFilter(Cust."Date Filter", Datefilter);
                            if Cust.Find('-') then begin
                                GenSetup.Get();
                                Cust.CalcFields(Cust."Chama Savings", "Chama Savings 1");
                                ChamaSavings := Cust."Chama Savings";
                                //  ChamaSavings := Cust."Chama Savings 1";
                                // if ChamaSavings > 0 then
                                ChamSavingsInterest := round(ChamaSavings * (GenSetup."Chama Savings Rate" / 100) * i / 12, 0.01, '<');
                                DivProg.Init();
                                DivProg.Date := IterationToDate;
                                DivProg."Dividend Year" := Date2DMY(Today, 3);
                                DivProg."Member No" := Cust."No.";
                                if Cust.Blocked = cust.Blocked::All then
                                    DivProg.Exited := true
                                else
                                    DivProg.Exited := false;
                                DivProg."Gross Interest On Chama Saving" := ChamSavingsInterest;
                                DivProg."Witholding Tax" := Round(ChamSavingsInterest * (GenSetup."Withholding Tax (%)" / 100), 0.01, '<');
                                DivProg."Chama saving" := ChamaSavings;
                                DivProg.QualifyingChama := Round(ChamaSavings * (i / 12), 0.01, '<');
                                DivProg."Net Interest On Chama" := DivProg."Gross Interest On Chama Saving" - DivProg."Witholding Tax";
                                DivProg."Chama withholding Tax" := Round(ChamSavingsInterest * (GenSetup."Withholding Tax (%)" / 100), 0.01, '<');
                                DivProg."Dividend Year" := Date2DMY(StartDate, 3);
                                if DivProg.QualifyingChama <> 0 then
                                    DivProg.Insert();

                            end;
                            IterationFromDate := CalcDate('1D', IterationToDate);
                            IterationToDate := CalcDate('CM', IterationFromDate);
                            Datefilter := Format(IterationFromDate) + '..' + Format(IterationToDate);
                        end;
                    end;

                if ProcessJnrDeps then begin
                    // --- PART A: Modern Accounts (Vendor Table) ---
                    jnrAcct.Reset();
                    jnrAcct.SetRange("BOSA Account No", Customer."No.");
                    jnrAcct.SetRange("Account Type", 'JUNIOR');

                    if jnrAcct.FindSet() then
                        repeat
                            IterationFromDate := StartDate;
                            IterationToDate := CalcDate('CM', IterationFromDate);

                            for i := 12 DownTo 1 do begin
                                Datefilter := Format(IterationFromDate) + '..' + Format(IterationToDate);

                                jnrAcct.SetFilter("Date Filter", Datefilter);
                                jnrAcct.CalcFields(Balance);

                                if (jnrAcct.Balance > 0) and (IterationToDate >= 20250701D) then begin
                                    ChamSavingsInterest := Round(jnrAcct.Balance * (GenSetup."Chama Savings Rate" / 100) * i / 12, 0.01, '<');
                                    FnInsertJuniorEntry(Customer."No.", jnrAcct."No.", jnrAcct.Balance, ChamSavingsInterest, i, IterationToDate);
                                end;

                                IterationFromDate := CalcDate('1D', IterationToDate);
                                IterationToDate := CalcDate('CM', IterationFromDate);
                            end;
                        until jnrAcct.Next() = 0;

                    // --- PART B: Legacy Transactions (Customer FlowField) ---
                    IterationFromDate := StartDate;
                    IterationToDate := CalcDate('CM', IterationFromDate);

                    for i := 12 DownTo 1 do begin
                        Datefilter := Format(IterationFromDate) + '..' + Format(IterationToDate);

                        Customer.SetFilter("Date Filter", Datefilter);
                        Customer.CalcFields("Prepayments"); // Field 50013

                        if (Customer."Prepayments" > 0) and (IterationToDate >= 20250701D) then begin
                            ChamSavingsInterest := Round(Customer."Prepayments" * (GenSetup."Chama Savings Rate" / 100) * i / 12, 0.01, '<');

                            // We use 'LEGACY' as the Junior No. Since it's in the PK, it won't conflict with Part A.
                            FnInsertJuniorEntry(Customer."No.", 'LEGACY', Customer."Prepayments", ChamSavingsInterest, i, IterationToDate);
                        end;

                        IterationFromDate := CalcDate('1D', IterationToDate);
                        IterationToDate := CalcDate('CM', IterationFromDate);
                    end;
                end;


            end;
            // end;
            //   end;

            trigger OnPreDataItem()
            begin
                if StartDate = 0D then Error('You must define the start date.');
                //     if StartDate <> CalcDate('-CY', StartDate) then Error('Start date must be the begining of the year.');
                DivProg.Reset();
                //DivProg.SetCurrentKey("Member No");
                DivProg.SetRange(DivProg."Dividend Year", Date2DMY(StartDate, 3));
                //DivProg.SetFilter(Date, '>=%1', CalcDate('-1D', StartDate));
                if DivProg.FindSet() then begin
                    DivProg.DeleteAll();
                end;
            end;

        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(GroupName)
                {
                    field(StartDate; StartDate) { ApplicationArea = all; }
                    field(ProcessDividendIOD; ProcessDividendIOD) { ApplicationArea = all; }
                    field(ProcessChamaSavings; ProcessChamaSavings) { ApplicationArea = all; }
                    field(ProcessJnrDeps; ProcessJnrDeps) { ApplicationArea = all; }
                }
            }
        }

        actions
        {
            area(processing)
            {
                action(ActionName)
                {
                    ApplicationArea = All;

                }
            }
        }
    }

    rendering
    {
        layout(LayoutName)
        {
            Type = RDLC;
            LayoutFile = 'Layouts/mylayout2.rdl';
        }
    }
    local procedure FnInsertJuniorEntry(MNo: Code[20]; JNo: Code[20]; Amt: Decimal; IntAmt: Decimal; Months: Integer; TargetDate: Date)
    begin
        DivProg.Init();
        DivProg.Date := TargetDate;
        DivProg."Member No" := MNo;
        DivProg."Junior No" := JNo;
        DivProg."Junior saving" := Amt;
        DivProg."GrossInterestOnJuniorSaving" := IntAmt;
        DivProg."Witholding Tax" := Round(IntAmt * (GenSetup."Withholding Tax (%)" / 100), 0.01, '<');
        DivProg.QualifyingJunior := Round(Amt * (Months / 12), 0.01, '<');
        DivProg."Net Interest On Junior" := DivProg."GrossInterestOnJuniorSaving" - DivProg."Witholding Tax";
        DivProg."Junior withholding Tax" := DivProg."Witholding Tax";
        DivProg."Dividend Year" := Date2DMY(StartDate, 3);

        // Safety check to prevent zero lines
        if DivProg.QualifyingJunior <> 0 then
            DivProg.Insert();
    end;

    var
        myInt: Integer;
        StartDate: date;

        //DivProg: Record "Dividends Progression";
        DivProg: Record "Dividends ProgressionII";

        Cust: Record Customer;

        Datefilter: Text[50];
        Datefilter3: Text[50];
        IterationFromDate: Date;
        IterationToDate: Date;
        jnrAcct: Record Vendor;

        GenSetup: Record "Sacco General Set-Up";

        ShareCapital: Decimal;
        ProcessDividendIOD: Boolean;
        ProcessJnrDeps: Boolean;
        ProcessChamaSavings: Boolean;
        ChamaSavings: Decimal;
        ChamSavingsInterest: Decimal;

        i: Integer;
        TotalDeposit: Decimal;
        InterestOnDeposit: Decimal;

    procedure GetWithdrawnMembers() Withdrawn: Boolean;

    var
        Cust: Record Customer;
    //Withdrawn: Boolean;
    begin
        Withdrawn := false;

        Cust.Reset();
        Cust.SetRange("No.", Customer."No.");
        Cust.SetFilter("Date Filter", '..%1', CalcDate('CY', StartDate));
        Cust.SetAutoCalcFields("Current Shares");
        IF Cust.Find('-') THEN begin
            if Cust."Current Shares" <= 0 then begin
                Withdrawn := false;// to change
            end;
        end;
    end;
}
*/