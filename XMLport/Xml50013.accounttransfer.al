xmlport 50013 "Account Transfer Source"
{
    Caption = 'Account Transfer Source';
    Format = VariableText;

    schema
    {
        textelement(RootNodeName)
        {
            tableelement(SourceAccountTransfer; "Source Account Transfer")
            {
                fieldelement(MemberNo; SourceAccountTransfer."Member No.")
                {
                }
                fieldelement(SourceAccountType; SourceAccountTransfer."Source Account Type")
                {
                }
                fieldelement(SourceAccountNo; SourceAccountTransfer."Source Account No.")
                {
                }
                fieldelement(SourceAmount; SourceAccountTransfer."Source Amount")
                {
                }
                fieldelement(SourceLoanNo; SourceAccountTransfer."Source Loan No.")
                {
                }
                fieldelement(SourceTransactionType; SourceAccountTransfer."Source Transaction Type")
                {
                }
                fieldelement(ExternalDocumentNo; SourceAccountTransfer."External Document No.")
                {

                }

            }
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group(GroupName)
                {
                }
            }
        }
        actions
        {
            area(processing)
            {
            }
        }
    }
}
