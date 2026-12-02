Report 50106 "Sasra Appendix III Report"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Sasra Appendix III Report.rdlc';

    dataset
    {
        dataitem(Classification; "Sasra Sectorial Level 2")
        {
            column(ReportForNavId_1; 1)
            {
            }
            column(MainSector_Classification; Classification."Main Sector")
            {
            }
            column(MainSectorName_Classification; Classification."Main Sector Description")
            {
            }
            column(SubSectorLevel1_Classification; Classification."Sub-Sector Level 1 Code")
            {
            }
            column(SubSectorLevel1Name_Classification; Classification."Sub-Sector Level 1 Description")
            {
            }
            column(SubSectorLevel2_Classification; Classification."Sub-Sector Level 2 Code")
            {
            }
            column(SubSectorLevel2Name_Classification; Classification."Sub-Sector Level 2 Description")
            {
            }
            column(CompanyInfoName; CompanyInfo.Name)
            {
            }
            column(Amt; Amt)
            {
            }
            column(Q1; Q1)
            {
            }
            column(Q2; Q2)
            {
            }
            column(Q3; Q3)
            {
            }
            column(Q4; Q4)
            {
            }
            column(AsAt; AsAt)
            {
            }
            column(Year; Year)
            {
            }
            column(EDate; EDate)
            {
            }
            column(TestDate; TestDate)
            {
            }
            column(SDate; SDate)
            {
            }

            trigger OnAfterGetRecord()
            begin
                Amt := 0;
                LoanBal := 0;
                LoanCount := 0;
                PerformingBal := 0;
                NonPerformingBal := 0;
                Q1 := 0;
                Q2 := 0;
                Q3 := 0;
                Q4 := 0;

                Loans.Reset;
                Loans.SetRange(Posted, true);
                if IssuedDateFilter <> '' then
                    Loans.SetFilter("Disbursement Date", IssuedDateFilter);
                Loans.SetRange("Sub-Sector Level 2 Code", Classification."Sub-Sector Level 2 Code");
                // Loans.SetRange("Main Sector Code", Classification."Main Sector");
                //Loans.SETFILTER("Date Filter",'..%1',AsAt);
                //Loans.SETFILTER("Outstanding Balance",'<>0');
                if LoanNo <> '' then
                    Loans.SetRange("Loan No.", LoanNo);
                if Loans.FindFirst then begin
                    repeat
                        TestDate := SDate;
                        //Loans.CALCFIELDS("Outstanding Balance");
                        if SasraSectorialTemplate.Get(Loans."Loan No.") then
                            Amt += Loans."Approved Amount";
                    //if SasraSectorialTemplate.Get(Loans."Loan No.") then begin


                    // if (Loans."Disbursement Date" >= CalcDate('-CM', TestDate)) and (Loans."Disbursement Date" <= CalcDate('3M-1D', TestDate)) then begin
                    //     Q1 += Loans."Approved Amount";
                    // end;

                    // TestDate := CalcDate('3M', TestDate);
                    // if (Loans."Disbursement Date" >= CalcDate('-CM', TestDate)) and (Loans."Disbursement Date" <= CalcDate('3M-1D', TestDate)) then begin
                    //     Q2 += Loans."Approved Amount";
                    // end;
                    // TestDate := CalcDate('3M', TestDate);
                    // if (Loans."Disbursement Date" >= CalcDate('-CM', TestDate)) and (Loans."Disbursement Date" <= CalcDate('3M-1D', TestDate)) then begin
                    //     Q3 += Loans."Approved Amount";
                    // end;
                    // TestDate := CalcDate('3M', TestDate);
                    // if (Loans."Disbursement Date" >= CalcDate('-CM', TestDate)) and (Loans."Disbursement Date" <= CalcDate('3M-1D', TestDate)) then begin
                    //     Q4 += Loans."Approved Amount";
                    // end;
                    // Loans.CalcFields("Outstanding Principal");
                    // LoanBal += Loans."Outstanding Principal";
                    // LoanCount += 1;

                    //SActivities.GetDefaultedAmount();
                    //end;
                    until Loans.Next = 0;
                end;

                // Amt := Q1; //+ Q2 + Q3 + Q4);
            end;

            trigger OnPreDataItem()
            begin
                if AsAt = 0D then
                    AsAt := Today;
                Year := Date2DMY(SDate, 3);

                IssuedDateFilter := '';
                if (SDate <> 0D) or (EDate <> 0D) then begin

                    if (SDate <> 0D) and (EDate = 0D) then
                        IssuedDateFilter := Format(SDate) + '..';

                    if (SDate = 0D) and (EDate <> 0D) then
                        IssuedDateFilter := '..' + Format(EDate);

                    if (SDate <> 0D) and (EDate <> 0D) then
                        IssuedDateFilter := Format(SDate) + '..' + Format(EDate);
                end;
            end;
        }
    }

    requestpage
    {

        layout
        {
            area(content)
            {

                group("Loan Issued Between")
                {
                    field("Start Date"; SDate)
                    {
                        ApplicationArea = Basic;
                    }
                    field("End Date"; EDate)
                    {
                        ApplicationArea = Basic;
                    }

                    field(LoanNo; LoanNo)
                    {
                        ApplicationArea = basic;
                        TableRelation = Loans;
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
        Q1: Decimal;
        TestDate: Date;
        Q2: Decimal;
        Q3: Decimal;
        Q4: Decimal;
        Amt: Decimal;
        Loans: Record Loans;
        AsAt: Date;
        SDate: Date;
        EDate: Date;
        IssuedDateFilter: Text;
        SasraSectorialTemplate: Record "Sasra - Annex 1 Tabke 1";
        LoanBal: Decimal;
        LoanCount: Integer;
        PerformingBal: Decimal;
        NonPerformingBal: Decimal;
        SActivities: Codeunit "Sacco Activities";
        LoanNo: Code[20];
        CompanyInfo: Record "Company Information";
        Year: Integer;
}

