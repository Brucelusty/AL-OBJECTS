page 50508 "Member Class Codes List"
{
    ApplicationArea = All;
    Caption = 'Member Class Codes List';
    DeleteAllowed = false;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    PageType = List;
    SourceTable = "Member Class Codes";
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Member Class"; Rec."Member Class")
                {
                    ToolTip = 'Specifies the value of the Member Class field.';
                }
                field("Member No."; Rec."Member No.")
                {
                    ToolTip = 'Specifies the value of the Member No. field.';
                    Editable = false;
                    Visible = false;
                }
                field(Benevolent; Rec.Benevolent)
                {
                    ToolTip = 'Specifies the value of the Benevolent field.';
                }
                field("Deposit Contribution"; Rec."Deposit Contribution")
                {
                    ToolTip = 'Specifies the value of the Deposit Contribution field.';
                }
                field("Registration Fee"; Rec."Registration Fee")
                {
                    ToolTip = 'Specifies the value of the Registration Fee field.';
                }
                field("Share Capital"; Rec."Share Capital")
                {
                    ToolTip = 'Specifies the value of the Share Capital field.';
                }
                field(NHIF; Rec.NHIF)
                {
                    ToolTip = 'Specifies the value of the NHIF field.';
                }
                field("Inua Savings"; Rec."Inua Savings")
                { }
                field("Junior Savings"; Rec."Junior Savings")
                { }
            }
        }
    }
}
