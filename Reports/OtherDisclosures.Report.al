Report 50324 "Other Disclosures"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Other Disclosures.rdlc';

    dataset
    {
        dataitem(Company; "Company Information")
        {
            column(ReportForNavId_1; 1)
            {
            }
            column(AsAt; AsAt)
            {
            }
            column(Date; Date)
            {
            }
            column(FinancialYear; FinancialYear)
            {
            }
            column(name; Company.Name)
            {
            }
            column(Grossnonperformingloan; Grossnonperformingloan)
            {
            }
            column(GrossnonperformingloanLast; GrossnonperformingloanLast)
            {
            }
            column(Interestinsuspense; Interestinsuspense)
            {
            }
            column(InterestinsuspenseLast; InterestinsuspenseLast)
            {
            }
            column(Totalnonperformingloan; Totalnonperformingloan)
            {
            }
            column(TotalnonperformingloanLast; TotalnonperformingloanLast)
            {
            }
            column(Directors; Directors)
            {
            }
            column(DirectorsLast; DirectorsLast)
            {
            }
            column(Employees; Employees)
            {
            }
            column(EmployeesLast; EmployeesLast)
            {
            }
            column(Totalinsiderloans; Totalinsiderloans)
            {
            }
            column(TotalinsiderloansLast; TotalinsiderloansLast)
            {
            }
            column(Allowanceforloanloss; Allowanceforloanloss)
            {
            }
            column(Netnonperformingloans; Netnonperformingloans)
            {
            }
            column(AllowanceforloanlossLast; AllowanceforloanlossLast)
            {
            }
            column(NetnonperformingloansLast; NetnonperformingloansLast)
            {
            }
            column(othercontigentliabilities; othercontigentliabilities)
            {
            }
            column(Guaranteesandcommitments; Guaranteesandcommitments)
            {
            }
            column(totalcontingentliabilities; totalcontingentliabilities)
            {
            }
            column(Corecapital; Corecapital)
            {
            }
            column(CorecapitaltoTotalassetratio; CorecapitaltoTotalassetratio)
            {
            }
            column(liquidityRatio; liquidityRatio)
            {
            }
            column(CorecapitalLast; CorecapitalLast)
            {
            }
            column(CorecapitaltoTotalassetratioNew; CorecapitaltoTotalassetratioNew)
            {
            }
            column(CorecapitaltoTotalassetratioNewLast; CorecapitaltoTotalassetratioNewLast)
            {
            }
            column(Excess1; Excess1)
            {
            }
            column(Excess11; Excess11)
            {
            }
            column(Depositsliabilitiesratio; Depositsliabilitiesratio)
            {
            }
            column(DepositsliabilitiesratioLast; DepositsliabilitiesratioLast)
            {
            }
            column(CorecapitalDepositsliabilities; CorecapitalDepositsliabilities)
            {
            }
            column(CorecapitalDepositsliabilitiesLast; CorecapitalDepositsliabilitiesLast)
            {
            }
            column(xcessdeficiency; xcessdeficiency)
            {
            }
            column(xcessdeficiencyLast; xcessdeficiencyLast)
            {
            }
            column(Ratio2; Ratio2)
            {
            }
            column(Ratio; Ratio)
            {
            }
            column(ExcessLiquidity; ExcessLiquidity)
            {
            }
            column(ExcessLiquidityLast; ExcessLiquidityLast)
            {
            }
            column(coreCapitalTotalRatio; coreCapitalTotalRatio)
            {
            }
            column(TotalCoreCapital; TotalCoreCapital)
            {
            }

            trigger OnAfterGetRecord()
            begin
                //gross non performing loan
                Grossnonperformingloan := 0;
                LoansRegister.Reset;
                LoansRegister.SetFilter(LoansRegister."Loans Category-SASRA", '%1|%2|%3', LoansRegister."Loans Category-SASRA"::Substandard, LoansRegister."Loans Category-SASRA"::Doubtful, LoansRegister."Loans Category-SASRA"::Loss);
                //LoansRegister.SETFILTER("Loans Category-NEW",'%1|%2|%3',LoansRegister."Loans Category-NEW"::Substandard,LoansRegister."Loans Category-NEW"::Doubtful,LoansRegister."Loans Category-NEW"::Loss);
                LoansRegister.SetFilter(LoansRegister."Date filter", DateFilter);
                LoansRegister.SetFilter(LoansRegister."Outstanding Principal", '<>%1', 0);
                LoansRegister.SetAutocalcFields("Outstanding Principal");
                if LoansRegister.FindSet then begin
                    repeat
                        //IF LoansRegister."Loans Category-SASRA" = LoansRegister."Loans Category-SASRA"::Substandard THEN
                        Grossnonperformingloan += LoansRegister."Outstanding Principal";
                    until LoansRegister.Next = 0;
                end;
                GrossnonperformingloanLast := 0;
                LoansRegister.Reset;
                LoansRegister.SetFilter(LoansRegister."Loans Category-SASRA", '%1|%2|%3', LoansRegister."Loans Category-SASRA"::Substandard, LoansRegister."Loans Category-SASRA"::Doubtful, LoansRegister."Loans Category-SASRA"::Loss);
                //LoansRegister.SETFILTER("Loans Category-NEW",'%1|%2|%3',LoansRegister."Loans Category-NEW"::Substandard,LoansRegister."Loans Category-NEW"::Doubtful,LoansRegister."Loans Category-NEW"::Loss);
                LoansRegister.SetFilter(LoansRegister."Date filter", LastYearFilter);
                LoansRegister.SetFilter(LoansRegister."Outstanding Principal", '<>%1', 0);
                LoansRegister.SetAutocalcFields("Outstanding Principal");
                if LoansRegister.FindSet then begin
                    repeat
                        GrossnonperformingloanLast += LoansRegister."Outstanding Principal";
                    until LoansRegister.Next = 0;
                end;
                //interest in suspense
                Interestinsuspense := 0;
                LoansRegister.Reset;
                LoansRegister.SetFilter(LoansRegister."Loans Category-SASRA", '%1|%2|%3', LoansRegister."Loans Category-SASRA"::Substandard, LoansRegister."Loans Category-SASRA"::Doubtful, LoansRegister."Loans Category-SASRA"::Loss);
                //LoansRegister.SETFILTER("Loans Category-NEW",'%1|%2|%3',LoansRegister."Loans Category-NEW"::Substandard,LoansRegister."Loans Category-NEW"::Doubtful,LoansRegister."Loans Category-NEW"::Loss);
                LoansRegister.SetFilter(LoansRegister."Date filter", DateFilterCurrent);
                LoansRegister.SetFilter(LoansRegister."Outstanding Interest", '<>%1', 0);
                LoansRegister.SetAutocalcFields("Outstanding Interest");
                if LoansRegister.FindSet then begin
                    repeat
                        Interestinsuspense += LoansRegister."Outstanding Interest";
                    until LoansRegister.Next = 0;
                end;
                InterestinsuspenseLast := 0;
                LoansRegister.Reset;
                LoansRegister.SetFilter(LoansRegister."Loans Category-SASRA", '%1|%2|%3', LoansRegister."Loans Category-SASRA"::Substandard, LoansRegister."Loans Category-SASRA"::Doubtful, LoansRegister."Loans Category-SASRA"::Loss);
                //LoansRegister.SETFILTER("Loans Category-NEW",'%1|%2|%3',LoansRegister."Loans Category-NEW"::Substandard,LoansRegister."Loans Category-NEW"::Doubtful,LoansRegister."Loans Category-NEW"::Loss);
                LoansRegister.SetFilter(LoansRegister."Date filter", LastYearFilter);
                LoansRegister.SetFilter(LoansRegister."Outstanding Interest", '<>%1', 0);
                LoansRegister.SetAutocalcFields("Outstanding Interest");
                if LoansRegister.FindSet then begin
                    repeat
                        InterestinsuspenseLast += LoansRegister."Outstanding Interest";
                    until LoansRegister.Next = 0;
                end;

                //INSIDER LOANS
                Employees := 0;
                Directors := 0;
                LoansRegister.Reset;
                LoansRegister.SetFilter(LoansRegister."Date filter", DateFilter);
                LoansRegister.SetFilter(LoansRegister."Outstanding Principal", '>%1', 0);
                LoansRegister.SetRange(Posted, true);
                LoansRegister.SetAutocalcFields("Outstanding Principal");
                if LoansRegister.FindSet then begin
                    repeat
                        if LoansRegister."Disbursement Date" <> 0D then begin

                            if LoansRegister."Repayment Start Date" <> 0D then begin

                                if LoansRegister.Installments <> 0 then begin

                                    MembersRegister.Reset;
                                    MembersRegister.SetRange("No.", LoansRegister."Member No.");
                                    MembersRegister.SetRange("Member Category", MembersRegister."Member category"::"Staff Members");
                                    if MembersRegister.FindFirst then
                                        Employees += LoansRegister."Outstanding Principal";
                                    Deposits := 0;

                                    MembersRegister.Reset;
                                    MembersRegister.SetRange("No.", LoansRegister."Member No.");
                                    //MembersRegister.SetRange("Member Category", MembersRegister."Member category"::"Board Members");
                                    MembersRegister.Setfilter("Member Category", '%1', MembersRegister."Member category"::"Board Members");
                                    if MembersRegister.FindFirst then begin
                                        /*Deposits := MemberActivities.GetAccountBalance(Legacy.GetDepositAccount(LoansRegister."Member No."));

                                        if LastNo = MembersRegister."No." then
                                            Deposits := 0;

                                        LastNo := MembersRegister."No.";
                                        if Deposits > 0 then
                                        */
                                        Directors += LoansRegister."Outstanding Principal";

                                        //Message('Member No ' + MembersRegister."No." + ' balance ' + format(LoansRegister."Outstanding Principal") + ' total ' + format(Directors));
                                    end;
                                end;
                            end;
                        end;

                    until LoansRegister.Next = 0;
                end;

                EmployeesLast := 0;
                DirectorsLast := 0;
                LoansRegister.Reset;
                LoansRegister.SetFilter(LoansRegister."Date filter", LastYearFilter);
                LoansRegister.SetFilter(LoansRegister."Outstanding Principal", '>%1', 0);
                LoansRegister.SetRange(Posted, true);
                LoansRegister.SetAutocalcFields("Outstanding Principal");
                if LoansRegister.FindSet then begin
                    repeat
                        MembersRegister.Reset;
                        MembersRegister.SetRange("No.", LoansRegister."Member No.");
                        MembersRegister.SetRange("Member Category", MembersRegister."Member category"::"Staff Members");
                        MembersRegister.Setrange("Employer Code", 'BIB01');
                        if MembersRegister.FindFirst then
                            EmployeesLast += LoansRegister."Outstanding Principal";

                        MembersRegister.Reset;
                        MembersRegister.SetRange("No.", LoansRegister."Member No.");
                        MembersRegister.Setfilter("Member Category", '%1', MembersRegister."Member category"::"Board Members");
                        if MembersRegister.FindFirst then
                            DirectorsLast += LoansRegister."Outstanding Principal";
                    until LoansRegister.Next = 0;
                end;


                Totalinsiderloans := Directors + Employees;
                TotalinsiderloansLast := DirectorsLast + EmployeesLast;

                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."Other Disclosure2", GLAccount."other disclosure2"::ProvisionforLoanLoss);
                if GLAccount.FindSet then begin

                    repeat
                        Allowanceforloanloss := 0;

                        GLEntry.Reset;
                        GLEntry.SetFilter(GLEntry."G/L Account No.", '%1', GLAccount."No.");
                        GLEntry.SetFilter(GLEntry."Posting Date", LastYearFilter);
                        GLEntry.SetRange(GLEntry.Reversed, false);
                        if GLEntry.FindSet then begin

                            GLEntry.CalcSums(Amount);
                            AllowanceforloanlossLast += GLEntry.Amount * -1;

                        end;
                    //TAllowanceforloanloss:=TAllowanceforloanloss+Allowanceforloanloss;

                    until GLAccount.Next = 0;
                end;

                //curr allowance for loan loss
                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."Other Disclosure2", GLAccount."other disclosure2"::ProvisionforLoanLoss);
                if GLAccount.FindSet then begin

                    repeat
                        Allowanceforloanloss := 0;

                        GLEntry.Reset;
                        GLEntry.SetFilter(GLEntry."G/L Account No.", '%1', GLAccount."No.");
                        GLEntry.SetFilter(GLEntry."Posting Date", DateFilter);
                        GLEntry.SetRange(GLEntry.Reversed, false);
                        if GLEntry.FindSet then begin

                            GLEntry.CalcSums(Amount);
                            Allowanceforloanloss += GLEntry.Amount * -1;

                        end;
                    // TAllowanceforloanlossCur:=TAllowanceforloanlossCur+AllowanceforloanlossCur;

                    until GLAccount.Next = 0;
                end;
                Totalnonperformingloan := Grossnonperformingloan - Interestinsuspense;
                TotalnonperformingloanLast := GrossnonperformingloanLast - InterestinsuspenseLast;
                Netnonperformingloans := Totalnonperformingloan - Allowanceforloanloss;
                NetnonperformingloansLast := TotalnonperformingloanLast - AllowanceforloanlossLast;
                // MESSAGE('%1|%2',TAllowanceforloanloss,TAllowanceforloanlossCur);
                //corecapital

                CorecapitalNEw := 0;
                "::CoreCapital" := 0;

                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."Other Disclosure", GLAccount."other disclosure"::CoreCapital);
                if GLAccount.FindSet then begin
                    repeat
                        GLEntry.Reset;
                        GLEntry.SetFilter(GLEntry."G/L Account No.", '%1', GLAccount."No.");
                        GLEntry.SetFilter(GLEntry."Posting Date", DateFilter);
                        GLEntry.SetRange(GLEntry.Reversed, false);
                        if GLEntry.FindSet then begin
                            GLEntry.CalcSums(Amount);
                            "::CoreCapital" += GLEntry.Amount;
                        end;
                    until GLAccount.Next = 0;
                end;

                //MESSAGE('::CoreCapital%1',"::CoreCapital");
                "13008..13010" := 0;
                GLAccount.Reset;
                GLAccount.SetFilter("No.", '11101..11106');
                if GLAccount.FindSet then begin
                    repeat
                        GLEntry.Reset;
                        GLEntry.SetFilter(GLEntry."G/L Account No.", '%1', GLAccount."No.");
                        GLEntry.SetFilter(GLEntry."Posting Date", DateFilter);
                        GLEntry.SetRange(GLEntry.Reversed, false);
                        if GLEntry.FindSet then begin
                            GLEntry.CalcSums(Amount);
                            CorecapitalNEw += GLEntry.Amount;
                            "13008..13010" += GLEntry.Amount;
                        end;
                    until GLAccount.Next = 0;
                end;
                //MESSAGE('13008..13010: %1',"13008..13010");

                //f
                "..999999" := 0;
                GLAccount.Reset;
                GLAccount.SetFilter("No.", '59999');
                GLAccount.SetFilter("Date Filter", DateFilter);
                if GLAccount.FindSet then begin
                    repeat
                        GLAccount.CalcFields("Net Change");
                        CorecapitalNEw += GLAccount."Net Change" / 2;
                        "..999999" += GLAccount."Net Change" / 2;
                    //MESSAGE('%1',GLAccount."Net Change"/2);
                    until GLAccount.Next = 0;
                end;
                //MESSAGE('999999 : %1',"..999999");


                GLAccount.Reset;
                GLAccount.SetFilter("No.", '20105');
                GLAccount.SetFilter("Date Filter", DateFilter);
                if GLAccount.FindSet then begin
                    repeat
                        GLAccount.CalcFields("Net Change");
                        CorecapitalNEw -= GLAccount."Net Change";
                    until GLAccount.Next = 0;
                end;


                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."Other Disclosure", GLAccount."other disclosure"::CoreCapital);
                if GLAccount.FindSet then begin

                    repeat

                        GLEntry.Reset;
                        GLEntry.SetFilter(GLEntry."G/L Account No.", '%1', GLAccount."No.");
                        GLEntry.SetFilter(GLEntry."Posting Date", LastYearFilter);
                        GLEntry.SetRange(GLEntry.Reversed, false);
                        if GLEntry.FindSet then begin

                            GLEntry.CalcSums(Amount);
                            CorecapitalNEwLst += GLEntry.Amount;

                        end;


                    until GLAccount.Next = 0;
                end;



                GLAccount.Reset;
                GLAccount.SetFilter("No.", '11101..11106');
                if GLAccount.FindSet then begin
                    repeat
                        GLEntry.Reset;
                        GLEntry.SetFilter(GLEntry."G/L Account No.", '%1', GLAccount."No.");
                        GLEntry.SetFilter(GLEntry."Posting Date", LastYearFilter);
                        GLEntry.SetRange(GLEntry.Reversed, false);
                        if GLEntry.FindSet then begin
                            GLEntry.CalcSums(Amount);
                            CorecapitalNEwLst += GLEntry.Amount;
                        end;
                    until GLAccount.Next = 0;
                end;

                GLAccount.Reset;
                GLAccount.SetFilter("No.", '59999');
                GLAccount.SetFilter("Date Filter", LastYearFilter);
                if GLAccount.FindSet then begin
                    repeat
                        GLAccount.CalcFields("Net Change");
                        CorecapitalNEwLst += GLAccount."Net Change" / 2;
                    until GLAccount.Next = 0;
                end;
                //ledger 30004
                GLAccount.Reset;
                GLAccount.SetFilter("No.", '20105');
                GLAccount.SetFilter("Date Filter", LastYearFilter);
                if GLAccount.FindSet then begin
                    repeat
                        GLAccount.CalcFields("Net Change");
                        CorecapitalNEwLst -= GLAccount."Net Change";
                    until GLAccount.Next = 0;
                end;









                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."Other Disclosure", GLAccount."other disclosure"::DeductionC);
                if GLAccount.FindSet then begin

                    repeat

                        GLEntry.Reset;
                        GLEntry.SetFilter(GLEntry."G/L Account No.", '%1', GLAccount."No.");
                        GLEntry.SetFilter(GLEntry."Posting Date", LastYearFilter);
                        GLEntry.SetRange(GLEntry.Reversed, false);
                        if GLEntry.FindSet then begin

                            GLEntry.CalcSums(Amount);
                            DeductionLast += GLEntry.Amount;

                        end;


                    until GLAccount.Next = 0;
                end;

                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."Other Disclosure", GLAccount."other disclosure"::DeductionC);
                if GLAccount.FindSet then begin

                    repeat

                        GLEntry.Reset;
                        GLEntry.SetFilter(GLEntry."G/L Account No.", '%1', GLAccount."No.");
                        GLEntry.SetFilter(GLEntry."Posting Date", DateFilterCurrent);
                        GLEntry.SetRange(GLEntry.Reversed, false);
                        if GLEntry.FindSet then begin

                            GLEntry.CalcSums(Amount);
                            DeductionNew += GLEntry.Amount;

                        end;


                    until GLAccount.Next = 0;
                end;
                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."No.", '59999');
                GLAccount.SetFilter(GLAccount."Date Filter", DateFilter);
                GLAccount.SetAutocalcFields("Balance at Date");
                if GLAccount.Find('-') then begin
                    CurrentyearSuplus += GLAccount."Balance at Date";
                end;

                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."No.", '59999');
                GLAccount.SetFilter(GLAccount."Date Filter", LastYearFilter);
                GLAccount.SetAutocalcFields("Balance at Date");
                if GLAccount.Find('-') then begin
                    CurrentyearSuplusLast += GLAccount."Balance at Date";
                end;

                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."No.", '19999');
                GLAccount.SetFilter(GLAccount."Date Filter", LastYearFilter);
                GLAccount.SetAutocalcFields("Balance at Date");
                if GLAccount.Find('-') then begin
                    totalassetsPBSheetLast += GLAccount."Balance at Date";
                end;

                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."No.", '19999');
                GLAccount.SetFilter(GLAccount."Date Filter", DateFilterCurrent);
                GLAccount.SetAutocalcFields("Balance at Date");
                if GLAccount.Find('-') then begin
                    totalassetsPBSheet += GLAccount."Balance at Date";
                end;
                //MESSAGE('%1|%2',DeductionLast,DeductionNew);
                Corecapital := (CorecapitalNEw) * -1;
                //Corecapital:=(CorecapitalNEw+CurrentyearSuplus+DeductionNew)*-1;
                CorecapitalLast := (CorecapitalNEwLst) * -1;
                //CorecapitalLast:=(CorecapitalNEwLst+CurrentyearSuplusLast+DeductionLast)*-1;

                CorecapitaltoTotalassetratioNew := Corecapital / totalassetsPBSheet;
                //*********** to be uncommented on LIVE ENV ******************

                // CorecapitaltoTotalassetratioNewLast := CorecapitalLast / totalassetsPBSheetLast;
                //Excess1:=CorecapitaltoTotalassetratioNew-0.08;
                Excess11 := CorecapitaltoTotalassetratioNewLast - 0.08;
                //de[posit liabilites

                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."Other Disclosure", GLAccount."other disclosure"::DepositLiabilites);
                if GLAccount.FindSet then begin

                    repeat

                        GLEntry.Reset;
                        GLEntry.SetFilter(GLEntry."G/L Account No.", '%1', GLAccount."No.");
                        GLEntry.SetFilter(GLEntry."Posting Date", LastYearFilter);
                        GLEntry.SetRange(GLEntry.Reversed, false);
                        if GLEntry.FindSet then begin

                            GLEntry.CalcSums(Amount);
                            depositliabilitesLast += GLEntry.Amount * -1;

                        end;


                    until GLAccount.Next = 0;
                end;


                //********** TO BE UNCOMMENTED ON LIVE ENV. ***********************************************************
                //CorecapitalDepositsliabilitiesLast := CorecapitalLast / depositliabilitesLast;
                //xcessdeficiency:=CorecapitalDepositsliabilities-0.05;
                xcessdeficiencyLast := CorecapitalDepositsliabilitiesLast - 0.08;
                //liabilities
                //LiquidityC1 Other Disclosures
                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."Other Disclosure", GLAccount."other disclosure"::Liquidity);
                if GLAccount.FindSet then begin

                    repeat

                        GLEntry.Reset;
                        GLEntry.SetFilter(GLEntry."G/L Account No.", '%1', GLAccount."No.");
                        GLEntry.SetFilter(GLEntry."Posting Date", DateFilter);
                        GLEntry.SetRange(GLEntry.Reversed, false);
                        if GLEntry.FindSet then begin

                            GLEntry.CalcSums(Amount);
                            LiquidityC += GLEntry.Amount;

                        end;

                    until GLAccount.Next = 0;
                end;


                //LiquidityC2 Other Disclosures2
                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."Other Disclosure2", GLAccount."other disclosure2"::liquidity);
                if GLAccount.FindSet then begin

                    repeat

                        GLEntry.Reset;
                        GLEntry.SetFilter(GLEntry."G/L Account No.", '%1', GLAccount."No.");
                        GLEntry.SetFilter(GLEntry."Posting Date", DateFilter);
                        GLEntry.SetRange(GLEntry.Reversed, false);
                        if GLEntry.FindSet then begin

                            GLEntry.CalcSums(Amount);
                            LiquidityC += GLEntry.Amount;

                        end;

                    until GLAccount.Next = 0;
                end;


                //LiquidityL1 Other Disclosures
                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."Other Disclosure", GLAccount."other disclosure"::Liquidity);
                if GLAccount.FindSet then begin

                    repeat

                        GLEntry.Reset;
                        GLEntry.SetFilter(GLEntry."G/L Account No.", '%1', GLAccount."No.");
                        GLEntry.SetFilter(GLEntry."Posting Date", LastYearFilter);
                        GLEntry.SetRange(GLEntry.Reversed, false);
                        if GLEntry.FindSet then begin

                            GLEntry.CalcSums(Amount);
                            LiquidityL += GLEntry.Amount;

                        end;

                    until GLAccount.Next = 0;
                end;


                //LiquidityL2 Other Disclosures2
                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."Other Disclosure2", GLAccount."other disclosure2"::liquidity);
                if GLAccount.FindSet then begin

                    repeat

                        GLEntry.Reset;
                        GLEntry.SetFilter(GLEntry."G/L Account No.", '%1', GLAccount."No.");
                        GLEntry.SetFilter(GLEntry."Posting Date", LastYearFilter);
                        GLEntry.SetRange(GLEntry.Reversed, false);
                        if GLEntry.FindSet then begin

                            GLEntry.CalcSums(Amount);
                            LiquidityL += GLEntry.Amount;

                        end;

                    until GLAccount.Next = 0;
                end;
                //other liabilities

                //LiabilitiesC1 Other Disclosures
                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."Other Disclosure", GLAccount."other disclosure"::OtherLiabilities);
                if GLAccount.FindSet then begin

                    repeat

                        GLEntry.Reset;
                        GLEntry.SetFilter(GLEntry."G/L Account No.", '%1', GLAccount."No.");
                        GLEntry.SetFilter(GLEntry."Posting Date", DateFilter);
                        GLEntry.SetRange(GLEntry.Reversed, false);
                        if GLEntry.FindSet then begin

                            GLEntry.CalcSums(Amount);
                            LiabilitiesC += GLEntry.Amount;

                        end;

                    until GLAccount.Next = 0;
                end;


                //LiabilitiesC2 Other Disclosures2 EXTRA
                /*GLAccount.RESET;
                GLAccount.SETRANGE(GLAccount."Other Disclosure2",GLAccount."Other Disclosure2"::liquidity);
                IF GLAccount.FINDSET THEN BEGIN
                
                  REPEAT
                
                  GLEntry.RESET;
                  GLEntry.SETFILTER(GLEntry."G/L Account No.",'%1',GLAccount."No.");
                  GLEntry.SETFILTER(GLEntry."Posting Date",DateFilter);
                  GLEntry.SETRANGE(GLEntry.Reversed,FALSE);
                  IF GLEntry.FINDSET THEN
                    BEGIN
                
                    GLEntry.CALCSUMS(Amount);
                    LiabilitiesC+=GLEntry.Amount;
                
                    END;
                
                  UNTIL GLAccount.NEXT=0;
                  END;
                
                */
                //LiabilitiesL1 Other Disclosures
                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."Other Disclosure", GLAccount."other disclosure"::OtherLiabilities);
                if GLAccount.FindSet then begin

                    repeat

                        GLEntry.Reset;
                        GLEntry.SetFilter(GLEntry."G/L Account No.", '%1', GLAccount."No.");
                        GLEntry.SetFilter(GLEntry."Posting Date", LastYearFilter);
                        GLEntry.SetRange(GLEntry.Reversed, false);
                        if GLEntry.FindSet then begin

                            GLEntry.CalcSums(Amount);
                            LiabilitiesL += GLEntry.Amount;

                        end;

                    until GLAccount.Next = 0;
                end;
                //************************** TO BE UNCOMMENTED ON LIVE ENV. ****************************************
                // Ratio := (LiquidityC / LiabilitiesC) * -1;
                //  Ratio2 := (LiquidityL / LiabilitiesL) * -1;
                ExcessLiquidity := Ratio - 0.1;
                ExcessLiquidityLast := Ratio2 - 0.1;






                //START OF LIQUIDITY RATIO
                /*LedgerCategory1 :=0;
                LedgerCategory2 :=0;
                LedgerCategory3 :=0;
                LedgerCategory4 :=0;
                LedgerCategory5 :=0;
                LedgerCategory6 :=0;
                
                //11002
                GLAccount.RESET;
                GLAccount.SETFILTER(GLAccount."No.",'11002');
                GLAccount.SETFILTER(GLAccount."Date Filter",CurrentYearFilter);
                IF GLAccount.FINDSET THEN BEGIN
                  REPEAT
                    GLAccount.SETAUTOCALCFIELDS("Balance at Date");
                    LedgerCategory1 :=LedgerCategory1 + GLAccount."Balance at Date";
                  UNTIL GLAccount.NEXT =0;
                
                END;
                
                
                //11003..11009
                GLAccount.RESET;
                GLAccount.SETFILTER(GLAccount."No.",'11003..11009');
                GLAccount.SETFILTER(GLAccount."Date Filter",CurrentYearFilter);
                IF GLAccount.FINDSET THEN BEGIN
                  REPEAT
                    GLAccount.SETAUTOCALCFIELDS("Balance at Date");
                    LedgerCategory2 :=LedgerCategory2 + GLAccount."Balance at Date";
                  UNTIL GLAccount.NEXT =0;
                
                END;
                
                //20023
                GLAccount.RESET;
                GLAccount.SETFILTER(GLAccount."No.",'20023');
                GLAccount.SETFILTER(GLAccount."Date Filter",CurrentYearFilter);
                IF GLAccount.FINDSET THEN BEGIN
                  REPEAT
                    GLAccount.SETAUTOCALCFIELDS("Balance at Date");
                    LedgerCategory3 :=LedgerCategory3 + GLAccount."Balance at Date";
                  UNTIL GLAccount.NEXT =0;
                
                END;
                
                //11010..11016
                GLAccount.RESET;
                GLAccount.SETFILTER(GLAccount."No.",'11010..11016');
                GLAccount.SETFILTER(GLAccount."Date Filter",CurrentYearFilter);
                IF GLAccount.FINDSET THEN BEGIN
                  REPEAT
                    GLAccount.SETAUTOCALCFIELDS("Balance at Date");
                    LedgerCategory4 := LedgerCategory4 + GLAccount."Balance at Date";
                  UNTIL GLAccount.NEXT =0;
                
                END;
                
                //13003
                GLAccount.RESET;
                GLAccount.SETFILTER(GLAccount."No.",'13003');
                GLAccount.SETFILTER(GLAccount."Date Filter",CurrentYearFilter);
                IF GLAccount.FINDSET THEN BEGIN
                  REPEAT
                    GLAccount.SETAUTOCALCFIELDS("Balance at Date");
                    LedgerCategory5 := LedgerCategory5 + GLAccount."Balance at Date";
                  UNTIL GLAccount.NEXT =0;
                
                END;
                
                //29999
                GLAccount.RESET;
                GLAccount.SETFILTER(GLAccount."No.",'29999');
                GLAccount.SETFILTER(GLAccount."Date Filter",CurrentYearFilter);
                IF GLAccount.FINDSET THEN BEGIN
                  REPEAT
                    GLAccount.SETAUTOCALCFIELDS("Balance at Date");
                    LedgerCategory6 := LedgerCategory6 + GLAccount."Balance at Date";
                  UNTIL GLAccount.NEXT =0;
                
                END;
                ledger80 :=(LedgerCategory1+ LedgerCategory2 + LedgerCategory4);
                //MESSAGE (FORMAT(LedgerCategory1));
                Ledger81 := (LedgerCategory6 + LedgerCategory3);
                Ratio := (ledger80/Ledger81) * -100;
                //MESSAGE (FORMAT(ledger80));
                //MESSAGE (FORMAT(Ledger81));*/


                //CORE CAPITAL STRENGTH
                GLAccount.Reset;
                GLAccount.SetFilter("No.", '20101|20102|20103|20104|20105|20106|20107');
                GLAccount.SetFilter(GLAccount."Date Filter", CurrentYearFilter);
                GLAccount.SetAutocalcFields("Balance at Date");
                if GLAccount.FindFirst then begin
                    repeat
                        ledgerCategory117 += GLAccount."Balance at Date";
                    until GLAccount.Next = 0;
                end;

                GLAccount.Reset;
                GLAccount.SetRange("No.", '59999');
                GLAccount.SetFilter(GLAccount."Date Filter", CurrentYearFilter);
                GLAccount.SetAutocalcFields("Net Change");
                if GLAccount.FindFirst then
                    ledgerCategoryNS := GLAccount."Net Change" * 0.5;

                ledgerCategory117 += ledgerCategoryNS;
                //******************************TO Be uncommented**********************************
                // GLAccount.Reset;
                // GLAccount.SetFilter("No.", '');
                // GLAccount.SetFilter(GLAccount."Date Filter", CurrentYearFilter);
                // GLAccount.SetAutocalcFields("Balance at Date");
                // if GLAccount.FindFirst then begin
                //     repeat
                //         ledgerCategory1110 += GLAccount."Balance at Date";
                //     until GLAccount.Next = 0;
                // end;

                // GLAccount.Reset;
                // GLAccount.Setrange("No.", '');
                // GLAccount.SetFilter(GLAccount."Date Filter", CurrentYearFilter);
                // GLAccount.SetAutocalcFields("Balance at Date");
                // if GLAccount.FindFirst then
                //     ledgerCategory1110 -= GLAccount."Balance at Date";

                GLAccount.Reset;
                GLAccount.Setrange("No.", '30501');
                GLAccount.SetFilter(GLAccount."Date Filter", CurrentYearFilter);
                GLAccount.SetAutocalcFields("Balance at Date");
                if GLAccount.FindFirst then
                    depositliabilites -= GLAccount."Balance at Date";


                message(Format(ledgerCategory117) + ' and ' + format(ledgerCategory1110));
                TotalCoreCapital := (ledgerCategory117 * -1) - ledgerCategory1110;
                CorecapitalDepositsliabilities := TotalCoreCapital / depositliabilites;
                xcessdeficiency := CorecapitalDepositsliabilities - 0.05;

                GLAccount.Reset;
                GLAccount.SetFilter("No.", '19999');
                GLAccount.SetFilter(GLAccount."Date Filter", CurrentYearFilter);
                GLAccount.SetAutocalcFields("Balance at Date");
                if GLAccount.FindFirst then begin
                    repeat
                        ledgerCategory43 += GLAccount."Balance at Date";
                    until GLAccount.Next = 0;
                end;

                coreCapitalTotalRatio := TotalCoreCapital / ledgerCategory43;
                Excess1 := coreCapitalTotalRatio - 0.08;

            end;

            trigger OnPreDataItem()
            begin
                LastNo := '';
                //CHANGED TODAY TO ASAT
                Date := CalcDate('-CY', AsAt);
                LastYear := CalcDate('-CY-1Y', AsAt);
                EndLastYear := CalcDate('-CY-1D', AsAt);

                LastYearFilter := '..' + Format(CalcDate('-1Y', AsAt));

                suplusfilter := Format(LastYear) + '..' + Format(EndLastYear);

                //DateFilterCurrent:=FORMAT(Date)+'..'+FORMAT(AsAt);
                FinancialYear := Date2dmy(Date, 3);

                CurrentYearFilter := Format(Date) + '..' + Format(AsAt);

                DateFilter := '..' + Format(AsAt);
                DateFilterCurrent := '..' + Format(AsAt);
                //MESSAGE('%1',LastYearFilter);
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
                    Caption = 'AsAt';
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
        DateFilter: Text;
        Date: Date;
        DateFilterCurrent: Text;
        FinancialYear: Integer;
        NETLIQUIDASSETS: Decimal;
        Maximumstatutoryratio: Decimal;
        TimeDeposits: Decimal;
        ExcessLiquidity: Decimal;
        BalanceswithotherFinancialInstitutionsLast: Decimal;
        MembersRegister: Record Members;
        NETLIQUIDASSETSLst: Decimal;
        Ratio: Decimal;
        ExcessLiquidityLast: Decimal;
        Ratio2: Decimal;
        BalanceswithotherSaccoSocieties: Decimal;
        BalancesduetoFinanciaInstitutions: Decimal;
        BalancesduetoFinanciaInstitutionsLast: Decimal;
        BalancesDuetootherSaccosocieties: Decimal;
        OverdraftsandMatured: Decimal;
        ForeignNotes: Decimal;
        TreasuryBillsLast: Decimal;
        BalanceswithCommercialBanksLast: Decimal;
        LocalNotesLast: Decimal;
        LocalNotes: Decimal;
        AsAt: Date;
        BalanceswithCommercialBanks: Decimal;
        depositliabilites: Decimal;
        depositliabilitesLast: Decimal;
        BalanceswithotherFinancialInstitutions: Decimal;
        TotalOtherliabilitiesNew: Decimal;
        TotalOtherliabilitiesNewLast: Decimal;
        TreasuryBonds: Decimal;
        TreasuryBills: Decimal;
        LastYear: Date;
        CorecapitaltoTotalassetratioNew: Decimal;
        CorecapitaltoTotalassetratioNewLast: Decimal;
        Excess1: Decimal;
        xcessdeficiency: Decimal;
        xcessdeficiencyLast: Decimal;
        Excess11: Decimal;
        CorecapitalDepositsliabilities: Decimal;
        CorecapitalDepositsliabilitiesLast: Decimal;
        Depositsliabilitiesratio: Decimal;
        DepositsliabilitiesratioLast: Decimal;
        EndLastYear: Date;
        LastYearFilter: Text;
        suplusfilter: Text;
        GovernmentSecuritiesLast: Decimal;
        Grossnonperformingloan: Decimal;
        DepositsandBalancesatOtherInstitutionsLast: Decimal;
        CorecapitalLast: Decimal;
        TOTALOnBalanceSheetLast: Decimal;
        Sub_TotalLast: Decimal;
        BalancesheetAssetsLast: Decimal;
        CapitalGrants: Decimal;
        PropertyandEquipmentLast: Decimal;
        OtherassetsLast: Decimal;
        TotalDeductionsLast: Decimal;
        BalancesheetAssets: Decimal;
        LoansRegister: Record Loans;
        GrossnonperformingloanLast: Decimal;
        Interestinsuspense: Decimal;
        InterestinsuspenseLast: Decimal;
        CapitalGrantsLast: Decimal;
        InvestmentsinSubsidiaryLast: Decimal;
        TotalDepositsLiabilitiesLast: Decimal;
        OtherDeductionsLast: Decimal;
        Totalnonperformingloan: Decimal;
        OtherDeductions: Decimal;
        TotalnonperformingloanLast: Decimal;
        Directors: Decimal;
        DirectorsLast: Decimal;
        Employees: Decimal;
        ShareCapitalLast: Decimal;
        StatutoryReserveLast: Decimal;
        EmployeesLast: Decimal;
        Totalinsiderloans: Decimal;
        TotalinsiderloansLast: Decimal;
        Allowanceforloanloss: Decimal;
        AllowanceforloanlossLast: Decimal;
        NetSurplusaftertaxLast: Decimal;
        LoansandAdvanceslast: Decimal;
        totalassetsPBSheetLast: Decimal;
        Netnonperformingloans: Decimal;
        retainedEarninsLast: Decimal;
        OtherreservesLast: Decimal;
        NetnonperformingloansLast: Decimal;
        GLAccount: Record "G/L Account";
        GLEntry: Record "G/L Entry";
        othercontigentliabilities: Decimal;
        Guaranteesandcommitments: Decimal;
        totalcontingentliabilities: Decimal;
        CashLast: Decimal;
        Corecapital: Decimal;
        CorecapitaltoTotalassetratio: Decimal;
        liquidityRatio: Decimal;
        ShareCapitalValue: Decimal;
        ShareCapital: Decimal;
        StatutoryReserve: Decimal;
        retainedEarnins: Decimal;
        NetSurplusaftertax: Decimal;
        LoansandAdvances: Decimal;
        totalassetsPBSheet: Decimal;
        GovernmentSecurities: Decimal;
        Cash: Decimal;
        InvestmentsinSubsidiary: Decimal;
        Otherreserves: Decimal;
        DepositsandBalancesatOtherInstitutions: Decimal;
        Otherassets: Decimal;
        PropertyandEquipment: Decimal;
        TotalDepositsLiabilities: Decimal;
        Sub_Total: Decimal;
        TOTALOnBalanceSheet: Decimal;
        TotalDeductions: Decimal;
        CurrentYearFilter: Text;
        LoansApp: Record Loans;
        TGrossnonperformingloan: Decimal;
        GrossnonperformingloanCurr: Decimal;
        TGrossnonperformingloanCurr: Decimal;
        TInterestinsuspense: Decimal;
        Interestinsuspensecur: Decimal;
        TInterestinsuspensecur: Decimal;
        EmployeeLoan: Decimal;
        Deposits: Decimal;
        MemberActivities: Codeunit "Member Activities";
        TEmployeeLoan: Decimal;
        DirectorLoan: Decimal;
        TDirectorLoan: Decimal;
        EmployeeLoanLast: Decimal;
        TEmployeeLoanLast: Decimal;
        DirectorLoanLast: Decimal;
        TDirectorLoanLast: Decimal;
        TAllowanceforloanloss: Decimal;
        AllowanceforloanlossCur: Decimal;
        TAllowanceforloanlossCur: Decimal;
        CorecapitalNEw: Decimal;
        CorecapitalNEwLst: Decimal;
        CurrentyearSuplus: Decimal;
        CurrentyearSuplusLast: Decimal;
        LiquidityC: Decimal;
        LiquidityL: Decimal;
        LiabilitiesC: Decimal;
        LiabilitiesL: Decimal;
        DeductionLast: Decimal;
        DeductionNew: Decimal;
        ledgerCategoryA: Decimal;
        ledgerCategoryB: Decimal;
        ledgerCategoryC: Decimal;
        ledgerCategoryD: Decimal;
        ledgerCategoryF: Decimal;
        ledgerCategoryG: Decimal;
        ledgerCategoryH: Decimal;
        ledgerCategoryE: Decimal;
        ledger1111: Decimal;
        ledger43: Decimal;
        coreCapitalTotalRatio: Decimal;
        "13008..13010": Decimal;
        "..999999": Decimal;
        "::CoreCapital": Decimal;
        TotalCoreCapital: Decimal;
        Ledger1112: Decimal;
        Ledger44: Decimal;
        LedgerCategory1: Decimal;
        LedgerCategory2: Decimal;
        LedgerCategory3: Decimal;
        LedgerCategory4: Decimal;
        LedgerCategory5: Decimal;
        LedgerCategory6: Decimal;
        ledger80: Decimal;
        Ledger81: Decimal;
        Ledger82: Decimal;
        //NEW
        ledgerCategory117: Decimal;
        ledgerCategoryNS: Decimal;
        ledgerCategory1110: Decimal;
        ledgerCategory43: Decimal;
        Legacy: Codeunit Legacy;
        LastNo: Text;

}

