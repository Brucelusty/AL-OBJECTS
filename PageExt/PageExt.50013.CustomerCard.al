// Welcome to your new AL extension.
// Remember that object names and IDs should be unique across all extensions.
// AL snippets start with t*, like tpageext - give them a try and happy coding!

pageextension 50013 CustomerCardExt extends "Customer Card"
{

    layout
    {

        addafter(Name)
        {
            field("Account Type"; Rec."Account Type")
            {
                ApplicationArea = Basic;
                trigger OnValidate()
                begin
                    UpdateControls();
                end;
            }
            field("Advice Method"; Rec."Advice Method")
            {
                ApplicationArea = Basic;
            }
            field(Type; Rec.Type)
            {
                ApplicationArea = Basic;
            }
            field("Employer Based Staff Nos"; Rec."Employer Based Staff Nos")
            {
                ApplicationArea = Basic;
            }
            field("Remove Loan Restriction"; Rec."Remove Loan Restriction")
            {
                ApplicationArea = Basic;
            }



        }
        addafter(ContactName)
        {


        }

        addafter(Invoicing) // Existing control on the page
        {
            group("Lease Agreement")
            {
                Visible = LeaseDetVisible;



            }
        }
    }
    trigger OnAfterGetCurrRecord()
    begin
        UpdateControls;
    end;

    var

        LeaseDetVisible: Boolean;



    procedure UpdateControls()
    begin

        if Rec."Account Type" = Rec."Account Type"::Tenant then
            LeaseDetVisible := true
        else
            LeaseDetVisible := false;
    end;
}