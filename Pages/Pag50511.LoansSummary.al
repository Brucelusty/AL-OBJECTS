namespace Masterways.Masterways;

page 50511 "Loans Summary"
{
    ApplicationArea = All;
    Caption = 'Loans Summary';
    PageType = ListPart;
    SourceTable = Loans;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    SourceTableView = where("Total Outstanding Balance" = filter('>0'));

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Loan No."; Rec."Loan No.")
                {
                    ToolTip = 'Specifies the value of the Loan No. field.';
                    Visible = false;
                }
                field("Loan Product Type"; Rec."Loan Product Type")
                {
                }
                field("Loan Product Type Name"; Rec."Loan Product Type Name")
                {
                    Visible = false;
                }
                field("Approved Amount"; Rec."Approved Amount")
                {
                    ToolTip = 'Specifies the value of the Approved Amount field.';
                    Visible = false;
                }
                field("Outstanding Principal"; Rec."Outstanding Principal")
                {
                    ToolTip = 'Specifies the value of the Outstanding Principal field.';
                }
                field("Outstanding Interest"; Rec."Outstanding Interest")
                {
                    ToolTip = 'Specifies the value of the Outstanding Interest field.';
                }
                field("Outstanding Insurance"; Rec."Outstanding Insurance")
                {
                    ToolTip = 'Specifies the value of the Outstanding Insurance field.';
                }
                field("Total Outstanding Balance"; Rec."Total Outstanding Balance")
                {
                    ToolTip = 'Specifies the value of the Total Outstanding Balance field.';
                }

                field("Total Arrears"; Rec."Total Arrears")
                {
                    ToolTip = 'Specifies the value of the Total Arrears field.';
                    Visible = false;
                }
            }
        }
    }
}
