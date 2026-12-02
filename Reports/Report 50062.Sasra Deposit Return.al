
Report 50062 "Sasra Deposit Return"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Sasra Deposit Return.rdlc';
    UsageCategory = ReportsandAnalysis;

    dataset
    {
        dataitem("Deposit Return Buffer"; "Deposit Return Buffer")
        {
            DataItemTableView = where("Type of Deposit" = filter(Non_Withdrawable));
            column(ReportForNavId_1; 1)
            {
            }
            column(No_DepositReturnBuffer; ENo)
            {
            }
            column(Range_DepositReturnBuffer; SRange)
            {
            }
            column(TypeofDeposit_DepositReturnBuffer; "Deposit Return Buffer"."Type of Deposit")
            {
            }
            column(NoofAccounts_DepositReturnBuffer; "Deposit Return Buffer"."No. of Accounts")
            {
            }
            column(AmountinKES_DepositReturnBuffer; "Deposit Return Buffer"."Amount in KES")
            {
            }
            column(CompanyInfoName; CompanyInfo.Name)
            {
            }
            column(CompanyInfoPicture; CompanyInfo.Picture)
            {
            }
            column(SDate; SDate)
            {
            }
            column(EDate; EDate)
            {
            }
            column(Year; Year)
            {
            }

            trigger OnAfterGetRecord()
            begin
                Year := Date2DMY(SDate, 3);

                ENo := Format("Deposit Return Buffer"."No.");
                SRange := '';

                if ENo = PENo then
                    ENo := '';

                if ENo <> '' then begin
                    case "Deposit Return Buffer".Range of
                        "Deposit Return Buffer".Range::"Less 50000":
                            SRange := 'Less than 50,000';
                        "Deposit Return Buffer".Range::"50001_100000":
                            SRange := '50,001 to 100,000';
                        "Deposit Return Buffer".Range::"100001_300000":
                            SRange := '100,001 to 300,000';
                        "Deposit Return Buffer".Range::"300001_1000000":
                            SRange := '300,001 to 1,000,000';
                        "Deposit Return Buffer".Range::"Over 1000000":
                            SRange := 'Over 1,000,000';
                    end;
                end;

                PENo := Format("Deposit Return Buffer"."No.");
            end;

            trigger OnPreDataItem()
            begin
                // Sav.RESET;
                // Sav.SETFILTER("Date Filter", '..%2', EDate);
                // IF Sav.FINDFIRST THEN
                //     REPORT.RUN(50061, FALSE, FALSE, Sav);
            end;
        }
    }

    requestpage
    {

        layout
        {
            area(content)
            {
                field("Start Date"; SDate)
                {
                    ApplicationArea = Basic;
                }
                field("End Date"; EDate)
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

    trigger OnPreReport()
    begin
        CompanyInfo.Get;
        CompanyInfo.CalcFields(Picture);
    end;

    var
        CompanyInfo: Record "Company Information";
        ENo: Code[10];
        SRange: Code[20];
        PENo: Code[10];
        AsAt: Date;
        SDate: Date;
        EDate: Date;
        DepositReturnBuffer: Record "Deposit Return Buffer";
        Sav: Record "Savings Accounts";
        Year: Integer;
}

