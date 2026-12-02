namespace ALProject.ALProject;
using Microsoft.Foundation.Company;

report 50333 "Account Outflows Report"
{
    ApplicationArea = All;
    Caption = 'Account Outflows Report';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './layouts/Account Outflows Report.rdlc';
    dataset
    {
        dataitem(SavingsLedgerEntry; "Savings Ledger Entry")
        {
            DataItemTableView = where(Amount = filter(> 0), "Document No." = filter(<> 'OPENBAL-S02'), "Customer Posting Group" = filter('S02'));
            RequestFilterFields = "Posting Date";
            column(MemberNo; "Member No.")
            {
            }
            column(CustomerName; MemberName)
            {
            }
            column(Amount; Amount)
            {
            }
            column(Description; Description)
            {
            }
            column(MemberClass; MemberClass)
            {
            }
            column(Picture; CompanyInfo.Picture)
            {
            }
            column(CompanyName; CompanyInfo.Name)
            {
            }
            trigger OnAfterGetRecord()
            var
                MemberRec: Record Members;
            begin
                if MemberRec.get(SavingsLedgerEntry."Member No.") then begin
                    MemberClass := MemberRec."Member Class";
                    MemberName := MemberRec.Name;


                end;

            end;

            trigger OnPreDataItem()
            begin
                CompanyInfo.Get;
                CompanyInfo.CalcFields(Picture);
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(GroupName)
                {
                }
            }
        }
        actions
        {
            area(Processing)
            {
            }
        }
    }

    var
        MemberClass: code[10];
        CompanyInfo: Record "Company Information";
        MemberName: Text[50];
}
