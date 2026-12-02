Table 50585 "HR Employee Bank Accounts"
{
    DrillDownPageID = "HR Bank Accounts List";
    LookupPageID = "HR Bank Accounts List";

    fields
    {
        field(1; "Line No."; Integer)
        {
            AutoIncrement = true;
            Editable = false;
        }
        field(2; "Employee Code"; Code[20])
        {
            Editable = false;
        }
        field(3; "Bank  Code"; Code[20])
        {
            //TableRelation = Table39004003.Field1;

            trigger OnValidate()
            begin
                "Bank Name" := '';
                "Branch Code" := '';
                "Branch Name" := '';

                /*
                PRBankAccount.Reset;
                PRBankAccount.SetRange(PRBankAccount."Bank Code","Bank  Code");
                if PRBankAccount.Find('-') then
                begin
                    "Bank Name":=PRBankAccount."Bank Name";
                  "Percentage to Transfer":=100;
                end;
                */
            end;
        }
        field(4; "Bank Name"; Text[100])
        {
            Editable = false;
        }
        field(5; "Branch Code"; Code[20])
        {
            //TableRelation = Table39004002.Field1 where (Field3=field("Bank  Code"));

            trigger OnValidate()
            begin

                /*
                PRBankBranch.Reset;
                PRBankBranch.SetRange(PRBankBranch."Branch Code","Branch Code");
                if PRBankBranch.Find('-') then
                begin
                    "Branch Name":=PRBankBranch."Branch Name";
                end;
                */
            end;
        }
        field(6; "Branch Name"; Text[100])
        {
            Editable = false;
        }
        field(7; "A/C  Number"; Code[20])
        {
        }
        field(8; "Percentage to Transfer"; Decimal)
        {

            trigger OnValidate()
            var
                currAmount: Decimal;
                Total: Decimal;
            begin
                /*
                HREmployeeBankAcc.reset;
                HREmployeeBankAcc.setrange(HREmployeeBankAcc."Employee Code","Employee Code");
                if HREmployeeBankAcc.find('-') then
                begin
                    Total:=0;
                    currAmount:=HREmployeeBankAcc."Amount to Transfer (%)";
                    repeat
                        Total += HREmployeeBankAcc."Amount to Transfer (%)";
                    until HREmployeeBankAcc.next = 0;
                    if total + curramount > 100 then error('Percentage of amount to tranfer exceed 100%');
                end;
                */

            end;
        }
        field(50000; "Old A/C  Number"; Code[20])
        {
        }
        field(50001; "Member No"; Code[20])
        {
        }
    }

    keys
    {
        key(Key1; "Line No.", "Employee Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }

    var
    /*
        HREmployeeBankAcc: Record UnknownRecord52018715;
        PRBankAccount: Record UnknownRecord39004003;
        PRBankBranch: Record UnknownRecord39004002;
        */
}

