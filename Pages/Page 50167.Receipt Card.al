/// <summary>
/// Page Receipt Card (ID 52188592).
/// </summary>
Page 50167 "Receipt Card"
{
    DeleteAllowed = false;
    PageType = Card;
    SourceTable = "Receipt Header";
    PromotedActionCategories = 'New,Process,Report,Post Receipt,Suggest,Send Notification,Print';


    layout
    {
        area(content)
        {
            group(General)
            {
                field(No; Rec."No.")
                {
                    ApplicationArea = Basic;
                }

                field("Date Created"; Rec."Date Created")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(PostingDate; Rec."Posting Date")
                {
                    ApplicationArea = Basic;

                }
                field("Customer Type"; Rec."Customer Type")
                {
                    ApplicationArea = Basic;
                }
                field(MemberNo; Rec."Customer No.")
                {
                    ApplicationArea = Basic;
                    LookupPageId = "Member Listing";
                }

                field(CustomerName; Rec."Member Name")
                {
                    ApplicationArea = Basic;
                }
                field(Narration; Rec.Narration)
                {
                    ApplicationArea = Basic;
                }
                field("Received From"; Rec."Received From")
                {
                    ApplicationArea = Basic;
                }
                /*
                field("External Document No"; "External Document No")
                {
                    ApplicationArea = Basic;
                }*/

                field(AmountRecieved; Rec."Amount Recieved")
                {
                    ApplicationArea = Basic;
                }
                field(TotalAmount; Rec."Total Amount")
                {
                    ApplicationArea = Basic;
                }
                field("Responsibility Center"; Rec."Responsibility Center")
                {
                    ApplicationArea = Basic;
                }
                field(BankCode; Rec."Bank Code")
                {
                    ApplicationArea = Basic;
                }
                field(BankName; Rec."Bank Name")
                {
                    ApplicationArea = Basic;
                }
                field(PayMode; Rec."Pay Mode")
                {
                    ApplicationArea = Basic;
                    trigger OnValidate()
                    begin
                        SlipMandatory := false;
                        if Rec."Pay Mode" <> Rec."Pay Mode"::Cash then SlipMandatory := true
                    end;
                }
                field(ChequeNo; Rec."Cheque No.")
                {
                    ApplicationArea = Basic;
                }
                field("Deposit Slip No"; Rec."Cheque/Deposit Slip No")
                {
                    ApplicationArea = Basic;
                    Caption = 'EFT/Deposit Slip No.';
                    ShowMandatory = SlipMandatory;
                    //From the table, cheque No is also the deposit/slip no.
                }
                field("ChequeDate"; Rec."Cheque/Deposit Slip Date")
                {
                    ApplicationArea = Basic;
                    Caption = 'Cheque Date';
                }

                field(GlobalDimension1Code; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = Basic;
                }
                field(GlobalDimension2Code; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = Basic;
                }
                field(CreatedBy; Rec."Created By")
                {
                    ApplicationArea = Basic;
                }
                field(CreatedDateTime; Rec."Created Date Time")
                {
                    ApplicationArea = Basic;
                }
                field(Cashier; Rec.Cashier)
                {
                    ApplicationArea = Basic;
                }
                field(Posted; Rec.Posted)
                {
                    ApplicationArea = Basic;
                }
                field(DatePosted; Rec."Date Posted")
                {
                    ApplicationArea = Basic;
                }
                field(TimePosted; Rec."Time Posted")
                {
                    ApplicationArea = Basic;
                }
                field(payrollandstaffNo; Rec.payrollandstaffNo)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                    Caption = 'Payroll/Staff No.';
                }

                field(PostedBy; Rec."Posted By")
                {
                    ApplicationArea = Basic;
                }
            }
            part(Control18; "Receipt Line")
            {
                SubPageLink = "Header No." = field("No.");
            }
        }

    }

    actions
    {
        area(processing)
        {
            action("Suggest Receipt Lines")
            {
                ApplicationArea = Basic;
                Image = Suggest;
                Promoted = true;
                PromotedCategory = Category5;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    RecType: Record "Payment & Receipt Types";
                    SavingsType: Record "Payment & Receipt Types";
                    Loans: Record Loans;
                    Savings: Record "Savings Accounts";
                    SaccoActivities: Codeunit "Sacco Activities";
                    ExpAmt: Decimal;
                    AmtPaid: Decimal;
                    DefAmt: Decimal;
                    DaysDef: Integer;
                    ArrearsDate: Date;
                    RLine: Record "Document Line";
                    RunBal: Decimal;
                    ProductSetup: Record "Product Setup";
                    DedAmt: Decimal;
                    Cust: Record Customer;

                begin
                    if Confirm('Are you sure you want to Suggest Receipt Lines?') then begin

                        Rec.TestField("Customer No.");
                        Rec.TestField("Amount Recieved");
                        RunBal := Rec."Amount Recieved";

                        RLine.Reset();
                        RLine.SetRange("Header No.", Rec."No.");
                        if RLine.FindFirst() then begin
                            if Confirm('Any Existing Lines will be cleared. Do you want to proceed?') then begin
                                RLine.DeleteAll();
                            end;
                        end;
                        if Rec."Customer Type" = Rec."Customer Type"::Customer then begin

                            Cust.Reset();
                            Cust.SetRange("No.", Rec."Customer No.");
                            if Cust.FindFirst() then begin
                                Rec.TestField(Narration);

                                if RecType.Get(Cust."Customer Posting Group") then begin
                                    RecType."Default Grouping" := Cust."Customer Posting Group";
                                    RecType."Account Type" := RecType."Account Type"::Customer;
                                    RecType.Modify();
                                end;

                                if not RecType.Get(Cust."Customer Posting Group") then begin

                                    RecType.Init();
                                    RecType.Code := Cust."Customer Posting Group";
                                    RecType.Description := Cust."Customer Posting Group";
                                    RecType."Account Type" := RecType."Account Type"::Customer;
                                    RecType."Default Grouping" := Cust."Customer Posting Group";
                                    RecType.Type := RecType.Type::Receipt;
                                    RecType.Insert();

                                end;
                                DedAmt := Rec."Amount Recieved";

                                if RunBal >= DedAmt then begin

                                    RLine.Init();
                                    RLine."Header No." := Rec."No.";
                                    RLine.Validate(Type, Cust."Customer Posting Group");
                                    RLine.Validate("Account No.", Cust."No.");
                                    RLine.Validate(Amount, DedAmt);
                                    RLine.Description := Rec.Narration;
                                    RLine.Insert();
                                    RunBal -= DedAmt;
                                end;
                            end;



                        end;


                        Savings.Reset();
                        Savings.SetRange("Member No.", Rec."Customer No.");
                        Savings.SetFilter(Savings."Product Category", '%1', Savings."Product Category"::"Registration Fee");
                        Savings.SetRange("Balance (LCY)", 0);
                        if Savings.FindFirst() then begin
                            repeat
                                if RecType.Get(Savings."Product Type") then begin
                                    RecType."Default Grouping" := Savings."Customer Posting Group";
                                    RecType."Account Type" := RecType."Account Type"::Savings;
                                    RecType.Modify();
                                end;

                                if not RecType.Get(Savings."Product Type") then begin

                                    RecType.Init();
                                    RecType.Code := Savings."Product Type";
                                    RecType.Description := Savings."Product Name";
                                    RecType."Account Type" := RecType."Account Type"::Savings;
                                    RecType."Default Grouping" := Savings."Customer Posting Group";
                                    RecType.Type := RecType.Type::Receipt;
                                    RecType.Insert();

                                end;
                                ProductSetup.Get(Savings."Product Type");
                                DedAmt := ProductSetup."Mandatory Contribution";

                                if RunBal >= DedAmt then begin

                                    RLine.Init();
                                    RLine."Header No." := Rec."No.";
                                    RLine.Validate(Type, Savings."Product Type");
                                    RLine.Validate("Account No.", Savings."No.");
                                    RLine.Validate(Amount, DedAmt);
                                    RLine.Insert();
                                    RunBal -= DedAmt;
                                end;

                            until Savings.Next = 0;
                        end;


                        if RunBal > 0 then begin

                            Savings.Reset();
                            Savings.SetRange("Member No.", Rec."Customer No.");
                            Savings.SetFilter(Savings."Product Category", '%1', Savings."Product Category"::"Share Capital");
                            Savings.SetRange("Balance (LCY)", 0);
                            if Savings.FindFirst() then begin
                                repeat
                                    if RecType.Get(Savings."Product Type") then begin
                                        RecType."Default Grouping" := Savings."Customer Posting Group";
                                        RecType."Account Type" := RecType."Account Type"::Savings;
                                        RecType.Modify();
                                    end;

                                    if not RecType.Get(Savings."Product Type") then begin

                                        RecType.Init();
                                        RecType.Code := Savings."Product Type";
                                        RecType.Description := Savings."Product Name";
                                        RecType."Account Type" := RecType."Account Type"::Savings;
                                        RecType."Default Grouping" := Savings."Customer Posting Group";
                                        RecType.Type := RecType.Type::Receipt;
                                        RecType.Insert();

                                    end;
                                    ProductSetup.Get(Savings."Product Type");
                                    DedAmt := ProductSetup."Mandatory Contribution";
                                    Savings.CalcFields("Balance (LCY)");
                                    DedAmt -= Savings."Balance (LCY)";
                                    if DedAmt < 0 then
                                        DedAmt := 0;


                                    if DedAmt > RunBal then
                                        DedAmt := RunBal;

                                    if DedAmt > 0 then begin

                                        RLine.Init();
                                        RLine."Header No." := Rec."No.";
                                        RLine.Validate(Type, Savings."Product Type");
                                        RLine.Validate("Account No.", Savings."No.");
                                        RLine.Validate(Amount, DedAmt);
                                        RLine.Insert();
                                        RunBal -= DedAmt;
                                    end;

                                until Savings.Next = 0;
                            end;

                        end;


                        if not RecType.Get('LOANS') THEN begin
                            RecType.Init();
                            RecType.Code := 'LOANS';
                            RecType.Description := 'Loan Repayment';
                            RecType."Account Type" := RecType."Account Type"::Credit;
                            RecType.Type := RecType.Type::Receipt;
                            RecType.Insert();

                        end;

                        if RunBal > 0 then begin
                            Loans.Reset();
                            Loans.SetRange("Member No.", Rec."Customer No.");
                            Loans.SetFilter("Total Outstanding Balance", '>0');
                            Loans.SetAutoCalcFields("Outstanding Appraisal", "Outstanding Insurance", "Outstanding Interest", "Outstanding Penalty", "Outstanding Principal");
                            if Loans.FindFirst() then begin
                                repeat
                                    if RunBal > 0 then begin

                                        IF Loans."Outstanding Penalty" < 0 then
                                            Loans."Outstanding Penalty" := 0;
                                        IF Loans."Outstanding Interest" < 0 then
                                            Loans."Outstanding Interest" := 0;
                                        if Loans."Outstanding Insurance" < 0 then
                                            Loans."Outstanding Insurance" := 0;

                                        ArrearsDate := CalcDate('-1M+CM', Today);
                                        DefAmt := 0;
                                        //saccoActivities.GetDefaultedAmount(Loans."Loan No.", Today, ExpAmt, AmtPaid, DefAmt, DaysDef, ArrearsDate, true);
                                        if DefAmt < 0 then
                                            DefAmt := 0;
                                        DefAmt += SaccoActivities.GetLoanPrincipal(Loans, Today) + Loans."Outstanding Interest" + Loans."Outstanding Penalty" + Loans."Outstanding insurance";

                                        if DefAmt > (Loans."Outstanding Interest" + Loans."Outstanding Principal" + Loans."Outstanding insurance") then
                                            DefAmt := (Loans."Outstanding Interest" + Loans."Outstanding Principal" + Loans."Outstanding insurance");

                                        if DefAmt > RunBal then
                                            DefAmt := RunBal;


                                        IF DefAmt > 0 then begin
                                            RLine.Init();
                                            RLine."Header No." := Rec."No.";
                                            RLine.Validate(Type, 'LOANS');
                                            RLine.Validate("Account No.", Loans."Loan Account");
                                            //RLine."Loan No." := Loans."Loan No.";
                                            RLine.Validate("Loan No.", Loans."Loan No.");
                                            RLine.Validate(Amount, DefAmt);
                                            RLine.Description := 'Loan Repayment';
                                            RLine.Insert();
                                            RunBal -= DefAmt;
                                        END;
                                    end;
                                until Loans.Next = 0;
                            end;
                        End;


                        if RunBal > 0 then begin

                            Savings.Reset();
                            Savings.SetRange("Member No.", Rec."Customer No.");
                            Savings.SetFilter(Savings."Product Category", '%1', Savings."Product Category"::"Deposit Contribution");
                            if Savings.FindFirst() then begin
                                repeat
                                    if RecType.Get(Savings."Product Type") then begin
                                        RecType."Default Grouping" := Savings."Customer Posting Group";
                                        RecType."Account Type" := RecType."Account Type"::Savings;
                                        RecType.Modify();
                                    end;

                                    if not RecType.Get(Savings."Product Type") then begin

                                        RecType.Init();
                                        RecType.Code := Savings."Product Type";
                                        RecType.Description := Savings."Product Name";
                                        RecType."Account Type" := RecType."Account Type"::Savings;
                                        RecType."Default Grouping" := Savings."Customer Posting Group";
                                        RecType.Type := RecType.Type::Receipt;
                                        RecType.Insert();

                                    end;

                                    RLine.Init();
                                    RLine."Header No." := Rec."No.";
                                    RLine.Validate(Type, Savings."Product Type");
                                    RLine.Validate("Account No.", Savings."No.");
                                    RLine.Validate(Amount, RunBal);
                                    RLine.Insert();
                                until Savings.Next = 0;
                            end;
                        end;


                    end;
                end;
            }
            action("Post Receipt")
            {
                ApplicationArea = Basic;
                Image = Post;
                Promoted = true;
                PromotedCategory = Category4;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    DocLine: Record "Document Line";
                begin
                    if Confirm('Are you sure you want to Post this Receipt?') then begin
                        // "Posting Date" := Today;
                        Rec.Modify();
                        //DocLine.Reset;
                        DocLine.SetRange("Header No.", Rec."No.");
                        DocLine.SetRange("Account Type", DocLine."Account Type"::Credit);
                        if DocLine.FindSet() then
                            repeat
                                Docline.TestField("Transaction Type");
                            until DocLine.next = 0;

                        SaccoActivities.PostReceipt(Rec."No.");

                        ReceiptHeader.Reset;
                        ReceiptHeader.SetRange("No.", Rec."No.");
                        if ReceiptHeader.FindFirst then
                            Report.Run(Report::Receipt, true, false, ReceiptHeader);
                    end;
                end;
            }


            action("Revised Member Statement")
            {
                ApplicationArea = Basic;
                Image = Customer;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;

                trigger OnAction()
                var
                    Members: Record Members;
                begin
                    Members.Reset;
                    Members.SetRange("No.", Rec."Customer No.");
                    if Members.FindFirst then begin
                        if Rec."Customer Type" = Rec."Customer Type"::Member then
                            Report.Run(Report::"Revised Member Statement", true, false, Members);

                    end;
                end;
            }
            action("Member Statement")
            {
                ApplicationArea = Basic;
                Image = StyleSheet;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;

                trigger OnAction()
                var
                    Members: Record Members;
                begin
                    Members.Reset;
                    Members.SetRange("No.", Rec."Customer No.");
                    if Members.FindFirst then
                        Report.Run(Report::"Detailed Member Statement", true, false, Members);
                end;
            }
            action("Receipt")
            {
                ApplicationArea = Basic;
                Image = Receipt;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;

                trigger OnAction()
                var
                    Members: Record Members;
                begin

                    ReceiptHeader.Reset;
                    ReceiptHeader.SetRange("No.", Rec."No.");
                    if ReceiptHeader.FindFirst then
                        Report.Run(Report::Receipt, true, false, ReceiptHeader);
                end;
            }
            action(OldPrint)
            {
                ApplicationArea = Basic;
                Image = Print;
                Promoted = true;
                PromotedCategory = Category7;
                PromotedIsBig = true;
                Visible = false;
                Enabled = false;

                trigger OnAction()
                begin
                    Rec.TestField(Posted, true);

                    ReceiptHeader.Reset;
                    ReceiptHeader.SetRange("No.", Rec."No.");
                    if ReceiptHeader.FindFirst then begin

                        if Rec."Customer Type" = Rec."Customer Type"::Member then
                            Report.Run(50318, true, false, ReceiptHeader);//52188618
                        if Rec."Customer Type" = Rec."Customer Type"::Customer then
                            Report.Run(50017, true, false, ReceiptHeader);//52188442

                    end;
                end;
            }
            action(Print)
            {
                ApplicationArea = Basic;
                Image = Print;
                Promoted = true;
                PromotedCategory = Category7;
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    Rec.TestField(Posted, true);

                    ReceiptHeader.Reset;
                    ReceiptHeader.SetRange("No.", Rec."No.");
                    if ReceiptHeader.FindFirst then begin

                        ReceiptHeader.Reset;
                        ReceiptHeader.SetRange("No.", Rec."No.");
                        if ReceiptHeader.FindFirst then
                            Report.Run(Report::Receipt, true, false, ReceiptHeader);

                    end;
                end;
            }
            action("Send Notification")
            {
                ApplicationArea = Basic;
                Image = Email;
                Promoted = true;
                PromotedCategory = category6;
                //The property 'PromotedCategory' can only be set if the property 'Promoted' is set to 'true'
                //PromotedCategory = Category4;

                trigger OnAction()
                begin
                    if Confirm('Are you sure you want to Send Notification to this member?') then begin
                        Rec.TestField(Posted, true);
                        SaccoActivities.SendReceiptNotifications(Rec."No.");
                    end;
                end;
            }
        }
    }
    trigger OnOpenPage()
    begin
        if (Rec."Received From" = '') And (Rec."No." <> '') then begin
            Rec."Received From" := Rec."Member Name";
            Rec.Modify();
        end;

    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Rec."Customer Type" := Rec."Customer Type"::Member;
    end;

    var
        SaccoActivities: Codeunit "Sacco Activities";
        ReceiptHeader: Record "Receipt Header";
        SlipMandatory: Boolean;
}

