
Report 50080 "Update Guarantor Commitment"
{
    ProcessingOnly = true;
    UsageCategory = ReportsandAnalysis;

    dataset
    {
        dataitem(LoanG; "Loan Security")
        {
            column(ReportForNavId_1; 1)
            {
            }

            trigger OnAfterGetRecord()
            var
                PSetup: Record "Product Setup";
                DepAmt: Decimal;
                Savings: Record "Savings Accounts";
                ReleaseGuarantor: Boolean;
                Mult: Decimal;
            begin


                CurrentRecordNo += 1;
                //if not Loans.Get(LoanG."Loan No.") then begin
                //  LoanG.Delete();
                //  CurrReport.Skip();
                //end;
                if Loans.Get(LoanG."Loan No.") then begin


                    Loans.CalcFields("Total Guaranteed", "Outstanding Principal", "Total Outstanding Balance");


                    LoanG."Total Committed" := LoanG."Amount Guaranteed";

                    Loans.CalcFields("Total Guaranteed");
                    if (Loans."Total Guaranteed") > 0 then
                        LoanG."Current Committed" := ROUND(LoanG."Amount Guaranteed" / (Loans."Total Guaranteed") * Loans."Outstanding Principal", 0.01, '>');

                    LoanG.Modify;
                end;

                dWindow.Update(2, CurrentRecordNo);
                dWindow.Update(3, NoOfRecords);
                dWindow.Update(1, ROUND(CurrentRecordNo / NoOfRecords * 10000, 1));
            end;

            trigger OnPostDataItem()
            begin
                dWindow.Close;
                Message('Completed');
            end;

            trigger OnPreDataItem()
            begin

                dWindow.Open('Updating Accounts:        @1@@@@@@@@@\'
                                            + 'Counter   #2#########'
                                            + 'Total     #3#########'
                                            + 'Press Esc to abort');





                NoOfRecords := LoanG.Count;
                //LoanG.SETRANGE("Loan No.",'BLN3159');
                //LoanG.SETRANGE("Guarantor Type",LoanG."Guarantor Type"::Collateral);
            end;
        }
    }

    requestpage
    {

        layout
        {
        }

        actions
        {
        }
    }

    labels
    {
    }

    var
        dWindow: Dialog;
        NoOfRecords: Integer;
        CurrentRecordNo: Integer;
        Paid: Decimal;
        Expected: Decimal;
        Variance: Decimal;
        Loans: Record Loans;
        Jtemplate: Code[10];
        JBatch: Code[10];
        DocNo: Code[20];
        PDate: Date;
        AcctType: Option "G/L Account",Customer,Vendor,"Bank Account","Fixed Asset","IC Partner",Savings,Credit,Member;
        TransType: Option " ",Loan,Repayment,"Interest Due","Interest Paid",Bills,Appraisal,"Ledger Fee";
        ProductSetup: Record "Product Setup";
        Members: Record Members;
        DepType: Record "Product Setup";
}

