report 50337 "Share Capital Listing"
{
    ApplicationArea = All;
    Caption = 'Share Capital Listing';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/ShareCapitalListing.rdlc';
    dataset
    {
        dataitem(Vendor; "Savings Accounts")
        {
            DataItemTableView = where("Product Category" = filter("Share Capital"));
            CalcFields = "New Balance (LCY)";
            RequestFilterFields = "Member No.", "No.";
            column(MemberNumber; "Member No.")
            {
            }
            column(IDentityCardNumber; "ID No.")
            {
            }
            column(MemberName; Name)
            {
            }
            column(ShareNumber; "No.")
            {
            }
            column(BalanceLCY; "New Balance (LCY)")
            {
            }
            column(ShareType; "Product Category")
            {
            }
            dataitem(Member; Members)
            {
                dataitemlink = "No." = field("Member No.");
                column(Gender; Gender)
                {
                }
                column(Date_of_Birth; "Date of Birth")
                { }

            }
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(AsAt; AsAt)
                {
                    ApplicationArea = All;
                    Caption = 'As At';
                    ToolTip = 'Specifies the date to which the report is to be generated.';
                }
            }
        }
        actions
        {
            area(Processing)
            {
            }
        }
    }
    var
        AsAt: Date;
}
