
Page 50056 "HR Deparments"
{
    PageType = List;
    SourceTable = "HR Departments";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(Department; Rec.Department)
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

