page 50538 "Portal Pictures and Signarures"
{
    PageType = Card;
    SourceTable = "Member Registration";

    layout
    {
        area(content)
        {
            group("Picture & Signature")
            {
                field(Picture; Rec.Picture)
                {
                    ApplicationArea = Basic;
                }
                field(Signature; Rec.Signature)
                {
                    ApplicationArea = Basic;
                }
            }
            group("ID Front & Back")
            {
                field("ID Front Side"; Rec."Id Front Side")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Id Front Side field.';
                }

                field("ID Back Side"; Rec."ID Back Side")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the ID Back Side field.';
                }
            }
            group("Passport")
            {
                field("Passport Photo"; Rec."Passport Photo")
                {
                    ApplicationArea = all;
                }
            }
        }
    }

    actions
    {
    }
}
