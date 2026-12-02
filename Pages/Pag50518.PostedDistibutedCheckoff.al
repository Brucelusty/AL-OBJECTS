namespace Masterways.Masterways;

page 50518 "Posted  Distibuted Checkoff"
{
    CardPageID = "Processed Checkoff Header";
    Editable = false;
    PageType = List;
    ApplicationArea = All;
    DeleteAllowed = false;
    InsertAllowed = false;
    Caption = 'Posted  Distibuted Checkoff';

    SourceTable = "Checkoff Header-Distributed";
    SourceTableView = WHERE(Posted = FILTER(true));

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(No; Rec."No.")
                {
                }
                field("Posted By"; Rec."Posted By")
                {
                }
                field("Account No"; Rec."Account No")
                {
                }
                field("Document No"; Rec."Document No")
                {
                }
                field(Amount; Rec.Amount)
                {
                }
                field("Account Name"; Rec."Account Name")
                {
                }
                field("Employer Code"; Rec."Employer Code")
                {
                }
            }
        }
    }

    actions
    {
    }
}


