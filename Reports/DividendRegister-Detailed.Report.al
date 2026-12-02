Report 50257 "Dividend Register - Detailed"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Dividend Register - Detailed.rdlc';

    dataset
    {
        dataitem(Members; Members)
        {
            RequestFilterFields = "No.", Status;
            column(ReportForNavId_11; 11)
            {
            }
            column(CompanyInformation_Name; CompanyInformation.Name)
            {
            }
            column(CompanyInformation_Picture; CompanyInformation.Picture)
            {
            }
            column(CompanyAddress; CompanyAddress)
            {
            }
            column(CompanyTelephone; CompanyTelephone)
            {
            }
            column(CommunicationOnline; CommunicationOnline)
            {
            }
            column(No_Members; Members."No.")
            {
            }
            column(Name_Members; Members.Name)
            {
            }
            column(Shares_DividendProgression; Shares)
            {
            }
            column(QualifyingShares_DividendProgression; QualifyingShare)
            {
            }
            column(GrossDividends_DividendProgression; GrossDividend)
            {
            }
            column(WitholdingTax_DividendProgression; WTaxDiv)
            {
            }
            column(NetDividends_DividendProgression; NetDividend)
            {
            }



            column(Deposits; Deposits)
            {
            }
            column(QualifyingDeposits; QualifyingDeposits)
            {
            }
            column(GrossRebates; GrossRebates)
            {
            }
            column(WTaxReb; WTaxReb)
            {
            }
            column(NetRebates; NetRebates)
            {
            }




            column(FosaShares; FosaShares)
            {
            }
            column(QualifyingFosaShare; QualifyingFosaShare)
            {
            }
            column(GrossFosaDividend; GrossFosaDividend)
            {
            }
            column(WTaxFosaDiv; WTaxFosaDiv)
            {
            }
            column(NetFosaDividend; NetFosaDividend)
            {
            }

            trigger OnAfterGetRecord()
            var
                PSetup: Record "Product Setup";
            begin

                Shares := 0;
                QualifyingShare := 0;
                GrossDividend := 0;
                WTaxDiv := 0;
                NetDividend := 0;

                FosaShares := 0;
                QualifyingFosaShare := 0;
                GrossFosaDividend := 0;
                WTaxFosaDiv := 0;
                NetFosaDividend := 0;

                Deposits := 0;
                QualifyingDeposits := 0;
                GrossRebates := 0;
                WTaxReb := 0;
                NetRebates := 0;

                DividendProgression.Reset;
                DividendProgression.SetRange(DividendProgression."Member No", Members."No.");
                if DividendProgression.Find('-') then begin
                    repeat
                        PSetup.Get(DividendProgression."Product Type");
                        if PSetup."Product Category" = PSetup."Product Category"::"Deposit Contribution" then begin
                            DividendProg.Reset();
                            DividendProg.SetCurrentKey("End Date");
                            DividendProg.SetRange("Member No", "No.");
                            DividendProg.SetRange("Product Type", PSetup."Product ID");
                            if DividendProg.FindLast() then begin
                                Deposits := DividendProg.Shares;
                                QualifyingDeposits := DividendProg."Qualifying Shares";
                            end;
                            GrossRebates += DividendProgression."Gross Dividends";
                            WTaxReb += DividendProgression."Witholding Tax";
                            NetRebates += DividendProgression."Net Dividends";
                        end;
                        if PSetup."Product Category" = PSetup."Product Category"::"Share Capital" then begin
                            DividendProg.Reset();
                            DividendProg.SetCurrentKey("End Date");
                            DividendProg.SetRange("Member No", "No.");
                            DividendProg.SetRange("Product Type", PSetup."Product ID");
                            if DividendProg.FindLast() then begin
                                Shares := DividendProg.Shares;
                                QualifyingShare := DividendProg."Qualifying Shares";
                            end;
                            GrossDividend += DividendProgression."Gross Dividends";
                            WTaxDiv += DividendProgression."Witholding Tax";
                            NetDividend += DividendProgression."Net Dividends";
                        end;
                        if PSetup."Product Category" = PSetup."Product Category"::"FOSA Shares" then begin

                            DividendProg.Reset();
                            DividendProg.SetCurrentKey("End Date");
                            DividendProg.SetRange("Member No", "No.");
                            DividendProg.SetRange("Product Type", PSetup."Product ID");
                            if DividendProg.FindLast() then begin
                                FosaShares := DividendProg.Shares;
                                QualifyingFosaShare := DividendProg."Qualifying Shares";
                            end;
                            GrossFosaDividend += DividendProgression."Gross Dividends";
                            WTaxFosaDiv += DividendProgression."Witholding Tax";
                            NetFosaDividend += DividendProgression."Net Dividends";
                        end;

                    until DividendProgression.Next() = 0;
                end else
                    CurrReport.Skip;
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

    trigger OnPreReport()
    begin
        if CompanyInformation.Get then
            CompanyInformation.CalcFields(CompanyInformation.Picture);
        CompanyAddress := CompanyInformation.Address + ' -Post Code: ' + CompanyInformation."Post Code" + ' -City:' + CompanyInformation.City + ' Region: ' + CompanyInformation."Country/Region Code";
        CompanyTelephone := 'Tel: ' + CompanyInformation."Phone No." + ' -Office Tel: ' + CompanyInformation."Phone No. 2";
        CommunicationOnline := 'E-mail: ' + CompanyInformation."E-Mail" + '- Website: ' + CompanyInformation."Home Page";
    end;

    var
        CompanyAddress: Text;
        CompanyTelephone: Text;
        CommunicationOnline: Text;
        CompanyInformation: Record "Company Information";
        DividendProg: Record "Dividends Progression";
        DividendProgression: Record "Dividends Progression";
        DividendSavings: Decimal;
        QualifyingSavings: Decimal;
        GrossDividend: Decimal;
        WTaxDiv: Decimal;
        NetDividend: Decimal;
        Shares: Decimal;
        QualifyingShare: Decimal;


        GrossRebates: Decimal;
        WTaxReb: Decimal;
        NetRebates: Decimal;
        Deposits: Decimal;
        QualifyingDeposits: Decimal;



        GrossFosaDividend: Decimal;
        WTaxFosaDiv: Decimal;
        NetFosaDividend: Decimal;
        FosaShares: Decimal;
        QualifyingFosaShare: Decimal;

}

