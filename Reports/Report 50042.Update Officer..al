
Report 50042 "Update Officer."
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Update Officer..rdlc';

    dataset
    {
        dataitem("Ordinary Cheque Register"; "Ordinary Cheque Register")
        {
            column(ReportForNavId_1; 1)
            {
            }

            trigger OnPostDataItem()
            begin
                Message('Done');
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

    var
        Members: Record Members;
}

