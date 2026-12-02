
PageExtension 50007 pageextension52188432 extends "G/L Account Card"
{
    layout
    {
        addafter("Direct Posting")
        {
            field("Cashier G/L"; Rec."Cashier G/L")
            {
                ApplicationArea = Basic;
            }
            field("Can Pay Board"; Rec."Can Pay Board")
            {
                ApplicationArea = Basic;
            }
            field("Can Pay Staff"; Rec."Can Pay Staff")
            {
                ApplicationArea = Basic;
            }

            field("Can Pay Member"; Rec."Can Pay Member")
            {
                ApplicationArea = Basic;
            }
            field("Budget Controlled"; Rec."Budget Controlled")
            {
                ApplicationArea = Basic;
            }
            field("Other Disclosure"; Rec."Other Disclosure")
            {
                ApplicationArea = Basic;
            }
            field("Other Disclosure2"; Rec."Other Disclosure2")
            {
                ApplicationArea = Basic;
            }

        }


        modify("Direct Posting")
        {
            trigger OnAfterValidate()
            var
                GLEntry: Record "G/L Entry";
            begin
                if Rec."Direct Posting" then begin

                    RestrictAccess;
                    /*
                    GLEntry.Reset();
                    GLEntry.SetRange("G/L Account No.", "No.");
                    if GLEntry.FindFirst() then
                        Error('You cannot update an account with existing ledger entries');
                    */
                end;

            end;

        }

    }

    procedure RestrictAccess()
    var
        SaccoPermissions: Record "User Setup";
    begin
        SaccoPermissions.Reset;
        SaccoPermissions.SetRange("User ID", UserId);
        SaccoPermissions.SetRange("Finance Setups", true);
        if not SaccoPermissions.FindFirst then
            Error('You do not have the following permission: "Finance Setups"');
    end;
}

