
Report 50035 "Generate Loan Penalty"
{
    ProcessingOnly = true;
    UsageCategory = Tasks;

    dataset
    {
        dataitem(Loans; Loans)
        {
            DataItemTableView = where(Posted = const(true), "Disbursement Date" = filter(<> ''), "Stop Interest Due" = const(false), "Mobile Loan" = const(false));
            column(ReportForNavId_1; 1)
            {
            }

            trigger OnAfterGetRecord()
            var
                LRec: Record Loans;
                LastDate: Date;
                GracePeriod: DateFormula;
            begin
                Loans.CalcFields("Last Int. Due Date");
                NoOfRecords := Loans.Count;
                dWindow.Update(2, NoOfRecords);

                dWindow.Update(1, Loans."Member Name");
                CurrentRecordNo += 1;
                Exception := false;

                dWindow.Update(3, CurrentRecordNo);
                dWindow.Update(4, ROUND(CurrentRecordNo / NoOfRecords * 10000, 1));


                LRec.Reset;
                LRec.SetRange("Loan No.", Loans."Loan No.");
                LRec.SetFilter("Outstanding Principal", '<=0');
                if LRec.FindFirst then
                    CurrReport.Skip;


                ExpectedPayDate := SaccoActivities.GetLoanRePaymentDate(Loans, PDate);

                if ExpectedPayDate > Today then
                    ExpectedPayDate := CalcDate('-1M', ExpectedPayDate);

                PenaltyDate := ExpectedPayDate + SaccoSetup."Penalty Days From Exp. Pay Day";


                if ExpectedPayDate >= PDate then
                    CurrReport.Skip;

                if PenaltyDate <= PDate then begin

                    CLedger.Reset;
                    CLedger.SetRange("Loan No.", Loans."Loan No.");
                    CLedger.SetRange(Reversed, false);
                    CLedger.SetRange("Posting Date", CalcDate('-CM', PenaltyDate), CalcDate('CM', PenaltyDate));
                    CLedger.SetRange("Transaction Type", CLedger."transaction type"::"Penalty Due");
                    if CLedger.FindFirst then
                        CurrReport.Skip;


                    DefAmount := 0;
                    DaysInArrear := 0;
                    SaccoActivities.GetDefaultedAmount(Loans."Loan No.", PDate, ExpectedAmt, AmtPaid, DefAmount, DaysInArrear, ArrearsDate, true, GracePeriod);


                    LastDate := 0D;
                    LRec.Reset;
                    LRec.SetRange("Loan No.", Loans."Loan No.");
                    LRec.SetFilter("Date Filter", '..%1', PDate);
                    LRec.SetFilter("Total Outstanding Balance", '>0');
                    if LRec.FindFirst then begin
                        LRec.CalcFields("Outstanding Interest", "Outstanding Penalty", "Last Principal Pay Date");
                        DefAmount += LRec."Outstanding Penalty" + LRec."Outstanding Interest";
                        LastDate := LRec."Last Principal Pay Date";
                    end;


                    ////COPYSTR('Penalty Due: '+FORMAT(DaysInArrear)+' Days in Arrears - '+FORMAT(LastDate),1,50),

                    if DefAmount > 0 then begin


                        if DefAmount >= SaccoSetup."Minimum Amt to Penalize" then begin
                            LoanType.Get(Loans."Loan Product Type");
                            if LoanType."Penalty Percentage" > 0 then begin
                                PenAmt := ROUND(LoanType."Penalty Percentage" / 100 * DefAmount);

                                if PenAmt > 0 then begin
                                    SaccoActivities.JournalInsert(
                                        JTemplate,
                                        JBatch,
                                        Loans."Loan No.",
                                        PenaltyDate,
                                        Accttype::Credit,
                                        Loans."Member No.",
                                        CopyStr('Penalty Due' + ' ' + CopyStr(Format(PenaltyDate, 0, '<Month Text>'), 1, 3) + ' ' + Format(Date2dmy(PenaltyDate, 3)), 1, 50),
                                        Balaccttype::"G/L Account",
                                        LoanType."Loan Penalty Income [G/L]",
                                        PenAmt,
                                        Loans."Member No.",
                                        Loans."Loan No.",
                                        Transtype::"Penalty Due",
                                        Loans."Global Dimension 1 Code",
                                        Loans."Booking Branch",
                                        true
                                    );

                                end;
                            end;
                        end;
                    end;
                end;
            end;

            trigger OnPostDataItem()
            begin
                ///SaccoActivities.JournalPost(JTemplate,JBatch);

                dWindow.Close;
                Message('Process Completed\%1\%2', JTemplate, JBatch);
            end;

            trigger OnPreDataItem()
            var
                IntDate: Date;
            begin


                dWindow.Open('Generating Penalty:                 #1#########\'
                                    + 'Total Loans:                #2#########\'
                                    + 'Counter:                    #3#########\'
                                    + 'Progress:                   @4@@@@@@@@@\'
                                    + 'Press Esc to abort');



                SaccoSetup.Get;
                SaccoSetup.TestField("Penalty Days From Exp. Pay Day");


                if PDate = 0D then
                    PDate := Today;

                SaccoActivities.GetGeneralJournalTemplate(JTemplate, JBatch);

                SaccoActivities.JournalInit(JTemplate, JBatch);

                //Loans.SETRANGE("Loan No.",'BLN1757');
            end;
        }
    }

    requestpage
    {

        layout
        {
            area(content)
            {
                field("Posting Date"; PDate)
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

    var
        AcctType: Enum "Gen. Journal Account Type";
        BalAcctType: Enum "Gen. Journal Account Type";
        TransType: Enum "Transaction Type Enum";
        ExpectedAmt: Decimal;
        AmtPaid: Decimal;
        DefAmount: Decimal;
        DaysInArrear: Integer;
        ArrearsDate: Date;
        LoanType: Record "Product Setup";
        DocNo: Code[20];
        PDate: Date;
        "Document No.": Code[20];
        LoanAmount: Decimal;
        CustMember: Record Members;
        CurrDate: Date;
        FirstMonthDate: Date;
        CurrMonth: Date;
        MidDate: Date;
        EndDate: Date;
        LastMonthDate: Date;
        FirstDay: Date;
        FirstDate: Date;
        IntCharged: Decimal;
        Principle: Decimal;
        MonthDays: Integer;
        dWindow: Dialog;
        CurrentRecordNo: Integer;
        NoOfRecords: Integer;
        SaccoActivities: Codeunit "Sacco Activities";
        BillDate: Date;
        Exception: Boolean;
        ProdFact: Record "Product Setup";
        Options: Option "Generate & Post","Generate Only";
        SaccoSetup: Record "Sacco Setup";
        IntDueDate: Date;
        CLedger: Record "Credit Ledger Entry";
        ExpectedPayDate: Date;
        MemberActivities: Codeunit "Member Activities";
        PenaltyDate: Date;
        JTemplate: Code[10];
        JBatch: Code[10];
        PenAmt: Decimal;
}

