
Report 50084 "SACCO Loan Categorization"
{
    ProcessingOnly = true;
    UsageCategory = ReportsandAnalysis;

    dataset
    {
        dataitem(Loans; Loans)
        {
            DataItemTableView = where(Posted = const(true));
            RequestFilterFields = "Loan No.", "Date Filter", "Member No.", "Relationship Officer", "Booking Branch";
            column(ReportForNavId_1; 1)
            {
            }

            trigger OnAfterGetRecord()
            begin
                LoanRepaymentSchedule.Reset;
                LoanRepaymentSchedule.SetRange("Loan No.", Loans."Loan No.");
                if LoanRepaymentSchedule.FindLast then begin
                    if LoanRepaymentSchedule."Repayment Date" <> 0D then
                        if Loans."Completion Date" <> LoanRepaymentSchedule."Repayment Date" then begin
                            Loans."Completion Date" := LoanRepaymentSchedule."Repayment Date";
                            Loans.Modify;
                        end;
                end;



                SASRACategory.Reset;
                SASRACategory.SetRange("Loan No.", Loans."Loan No.");
                if SASRACategory.FindFirst then
                    SASRACategory.Delete;


                if Loans."Disbursement Account No" = '' then begin
                    Accounts.Reset();
                    Accounts.SetRange("Product Category", Accounts."Product Category"::"Ordinary Savings");
                    Accounts.SetRange("Member No.", Loans."Member No.");
                    if Accounts.FindFirst() then begin
                        Loans."Disbursement Account No" := Accounts."No.";
                        Loans.Modify();
                    end;
                end
                else begin
                    if not Accounts.get(Loans."Disbursement Account No") then begin

                        Accounts.Reset();
                        Accounts.SetRange("Product Category", Accounts."Product Category"::"Ordinary Savings");
                        Accounts.SetRange("Member No.", Loans."Member No.");
                        if Accounts.FindFirst() then begin
                            Loans."Disbursement Account No" := Accounts."No.";
                            Loans.Modify();
                        end;
                    end;
                end;

                Loans.CalcFields("Outstanding Principal", "Outstanding Interest", "Outstanding Penalty", "Total Outstanding Balance");

                if "Outstanding Principal" <= 0 then
                    CurrReport.Skip;

                if Loans."Disbursement Date" = 0D then
                    CurrReport.Skip;

                if Loans."Approved Amount" <= 0 then
                    CurrReport.Skip;


                ExpectedAmt := 0;
                AmtPaid := 0;
                DefAmount := 0;
                DaysInArrear := 0;
                ArrearsDate := 0D;
                SaccoSetup.Get();

                SaccoActivities.GetDefaultedAmount(Loans."Loan No.", AsAt, ExpectedAmt, AmtPaid, DefAmount, DaysInArrear, ArrearsDate, true, SaccoSetup."Arrears Grace Period");

                if DefAmount > 0 then
                    MDef := ROUND(DaysInArrear / 30, 1, '>');

                InstallmentsDefaulted := Round((DefAmount / Loans."Loan Principle Repayment"), 1, '>');



                case DaysInArrear of
                    0 .. 30:
                        Loans."Loans Category-SASRA" := Loans."loans category-sasra"::Perfoming;
                    31 .. 90:
                        Loans."Loans Category-SASRA" := Loans."loans category-sasra"::Watch;
                    91 .. 180:
                        Loans."Loans Category-SASRA" := Loans."loans category-sasra"::Substandard;
                    181 .. 360:
                        Loans."Loans Category-SASRA" := Loans."loans category-sasra"::Doubtful;
                    else
                        Loans."Loans Category-SASRA" := Loans."loans category-sasra"::Loss;
                end;

                if DaysInArrear < 0 then
                    Loans."Loans Category-SASRA" := Loans."loans category-sasra"::Perfoming;


                SASRACategory.Init;
                SASRACategory."Loan No." := Loans."Loan No.";
                SASRACategory."Loan Category" := Loans."Loans Category-SASRA";
                SASRACategory."Loan Product Type" := Loans."Loan Product Type";
                SASRACategory."Member No." := Loans."Member No.";
                SASRACategory."Member Name" := Loans."Member Name";
                SASRACategory."Approved Amount" := Loans."Approved Amount";
                SASRACategory."Outstanding Principal" := Loans."Outstanding Principal";
                SASRACategory."Outstanding Interest" := Loans."Outstanding Interest";
                SASRACategory."Outstanding Penalty" := Loans."Outstanding Penalty";
                SASRACategory."Total Outstanding Balance" := Loans."Total Outstanding Balance";
                SASRACategory."Principal Expected" := ExpectedAmt;
                SASRACategory."Principal Paid" := AmtPaid;
                SASRACategory."Principal Arrears" := DefAmount;

                SASRACategory."Days in Arrears" := DaysInArrear;
                SASRACategory."Total Arrears" := SASRACategory."Outstanding Interest" + SASRACategory."Outstanding Penalty" + SASRACategory."Principal Arrears";
                SASRACategory."User Name" := UserId;
                SASRACategory."Account No." := Loans."Disbursement Account No";
                SASRACategory."Installments Defaulted" := InstallmentsDefaulted;
                SASRACategory."Issued Date" := "Disbursement Date";
                SASRACategory."As At" := AsAt;


                SASRACategory."Total Arrears" := SASRACategory."Outstanding Interest" + SASRACategory."Outstanding Penalty" + SASRACategory."Principal Arrears";
                if SASRACategory."Principal Arrears" = 0 then
                    SASRACategory."Total Arrears" := 0;

                SASRACategory."Issued Date" := "Disbursement Date";
                SASRACategory.Insert;

                CurrentRecordNo += 1;
                ProgressWindow.Update(2, CurrentRecordNo);
                ProgressWindow.Update(3, NoOfRecords);
                ProgressWindow.Update(1, ROUND(CurrentRecordNo / NoOfRecords * 10000, 1));
            end;

            trigger OnPostDataItem()
            begin
                ProgressWindow.Close;
            end;

            trigger OnPreDataItem()
            begin
                /*SASRACategory.RESET;
                IF SASRACategory.FINDFIRST THEN
                SASRACategory.DELETEALL;*/


                ProgressWindow.Open('Generating Categories:     @1@@@@@@@@@\'
                                            + 'Counter           #2#########'
                                            + 'Total             #3#########'
                                            + 'Press Esc to abort');

                NoOfRecords := Loans.Count;


                if AsAt = 0D then
                    AsAt := Today;




                Loans.SetFilter("Date Filter", '..%1', AsAt);

            end;
        }
    }

    requestpage
    {

        layout
        {
            area(content)
            {
                field(AsAt; AsAt)
                {
                    ApplicationArea = Basic;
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

    trigger OnPostReport()
    begin

        Commit;
        //Report.Run(50097,true,false,Loans);
    end;

    var
        ProgressWindow: Dialog;
        Counter: Integer;
        Accounts: Record "Savings Accounts";
        SASRACategory: Record "SACCO Categorization";
        EndDate: Date;
        CheckDate: Date;
        NoOfRecords: Integer;
        CurrentRecordNo: Integer;
        SaccoActivities: Codeunit "Sacco Activities";
        AmtDefaulted: Decimal;
        UserSetup: Record "User Setup";
        ExpectedAmt: Decimal;
        AmtPaid: Decimal;
        DefAmount: Decimal;
        DaysInArrear: Integer;
        ArrearsDate: Date;
        AsAt: Date;
        MDef: Integer;
        LoanRepaymentSchedule: Record "Loan Repayment Schedule";
        InstallmentsDefaulted: Integer;
        SaccoSetup: record "Sacco Setup";

    local procedure UpdateUserPostingDates()
    var
        GenSetup: Record "Sacco Setup";
        DF: DateFormula;
        FromDate: Date;
    begin

        FromDate := Today;
        GenSetup.Get;
        if GenSetup."Posting Date Limit" <> DF then begin
            FromDate := CalcDate('-' + Format(GenSetup."Posting Date Limit"), Today);
        end;

        UserSetup.Reset;
        UserSetup.SetFilter("Allow Posting From", '<>%1', FromDate);
        if UserSetup.FindFirst then
            UserSetup.ModifyAll("Allow Posting From", FromDate);


        UserSetup.Reset;
        UserSetup.SetFilter("Allow Posting To", '<>%1', Today);
        if UserSetup.FindFirst then
            UserSetup.ModifyAll("Allow Posting To", Today);
    end;
}

