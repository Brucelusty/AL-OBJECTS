
Page 50057 "Property Codes"
{
    PageType = List;
    SourceTable = "Member Property Codes";
    DeleteAllowed = false;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;


    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Property Code"; Rec."Property Code")
                {
                    ApplicationArea = Basic;
                }
                field(Benevolent; Rec.Benevolent)
                {
                    ApplicationArea = Basic;
                }
                field("Deposit Contribution"; Rec."Deposit Contribution")
                {
                    ApplicationArea = Basic;
                }
                field("Registration Fee"; Rec."Registration Fee")
                {
                    ApplicationArea = Basic;
                }
                field("Share Capital"; Rec."Share Capital")
                {
                    ApplicationArea = Basic;
                }
                field(NHIF; Rec.NHIF)
                {
                    ApplicationArea = Basic;
                }
                field("Inua Savings"; Rec."Inua Savings")
                {
                    ApplicationArea = Basic;
                }
                field("Junior Savings"; Rec."Junior Savings")
                {
                    ApplicationArea = Basic;
                }
                field("Pays Insurance"; Rec."Pays Insurance")
                {
                    ApplicationArea = Basic;
                }

                field(Category; Rec.Category)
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

