report 50395 "Withdrawn Members Report"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = 'WithdrawnMembersReport1.rdl';
    Caption = 'Withdrawn Members Report';

    dataset
    {
        dataitem(Members; Members)
        {

            DataItemTableView = where(Type = const(Member), "Member Status" = const(Withdrawn));

            column(No_Members; "No.") { }
            column(Name_Members; Name) { }
            column(RegistrationDate_Members; "Registration Date") { }
            column(MemberStatus_Members; "Member Status") { }
            column(IDNo_Members; "ID No.") { }
            column(MobilePhoneNo_Members; "Mobile Phone No.") { }
            column(EMail_Members; "E-Mail") { }
            column(EmployerCode_Members; "Employer Code") { }
        }
    }

    requestpage
    {
        layout
        {
            area(content)
            {
                group(Options)
                {
                    Caption = 'Options';
                }
            }
        }
    }
}