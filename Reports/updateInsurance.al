report 50945 "Update Loan Insurance Property"
{
    Caption = 'Update Loan Insurance Property';
    ProcessingOnly = true;
    UsageCategory = Tasks;
    ApplicationArea = All;

    dataset
    {
        dataitem(InsuranceUpload; "Loan Insurance Upload")
        {
            RequestFilterFields = "Batch No.";

            trigger OnAfterGetRecord()
            var
                LoanRepaymentProperty: Record "Loan Repayment Property";
            begin
                LoanRepaymentProperty.Reset();
                LoanRepaymentProperty.SetRange(
                    "Loan No",
                    InsuranceUpload."Loan No."
                );

                if LoanRepaymentProperty.FindSet(true) then begin
                    repeat
                        if not LoanRepaymentProperty."Pays Insurance" then begin
                            LoanRepaymentProperty."Pays Insurance" := true;
                            LoanRepaymentProperty.Modify();
                        end;
                    until LoanRepaymentProperty.Next() = 0;
                end;
            end;

            trigger OnPostDataItem()
            begin
                Message('Loan Insurance Property update completed.');
            end;
        }
    }
}