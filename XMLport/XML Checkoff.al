xmlport 50024 "Import Checkoff Distributed2"
{
    Format = VariableText;
    Direction = Both;
    schema
    {
        textelement(root)
        {

            tableelement("Checkoff Lines-Distributed"; "Checkoff Lines-Distributed")
            {
                XmlName = 'Receipt';

                fieldelement(CheckoffNo; "Checkoff Lines-Distributed"."Checkoff No")
                {
                }
                fieldelement(PayrollNo; "Checkoff Lines-Distributed"."Payroll No")
                {
                }
                fieldelement(MemberNo; "Checkoff Lines-Distributed"."Member No")
                {
                    FieldValidate = No;
                }
                fieldelement(MemberName; "Checkoff Lines-Distributed"."Member Name")
                {
                    FieldValidate = No;
                }
                fieldelement(Deposits; "Checkoff Lines-Distributed".Deposits)
                {
                }
                fieldelement(JijengeP; "Checkoff Lines-Distributed".JIJENGE_P)
                {
                }
                fieldelement(JijengeI; "Checkoff Lines-Distributed".JIJENGE_I)
                {
                }
                fieldelement(SuperJijengeP; "Checkoff Lines-Distributed".SUPERJIJENGE_P)
                {
                }
                fieldelement(SuperJijengeI; "Checkoff Lines-Distributed".SUPERJIJENGE_I)
                {
                }
                fieldelement(TimizaP; "Checkoff Lines-Distributed".TIMIZA_P)
                {
                }
                fieldelement(TimizaI; "Checkoff Lines-Distributed".TIMIZA_I)
                {
                    FieldValidate = No;
                    MaxOccurs = Once;
                    MinOccurs = Zero;
                    Unbound = false;
                }
                fieldelement(SuperTimizaP; "Checkoff Lines-Distributed".SUPERT_P)
                {
                }
                fieldelement(SuperTimizaI; "Checkoff Lines-Distributed".SUPERT_I)
                {
                }

                fieldelement(SchoolP; "Checkoff Lines-Distributed".SCHOOL_P)
                {
                    MinOccurs = Zero;
                }
                fieldelement(SchoolI; "Checkoff Lines-Distributed".SCHOOL_I)
                {
                    MinOccurs = Zero;
                }

                fieldelement(SuperSpecialOP; "Checkoff Lines-Distributed".SUPERSPECIALO_P)
                {
                }
                fieldelement(SuperSpecialOI; "Checkoff Lines-Distributed".SUPERSPECIALO_I)
                {
                }
                fieldelement(Insurance; "Checkoff Lines-Distributed".INSURANCE)
                {
                    MinOccurs = Zero;
                }

                fieldelement(Topup; "Checkoff Lines-Distributed".TOPUP)
                {
                    MinOccurs = Zero;
                }
                fieldelement(Benovelent; "Checkoff Lines-Distributed".BENEVOLENT)
                {
                    MinOccurs = Zero;
                }

                fieldelement(SupeDharuraP; "Checkoff Lines-Distributed".SUPERDHARURA_P)
                {
                }
                fieldelement(SupeDharuraI; "Checkoff Lines-Distributed".SUPERDHARURA_I)
                {
                }

                fieldelement(SupeDigitalP; "Checkoff Lines-Distributed".SUPERDIGITAL_P)
                {
                }
                fieldelement(SupeDigitalI; "Checkoff Lines-Distributed".SUPERDIGITAL_I)
                {
                }
                fieldelement(SuperFaniP; "Checkoff Lines-Distributed".SUPERFANI_P)
                {
                }
                fieldelement(SuperFaniI; "Checkoff Lines-Distributed".SUPERFANI_I)
                {
                }

                fieldelement(Shares; "Checkoff Lines-Distributed".SHARES)
                {
                    MinOccurs = Zero;
                }

                fieldelement(Reg; "Checkoff Lines-Distributed".REGISTER)
                {
                    MinOccurs = Zero;
                }
                fieldelement(SuperStaffP; "Checkoff Lines-Distributed".SUPERSTAFFSALARYA_P)
                {
                    MinOccurs = Zero;
                }
                fieldelement(SuperStaffI; "Checkoff Lines-Distributed".SUPERSTAFFSALARYA_I)
                {
                    MinOccurs = Zero;
                }
                fieldelement(JisortP; "Checkoff Lines-Distributed".JISORT_P)
                {
                    MinOccurs = Zero;
                }
                fieldelement(JisortI; "Checkoff Lines-Distributed".JISORT_I)
                {
                    MinOccurs = Zero;
                }
                fieldelement(DarajaP; "Checkoff Lines-Distributed".DARAJA_P)
                {
                    MinOccurs = Zero;
                }
                fieldelement(DarajaI; "Checkoff Lines-Distributed".DARAJA_I)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FurahiaP; "Checkoff Lines-Distributed".HOLIDAY_P)
                {
                    MinOccurs = Zero;
                }
                fieldelement(FurahiaI; "Checkoff Lines-Distributed".HOLIDAY_I)
                {
                    MinOccurs = Zero;
                }
                fieldelement(IPFP; "Checkoff Lines-Distributed"."IPF LOAN_P")
                {
                    MinOccurs = Zero;
                }
                fieldelement(IPFI; "Checkoff Lines-Distributed"."IPF LOAN_I")
                {
                    MinOccurs = Zero;
                }
                fieldelement(KaribuP; "Checkoff Lines-Distributed".KARIBU_P)
                {
                    MinOccurs = Zero;
                }
                fieldelement(KaribuI; "Checkoff Lines-Distributed".KARIBU_I)
                {
                    MinOccurs = Zero;
                }
                fieldelement(RefinanceP; "Checkoff Lines-Distributed".REFINANCE_P)
                {
                    MinOccurs = Zero;
                }
                fieldelement(RefinanceI; "Checkoff Lines-Distributed".REFINANCE_I)
                {
                    MinOccurs = Zero;
                }
                fieldelement(NHIF; "Checkoff Lines-Distributed".NHIF)
                {
                    MinOccurs = Zero;
                }
                fieldelement(JuniorS; "Checkoff Lines-Distributed"."Junior Savings")
                {
                    MinOccurs = zero;
                }
                fieldelement(InuaSavings; "Checkoff Lines-Distributed"."Inua Savings")
                {
                    MinOccurs = zero;
                }
                fieldelement(ExpectedAmount; "Checkoff Lines-Distributed".Amount)
                {
                    MinOccurs = zero;
                }


            }
        }
    }

    requestpage
    {

        layout
        {
        }

        actions
        {
        }
    }
}

