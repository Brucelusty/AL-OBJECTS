namespace Masterways.Masterways;
using Microsoft.Foundation.Company;

report 50312 "Checkoff Advice - Property"
{
    ApplicationArea = All;
    Caption = 'Checkoff Advice - Property';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Property Checkoff Advice.rdlc';
    dataset
    {
        dataitem("Monthly Advice"; "Monthly Advice Header")
        {
            RequestFilterFields = "No.";

            column(ReportForNavId_2; 2)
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
            column(EmployerName_CheckoffAdviceHeader; "Monthly Advice"."Employer Code")
            {
            }
            column(EndDate_CheckoffAdviceHeader; "Monthly Advice"."End Date")
            {
            }
            column(Period_CheckoffAdviceHeader; "Monthly Advice"."End Date")
            {
            }
            column(Member_Class; "Member Class")
            { }

            dataitem(MemberPropertyCodes; "Member Property Codes")
            {

                column(MemberNo; "Member No.")
                {
                }
                column(PropertyCode; "Property Code")
                {
                }

                dataitem("Product Setup"; "Product Setup")
                {
                    column(Product_ID; "Product ID")
                    { }
                    column(Description; Description)
                    { }
                    dataitem(Account; "Product Setup")
                    {
                        DataItemLink = "Product ID" = field("Product ID");
                        column(ReportForNavId_4; 4)
                        {
                        }
                        column(AccCont; AccCont)
                        {
                        }
                        column(AccBalance; AccBalance)
                        {
                        }
                        column(OutBal; OutBal)
                        {
                        }
                        column(OutInt; OutInt)
                        {
                        }
                        column(TCont; TCont)
                        {
                        }
                        column(InterestCont; InterestCont)
                        {
                        }
                        column(CName; CName)
                        { }

                        trigger OnAfterGetRecord()
                        begin

                            AccCont := 0;
                            InterestCont := 0;
                            if Account."Product Class" = Account."product class"::Savings then begin
                                SavingsAccounts.Reset;
                                SavingsAccounts.SetRange("Member No.", MemberPropertyCodes."Member No.");
                                SavingsAccounts.SetRange("Employer Code", EmpCode);
                                SavingsAccounts.SetRange("Product Type", Account."Product ID");
                                if SavingsAccounts.FindFirst then begin
                                    repeat

                                        SavingsAccounts.CalcFields("Balance (LCY)");

                                        AccBalance := SavingsAccounts."Balance (LCY)";

                                        ChAdvice.Reset;
                                        ChAdvice.SetRange("Advice Header No.", HeaderNo);
                                        ChAdvice.SetRange("Member No.", SavingsAccounts."Member No.");
                                        ChAdvice.SetRange("Product Type", Account."Product ID");
                                        if ChAdvice.Find('-') then begin
                                            ChAdvice.CalcSums(Amount);
                                            PropertyCode := ChAdvice."Property Code";
                                            AccCont := ChAdvice.Amount;
                                        end;

                                    until SavingsAccounts.Next = 0;
                                end;
                            end;



                            if (Account."Product Class" = Account."product class"::Credit) then begin
                                Loans.Reset;
                                Loans.SetRange("Member No.", MemberPropertyCodes."Member No.");
                                Loans.SetRange("Employer Code", EmpCode);
                                Loans.SetRange("Loan Product Type", Account."Product ID");
                                if Loans.FindFirst then begin
                                    AccCont := 0;
                                    repeat

                                        Loans.CalcFields("Outstanding Principal");

                                        AccBalance := Loans."Total Outstanding Balance";
                                        OutBal := Loans."Outstanding Principal";
                                        OutInt := Loans."Outstanding Interest";

                                        ChAdvice.Reset;
                                        ChAdvice.SetRange("Advice Header No.", HeaderNo);
                                        ChAdvice.SetRange("Member No.", Loans."Member No.");
                                        ChAdvice.SetRange("Product Type", Account."Product ID");
                                        if ChAdvice.Find('-') then begin
                                            ChAdvice.CalcSums(Amount, Principal, Interest);
                                            AccCont := ChAdvice.Principal;
                                            InterestCont := ChAdvice.Interest;

                                        end;

                                    until Loans.Next = 0;
                                end;
                            end;


                            TCont += AccCont;
                            //MESSAGE('AccCont %1\%2',AccCont,"Savings Accounts"."Product Type");

                            //  MESSAGE('TCOnt %1\MEmber %2',TCont,MemberNo);
                        end;
                    }
                }
                trigger OnAfterGetRecord()
                var
                    Members: Record Members;
                begin
                    if not Members.Get(MemberPropertyCodes."Member No.") then CurrReport.Skip();
                    if Members.Get(MemberPropertyCodes."Member No.") then CName := Members.Name;

                end;
            }

            trigger OnAfterGetRecord()
            begin

                AdvDate := "Monthly Advice"."End Date";
                HeaderNo := "Monthly Advice"."No.";
                EmpCode := "Monthly Advice"."Employer Code";
            end;

            trigger OnPreDataItem()
            begin
                Company.Get;
                Company.CalcFields(Picture);
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group(GroupName)
                {
                }
            }
        }
        actions
        {
            area(processing)
            {
            }
        }
    }

    var
        PropertyCode: code[100];
        ProductFactory: Record "Product Setup";
        Loans: Record Loans;
        Cust: Record Members;
        ClolumHeader: Code[10];
        ColumnValue: Decimal;
        MemberNo: Code[10];
        PayrollNo: Code[10];
        Name: Text;
        InterestCont: Decimal;
        Amount: Decimal;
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
        AccCont: Decimal;
        AccBalance: Decimal;
        HeaderNo: Code[20];
        TCont: Decimal;
        SavingsAccounts: Record "Savings Accounts";
        SDate: Date;
        EDate: Date;
        AdvDate: Date;
        EmpCode: Code[20];
        OutBal: Decimal;
        OutInt: Decimal;
        CName: Text[50];

}
