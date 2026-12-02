page 50517 "Checkoff Processing-D List2"
{
    CardPageID = "Checkoff Processing Header-D1";
    Editable = false;
    PageType = List;
    SourceTable = "Checkoff Header-Distributed";
    SourceTableView = WHERE(Posted = FILTER(false));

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

