#pragma warning disable AL0432
pageextension 50041 "User Group Ext" extends "User Groups"
#pragma warning restore AL0432
{

    layout
    {
        addafter(Name)
        {
            field(Type; Rec.Type)
            {
                ApplicationArea = Basic;
            }
            field(Supervisor; Rec.Supervisor)
            {
                ApplicationArea = Basic;
            }
        }

    }

}


