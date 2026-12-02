
PageExtension 50032 pageextension52188457 extends "FA Depreciation Books"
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

