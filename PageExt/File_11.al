
PageExtension 50005 pageextension52188430 extends "Company Information"
{
    layout
    {
        addafter(Picture)
        {
            field("Letter Head"; Rec."Letter Head")
            {
                ApplicationArea = Basic, Suite;
                ToolTip = 'Specifies the picture that has been set up for the company, such as a company logo.';

                trigger OnValidate()
                begin
                    CurrPage.SaveRecord;
                end;
            }
            field("Letter Footer"; Rec."Letter Footer")
            {
                ApplicationArea = Basic, Suite;
                ToolTip = 'Specifies the picture that has been set up for the company.';

                trigger OnValidate()
                begin
                    CurrPage.SaveRecord;
                end;
            }
            group("Current Year")
            {
                field("Year Start"; Rec."Year Start")
                {
                    ApplicationArea = Basic;
                }
                field("Year End"; Rec."Year End")
                {
                    ApplicationArea = Basic;
                }
            }
            group("Payroll")
            {
                field("KRA PIN"; Rec."KRA PIN")
                {
                    ApplicationArea = Basic;
                }
            }
        }
    }
}

