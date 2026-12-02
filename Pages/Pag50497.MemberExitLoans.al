page 50497 "Member Exit Loans"
{
    ApplicationArea = All;
    Caption = 'Member Exit Loans';
    PageType = ListPart;
    SourceTable = Loans;
    DeleteAllowed = false;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    SourceTableView = where(Posted = const(true), "Total Outstanding Balance" = filter(> 0));

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Loan No."; Rec."Loan No.")
                {
                    ToolTip = 'Specifies the value of the Loan No. field.';
                }
                field("Outstanding Principal"; Rec."Outstanding Principal")
                {
                    ToolTip = 'Specifies the value of the Outstanding Principal field.';
                }
                field("Outstanding Interest"; Rec."Outstanding Interest")
                {
                    ToolTip = 'Specifies the value of the Outstanding Interest field.';
                }
                field("Total Outstanding Balance"; Rec."Total Outstanding Balance")
                {
                    ToolTip = 'Specifies the value of the Total Outstanding Balance field.';
                }
                field("Member No."; Rec."Member No.")
                {
                    ToolTip = 'Specifies the value of the Member No. field.';
                    Visible = false;
                }
            }
        }
    }
}
