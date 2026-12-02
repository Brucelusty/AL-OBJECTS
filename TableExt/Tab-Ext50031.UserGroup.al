#pragma warning disable AL0432
TableExtension 50031 UserGroupExt extends "User Group"
#pragma warning restore AL0432
{
    fields
    {

        //Unsupported feature: Property Modification (Data type) on ""User Group Code"(Field 1)".

        field(50050; Type; Option)
        {
            OptionMembers = " ","File Movement";
        }
        field(50051; Supervisor; Code[50])
        {
            TableRelation = "User Setup";
        }
    }
}

