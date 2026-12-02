/*
Page 50809 "HR Intern Requisition List"
{
    CardPageID = "HR Intern Requisition Card";
    DeleteAllowed = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    PageType = List;
    SourceTable = UnknownTable39004005;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(RequisitionNo;"Requisition No.")
                {
                    ApplicationArea = Basic;
                }
                field(RequisitionDate;"Requisition Date")
                {
                    ApplicationArea = Basic;
                }
                field(UserID;"User ID")
                {
                    ApplicationArea = Basic;
                }
                field(RequisitionFor;"Requisition For")
                {
                    ApplicationArea = Basic;
                }
                field(GlobalDimension1Code;"Global Dimension 1 Code")
                {
                    ApplicationArea = Basic;
                }
                field(GlobalDimension2Code;"Global Dimension 2 Code")
                {
                    ApplicationArea = Basic;
                }
                field(Status;Status)
                {
                    ApplicationArea = Basic;
                    StyleExpr = StyleText;
                }
            }
        }
        area(factboxes)
        {
            systempart(Control16;Outlook)
            {
            }
            systempart(Control17;Notes)
            {
            }
        }
    }

    actions
    {
    }

    trigger OnAfterGetRecord()
    begin
        StyleText:=HRCodeunit.fn_SetStyle(Format(Status));
    end;

    var
        HRCodeunit: Codeunit "HR Codeunit.";
        StyleText: Text;
}

*/