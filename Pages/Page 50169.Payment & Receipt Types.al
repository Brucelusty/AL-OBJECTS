
Page 50169 "Payment & Receipt Types"
{
    PageType = List;
    SourceTable = "Payment & Receipt Types";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Code"; Rec.Code)
                {
                    ApplicationArea = Basic;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = Basic;
                }
                field(AccountType; Rec."Account Type")
                {
                    ApplicationArea = Basic;
                }
                field(AccountNo; Rec."Account No.")
                {
                    ApplicationArea = Basic;
                }
                field(Type; Rec.Type)
                {
                    ApplicationArea = Basic;
                }
                field(VAT; Rec."VAT %")
                {
                    ApplicationArea = Basic;
                }
                field(WithholdingVAT; Rec."Withholding VAT %")
                {
                    ApplicationArea = Basic;
                }
                field(Tax; Rec."Tax %")
                {
                    ApplicationArea = Basic;
                }
                field(WithholdingTax; Rec."Withholding Tax %")
                {
                    ApplicationArea = Basic;
                }
                field(DefaultGrouping; Rec."Default Grouping")
                {
                    ApplicationArea = Basic;
                }
                field(TaxGLAccount; Rec."Tax GL Account")
                {
                    ApplicationArea = Basic;
                }
                field(VATGLAccount; Rec."VAT GL Account")
                {
                    ApplicationArea = Basic;
                }
                field(DailyTaxExemptAmount; Rec."Daily Tax Exempt. Amount")
                {
                    ApplicationArea = Basic;
                }
            }
        }
    }

    actions
    {
    }
}

