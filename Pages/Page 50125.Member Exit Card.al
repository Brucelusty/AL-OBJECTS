
Page 50125 "Member Exit Card"
{
    DeleteAllowed = false;
    PageType = Card;
    SourceTable = "Member Exit";

    layout
    {
        area(content)
        {
            group(Group)
            {
                field(No; Rec."No.")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(Date; Rec.Date)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(MemberNo; Rec."Member No.")
                {
                    ApplicationArea = Basic;
                    LookupPageID = "Member Listing";
                }
                field(MemberName; Rec."Member Name")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(ClosureType; Rec."Closure Type")
                {
                    ApplicationArea = Basic;
                }
                field(ClosingDate; Rec."Closing Date")
                {
                    ApplicationArea = Basic;
                }
                field(NoticeNo; Rec."Notice No.")
                {
                    ApplicationArea = Basic;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(WithdrawalType; Rec.WithdrawalType)
                {
                    ApplicationArea = Basic;
                    Editable = true;
                }

                field(Posted; Rec.Posted)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
            }
            group("Credit Summary")
            {
                field(TotalPenalty; Rec."Total Penalty")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(TotalAppraisal; Rec."Total Appraisal")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(TotalInterest; Rec."Total Interest")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(TotalPrincipal; Rec."Total Principal")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(TotalLoanOutstanding; Rec."Total Loan Outstanding")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
            }
            group("Savings Summary")
            {
                field(ShareCapital; Rec."Share Capital")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(RetainedSharesDeductable; Rec."Retained Shares Deductable")
                {
                    ApplicationArea = Basic;
                }
                field(WithdrawableSavings; Rec."Withdrawable Savings")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Dividends/Rebates"; Rec."Dividends/Rebates")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(NonWithdrawableSavings; Rec."Non-Withdrawable Savings")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(TermSavings; Rec."Term Savings")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(TotalSavings; Rec."Total Savings")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Total Guaranteed"; Rec."Total Guaranteed")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Partial Withdrawal Amount"; Rec."Partial Withdrawal Amount")
                {
                    ApplicationArea = Basic;
                }
                field(TotalRefundable; Rec."Total Refundable")
                {
                    ApplicationArea = Basic;
                    Editable = true;
                }
                field("Net Refundable"; Rec."Net Refundable")
                {
                    ApplicationArea = Basic;
                    Editable = true;
                }
            }
            group(Charges)
            {
                field(ExitCharge; Rec."Exit Charge")
                {
                    ApplicationArea = Basic;
                    Editable = true;
                }
                /*
                field(MemberExitCharge; MemberExitCharge)
                {
                    ApplicationArea = Basic;
                    Editable = true;
                }
                */
                field(DutyonExitCharge; Rec."Duty on Exit Charge")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(TotalCharges; Rec."Total Charges")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(Remarks; Rec.Remarks)
                {
                    ApplicationArea = Basic;
                }
                field(EnteredBy; Rec."Entered By")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(GlobalDimension1Code; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(GlobalDimension2Code; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(TransferAccount; Rec."Transfer Account")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(TransferAccountName; Rec."Transfer Account Name")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }

            }
        }
    }

    actions
    {
        area(navigation)
        {
            action("Resignation Slip")
            {
                ApplicationArea = Basic;
                Image = "Report";
                Promoted = true;
                PromotedCategory = "Report";

                trigger OnAction()
                var
                    MemberEx: Record "Member Exit";
                begin

                    MemberEx.RESET;
                    MemberEx.SETRANGE(MemberEx."Member No.", Rec."Member No.");
                    IF MemberEx.FIND('-') THEN BEGIN
                        REPORT.RUN(Report::"Membership Closure Report", TRUE, FALSE, MemberEx);
                    END;


                end;
            }
            action(PostPaymentVoucherDoc)
            {
                ApplicationArea = Basic;
                Caption = 'Create Payment Voucher';

                Image = Post;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Visible = true;

                trigger OnAction()
                var
                    PVLine: Record "Document Line";
                    Legacy: Codeunit Legacy;
                    ObjLoansGuaranteed: Record "Loan Security";
                    ObjPVHeader: Record "Payment Header";
                    CUNoSeriesManagement: Codeunit NoSeriesManagement;
                    SaccoSetup: Record "Sacco Setup";
                begin
                    Rec.TestField(Posted, true);
                    IF Rec."Transfer Account" = '' then
                        Rec."Transfer Account" := Legacy.GetDepositAccount(Rec."Member No.");

                    if Confirm('Are you absolutely sure to create PV?') = false then
                        exit;

                    UserSetup.Reset;
                    UserSetup.SetRange("User ID", UserId);
                    UserSetup.SetRange("Create Pv", true);
                    if not UserSetup.FindFirst then
                        Error('You do not have the right to create payment voucher');

                    //=======================================Check Loans Guaranteed
                    ObjLoansGuaranteed.CalcFields(ObjLoansGuaranteed."Outstanding Principal");
                    ObjLoansGuaranteed.Reset;
                    ObjLoansGuaranteed.SetRange(ObjLoansGuaranteed."Member No", Rec."Member No.");
                    ObjLoansGuaranteed.SetRange(ObjLoansGuaranteed.Substituted, false);
                    ObjLoansGuaranteed.SetRange(ObjLoansGuaranteed."Self Guarantee", false);
                    ObjLoansGuaranteed.SetFilter(ObjLoansGuaranteed."Outstanding Principal", '>%1', 0);
                    if Rec."Closure Type" <> Rec."closure type"::"Withdrawal - Death" then begin

                        // if ObjLoansGuaranteed.FindSet then
                        //     Error('The Member Still has Active Loans Guaranteed');


                        SaccoSetup.Get;
                        if Rec."PV No." = '' then begin


                            ObjPVHeader.Init;
                            ObjPVHeader."No." := CUNoSeriesManagement.GetNextNo('PV', 0D, true);
                            ObjPVHeader."Payment Narration" := 'Membership Exit';
                            ObjPVHeader.Date := Today;
                            ObjPVHeader."Pay Mode" := ObjPVHeader."pay mode"::Cheque;
                            ObjPVHeader."Cheque Type" := ObjPVHeader."cheque type"::"Manual Check";
                            ObjPVHeader."Payment Release Date" := Rec."Closing Date";
                            ObjPVHeader."Paying Account Type" := ObjPVHeader."paying Account type"::"Bank Account";

                            ObjPVHeader.VALIDATE("Paying Bank Account", SaccoSetup."BEF Paying Bank");
                            ObjPVHeader.Payee := Rec."Member Name";

                            ObjPVHeader."On Behalf Of" := Rec."Member Name";
                            ObjPVHeader.Cashier := UserId;
                            ObjPVHeader."Global Dimension 1 Code" := 'BOSA';
                            ObjPVHeader."Shortcut Dimension 2 Code" := 'NRB';
                            ObjPVHeader."Created By Doc No Closure" := Rec."No.";
                            ObjPVHeader."Member Exit Deposits" := Rec."Net Refundable";
                            ObjPVHeader.Validate(ObjPVHeader.Cashier);
                            ObjPVHeader.Insert;

                        end
                        else begin

                            if ObjPVHeader.Get(Rec."PV No.") then begin
                                if ObjPVHeader.Status <> ObjPVHeader.Status::Open then begin

                                    ObjPVHeader.Init;
                                    ObjPVHeader."No." := CUNoSeriesManagement.GetNextNo('PV', 0D, true);
                                    ObjPVHeader."Payment Narration" := 'Membership Exit';
                                    ObjPVHeader.Date := Today;
                                    ObjPVHeader."Pay Mode" := ObjPVHeader."pay mode"::Cheque;
                                    ObjPVHeader."Cheque Type" := ObjPVHeader."cheque type"::"Manual Check";
                                    ObjPVHeader."Payment Release Date" := Rec."Closing Date";
                                    ObjPVHeader.Payee := Rec."Member Name";
                                    ObjPVHeader."On Behalf Of" := Rec."Member Name";
                                    ObjPVHeader."Paying Account Type" := ObjPVHeader."paying Account type"::"Bank Account";

                                    ObjPVHeader.VALIDATE("Paying Bank Account", SaccoSetup."BEF Paying Bank");
                                    ObjPVHeader.Cashier := UserId;
                                    ObjPVHeader."Global Dimension 1 Code" := 'BOSA';
                                    ObjPVHeader."Shortcut Dimension 2 Code" := 'NRB';
                                    ObjPVHeader."Created By Doc No Closure" := Rec."No.";
                                    ObjPVHeader."Member Exit Deposits" := Rec."Net Refundable";
                                    ObjPVHeader.Validate(ObjPVHeader.Cashier);
                                    ObjPVHeader.Insert;
                                end
                                else begin


                                    ObjPVHeader."Payment Narration" := 'Membership Exit';
                                    ObjPVHeader.Date := Today;
                                    ObjPVHeader."Pay Mode" := ObjPVHeader."pay mode"::Cheque;
                                    ObjPVHeader."Cheque Type" := ObjPVHeader."cheque type"::"Manual Check";
                                    ObjPVHeader."Payment Release Date" := Rec."Closing Date";
                                    ObjPVHeader.Payee := Rec."Member Name";
                                    ObjPVHeader."On Behalf Of" := Rec."Member Name";
                                    ObjPVHeader.Cashier := UserId;
                                    ObjPVHeader."Paying Account Type" := ObjPVHeader."paying Account type"::"Bank Account";

                                    ObjPVHeader.Validate("Paying Bank Account", SaccoSetup."BEF Paying Bank");
                                    ObjPVHeader."Global Dimension 1 Code" := 'BOSA';
                                    ObjPVHeader."Shortcut Dimension 2 Code" := 'NRB';
                                    ObjPVHeader."Created By Doc No Closure" := Rec."No.";
                                    ObjPVHeader."Member Exit Deposits" := Rec."Net Refundable";
                                    ObjPVHeader.Validate(ObjPVHeader.Cashier);
                                    ObjPVHeader.Modify();
                                end;
                            end
                            else begin

                                ObjPVHeader.Init;
                                ObjPVHeader."No." := CUNoSeriesManagement.GetNextNo('PV', 0D, true);
                                ObjPVHeader."Payment Narration" := 'Membership Exit';
                                ObjPVHeader.Date := Today;
                                ObjPVHeader."Pay Mode" := ObjPVHeader."pay mode"::Cheque;
                                ObjPVHeader."Cheque Type" := ObjPVHeader."cheque type"::"Manual Check";
                                ObjPVHeader."Payment Release Date" := Rec."Closing Date";
                                ObjPVHeader.Payee := Rec."Member Name";
                                ObjPVHeader."On Behalf Of" := Rec."Member Name";
                                ObjPVHeader.Cashier := UserId;
                                ObjPVHeader."Paying Account Type" := ObjPVHeader."paying Account type"::"Bank Account";
                                ObjPVHeader.Validate("Paying Bank Account", SaccoSetup."BEF Paying Bank");
                                ObjPVHeader."Global Dimension 1 Code" := 'BOSA';
                                ObjPVHeader."Shortcut Dimension 2 Code" := 'NRB';
                                ObjPVHeader."Created By Doc No Closure" := Rec."No.";
                                ObjPVHeader."Member Exit Deposits" := Rec."Net Refundable";
                                ObjPVHeader.Validate(ObjPVHeader.Cashier);
                                ObjPVHeader.Insert;
                            end;
                        end;
                        FnTransferNetRefundable(Rec."Net Refundable", ObjPVHeader."No.");

                        Rec."PV No." := ObjPVHeader."No.";

                        Rec.Modify();

                        /*PVLine.Reset();
                        PVLine.SetRange("Header No.", "PV No.");
                        if PVLine.FindFirst() then begin
                            PVLine.DeleteAll();
                        end;*/
                        Message('Payment Voucher No %1 Created Succesfully', ObjPVHeader."No.");
                        CurrPage.Close();

                    end;
                end;

            }

            action(CreateSeperatePV)
            {
                Caption = 'Create Beneficiary PV';
                ApplicationArea = Basic;
                Image = Payment;
                Promoted = true;
                PromotedCategory = Process;
                visible = false;


                trigger OnAction()
                var
                    MemberAccounts: Record "Savings Accounts";
                    AvailBal: Decimal;
                    MemberActivities: Codeunit "Member Activities";
                    Ben: Record "Member Exit Beneficiary";
                    RecType: Record "Payment & Receipt Types";
                    PVLine: Record "Document Line";
                    PVHeader: Record "Payment Header";
                    PCount: Integer;

                begin
                    if Rec."Closure Type" = Rec."Closure Type"::"Withdrawal - Death" then begin

                        Rec.TestField(Posted, true);
                        Rec.CalcFields("Beneficiary Amount");
                        Rec.TestField("Beneficiary Amount");
                        MemberAccounts.Reset();
                        MemberAccounts.SetRange("No.", Rec."Transfer Account");
                        if MemberAccounts.FindFirst() then begin
                            AvailBal := MemberActivities.GetAccountBalance(MemberAccounts."No.");
                            if AvailBal < Rec."Beneficiary Amount" then
                                Error('Insufficient Available Balance');

                            PCount := 0;
                            Ben.Reset();
                            Ben.SetRange("Exit No.", Rec."No.");
                            Ben.SetFilter(Amount, '>0');
                            if Ben.FindFirst() then begin
                                if Ben."PV No." = '' then begin
                                    if not RecType.Get('BENF') THEN begin
                                        RecType.Init();
                                        RecType.Code := 'BENF';
                                        RecType.Description := 'Member Exit Beneficiary';
                                        RecType."Account Type" := RecType."Account Type"::Savings;
                                        RecType.Type := RecType.Type::Payment;
                                        RecType.Insert();
                                    end;

                                    Ben.Reset();
                                    Ben.SetRange("Exit No.", Rec."No.");
                                    Ben.SetFilter(Amount, '>0');
                                    if Ben.FindFirst() then begin
                                        repeat
                                            PVHeader.Init();
                                            PVHeader."No." := '';
                                            PVHeader."Payment Type" := PVHeader."payment type"::Normal;
                                            PVHeader.Insert();
                                            Ben."PV No." := PVHeader."No.";
                                            Ben.Modify();

                                            PVLine.Init();
                                            PVLine."Header No." := Ben."PV No.";
                                            PVLine.Validate(Type, 'BENF');
                                            PVLine.Validate("Account No.", Rec."Transfer Account");
                                            PVLine.Validate(Amount, Ben.Amount);
                                            PVLine.Description := 'Beneficiary Payment: ' + Ben."Principal Member Name";
                                            PVLine.Insert();
                                            PCount += 1;
                                        until Loans.Next = 0;
                                    end;
                                end;
                            end;
                            Message('%1 PVs Created', PCount);

                        end;
                    end
                    else
                        Error('This option is only applicable to "Withdrawal - Death"');

                end;
            }
            action(Post)
            {
                ApplicationArea = Basic;
                Image = Post;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    MCAcc: Record "Savings Accounts";
                    TransAmt: Decimal;
                    DestAcc: Record "Savings Accounts";
                begin

                    Rec.Validate("Member No.");
                    Rec.Modify();
                    if Rec.Status <> Rec.Status::Approved then
                        Error(ErrTxt0002);


                    if Rec.Posted = true then
                        Error(ErrTxt0000);

                    if Rec."Total Refundable" <= 0 then
                        Error(ErrTxt0001);

                    SaccoSetup.Get;
                    if Rec."Partial Withdrawal Amount" > 0 then begin


                        if Members.Get(Rec."Member No.") then begin
                            if Confirm('Are yous sure you want to post this partial withdrawal?') = false then
                                exit;

                            UserSetup.Get(UserId);
                            UserSetup.TestField("Payment Journal Template");
                            UserSetup.TestField("Payment Journal Batch");

                            JTemplate := UserSetup."Payment Journal Template";
                            JBatch := UserSetup."Payment Journal Batch";

                            SaccoActivities.JournalInit(JTemplate, JBatch);


                            SaccoSetup.TestField("Member Exit Transfer Account");

                            AvailBal := 0;
                            Rec."Transfer Account" := '';
                            Rec."Transfer Account Name" := '';
                            Savings.Reset;
                            Savings.SetRange("Product Type", SaccoSetup."Member Exit Transfer Account");
                            Savings.SetRange("Member No.", Rec."Member No.");
                            if Savings.FindFirst then begin
                                Rec."Transfer Account" := Savings."No.";
                                Rec."Transfer Account Name" := Savings."Product Name";
                                AvailBal += MemberActivities.GetAccountBalance(Savings."No.");

                                if Savings.Blocked <> Savings.Blocked::" " then begin
                                    Savings.Blocked := Savings.Blocked::" ";
                                    Savings.Modify;
                                end;
                            end;


                            Savings.Reset;
                            Savings.SetRange("Member No.", Rec."Member No.");
                            Savings.SetFilter("Product Category", '%1', Savings."product category"::"Deposit Contribution");
                            //Savings.SetFilter("Product Type", '<>%1', SaccoSetup."Member Exit Transfer Account");
                            if Savings.FindFirst then begin

                                ProductSetup.Get(Savings."Product Type");
                                if Savings.Blocked <> Savings.Blocked::" " then begin
                                    Savings.Blocked := Savings.Blocked::" ";
                                    Savings.Modify;
                                end;

                                SavingsAmt := MemberActivities.GetAccountBalance(Savings."No.");

                                SavingsAmt -= Rec."Total Guaranteed";
                                if SavingsAmt < 0 then
                                    Error('Member Does not have enough deposits because of the guaranteed shares committed');

                                AvailBal += SavingsAmt;
                                if Rec."Partial Withdrawal Amount" > AvailBal then
                                    Error('Member Does not have enough deposits');

                                if Rec."Partial Withdrawal Amount" > 0 then begin

                                    SaccoActivities.JournalInsert(
                                        JTemplate,
                                        JBatch,
                                        Rec."No.",
                                        Rec."Closing Date",
                                        Accttype::Savings,
                                        Savings."No.",
                                        CopyStr('Partial Withdrawal - ' + Rec."Transfer Account Name" + ' Balance Transfer', 1, 50),
                                        Balaccttype::"G/L Account",
                                        '',
                                        Rec."Partial Withdrawal Amount",
                                        ExtDocNo,
                                        '',
                                        Transtype::" ",
                                        Rec."Global Dimension 1 Code",
                                        Rec."Global Dimension 2 Code",
                                        true
                                        );

                                    SaccoActivities.JournalInsert(
                                        JTemplate,
                                        JBatch,
                                        Rec."No.",
                                        Rec."Closing Date",
                                        Accttype::Savings,
                                        Rec."Transfer Account",
                                        CopyStr('Partial Member Withdrawal - ' + Savings."Product Name" + ' Balance Transfer', 1, 50),
                                        Balaccttype::"G/L Account",
                                        '',
                                        Rec."Partial Withdrawal Amount" * -1,
                                        ExtDocNo,
                                        '',
                                        Transtype::" ",
                                        Rec."Global Dimension 1 Code",
                                        Rec."Global Dimension 2 Code",
                                        true
                                        );


                                    RecoverWithdrawalFee(Rec."Partial Withdrawal Amount", Savings."No.");

                                end;
                            end;





                            Rec.Posted := true;
                            Rec.Modify;
                            SaccoActivities.JournalPost(JTemplate, JBatch);
                            Message(JTemplate + '-' + JBatch);

                        end;
                    end
                    else begin

                        Rec.CalcFields("Maturity Date");
                        if Rec."Closure Type" <> Rec."closure type"::"Withdrawal - Death" then
                            if not Rec."Early Exit" then
                                if Rec."Maturity Date" > Today then
                                    Error('Membership Closure Period is %1', SaccoSetup."Member Exit Notice Period");

                        if Rec."Total Loan Outstanding" > Rec."Total Savings" then
                            Error(Txt0002);


                        Rec.TestField("Closing Date");


                        if Members.Get(Rec."Member No.") then begin
                            if Confirm(ConfmTxt0003) = false then
                                exit;

                            UserSetup.Get(UserId);
                            UserSetup.TestField("Payment Journal Template");
                            UserSetup.TestField("Payment Journal Batch");

                            JTemplate := UserSetup."Payment Journal Template";
                            JBatch := UserSetup."Payment Journal Batch";

                            SaccoActivities.JournalInit(JTemplate, JBatch);


                            SaccoSetup.TestField("Member Exit Transfer Account");

                            AvailBal := 0;
                            Rec."Transfer Account" := '';
                            Rec."Transfer Account Name" := '';
                            Savings.Reset;
                            Savings.SetRange("Product Type", SaccoSetup."Member Exit Transfer Account");
                            Savings.SetRange("Member No.", Rec."Member No.");
                            if Savings.FindFirst then begin
                                Rec."Transfer Account" := Savings."No.";
                                Rec."Transfer Account Name" := Savings."Product Name";
                                AvailBal += MemberActivities.GetAccountBalance(Savings."No.");

                                if Rec."Partial Withdrawal Amount" = 0 then begin
                                    AvailBal -= SaccoSetup."Exit Min. Balance";
                                end;

                                if Savings.Blocked <> Savings.Blocked::" " then begin
                                    Savings.Blocked := Savings.Blocked::" ";
                                    Savings.Modify;
                                end;
                            end;


                            Savings.Reset;
                            Savings.SetRange("Member No.", Rec."Member No.");
                            Savings.SetFilter("Product Category", '<>%1&<>%2&<>%3&<>%4', Savings."product category"::"Share Capital", Savings."product category"::"Benevolent Fund", Savings."product category"::"Registration Fee", Savings."product category"::Health);
                            Savings.SetFilter("Product Type", '<>%1', SaccoSetup."Member Exit Transfer Account");
                            if Savings.FindFirst then begin
                                repeat
                                    ProductSetup.Get(Savings."Product Type");
                                    if ProductSetup."Savings Type" <> ProductSetup."savings type"::"Retained Shares" then begin

                                        if Savings.Blocked <> Savings.Blocked::" " then begin
                                            Savings.Blocked := Savings.Blocked::" ";
                                            Savings.Modify;
                                        end;

                                        SavingsAmt := MemberActivities.GetAccountBalance(Savings."No.");
                                        if Savings."Product Category" = Savings."Product Category"::"Deposit Contribution" then begin

                                            SavingsAmt -= Rec."Total Guaranteed";
                                            if SavingsAmt < 0 then
                                                Error('Member Does not have enough deposits because if the guaranteed shares committed');

                                        end;


                                        AvailBal += SavingsAmt;

                                        SaccoActivities.JournalInsert(
                                            JTemplate,
                                            JBatch,
                                            Rec."No.",
                                            Rec."Closing Date",
                                            Accttype::Savings,
                                            Savings."No.",
                                            CopyStr('Member Exit - ' + Rec."Transfer Account Name" + ' Balance Transfer', 1, 50),
                                            Balaccttype::"G/L Account",
                                            '',
                                            SavingsAmt,
                                            ExtDocNo,
                                            '',
                                            Transtype::" ",
                                            Rec."Global Dimension 1 Code",
                                            Rec."Global Dimension 2 Code",
                                            true
                                            );

                                        SaccoActivities.JournalInsert(
                                            JTemplate,
                                            JBatch,
                                            Rec."No.",
                                            Rec."Closing Date",
                                            Accttype::Savings,
                                            Rec."Transfer Account",
                                            CopyStr('Member Exit - ' + Savings."Product Name" + ' Balance Transfer', 1, 50),
                                            Balaccttype::"G/L Account",
                                            '',
                                            SavingsAmt * -1,
                                            ExtDocNo,
                                            '',
                                            Transtype::" ",
                                            Rec."Global Dimension 1 Code",
                                            Rec."Global Dimension 2 Code",
                                            true
                                            );
                                    end;

                                until Savings.Next = 0;
                            end;

                            DestAcc.Get(Rec."Transfer Account");
                            ProductSetup.Reset;
                            ProductSetup.SetRange("Savings Type", ProductSetup."savings type"::"Retained Shares");
                            if ProductSetup.FindFirst then begin
                                repeat

                                    Savings.Reset;
                                    Savings.SetRange("Member No.", Rec."Member No.");
                                    Savings.SetRange("Product Type", ProductSetup."Product ID");
                                    if Savings.FindFirst then begin
                                        repeat
                                            Savings.CalcFields("Balance (LCY)");

                                            TransAmt := ProductSetup."Mandatory Contribution" - Savings."Balance (LCY)";

                                            if TransAmt > 0 then begin

                                                if Savings.Blocked <> Savings.Blocked::" " then begin
                                                    Savings.Blocked := Savings.Blocked::" ";
                                                    Savings.Modify;
                                                end;

                                                SavingsAmt := MemberActivities.GetAccountBalance(Rec."Transfer Account") -
                                                              SaccoActivities.GetJournalDebits(JTemplate, JBatch, Accttype::Savings, Rec."Transfer Account") +
                                                              SaccoActivities.GetJournalCredits(JTemplate, JBatch, Accttype::Savings, Rec."Transfer Account");

                                                if SavingsAmt < 0 then
                                                    SavingsAmt := 0;

                                                //MESSAGE('TransAmt %1\SavingsAmt %2',TransAmt,SavingsAmt);

                                                if TransAmt > SavingsAmt then
                                                    TransAmt := SavingsAmt;

                                                AvailBal -= TransAmt;

                                                SaccoActivities.JournalInsert(
                                                    JTemplate,
                                                    JBatch,
                                                    Rec."No.",
                                                    Rec."Closing Date",
                                                    Accttype::Savings,
                                                    Savings."No.",
                                                    CopyStr('Member Exit - ' + Rec."Transfer Account Name" + ' Balance Transfer', 1, 50),
                                                    Balaccttype::"G/L Account",
                                                    '',
                                                    -TransAmt,
                                                    ExtDocNo,
                                                    '',
                                                    Transtype::" ",
                                                    Rec."Global Dimension 1 Code",
                                                    Rec."Global Dimension 2 Code",
                                                    true
                                                    );

                                                SaccoActivities.JournalInsert(
                                                    JTemplate,
                                                    JBatch,
                                                    Rec."No.",
                                                    Rec."Closing Date",
                                                    Accttype::Savings,
                                                    Rec."Transfer Account",
                                                    CopyStr('Member Exit - ' + Savings."Product Name" + ' Balance Transfer', 1, 50),
                                                    Balaccttype::"G/L Account",
                                                    '',
                                                    TransAmt,
                                                    ExtDocNo,
                                                    '',
                                                    Transtype::" ",
                                                    Rec."Global Dimension 1 Code",
                                                    Rec."Global Dimension 2 Code",
                                                    true
                                                    );
                                            end;

                                        until Savings.Next = 0;
                                    end;

                                until ProductSetup.Next = 0;
                            end;



                            RunBal := AvailBal;

                            if RunBal > 0 then begin
                                //if "Closure Type" = "closure type"::"Withdrawal - Normal" then begin
                                RecoverWithdrawalFee(RunBal, Rec."Transfer Account");
                                //end
                            end;

                            if RunBal > 0 then begin
                                RecoverLoanFromTransferAccount(RunBal);
                            end;


                            Savings.Reset;
                            Savings.SetRange("Member No.", Rec."Member No.");
                            Savings.SetFilter("Product Category", '%1', Savings."product category"::"Registration Fee");
                            if Savings.Find('-') then begin
                                repeat
                                    Savings.CalcFields("Balance (LCY)");
                                    if Savings."Balance (LCY)" <> 0 then begin
                                        Savings.TestField("Customer Posting Group");
                                        CustPostingGr.Get(Savings."Customer Posting Group");
                                        BalAcctNo := CustPostingGr.GetReceivablesAccount();
                                        //GetPayablesAccount;

                                        SaccoActivities.JournalInsert(
                                            JTemplate,
                                            JBatch,
                                            Rec."No.",
                                            Rec."Closing Date",
                                            Accttype::Savings,
                                            Savings."No.",
                                            CopyStr('Member Exit - Zerolize Registration Fee', 1, 50),
                                            Balaccttype::"G/L Account",
                                            BalAcctNo,
                                            Savings."Balance (LCY)",
                                            ExtDocNo,
                                            '',
                                            Transtype::" ",
                                            Rec."Global Dimension 1 Code",
                                            Rec."Global Dimension 2 Code",
                                            true
                                            );

                                    end;

                                until Savings.Next = 0;
                            end;



                            if Rec."Partial Withdrawal Amount" <= 0 then begin
                                Savings.Reset;
                                Savings.SetRange("Member No.", Rec."Member No.");
                                if Savings.Find('-') then begin
                                    repeat
                                        if (Rec."Closure Type" = Rec."closure type"::"Withdrawal - Normal") or (Rec."Closure Type" = Rec."closure type"::"Withdrawal - Immediate") or
                                          (Savings."Product Category" = Savings."product category"::"Junior Savings") then
                                            Savings.Status := Savings.Status::Closed
                                        else
                                            if (Rec."Closure Type" = Rec."closure type"::"Withdrawal - Death") then
                                                Savings.Status := Savings.Status::Deceased;
                                        Savings.Modify;
                                    until Savings.Next = 0;
                                end;

                                if Rec."Closure Type" = Rec."closure type"::"Withdrawal - Death" then
                                    Members."Member Status" := Members."Member Status"::Deceased
                                else
                                    Members."Member Status" := Members."Member Status"::Withdrawn;

                            end;
                            Rec.Posted := true;
                            Rec.Modify;
                            SaccoActivities.JournalPost(JTemplate, JBatch);
                            Message(JTemplate + '-' + JBatch);

                            if Rec."Partial Withdrawal Amount" <= 0 then begin
                                Members."ID No." := Members."ID No." + 'X';
                                Members.Blocked := Members.Blocked::All;
                                Members.Modify;
                            end;

                        end;


                        if Rec."Partial Withdrawal Amount" <= 0 then begin

                            Savings.Reset;
                            Savings.SetRange("Member No.", Rec."Member No.");
                            Savings.SetFilter(Status, '%1|%2', Savings.Status::Deceased, Savings.Status::Closed);
                            Savings.SetFilter("No.", '<>%1', Rec."Transfer Account");
                            if Savings.Find('-') then begin
                                Savings.ModifyAll(Blocked, Savings.Blocked::All);
                            end;

                            Savings.Reset;
                            Savings.SetRange("Member No.", Rec."Member No.");
                            Savings.SetFilter("No.", Rec."Transfer Account");
                            if Savings.Find('-') then begin
                                Savings.CalcFields("Balance (LCY)");

                                if Savings."Balance (LCY)" > 0 then
                                    Savings.Validate(Blocked, Savings.Blocked::" ")
                                else
                                    Savings.Validate(Blocked, Savings.Blocked::All)
                            end;
                        end;

                    end;


                    Message('Closure posted successfully.');
                end;
            }
        }
        area(processing)
        {
            group(RequestApproval)
            {
                Caption = 'Request Approval';
                action(SendApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Send A&pproval Request';
                    Image = SendApprovalRequest;
                    Promoted = true;
                    PromotedCategory = Category9;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        NextofKinError: label 'You must specify next of Kin for this application.';
                        NextofKIN: Record "Service Item";
                        ProductFactory: Record "Service Item";
                        SavingsAccountRegistration: Record "Service Item";
                        DocumentType: Enum "Custom Document Type";
                        VarVariant: Variant;
                        CalwideApprovals: Codeunit "Calwide Approvals";
                    begin

                        CheckControls;

                        VarVariant := Rec;
                        CalwideApprovals.CreateCustomTracker(VarVariant, Rec."No.", 0, Documenttype::"Member Exit", Rec."Global Dimension 1 Code", Rec."Global Dimension 2 Code", 0);
                    end;
                }
                action(CancelApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Cancel Approval Re&quest';
                    Image = Cancel;
                    Promoted = true;
                    PromotedCategory = Category9;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        CalwideApprovals: Codeunit "Calwide Approvals";
                        VarVariant: Variant;
                    begin
                        Rec.TestField(Status, Rec.Status::Pending);

                        VarVariant := Rec;
                        CalwideApprovals.CancelTracker(VarVariant, Rec."No.");
                    end;
                }
                action(Approvals)
                {
                    ApplicationArea = Basic;
                    Caption = 'Approvals';
                    Image = Approvals;
                    Promoted = true;
                    PromotedCategory = Category9;

                    trigger OnAction()
                    var
                        ApprovalEntries: Page "Approval Entries";
                        approvalsMgmt: Codeunit "Approvals Mgmt.";
                        RecRef: RecordRef;
                        DocumentType: Option Quote,"Order",Invoice,"Credit Memo","Blanket Order","Return Order"," ","Member Application","Loan Application","Savings Application",FDR,"Def. Recovery","Loan Changes","Guarantor Sub.","Member Exit","Member Exit Notice";
                        VarVariant: Variant;
                        ApprovalTracker: Record "Approval Tracker";
                    begin
                        VarVariant := Rec;
                        RecRef.GetTable(VarVariant);
                        DocumentType := Documenttype::"Member Exit";


                        ApprovalTracker.Reset;
                        ApprovalTracker.SetRange("Table ID", RecRef.Number);
                        ApprovalTracker.SetRange("Document No.", Rec."No.");
                        ApprovalTracker.SetRange("Document Type", DocumentType);
                        if ApprovalTracker.FindFirst then
                            approvalsMgmt.OpenApprovalEntriesPage(ApprovalTracker.RecordId);
                    end;
                }
                action("Reopen Document")
                {
                    ApplicationArea = Basic;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        CalwideApprovals: Codeunit "Calwide Approvals";
                        VarVariant: Variant;
                    begin

                        if Rec.Status = Rec.Status::Pending then begin
                            VarVariant := Rec;
                            CalwideApprovals.CancelTracker(VarVariant, Rec."No.");
                        end
                        else begin

                            if not Confirm('Are you sure you want to re-open this document?') then
                                exit;

                            Rec.Status := Rec.Status::Open;
                            Rec.Modify;
                        end;
                    end;
                }
            }
        }
    }

    var
        SaccoSetup: Record "Sacco Setup";
        ErrTxt0000: label 'Account already Posted';
        ErrTxt0001: label 'Account cannot be colsed, insufficient funds';
        ErrTxt0002: label 'The request must be approved';
        ConfmTxt0003: label 'Are you sure you want to recover the loans from the members shares?';
        Txt0004: label 'Account Closure ';
        Txt0005: label 'Interest Recovery from deposits';
        Txt0006: label 'Principle Recovery from deposits';
        Txt0007: label 'Member Withdrawal Account No';
        Txt0008: label 'Funeral Expenses';
        DocMustbeOpen: label 'This application request must be open';
        DocMustbePending: label 'This application request must be Pending';
        Txt0000: label 'Checkoff has been posted';
        Txt0001: label 'Excise Duty';
        Txt0002: label 'Member cannot close the account before clearing the loans';
        Txt0009: label 'Withdrawal Fee';
        Txt0010: label 'Account Closure Fee';
        Members: Record Members;
        UserSetup: Record "User Setup";
        SaccoActivities: Codeunit "Sacco Activities";
        JTemplate: Code[10];
        JBatch: Code[10];
        Savings: Record "Savings Accounts";
        AvailBal: Decimal;
        MemberActivities: Codeunit "Member Activities";
        ProductSetup: Record "Product Setup";
        SavingsAmt: Decimal;
        AcctType: Enum "Gen. Journal Account Type";
        BalAcctType: Enum "Gen. Journal Account Type";
        BalAcctNo: Code[20];
        ExtDocNo: Code[20];
        TransType: Enum "Transaction Type Enum";
        RunBal: Decimal;
        Loans: Record Loans;
        CustPostingGr: Record "Customer Posting Group";

    local procedure UpdateControl()
    begin


        if Rec.Status = Rec.Status::Open then
            CurrPage.Editable := true
        else
            CurrPage.Editable := false;
    end;

    local procedure CheckControls()
    begin


        Rec.TestField("Member No.");
        Rec.TestField("Closing Date");


        if Rec."Closure Type" = Rec."closure type"::" " then
            Error('Enter Closure Type');

        //IF "Closure Type" = "Closure Type"::"Withdrawal - Normal" THEN
        //  TESTFIELD("Notice No.");
    end;


    procedure RecoverLoanFromTransferAccount(var AvailableBalance: Decimal)
    var
        Loans: Record Loans;
        Interest: Decimal;
        GenJournalLine: Record "Gen. Journal Line";
        LRepayment: Decimal;
        ProductType: Record "Product Setup";
        j: Integer;
        SkipLoan: Boolean;
        SavAccts: Record "Savings Accounts";
        SavingsAccounts: Record "Savings Accounts";
        DedAmount: Decimal;
        ProductSetup: Record "Product Setup";
        Dim1: Code[20];
        Dim2: Code[20];
        LRec: Record Loans;
        DocNo: Code[20];
        RSchedule: Record "Loan Repayment Schedule";
        SchDate: Date;
        IncomeType: Enum "Repay Mode Enum";
        DepCont: Decimal;
        DepAccount: Code[20];
        SavingsACC: Record "Savings Accounts";
        ExpAmt: Decimal;
        AmtPaid: Decimal;
        DefAmt: Decimal;
        DaysDef: Integer;
        ArrearsDate: Date;
        RunBal: Decimal;
        LoanAmt: Decimal;
    begin

        if SavingsAccounts.Get(Rec."Transfer Account") then begin

            for j := 1 to 4 do begin

                Loans.Reset;
                Loans.SetRange("Member No.", Rec."Member No.");
                if j = 1 then
                    Loans.SetFilter("Outstanding Penalty", '>0')
                else
                    if j = 2 then
                        Loans.SetFilter("Outstanding Appraisal", '>0')
                    else
                        if j = 3 then
                            Loans.SetFilter("Outstanding Interest", '>0')
                        else
                            if j = 4 then
                                Loans.SetFilter("Outstanding Principal", '>0')
                            else
                                Error('Invalid Code - Programming Error');


                if Loans.Find('-') then begin
                    repeat

                        if AvailableBalance > 0 then begin
                            Loans.CalcFields("Outstanding Penalty", "Outstanding Appraisal", "Outstanding Interest", "Outstanding Principal");
                            Loans.CalcFields("Appraisal Fee Paid", "Schedule Appraisal", "Schedule Interest", "Interest Paid");

                            if Loans."Outstanding Penalty" < 0 then
                                Loans."Outstanding Penalty" := 0;
                            if Loans."Outstanding Appraisal" < 0 then
                                Loans."Outstanding Appraisal" := 0;
                            if Loans."Outstanding Interest" < 0 then
                                Loans."Outstanding Interest" := 0;
                            if Loans."Outstanding Principal" < 0 then
                                Loans."Outstanding Principal" := 0;


                            Dim1 := Rec."Global Dimension 1 Code";
                            Dim2 := Rec."Global Dimension 2 Code";

                            if j = 1 then
                                LoanAmt := Loans."Outstanding Penalty"
                            else
                                if j = 2 then begin
                                    LoanAmt := Loans."Outstanding Appraisal";
                                end
                                else
                                    if j = 3 then begin
                                        LoanAmt := Loans."Outstanding Interest";
                                    end
                                    else
                                        if j = 4 then begin
                                            LoanAmt := Loans."Outstanding Principal";
                                        end
                                        else
                                            LoanAmt := 0;


                            if LoanAmt > 0 then begin
                                if AvailableBalance < LoanAmt then
                                    LoanAmt := AvailableBalance;

                                if j = 1 then begin
                                    RecoverLoans(JTemplate, JBatch, Rec."No.", Rec."Closing Date", 'Member Exit - Penalty Recovered', LoanAmt, Loans."Loan No.", Transtype::"Penalty Paid", Loans."Loan Account", SavingsAccounts."No.", Dim1, Dim2);
                                    AvailableBalance -= LoanAmt;
                                end
                                else
                                    if j = 2 then begin
                                        RecoverLoans(JTemplate, JBatch, Rec."No.", Today, 'Member Exit - Appraisal Recovered', LoanAmt, Loans."Loan No.", Transtype::"Appraisal Paid", Loans."Loan Account", SavingsAccounts."No.", Dim1, Dim2);
                                        AvailableBalance -= LoanAmt;
                                    end
                                    else
                                        if j = 3 then begin
                                            RecoverLoans(JTemplate, JBatch, Rec."No.", Today, 'Member Exit - Interest Recovered', LoanAmt, Loans."Loan No.", Transtype::"Interest Paid", Loans."Loan Account", SavingsAccounts."No.", Dim1, Dim2);
                                            AvailableBalance -= LoanAmt;
                                        end
                                        else
                                            if j = 4 then begin
                                                RecoverLoans(JTemplate, JBatch, Rec."No.", Today, 'Member Exit - Principle Recovered', LoanAmt, Loans."Loan No.", Transtype::"Principal Repayment", Loans."Loan Account", SavingsAccounts."No.", Dim1, Dim2);
                                                AvailableBalance -= LoanAmt;
                                            end;

                            end;
                        end;
                    until Loans.Next = 0;
                end;

            end;
        end;
    end;

    local procedure RecoverLoans(Jtemplate: Code[20]; JBatch: Code[20]; DocNo: Code[20]; PDate: Date; Desc: Text[50]; Amount: Decimal; LoanNo: Code[20]; Transaction: Enum "Transaction Type Enum"; LoanAccount: Code[20]; SavAccount: Code[20]; Dim1: Code[20]; Dim2: Code[20])
    var
        GenJournalLine: Record "Gen. Journal Line";
        LineNo: Integer;
        FosaAcc: Record "Savings Accounts";
        LoanRec: Record Loans;
        ProdFact: Record "Product Setup";
    begin

        if FosaAcc.Get(SavAccount) then begin

            SaccoActivities.JournalInsert(Jtemplate, JBatch, DocNo, PDate, Accttype::Credit, LoanAccount, Desc + ' - From: ' + SavAccount, Accttype::"G/L Account", '', Amount * -1, SavAccount, LoanNo, Transaction, Dim1, Dim2, true);

            SaccoActivities.JournalInsert(Jtemplate, JBatch, DocNo, PDate, Accttype::Savings, SavAccount, Desc + ' - To: ' + LoanNo, Accttype::"G/L Account", '', Amount, LoanNo, '', Transaction::" ", Dim1, Dim2, true);

        end;
    end;

    local procedure RecoverWithdrawalFee(var RunBal: Decimal; AcctToCharge: Code[20])
    begin
        //HERE
        if RunBal < Rec."Exit Charge" + Rec."Duty on Exit Charge" then begin
            Rec."Duty on Exit Charge" := ROUND(RunBal * SaccoSetup."Excise Duty (%)" / (100 + SaccoSetup."Excise Duty (%)"));
            Rec."Exit Charge" := RunBal - Rec."Duty on Exit Charge";
        end;

        if RunBal > Rec."Exit Charge" then begin

            SaccoActivities.JournalInsert(
                JTemplate,
                JBatch,
                Rec."No.",
                Rec."Closing Date",
                Accttype::Savings,
                AcctToCharge,
                CopyStr('Member Exit Fee', 1, 50),
                Balaccttype::"G/L Account",
                Rec."Charge GL",
                Rec."Exit Charge",
                ExtDocNo,
                '',
                Transtype::" ",
                Rec."Global Dimension 1 Code",
                Rec."Global Dimension 2 Code",
                true
                );
            UpdateControl();

            RunBal -= Rec."Exit Charge";
        end;

        if RunBal > Rec."Duty on Exit Charge" then begin

            SaccoActivities.JournalInsert(
                JTemplate,
                JBatch,
                Rec."No.",
                Rec."Closing Date",
                Accttype::Savings,
                AcctToCharge,
                CopyStr('Excise Duty on Member Exit Fee', 1, 50),
                Balaccttype::"G/L Account",
                SaccoSetup."Excise Duty GL",
                Rec."Duty on Exit Charge",
                ExtDocNo,
                '',
                Transtype::" ",
                Rec."Global Dimension 1 Code",
                Rec."Global Dimension 2 Code",
                true
                );

            RunBal -= Rec."Exit Charge";
        end;
    end;

    procedure FnTransferNetRefundable(Amt: Decimal; VarPVNo: Code[30])
    var
        PostingAccount: Code[20];
        AccType: Integer;
        ObjPVLines: Record "Document Line";
        Legacy: Codeunit Legacy;
        PVLines: Record "Document Line";
    begin
        if (Rec."Closure Type" = Rec."closure type"::"Withdrawal - Normal") or (Rec."Closure Type" = Rec."closure type"::"Withdrawal - Immediate") or (Rec."Closure Type" = Rec."closure type"::"Withdrawal - Death") then begin

            Message('TEST %1', Amt);

            PVLines.Reset;
            PVLines.Setrange("Header No.", VarPVNo);
            if PVLines.Findset then
                PVLines.DeleteAll();
            //====================================================================1. Debit Member Deposit
            Legacy.CreatePVLine(VarPVNo, Rec."Closing Date", 'EXIT_S', ObjPVLines."account type"::Savings, Rec."Transfer Account",
            Amt, 'Net Payable on Withdrawal-' + Rec."No.", 'BOSA', 'NRB', ObjPVLines."transaction type"::" ", '', '');

        end;
    end;
}

