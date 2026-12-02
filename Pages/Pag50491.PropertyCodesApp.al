page 50491 "Property Codes App"
{
    ApplicationArea = All;
    Caption = 'Property Codes App';
    PageType = List;
    SourceTable = "Member Property Codes";
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Property Code"; Rec."Property Code")
                {
                    ToolTip = 'Specifies the value of the Property Code field.';
                }
                field("Member No."; Rec."Member No.")
                {
                    ToolTip = 'Specifies the value of the Member No. field.';
                }
                field(Benevolent; Rec.Benevolent)
                { }
                field("Deposit Contribution"; Rec."Deposit Contribution")
                { }
                field("Registration Fee"; Rec."Registration Fee")
                { }
                field("Share Capital"; Rec."Share Capital")
                { }
                field(NHIF; Rec.NHIF)
                { }
                field("Inua Savings"; Rec."Inua Savings")
                { }
                field("Junior Savings"; Rec."Junior Savings")
                { }


            }
        }
    }
}
