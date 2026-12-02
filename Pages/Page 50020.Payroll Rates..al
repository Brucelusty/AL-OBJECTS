
Page 50020 "Payroll Rates."
{
    ApplicationArea = Basic;
    PageType = Card;
    SourceTable = "Payroll Rates";
    UsageCategory = Tasks;

    layout
    {
        area(content)
        {
            group(TaxRelief)
            {
                Caption = 'Tax Relief';
                field(Control33; Rec."Tax Relief")
                {
                    ApplicationArea = Basic;
                }
                field(InsuranceRelief; Rec."Insurance Relief")
                {
                    ApplicationArea = Basic;
                }
                field(MaxRelief; Rec."Max Relief")
                {
                    ApplicationArea = Basic;
                }
                field(DisbledTaxLimit; Rec."Disbled Tax Limit")
                {
                    ApplicationArea = Basic;
                }
            }
            group(NHIF)
            {
                Caption = 'SHIF';
                field(NHIFBasedon; Rec."NHIF Based on")
                {
                    ApplicationArea = Basic;
                    visible = false;
                }
                field("NHIF Relief"; Rec."NHIF Relief")
                {
                    ApplicationArea = Basic;
                    visible = false;
                }
                field("SHIF %"; Rec."SHIF %")
                {
                    ApplicationArea = Basic;
                }
            }
            group(NITA)
            {
                Caption = 'NITA';
                field(NITAAmount; Rec."NITA Amount")
                {
                    ApplicationArea = Basic;
                }
                field(NITANumber; Rec."NITA Number")
                {
                    ApplicationArea = Basic;
                }
            }
            group(Pension)
            {
                Caption = 'Pension';
                field(MaxPensionContribution; Rec."Max Pension Contribution")
                {
                    ApplicationArea = Basic;
                }
                field(TaxOnExcessPension; Rec."Tax On Excess Pension")
                {
                    ApplicationArea = Basic;
                }
            }
            group(Mortgage)
            {
                Caption = 'Mortgage';
                field(MortgageReliefLessfromTaxablePay; Rec."Mortgage Relief")
                {
                    ApplicationArea = Basic;
                    Caption = 'Mortgage Relief (Less from Taxable Pay)';
                }
                field(MortgageReliefPercentage; Rec."Mortgage Relief Percentage")
                {
                    ApplicationArea = Basic;
                }
            }
        }
    }

    actions
    {
    }

    trigger OnInit()
    begin
        RestrictAccess
    end;


    procedure RestrictAccess()
    var
        SaccoPermissions: Record "User Setup";
    begin
        SaccoPermissions.Reset;
        SaccoPermissions.SetRange("User ID", UserId);
        SaccoPermissions.SetRange(Payroll, true);
        if not SaccoPermissions.FindFirst then
            Error('You do not have the following permission: "Payroll"');
    end;
}

