
PageExtension 50033 pageextension52188458 extends "FA Depreciation Books Subform"
{
    layout
    {
        addafter("Straight-Line %")
        {
            field("Customized Depr. Amount"; Rec."Customized Depr. Amount")
            {
                ApplicationArea = Basic;
            }
        }
    }
}

