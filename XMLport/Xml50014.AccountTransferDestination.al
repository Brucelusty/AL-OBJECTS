xmlport 50014 "Account Transfer Destination"
{
    Caption = 'Account Transfer Destination';
    Format = VariableText;

    schema
    {
        textelement(RootNodeName)
        {
            tableelement(DestinationAccountTransfers; "Destination Account Transfers")
            {
                fieldelement(MemberNo; DestinationAccountTransfers."Member No.")
                {
                }
                fieldelement(DestinationAccountNo; DestinationAccountTransfers."Destination Account No.")
                {
                }
                fieldelement(DestinationAccountType; DestinationAccountTransfers."Destination Account Type")
                {
                }
                fieldelement(DestinationAmount; DestinationAccountTransfers."Destination Amount")
                {
                }
                fieldelement(DestinationLoanNo; DestinationAccountTransfers."Destination Loan No.")
                {
                }
                fieldelement(DestinationTransactionType; DestinationAccountTransfers."Destination Transaction Type")
                {
                }

                fieldelement(ExternalDocumentNo; DestinationAccountTransfers."External Document No.")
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
