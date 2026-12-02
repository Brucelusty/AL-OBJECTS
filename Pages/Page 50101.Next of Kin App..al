
Page 50101 "Next of Kin App."
{
    PageType = List;
    SourceTable = "Next of Kin.";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Principal ID No."; Rec."Principal ID No.")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field(IDNo; Rec."ID No.")
                {
                    Caption = 'ID No./Birth Cert. No.';
                    ApplicationArea = Basic;
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = Basic;
                }
                field(DateofBirth; Rec."Date of Birth")
                {
                    ApplicationArea = Basic;
                    trigger OnValidate()
                    begin
                        Rec.Age := 0;
                        if Rec."Date of Birth" <> 0D then
                            Rec.Age := Date2DMY(Today, 3) - Date2DMY(Rec."Date of Birth", 3);

                    end;
                }
                field(Age; Rec.Age)
                {
                    Editable = false;
                    ApplicationArea = Basic;
                }
                field(Email; Rec.Email)
                {
                    ApplicationArea = Basic;
                }

                field(MobilePhoneNo; Rec."Mobile Phone No.")
                {
                    ApplicationArea = Basic;
                }
                field(Relationship; Rec.Relationship)
                {
                    ApplicationArea = Basic;
                }
                field("Next Of Kin"; Rec."Next Of Kin")
                {
                    ApplicationArea = Basic;

                }
                field(Beneficiary; Rec.Beneficiary)
                {
                    ApplicationArea = Basic;
                }
                field("%Allocation"; Rec."%Allocation")
                {
                    ApplicationArea = Basic;
                }
            }
        }
    }

    actions
    {
    }

    trigger OnAfterGetCurrRecord()
    begin
        Rec.Age := 0;
        if Rec."Date of Birth" <> 0D then
            Rec.Age := Date2DMY(Today, 3) - Date2DMY(Rec."Date of Birth", 3);
    end;

    var
        Age: Integer;

}

