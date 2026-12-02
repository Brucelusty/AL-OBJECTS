
Page 50174 "Staggered Header Card"
{
    PageType = Card;
    SourceTable = "Staggered Header.";

    layout
    {
        area(content)
        {
            group(General)
            {
                field("Code"; Rec.Code)
                {
                    ApplicationArea = Basic;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = Basic;
                }
            }
            part(Control5; "Staggered Lines")
            {
                SubPageLink = Code = field(Code);
            }
        }
    }

    actions
    {
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Type := Rec.Type::Staggered;
    end;
}

