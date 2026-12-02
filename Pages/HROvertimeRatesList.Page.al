Page 50784 "HR Overtime Rates List"
{
    PageType = List;
    SourceTable = "HR Overtime Rates";
    CardPageId = "HR Overtime Rates Card";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(ConversionType; Rec."Conversion Type")
                {
                    ApplicationArea = Basic;
                }
                field(ExtraHoursRate; Rec."Extra Hours Rate")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field("WeekDay Hours Rate"; Rec."WeekDay Hours Rate")
                {
                    ApplicationArea = Basic;
                }
                field("Holiday/Sunday Hours Rate"; Rec."Holiday/Sunday Hours Rate")
                {
                    ApplicationArea = Basic;
                }
            }
        }
        area(factboxes)
        {
            systempart(Control8; Outlook)
            {
            }
            systempart(Control9; Notes)
            {
            }
        }
    }

    actions
    {
    }
}

