Report 50087 "Fixed Deposit Certificate"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Fixed Deposit Certificate.rdlc';

    dataset
    {
        dataitem("Savings Accounts"; "Fixed Deposit Accounts")
        {
            RequestFilterFields = "No.";
            column(ReportForNavId_1; 1)
            {
            }
            column(DayT; Today)
            {
            }
            column(No; "Savings Accounts"."No.")
            {
            }
            column(Amount; Bal)
            {
            }
            column(FD_Start_Date; "FD Start Date")
            {
            }
            column(Name; "Savings Accounts".Name)
            {
            }
            column(FixedDuration; DuratinFD)
            {
            }
            column(Rate; Rate)
            {
            }
            column(NumberText; NumberText[1])
            {
            }
            column(InterestExpected; InterestExpected)
            {
            }
            column(RefNo; RefNo)
            {
            }
            column(WthTax; WthTax)
            {
            }
            column(MaturityD; MaturityD)
            {
            }
            column(compName; COMPANYNAME)
            {
            }
            column(CompInfoName; CompInfo.Name)
            {
            }
            column(CompInfoPicture; CompInfo.Picture)
            {
            }

            trigger OnAfterGetRecord()
            begin

                Rate := "Savings Accounts"."Negotiated Interest %";
                if "Savings Accounts"."Negotiated Interest %" = 0 then
                    Rate := "Savings Accounts"."FD Annual Interest %";
                Bal := "Savings Accounts"."FD Amount";
                FdType := "Savings Accounts"."FD Type";
                InterestExpected := "Savings Accounts"."Total Expected Interest";
                WthTax := InterestExpected * 0.15;
                DuratinFD := format("Savings Accounts"."FD Duration");
                MaturityD := "Savings Accounts"."FD Maturity Date";


                //Amount into words
                CheckReport.InitTextVariable;
                CheckReport.FormatNoText(NumberText, Bal, '');




            end;

            trigger OnPreDataItem()
            begin
                CompInfo.Get;
                CompInfo.CalcFields(Picture);
            end;
        }
    }

    requestpage
    {

        layout
        {
            area(content)
            {
                field(RefNo; RefNo)
                {
                    ApplicationArea = Basic;
                    Caption = 'Reference No.';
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
        //"Fixed": Record UnknownRecord39004260;
        //IntRule: Record UnknownRecord39004261;
        Rate: Decimal;
        CheckReport: Report Check;
        NumberText: array[2] of Text[120];
        Bal: Decimal;
        RefNo: Code[30];
        InterestExpected: Decimal;
        WthTax: Decimal;
        FdType: Code[20];
        DuratinFD: Code[20];
        MaturityD: Date;
        CompInfo: Record "Company Information";
}

