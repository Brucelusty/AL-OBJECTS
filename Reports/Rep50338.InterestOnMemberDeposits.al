namespace ALProject.ALProject;

report 50338 "Interest On Member Deposits"
{
    ApplicationArea = All;
    Caption = 'Interest On Member Deposits';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = '.\Layouts\InterestOnDeposits.rdlc';

    dataset
    {
        dataitem(Members; Members)
        {
            RequestFilterFields = "No.";

            column(No; "No.") { }
            column(Name; Name) { }
            column(PhoneNo; "Phone No.") { }
            column(BankCode; "Bank Code") { }
            column(BranchCode; "Branch Code") { }
            column(BankAccountNo; "Bank Account No.") { }

            // Dynamic Month Columns (Month 1-12)
            column(Month1_Deposits; MonthDeposits[1]) { }
            column(Month1_Interest; MonthInterest[1]) { }
            column(Month1_Header; MonthHeaders[1]) { }

            column(Month2_Deposits; MonthDeposits[2]) { }
            column(Month2_Interest; MonthInterest[2]) { }
            column(Month2_Header; MonthHeaders[2]) { }

            column(Month3_Deposits; MonthDeposits[3]) { }
            column(Month3_Interest; MonthInterest[3]) { }
            column(Month3_Header; MonthHeaders[3]) { }

            column(Month4_Deposits; MonthDeposits[4]) { }
            column(Month4_Interest; MonthInterest[4]) { }
            column(Month4_Header; MonthHeaders[4]) { }

            column(Month5_Deposits; MonthDeposits[5]) { }
            column(Month5_Interest; MonthInterest[5]) { }
            column(Month5_Header; MonthHeaders[5]) { }

            column(Month6_Deposits; MonthDeposits[6]) { }
            column(Month6_Interest; MonthInterest[6]) { }
            column(Month6_Header; MonthHeaders[6]) { }

            column(Month7_Deposits; MonthDeposits[7]) { }
            column(Month7_Interest; MonthInterest[7]) { }
            column(Month7_Header; MonthHeaders[7]) { }

            column(Month8_Deposits; MonthDeposits[8]) { }
            column(Month8_Interest; MonthInterest[8]) { }
            column(Month8_Header; MonthHeaders[8]) { }

            column(Month9_Deposits; MonthDeposits[9]) { }
            column(Month9_Interest; MonthInterest[9]) { }
            column(Month9_Header; MonthHeaders[9]) { }

            column(Month10_Deposits; MonthDeposits[10]) { }
            column(Month10_Interest; MonthInterest[10]) { }
            column(Month10_Header; MonthHeaders[10]) { }

            column(Month11_Deposits; MonthDeposits[11]) { }
            column(Month11_Interest; MonthInterest[11]) { }
            column(Month11_Header; MonthHeaders[11]) { }

            column(Month12_Deposits; MonthDeposits[12]) { }
            column(Month12_Interest; MonthInterest[12]) { }
            column(Month12_Header; MonthHeaders[12]) { }

            // Report Labels
            column(ReportTitle; 'INTEREST ON MEMBER DEPOSITS') { }
            column(InterestRate; InterestRateText) { }
            column(PeriodStart; PeriodStartDate) { }
            column(PeriodEnd; PeriodEndDate) { }

            trigger OnPreDataItem()
            begin
                InitializePeriod();
                ValidateDividendYear();
            end;

            trigger OnAfterGetRecord()
            begin
                ClearMonthVariables();
                CalculateMonthlyValues();
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    field(DividendYear; DividendYearFilter)
                    {
                        Caption = 'Dividend Year';
                        ApplicationArea = All;
                        ToolTip = 'Select the dividend year to report on';

                    }
                    field(DisplayStartDate; PeriodStartDate)
                    {
                        Caption = 'Period Start Date';
                        ApplicationArea = All;
                        Editable = false;
                        ToolTip = 'Automatically calculated from setup';
                    }
                    field(DisplayEndDate; PeriodEndDate)
                    {
                        Caption = 'Period End Date';
                        ApplicationArea = All;
                        Editable = false;
                        ToolTip = 'Automatically calculated from setup';
                    }
                }
            }
        }

        trigger OnOpenPage()
        begin
            if DividendYearFilter = 0 then
                DividendYearFilter := Date2DMY(Today, 3);

        end;
    }

    var
        MonthDeposits: array[12] of Decimal;
        MonthInterest: array[12] of Decimal;
        MonthHeaders: array[12] of Text[20];

        DividendYearFilter: Integer;
        PeriodStartDate: Date;
        PeriodEndDate: Date;
        InterestRateText: Text;

        DividendStartMonth: Integer;
        DividendStartYear: Integer;

    local procedure InitializePeriod()
    var
        DividendSetup: Record "Sacco Setup"; // Replace with your actual setup table name
    begin
        // Get setup - adjust table and field names to match your setup
        if DividendSetup.Get() then begin
            DividendStartMonth := Date2DMY(DividendSetup."Dividend Year Date", 2);
            DividendStartYear := Date2DMY(DividendSetup."Dividend Year Date", 3);
            //  InterestRateText := Format(DividendSetup."Interest Rate") + '%';
        end else begin
            // Default to December if no setup exists
            DividendStartMonth := 12;
            DividendStartYear := 2024;
            InterestRateText := '7.80%';
        end;

        // Generate month headers based on the start month
        GenerateMonthHeaders();
    end;

    local procedure ValidateDividendYear()
    begin
        // Calculate the period based on dividend year and setup
        // If dividend year starts in Dec, then year 2024 means Dec 2024 - Nov 2025
        PeriodStartDate := DMY2Date(1, DividendStartMonth, DividendYearFilter);

        // Calculate end date (11 months later, last day of month)
        PeriodEndDate := CalcDate('<+11M+CM>', PeriodStartDate);
    end;

    local procedure GenerateMonthHeaders()
    var
        CurrentMonth: Integer;
        CurrentYear: Integer;
        i: Integer;
        MonthDate: Date;
    begin
        CurrentMonth := DividendStartMonth;
        CurrentYear := DividendStartYear;

        for i := 1 to 12 do begin
            MonthDate := DMY2Date(1, CurrentMonth, CurrentYear);
            MonthHeaders[i] := Format(MonthDate, 0, '<Month Text,3>-<Year4>');

            // Move to next month
            CurrentMonth += 1;
            if CurrentMonth > 12 then begin
                CurrentMonth := 1;
                CurrentYear += 1;
            end;
        end;
    end;

    local procedure ClearMonthVariables()
    var
        i: Integer;
    begin
        for i := 1 to 12 do begin
            MonthDeposits[i] := 0;
            MonthInterest[i] := 0;
        end;
    end;

    local procedure CalculateMonthlyValues()
    var
        DividendsProgression: Record "Dividends Progression";
        MonthIndex: Integer;
        MonthStartDate: Date;
        MonthEndDate: Date;
        i: Integer;
    begin
        // Loop through each of the 12 months
        for i := 1 to 12 do begin
            MonthStartDate := CalcDate('<' + Format(i - 1) + 'M>', PeriodStartDate);
            MonthEndDate := CalcDate('<CM>', MonthStartDate); // End of that month

            // Query for records within this specific month
            DividendsProgression.Reset();
            DividendsProgression.SetRange("Member No", Members."No.");
            DividendsProgression.SetRange("Product Type", 'S02');
            DividendsProgression.SetRange("Start Date", MonthStartDate, MonthEndDate);

            // Get the data for this month
            if DividendsProgression.FindFirst() then begin
                MonthDeposits[i] := DividendsProgression."Qualifying Shares";
                MonthInterest[i] := DividendsProgression."Net Dividends";
            end;
        end;
    end;

    local procedure GetMonthIndex(RecordDate: Date): Integer
    var
        MonthsDiff: Integer;
        RecordMonth: Integer;
        RecordYear: Integer;
        StartMonth: Integer;
        StartYear: Integer;
    begin
        RecordMonth := Date2DMY(RecordDate, 2);
        RecordYear := Date2DMY(RecordDate, 3);
        StartMonth := Date2DMY(PeriodStartDate, 2);
        StartYear := Date2DMY(PeriodStartDate, 3);

        // Calculate months difference
        MonthsDiff := ((RecordYear - StartYear) * 12) + (RecordMonth - StartMonth);

        // Return 1-12 for valid months, 0 for out of range
        if (MonthsDiff >= 0) and (MonthsDiff < 12) then
            exit(MonthsDiff + 1)
        else
            exit(0);
    end;
}