
Page 50013 "Finance Role Center"
{
    PageType = RoleCenter;

    layout
    {
        area(rolecenter)
        {
            group(Control6)
            {
                part(Control3; "Member Activites")
                {
                }
                part(Control5; "Loan Activities")
                {
                }
                part(Control8; "Common Activities")
                {
                }
                part(Control45; "Self Service")
                {
                    ApplicationArea = RelationshipMgmt;
                }
            }
            group(Control2)
            {
                systempart(Control1; Notes)
                {
                    ApplicationArea = All;
                }
                systempart(Control9; Notes)
                {
                    ApplicationArea = All;
                }
            }

            group(Control12)
            {
                systempart(Control10; Notes)
                {
                    ApplicationArea = All;
                }
                systempart(Control11; Notes)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
    }
}

