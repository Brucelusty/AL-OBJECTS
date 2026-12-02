pageextension 50045 "Fixed Asset" extends "Fixed Asset Card"
{
    layout
    {

        addafter("Responsible Employee")
        {
            field("Year of Purchase"; Rec."Year of Purchase")
            {
                ApplicationArea = Basic;
            }
            field("Acquisition Cost"; Rec."Acquisition Cost")
            {
                ApplicationArea = Basic;
            }
            field("Asset Type"; Rec."Asset Type")
            {
                ApplicationArea = Basic;
            }
            field("Active Life Time"; Rec."Active Life Time")
            {
                ApplicationArea = Basic;
            }
        }
    }
}
