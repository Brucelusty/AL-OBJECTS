page 50479 "Loans Suspended Interest"
{
    ApplicationArea = All;
    Caption = 'Loans Suspneded Interest';
    PageType = List;
    SourceTable = "Suspend Interest Accounts";
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field(No; Rec.No)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the No field.';
                }
                field("Loan No."; Rec."Loan No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Loan No. field.';
                }
                field("Account No."; Rec."Account No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Account No. field.';
                }
                field("Interest Amount"; Rec."Interest Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Interest Amount field.';
                }
                field("Interest Date"; Rec."Interest Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Interest Date field.';
                }
                field("Transfered to Income Ac"; Rec."Transfered to Income Ac")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Transfered to Income Ac field.';
                }
                field(Posted; Rec.Posted)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Posted field.';
                }
                field("Loan Product Type"; Rec."Loan Product Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Loan Product Type field.';
                }
                field("Issued Date"; Rec."Issued Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Issued Date field.';
                }
                field("Global Dimension 1 Code"; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Shortcut Dimension 1 Code field.';
                }
                field("Global Dimension 2 Code"; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Shortcut Dimension 2 Code field.';
                }
                field("Interest Income Account"; Rec."Interest Income Account")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Interest Income Account field.';
                }
                field("Suspended Account No."; Rec."Suspended Account No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Suspended Account No. field.';
                }
            }
        }
    }
}
