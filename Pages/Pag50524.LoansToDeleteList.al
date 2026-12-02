namespace Masterways.Masterways;

page 50524 "Loans To Delete List"
{
    ApplicationArea = All;
    Caption = 'Loans To Delete List';
    PageType = List;
    SourceTable = Loans;
    UsageCategory = ReportsAndAnalysis;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Loan No."; Rec."Loan No.")
                {
                    ToolTip = 'Specifies the value of the Loan No. field.';
                }
                field("Member No."; Rec."Member No.")
                {
                    ToolTip = 'Specifies the value of the Member No. field.';
                }
                field("Member Name"; Rec."Member Name")
                {
                    ToolTip = 'Specifies the value of the Member Name field.';
                }
                field("Member Class"; Rec."Member Class")
                {
                    ToolTip = 'Specifies the value of the Member Class field.', Comment = '%';
                }
                field("Approved Amount"; Rec."Approved Amount")
                {
                    ToolTip = 'Specifies the value of the Approved Amount field.';
                }
            }
        }
    }
}
