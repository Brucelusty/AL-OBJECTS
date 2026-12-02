/*
Page 50711 "HR Medical Scheme Members Card"
{
    PageType = Card;
    SourceTable = "HR Medical Scheme Members";

    layout
    {
        area(content)
        {
            group(General)
            {
                field(SchemeNo; "Scheme No")
                {
                    ApplicationArea = Basic;
                }
                field(EmployeeNo; "Employee No")
                {
                    ApplicationArea = Basic;
                }
                field(FirstName; "First Name")
                {
                    ApplicationArea = Basic;
                }
                field(LastName; "Last Name")
                {
                    ApplicationArea = Basic;
                }
                field(Designation; Designation)
                {
                    ApplicationArea = Basic;
                }
                field(Department; Department)
                {
                    ApplicationArea = Basic;
                }
                field(SchemeJoinDate; "Scheme Join Date")
                {
                    ApplicationArea = Basic;
                }
                field(SchemeAnniversary; "Scheme Anniversary")
                {
                    ApplicationArea = Basic;
                }
                field(OutPatientLimit; "Out-Patient Limit")
                {
                    ApplicationArea = Basic;
                }
                field(CummAmountSpentOut; "Cumm.Amount Spent Out")
                {
                    ApplicationArea = Basic;
                }
                field(BalanceOutPatient; "Balance Out- Patient")
                {
                    ApplicationArea = Basic;
                }
                field(InpatientLimit; "In-patient Limit")
                {
                    ApplicationArea = Basic;
                }
                field(CummAmountSpent; "Cumm.Amount Spent")
                {
                    ApplicationArea = Basic;
                }
                field(BalanceInPatient; "Balance In- Patient")
                {
                    ApplicationArea = Basic;
                }
                field(MaximumCover; "Maximum Cover")
                {
                    ApplicationArea = Basic;
                }
            }
        }
    }

    actions
    {
        area(navigation)
        {
            group(Functions)
            {
                Caption = '&Functions';
                action(MedicalClaims)
                {
                    ApplicationArea = Basic;
                    Caption = 'Medical Claims';
                    Image = PersonInCharge;
                    Promoted = true;
                    PromotedCategory = Category4;
                }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Medscheme.Reset;
        Medscheme.SetRange(Medscheme."Scheme No", "Scheme No");
        if Medscheme.Find('-') then begin
            "Out-Patient Limit" := Medscheme."Out-patient limit";
            "In-patient Limit" := Medscheme."In-patient limit";
            "Balance In- Patient" := "In-patient Limit" - "Cumm.Amount Spent";
            "Balance Out- Patient" := "Out-Patient Limit" - "Cumm.Amount Spent Out";
        end;
    end;

    trigger OnInit()
    begin

        Medscheme.Reset;
        Medscheme.SetRange(Medscheme."Scheme No", "Scheme No");
        if Medscheme.Find('-') then begin
            "Out-Patient Limit" := Medscheme."Out-patient limit";
            "In-patient Limit" := Medscheme."In-patient limit";
            "Balance In- Patient" := "In-patient Limit" - "Cumm.Amount Spent";
            "Balance Out- Patient" := "Out-Patient Limit" - "Cumm.Amount Spent Out";
        end;
    end;

    trigger OnOpenPage()
    begin
        Medscheme.Reset;
        Medscheme.SetRange(Medscheme."Scheme No", "Scheme No");
        if Medscheme.Find('-') then begin
            "Out-Patient Limit" := Medscheme."Out-patient limit";
            "In-patient Limit" := Medscheme."In-patient limit";
            "Balance In- Patient" := "In-patient Limit" - "Cumm.Amount Spent";
            "Balance Out- Patient" := "Out-Patient Limit" - "Cumm.Amount Spent Out";
        end;
    end;

    var
    //objSchMembers: Record UnknownRecord39003981;
    //objScmDetails: Record UnknownRecord39003980;
    //decInPatientBal: Decimal;
    //Medscheme: Record UnknownRecord39003980;


}
*/

