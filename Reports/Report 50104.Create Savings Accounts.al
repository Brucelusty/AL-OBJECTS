
Report 50104 "Create Savings Accounts"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Create Savings Accounts.rdlc';

    dataset
    {
        dataitem(Members; Members)
        {
            RequestFilterFields = "No.";
            column(ReportForNavId_1; 1)
            {
            }

            trigger OnAfterGetRecord()
            begin
                ProductSetup.Reset;
                ProductSetup.SetRange("Product Class", ProductSetup."product class"::Savings);
                ProductSetup.SetRange("Auto Open Member Account", true);
                if ProductSetup.FindFirst then begin
                    repeat
                        MemberActivities.CreateSavingsAccount(ProductSetup, Members, 0, true, ProductSetup."Repay Mode");
                    until ProductSetup.Next = 0;
                end;
            end;

            trigger OnPreDataItem()
            begin

                // Members.SetRange(Type, Members.Type::Member);
            end;
        }
    }

    requestpage
    {

        layout
        {
        }

        actions
        {
        }
    }

    labels
    {
    }

    var
        ProductSetup: Record "Product Setup";
        MemberActivities: Codeunit "Member Activities";
}

