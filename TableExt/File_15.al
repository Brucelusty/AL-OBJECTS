
/// <summary>
/// TableExtension tableextension52188402 (ID 52188502) extends Record G/L Account.
/// </summary>
TableExtension 50017 tableextension52188402 extends "G/L Account"
{
    fields
    {
        field(50000; "Cashier G/L"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50001; "Can Pay Board"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50002; "Can Pay Staff"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50003; "Can Pay Member"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(52188423; "Expense Code"; Code[20])
        {
            Caption = 'Expense Code';
            DataClassification = ToBeClassified;
        }
        field(52188424; "Budget Controlled"; Boolean)
        {
            Caption = 'Budget Controlled';
            DataClassification = ToBeClassified;
        }
        field(52188425; "Budget Control Account"; Code[20])
        {
            Caption = 'Budget Control Account';
            DataClassification = ToBeClassified;
        }
        field(50050; "Other Disclosure2"; Option)
        {
            OptionCaption = ' ,liquidity,ProvisionforLoanLoss';
            OptionMembers = " ",liquidity,ProvisionforLoanLoss;
        }
        field(50052; "Other Disclosure"; Option)
        {
            OptionCaption = ' ,CoreCapital,Netsupus,Liquidity,DepositLiabilites,ProvisionforLoanLoss,OtherLiabilities,DeductionC';
            OptionMembers = " ",CoreCapital,Netsupus,Liquidity,DepositLiabilites,ProvisionforLoanLoss,OtherLiabilities,DeductionC;
        }
    }

}

