namespace Masterways.Masterways;

page 50512 "Loan Security List"
{
    ApplicationArea = All;
    Caption = 'Loan Security List';
    PageType = List;
    SourceTable = "Loan Security";
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Account No."; Rec."Account No.")
                {
                    ToolTip = 'Specifies the value of the Account No. field.';
                }
                field("Member No"; Rec."Member No")
                {
                    ToolTip = 'Specifies the value of the Member No field.';
                }
                field("Available Guarantorship"; Rec."Available Guarantorship")
                {
                    ToolTip = 'Specifies the value of the Available Guarantorship field.';
                }
                field("Amount Guaranteed"; Rec."Amount Guaranteed")
                {
                    ToolTip = 'Specifies the value of the Amount Guaranteed field.';
                }
            }
        }
    }
}
