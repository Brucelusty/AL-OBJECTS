report 50260 "Employer Change"
{
    Caption = 'Employer Change';
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/EmployerChange.rdlc';
    UsageCategory = ReportsandAnalysis;
    dataset
    {
        dataitem(MemberChanges; "Member Changes")
        {
            RequestFilterFields = "Employer Code";
            DataItemTableView = where("Approval Status" = filter('Approved'));
            column(EmployerCode; "Employer Code")
            {
            }
            column(EmployerName; EmployerName)
            {
            }
            column(MemberNo; "Member No.")
            {
            }
            column(Names; Name)
            {
            }
            trigger OnAfterGetRecord()
            begin
                EmployerList.Reset;
                EmployerList.Setrange("No.", MemberChanges."Employer Code");
                If EmployerList.FindFirst then
                    EmployerName := EmployerList.Name;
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
        EmployerName: Text;
        EmployerList: Record Customer;
}
