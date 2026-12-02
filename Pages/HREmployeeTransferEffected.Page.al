Page 50812 "HR Employee Transfer Effected"
{
    Editable = false;
    PageType = Card;
    SourceTable = Employee;

    layout
    {
        area(content)
        {
            group(General)
            {
                field(No; Rec."No.")
                {
                    ApplicationArea = Basic;
                }
                field(FirstName; Rec."First Name")
                {
                    ApplicationArea = Basic;
                }
                field(MiddleName; Rec."Middle Name")
                {
                    ApplicationArea = Basic;
                }
                field(LastName; Rec."Last Name")
                {
                    ApplicationArea = Basic;
                }
                /*field(PostalAddress; "Postal Address")
                {
                    ApplicationArea = Basic;
                }
                field(HomePhoneNumber; "Home Phone Number")
                {
                    ApplicationArea = Basic;
                }
                field(CellularPhoneNumber; "Cellular Phone Number")
                {
                    ApplicationArea = Basic;
                }
                field(JobID; "Job ID")
                {
                    ApplicationArea = Basic;
                }*/
                field(JobTitle; Rec."Job Title")
                {
                    ApplicationArea = Basic;
                }
                field(GlobalDimension1Code; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = Basic;
                }
                /*field(GlobalDimension1Name; "Global Dimension 1 Name")
                {
                    ApplicationArea = Basic;
                }*/
                field(GlobalDimension2Code; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = Basic;
                }
                /*field(GlobalDimension2Name; "Global Dimension 2 Name")
                {
                    ApplicationArea = Basic;
                }*/
            }
            /*part(Control16; "HR Emp Transfers")
            {
                Editable = false;
                SubPageLink = "Employee No" = field("No.");
            }*/
        }
    }

    actions
    {
    }
}

