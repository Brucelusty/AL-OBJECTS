/// <summary>
/// Table Loans Repayment Property (ID 52188769).
/// </summary>
table 50344 "Loan Repayment Property"
{
    Caption = 'Loan Repayment Property';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Loan No"; Code[20])
        {
            Caption = 'Loan No';
            Editable = false;
        }
        field(2; "Member No."; Code[20])
        {
            Caption = 'Member No';
            TableRelation = Members where("No." = field("Member No."));
        }
        field(4; "Property Code"; Code[20])
        {
            Caption = 'Property Code';
            TableRelation = "Member Property Codes";
        }
        field(5; Amount; Decimal)
        {
            Caption = 'Repayment Amount';

        }
        field(6; "Distribution %"; Decimal)
        {
            trigger OnValidate()
            var
                Loans: Record Loans;
            begin
                Loans.Reset();
                Loans.SetRange("Loan No.", "Loan No");
                if Loans.FindFirst() then Amount := Loans.Repayment * "Distribution %" / 100;

            end;
        }
        field(7; "Interest Amount"; Decimal)
        {

        }
        field(8; "Principal Amount"; Decimal)
        {

        }
        field(9; "Stop Interest Advice"; Boolean)
        {
        }
        field(11; "Pays Insurance"; Boolean)
        {
        }
    }
    keys
    {
        key(Key1; "Loan No", "Member No.", "Property Code")
        {
            Clustered = true;
        }
    }
}
