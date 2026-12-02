table 50595 "ObjID Renumber Upgrade Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            AutoIncrement = true;
        }
        field(2; "Old Table Id"; Integer) { }
        field(3; "New Table Id"; Integer) { }
        field(4; "Rows Copied"; Integer) { }
        field(5; "Rows Failed"; Integer) { }
        field(6; "Failed Record Key"; Text[250]) { }
        field(7; "Error Text"; Text[2048]) { }
        field(8; "Logged At"; DateTime) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}
