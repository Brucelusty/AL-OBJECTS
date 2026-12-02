table 50359 "Masterways Advice2"
{

    fields
    {
        field(1; "Payroll No"; Code[80])
        {
        }
        field(2; "Member Name"; Text[150])
        {
        }
        field(3; "Member No"; Code[50])
        {
            TableRelation = Members."No.";
            ValidateTableRelation = true;
        }
        field(4; "Checkoff No"; Code[50])
        {
            //The property 'ValidateTableRelation' can only be set if the property 'TableRelation' is set
            //ValidateTableRelation = true;
        }
        field(5; Deposits; Decimal)
        {
        }
        field(6; JIJENGE_P; Decimal)
        {
        }
        field(7; JIJENGE_I; Decimal)
        {
        }
        field(8; TIMIZA_P; Decimal)
        {
        }
        field(9; TIMIZA_I; Decimal)
        {
        }
        field(10; CHWA_P; Decimal)
        {
        }
        field(11; CHWA_I; Decimal)
        {
        }
        field(12; SCHOOL_P; Decimal)
        {
        }
        field(13; SCHOOL_I; Decimal)
        {
        }
        field(14; SPECIAL_P; Decimal)
        {
        }
        field(15; SPECIAL_I; Decimal)
        {
        }
        field(16; INSURANCE; Decimal)
        {
        }
        field(17; LPF; Decimal)
        {
        }
        field(18; TOPUP; Decimal)
        {
        }
        field(19; BENEVOLENT; Decimal)
        {
        }
        field(20; DHARURA_P; Decimal)
        {
        }
        field(21; DHARURA_I; Decimal)
        {
        }
        field(22; DIGITAL_P; Decimal)
        {
        }
        field(23; DIGITAL_I; Decimal)
        {
        }
        field(24; SHORTCALL_P; Decimal)
        {
        }
        field(25; SHORTCALL_I; Decimal)
        {
        }
        field(26; SHARES; Decimal)
        {
        }
        field(27; TOTAL_DISTRIBUTED; Decimal)
        {
        }
        field(28; RENT_P; Decimal)
        {
        }
        field(29; RENT_I; Decimal)
        {
        }
        field(30; REGISTER; Decimal)
        {
        }
        field(31; RECOVERIES; Decimal)
        {
        }
        field(33; test; Code[50])
        {
        }
        field(34; "Transaction Type"; Option)
        {
            OptionCaption = ' ,Registration Fee,Loan,Repayment,Withdrawal,Interest Due,Interest Paid,Benevolent Fund,Deposit Contribution,Penalty Charged,Application Fee,Appraisal Fee,Recoveries,Unallocated Funds,Shares Capital,Loan Adjustment,Dividend,Withholding Tax,Umbrella Fee,Insurance Contribution,Prepayment,By Laws,Xmas Contribution,Penalty Paid,Dev Shares,Co-op Shares,Welfare Contribution 2,Loan Penalty,Loan Guard,Lukenya,Konza,Juja,Housing Water,Housing Title,Housing Main,M Pesa Charge ,Insurance Charge,Insurance Paid,FOSA Account,Partial Disbursement,Loan Due,FOSA Shares,Loan Form Fee,PassBook Fee,Normal shares,FOSA Securities,Savings to Savings,Topup Fee,Credit Policy,Loan Processing Fee';
            OptionMembers = " ","Registration Fee",Loan,Repayment,Withdrawal,"Interest Due","Interest Paid","Benevolent Fund","Deposit Contribution","Penalty Charged","Application Fee","Appraisal Fee",Recoveries,"Unallocated Funds","Shares Capital","Loan Adjustment",Dividend,"Withholding Tax","Umbrella Fee","Insurance Contribution",Prepayment,"By Laws","Xmas Contribution","Penalty Paid","Dev Shares","Co-op Shares","Welfare Contribution 2","Loan Penalty","Loan Guard",Lukenya,Konza,Juja,"Housing Water","Housing Title","Housing Main","M Pesa Charge ","Insurance Charge","Insurance Paid","FOSA Account","Partial Disbursement","Loan Due","FOSA Shares","Loan Form Fee","PassBook Fee","Normal shares","FOSA Securities","Savings to Savings","Topup Fee","Credit Policy","Loan Processing Fee";
        }
        field(35; "Loan No."; Code[10])
        {
            TableRelation = Loans."Loan No.";
            ValidateTableRelation = true;
        }
        field(36; Amount; Decimal)
        {
        }
        field(37; "Entry No"; Integer)
        {
        }
        field(38; SUPERSTAFFSALARYA_P; Decimal)
        {
        }
        field(39; SUPERSTAFFSALARYA_I; Decimal)
        {
        }
        field(40; SUPERT_P; Decimal)
        {
        }
        field(41; SUPERT_I; Decimal)
        {
        }
        field(42; SUPERJIJENGE_P; Decimal)
        {
        }
        field(43; SUPERJIJENGE_I; Decimal)
        {
        }
        field(44; JISORT_P; Decimal)
        {
        }
        field(45; JISORT_I; Decimal)
        {
        }
        field(46; SUPERDHARURA_P; Decimal)
        {
        }
        field(47; SUPERDHARURA_I; Decimal)
        {
        }
        field(48; SUPERDIGITAL_P; Decimal)
        {
        }
        field(49; SUPERDIGITAL_I; Decimal)
        {
        }
        field(50; SUPERSPECIALO_P; Decimal)
        {
        }
        field(51; SUPERSPECIALO_I; Decimal)
        {
        }
        field(52; "Employer Code"; Code[35])
        {

        }
        field(53; "Employer Name"; Text[100])
        {
        }
        field(54; "Excise Duty"; Decimal)
        {
        }
        field(55; "Loan Penalty"; Decimal)
        {
        }
        field(56; "Property Code"; Code[50])
        {
        }
        field(57; "Nhif Contribution"; Decimal)
        {
        }
        field(58; STAFFSALARY_P; Decimal)
        {
        }
        field(59; STAFFSALARY_I; Decimal)
        {
        }
        field(60; "Account No"; code[80])
        {
        }
        field(61; "Member Class"; code[20])
        {
        }
        field(62; "Junior Savings"; Decimal)
        {
        }
        field(63; "Inua Savings"; Decimal)
        {
        }
        field(64; "IPF LOAN_P"; Decimal)
        {
        }
        field(65; "IPF LOAN_I"; Decimal)
        {
        }
        field(66; "DARAJA_P"; Decimal)
        {
        }
        field(67; "DARAJA_I"; Decimal)
        {
        }
        field(68; "KARIBU_P"; Decimal)
        {
        }
        field(69; "KARIBU_I"; Decimal)
        {
        }
        field(70; "HOLIDAY_P"; Decimal)
        {
        }
        field(71; "HOLIDAY_I"; Decimal)
        {
        }
        field(72; "REFINANCE_I"; Decimal)
        {
        }
        field(73; "REFINANCE_P"; Decimal)
        {
        }
        field(74; "SUPERFAN_P"; Decimal)
        {
        }
        field(75; "SUPERFAN_I"; Decimal)
        {
        }
    }

    keys
    {
        key(Key1; "Member No", "Property Code", "Checkoff No", "Member Class")
        {
        }
    }

    fieldgroups
    {
    }


}

