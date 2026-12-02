table 50436 "Loan Notification Log"
{
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Loan No."; Code[20]) { }
        field(3; "Arrears Stage"; Integer) { }
        field(4; "Date Sent"; Date) { }
    }

    keys
    {
        key(PK; "Loan No.", "Arrears Stage") { }
    }
}
