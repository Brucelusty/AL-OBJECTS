Report 50213 "Other Disclosures.."
{
    DefaultLayout = RDLC;
#pragma warning disable AL0835
    RDLCLayout = './Layouts/Other Disclosures.rdlc';
#pragma warning restore AL0835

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

                //insider loans


                Employees := 0;
                LoansRegister.Reset;
                LoansRegister.SetFilter(LoansRegister."Date filter", DateFilter);
                LoansRegister.SetFilter(LoansRegister."Outstanding Principal", '<>%1', 0);
                LoansRegister.SetFilter(LoansRegister."Member Category", '%1|%2', LoansRegister."Member Category"::"Staff Members", LoansRegister."Member Category"::"Board Member");
                LoansRegister.SetAutocalcFields("Outstanding Principal");
                if LoansRegister.FindSet then begin
                    repeat
                        Employees += LoansRegister."Outstanding Principal";
                    until LoansRegister.Next = 0;
                end;

                EmployeesLast := 0;
                LoansRegister.Reset;
                LoansRegister.SetFilter(LoansRegister."Date filter", LastYearFilter);
                LoansRegister.SetFilter(LoansRegister."Outstanding Principal", '>%1', 0);
                LoansRegister.SetFilter(LoansRegister."Member Category", '%1|%2', LoansRegister."Member Category"::"Staff Members", LoansRegister."Member Category"::"Board Member");
                LoansRegister.SetAutocalcFields("Outstanding Principal");
                if LoansRegister.FindSet then begin
                    repeat
                        EmployeesLast += LoansRegister."Outstanding Principal";
                    until LoansRegister.Next = 0;
                end;
                Directors := 0;
                LoansRegister.Reset;
                LoansRegister.SetFilter(LoansRegister."Date filter", DateFilter);
                LoansRegister.SetFilter(LoansRegister."Outstanding Principal", '>%1', 0);
                LoansRegister.SetFilter(LoansRegister."Member Category", '%1|%2', LoansRegister."Member Category"::"Staff Members", LoansRegister."Member Category"::"Board Member");
                LoansRegister.SetAutocalcFields("Outstanding Principal");
                if LoansRegister.FindSet then begin
                    repeat
                        Directors += LoansRegister."Outstanding Principal";
                    until LoansRegister.Next = 0;
                end;


                DirectorsLast := 0;
                LoansRegister.Reset;
                LoansRegister.SetFilter(LoansRegister."Date filter", LastYearFilter);
                LoansRegister.SetFilter(LoansRegister."Outstanding Principal", '>%1', 0);
                LoansRegister.SetFilter(LoansRegister."Member Category", '%1|%2', LoansRegister."Member Category"::"Staff Members", LoansRegister."Member Category"::"Board Member");
                LoansRegister.SetAutocalcFields("Outstanding Principal");
                if LoansRegister.FindSet then begin
                    repeat
                        DirectorsLast += LoansRegister."Outstanding Principal";
                    until LoansRegister.Next = 0;
                end;//allowance for loan loss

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
                GLAccount.SetFilter("No.", '13003..13010');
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
                "..70000" := 0;
                GLAccount.Reset;
                GLAccount.SetFilter("No.", '70000');
                GLAccount.SetFilter("Date Filter", DateFilter);
                if GLAccount.FindSet then begin
                    repeat
                        GLAccount.CalcFields("Net Change");
                        if GLAccount."Net Change" <> 0 then
                            CorecapitalNEw += GLAccount."Net Change" / 2;
                        if GLAccount."Net Change" <> 0 then
                            "..70000" += GLAccount."Net Change" / 2;
                    //MESSAGE('%1',GLAccount."Net Change"/2);
                    until GLAccount.Next = 0;
                end;
                //MESSAGE('70000 : %1',"..70000");


                GLAccount.Reset;
                GLAccount.SetFilter("No.", '30004');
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
                GLAccount.SetFilter("No.", '13003..13010');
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
                GLAccount.SetFilter("No.", '70000');
                GLAccount.SetFilter("Date Filter", LastYearFilter);
                if GLAccount.FindSet then begin
                    repeat
                        GLAccount.CalcFields("Net Change");
                        if GLAccount."Net Change" <> 0 then
                            CorecapitalNEwLst += GLAccount."Net Change" / 2;
                    until GLAccount.Next = 0;
                end;
                //ledger 30004
                GLAccount.Reset;
                GLAccount.SetFilter("No.", '30004');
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
                GLAccount.SetRange(GLAccount."No.", '70000');
                GLAccount.SetFilter(GLAccount."Date Filter", DateFilter);
                GLAccount.SetAutocalcFields("Balance at Date");
                if GLAccount.Find('-') then begin
                    CurrentyearSuplus += GLAccount."Balance at Date";
                end;

                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."No.", '70000');
                GLAccount.SetFilter(GLAccount."Date Filter", LastYearFilter);
                GLAccount.SetAutocalcFields("Balance at Date");
                if GLAccount.Find('-') then begin
                    CurrentyearSuplusLast += GLAccount."Balance at Date";
                end;

                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."No.", '15099');
                GLAccount.SetFilter(GLAccount."Date Filter", LastYearFilter);
                GLAccount.SetAutocalcFields("Balance at Date");
                if GLAccount.Find('-') then begin
                    totalassetsPBSheetLast += GLAccount."Balance at Date";
                end;

                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."No.", '15099');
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
                if Corecapital <> 0 then begin
                    CorecapitaltoTotalassetratioNew := Corecapital / totalassetsPBSheet;
                    CorecapitaltoTotalassetratioNewLast := CorecapitalLast / totalassetsPBSheetLast;
                end;
                Excess1 := CorecapitaltoTotalassetratioNew - 0.08;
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

                GLAccount.Reset;
                GLAccount.SetRange(GLAccount."Other Disclosure", GLAccount."other disclosure"::DepositLiabilites);
                if GLAccount.FindSet then begin

                    repeat

                        GLEntry.Reset;
                        GLEntry.SetFilter(GLEntry."G/L Account No.", '%1', GLAccount."No.");
                        GLEntry.SetFilter(GLEntry."Posting Date", DateFilter);
                        GLEntry.SetRange(GLEntry.Reversed, false);
                        if GLEntry.FindSet then begin

                            GLEntry.CalcSums(Amount);
                            depositliabilites += GLEntry.Amount * -1;

                        end;

                    until GLAccount.Next = 0;
                end;

                if Corecapital <> 0 then begin
                    CorecapitalDepositsliabilities := Corecapital / depositliabilites;
                    CorecapitalDepositsliabilitiesLast := CorecapitalLast / depositliabilitesLast;
                end;
                xcessdeficiency := CorecapitalDepositsliabilities - 0.05;
                xcessdeficiencyLast := CorecapitalDepositsliabilitiesLast - 0.08;
                //liabilities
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
                if LiquidityC <> 0 then
                    Ratio := (LiquidityC / LiabilitiesC) * -1;
                if LiquidityL <> 0 then
                    Ratio2 := (LiquidityL / LiabilitiesL) * -1;

                ExcessLiquidity := Ratio - 0.1;
                ExcessLiquidityLast := Ratio2 - 0.1;

                //START OF CORE CAPITAL TO ASSETS RATIO
                ledgerCategoryA := 0;
                ledgerCategoryB := 0;
                ledgerCategoryC := 0;
                ledgerCategoryD := 0;
                ledgerCategoryE := 0;
                ledgerCategoryF := 0;
                ledgerCategoryG := 0;
                ledgerCategoryH := 0;

                //30006..30010
                GLAccount.Reset;
                GLAccount.SetFilter(GLAccount."No.", '30006..30010');
                GLAccount.SetFilter(GLAccount."Date Filter", CurrentYearFilter);
                if GLAccount.FindSet then begin
                    repeat
                        GLAccount.SetAutocalcFields("Balance at Date");
                        ledgerCategoryA := ledgerCategoryA + GLAccount."Balance at Date";
                    until GLAccount.Next = 0;

                end;

                //0.5 * 70000
                GLAccount.Reset;
                GLAccount.SetRange("No.", '70000');
                GLAccount.SetFilter(GLAccount."Date Filter", CurrentYearFilter);
                GLAccount.SetAutocalcFields("Balance at Date");
                if GLAccount.FindFirst then
                    ledgerCategoryB := 0.5 * GLAccount."Balance at Date";

                //30003
                GLAccount.Reset;
                GLAccount.SetRange("No.", '30003');
                GLAccount.SetFilter(GLAccount."Date Filter", CurrentYearFilter);
                GLAccount.SetAutocalcFields("Balance at Date");
                if GLAccount.FindFirst then
                    ledgerCategoryC := GLAccount."Balance at Date";

                //30012
                GLAccount.Reset;
                GLAccount.SetRange("No.", '30012');
                GLAccount.SetFilter(GLAccount."Date Filter", CurrentYearFilter);
                GLAccount.SetAutocalcFields("Balance at Date");
                if GLAccount.FindFirst then
                    ledgerCategoryD := GLAccount."Balance at Date";

                //13003..13010
                GLAccount.Reset;
                GLAccount.SetFilter(GLAccount."No.", '13003..13010');
                GLAccount.SetFilter(GLAccount."Date Filter", CurrentYearFilter);
                if GLAccount.FindSet then begin
                    repeat
                        GLAccount.SetAutocalcFields("Balance at Date");
                        ledgerCategoryE := ledgerCategoryE + GLAccount."Balance at Date";
                    until GLAccount.Next = 0;

                end;

                //30004
                GLAccount.Reset;
                GLAccount.SetRange("No.", '30004');
                GLAccount.SetFilter(GLAccount."Date Filter", CurrentYearFilter);
                GLAccount.SetAutocalcFields("Balance at Date");
                if GLAccount.FindFirst then
                    ledgerCategoryF := GLAccount."Balance at Date";

                //20023
                GLAccount.Reset;
                GLAccount.SetRange("No.", '20023');
                GLAccount.SetFilter(GLAccount."Date Filter", CurrentYearFilter);
                GLAccount.SetAutocalcFields("Balance at Date");
                if GLAccount.FindFirst then
                    ledgerCategoryG := GLAccount."Balance at Date";


                //15099
                GLAccount.Reset;
                GLAccount.SetRange("No.", '15099');
                GLAccount.SetFilter(GLAccount."Date Filter", CurrentYearFilter);
                GLAccount.SetAutocalcFields("Balance at Date");
                if GLAccount.FindFirst then
                    ledgerCategoryH := GLAccount."Balance at Date";

                ledger1111 := -1 * (ledgerCategoryA + ledgerCategoryB + ledgerCategoryC + ledgerCategoryD) - (ledgerCategoryE - ledgerCategoryF) + (14415399.02 - 14932779.57);
                ledger43 := ledgerCategoryG + ledgerCategoryH;
                if ledger1111 <> 0 then
                    coreCapitalTotalRatio := ledger1111 / ledger43;

                //message is showing 6 but kwa report ni 7
                //MESSAGE (FORMAT(coreCapitalTotalRatio));

                //Total Core Capital
                Ledger1112 := -1 * (ledgerCategoryA + ledgerCategoryB + ledgerCategoryC + ledgerCategoryD);
                //MESSAGE (FORMAT(Ledger1112));
                Ledger44 := ledgerCategoryE - ledgerCategoryF;
                //MESSAGE (FORMAT(Ledger44));
                //MESSAGE (FORMAT(Ledger44));
                TotalCoreCapital := Ledger1112 - Ledger44;
            end;

            trigger OnPreDataItem()
            begin

                Date := CalcDate('-CY', Today);
                LastYear := CalcDate('-CY-1Y', Today);
                EndLastYear := CalcDate('-CY-1D', Today);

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
        MembersRegister: Record Customer;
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
        "..70000": Decimal;
        "::CoreCapital": Decimal;
        TotalCoreCapital: Decimal;
        Ledger1112: Decimal;
        Ledger44: Decimal;
}

