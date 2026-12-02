
Page 50164 "Picture & Signature"
{
    PageType = CardPart;
    SourceTable = "Member Images";

    layout
    {
        area(content)
        {
            group(Picture_)
            {
                field("."; Rec.Picture)
                {
                    ApplicationArea = Basic;
                    Caption = '.';
                }
            }
            group(Signature_)
            {
                field(".."; Rec.Signature)
                {
                    ApplicationArea = Basic;
                    Caption = '..';
                }
            }
        }
    }

    actions
    {
    }
}

