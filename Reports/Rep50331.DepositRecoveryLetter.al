namespace Masterways.Masterways;
using Microsoft.Foundation.Company;

report 50331 "Deposit Recovery Letter"
{

    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Deposit Recovery.rdlc';
    UsageCategory = ReportsAndAnalysis;

    dataset
    {
        dataitem(Loans; Loans)
        {
            RequestFilterFields = "Loan No.";
            column(ReportForNavId_2; 2)
            {
            }
            column(CompanyInformation_Name; CompanyInformation.Name)
            {
            }
            column(CompanyInformation_Picture; CompanyInformation."Letter Head")
            {
            }
            column(CompanyAddress; CompanyAddress)
            {
            }
            column(CompPhone; CompanyInformation."Phone No.")
            {
            }
            column(CompanyTelephone; CompanyTelephone)
            {
            }
            column(PhoneNo_Members; Members."Mobile Phone No.")
            {
            }
            column(No_Members; Members."No.")
            {
            }
            column(Name_Members; Members.Name)
            {
            }
            column(CompName; CompName)
            {
            }
            column(OutstandingBalance_Loans; Loans."Outstanding Principal")
            {
            }
            column(LoanNo_Loans; Loans."Loan No.")
            {
            }
            column(ApplicationDate_Loans; Loans."Application Date")
            {
            }
            column(LoanProductType_Loans; Loans."Loan Product Type Name")
            {
            }
            column(MemberNo_Loans; Loans."Member No.")
            {
            }
            column(RequestedAmount_Loans; Loans."Requested Amount")
            {
            }
            column(ApprovedAmount_Loans; Loans."Approved Amount")
            {
            }
            column(Interest_Loans; Loans."Annual Interest %")
            {
            }
            column(MemberName_Loans; Loans."Member Name")
            {
            }
            column(OutstandingInterest_Loans; Loans."Outstanding Interest")
            {
            }
            column(OutstandingBills_Loans; Loans."Total Arrears")
            {
            }
            column(OutstandingAppraisal_Loans; Loans."Outstanding Appraisal")
            {
            }
            column(Installments_Loans; Loans.Installments)
            {
            }
            column(LoanProductTypeName_Loans; Loans."Loan Product Type Name")
            {
            }
            column(DisbursementDate_Loans; Loans."Disbursement Date")
            {
            }
            column(IssuedDate; IssuedDate)
            {
            }
            column(LastPayDate; LastPayDate)
            {
            }
            column(PrincipalArrears_Loans; Loans."Principal Arrears")
            {
            }
            column(OutstandingPenalty_Loans; Loans."Outstanding Penalty")
            {
            }
            column(TotalOutstandingBalance_Loans; Loans."Total Outstanding Balance")
            {
            }
            column(DefAmount; DefAmount)
            {
            }
            column(PostAddress; PostAddress)
            { }
            column(PhysicalAddress; PhysicalAddress)
            { }
            column(ID_No_; "ID No.")
            { }
            column(Mdef; Mdef)
            {

            }

            trigger OnAfterGetRecord()
            var
                GracePeriod: DateFormula;
            begin
                Members.Get(Loans."Member No.");
                PostAddress := Members.Address;
                PhysicalAddress := Members."Address 2";

                IssuedDate := CalcDate('14D', Today);
                Loans.CalcFields("Outstanding Principal");

                AmtPaid := Loans."Approved Amount" - Loans."Outstanding Principal";

                LedgerEntries.Reset;
                LedgerEntries.SetRange("Member No.", "Member No.");
                LedgerEntries.SetRange("Loan No.", "Loan No.");
                LedgerEntries.SetFilter("Transaction Type", '%1|%2', LedgerEntries."transaction type"::"Loan Disbursement", LedgerEntries."transaction type"::"Principal Repayment");
                if LedgerEntries.FindLast then begin
                    LastPayDate := LedgerEntries."Posting Date";
                end;



                RSchedule.Reset;
                RSchedule.SetRange("Loan No.", Loans."Loan No.");
                if RSchedule.FindFirst then begin
                    ExpAmt := 0;
                    LastPayDate := 0D;
                    repeat
                        ExpAmt += RSchedule."Monthly Principal";
                        if AmtPaid < ExpAmt then
                            LastPayDate := RSchedule."Repayment Date";
                    until (RSchedule.Next = 0) or (LastPayDate <> 0D);
                end;

                LastPayDate := CalcDate('1M', LastPayDate);
                AsAt := Today;
                SActivities.GetDefaultedAmount(Loans."Loan No.", AsAt, ExpectedAmt, AmtPaid, DefAmount, DaysInArrear, ArrearsDate, false, GracePeriod);
                Mdef := Round(DaysInArrear / 30, 1, '>');
            end;

            trigger OnPreDataItem()
            begin
                CompName := COMPANYNAME;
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
            CompanyInformation.CalcFields("Letter Head");
        CompanyAddress := CompanyInformation.Address + ' -Post Code: ' + CompanyInformation."Post Code" + ' -City:' + CompanyInformation.City + ' Region: ' + CompanyInformation."Country/Region Code";
        CompanyTelephone := 'Tel: ' + CompanyInformation."Phone No." + ' -Office Tel: ' + CompanyInformation."Phone No. 2";
        CommunicationOnline := 'E-mail: ' + CompanyInformation."E-Mail" + '- Website: ' + CompanyInformation."Home Page";
    end;

    var
        CompName: Text[100];
        LastPayDate: Date;
        LedgerEntries: Record "Credit Ledger Entry";
        IssuedDate: Date;
        CompanyInformation: Record "Company Information";
        CompanyAddress: Text;
        CompanyTelephone: Text;
        CommunicationOnline: Text;
        Members: Record Members;
        RSchedule: Record "Loan Repayment Schedule";
        AmtPaid: Decimal;
        ExpAmt: Decimal;
        SActivities: codeunit "Sacco Activities";
        AsAt: Date;
        ExpectedAmt: Decimal;
        DefAmount: Decimal;
        DaysInArrear: Integer;
        ArrearsDate: Date;
        PostAddress: Text;
        PhysicalAddress: Text;
        Mdef: Integer;
}



