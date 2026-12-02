Codeunit 50024 "Sky Transactions"
{

    trigger OnRun()
    begin
    end;

    local procedure "***************SKY*************"()
    begin
    end;


    procedure JournalInsert(Jtemplate: Code[20]; JBatch: Code[20]; DocNo: Code[20]; PDate: Date; AcctType: Enum "Gen. Journal Account Type"; AcctNo: Code[20]; Desc: Text[150]; BalAcctType: Enum "Gen. Journal Account Type"; BalAcctNo: Code[20]; Amt: Decimal; ExtDocNo: Code[20]; Loan: Code[20]; TransType: Enum "Transaction Type Enum"; Dim1: Code[20]; Dim2: Code[20]; SystemCreated: Boolean; ClientName: Text)
    var
        LineNo: Integer;
        GenJournalLine: Record "Gen. Journal Line";
    begin

        GenJournalLine.Reset;
        GenJournalLine.SetRange("Journal Template Name", Jtemplate);
        GenJournalLine.SetRange("Journal Batch Name", JBatch);
        LineNo := GenJournalLine.Count;

        LineNo += 1;


        GenJournalLine.Init;
        GenJournalLine."Journal Template Name" := Jtemplate;
        GenJournalLine."Journal Batch Name" := JBatch;
        GenJournalLine."Line No." := LineNo;
        GenJournalLine."Document No." := DocNo;
        GenJournalLine."Posting Date" := PDate;
        GenJournalLine."Account Type" := AcctType;
        GenJournalLine."Account No." := AcctNo;
        GenJournalLine.Validate(GenJournalLine."Account No.");
        GenJournalLine.Description := CopyStr(Desc, 1, 50);
        GenJournalLine."Bal. Account Type" := BalAcctType;
        GenJournalLine."Bal. Account No." := BalAcctNo;
        GenJournalLine.Validate(GenJournalLine."Bal. Account No.");
        GenJournalLine.Amount := Amt;
        GenJournalLine.Validate(GenJournalLine.Amount);
        GenJournalLine."External Document No." := ExtDocNo;
        GenJournalLine."Loan No." := Loan;
        GenJournalLine."Transaction Type" := TransType;
        GenJournalLine."Shortcut Dimension 1 Code" := Dim1;
        GenJournalLine."Shortcut Dimension 2 Code" := Dim2;
        GenJournalLine.Validate(GenJournalLine."Shortcut Dimension 1 Code");
        GenJournalLine.Validate(GenJournalLine."Shortcut Dimension 2 Code");
        GenJournalLine."System-Created Entry" := true;
        //GenJournalLine."Client Name" := ClientName;

        //MESSAGE('%1',GenJournalLine);
        if GenJournalLine.Amount <> 0 then
            GenJournalLine.Insert;
    end;


    procedure PostJournal(JTemplate: Code[10]; JBatch: Code[10])
    var
        GenJournalLine: Record "Gen. Journal Line";
        SActivities: Codeunit "Sacco Activities";
    begin

        //Post New
        GenJournalLine.Reset;
        GenJournalLine.SetRange("Journal Template Name", JTemplate);
        GenJournalLine.SetRange("Journal Batch Name", JBatch);
        if GenJournalLine.Find('-') then begin
            Codeunit.Run(Codeunit::"Gen. Jnl.-Post New", GenJournalLine);
        end;
        //Post New
    end;


    procedure InitJournal(JTemplate: Code[10]; JBatch: Code[10])
    var
        GenJournalLine: Record "Gen. Journal Line";
    begin

        GenJournalLine.Reset;
        GenJournalLine.SetRange("Journal Template Name", JTemplate);
        GenJournalLine.SetRange("Journal Batch Name", JBatch);
        if GenJournalLine.Find('-') then begin
            GenJournalLine.DeleteAll;
        end;
    end;


    procedure JournalCount(JTemplate: Code[10]; JBatch: Code[10]): Integer
    var
        GenJournalLine: Record "Gen. Journal Line";
    begin

        GenJournalLine.Reset;
        GenJournalLine.SetRange("Journal Template Name", JTemplate);
        GenJournalLine.SetRange("Journal Batch Name", JBatch);
        if GenJournalLine.Find('-') then begin
            exit(GenJournalLine.Count);
        end;

        exit(0);
    end;


    procedure CheckPayrollPermission()
    var
    //StatusChangePermisions: Record UnknownRecord39004279;
    begin

        /*
        StatusChangePermisions.RESET;
        StatusChangePermisions.SETRANGE(StatusChangePermisions."User ID",USERID);
        StatusChangePermisions.SETRANGE(StatusChangePermisions.Permission,StatusChangePermisions.Permission::Payroll);
        IF NOT StatusChangePermisions.FINDFIRST THEN BEGIN
            ERROR('You do not have permission to view payroll data');
        END;
         */

    end;
}

