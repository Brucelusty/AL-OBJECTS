
Page 50001 "Member Activites"
{
    PageType = CardPart;
    SourceTable = "Sacco Cues";

    layout
    {
        area(content)
        {
            cuegroup(Members)
            {
                Caption = 'Members';
                field(MembersActive; Rec."Members - Active")
                {
                    ApplicationArea = Basic;
                    Style = Favorable;
                    StyleExpr = true;
                    Image = People;
                    LookupPageId = "Member List";
                    DrillDownPageId = "Member List";

                }
                field(MemberInActive; Rec."Members-InActive")
                {
                    ApplicationArea = Basic;
                    Style = StrongAccent;
                    StyleExpr = true;
                    Image = People;
                    Caption = 'Members - InActive';
                    LookupPageId = "Member List";
                    DrillDownPageId = "Member List";
                }

                field(MembersDormant; Rec."Members - Dormant")
                {
                    ApplicationArea = Basic;
                    Style = Unfavorable;
                    StyleExpr = true;
                    LookupPageId = "Member List";
                    DrillDownPageId = "Member List";
                }
                field(MembersClosed; Rec."Members - Closed")
                {
                    ApplicationArea = Basic;
                    Style = Subordinate;
                    StyleExpr = true;
                    LookupPageId = "Member List";
                    DrillDownPageId = "Member List";
                }
                field(MembersDeceased; Rec."Members - Deceased")
                {
                    ApplicationArea = Basic;
                    Style = Ambiguous;
                    StyleExpr = true;
                    LookupPageId = "Member List";
                    DrillDownPageId = "Member List";
                }
            }
        }
    }

    actions
    {
    }

    trigger OnOpenPage()
    begin
        Rec.Reset;
        if not Rec.Get then begin
            Rec.Init;
            Rec.Insert;
        end;
    end;
}

