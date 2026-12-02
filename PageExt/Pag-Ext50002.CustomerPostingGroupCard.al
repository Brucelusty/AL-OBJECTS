/// <summary>
/// PageExtension Customer Posting Group Card (ID 52188427) extends Record Customer Posting Group Card.
/// </summary>
pageextension 50002 "Customer Posting Group Card" extends "Customer Posting Group Card"
{
    layout
    {
        addafter("Receivables Account")
        {
            field("Customer Type"; Rec."Customer Type")
            {
                ApplicationArea = Basic;
            }
        }

    }
}
