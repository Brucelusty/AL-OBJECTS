
PageExtension 50019 pageextension52188444 extends "Bank Account List"
{

    //Unsupported feature: Property Insertion (DeleteAllowed) on ""Bank Account List"(Page 371)".

    layout
    {
        addafter("Post Code")
        {
            field("GL Account"; Rec."GL Account")
            {
                ApplicationArea = Basic;
            }
            field("Net Change (LCY)"; Rec."Net Change (LCY)")
            {
                ApplicationArea = Basic;
            }
        }
    }
}

