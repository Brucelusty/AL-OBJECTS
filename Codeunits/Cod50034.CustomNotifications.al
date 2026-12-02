codeunit 50034 "Custom Notifications"
{
    trigger OnRun()
    begin

    end;

    var
        MyNotification: Notification;
        Msg: Text;
        DMsg: Text;
        DDay: Integer;
        StatementNo: Integer;
        Mail: Codeunit Mail;
        MemberActivities: Codeunit "Member Activities";
        Heading: Text[30];
        SalutationTxt: Text[50];
        Receiver: list of [Text];
        RegardsTxt: Text[30];
        BodyTxt: Text;
        Notice: Integer;
    //FilePath: Text[50];

    local procedure ShowNotification()
    var
        NotificationMessage: Label 'Your Notification Message.';
    begin
        MyNotification.Scope := NotificationScope::LocalScope;
        MyNotification.Message := NotificationMessage;
        MyNotification.Send();
    end;

    Procedure GetLeaveBalanceNotifications()
    var
        HREmp: Record Employee;
        Msg: Text;
        Bal: Decimal;
        UserSetup: Record "User Setup";
        LeaveBalance: Integer;
    begin
        Bal := 15;
        UserSetup.Reset();
        UserSetup.SetFilter("User ID", UserId);
        if UserSetup.FindFirst() then begin

            HREmp.Reset();
            HREmp.SetRange("User ID", UserId);
            if HREmp.FindFirst() then begin
                LeaveBalance := HREmp.GetLeaveBalance(HREmp."No.", 'Annual', Today);

                if LeaveBalance >= Bal then begin

                    Msg := 'Your Leave Balance is: ' + Format(LeaveBalance) + ' Please schedule your well-deserved leave in the next 30 days';

                    MyNotification.Scope := NotificationScope::LocalScope;
                    MyNotification.Message := Msg;

                    MyNotification.Send();
                    Message(Msg);
                end;
            end;
        end;

    end;

    Procedure MemberExitNotices()
    var
        MExt: Record "Member Exit Notice";
        ExitE: Record "Member Exit";
        Msg: Text;
    begin
        MExt.Reset();
        MExt.SetFilter("Maturity Date", '<=Today');
        MExt.SetRange("Entered By", UserId);
        if MExt.FindFirst() then begin
            //check if processed
            ExitE.Reset();
            ExitE.SetRange("Notice No.", MExt."No.");
            ExitE.SetRange(Posted, false);
            if ExitE.FindFirst() then begin
                Msg := 'Member Exit Notice No ' + MExt."No." + ' for Member No. ' + MExt."Member No." + ' Has matured.';
                MyNotification.Scope := NotificationScope::LocalScope;
                MyNotification.Message := Msg;

                MyNotification.Send();
                Message(Msg);
            end;

        end;


    end;


    procedure GetApprovalsNotification()
    var
        ApprovalEntry: Record "Approval Entry";
        Msg: Text;
        CustomApprover: Code[200];
        WUserGroup: Record "Workflow User Group";
        WUserGroupMember: Record "Workflow User Group Member";
    begin

        CustomApprover := UserId;
        WUserGroupMember.Reset();
        WUserGroupMember.SetRange("User Name", UserId);
        if WUserGroupMember.FindSet() then
            repeat
                CustomApprover += '|' + WUserGroupMember."Workflow User Group Code";
            until WUserGroupMember.Next() = 0;


        ApprovalEntry.RESET;
        ApprovalEntry.SetFilter("Approver ID", CustomApprover);
        ApprovalEntry.SETRANGE(Status, ApprovalEntry.Status::Open);
        IF ApprovalEntry.FIND('-') THEN BEGIN
            REPEAT

                Msg := 'Approval Requests FYA: ' + FORMAT(ApprovalEntry."Custom Document Type") + ': ' + ApprovalEntry."Document No." + ' From ' + ApprovalEntry."Sender ID";

                //Message(Msg);
                MyNotification.Scope := NotificationScope::LocalScope;
                MyNotification.Message := Msg;

                MyNotification.Send();

            UNTIL ApprovalEntry.NEXT = 0;
        END;
    end;



    procedure GetFileMovementNotifications()
    var
        ApprovalEntry: Record "Approval Entry";
        Msg: Text;
        FileMsg: Text;
        SupMsg: Text;
        SupFileMsg: Text;
        UserFileMsg: Text;
#pragma warning disable AL0432
        WUserGroup: Record "User Group";
#pragma warning restore AL0432
#pragma warning disable AL0432
        WUserGroupMember: Record "User Group Member";
#pragma warning restore AL0432
        Log: Record "File Movement Log";
        UName: Text;
        Pos: integer;
        UserSetup: Record "User Setup";
    begin

        FileMsg := '';
        UserFileMsg := '';
        SupFileMsg := '';
        UserSetup.Reset();
        UserSetup.SetRange("File Movement Admin", true);
        UserSetup.SetFilter("File Movement Group", '<>%1', '');
        if UserSetup.FindFirst() then begin
            Log.Reset();
            Log.SetRange(Returned, false);

            Log.SetRange("Date Returned", 0D);
            Log.SetRange(Deceased, false);
            Log.SetFilter("Current Location", '<>%1', UserSetup."File Movement Group");
            Log.SetFilter("Expected Return Date", '<%1', Today);
            if Log.FindFirst() then begin
                repeat


                    UName := Log."Current User";
                    Pos := 0;
                    Pos := StrPos(Log."Current User", '\');
                    if Pos > 1 then begin
                        UName := CopyStr(Log."Current User", Pos + 1, StrLen(Log."Current User"));
                    end;

                    FileMsg += '\- ' + UName + ': File No.: ' + Log."Member No.";
                    if WUserGroup.Get(Log."Current Location") then begin
#pragma warning disable AL0432
                        if WUserGroup.Supervisor = UserId then begin
#pragma warning restore AL0432
                            SupFileMsg += '\- ' + UName + ': File No.: ' + Log."Member No.";
                        end;
                    end;
                    if log."Current User" = UserId then begin
                        UserFileMsg += '\- File No.: ' + Log."Member No.";
                    end;

                until Log.Next() = 0;
            end;
        end;


        if FileMsg <> '' then begin
            UserSetup.Reset();
            UserSetup.SetRange("File Movement Admin", true);
            UserSetup.SetFilter("User ID", UserId);
            if UserSetup.FindFirst() then begin
                Msg := 'The following Users need to return the listed files back to Registry: ' + FileMsg;
                //Message(Msg);
                MyNotification.Scope := NotificationScope::LocalScope;
                MyNotification.Message := Msg;

                MyNotification.Send();
                Message(Msg);
            end;
        end;

        if SupFileMsg <> '' then begin
            Msg := 'The following Users need to return the listed files back to Registry: ' + SupFileMsg;
            //Message(Msg);
            MyNotification.Scope := NotificationScope::LocalScope;
            MyNotification.Message := Msg;

            MyNotification.Send();
            Message(Msg);
        end;



        if UserFileMsg <> '' then begin
            Msg := 'You need to return the listed files back to Registry: ' + UserFileMsg;
            //Message(Msg);
            MyNotification.Scope := NotificationScope::LocalScope;
            MyNotification.Message := Msg;

            MyNotification.Send();
            Message(Msg);
        end;
    end;

    // Define the function that sends a notification to a user
    // The function takes a user ID and a message as input, and returns void

    //[Scope('OnPrem')]
    procedure SendNotification(userId: Guid; message: Text)
    var
        notification: Notification;
    begin
        // Create a new Notification object and set its properties
        /*notification.Init;
        notification.Subject := 'New Notification';
        notification.Message := message;
        notification.ActionLink := '';
        notification.Sender := 'My App';*/

        // Add the user ID to the recipient list and send the notification
        /*notification.AddRecipient(userId);
        notification.Send;*/
    end;


    procedure GenerateDefaulterNotices(LoanNo: Code[20])
    var
        Loans: Record Loans;
        LedgerEntries: Record "Credit Ledger Entry";
        IssuedDate: Date;
        LastPayDate: Date;
        Member: Record Members;
        MemberActivities: Codeunit "Member Activities";
        LDefaulter: Record "Loans Defaulter Notices";
        Source: Enum "SMS Source Enum";
        FullString: Text[130];
        String: Text[50];
        GuarantorNotificationsms: Code[20];
        SasraLoans: Record "Sasra Categorization";
        ExpectedAmt: Decimal;
        AmtPaid: Decimal;
        DefAmount: Decimal;
        DaysInArrear: Integer;
        ArrearsDate: Date;
        AsAt: Date;
        MDef: Integer;
        ReceiverList: List of [text];
        SaccoActivities: Codeunit "Sacco Activities";
        GracePeriod: DateFormula;
    begin
        DDay := 0;
        SasraLoans.Reset();
        SasraLoans.SetRange("Loan No.", LoanNo);
        if SasraLoans.FindFirst() then
            DDay := SasraLoans."Days in Arrears";

        if DDay > 0 then begin
            StatementNo := 0;
            DMsg := '';
            Heading := '';
            ExpectedAmt := 0;
            AmtPaid := 0;
            DefAmount := 0;
            DaysInArrear := 0;
            ArrearsDate := 0D;
            MDef := 0;

            SaccoActivities.GetDefaultedAmount(LoanNo, Today, ExpectedAmt, AmtPaid, DefAmount, DaysInArrear, ArrearsDate, false, GracePeriod);

            if Loans.Get(LoanNo) then begin
                    case true of
                        (DDay >= 30) and (DDay < 104):
                            begin
                                DMsg := 'Dear %1, your %2 repayment of Ksh %3 is OVERDUE. Make IMMEDIATE PAYMENT to avoid further accruals. Paybill 836700, Account No: Member No, or call 0793690065.';
                                StatementNo := 50066;
                                Heading := 'DEFAULTER NOTICE-1';
                                Notice := 1;
                            end;
                        (DDay >= 104) and (DDay < 111):
                            begin
                                //send second defaulter notice
                                DMsg := 'Your %2 repayment of Ksh %3 is OVERDUE. Make IMMEDIATE PAYMENTS to avoid attaching to Guarantors.TO PAY DIAL *882# OR *645# GO TO OPTION 3 (LOANS) THEN OPTION 2 (LOAN REPAYMENT) AND FOLLOW PROMPTS.';
                                StatementNo := 50068;
                                Heading := 'DEFAULTER NOTICE-2';
                                Notice := 2;
                            end;
                        (DDay >= 111) and (DDay < 118):
                            begin
                                //send 3rd defaulter notice
                                DMsg := 'Your %2 repayment of Ksh %3 is IN DEFAULT. WE ARE ATTACHING ACCRUALS TO YOUR GUARANTORS IMMEDIATLY WITHOUT FUTHER NOTICE.TO PAY DIAL *882# OR *645# GO TO OPTION 3 (LOANS) THEN OPTION 2 (LOAN REPAYMENT) AND FOLLOW PROMPTS.';
                                StatementNo := 50068;
                                Heading := 'DEFAULTER NOTICE-3';
                                Notice := 3;
                            end;
                        (DDay >= 118):
                            begin
                                //send 3rd defaulter notice
                                DMsg := 'Your %2 repayment of Ksh %3 is IN DEFAULT. WE ARE ATTACHING ACCRUALS TO YOUR GUARANTORS IMMEDIATLY WITHOUT FUTHER NOTICE.TO PAY DIAL *882# OR *645# GO TO OPTION 3 (LOANS) THEN OPTION 2 (LOAN REPAYMENT) AND FOLLOW PROMPTS.';
                                StatementNo := 50331;
                                Heading := 'DEPOSIT RECOVERY LETTER';
                                Notice := 4;
                            end;

                    end;


                    LDefaulter.Reset();
                    LDefaulter.SetRange(LDefaulter."Loan No", Loans."Loan No.");
                    LDefaulter.SetRange(LDefaulter.Notice, Notice);
                    if (NOT LDefaulter.FindFirst()) and (DDay <> 0) and (Notice <> 0) and (StatementNo <> 0) then begin

                        Member.Reset;
                        Member.SetRange(Member."No.", Loans."Member No.");
                        if Member.Find('-') then begin
                            if Member."Mobile Phone No." <> '' then begin

                                FullString := ConvertStr(Member.Name, ' ', ',');

                                String := SelectStr(1, FullString);

                                SalutationTxt := 'Dear' + ' ' + String + ',';

                                RegardsTxt := 'Kind Regards';

                                Clear(Receiver);
                                Receiver.Add(Member."E-Mail");


                                Msg := STRSUBSTNO(DMsg, String, Loans."Loan Product Type Name", FORMAT(Loans.Repayment), Format(Today));

                                MemberActivities.SendSms(Source::"Loan Bill Due", Member."Mobile Phone No.", Msg, Member."No.", Loans."Loan No.", false, false);
                                if Notice = 3 then
                                    GuarantorNotificationsms(Loans."Loan No.");

                                //AddSMSChargeFee(Member."No.");

                                GenerateDefaulterNotice(Loans.RecordId, 'DEFAULTER NOTICE', Loans);

                                InIt(Member."No.", Loans."Loan No.", Loans."Loan Product Type", Notice);
                            end;
                        end;
                    end;
            end;

        end;
    end;

    procedure AddSMSChargeFee(MembrNo: Code[50])
    var
        DefaulterSMSCharge: Decimal;
        ChargeAcc: Code[50];
        SMSCharges: Record "Sms Charges";
        SAcc: Record "Savings Accounts";
        DebitAcc: code[60];
        SActv: Codeunit "Sacco Activities";
        AcctType: Enum "Gen. Journal Account Type";
        BalAcctType: Enum "Gen. Journal Account Type";
        TransType: Enum "Transaction Type Enum";
        SMSSource: Enum "SMS Source Enum";
        JTemplate: Code[10];
        JBatch: Code[10];
        UserSetup: record "User Setup";
        DActivity2: Code[20];
        DBranch2: Code[20];
        DocNo: Text;
        MA: Codeunit "Member Activities";
        RunBal: Decimal;

    begin
        DefaulterSMSCharge := 0;
        SMSCharges.Reset;
        SMSCharges.SetRange(Source, SMSCharges.Source::"Loan defaulted");
        if SMSCharges.FindFirst then begin
            DefaulterSMSCharge := SMSCharges."Charge Amount";


            //Get Member Fosa Acc to Debit SMS amount
            SAcc.Reset();
            SAcc.SetRange("Member No.", MembrNo);
            SAcc.SetRange("Product Category", SAcc."Product Category"::"Ordinary Savings");
            if SAcc.FindFirst() then DebitAcc := SAcc."No.";
            RunBal := MA.GetAccountBalance(DebitAcc);
            if RunBal < DefaulterSMSCharge then exit;


            UserSetup.Get(UserId);
            UserSetup.TestField("CashRec Journal Template");
            UserSetup.TestField("CashRec Journal Batch");

            DActivity2 := UserSetup."Global Dimension 1 Code";
            DBranch2 := UserSetup."Global Dimension 2 Code";
            Jtemplate := UserSetup."CashRec Journal Template";
            JBatch := UserSetup."CashRec Journal Batch";
            DocNo := StrSubstNo(MembrNo + '-' + Format(Today));

            SActv.JournalInit(JTemplate, JBatch);
            SActv.JournalInsert(

                JTemplate,
                JBatch,
                DocNo,
                Today,
                AcctType::Savings,
                DebitAcc,
                'Defaulter SMS Charge',
                Balaccttype::"G/L Account",
                SMScharges."Charge G/L Account",
                SMScharges."Charge Amount",
                '',
                '',
                TransType::" ",
                DActivity2,
                DBranch2,
                true
            );
            SActv.JournalPost(JTemplate, JBatch);


        end;




    end;

    procedure GenerateDefaulterNotice(TheRecordID: RecordID; AttachmentName: Text; LRec: Record Loans)
    var
        RecRef: RecordRef;
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
        EmptyRequestPageParams: Text;
        FileName: Text;
        DocumentAtt: Record "Document Attachment";
        CCRecipients: List of [Text];
        BCCRecipients: List of [Text];
        LSecurity: Record "Loan Security";
        Member: Record Members;
    begin
        // Build RecordRef from RecordId
        RecRef.Open(TheRecordID.TableNo);
        RecRef.Get(TheRecordID);
        RecRef.SetRecFilter();

        // Build CC list
        LSecurity.Reset();
        LSecurity.SetRange("Loan No.", LRec."Loan No.");
        LSecurity.SetRange(Substituted, false);
        if LSecurity.FindSet() then
            repeat
                if Member.Get(LSecurity."Member No") then
                    if Member."E-Mail" <> '' then
                        CCRecipients.Add(Member."E-Mail");
            until LSecurity.Next() = 0;

        // File name for attachment/email
        if AttachmentName <> '' then
            FileName := AttachmentName
        else
            FileName := Format(LRec."Member No.") + '-DefaulterNotice.pdf';

        // Create PDF in memory instead of writing to C:\...
        TempBlob.CreateOutStream(OutStr);

        // Cloud-safe replacement for REPORT.SAVEASPDF
        Report.SaveAs(StatementNo, EmptyRequestPageParams, ReportFormat::Pdf, OutStr, RecRef);

        // Optional: save the generated PDF as Document Attachment on the source record
        TempBlob.CreateInStream(InStr);
        DocumentAtt.SaveAttachmentFromStream(InStr, RecRef, FileName);

        // Recreate InStream because streams are consumed when read
        TempBlob.CreateInStream(InStr);

        // IMPORTANT:
        // Your SendEmailCCNotification must also be changed to accept an InStream or Temp Blob.
        // Do not pass a server file path in cloud.
        MemberActivities.SendEmailCCNotificationStream(
            Heading,
            SalutationTxt,
            Msg,
            RegardsTxt,
            Receiver,
            FileName,
            InStr,
            CCRecipients,
            BCCRecipients
        );
    end;

    local procedure InIt(MemberNo: Code[20]; LoanNo: Code[20]; LNType: code[10]; Notice: Integer)
    LDefaulter: Record "Loans Defaulter Notices";
    begin
        LDefaulter.Init();
        LDefaulter."Member No" := MemberNo;
        LDefaulter."Loan No" := LoanNo;
        LDefaulter."Loan Product" := LNType;
        LDefaulter.Notice := Notice;
        LDefaulter.Days := DDay;
        LDefaulter.Sent := true;
        LDefaulter."Date Sent" := Today;
        LDefaulter.Insert(true);
    end;

    local procedure GuarantorNotificationsms(LoanNo: Code[20])
    var
        Guarantors: Record "Loan Security";
        Source: Enum "SMS Source Enum";
        SMS: Codeunit "Member Activities";
        Msg: Label 'Dear %1, This is to notify you have guaranteed a %2 for %3 which is in default. If the loan remains unpaid, it shall be recovered from your deposits. For further clarification, contact 0793690065.';
        Member: Record Members;
        DefMsg: Text;
    begin
        Guarantors.Reset();
        Guarantors.SetRange("Loan No.", LoanNo);
        Guarantors.SetRange(Substituted, false);
        if Guarantors.FindFirst() then begin

            repeat
                if Member.get(Guarantors."Member No") then begin
                    DefMsg := STRSUBSTNO(Msg, Guarantors.Name, Guarantors."Loan Type", Guarantors."Loanee Name");
                    SMS.SendSms(Source::"Loan Bill Due", Member."Mobile Phone No.", DefMsg, Member."No.", LoanNo, false, false);
                end;
            until Guarantors.Next() = 0;

        end;


    end;


}
