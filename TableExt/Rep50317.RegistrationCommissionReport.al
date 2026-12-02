namespace Masterways.Masterways;
using Microsoft.Foundation.Company;

report 50317 "Registration Commission Report"
{
    ApplicationArea = All;
    Caption = 'Registration Commission Report';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Registration Comms.rdlc';

    dataset
    {
        dataitem(RegistrationCommissions; "Registration Commissions")
        {
            //DataItemTableView = where(Posted = const(true));
            column(MemberNo; "Member No.")
            {
            }
            column(Amount; Amount)
            {
            }
            column(PostingDate; "Posting Date")
            {
            }
            column(Description; Description)
            {
            }
            column(DocumentNo; "Document No.")
            {
            }
            column(External_Document_No_; "External Document No.")
            {
            }
            column(CompanyName; Company.Name)
            {
            }
            column(CompanyPicture; Company.Picture)
            {
            }
            dataitem(Members; Members)
            {
                DataItemLink = "No." = field("External Document No.");

                column(Registration_Date; "Registration Date")
                {
                }
                column(Recruited_by_Type; "Recruited by Type")
                {
                }
                column(Recruited_By_Name; "Recruited By Name")
                {
                }
                column(PhoneNo; PhoneNo)
                {
                }

                trigger OnAfterGetRecord()
                var
                    Cust: Record Members;
                begin
                    if cust.get("Recruited By") then begin
                        PhoneNo := Cust."Mobile Phone No.";
                    end;

                end;


            }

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
        PhoneNo: Code[14];
        Company: Record "Company Information";

}
