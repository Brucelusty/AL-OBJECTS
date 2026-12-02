report 50944 "Process Loan Insurance"
{
    Caption = 'Process Loan Insurance';
    UsageCategory = Tasks;
    ApplicationArea = All;
    ProcessingOnly = true;

    dataset
    {
        dataitem(InsuranceUpload; "Loan Insurance Upload")
        {
            DataItemTableView = where(Processed = const(false));

            trigger OnAfterGetRecord()
            var
                Loan: Record Loans;
                LRec: Record Loans;
                StopInterest: Boolean;
                IntDueDate: Date;
                InterestAmount: Decimal;
            begin
                ErrorMessage := '';

                // -------------------------------------------------
                // 1. Find the loan from the uploaded Loan No.
                // -------------------------------------------------
                if not Loan.Get(InsuranceUpload."Loan No.") then begin
                    InsuranceUpload."Error Message" :=
                        StrSubstNo(
                            'Loan %1 does not exist.',
                            InsuranceUpload."Loan No.");

                    InsuranceUpload.Modify();
                    CurrReport.Skip();
                end;

                // -------------------------------------------------
                // 2. Check that the loan is posted
                // -------------------------------------------------
                if not Loan.Posted then begin
                    InsuranceUpload."Error Message" :=
                        'Loan is not posted.';

                    InsuranceUpload.Modify();
                    CurrReport.Skip();
                end;

                // -------------------------------------------------
                // 3. Do not process Mobile Loans
                // -------------------------------------------------
                if Loan."Mobile Loan" then begin
                    InsuranceUpload."Error Message" :=
                        'Mobile loan.';

                    InsuranceUpload.Modify();
                    CurrReport.Skip();
                end;

                // -------------------------------------------------
                // 4. Do not process loans with Stop Interest Due
                // -------------------------------------------------
                if Loan."Stop Interest Due" then begin
                    InsuranceUpload."Error Message" :=
                        'Loan has Stop Interest Due enabled.';

                    InsuranceUpload.Modify();
                    CurrReport.Skip();
                end;

                // -------------------------------------------------
                // 5. Get CURRENT outstanding balance from BC
                // -------------------------------------------------
                Loan.SetFilter("Date Filter", '..%1', PDate);
                Loan.CalcFields(
                    "Outstanding Principal",
                    "Outstanding Interest");

                InsuranceUpload."System Outstanding Balance" :=
                    Loan."Outstanding Principal";

                // -------------------------------------------------
                // 6. Must have outstanding principal
                // -------------------------------------------------
                if Loan."Outstanding Principal" <= 0 then begin
                    InsuranceUpload."Error Message" :=
                        'No outstanding principal.';

                    InsuranceUpload.Modify();
                    CurrReport.Skip();
                end;

                // -------------------------------------------------
                // 7. Check loan product exclusions
                //    Same exclusions as Report 50341
                // -------------------------------------------------
                if Loan."Loan Product Type" in ['L16', 'L05', 'L09'] then begin
                    InsuranceUpload."Error Message" :=
                        StrSubstNo(
                            'Loan product %1 is excluded from insurance.',
                            Loan."Loan Product Type");

                    InsuranceUpload.Modify();
                    CurrReport.Skip();
                end;

                // -------------------------------------------------
                // 8. Check Member / Employer Stop Interest Due
                //    Same logic as existing Report 50341
                // -------------------------------------------------
                StopInterest := false;

                Members.Reset();
                Members.SetLoadFields("No.", "Employer Code");

                if Members.Get(Loan."Member No.") then begin

                    Customer.Reset();
                    Customer.SetLoadFields(
                        "No.",
                        "Employer Code",
                        "Stop Interest Due");

                    if Customer.Get(Members."Employer Code") then
                        if Customer."Stop Interest Due" then
                            StopInterest := true;
                end;

                if StopInterest then begin
                    InsuranceUpload."Error Message" :=
                        'Member employer has Stop Interest Due enabled.';

                    InsuranceUpload.Modify();
                    CurrReport.Skip();
                end;

                // -------------------------------------------------
                // 9. Check Last Insurance Due Date
                // -------------------------------------------------
                Loan.CalcFields("Last Ins. Due Date");

                if Loan."Last Ins. Due Date" >= CalcDate('-CM', PDate) then begin
                    InsuranceUpload."Error Message" :=
                        StrSubstNo(
                            'Insurance is not yet due. Last insurance due date is %1.',
                            Loan."Last Ins. Due Date");

                    InsuranceUpload.Modify();
                    CurrReport.Skip();
                end;

                // -------------------------------------------------
                // 10. Loan Anniversary rule
                // -------------------------------------------------
                if SaccoSetup."Loan Insurance Date" =
                   SaccoSetup."Loan Insurance Date"::"Loan Anniversary"
                then begin

                    IntDueDate :=
                        Periodic.GetLoanRePaymentDate(
                            Loan,
                            PDate);

                    if IntDueDate <> PDate then begin
                        InsuranceUpload."Error Message" :=
                            StrSubstNo(
                                'Insurance is not due today. Expected date is %1.',
                                IntDueDate);

                        InsuranceUpload.Modify();
                        CurrReport.Skip();
                    end;
                end;

                // -------------------------------------------------
                // 11. Calculate insurance using BC's balance
                // -------------------------------------------------
                InterestAmount :=
                    Round(
                        Periodic.GetInsuranceAmount(
                            Loan."Loan No.",
                            BillDate,
                            false),
                        0.01,
                        '>');

                InsuranceUpload."Insurance Amount" :=
                    InterestAmount;

                if InterestAmount <= 0 then begin
                    InsuranceUpload."Error Message" :=
                        'Calculated insurance amount is zero.';

                    InsuranceUpload.Modify();
                    CurrReport.Skip();
                end;

                // -------------------------------------------------
                // 12. Generate the actual insurance buffer entry
                //    using your EXISTING procedure
                // -------------------------------------------------
                Periodic.GenerateLoanMonthlyInsurance(
                    Loan."Loan No.",
                    BillDate,
                    PDate);

                // -------------------------------------------------
                // 13. Mark upload line as processed
                // -------------------------------------------------
                InsuranceUpload.Processed := true;
                InsuranceUpload."Error Message" := '';
                InsuranceUpload.Modify();

            end;

            trigger OnPostDataItem()
            begin
                Message(
                    'Loan insurance processing completed.');
            end;

            trigger OnPreDataItem()
            begin
                SaccoSetup.Get();

                // Default dates
                if BillDate = 0D then
                    BillDate := Today;

                if PDate = 0D then
                    PDate := Today;

                // -------------------------------------------------
                // Apply the same insurance-date rules as Report 50341
                // -------------------------------------------------

                if SaccoSetup."Loan Insurance Date" <>
                   SaccoSetup."Loan Insurance Date"::"User Defined At Run Time"
                then begin

                    if SaccoSetup."Loan Insurance Date" =
                       SaccoSetup."Loan Insurance Date"::"Begining of Month"
                    then begin
                        if PDate <> CalcDate('-CM', PDate) then
                            CurrReport.Quit;
                    end;

                    if SaccoSetup."Loan Insurance Date" =
                       SaccoSetup."Loan Insurance Date"::"End of Month"
                    then begin
                        if PDate <> CalcDate('CM', PDate) then
                            CurrReport.Quit;
                    end;

                    if SaccoSetup."Loan Insurance Date" =
                       SaccoSetup."Loan Insurance Date"::"Mid Month"
                    then begin
                        IntDate :=
                            Dmy2date(
                                15,
                                Date2dmy(Today, 2),
                                Date2dmy(Today, 3));

                        if PDate <> IntDate then
                            CurrReport.Quit;
                    end;

                    if SaccoSetup."Loan Insurance Date" =
                       SaccoSetup."Loan Insurance Date"::"Specific Date"
                    then begin

                        SaccoSetup.TestField(
                            "Specific Loan Insurance Day");

                        IntDate :=
                            Dmy2date(
                                SaccoSetup."Specific Loan Insurance Day",
                                Date2dmy(Today, 2),
                                Date2dmy(Today, 3));

                        if PDate <> IntDate then
                            CurrReport.Quit;
                    end;
                end;
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Insurance Processing';

                    field("Interest Date"; BillDate)
                    {
                        ApplicationArea = Basic;
                    }

                    field("Posting Date"; PDate)
                    {
                        ApplicationArea = Basic;
                    }
                }
            }
        }
    }

    var
        Periodic: Codeunit "Sacco Activities";
        SaccoSetup: Record "Sacco Setup";
        Members: Record Members;
        Customer: Record Members;
        BillDate: Date;
        PDate: Date;
        IntDate: Date;
        ErrorMessage: Text[250];
}