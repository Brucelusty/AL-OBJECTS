report 50305 "Member Statement - Summary"
{
    ApplicationArea = All;
    Caption = 'Member Statement - Summary';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Member Statement - Summary.rdlc';
    dataset
    {
        dataitem(Members; Members)
        {
            column(No; "No.")
            {
            }
            column(Name; Name)
            {
            }
            column(EMail; "E-Mail")
            {
            }
            column(MobilePhoneNo; "Mobile Phone No.")
            {
            }
        }

    }

    requestpage
    {
        layout
        {
            area(content)
            {
                group(Filters)
                {
                    field("Start Date"; SDate) { }
                    field(Months; Months) { }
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

    trigger OnPreReport()
    var
        myInt: Integer;
    begin

    end;

    var
        SDate: Date;
        Months: Integer;
}
