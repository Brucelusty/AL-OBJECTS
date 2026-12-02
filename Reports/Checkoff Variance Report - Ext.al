Report 50263 "Checkoff Variance Report - Ext"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Checkoff Variance Report - Ext.rdlc';

    dataset
    {
        dataitem(MHeader; "Monthly Checkoff Header")
        {
            RequestFilterFields = "No.";
            dataitem("MCLines"; "Monthly Checkoff Lines")
            {
                DataItemLinkReference = MHeader;
                DataItemLink = "Checkoff Header" = field("No.");
                column(ChkMember_No_; "Member No.")
                {
                }
                column(ChkProduct_Name; "Product Name")
                {
                }
                column(NotAdvised; NotAdvised)
                {
                }

                trigger OnAfterGetRecord()
                var
                    Adv: Record "Monthly Advice";
                    AdvHeader: Record "Monthly Advice Header";
                    MCHeader: Record "Monthly Checkoff Header";
                begin
                    NotAdvised := 0;
                    CheckOffNo := "Checkoff Header";

                    MCHeader.get(CheckOffNo);

                    Adv.Reset();
                    Adv.SetRange("Advice Header No.", MCHeader."Advice No");
                    Adv.SetRange("Member No.", "Member No.");
                    Adv.SetRange("Product TYpe", MCLines."Product ID");
                    if Adv.FindFirst() then
                        CurrReport.Skip()
                    else begin
                        NotAdvised := ChkLines.Amount;
                    end;

                    if NotAdvised = 0 then
                        CurrReport.skip;

                end;

                trigger OnPreDataItem()
                begin
                    Company.Get;
                    //Company.CalcFields(Picture);
                end;

            }

            dataitem("Monthly Advice"; "Monthly Advice")
            {
                DataItemLinkReference = Mheader;
                DataItemLink = "Advice Header No." = field("Advice No");
                // DataItemTableView = where("Loan No." = filter(<> ''));

                column(ReportForNavId_1; 1)
                {
                }
                column(Payroll_No; "Payroll No")
                {
                }
                column(ExpAmt; ExpAmt)
                {
                }
                column(ChkAmt; ChkAmt)
                {
                }
                column(Variance; Variance)
                {
                }
                column(Advice_Type; "Advice Type")
                {
                }
                column(Member_No_; "Member No.")
                {
                }
                column(Account_No_; "Account No.")
                {
                }
                column(Name; Name)
                {
                }
                column(Loan_No_; "Loan No.")
                {
                }
                column(Amount; Amount)
                {
                }
                column(Product_Name; "Product Name")
                {
                }
                column(Product_Type; "Product Type")
                {
                }
                column(CompanyName; Company.Name)
                {
                }
                column(CompanyPicture; Company.Picture)
                {
                }
                column(EmployerCode_CheckoffAdviceHeader; "Employer Code")
                {
                }
                column(EmployerName_CheckoffAdviceHeader; "Monthly Advice"."Employer Account No.")
                {
                }
                column(EndDate_CheckoffAdviceHeader; "Advice Date")
                {
                }
                column(Period_CheckoffAdviceHeader; "Monthly Advice"."Loan Period")
                {
                }


                trigger OnAfterGetRecord()
                begin
                    ExpAmt := Amount;
                    ChkAmt := 0;
                    ChkLines.Reset();
                    ChkLines.SetRange("Checkoff Header", CheckOffNo);
                    ChkLines.SetRange("Member No.", "Member No.");
                    ChkLines.SetRange("Product ID", "Product Type");
                    if ChkLines.FindFirst() then begin
                        repeat
                            ChkAmt += ChkLines.Amount;
                        until ChkLines.Next() = 0;
                    end;
                    Variance := ExpAmt - ChkAmt;

                    if Variance = 0 then
                        CurrReport.Skip();

                end;

                trigger OnPreDataItem()
                begin
                    Company.Get;
                    Company.CalcFields(Picture);
                end;
            }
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
        ProductFactory: Record "Product Setup";
        Loans: Record Loans;
        Cust: Record Members;
        ClolumHeader: Code[10];
        ColumnValue: Decimal;
        MemberNo: Code[10];
        PayrollNo: Code[10];
        Name: Text;
        Interest: Decimal;
        ExpAmt: Decimal;
        Turn: Integer;
        CulumnA: array[50] of Code[10];
        Company: Record "Company Information";
        i: Integer;
        EDcode: Code[10];
        SaccoCode: Code[10];
        NarationCode: Text;
        IntCode: Integer;
        ActionCode: Code[10];
        TransCode: Integer;
        ChAdvice: Record "Monthly Advice";
        ChkAmt: Decimal;
        AccBalance: Decimal;
        HeaderNo: Code[20];
        Variance: Decimal;
        SavingsAccounts: Record "Savings Accounts";
        SDate: Date;
        EDate: Date;
        AdvDate: Date;
        EmpCode: Code[20];
        CheckOffNo: Code[20];
        ChkLines: Record "Monthly Checkoff Lines";
        NotAdvised: Decimal;
}