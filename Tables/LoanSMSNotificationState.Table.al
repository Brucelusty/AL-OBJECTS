table 50999 "Loan SMS Notification State"
{
    fields
    {
        field(1; "Loan No."; Code[20])
        {
            TableRelation = Loans."Loan No.";
        }
        field(2; "Clearance SMS Sent"; Boolean)
        {
        }
        field(3; "Top-Up Eligibility Active"; Boolean)
        {
        }
        field(4; "Top-Up SMS Sent"; Boolean)
        {
        }
        field(5; "Defaulter SMS Sent"; Boolean)
        {
        }
        field(6; "Payment SMS Document"; Code[20])
        {
        }
        field(7; "Last Defaulter SMS Date"; Date)
        {
        }
    }

    keys
    {
        key(PK; "Loan No.")
        {
            Clustered = true;
        }
    }
}
