page 50515 "Checkoff Processing Header-D1"
{
    DeleteAllowed = false;
    PageType = Card;
    SourceTable = "Checkoff Header-Distributed";
    SourceTableView = WHERE(Posted = filter(false));

    layout
    {
        area(content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    Editable = false;
                }
                field("Entered By"; Rec."Entered By")
                {
                    Enabled = false;
                }
                field("Date Entered"; Rec."Date Entered")
                {
                    Editable = false;
                }
                field("Member Class"; Rec."Member Class")
                {

                }
                field("Posting date"; Rec."Posting date")
                {
                    Editable = true;
                }
                field("Loan CutOff Date"; Rec."Loan CutOff Date")
                {
                    Visible = false;
                }
                field(Remarks; Rec.Remarks)
                {
                    Editable = false;
                }
                field("Posted By"; Rec."Posted By")
                {
                    Visible = false;
                }
                field("Account Type"; Rec."Account Type")
                {
                }
                field("Account No"; Rec."Account No")
                {
                }
                field("Employer Name"; Rec."Employer Name")
                {
                    Editable = false;
                }
                field("Employer Code"; Rec."Employer Code")
                {
                }
                field("Document No"; Rec."Document No")
                {
                    Caption = 'Document No./ Cheque No.';
                    ShowMandatory = true;
                }
                field(Posted; Rec.Posted)
                {
                    Editable = false;
                    Visible = false;
                }
                field(Amount; Rec.Amount)
                {
                }
                field("Total Scheduled"; Rec."Total Scheduled")
                {
                    Enabled = false;
                    Importance = Promoted;
                    Style = Strong;
                    StyleExpr = TRUE;
                }
                field("Total Count"; Rec."Total Count")
                {
                    Enabled = false;
                    Importance = Promoted;
                    Style = Favorable;
                    StyleExpr = TRUE;
                }
                field("Total Journal Amount"; Rec."Total Journal Amount")
                {
                    Enabled = false;
                    Importance = Promoted;
                    Style = Attention;
                    StyleExpr = TRUE;
                }
            }
            part("Checkoff Lines-Distributed"; "Checkoff Processing Lines-D1")
            {
                Caption = 'Checkoff Lines-Distributed';
                SubPageLink = "Checkoff No" = FIELD("No.");
            }
        }
    }

    actions
    {
        area(processing)
        {
            action("Clear Lines")
            {
                Image = CheckList;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;

                trigger OnAction()
                begin
                    IF CONFIRM('This Action will clear all the Lines for the current Check off. Do you want to Continue') = FALSE THEN
                        EXIT;
                    ReceiptLine.RESET;
                    ReceiptLine.SETRANGE(ReceiptLine."Checkoff No", Rec."No.");
                    ReceiptLine.DELETEALL;

                    BATCH_TEMPLATE := 'GENERAL';
                    BATCH_NAME := 'CHECKOFF';
                    DOCUMENT_NO := Rec.Remarks;
                    GenJournalLine.RESET;
                    GenJournalLine.SETRANGE("Journal Template Name", BATCH_TEMPLATE);
                    GenJournalLine.SETRANGE("Journal Batch Name", BATCH_NAME);
                    GenJournalLine.DELETEALL;
                end;
            }
            action("Import Checkoff Distributed")
            {
                Caption = 'Import Checkoff';
                Image = Import;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                RunObject = XMLport "Import Checkoff Distributed2";
            }

            action("Validate Checkoff")
            {
                Caption = 'Validate Checkoff';
                Image = ViewCheck;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;

                trigger OnAction()
                begin
                    Rec.TESTFIELD("Document No");
                    Rec.TESTFIELD(Amount);

                    BATCH_TEMPLATE := 'GENERAL';
                    BATCH_NAME := 'CHECKOFF';
                    DOCUMENT_NO := Rec.Remarks;
                    GenJournalLine.RESET;
                    GenJournalLine.SETRANGE("Journal Template Name", BATCH_TEMPLATE);
                    GenJournalLine.SETRANGE("Journal Batch Name", BATCH_NAME);
                    GenJournalLine.DELETEALL;


                    ReceiptLine.RESET;
                    ReceiptLine.SETRANGE(ReceiptLine."Checkoff No", Rec."No.");
                    IF ReceiptLine.FindFirst() THEN BEGIN
                        REPEAT
                            ReceiptLine."Member No" := '';
                            ReceiptLine."Member Name" := '';
                            ReceiptLine.TOTAL_DISTRIBUTED := 0;
                            ReceiptLine."Transferred to Journal" := false;
                            ReceiptLine."Excess Amount" := 0;
                            ReceiptLine.MODIFY;
                        UNTIL ReceiptLine.NEXT = 0;
                    END;

                    ReceiptLine.RESET;
                    ReceiptLine.SETRANGE(ReceiptLine."Checkoff No", Rec."No.");
                    IF ReceiptLine.FindFirst() THEN BEGIN
                        REPEAT
                            Memb.RESET;
                            Memb.SETRANGE("Payroll/Staff No.", ReceiptLine."Payroll No");
                            IF Memb.FindFirst() THEN BEGIN
                                ReceiptLine."Member No" := Memb."No.";
                                ReceiptLine."Member Name" := Memb.Name;
                                ReceiptLine.TOTAL_DISTRIBUTED := CalculateTotalDistributed(ReceiptLine);
                                // ReceiptLine.CALCSUMS(TOTAL_DISTRIBUTED);

                                ReceiptLine.MODIFY;
                            END;
                        UNTIL ReceiptLine.NEXT = 0;
                    END;
                    ReceiptLine.CALCSUMS(TOTAL_DISTRIBUTED);
                    ValidationErrorCount := ValidateCheckoffRows();
                    CurrPage.Update(false);
                    if ValidationErrorCount > 0 then
                        MESSAGE('%1 member row(s) need correction. See the highlighted rows and Validation Error column.', ValidationErrorCount)
                    else
                        MESSAGE('Validation was successfully completed');
                end;
            }
            action("Unallocated Funds")
            {
                Promoted = true;
                PromotedCategory = "Report";
                Visible = false;

                trigger OnAction()
                begin
                    ReptProcHeader.RESET;
                    ReptProcHeader.SETRANGE(ReptProcHeader."No.", Rec."No.");
                    IF ReptProcHeader.FIND('-') THEN
                        REPORT.RUN(51516542, TRUE, FALSE, ReptProcHeader);
                end;
            }

            action("Process Checkoff Distributed")
            {
                Caption = 'Process Checkoff';
                Image = Apply;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;

                trigger OnAction()
                var
                    RunBal: Decimal;
                    InsAmt: Decimal;
                begin
                    IF CONFIRM('Are you sure you want to Transfer this Checkoff to Journals ?') = TRUE THEN BEGIN
                        ValidationErrorCount := ValidateCheckoffRows();
                        CurrPage.Update(false);
                        if ValidationErrorCount > 0 then begin
                            MESSAGE('%1 member row(s) need correction. Check the highlighted rows before processing.', ValidationErrorCount);
                            exit;
                        end;

                        Rec.TESTFIELD("Document No");
                        Rec.TESTFIELD(Amount);
                        Rec.CalcFields("Total Scheduled");
                        IF Rec.Amount <> Round(Rec."Total Scheduled", 0.01, '=') THEN
                            ERROR('Scheduled Amount must be equal to the Cheque Amount');

                        Datefilter := '..' + FORMAT(Rec."Posting date");

                        BATCH_TEMPLATE := 'GENERAL';
                        BATCH_NAME := 'CHECKOFF';
                        DOCUMENT_NO := Rec."Document No";
                        Counter := 0;
                        Percentage := 0;
                        TotalCount := 0;


                        GenJournalLine.RESET;
                        GenJournalLine.SETRANGE("Journal Template Name", BATCH_TEMPLATE);
                        GenJournalLine.SETRANGE("Journal Batch Name", BATCH_NAME);
                        GenJournalLine.DELETEALL;
                        LineNo := 0;

                        ReceiptLine.RESET;
                        ReceiptLine.SETRANGE("Checkoff No", Rec."No.");
                        IF ReceiptLine.FIND('-') THEN BEGIN
                            ReceiptLine."Excess Amount" := 0;
                            ReceiptLine."Total Transferred" := 0;

                            Window.OPEN('@1@');
                            TotalCount := ReceiptLine.COUNT;
                            REPEAT
                                FnUpdateProgressBar();

                                IF ReceiptLine."Member No" <> '' THEN BEGIN
                                    ReceiptLine."Total Transferred" := 0;
                                    ReceiptLine.Modify();
                                    //----------------------------1. DEPOSITS----------------------------------------------------------------
                                    //get Deposit contr acc
                                    SavAcc.Reset;
                                    SavAcc.SetRange("Product Category", SavAcc."Product Category"::"Deposit Contribution");
                                    SavAcc.SetRange("Member No.", ReceiptLine."Member No");
                                    If SavAcc.FindFirst() then begin

                                        AccNo := SavAcc."No.";
                                        Desc := StrSubstNo(Format(SavAcc."Product Category") + ':' + SavAcc."Member No.");

                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                        ReceiptLine.Deposits * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);

                                        ReceiptLine."Transferred to Journal" := true;
                                        ReceiptLine."Total Transferred" += ReceiptLine.Deposits;

                                        ReceiptLine.Modify();
                                    end;

                                    RunBal := ReceiptLine.INSURANCE;

                                    LoansRec.Reset();
                                    LoansRec.SetCurrentKey("Loan No.");
                                    LoansRec.SetAscending("Loan No.", false);
                                    LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                    LoansRec.Setfilter("Outstanding Insurance", '>0');
                                    LoansRec.SetAutoCalcFields("Outstanding Insurance");
                                    LoansRec.SetLoadFields("Outstanding Insurance");
                                    if LoansRec.FindFirst() then begin
                                        repeat

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");
                                            InsAmt := LoansRec."Outstanding Insurance";

                                            if InsAmt > RunBal then
                                                InsAmt := RunBal;

                                            SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                            InsAmt * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Insurance Paid", 'BOSA', '', false);

                                            ReceiptLine."Transferred to Journal" := true;

                                            ReceiptLine."Total Transferred" += InsAmt;
                                            ReceiptLine.Modify();

                                            RunBal -= InsAmt;
                                        until LoansRec.Next() = 0;
                                    end;

                                    if RunBal > 0 then
                                        ReceiptLine."Excess Amount" += RunBal;

                                    //----------------------------2. JIJENGE_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('JIJENGE', ReceiptLine.JIJENGE_P, ReceiptLine."Member No") THEN BEGIN

                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                        (ReceiptLine.JIJENGE_P + ReceiptLine.JIJENGE_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);

                                    END ELSE BEGIN
                                        //GetJijengeLoandet
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'JIJENGE');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin

                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.JIJENGE_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.JIJENGE_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                ReceiptLine.JIJENGE_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);


                                            //----------------------------3. JIJENGE_I------------------------------------------------------------------

                                            if ReceiptLine.JIJENGE_I > LoansRec."Outstanding Interest"
                                             then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.JIJENGE_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                ReceiptLine.JIJENGE_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Transferred to Journal" := true;

                                            ReceiptLine."Total Transferred" += ReceiptLine.JIJENGE_P + ReceiptLine.JIJENGE_I;
                                            ReceiptLine.Modify();
                                        end;
                                    END;


                                    //----------------------------4. TIMIZA_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('TIMIZA', ReceiptLine.TIMIZA_P, ReceiptLine."Member No") THEN BEGIN

                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                        (ReceiptLine.TIMIZA_P + ReceiptLine.TIMIZA_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);


                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'TIMIZA');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        // LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.TIMIZA_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.TIMIZA_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                ReceiptLine.TIMIZA_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                            //----------------------------4. TIMIZA_I------------------------------------------------------------------
                                            if ReceiptLine.TIMIZA_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.TIMIZA_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                ReceiptLine.TIMIZA_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.TIMIZA_P + ReceiptLine.TIMIZA_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;
                                    END;

                                    //----------------------------5. SUPERTIMIZA_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('SUPERT', ReceiptLine.TIMIZA_P, ReceiptLine."Member No") THEN BEGIN

                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                        (ReceiptLine.SUPERT_P + ReceiptLine.SUPERT_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);


                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'SUPERT');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.SUPERT_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.SUPERT_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                ReceiptLine.SUPERT_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                            //----------------------------5. SUPERTIMIZA_I------------------------------------------------------------------
                                            if ReceiptLine.SUPERT_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.SUPERT_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                ReceiptLine.SUPERT_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.SUPERT_P + ReceiptLine.SUPERT_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;
                                    END;


                                    //----------------------------6. CHWA_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('CHWA', ReceiptLine.CHWA_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                        (ReceiptLine.CHWA_P + ReceiptLine.CHWA_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);

                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'CHWA');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.CHWA_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.CHWA_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                ReceiptLine.CHWA_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                            //----------------------------7. CHWA_I------------------------------------------------------------------
                                            if ReceiptLine.CHWA_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.CHWA_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                ReceiptLine.CHWA_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.CHWA_P + ReceiptLine.CHWA_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;
                                    END;


                                    //----------------------------8. SCHOOL_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('SCHOOL', ReceiptLine.SCHOOL_P, ReceiptLine."Member No") THEN BEGIN

                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                        (ReceiptLine.SCHOOL_P + ReceiptLine.SCHOOL_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);

                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'SCHOOL');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.SCHOOL_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.SCHOOL_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                ReceiptLine.SCHOOL_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                            //----------------------------9. SCHOOL_I------------------------------------------------------------------

                                            if ReceiptLine.SCHOOL_I > LoansRec."Outstanding Interest"
                                                                                                                                   then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.SCHOOL_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                ReceiptLine.SCHOOL_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.SCHOOL_P + ReceiptLine.SCHOOL_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;
                                    END;


                                    //------------------------------------------10. SPECIAL_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('SPECIAL', ReceiptLine.SPECIAL_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                        (ReceiptLine.SPECIAL_P + ReceiptLine.SPECIAL_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);

                                    END ELSE BEGIN

                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'SPECIAL');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.SPECIAL_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.SPECIAL_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                ReceiptLine.SPECIAL_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                            //-----------------------------------------11. SPECIAL_I------------------------------------------------------------------
                                            if ReceiptLine.SPECIAL_I > LoansRec."Outstanding Interest"
                                                                                                                                   then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.SPECIAL_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                    ReceiptLine.SPECIAL_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.SPECIAL_P + ReceiptLine.SPECIAL_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;
                                    END;
                                    //------------------------------------------17.DHARURA_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('DHARURA', ReceiptLine.DHARURA_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine.DHARURA_P + ReceiptLine.DHARURA_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);

                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'DHARURA');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.DHARURA_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.DHARURA_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                   ReceiptLine.DHARURA_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);


                                            //----------------------------18.DHARURA_I------------------------------------------------------------------
                                            if ReceiptLine.DHARURA_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.DHARURA_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                    ReceiptLine.DHARURA_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.DHARURA_P + ReceiptLine.DHARURA_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;
                                    END;

                                    //------------------------------------------17.SuperDHARURA_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('SUPDHA', ReceiptLine.DHARURA_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine.SUPERDHARURA_P + ReceiptLine.SUPERDHARURA_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);

                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'SUPDHA');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.SUPERDHARURA_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.SUPERDHARURA_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                   ReceiptLine.SUPERDHARURA_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);


                                            //----------------------------18.SUPERDHARURA_I------------------------------------------------------------------
                                            if ReceiptLine.SUPERDHARURA_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.SUPERDHARURA_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                    ReceiptLine.SUPERDHARURA_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.SUPERDHARURA_P + ReceiptLine.SUPERDHARURA_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;
                                    END;
                                    //----------------------------19.SHORTCALL_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('SHORTCALL', ReceiptLine.SHORTCALL_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine.SHORTCALL_P + ReceiptLine.SHORTCALL_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);

                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'SHORTCALL');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.SHORTCALL_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.SHortcall_p - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                   ReceiptLine.SHORTCALL_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);


                                            //----------------------------20.SHORTCALL_I------------------------------------------------------------------
                                            if ReceiptLine.SHORTCALL_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.SHORTCALL_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                    ReceiptLine.SHORTCALL_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.SHORTCALL_P + ReceiptLine.SHORTCALL_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;
                                    END;


                                    //----------------------------21.DIGITAL_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('DIGITAL', ReceiptLine.DIGITAL_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine.DIGITAL_P + ReceiptLine.DIGITAL_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);


                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'DIGITAL');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.DIGITAL_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.DIGITAL_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                   ReceiptLine.DIGITAL_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);

                                            //----------------------------21.DIGITAL_I------------------------------------------------------------------
                                            if ReceiptLine.DIGITAL_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.DIGITAL_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                        ReceiptLine.DIGITAL_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.DIGITAL_P + ReceiptLine.DIGITAL_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;
                                    END;

                                    //----------------------------22. SUPERDIGITAL_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('SUPDIG', ReceiptLine.SUPERDIGITAL_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine.SUPERDIGITAL_P + ReceiptLine.SUPERDIGITAL_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);


                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'SUPDIG');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.SUPERDIGITAL_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.SUPERDIGITAL_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                   ReceiptLine.SUPERDIGITAL_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);

                                            //----------------------------22. SUPERDIGITAL_I------------------------------------------------------------------
                                            if ReceiptLine.SUPERDIGITAL_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.SUPERDIGITAL_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                        ReceiptLine.SUPERDIGITAL_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.SUPERDIGITAL_P + ReceiptLine.SUPERDIGITAL_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;
                                    END;
                                    //----------------------------23.RENT_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('RENT', ReceiptLine.RENT_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine.RENT_P + ReceiptLine.RENT_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);


                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'RENT');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.RENT_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.RENT_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                   ReceiptLine.RENT_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);



                                            //----------------------------23.RENTL_I------------------------------------------------------------------
                                            if ReceiptLine.RENT_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.RENT_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                           ReceiptLine.RENT_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.RENT_P + ReceiptLine.RENT_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;

                                    END;
                                    //----------------------------24.SUPERSTAFFSAL_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('SUPSTFSAL', ReceiptLine.SUPERSTAFFSALARYA_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine.SUPERSTAFFSALARYA_P + ReceiptLine.SUPERSTAFFSALARYA_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);


                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'SUPSTFSAL');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.SUPERSTAFFSALARYA_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.SUPERSTAFFSALARYA_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                  ReceiptLine.SUPERSTAFFSALARYA_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);



                                            //----------------------------24.SUPERSTAFFSAL_I------------------------------------------------------------------
                                            if ReceiptLine.SUPERSTAFFSALARYA_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.SUPERSTAFFSALARYA_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                    ReceiptLine.SUPERSTAFFSALARYA_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.SUPERSTAFFSALARYA_P + ReceiptLine.SUPERSTAFFSALARYA_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;

                                    END;
                                    //----------------------------25.SuperJijenge_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('SUPJIJ', ReceiptLine.SUPERJIJENGE_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine.SUPERJIJENGE_P + ReceiptLine.SUPERJIJENGE_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);


                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'SUPJIJ');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.SUPERJIJENGE_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.SUPERJIJENGE_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                   ReceiptLine.SUPERJIJENGE_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);



                                            //----------------------------25.SuperJijenge_I------------------------------------------------------------------
                                            if ReceiptLine.SUPERJIJENGE_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.SUPERJIJENGE_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                    ReceiptLine.SUPERJIJENGE_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.SUPERJIJENGE_P + ReceiptLine.SUPERJIJENGE_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;

                                    END;
                                    //----------------------------25.SuperFani_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('SUPERFAN', ReceiptLine.SUPERFANI_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine.SUPERFANI_P + ReceiptLine.SUPERFANI_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);


                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'SUPERFAN');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.SUPERFANI_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.SUPERFANI_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                   ReceiptLine.SUPERFANI_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);



                                            //----------------------------25.1.SuperFani_I------------------------------------------------------------------
                                            if ReceiptLine.SUPERFANI_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.SUPERFANI_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                    ReceiptLine.SUPERFANI_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.SUPERFANI_P + ReceiptLine.SUPERFANI_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;

                                    END;
                                    //----------------------------26.STFSALADV_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('STFSALADV', ReceiptLine.STAFFSALARY_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine.STAFFSALARY_P + ReceiptLine.STAFFSALARY_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);


                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'STFSALADV');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.STAFFSALARY_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.STAFFSALARY_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                   ReceiptLine.STAFFSALARY_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);



                                            //----------------------------25.STAFFSALARY_I------------------------------------------------------------------
                                            if ReceiptLine.STAFFSALARY_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.STAFFSALARY_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                    ReceiptLine.STAFFSALARY_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.STAFFSALARY_P + ReceiptLine.STAFFSALARY_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;

                                    END;
                                    //----------------------------27.SUPSOCC_p------------------------------------------------------------------
                                    IF FnCheckLoanErrors('SUPSOCC', ReceiptLine.SUPERSPECIALO_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine.SUPERSPECIALO_P + ReceiptLine.SUPERSPECIALO_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);


                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'SUPSOCC');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.SUPERSPECIALO_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.SUPERSPECIALO_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                   ReceiptLine.SUPERSPECIALO_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);



                                            //----------------------------25.SuperspecialO_I------------------------------------------------------------------
                                            if ReceiptLine.SUPERSPECIALO_I > LoansRec."Outstanding Interest"
                                                                                                                                     then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.SUPERSPECIALO_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                    ReceiptLine.SUPERSPECIALO_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.SUPERSPECIALO_P + ReceiptLine.SUPERSPECIALO_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;

                                    END;
                                    //----------------------------27.JISORT_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('JISORT', ReceiptLine.JISORT_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine.JISORT_P + ReceiptLine.JISORT_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);


                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'JISORT');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.JISORT_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.JISORT_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                   ReceiptLine.JISORT_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);



                                            //----------------------------25.Jisort_I------------------------------------------------------------------
                                            if ReceiptLine.JISORT_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.JISORT_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                    ReceiptLine.JISORT_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.JISORT_P + ReceiptLine.JISORT_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;

                                    END;


                                    //----------------------------27.DHARURA_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('DHARURA', ReceiptLine.DHARURA_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine.DHARURA_P + ReceiptLine.DHARURA_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);


                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'DHARURA');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.DHARURA_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.DHARURA_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                   ReceiptLine.DHARURA_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);



                                            //----------------------------27.DHARURA_I------------------------------------------------------------------

                                            if ReceiptLine.DHARURA_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.DHARURA_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                    ReceiptLine.DHARURA_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.DHARURA_P + ReceiptLine.DHARURA_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;

                                    END;
                                    //----------------------------28.DARAJA_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('DARAJA', ReceiptLine.DARAJA_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine.DARAJA_P + ReceiptLine.DARAJA_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);


                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'DARAJA');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.DARAJA_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.DARAJA_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                   ReceiptLine.DARAJA_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);



                                            //----------------------------28.DARAJA_I------------------------------------------------------------------
                                            if ReceiptLine.DARAJA_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.DARAJA_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                    ReceiptLine.DARAJA_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.DARAJA_P + ReceiptLine.DARAJA_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;

                                    END;

                                    //----------------------------29.FURAHIA_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('FURAHIA', ReceiptLine.HOLIDAY_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine.HOLIDAY_P + ReceiptLine.HOLIDAY_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);


                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'FURAHIA');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.HOLIDAY_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.HOLIDAY_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                   ReceiptLine.HOLIDAY_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);



                                            //----------------------------29.FURAHIA_I------------------------------------------------------------------
                                            if ReceiptLine.HOLIDAY_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.HOLIDAY_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                    ReceiptLine.HOLIDAY_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.HOLIDAY_P + ReceiptLine.HOLIDAY_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;

                                    END;

                                    //----------------------------30.IPF_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('IPF', ReceiptLine."IPF LOAN_P", ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine."IPF LOAN_P" + ReceiptLine."IPF LOAN_I") * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);


                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'IPF');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine."IPF LOAN_P" > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine."IPF LOAN_P" - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                   ReceiptLine."IPF LOAN_P" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);



                                            //----------------------------30.IPF_I------------------------------------------------------------------
                                            if ReceiptLine."IPF LOAN_I" > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine."IPF LOAN_I" - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                    ReceiptLine."IPF LOAN_I" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine."IPF LOAN_P" + ReceiptLine."IPF LOAN_I";
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;

                                    END;

                                    //----------------------------31.KARIBU_P------------------------------------------------------------------
                                    IF FnCheckLoanErrors('KARIBU', ReceiptLine.KARIBU_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine.KARIBU_P + ReceiptLine.KARIBU_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);


                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'KARIBU');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.KARIBU_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.KARIBU_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                   ReceiptLine.KARIBU_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);



                                            //----------------------------30.Karibu_I------------------------------------------------------------------
                                            if ReceiptLine.KARIBU_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.KARIBU_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                    ReceiptLine.KARIBU_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.KARIBU_P + ReceiptLine.KARIBU_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();

                                        end;

                                    END;
                                    //----------------------------32.REFINANCE------------------------------------------------------------------
                                    IF FnCheckLoanErrors('REFINANCE', ReceiptLine.REFINANCE_P, ReceiptLine."Member No") THEN BEGIN
                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                         (ReceiptLine.KARIBU_P + ReceiptLine.KARIBU_I) * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);


                                    END ELSE BEGIN
                                        LoansRec.Reset();
                                        LoansRec.SetRange("Loan Product Type", 'REFINANCE');
                                        LoansRec.SetRange("Member No.", ReceiptLine."Member No");
                                        LoansRec.Setfilter("Total Outstanding Balance", '>0');
                                        if LoansRec.FindFirst() then begin
                                            LoansRec.CalcFields("Outstanding Principal", "Outstanding Interest");

                                            Desc := StrSubstNo(LoansRec."Loan Product Type" + ':' + LoansRec."Member No.");

                                            if ReceiptLine.REFINANCE_P > LoansRec."Outstanding Principal"
                                            then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                 LoansRec."Outstanding Principal" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);
                                                ReceiptLine."Excess Amount" += ReceiptLine.REFINANCE_P - LoansRec."Outstanding Principal"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                   ReceiptLine.REFINANCE_P * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);



                                            //----------------------------30.Karibu_I------------------------------------------------------------------
                                            if ReceiptLine.REFINANCE_I > LoansRec."Outstanding Interest"
                                                                                                                                    then begin
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                       LoansRec."Outstanding Interest" * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                                ReceiptLine."Excess Amount" += ReceiptLine.REFINANCE_I - LoansRec."Outstanding Interest"
                                            end
                                            else
                                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoansRec."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                                    ReceiptLine.REFINANCE_I * -1, ReceiptLine."Member No", LoansRec."Loan No.", TransType::"Interest Paid", 'BOSA', '', false);

                                            ReceiptLine."Total Transferred" += ReceiptLine.REFINANCE_P + ReceiptLine.REFINANCE_I;
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();

                                        end;

                                    END;


                                    //--------------------------------------------12.INSURANCE-------------------------------------------------------------------

                                    // LineNo := LineNo + 10000;
                                    // SFactory.FnCreateGnlJournalLine(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, LineNo, GenJournalLine."Transaction Type"::"Insurance Contribution",
                                    // GenJournalLine."Account Type"::Member, ReceiptLine."Member No", "Posting date", ReceiptLine.INSURANCE * -1, 'BOSA', "Document No",
                                    // FORMAT(GenJournalLine."Transaction Type"::"Insurance Contribution"), '');
                                    //........................................Registration Fee............................................
                                    //Get Reg Account
                                    SavAcc.Reset;
                                    SavAcc.SetRange("Product Category", SavAcc."Product Category"::"Registration Fee");
                                    SavAcc.SetRange("Member No.", ReceiptLine."Member No");
                                    If SavAcc.FindFirst() then begin

                                        AccNo := SavAcc."No.";
                                        Desc := StrSubstNo(Format(SavAcc."Product Category") + ':' + SavAcc."Member No.");


                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                            ReceiptLine.REGISTER * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);

                                        ReceiptLine."Total Transferred" += ReceiptLine.REGISTER;
                                        ReceiptLine."Transferred to Journal" := true;
                                        ReceiptLine.Modify();
                                    end;

                                    //Junior Savings
                                    // SavAcc.Reset;
                                    // SavAcc.SetRange("Product Category", SavAcc."Product Category"::"Junior Savings");
                                    // SavAcc.SetRange("Member No.", ReceiptLine."Member No");
                                    // If SavAcc.FindFirst() then begin

                                    //     AccNo := SavAcc."No.";
                                    //     Desc := StrSubstNo(Format(SavAcc."Product Category") + ':' + SavAcc."Member No.");


                                    //     SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                    //         ReceiptLine."Junior Savings" * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);

                                    //     ReceiptLine."Total Transferred" += ReceiptLine."Junior Savings";
                                    //     ReceiptLine."Transferred to Journal" := true;
                                    //     ReceiptLine.Modify();
                                    // end;
                                    if ReceiptLine."Junior Savings" > 0 then begin
                                        SavAcc.Reset;
                                        SavAcc.SetRange("Product Category", SavAcc."Product Category"::"Junior Savings");
                                        SavAcc.SetRange("Member No.", ReceiptLine."Member No");
                                        JuniorCount := SavAcc.Count;
                                        if JuniorCount > 0 then begin
                                            JuniorRemaining := ReceiptLine."Junior Savings";
                                            JuniorIdx := 0;
                                            SavAcc.FindSet();
                                            repeat
                                                JuniorIdx += 1;
                                                if JuniorIdx = JuniorCount then
                                                    JuniorAmt := JuniorRemaining                      
                                                else begin
                                                    JuniorAmt := SavAcc."Monthly Contribution";        
                                                    if JuniorAmt > JuniorRemaining then
                                                        JuniorAmt := JuniorRemaining;
                                                end;

                                                if JuniorAmt > 0 then begin
                                                    AccNo := SavAcc."No.";
                                                    Desc := StrSubstNo(Format(SavAcc."Product Category") + ':' + SavAcc."Member No.");
                                                    SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                                        JuniorAmt * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);
                                                    JuniorRemaining -= JuniorAmt;
                                                end;
                                            until SavAcc.Next() = 0;

                                            ReceiptLine."Total Transferred" += ReceiptLine."Junior Savings";
                                            ReceiptLine."Transferred to Journal" := true;
                                            ReceiptLine.Modify();
                                        end;
                                    end;

                                    //Inua
                                    SavAcc.Reset;
                                    SavAcc.SetRange("Product Category", SavAcc."Product Category"::Business);
                                    SavAcc.SetRange("Member No.", ReceiptLine."Member No");
                                    If SavAcc.FindFirst() then begin

                                        AccNo := SavAcc."No.";
                                        Desc := StrSubstNo(Format(SavAcc."Product Category") + ':' + SavAcc."Member No.");


                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                            ReceiptLine."Inua Savings" * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);

                                        ReceiptLine."Total Transferred" += ReceiptLine."Inua Savings";
                                        ReceiptLine."Transferred to Journal" := true;
                                        ReceiptLine.Modify();
                                    end;

                                    //NHIF
                                    SavAcc.Reset;
                                    SavAcc.SetRange("Product Category", SavAcc."Product Category"::Health);
                                    SavAcc.SetRange("Member No.", ReceiptLine."Member No");
                                    If SavAcc.FindFirst() then begin

                                        AccNo := SavAcc."No.";
                                        Desc := StrSubstNo(Format(SavAcc."Product Category") + ':' + SavAcc."Member No.");


                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                            ReceiptLine.NHIF * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);

                                        ReceiptLine."Total Transferred" += ReceiptLine.NHIF;
                                        ReceiptLine."Transferred to Journal" := true;
                                        ReceiptLine.Modify();
                                    end;

                                    //..............................................Recoveries....................................................
                                    /* LineNo:=LineNo+10000;
                                    SFactory.FnCreateGnlJournalLine(BATCH_TEMPLATE,BATCH_NAME,DOCUMENT_NO,LineNo,GenJournalLine."Transaction Type"::Recoveries,
                                    GenJournalLine."Account Type"::Member,ReceiptLine."Member No","Posting date",ReceiptLine.RECOVERIES -1,'BOSA',"Document No",
                                    FORMAT(GenJournalLine."Transaction Type"::Recoveries),'');*/

                                    //--------------------------------------13.Loan Processing Fee-------------------------------------------------------------------

                                    // LineNo := LineNo + 10000;
                                    // SFactory.FnCreateGnlJournalLine(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, LineNo, GenJournalLine."Transaction Type"::"Loan Processing Fee",
                                    // GenJournalLine."Account Type"::Member, ReceiptLine."Member No", "Posting date", ReceiptLine.LPF * -1, 'BOSA', "Document No",
                                    // FORMAT(GenJournalLine."Transaction Type"::"Loan Processing Fee"), '');


                                    //-------------------------------------------15.TopupFee------------------------------------------------------------------
                                    // LineNo := LineNo + 10000;
                                    // SFactory.FnCreateGnlJournalLine(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, LineNo, GenJournalLine."Transaction Type"::"Topup Fee",
                                    // GenJournalLine."Account Type"::Member, ReceiptLine."Member No", "Posting date", ReceiptLine.TOPUP * -1, 'BOSA', "Document No",
                                    // FORMAT(GenJournalLine."Transaction Type"::"Topup Fee"), '');

                                    // RunBal := 0;
                                    // RunBal := ReceiptLine.TOPUP;
                                    // RunBal := FnRunPrinciple(ReceiptLine, RunBal);
                                    // LineNo := LineNo + 10000;
                                    // FnRunPrincipleExcessThirdParty(ReceiptLine, RunBal);

                                    //---------------------------------------16.BENEVOLENT------------------------------------------------------------------

                                    SavAcc.Reset;
                                    SavAcc.SetRange("Product Category", SavAcc."Product Category"::"Benevolent Fund");
                                    SavAcc.SetRange("Member No.", ReceiptLine."Member No");
                                    If SavAcc.FindFirst() then begin

                                        AccNo := SavAcc."No.";
                                        Desc := StrSubstNo(Format(SavAcc."Product Category") + ':' + SavAcc."Member No.");


                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                            ReceiptLine.BENEVOLENT * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);

                                        ReceiptLine."Total Transferred" += ReceiptLine.BENEVOLENT;
                                        ReceiptLine."Transferred to Journal" := true;
                                        ReceiptLine.Modify();
                                    end;




                                    //-----------------------------25.SHARES--------------------------------------------------------------------
                                    SavAcc.Reset;
                                    SavAcc.SetRange("Product Category", SavAcc."Product Category"::"Share Capital");
                                    SavAcc.SetRange("Member No.", ReceiptLine."Member No");
                                    If SavAcc.FindFirst() then begin

                                        AccNo := SavAcc."No.";
                                        Desc := StrSubstNo(Format(SavAcc."Product Category") + ':' + SavAcc."Member No.");

                                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                            ReceiptLine.SHARES * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);

                                        ReceiptLine."Total Transferred" += ReceiptLine.SHARES;
                                        ReceiptLine."Transferred to Journal" := true;
                                        ReceiptLine.Modify();
                                    end;
                                END;


                                //excess Amount
                                //get Deposit contr acc
                                SavAcc.Reset;
                                SavAcc.SetRange("Product Category", SavAcc."Product Category"::"Deposit Contribution");
                                SavAcc.SetRange("Member No.", ReceiptLine."Member No");
                                If SavAcc.FindFirst() then begin

                                    AccNo := SavAcc."No.";
                                    Desc := StrSubstNo('Excess Checkoff Amount' + ':' + SavAcc."Member No.");

                                    SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Savings, AccNo, Desc, BalAcctType::"G/L Account", '',
                                    ReceiptLine."Excess Amount" * -1, ReceiptLine."Member No", '', TransType::" ", 'BOSA', '', false);

                                    ReceiptLine."Transferred to Journal" := true;
                                    ReceiptLine."Total Transferred" += ReceiptLine.Deposits;

                                    ReceiptLine.Modify();
                                end;


                            UNTIL ReceiptLine.NEXT = 0;
                        END;
                        //Balancing Journal Entry
                        Desc := Rec.Remarks;
                        SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Customer, Rec."Account No", Desc, BalAcctType::"G/L Account", '',
                        Rec.Amount, '', '', TransType::" ", 'BOSA', '', False);


                        Window.CLOSE;
                        MESSAGE('Checkoff successfully Generated Journals ready for posting');

                        //check if all amounts are transferred

                        // ReceiptLine.Reset();
                        // ReceiptLine.SetRange("Checkoff No", "No.");
                        // if ReceiptLine.FindFirst() then begin
                        //     repeat
                        //         if (ReceiptLine.TOTAL_DISTRIBUTED - ReceiptLine."Total Transferred") <> 0 then
                        //             Message('Amount %1 for Member No %2 has not been transferred to journal', (ReceiptLine.TOTAL_DISTRIBUTED - ReceiptLine."Total Transferred"), ReceiptLine."Member No");
                        //     until ReceiptLine.Next() = 0;
                        // end;
                    END;

                end;
            }
            action("Process Checkoff Unallocated")
            {
                Enabled = false;
                Visible = false;

                trigger OnAction()
                begin
                    // MembLedg.RESET;
                    // MembLedg.SETRANGE(MembLedg."Document No.", Remarks);
                    // IF MembLedg.FIND('-') = FALSE THEN BEGIN
                    //     ERROR('You Can Only do this process on Already Posted Checkoffs')
                    // END;
                    // ReceiptLine.RESET;
                    //ReceiptLine.SETRANGE(ReceiptLine."Receipt Header No",No);
                    //IF ReceiptLine.FIND('-') THEN
                    //REPORT.RUN(51516543,TRUE,FALSE,ReceiptLine);
                end;
            }
            action("Process Annual Charge")
            {
                Image = AuthorizeCreditCard;
                Promoted = true;
                PromotedCategory = Process;
                Visible = false;

                trigger OnAction()
                begin
                    Rec.TESTFIELD("Document No");
                    Rec.TESTFIELD(Amount);
                    ReceiptLine.RESET;
                    //ReceiptLine.SETRANGE(ReceiptLine."Receipt Header No",No);
                    //IF ReceiptLine.FIND('-') THEN
                    //REPORT.RUN(50100,TRUE,FALSE,ReceiptLine);
                end;
            }
            action("Mark as Posted")
            {
                Image = PostBatch;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;

                trigger OnAction()
                begin
                    IF CONFIRM('Are you sure you want to mark this Checkoff as Posted ?', FALSE) = TRUE THEN BEGIN
                        // MembLedg.RESET;
                        // MembLedg.SETRANGE(MembLedg."Document No.", "Document No");
                        // IF MembLedg.FIND('-') = FALSE THEN
                        //     ERROR('Sorry,You can only do this process on already posted Checkoffs');
                        Rec.Posted := TRUE;
                        Rec."Posted By" := USERID;
                        Rec."Posting date" := TODAY;
                        Rec.MODIFY;
                    END;
                end;
            }
            action(Journals)
            {
                Caption = 'General Journal';
                Image = Journals;
                Promoted = true;
                PromotedCategory = Category5;
                PromotedOnly = true;
                RunObject = Page 39;
            }

            action("Update Property Codes")
            {
                Caption = 'Update Property Codes';
                Image = UpdateDescription;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                visible = false;

                trigger OnAction()
                var
                    MPropertycodes: Record "Member Property Codes";
                    MCodes: Record "Member Class Codes";
                    LRec: Record Loans;
                    LProperty: Record "Loan Repayment Property";

                begin
                    IF CONFIRM('Are you sure you want to Transfer this Checkoff to Journals ?') = TRUE THEN BEGIN
                        Rec.TESTFIELD("Document No");
                        Rec.TESTFIELD(Amount);

                        Datefilter := '..' + FORMAT(Rec."Posting date");


                        LineNo := 0;
                        ReceiptLine.RESET;
                        ReceiptLine.SETRANGE("Checkoff No", Rec."No.");

                        IF ReceiptLine.FIND('-') THEN BEGIN
                            Window.OPEN('@1@');
                            TotalCount := ReceiptLine.COUNT;
                            REPEAT
                                FnUpdateProgressBar();

                                IF ReceiptLine."Member No" <> '' THEN BEGIN

                                    //----------------------------1. DEPOSITS----------------------------------------------------------------
                                    //get Deposit contr acc


                                    //property code updates incase of class C
                                    MPropertycodes.Reset();
                                    MPropertycodes.SetRange("Member No.", ReceiptLine."Member No");
                                    MPropertycodes.SetRange("Property Code", ReceiptLine."Property Codes");
                                    if MPropertycodes.FindFirst() then begin
                                        MPropertycodes."Deposit Contribution" := ReceiptLine.Deposits;
                                        MPropertycodes.Modify();
                                    end else begin
                                        MPropertycodes.Init();
                                        MPropertycodes."Deposit Contribution" := ReceiptLine.Deposits;
                                        MPropertycodes."Member No." := ReceiptLine."Member No";
                                        MPropertycodes."Property Code" := ReceiptLine."Property Codes";
                                        MPropertycodes.Insert();

                                    end;





                                    // LoanPropertyCode('JIJENGE', ReceiptLine."Member No", ReceiptLine."Property Codes", ReceiptLine.JIJENGE_P, ReceiptLine.JIJENGE_I);
                                    UpdateMemberClass('JIJENGE', ReceiptLine."Member No");

                                    // LoanPropertyCode('TIMIZA', ReceiptLine."Member No", ReceiptLine."Property Codes", ReceiptLine.TIMIZA_P, ReceiptLine.TIMIZA_I);
                                    UpdateMemberClass('TIMIZA', ReceiptLine."Member No");


                                    // LoanPropertyCode('SUPERT', ReceiptLine."Member No", ReceiptLine."Property Codes", ReceiptLine.SUPERT_P, ReceiptLine.SUPERT_I);
                                    UpdateMemberClass('SUPERT', ReceiptLine."Member No");

                                    // LoanPropertyCode('SCHOOL', ReceiptLine."Member No", ReceiptLine."Property Codes", ReceiptLine.SCHOOL_P, ReceiptLine.SCHOOL_I);
                                    UpdateMemberClass('SCHOOL', ReceiptLine."Member No");

                                    // LoanPropertyCode('SUPDHA', ReceiptLine."Member No", ReceiptLine."Property Codes", ReceiptLine.SUPERDHARURA_P, ReceiptLine.SUPERDHARURA_I);
                                    UpdateMemberClass('SUPDHA', ReceiptLine."Member No");

                                    // LoanPropertyCode('SUPDIG', ReceiptLine."Member No", ReceiptLine."Property Codes", ReceiptLine.SUPERDIGITAL_P, ReceiptLine.SUPERDIGITAL_I);
                                    UpdateMemberClass('SUPDIG', ReceiptLine."Member No");

                                    // LoanPropertyCode('SUPSTFSAL', ReceiptLine."Member No", ReceiptLine."Property Codes", ReceiptLine.SUPERSTAFFSALARYA_P, ReceiptLine.SUPERSTAFFSALARYA_I);
                                    UpdateMemberClass('SUPSTFSAL', ReceiptLine."Member No");

                                    // LoanPropertyCode('SUPJIJ', ReceiptLine."Member No", ReceiptLine."Property Codes", ReceiptLine.SUPERJIJENGE_P, ReceiptLine.SUPERJIJENGE_I);
                                    UpdateMemberClass('SUPJIJ', ReceiptLine."Member No");
                                    UpdateMemberClass('SUPERFAN', ReceiptLine."Member No");

                                    // LoanPropertyCode('STFSALADV', ReceiptLine."Member No", ReceiptLine."Property Codes", ReceiptLine.STAFFSALARY_P, ReceiptLine.STAFFSALARY_I);
                                    UpdateMemberClass('STFSALADV', ReceiptLine."Member No");

                                    // LoanPropertyCode('SUPSOCC', ReceiptLine."Member No", ReceiptLine."Property Codes", ReceiptLine.SUPERSPECIALO_P, ReceiptLine.SUPERSPECIALO_I);
                                    UpdateMemberClass('SUPSOCC', ReceiptLine."Member No");


                                    //----------------------------27.JISORT_P------------------------------------------------------------------

                                    // LoanPropertyCode('JISORT', ReceiptLine."Member No", ReceiptLine."Property Codes", ReceiptLine.JISORT_P, ReceiptLine.JISORT_I);
                                    UpdateMemberClass('JISORT', ReceiptLine."Member No");



                                    //property code updates incase of class C

                                    MPropertycodes.Reset();
                                    MPropertycodes.SetRange("Member No.", ReceiptLine."Member No");
                                    MPropertycodes.SetRange("Property Code", ReceiptLine."Property Codes");
                                    if MPropertycodes.FindFirst() then begin
                                        MPropertycodes."Registration Fee" := ReceiptLine.REGISTER;
                                        MPropertycodes.Modify();
                                    end else begin
                                        MPropertycodes.Init();
                                        MPropertycodes."Registration Fee" := ReceiptLine.REGISTER;
                                        MPropertycodes."Member No." := ReceiptLine."Member No";
                                        MPropertycodes."Property Code" := ReceiptLine."Property Codes";
                                        MPropertycodes.Insert();

                                    end;




                                    //property code updates incase of class C

                                    MPropertycodes.Reset();
                                    MPropertycodes.SetRange("Member No.", ReceiptLine."Member No");
                                    MPropertycodes.SetRange("Property Code", ReceiptLine."Property Codes");
                                    if MPropertycodes.FindFirst() then begin
                                        MPropertycodes.NHIF := ReceiptLine.NHIF;
                                        MPropertycodes.Modify();
                                    end else begin
                                        MPropertycodes.Init();
                                        MPropertycodes.NHIF := ReceiptLine.NHIF;
                                        MPropertycodes."Member No." := ReceiptLine."Member No";
                                        MPropertycodes."Property Code" := ReceiptLine."Property Codes";
                                        MPropertycodes.Insert();

                                    end;






                                    //---------------------------------------16.BENEVOLENT------------------------------------------------------------------





                                    //property code updates incase of class C

                                    MPropertycodes.Reset();
                                    MPropertycodes.SetRange("Member No.", ReceiptLine."Member No");
                                    MPropertycodes.SetRange("Property Code", ReceiptLine."Property Codes");
                                    if MPropertycodes.FindFirst() then begin
                                        MPropertycodes.Benevolent := ReceiptLine.BENEVOLENT;
                                        MPropertycodes.Modify();
                                    end else begin
                                        MPropertycodes.Init();
                                        MPropertycodes.Benevolent := ReceiptLine.BENEVOLENT;
                                        MPropertycodes."Member No." := ReceiptLine."Member No";
                                        MPropertycodes."Property Code" := ReceiptLine."Property Codes";
                                        MPropertycodes.Insert();

                                    end;

                                    //-----------------------------25.SHARES--------------------------------------------------------------------



                                    //property code updates incase of class C

                                    MPropertycodes.Reset();
                                    MPropertycodes.SetRange("Member No.", ReceiptLine."Member No");
                                    MPropertycodes.SetRange("Property Code", ReceiptLine."Property Codes");
                                    if MPropertycodes.FindFirst() then begin
                                        MPropertycodes."Share Capital" := ReceiptLine.SHARES;
                                        MPropertycodes.Modify();
                                    end else begin
                                        MPropertycodes.Init();
                                        MPropertycodes."Share Capital" := ReceiptLine.SHARES;
                                        MPropertycodes."Member No." := ReceiptLine."Member No";
                                        MPropertycodes."Property Code" := ReceiptLine."Property Codes";
                                        MPropertycodes.Insert();

                                    end;

                                END;
                            UNTIL ReceiptLine.NEXT = 0;
                        end;
                    END;
                    //Balancing Journal Entry



                    Window.CLOSE;
                    MESSAGE('Checkoff successfully Generated Journals ready for posting');
                END;


            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        // ActionEnabled := TRUE;
        // MembLedg.RESET;
        // MembLedg.SETRANGE(MembLedg."Document No.", Remarks);
        // MembLedg.SETRANGE(MembLedg."External Document No.", "Cheque No.");
        // IF MembLedg.FIND('-') THEN BEGIN
        //     ActionEnabled := FALSE;
        // END;
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Rec."Posting date" := TODAY;
        Rec."Date Entered" := TODAY;
    end;

    var

        PDate: Date;
        DocNo: Code[20];
        RunBal: Decimal;
        ReceiptsProcessingLines: Record "Checkoff Lines-Distributed";
        LineNo: Integer;
        JuniorCount: Integer;
        JuniorIdx: Integer;
        JuniorShare: Decimal;
        JuniorRemaining: Decimal;
        JuniorAmt: Decimal;

        Jtemplate: Code[30];
        JBatch: Code[30];
        "Cheque No.": Code[20];
        DActivityBOSA: Code[20];
        DBranchBOSA: Code[20];
        ReptProcHeader: Record "Checkoff Header-Distributed";
        Cust: Record "Members";

        Loantable: Record "Loans";
        LRepayment: Decimal;
        RcptBufLines: Record "Checkoff Lines-Distributed";
        LoanType: Record "Product Setup";
        LoanApp: Record "Loans";
        Interest: Decimal;
        LineN: Integer;
        TotalRepay: Decimal;
        MultipleLoan: Integer;
        LType: Text;
        MonthlyAmount: Decimal;
        ShRec: Decimal;
        SHARESCAP: Decimal;
        DIFF: Decimal;
        DIFFPAID: Decimal;

        Memb: Record Members;
        INSURANCE: Decimal;

        Datefilter: Text[50];
        ReceiptLine: Record "Checkoff Lines-Distributed";
        SavAcc: Record "Savings Accounts";
        AccNo: Code[20];
        Desc: Text[50];

        SFactory: Codeunit "Sacco Activities";
        BATCH_NAME: Code[50];
        BATCH_TEMPLATE: Code[50];
        DOCUMENT_NO: Code[40];
        GenJournalLine: Record "Gen. Journal Line";
        ActionEnabled: Boolean;
        XMLCheckOff: XMLport "Import Checkoff Distributed2";
        Window: Dialog;
        TotalCount: Integer;
        Counter: Integer;
        Percentage: Integer;
        ValidationErrorCount: Integer;
        LoansRec: Record Loans;

        AcctType: Enum "Gen. Journal Account Type";
        BalAcctType: Enum "Gen. Journal Account Type";
        TransType: Enum "Transaction Type Enum";

    local procedure ValidateCheckoffRows(): Integer
    var
        CheckoffLine: Record "Checkoff Lines-Distributed";
        MemberRecord: Record Members;
        InsuranceLoan: Record Loans;
        OutstandingInsurance: Decimal;
        DifferenceAmount: Decimal;
        ErrorCount: Integer;
    begin
        CheckoffLine.SetRange("Checkoff No", Rec."No.");
        if CheckoffLine.FindSet(true) then
            repeat
                CheckoffLine."Member No" := '';
                CheckoffLine."Member Name" := '';
                CheckoffLine."Validation Error" := '';
                CheckoffLine.TOTAL_DISTRIBUTED := CalculateTotalDistributed(CheckoffLine);

                if CheckoffLine.Amount = 0 then begin
                    if CheckoffLine.TOTAL_DISTRIBUTED <> 0 then
                        CheckoffLine."Validation Error" :=
                            'Expected Amount is missing. Add it as the final CSV column.';
                end else
                    if Round(CheckoffLine.Amount, 0.01, '=') <>
                       Round(CheckoffLine.TOTAL_DISTRIBUTED, 0.01, '=') then begin
                        DifferenceAmount := CheckoffLine.TOTAL_DISTRIBUTED - CheckoffLine.Amount;
                        if DifferenceAmount > 0 then
                            CheckoffLine."Validation Error" :=
                                StrSubstNo('Distributed amount is %1 above the expected payroll amount.', DifferenceAmount)
                        else
                            CheckoffLine."Validation Error" :=
                                StrSubstNo('Distributed amount is %1 below the expected payroll amount.', Abs(DifferenceAmount));
                    end;

                MemberRecord.Reset();
                MemberRecord.SetRange("Payroll/Staff No.", CheckoffLine."Payroll No");
                if (CheckoffLine."Payroll No" = '') or not MemberRecord.FindFirst() then
                    AppendValidationError(CheckoffLine."Validation Error", 'No member found for this payroll number.')
                else begin
                    CheckoffLine."Member No" := MemberRecord."No.";
                    CheckoffLine."Member Name" := MemberRecord.Name;

                    OutstandingInsurance := 0;
                    InsuranceLoan.Reset();
                    InsuranceLoan.SetRange("Member No.", CheckoffLine."Member No");
                    InsuranceLoan.SetFilter("Outstanding Insurance", '>0');
                    InsuranceLoan.SetAutoCalcFields("Outstanding Insurance");
                    if InsuranceLoan.FindSet() then
                        repeat
                            InsuranceLoan.CalcFields("Outstanding Insurance");
                            OutstandingInsurance += InsuranceLoan."Outstanding Insurance";
                        until InsuranceLoan.Next() = 0;

                    if CheckoffLine.INSURANCE > OutstandingInsurance then
                        AppendValidationError(
                            CheckoffLine."Validation Error",
                            StrSubstNo(
                                'Insurance exceeds outstanding loan insurance by %1.',
                                CheckoffLine.INSURANCE - OutstandingInsurance));
                end;

                if CheckoffLine."Validation Error" <> '' then
                    ErrorCount += 1;
                CheckoffLine.Modify(false);
            until CheckoffLine.Next() = 0;

        exit(ErrorCount);
    end;

    local procedure CalculateTotalDistributed(CheckoffLine: Record "Checkoff Lines-Distributed"): Decimal
    begin
        exit(
            CheckoffLine.Deposits +
            CheckoffLine.JIJENGE_P +
            CheckoffLine.JIJENGE_I +
            CheckoffLine.TIMIZA_P +
            CheckoffLine.TIMIZA_I +
            CheckoffLine.CHWA_P +
            CheckoffLine.CHWA_I +
            CheckoffLine.SCHOOL_P +
            CheckoffLine.SCHOOL_I +
            CheckoffLine.SPECIAL_P +
            CheckoffLine.SPECIAL_I +
            CheckoffLine.INSURANCE +
            CheckoffLine.LPF +
            CheckoffLine.TOPUP +
            CheckoffLine.BENEVOLENT +
            CheckoffLine.DHARURA_P +
            CheckoffLine.DHARURA_I +
            CheckoffLine.DIGITAL_P +
            CheckoffLine.DIGITAL_I +
            CheckoffLine.SHORTCALL_P +
            CheckoffLine.SHORTCALL_I +
            CheckoffLine.REGISTER +
            CheckoffLine.RECOVERIES +
            CheckoffLine.SHARES +
            CheckoffLine.SUPERSTAFFSALARYA_P +
            CheckoffLine.SUPERSTAFFSALARYA_I +
            CheckoffLine.SUPERT_P +
            CheckoffLine.SUPERT_I +
            CheckoffLine.SUPERJIJENGE_P +
            CheckoffLine.SUPERJIJENGE_I +
            CheckoffLine.JISORT_P +
            CheckoffLine.JISORT_I +
            CheckoffLine.SUPERDIGITAL_P +
            CheckoffLine.SUPERDIGITAL_I +
            CheckoffLine.SUPERSPECIALO_P +
            CheckoffLine.SUPERSPECIALO_I +
            CheckoffLine.STAFFSALARY_P +
            CheckoffLine.STAFFSALARY_I +
            CheckoffLine.RENT_P +
            CheckoffLine.RENT_I +
            CheckoffLine.SUPERFANI_P +
            CheckoffLine.SUPERFANI_I +
            CheckoffLine.SUPERDHARURA_P +
            CheckoffLine.SUPERDHARURA_I +
            CheckoffLine."Junior Savings" +
            CheckoffLine."Inua Savings" +
            CheckoffLine."IPF LOAN_P" +
            CheckoffLine."IPF LOAN_I" +
            CheckoffLine.HOLIDAY_P +
            CheckoffLine.HOLIDAY_I +
            CheckoffLine.DARAJA_P +
            CheckoffLine.DARAJA_I +
            CheckoffLine.KARIBU_P +
            CheckoffLine.KARIBU_I +
            CheckoffLine.REFINANCE_P +
            CheckoffLine.REFINANCE_I +
            CheckoffLine.NHIF);
    end;

    local procedure AppendValidationError(var CurrentError: Text[250]; NewError: Text)
    begin
        if CurrentError = '' then
            CurrentError := CopyStr(NewError, 1, MaxStrLen(CurrentError))
        else
            CurrentError := CopyStr(CurrentError + ' ' + NewError, 1, MaxStrLen(CurrentError));
    end;

    local procedure FnGetLoanNumber(MemberNo: Code[40]; "Loan Product Code": Code[100]): Code[100]
    var
        ObjLoans: Record Loans;
    begin
        ObjLoans.RESET;
        ObjLoans.SETRANGE("Member No.", MemberNo);
        ObjLoans.SETRANGE("Loan Product Type", "Loan Product Code");
        ObjLoans.SETFILTER("Outstanding Principal", '>0');
        IF ObjLoans.FINDFIRST THEN
            EXIT(ObjLoans."Loan No.");
    end;

    local procedure FnGetFosaAccountNo(BosaAccountNo: Code[40]; "Product Code": Code[100]): Code[100]
    var
        ObjVendor: Record "Savings Accounts";
    begin
        ObjVendor.RESET;
        ObjVendor.SETRANGE("No.", BosaAccountNo);
        ObjVendor.SETRANGE("Product Type", "Product Code");
        IF ObjVendor.FIND('-') THEN
            EXIT(ObjVendor."No.");
    end;

    local procedure FnCheckLoanErrors(LoanProduct: Code[100]; Amount: Decimal; MemberNo: Code[40]) IsInvalidLoan: Boolean
    var
        ObjLoans: Record "Loans";
    begin
        IF Amount > 0 THEN BEGIN
            IsInvalidLoan := TRUE;
            ObjLoans.RESET;
            ObjLoans.SETRANGE("Member No.", MemberNo);
            ObjLoans.SETRANGE("Loan Product Type", LoanProduct);
            ObjLoans.SETFILTER("Date filter", Datefilter);
            IF ObjLoans.FINDFIRST THEN BEGIN
                IsInvalidLoan := FALSE;
            END
        END;
        EXIT(IsInvalidLoan);
    end;

    local procedure FnRunPrinciple(ObjRcptBuffer: Record "Checkoff Lines-Distributed"; RunningBalance: Decimal): Decimal
    var
        AmountToDeduct: Decimal;

        varTotalRepay: Decimal;
        varMultipleLoan: Decimal;
        varLRepayment: Decimal;
        PRpayment: Decimal;
        ReceiptLine: Record "Checkoff Lines-Distributed";
    begin
        IF RunningBalance > 0 THEN BEGIN
            varTotalRepay := 0;
            varMultipleLoan := 0;
            LoanApp.RESET;
            LoanApp.SETCURRENTKEY(Source, "Disbursement Date", "Loan Product Type", "Member No.", "Staff No", "Employer Code");
            LoanApp.SETRANGE(LoanApp."Member No.", ObjRcptBuffer."Member No");
            LoanApp.SETFILTER(LoanApp."Date filter", Datefilter);
            LoanApp.SETFILTER(LoanApp."Loan Product Type", 'GUR');
            IF LoanApp.FIND('-') THEN BEGIN
                REPEAT
                    IF RunningBalance > 0 THEN BEGIN
                        LoanApp.CALCFIELDS(LoanApp."Outstanding Principal");
                        IF LoanApp."Outstanding Principal" > 0 THEN BEGIN
                            varLRepayment := 0;
                            PRpayment := 0;
                            varLRepayment := LoanApp."Loan Principle Repayment";
                            IF varLRepayment > 0 THEN BEGIN
                                IF varLRepayment > LoanApp."Outstanding Principal" THEN
                                    varLRepayment := LoanApp."Outstanding Principal";

                                IF RunningBalance > 0 THEN BEGIN
                                    IF RunningBalance > varLRepayment THEN BEGIN
                                        AmountToDeduct := varLRepayment;
                                    END
                                    ELSE
                                        AmountToDeduct := RunningBalance;
                                END;

                                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoanApp."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                AmountToDeduct * -1, LoanApp."Member No.", LoanApp."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);


                                RunningBalance := RunningBalance - AmountToDeduct;
                            END;
                        END;
                    END;

                UNTIL LoanApp.NEXT = 0;
            END;
            EXIT(RunningBalance);
        END;
    end;

    local procedure FnRunPrincipleExcessThirdParty(ObjRcptBuffer: Record "Checkoff Lines-Distributed"; RunningBalance: Decimal)
    var
        AmountToDeduct: Decimal;

        varTotalRepay: Decimal;
        varMultipleLoan: Decimal;
        varLRepayment: Decimal;
        PRpayment: Decimal;
        ReceiptLine: Record "Checkoff Lines-Distributed";
    begin
        IF RunningBalance > 0 THEN BEGIN
            varTotalRepay := 0;
            varMultipleLoan := 0;
            LoanApp.RESET;
            LoanApp.SETCURRENTKEY(Source, "Disbursement Date", "Loan Product Type", "Member No.", "Staff No", "Employer Code");
            LoanApp.SETRANGE(LoanApp."Member No.", ObjRcptBuffer."Member No");
            LoanApp.SETFILTER(LoanApp."Date filter", Datefilter);
            LoanApp.SETFILTER(LoanApp."Loan Product Type", 'GUR');
            IF LoanApp.FINDFIRST THEN BEGIN

                SFactory.JournalInsert(BATCH_TEMPLATE, BATCH_NAME, DOCUMENT_NO, Rec."Posting date", AcctType::Credit, LoanApp."Loan Account", Desc, BalAcctType::"G/L Account", '',
                                    RunningBalance * -1, LoanApp."Member No.", LoanApp."Loan No.", TransType::"Principal Repayment", 'BOSA', '', false);


            END;
        END;
    end;

    local procedure FnInitiateProgressBar()
    begin
    end;

    local procedure FnUpdateProgressBar()
    begin
        Percentage := (ROUND(Counter / TotalCount * 10000, 1));
        Counter := Counter + 1;
        Window.UPDATE(1, Percentage);
    end;

    local Procedure UpdatContributions(MemberNo: code[20]; PropertyCode: code[20]; Amount: Decimal)
    var
        MPropertycodes: Record "Member Property Codes";
    begin
        MPropertycodes.Reset();
        MPropertycodes.SetRange("Member No.", MemberNo);
        MPropertycodes.SetRange("Property Code", PropertyCode);
        if MPropertycodes.FindFirst() then begin
            MPropertycodes."Deposit Contribution" := Amount;
            MPropertycodes.Modify();
        end else begin
            MPropertycodes.Init();
            MPropertycodes."Deposit Contribution" := Amount;
            MPropertycodes."Member No." := MemberNo;
            MPropertycodes."Property Code" := PropertyCode;
            MPropertycodes.Insert();

        end;
    end;

    local procedure LoanPropertyCode(Type: Text[20]; MemberNo: code[20]; PropertyCode: code[20]; PrincipalAmt: Decimal; IntAmt: Decimal)
    var
        LoansRec: Record Loans;
        LProperty: record "Loan Repayment Property";

    begin
        LoansRec.Reset();
        LoansRec.SetRange("Loan Product Type", Type);
        LoansRec.SetRange("Member No.", MemberNo);
        LoansRec.Setfilter("Outstanding Principal", '>0');
        if LoansRec.FindFirst() then begin
            LoansRec."Repay Mode" := LoansRec."Repay Mode"::"Check Off";
            LoansRec."Property Code" := PropertyCode;
            LoansRec."Member Class" := 'C';
            LoansRec.Modify();

            LProperty.Reset();
            LProperty.SetRange("Loan No", LoansRec."Loan No.");
            LProperty.SetRange("Property Code", PropertyCode);
            LProperty.SetRange("Member No.", MemberNo);
            if not LProperty.Findset() then begin
                LProperty.Init();
                LProperty."Loan No" := LoansRec."Loan No.";
                LProperty.Amount := PrincipalAmt + IntAmt;
                LProperty."Property Code" := PropertyCode;
                LProperty."Distribution %" := (PrincipalAmt + IntAmt) / LoansRec.Repayment * 100;
                LProperty."Member No." := MemberNo;
                LProperty.Insert();
            end else begin

                LProperty.Amount := PrincipalAmt + IntAmt;
                LProperty."Distribution %" := (PrincipalAmt + IntAmt) / LoansRec.Repayment * 100;
                LProperty.Modify();

            end;
        end;

    END;

    local procedure UpdateMemberClass(Type: Text[20]; MemberNo: code[20])
    var
        LoansRec: Record Loans;
    begin
        LoansRec.Reset();
        LoansRec.SetRange("Loan Product Type", Type);
        LoansRec.SetRange("Member No.", MemberNo);
        LoansRec.Setfilter("Outstanding Principal", '>0');
        if LoansRec.FindFirst() then begin
            LoansRec."Repay Mode" := LoansRec."Repay Mode"::"Check Off";
            LoansRec."Member Class" := 'S';
            LoansRec.Modify();
        end;

    end;

}

