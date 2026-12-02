namespace Masterways.Masterways;

page 50520 "Processed Checkoff Header"

{
    ApplicationArea = All;
    Caption = 'Processed Checkoff Header';
    PageType = Card;
    SourceTable = "Checkoff Header-Distributed";
    DeleteAllowed = false;
    Editable = false;
    InsertAllowed = false;

    SourceTableView = WHERE(Posted = filter(true));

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
            action("Import Checkoff Distributed")
            {
                Caption = 'Import Checkoff';
                Image = Import;
                Promoted = true;

                PromotedCategory = Process;
                PromotedOnly = true;
                RunObject = XMLport "Import Checkoff Distributed2";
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
        ActionEnabled: Boolean;
        XMLCheckOff: XMLport "Import Checkoff Distributed2";
        Window: Dialog;
        TotalCount: Integer;
        Counter: Integer;
        Percentage: Integer;
        LoansRec: Record Loans;

        TransType: Enum "Transaction Type Enum";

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


    local procedure FnInitiateProgressBar()
    begin
    end;

    local procedure FnUpdateProgressBar()
    begin
        Percentage := (ROUND(Counter / TotalCount * 10000, 1));
        Counter := Counter + 1;
        Window.UPDATE(1, Percentage);
    end;
}
