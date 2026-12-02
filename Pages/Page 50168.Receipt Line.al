
Page 50168 "Receipt Line"
{
    PageType = ListPart;
    SourceTable = "Document Line";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(Type; Rec.Type)
                {
                    ApplicationArea = Basic;
                    TableRelation = "Payment & Receipt Types" where(Type = const(Receipt));
                }
                field(AccountType; Rec."Account Type")
                {
                    ApplicationArea = Basic;
                }
                field("Member No."; Rec."Member No.")
                {
                    ApplicationArea = Basic;
                }
                field(AccountNo; Rec."Account No.")
                {
                    ApplicationArea = Basic;
                }
                field(LoanNo; Rec."Loan No.")
                {
                    ApplicationArea = Basic;

                    trigger OnValidate()
                    begin
                        if Loans.Get(Rec."Loan No.") then
                            if Loans."Loan Product Type Name" <> '' then
                                if ReceiptHeader.Get(Rec."Header No.") then begin
                                    Rec.Description := StrSubstNo(Loans."Loan Product Type Name" + ' - ' + Format(ReceiptHeader."Pay Mode"));
                                    //Description := Loans."Loan Product Type Name"
                                end
                                else
                                    Rec.Description := 'Loan Repayment';

                    end;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = Basic;
                }
                field(Amount; Rec.Amount)
                {
                    ApplicationArea = Basic;

                    trigger OnValidate()
                    begin
                        if Rec."Account Type" = Rec."account type"::Credit then begin
                            Rec.TestField("Loan No.");
                            Loans.Get(Rec."Loan No.");
                            Loans.CalcFields("Total Outstanding Balance");
                            if Rec.Amount > Loans."Total Outstanding Balance" then
                                Error('This will lead to Overpayment of this Loan. Current Total Loan Balance is %1', Loans."Total Outstanding Balance");
                        end;
                    end;
                }
                field("Principal Due"; Rec."Principal Due")
                {
                    ApplicationArea = Basic;
                }
                field("Interest Due"; Rec."Interest Due")
                {
                    ApplicationArea = Basic;
                }
                field("Insurance Due"; Rec."Insurance Due")
                {
                    ApplicationArea = Basic;
                }
                field("Transaction Type"; Rec."Transaction Type")
                {
                    ApplicationArea = Basic;
                }
                /*
                field(TaxableAmount; "Taxable Amount")
                {
                    ApplicationArea = Basic;
                }*/
                /*
                field(TaxAmount; "Tax Amount")
                {
                    ApplicationArea = Basic;
                }
                field(WithholdingTax; "Withholding Tax")
                {
                    ApplicationArea = Basic;
                }
                field(VATAmount; "VAT Amount")
                {
                    ApplicationArea = Basic;
                }
                field(WithholdingVAT; "Withholding VAT")
                {
                    ApplicationArea = Basic;
                }
            
                field(NetAmount; "Net Amount")
                {
                    ApplicationArea = Basic;
                }*/
                /*
                field(AppliestoDocType;"Applies-to Doc. Type")
                {
                    ApplicationArea = Basic;
                }
                field(AppliestoDocNo;"Applies-to Doc. No.")
                {
                    ApplicationArea = Basic;
                }
                field(AppliestoID;"Applies-to ID")
                {
                    ApplicationArea = Basic;
                }
                */
                field(ShortcutDimension1Code; Rec."Shortcut Dimension 1 Code")
                {
                    ApplicationArea = Basic;
                }
                field(ShortcutDimension2Code; Rec."Shortcut Dimension 2 Code")
                {
                    ApplicationArea = Basic;
                }
                /*field("Sales Invoice No"; "Sales Invoice No")
                {
                    ApplicationArea = Basic;
                }*/
            }
        }
    }

    actions
    {
    }

    var
        Loans: Record Loans;
        ReceiptHeader: Record "Receipt Header";
}

