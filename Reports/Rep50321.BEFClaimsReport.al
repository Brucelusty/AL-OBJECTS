namespace Masterways.Masterways;
using Microsoft.Foundation.Company;

report 50321 "BEF Claims Report"
{
    ApplicationArea = All;
    Caption = 'BEF Claims Report';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/BEF Claims Report.rdlc';
    dataset
    {
        dataitem(BBFEntitlementHeader; "BBF Entitlement Header")
        {
            column(MemberNo; "Member No")
            {
            }
            column(Type; "Type")
            {
            }
            column(ClaimType; "Claim Type")
            {
            }
            column(Date; "Date")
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

            dataitem("BBF Entitlement Lines"; "BBF Entitlement Lines")
            {
                DataItemLink = "BBF Entitlement Code" = field("No.");

                column(Name; Name)
                {
                }
                column(BBF_Entitlement_Paid; "BBF Entitlement Paid")
                {
                }
            }
            trigger OnPreDataItem()
            begin
                if CompanyInformation.Get then
                    CompanyInformation.CalcFields(CompanyInformation.Picture);
                CompanyAddress := CompanyInformation.Address + ' -Post Code: ' + CompanyInformation."Post Code" + ' -City:' + CompanyInformation.City;
                CompanyTelephone := 'Tel: ' + CompanyInformation."Phone No." + ' -Office Tel: ' + CompanyInformation."Phone No. 2";
                CommunicationOnline := 'E-mail: ' + CompanyInformation."E-Mail" + '- Website: ' + CompanyInformation."Home Page";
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
        CompanyInformation: Record "Company Information";
        CompanyAddress: Text;
        CompanyTelephone: Text;
        CommunicationOnline: Text;
}
