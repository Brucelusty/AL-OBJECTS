report 50170 "Deposit Listing"
{
    ApplicationArea = All;
    Caption = 'Deposit Listing';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Deposit Listing.rdlc';
    dataset
    {
        dataitem(SavingsAccount; "Savings Accounts")
        {
            DataItemTableView = where("Product Category" = filter(<> "Registration Fee"));
            CalcFields = "New Balance (LCY)", "Saving Type";
            RequestFilterFields = "Member No.", "No.";

            column(DepositNumber; "No.")
            {
            }
            column(MemberNo; "Member No.")
            {
            }
            column(MemberName; Name)
            {
            }
            column(IDNo; "ID No.")
            {
            }
            column(DepositType; "Saving Type")
            {
            }
            column(DepositInterest; Interest)
            {
            }
            column(DepositBalance; "New Balance (LCY)")
            {
            }
            column(BranchName; "Global Dimension 2 Code")
            {
            }
            column(DepositName; "Product Name")
            {
            }
            dataitem(Member; Members)
            {
                dataitemlink = "No." = field("Member No.");
                column(Sex; Gender)
                {
                }
                column(Date_of_Birth; "Date of Birth")
                { }
                column(TypeofMembership; Type)
                { }

            }

            trigger OnAfterGetRecord()
            var
                FDAccount: Record "Fixed Deposit Accounts";
            begin
                ProductFactory.reset;
                ProductFactory.setrange("Product ID", SavingsAccount."Product Type");
                If ProductFactory.FindFirst() then Interest := ProductFactory."Interest Rate (Max.)";

                if SavingsAccount."Product Category" = SavingsAccount."Product Category"::"Fixed Deposit" then begin
                    FDAccount.Reset();
                    FDAccount.SetRange("Fixed Account No.", SavingsAccount."No.");
                    if FDAccount.FindFirst() then
                        Interest := FDAccount."FD Annual Interest %";
                    if FDAccount."Negotiated Interest %" > 0 then
                        Interest := FDAccount."Negotiated Interest %";
                end;

            end;

            trigger OnPreDataItem()
            begin
                SavingsAccount.SetFilter("Date Filter", '..%1', AsAt);
            end;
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
        ProductFactory: Record "Product Setup";
        Interest: Decimal;
        AsAt: Date;
}
