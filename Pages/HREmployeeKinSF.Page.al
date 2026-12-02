Page 50619 "HR Employee KinSF"
{
    Caption = 'HR Employee Kin & Beneficiaries';
    PageType = List;
    SourceTable = "HR Employee Kin";

    layout
    {
        area(content)
        {
            repeater(Control1000000000)
            {
                field(Type; Rec.Type)
                {
                    ApplicationArea = Basic;
                }
                field(Relationship; Rec.Relationship)
                {
                    ApplicationArea = Basic;
                }
                field(SurName; Rec.SurName)
                {
                    ApplicationArea = Basic;
                }
                field(OtherNames; Rec."Other Names")
                {
                    ApplicationArea = Basic;
                }
                field(IDNoPassportNo; Rec."ID No/Passport No")
                {
                    ApplicationArea = Basic;
                }
                field(DateOfBirth; Rec."Date Of Birth")
                {
                    ApplicationArea = Basic;
                }
                field(Occupation; Rec.Occupation)
                {
                    ApplicationArea = Basic;
                }
                field(Address; Rec.Address)
                {
                    ApplicationArea = Basic;
                }
                field(Email; Rec."E-mail")
                {
                    ApplicationArea = Basic;
                }
                field(OfficeTelNo; Rec."Office Tel No")
                {
                    ApplicationArea = Basic;
                }
                field(HomeTelNo; Rec."Home Tel No")
                {
                    ApplicationArea = Basic;
                }
                field(Comment; Rec.Comment)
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
            group(NextofKin)
            {
                Caption = '&Next of Kin';
                action(Comments)
                {
                    ApplicationArea = Basic;
                    Caption = 'Co&mments';
                    /*RunObject = Page "Human Resource Comment Sheet";
                    RunPageLink = "Table Name"=const(3),
                                  "No."=field("Employee Code"),
                                  "Table Line No."=field("Line No.");*/
                }
            }
        }
    }

    var
        D: Date;
}

