
Page 50195 "Loan Interest Buffer"
{
    ApplicationArea = Basic;
    DeleteAllowed = false;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    PageType = List;
    SourceTable = "Loan Interest Buffer";
    SourceTableView = where(Posted = const(false));
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(LoanNo; Rec."Loan No.")
                {
                    ApplicationArea = Basic;
                }
                field(LoanProducttype; Rec."Loan Product type")
                {
                    ApplicationArea = Basic;
                }
                field(IssuedDate; Rec."Issued Date")
                {
                    ApplicationArea = Basic;
                }
                field(AnnualInterest; Rec."Annual Interest %")
                {
                    ApplicationArea = Basic;
                }
                field(PostingDate; Rec."Posting Date")
                {
                    ApplicationArea = Basic;
                }
                field(AccountNo; Rec."Account No")
                {
                    ApplicationArea = Basic;
                }
                field(EmployerCode; Rec."Employer Code")
                {
                    ApplicationArea = Basic;
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = Basic;
                }
                field(AccountType; Rec."Account Type")
                {
                    ApplicationArea = Basic;
                }
                field(InterestDate; Rec."Interest Date")
                {
                    ApplicationArea = Basic;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = Basic;
                }
                field(InterestAmount; Rec."Interest Amount")
                {
                    ApplicationArea = Basic;
                }
                field(UserID; Rec."User ID")
                {
                    ApplicationArea = Basic;
                }
                field(BalAccountType; Rec."Bal. Account Type")
                {
                    ApplicationArea = Basic;
                }
                field(BalAccountNo; Rec."Bal. Account No.")
                {
                    ApplicationArea = Basic;
                }
                field(GlobalDimension1Code; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = Basic;
                }
                field(GlobalDimension2Code; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = Basic;
                }
                field(OutstandingInterest; Rec."Outstanding Interest")
                {
                    ApplicationArea = Basic;
                }
                field(OutstandingBalance; Rec."Outstanding Balance")
                {
                    ApplicationArea = Basic;
                }
                field(Blocked; Rec.Blocked)
                {
                    ApplicationArea = Basic;
                }
                field(Posted; Rec.Posted)
                {
                    ApplicationArea = Basic;
                }
                field(Reversed; Rec.Reversed)
                {
                    ApplicationArea = Basic;
                }
                field(Source; Rec.Source)
                {
                    ApplicationArea = Basic;
                }
            }
        }
    }

    actions
    {
        area(processing)
        {
            action("Generate Loan Interest")
            {
                ApplicationArea = Basic;
                Image = GetEntries;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                RunObject = Report "Generate Loan Interest";
            }
            action("Generate Loan Insurance")
            {
                ApplicationArea = Basic;
                Image = GetEntries;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                RunObject = Report "Generate Loan Insurance";
            }
            action("Post")
            {
                ApplicationArea = Basic;
                Image = Post;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    SUSBuffer: Record "Suspend Interest Accounts";
                begin
                    if Confirm('Are you sure you want to Post Generated Interest') then begin
                        UserSetup.Get(UserId);
                        UserSetup.TestField("General Journal Template");
                        UserSetup.TestField("General Journal Batch");

                        JTemplate := UserSetup."General Journal Template";
                        JBatch := UserSetup."General Journal Batch";

                        SaccoActivities.JournalInit(JTemplate, JBatch);
                        IntBuffer.Reset;
                        IntBuffer.SetRange(Posted, false);
                        if IntBuffer.FindFirst then begin
                            if Confirm(Format(IntBuffer.Count) + ' line(s) will be posted. Continue?') then
                                repeat

                                    if IntBuffer.Source = IntBuffer.Source::Insurance then
                                        TransType := TransType::"Insurance Due"
                                    else
                                        TransType := TransType::"Interest Due";

                                    SaccoActivities.JournalInsert(
                                        JTemplate,
                                        JBatch,
                                        IntBuffer."Loan No.",
                                        IntBuffer."Posting Date",
                                        Accttype::Credit,
                                        IntBuffer."Account No",
                                        IntBuffer.Description,
                                        IntBuffer."Bal. Account Type",
                                        IntBuffer."Bal. Account No.",
                                        IntBuffer."Interest Amount",
                                        ExtDocNo,
                                        IntBuffer."Loan No.",
                                        Transtype,
                                        IntBuffer."Global Dimension 1 Code",
                                        IntBuffer."Global Dimension 2 Code",
                                        true
                                        );

                                    IntBuffer.Posted := true;
                                    IntBuffer.Modify;

                                    SaccoActivities.JournalPost(JTemplate, JBatch);
                                until IntBuffer.Next = 0;

                        end;


                        SUSBuffer.Reset;
                        SUSBuffer.SetRange(Posted, false);
                        if SUSBuffer.FindFirst then begin
                            if Confirm(Format(SUSBuffer.Count) + ' line(s) will be posted. Continue?') then
                                repeat

                                    SaccoActivities.JournalInsert(
                                        JTemplate,
                                        JBatch,
                                        SUSBuffer."Loan No.",
                                        SUSBuffer."Interest Date",
                                        Accttype::Credit,
                                        SUSBuffer."Account No.",
                                        SUSBuffer."Loan No.",
                                        Accttype::"G/L Account",
                                        '14901',
                                        // SUSBuffer."Suspended Account No.",
                                        SUSBuffer."Interest Amount",
                                        ExtDocNo,
                                        SUSBuffer."Loan No.",
                                        Transtype::"Interest Due",
                                        SUSBuffer."Global Dimension 1 Code",
                                        SUSBuffer."Global Dimension 2 Code",
                                        true
                                        );

                                    SUSBuffer.Posted := true;
                                    SUSBuffer."Suspended Account No." := '14901';
                                    SUSBuffer.Modify;

                                    SaccoActivities.JournalPost(JTemplate, JBatch);
                                until SUSBuffer.Next = 0;

                        end;
                    end;
                end;
            }
            action("Clear Unposted Interest")
            {
                ApplicationArea = Basic;

                trigger OnAction()
                var
                    susBuffer: Record "Suspend Interest Accounts";
                begin
                    if Confirm('Are you sure you want to Clear Unposted Interest') then begin
                        UserSetup.Get(UserId);
                        UserSetup.TestField("General Journal Template");
                        UserSetup.TestField("General Journal Batch");

                        JTemplate := UserSetup."General Journal Template";
                        JBatch := UserSetup."General Journal Batch";


                        IntBuffer.Reset;
                        IntBuffer.SetRange(Posted, false);
                        if IntBuffer.FindFirst then begin
                            IntBuffer.DeleteAll;
                        end;

                        susBuffer.Reset;
                        susBuffer.SetRange(Posted, false);
                        if susBuffer.FindFirst then begin
                            susBuffer.DeleteAll;
                        end;


                    end;
                end;
            }
            action("Generate Manual Interest")
            {
                ApplicationArea = Basic;
                RunObject = Report "Generate Manual Interest";
            }
            action("Suspended Interest")
            {
                ApplicationArea = Basic;
                RunObject = page "Loans Suspended Interest";
            }
        }
    }

    var
        IntBuffer: Record "Loan Interest Buffer";
        SaccoActivities: Codeunit "Sacco Activities";
        UserSetup: Record "User Setup";
        JTemplate: Code[10];
        JBatch: Code[10];
        AcctType: Enum "Gen. Journal Account Type";
        BalAcctType: Enum "Gen. Journal Account Type";
        ExtDocNo: Code[20];
        TransType: Enum "Transaction Type Enum";
}

