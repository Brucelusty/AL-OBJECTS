
Report 50173 "Fixed Deposit Register"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Fixed Deposit Register.rdlc';
    UsageCategory = ReportsandAnalysis;

    dataset
    {
        dataitem("Fixed Deposit Accounts"; "Fixed Deposit Accounts")
        {
            DataItemTableView = where("FD Status" = const(Active));
            RequestFilterFields = "Global Dimension 2 Code";
            column(ReportForNavId_1; 1)
            {
            }
            column(MemberNo_FixedDepositAccounts; "Fixed Deposit Accounts"."Member No.")
            {
            }
            column(FixedAccountNo_FixedDepositAccounts; "Fixed Deposit Accounts"."Fixed Account No.")
            {
            }
            column(FDStartDate_FixedDepositAccounts; "Fixed Deposit Accounts"."FD Start Date")
            {
            }
            column(FDMaturityDate_FixedDepositAccounts; "Fixed Deposit Accounts"."FD Maturity Date")
            {
            }
            column(FDAmount_FixedDepositAccounts; "Fixed Deposit Accounts"."FD Amount")
            {
            }
            column(TotalExpectedInterest_FixedDepositAccounts; "Fixed Deposit Accounts"."Total Expected Interest")
            {
            }
            column(GlobalDimension2Code_FixedDepositAccounts; "Fixed Deposit Accounts"."Global Dimension 2 Code")
            {
            }
            column(Name_FixedDepositAccounts; "Fixed Deposit Accounts".Name)
            {
            }
            column(StartDate; SDate)
            {
            }
            column(EndDate; EDate)
            {
            }
            column(Rno; Rno)
            {
            }

            trigger OnAfterGetRecord()
            begin
                if "Fixed Deposit Accounts"."FD Start Date" < SDate then CurrReport.Skip;
                if "Fixed Deposit Accounts"."FD Start Date" > EDate then CurrReport.Skip;

                Rno += 1;
            end;

            trigger OnPreDataItem()
            begin
                if EDate = 0D then EDate := Today;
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

    var
        SDate: Date;
        EDate: Date;
        Rno: Integer;
}

