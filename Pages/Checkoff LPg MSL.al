page 50516 "Checkoff Processing Lines-D1"
{
    DelayedInsert = false;
    DeleteAllowed = true;
    Editable = true;
    InsertAllowed = true;
    ModifyAllowed = true;
    PageType = ListPart;
    SourceTable = "Checkoff Lines-Distributed";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Payroll No"; Rec."Payroll No")
                {
                    StyleExpr = CoveragePercentStyle;
                }
                field("Member Name"; Rec."Member Name")
                {
                    Editable = true;
                    StyleExpr = CoveragePercentStyle;
                }
                field("Member No"; Rec."Member No")
                {
                }
                field("Checkoff No"; Rec."Checkoff No")
                {
                    Visible = true;
                }
                field(Deposits; Rec.Deposits)
                {
                }

                field(JIJENGE_P; Rec.JIJENGE_P)
                {
                }
                field(JIJENGE_I; Rec.JIJENGE_I)
                {
                }
                field(SUPERJIJENGE_P; Rec.SUPERJIJENGE_P)
                { }
                field(SUPERJIJENGE_I; Rec.SUPERJIJENGE_I)
                { }

                field(TIMIZA_P; Rec.TIMIZA_P)
                {
                }
                field(TIMIZA_I; Rec.TIMIZA_I)
                {
                }
                field(SUPERT_P; Rec.SUPERT_P)
                { }
                field(SUPERT_I; Rec.SUPERT_I)
                { }
                field(SCHOOL_P; Rec.SCHOOL_P)
                {
                }
                field(SCHOOL_I; Rec.SCHOOL_I)
                {
                }
                field(SUPERSPECIALO_P; Rec.SUPERSPECIALO_P)
                { }
                field(SUPERSPECIALO_I; Rec.SUPERSPECIALO_I)
                { }
                field(INSURANCE; Rec.INSURANCE)
                {
                }
                field(TOPUP; Rec.TOPUP)
                {
                }
                field(BENEVOLENT; Rec.BENEVOLENT)
                {
                }
                field(SUPERDHARURA_P; Rec.SUPERDHARURA_P)
                { }
                field(SUPERDHARURA_I; Rec.SUPERDHARURA_I)
                { }
                field(SUPERDIGITAL_P; Rec.SUPERDIGITAL_P)
                { }
                field(SUPERDIGITAL_I; Rec.SUPERDIGITAL_I)
                { }
                field(SUPERFANI_P; SUPERFANI_P)
                { }
                field(SUPERFANI_I; SUPERFANI_I)
                { }


                field(SHARES; Rec.SHARES)
                {
                }
                field(REGISTER; Rec.REGISTER)
                {
                }
                field(SUPERSTAFFSALARYA_P; Rec.SUPERSTAFFSALARYA_P)
                { }
                field(SUPERSTAFFSALARYA_I; Rec.SUPERSTAFFSALARYA_I)
                { }
                field(JISORT_P; Rec.JISORT_P)
                { }
                field(JISORT_I; Rec.JISORT_I)
                { }
                field(DARAJA_P; Rec.DARAJA_P)
                { }
                field(DARAJA_I; Rec.DARAJA_I)
                { }
                field(HOLIDAY_P; Rec.HOLIDAY_P)
                {
                    caption = 'FURAHIA_P';
                }
                field(HOLIDAY_I; Rec.HOLIDAY_I)
                {
                    Caption = 'FURAHIA_I';
                }
                field("IPF LOAN_P"; Rec."IPF LOAN_P")
                { }
                field("IPF LOAN_I"; Rec."IPF LOAN_I")
                { }
                field(KARIBU_P; Rec.KARIBU_P)
                { }
                field(KARIBU_I; Rec.KARIBU_I)
                { }
                field(REFINANCE_P; Rec.REFINANCE_P)
                { }
                field(REFINANCE_I; Rec.REFINANCE_I)
                { }

                field(NHIF; Rec.NHIF)
                { }
                field("Junior Savings"; Rec."Junior Savings")
                {
                }
                field("Inua Savings"; Rec."Inua Savings")
                { }
                field(Amount; Rec.Amount)
                {
                    Caption = 'Expected Amount';
                }
                field("Excess Amount"; Rec."Excess Amount")
                {
                    Style = Unfavorable;

                }
                field("Validation Error"; Rec."Validation Error")
                {
                    StyleExpr = CoveragePercentStyle;
                    Editable = false;
                }
                field(TOTAL_DISTRIBUTED; Rec.TOTAL_DISTRIBUTED)
                {
                }
                field("Transferred to Journal"; Rec."Transferred to Journal")
                {
                }
                field("Total Transferred"; Rec."Total Transferred")
                {
                    Editable = false;
                    Style = Subordinate;
                }

            }
        }
    }

    actions
    {
    }

    trigger OnAfterGetRecord()
    begin
        SetStyles();
    end;

    var
        CoveragePercentStyle: Text;
        TotalTransferedStyle: Text;

    local procedure SetStyles()
    begin
        CoveragePercentStyle := 'Strong';
        IF (Rec."Member No" = '') OR (Rec."Validation Error" <> '') THEN
            CoveragePercentStyle := 'Unfavorable';
        IF (Rec."Member No" <> '') AND (Rec."Validation Error" = '') THEN
            CoveragePercentStyle := 'Favorable';

        TotalTransferedStyle := 'Strong';
    end;
}

