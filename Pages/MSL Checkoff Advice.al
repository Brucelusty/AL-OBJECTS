page 50513 "Masterways Checkoff Advice2"
{
    PageType = List;
    SourceTable = "Masterways Advice2";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Checkoff No"; Rec."Checkoff No")
                {
                }
                field("Member No"; Rec."Member No")
                {
                }
                field("Member Name"; Rec."Member Name")
                {
                }
                field("Member Class"; Rec."Member Class")
                {
                }
                field("Property Code"; Rec."Property Code")
                {
                }

                field("Payroll No"; Rec."Payroll No")
                {
                }
                field("Employer Code"; Rec."Employer Code")
                {
                }
                field("Employer Name"; Rec."Employer Name")
                {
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
                {
                }
                field(SUPERJIJENGE_I; Rec.SUPERJIJENGE_I)
                {
                }
                field(TIMIZA_P; Rec.TIMIZA_P)
                {
                }
                field(TIMIZA_I; Rec.TIMIZA_I)
                {
                }
                field(SUPERT_P; Rec.SUPERT_P)
                {
                }
                field(SUPERT_I; Rec.SUPERT_I)
                {
                }
                field(SUPERFAN_P; SUPERFAN_P)
                {
                }
                field(SUPERFAN_I; SUPERFAN_I)
                {
                }

                field(SCHOOL_P; Rec.SCHOOL_P)
                {
                }
                field(SCHOOL_I; Rec.SCHOOL_I)
                {
                }
                field(SUPERSPECIALO_P; Rec.SUPERSPECIALO_P)
                {
                }
                field(SUPERSPECIALO_I; Rec.SUPERSPECIALO_I)
                {
                }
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
                {
                }
                field(SUPERDHARURA_I; Rec.SUPERDHARURA_I)
                {
                }

                field(SUPERDIGITAL_P; Rec.SUPERDIGITAL_P)
                {
                }
                field(SUPERDIGITAL_I; Rec.SUPERDIGITAL_I)
                {
                }

                field(SHARES; Rec.SHARES)
                {
                }
                field(REGISTER; Rec.REGISTER)
                {
                }
                field(SUPERSTAFFSALARYA_P; Rec.SUPERSTAFFSALARYA_P)
                {
                }
                field(SUPERSTAFFSALARYA_I; Rec.SUPERSTAFFSALARYA_I)
                {
                }
                field(JISORT_P; Rec.JISORT_P)
                {
                }
                field(JISORT_I; Rec.JISORT_I)
                {
                }
                field("IPF LOAN_P"; Rec."IPF LOAN_P")
                {

                }
                field("IPF LOAN_I"; Rec."IPF LOAN_I")
                { }
                field(DARAJA_P; Rec.DARAJA_P)
                { }
                field(DARAJA_I; Rec.DARAJA_I)
                { }
                field(KARIBU_P; Rec.KARIBU_P)
                { }
                field(KARIBU_I; Rec.KARIBU_I)
                { }
                field(HOLIDAY_P; Rec.HOLIDAY_P)
                {
                    Caption = 'FURAHIA_P';
                }
                field(HOLIDAY_I; Rec.HOLIDAY_I)
                {
                    caption = 'FURAHIA_I';
                }
                field(REFINANCE_P; Rec.REFINANCE_P)
                {
                    Caption = 'REFINANCE_P';
                }
                field(REFINANCE_I; Rec.REFINANCE_I)
                {
                    caption = 'REFINANCE_I';
                }
                field("Nhif Contribution"; Rec."Nhif Contribution")
                {
                }
                field("Inua Savings"; Rec."Inua Savings")
                {
                }
                field("Junior Savings"; Rec."Junior Savings")
                {
                }
                field(TOTAL_DISTRIBUTED; Rec.TOTAL_DISTRIBUTED)
                {
                }
            }
        }
    }

    actions
    {
        area(creation)
        {
            action("Generate Advice")
            {
                Image = ExecuteBatch;
                Promoted = true;
                PromotedCategory = Process;
                Visible = false;

                trigger OnAction()
                begin
                    //REPORT.RUN(51516617,TRUE,FALSE);
                    IF CONFIRM('Generate Advice?') THEN BEGIN
                        //  Sfactory2.FnGenerateAdvice();
                        REPORT.RUN(51516617, TRUE, FALSE);
                    END ELSE
                        EXIT;
                end;
            }
        }
    }

    var

}

