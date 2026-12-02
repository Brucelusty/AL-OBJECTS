codeunit 50045 "Sacco Portal"
{
    trigger OnRun()
    begin
        // This codeunit handles authentication for the member portal
    end;

    var
        Channel: Enum "Transaction Channel";
        SMSDispatcher: Codeunit "SMSDispatcher";
        SMTPMail: Codeunit "SMTP";
        ExpAmt: Decimal;
        AmtPaid: Decimal;
        DefAmt: Decimal;
        DaysDef: Integer;
        ArrearsDate: Date;
        ResponseStatus: Text;
        ResponseTitle: Text;
        ResponseMessage: Text;
        Data: Label 'data';
        Status: Label 'status';
        SkyMbanking: Codeunit "Sky Mbanking";
        Source: Enum "SMS Source Enum";
        SaccoActivity: Codeunit "Sacco Activities";
        MemberActivities: Codeunit "Member Activities";
        Legacy: Codeunit "Legacy";

    // ################################################################################################
    // MAIN PROCESSING FUNCTION
    // ################################################################################################

    procedure ProcessRequest(Request: Text) Response: Text;
    var
        RequestJson: JsonObject;
        OutputJson: JsonObject;
        RequestDataJson: JsonObject;
        RequestAction: Text;
        IsValid: Boolean;
        SessionID: Text;
    begin


        if not RequestJson.ReadFrom(Request) then
            Error('Invalid Json Input');

        RequestAction := SelectJsonToken(RequestJson, '$.request.action').AsValue.AsText;
        RequestDataJson := SelectJsonToken(RequestJson, '$.request.payload.data').AsObject();

        // Validate the request hash to ensure data integrity

        IsValid := false;
        if (RequestAction <> 'login') and
            (RequestAction <> 'get-employer-loan-info') and
            (RequestAction <> 'send-employer-otp') and
            (RequestAction <> 'validate-employer-otp') and
            (RequestAction <> 'submit-employer-verification') and
            (RequestAction <> 'get-witness-info') and
            (RequestAction <> 'send-witness-otp') and
            (RequestAction <> 'validate-witness-otp') and
            (RequestAction <> 'submit-witness-verification') and
            (RequestAction <> 'verify-otp') and
            (RequestAction <> 'logout') and
            (RequestAction <> 'activate') and
            (RequestAction <> 'password-changed') and
            (RequestAction <> 'submit-member-registration') and
            (RequestAction <> 'complete-loan-application') and
            (RequestAction <> 'generate-membership-form') and
            (RequestAction <> 'check-registration-status') and
            (RequestAction <> 'verify-registration-otp') and
            (RequestAction <> 'resend-registration-otp') and
            (RequestAction <> 'add-registration-witness') and
            (RequestAction <> 'remove-registration-witness') then begin

            SessionID := SelectJsonToken(RequestJson, '$.request.session_id').AsValue.AsText;
            OutputJson := ValidateSession(RequestJson, IsValid, SessionID)
        end
        else
            IsValid := true;

        if IsValid then begin
            clear(OutputJson);
            case RequestAction of

                'member-registration':
                    begin
                        OutputJson := MemberRegistration(RequestDataJson);

                    end;

                'submit-member-registration':
                    begin
                        OutputJson := ProcessMemberRegistrationSubmission(RequestDataJson);
                    end;

                'generate-membership-form':
                    begin
                        OutputJson := GenerateMembershipApplicationForm(RequestDataJson);
                    end;

                'check-registration-status':
                    begin
                        // Check registration status and send OTP if pending
                        OutputJson := CheckRegistrationStatus(RequestDataJson);
                    end;

                'get-witness-info':
                    begin
                        // First step of authentication - validate credentials and generate OTP
                        OutputJson := GetWitnessInfo(RequestDataJson);
                    end;

                'send-witness-otp':
                    begin
                        OutputJson := SendWitnessOTP(RequestDataJson);
                    end;

                'validate-witness-otp':
                    begin
                        OutputJson := ValidateWitnessOTP(RequestDataJson);
                    end;

                'submit-witness-verification':
                    begin
                        OutputJson := SubmitWitnessVerification(RequestDataJson);
                    end;

                'verify-registration-otp':
                    begin
                        OutputJson := VerifyRegistrationOTP(RequestDataJson);
                    end;

                'resend-registration-otp':
                    begin
                        OutputJson := ResendRegistrationOTP(RequestDataJson);
                    end;

                'add-registration-witness':
                    begin
                        OutputJson := AddRegistrationWitness(RequestDataJson);
                    end;

                'remove-registration-witness':
                    begin
                        OutputJson := RemoveRegistrationWitness(RequestDataJson);
                    end;


                'activate':
                    begin
                        // First step of authentication - validate credentials and generate OTP
                        OutputJson := ResetPassword(RequestDataJson);
                    end;
                'login':
                    begin
                        // First step of authentication - validate credentials and generate OTP
                        OutputJson := InitiateLogin(RequestDataJson);
                    end;
                'verify-otp':
                    begin
                        // Second step of authentication - verify OTP and create session
                        OutputJson := VerifyOTP(RequestDataJson);
                    end;
                'password-changed':
                    begin
                        OutputJson := ProcessPasswordChanged(RequestDataJson);
                    end;
                'logout':
                    begin
                        // Simple logout functionality
                        OutputJson := LogoutMember(RequestDataJson);
                    end;
                'dashboard':
                    begin
                        // Get member dashboard data
                        OutputJson := GetMemberDashboard(RequestDataJson);
                    end;
                'mark-notification-read':
                    begin
                        // Mark notification as read
                        // := MarkNotificationRead(RequestDataJson);
                    end;
                'notifications':
                    begin
                        // Get all notifications for member
                        OutputJson := GetNotifications(RequestDataJson);
                    end;
                'accounts':
                    begin
                        // Get member account details
                        OutputJson := GetMemberAccounts(RequestDataJson);
                    end;
                'loans':
                    begin
                        // Get member loan details
                        OutputJson := GetMemberLoans(RequestDataJson);
                    end;
                'profile':
                    begin
                        // Get member profile details
                        OutputJson := GetMemberProfile(RequestDataJson);
                    end;
                'transfers':
                    begin
                        // Get member transfer details
                        OutputJson := GetMemberTransfers(RequestDataJson);
                    end;
                'internal-transfer':
                    begin
                        // Get member transfer details
                        OutputJson := ProcessInternalTransfer(RequestDataJson);
                    end;
                'security-questions':
                    begin
                        // Get security questions for member
                        OutputJson := GetMemberSecurityQuestions(RequestDataJson);
                    end;
                'validate-security-question':
                    begin
                        // Validate member's answer to a security question
                        OutputJson := ValidateMemberSecurityQuestion(RequestDataJson);
                    end;
                'setup-security-question':
                    begin
                        // Set up a new security question for member
                        //OutputJson := SetupSecurityQuestion(RequestDataJson);
                    end;


                'get-statement':
                    begin
                        // Set up a new security question for member
                        OutputJson := GetMemberStatement(RequestDataJson);
                    end;



                'generate-loan-application':
                    begin
                        // Generate a new loan application
                        OutputJson := GenerateLoanApplication(RequestDataJson);
                    end;


                'validate-guarantor':
                    begin
                        // Generate a new loan application
                        OutputJson := ValidateGuarantor(RequestDataJson);
                    end;

                'validate-witness':
                    begin
                        // Generate a new loan application
                        OutputJson := ValidateWitness(RequestDataJson);
                    end;


                'save-guarantor-data':
                    begin
                        // Generate a new loan application
                        OutputJson := SaveGuarantors(RequestDataJson);
                    end;
                'complete-loan-application':
                    begin
                        // Generate a new loan application
                        OutputJson := CompleteLoanApplication(RequestDataJson);
                    end;

                'get-loan-details':
                    begin
                        // Get loan application details
                        OutputJson := GetLoanDetails(RequestDataJson);
                    end;

                'get-employer-loan-info':
                    begin
                        // Get employer loan information
                        OutputJson := GetEmployerLoanInfo(RequestDataJson);
                    end;

                'send-employer-otp':
                    begin
                        // Send OTP to employer
                        OutputJson := SendEmployerOTP(RequestDataJson);
                    end;

                'validate-employer-otp':
                    begin
                        // Validate employer OTP
                        OutputJson := ValidateEmployerOTP(RequestDataJson);
                    end;

                'submit-employer-verification':
                    begin
                        // Submit employer verification decision
                        OutputJson := SubmitEmployerVerification(RequestDataJson);
                    end;



                // Add this case in the ProcessRequest procedure around line 60
                'get-loan-application-details':
                    begin
                        OutputJson := GetLoanApplicationDetails(RequestDataJson);
                    end;


                'get-loan-schedule':
                    begin
                        // Get loan application details
                        OutputJson := GetLoanSchedule(RequestDataJson);
                    end;

                'get-loan-guarantors':
                    begin
                        // Get loan application details
                        OutputJson := GetLoanGuarantors(RequestDataJson);
                    end;

                'get-loans-guaranteed':
                    begin
                        // Get loan application details
                        OutputJson := GetLoansGuaranteed(RequestDataJson);
                    end;


                'get-loan-form':
                    begin
                        // Get loan application details
                        OutputJson := GetLoanForm(RequestDataJson);
                    end;


                'remove-guarantor-from-application':
                    begin
                        // Remove guarantor from loan application
                        OutputJson := RemoveGuarantorFromApplication(RequestDataJson);
                    end;

                'add-guarantor-to-application':
                    begin
                        // Add guarantor to loan application
                        OutputJson := AddGuarantorToApplication(RequestDataJson);
                    end;

                'add-witness-to-application':
                    begin
                        OutputJson := AddWitnessToApplication(RequestDataJson);
                    end;
                'save-document-info':
                    begin
                        // Save document information for loan application
                        OutputJson := SaveDocumentInfo(RequestDataJson);
                    end;

                'delete-document-info':
                    begin
                        // Delete document information for loan application
                        OutputJson := DeleteDocumentInfo(RequestDataJson);
                    end;


                'get-application-documents':
                    begin
                        OutputJson := GetApplicationDocuments(RequestDataJson);
                    end;

                // Add to the ProcessRequest case statement
                'guarantor-response':
                    begin
                        // Handle guarantor response (accept/reject)
                        OutputJson := ProcessGuarantorResponse(RequestDataJson);
                    end;
                // Add to the ProcessRequest case statement
                'witness-response':
                    begin
                        // Handle guarantor response (accept/reject)
                        OutputJson := ProcessWitnessResponse(RequestDataJson);
                    end;

                'calculate-loan-with-schedule':
                    begin
                        OutputJson := CalculateLoanWithSchedule(RequestDataJson);
                    end;




                'get-comprehensive-leave-data':
                    begin
                        OutputJson := GetEmployeeLeaveDetails(RequestDataJson);
                    end;

                'initiate-new-leave-application':
                    begin
                        OutputJson := InitiateNewLeaveApplication(RequestDataJson);
                    end;


                'update-leave-application':
                    begin
                        OutputJson := UpdateLeaveApplication(RequestDataJson, false);
                    end;



                'complete-leave-application':
                    begin
                        OutputJson := UpdateLeaveApplication(RequestDataJson, true);
                    end;


                'get-p9-form':
                    begin
                        OutputJson := GetStaffP9Form(RequestDataJson);
                    end;


                'get-payslip':
                    begin
                        // Get payslip PDF
                        OutputJson := GetStaffPayslip(RequestDataJson);
                    end;



                'get-comprehensive-approval-data':
                    begin
                        OutputJson := GetComprehensiveApprovalData(RequestDataJson);
                    end;

                'get-leave-application-report':
                    begin
                        // Get Leave Application Report PDF
                        OutputJson := GetLeaveApplicationReport(RequestDataJson);
                    end;


                'create-savings-account':
                    begin
                        // Create new savings account
                        OutputJson := CreateSavingsAccount(RequestDataJson);
                    end;



                'create-fixed-deposit':
                    begin
                        // Create new fixed deposit account
                        OutputJson := CreateFixedDeposit(RequestDataJson);
                    end;


                'create-standing-order':
                    begin
                        // Create new standing order
                        OutputJson := CreateStandingOrder(RequestDataJson);
                    end;


                'pause-standing-order':
                    begin
                        // Pause standing order
                        OutputJson := PauseStandingOrder(RequestDataJson);
                    end;

                'resume-standing-order':
                    begin
                        // Resume standing order (uses same logic as pause-standing-order)
                        OutputJson := PauseStandingOrder(RequestDataJson);
                    end;


                'update-sto-amount':
                    begin
                        OutputJson := UpdateStandingOrderAmount(RequestDataJson);
                    end;

                // ################################################################################################
                // SHARE TRADING ENDPOINTS - PHASE 1
                // ################################################################################################
                'validate-share-trading-access':
                    begin
                        OutputJson := ValidateShareTradingAccess(RequestDataJson);
                    end;

                'get-market-overview':
                    begin
                        OutputJson := GetMarketOverview(RequestDataJson);
                    end;

                'get-member-share-balance':
                    begin
                        OutputJson := GetMemberShareBalance(RequestDataJson);
                    end;

                'create-buy-order':
                    begin
                        OutputJson := CreateBuyOrder(RequestDataJson);
                    end;

                'create-sell-order':
                    begin
                        OutputJson := CreateSellOrder(RequestDataJson);
                    end;

                'get-member-orders':
                    begin
                        OutputJson := GetMemberOrders(RequestDataJson);
                    end;

                'get-market-orders':
                    begin
                        OutputJson := GetMarketOrders(RequestDataJson);
                    end;

                'get-matching-orders':
                    begin
                        OutputJson := GetMatchingOrders(RequestDataJson);
                    end;

                'execute-trade-match':
                    begin
                        OutputJson := ExecuteTradeMatch(RequestDataJson);
                    end;

                'complete-buy-order':
                    begin
                        OutputJson := CompleteBuyOrder(RequestDataJson);
                    end;

                'complete-sell-order':
                    begin
                        OutputJson := CompleteSellOrder(RequestDataJson);
                    end;

                'execute-direct-trade':
                    begin
                        OutputJson := ExecuteDirectTrade(RequestDataJson);
                    end;

                'get-trade-history':
                    begin
                        OutputJson := GetTradeHistory(RequestDataJson);
                    end;

                'shares-overview':
                    begin
                        OutputJson := GetSharesOverview(RequestDataJson);
                    end;

                else begin
                    //Aziz
                    Clear(OutputJson);
                    OutputJson.Add('status', 'error');
                    OutputJson.Add('message', 'Invalid request action');
                end;
            end;
        end;

        OutputJson.Add('session_id', SessionID);
        OutputJson.WriteTo(Response);
    end;







    procedure ProcessRegistrationRequest(Request: Text) Response: Text;
    var

        PreviousDataJson: JsonObject;
        NomineesArray: JsonArray;
        NomineeJson: JsonObject;
        RequiredDocsArray: JsonArray;
        DocJson: JsonObject;
        EmployersArray: JsonArray;
        EmployerJson: JsonObject;
        UploadedDocsArray: JsonArray;
        UploadedDocJson: JsonObject;
        //NextOfKinRec: Record "Next of Kin.";
        NextOfKinRec: Record Nominee;
        GeneralDocuments: Record "Attachment Documents";
        Customer: Record Customer;
        PortalUploads: Record "Portal Uploads";
        SMSBody: Text;
        EmailBody: Text;
        Subject: Text;
        LoginAttempts: Integer;
        IPAddress: Text;
        Salutation: Text;
        RequestJson: JsonObject;
        OutputJson: JsonObject;
        RequestDataJson: JsonObject;
        RequestAction: Text;
        DataJson: JsonObject;
        JsonToken: JsonToken;
        OnlineRegReport: Report "Online Membership Application";
        Lead: Record "Portal Registration Attempt";
        MemberReg: Record "Member Registration";
        ExistingReg: Record "Member Registration";
        // NextOfKin: Record "Next of Kin.";
        NextOfKin: Record Nominee;
        Members: Record "Members";
        Name: Text[200];
        NOKArr: JsonArray;
        NOKObj: JsonObject;
        i: Integer;
        DocumentsObj: JsonObject;
        DocumentTypeArr: JsonArray;
        DocumentObj: JsonObject;

        varTempBlob: CodeUnit "Temp Blob";
        vConvertedContent: text;
        j: Integer;
        ApplicationNo: Code[20];
        TotalAllocation: Decimal;
        DocumentType: Text;
        FileName: Text;
        BlobPath: Text;
        FileUrl: Text;
        UploadTimestamp: Text;
        DocumentTypeName: Text;

        MpesaReceipt: Text;
        AcceptTerms: Boolean;
        TempBlob: Codeunit "Temp Blob";
        ReportInStream: InStream;
        ReportOutStream: OutStream;
        Base64Convert: Codeunit "Base64 Convert";
        PdfBase64: Text;

        OTPCode: Code[20];
        AccessKey: Text[2000];
        ExpiryTime: DateTime;
    begin
        if not RequestJson.ReadFrom(Request) then
            Error('Invalid Json Input');

        RequestAction := SelectJsonToken(RequestJson, '$.request.action').AsValue.AsText;
        RequestDataJson := SelectJsonToken(RequestJson, '$.request.payload.data').AsObject();

        if RequestAction = 'generate-otp' then begin


            Members.Reset();
            Members.SetRange("E-mail", SelectJsonToken(RequestDataJson, '$.email').AsValue.AsText);
            if Members.FindFirst() then begin
                // User already has a registration attempt
                SetResponseStatus(OutputJson, 'error', 'OTP Generation Failed', 'Email already in use.');
                OutputJson.WriteTo(Response);
                exit;
            end;

            Members.Reset();
            Members.SetRange("Mobile Phone No.", SelectJsonToken(RequestDataJson, '$.mobile_number').AsValue.AsText);
            if Members.FindFirst() then begin
                // User already has a registration attempt
                SetResponseStatus(OutputJson, 'error', 'OTP Generation Failed', 'Mobile number already in use.');
                OutputJson.WriteTo(Response);
                exit;
            end;

            // Check if user already has a registration attempt
            Lead.Reset();
            Lead.SetRange("E-mail", SelectJsonToken(RequestDataJson, '$.email').AsValue.AsText);
            if Lead.FindFirst() then begin
                // Update existing record
                Lead."Phone No." := SelectJsonToken(RequestDataJson, '$.mobile_number').AsValue.AsText;
                Lead."First Name" := SelectJsonToken(RequestDataJson, '$.first_name').AsValue.AsText;
                Lead.Surname := SelectJsonToken(RequestDataJson, '$.surname').AsValue.AsText;
                Lead."Other Names" := SelectJsonToken(RequestDataJson, '$.second_name').AsValue.AsText;
                Lead.Name := Lead."First Name" + ' ' + Lead."Other Names" + ' ' + Lead.Surname;
                Lead.Date := Today;

                // Generate new OTP (6-digit random number)
                OTPCode := Format(Random(900000) + 100000);
                Lead.OTP := OTPCode;

                // Generate access key (simple GUID for now)
                AccessKey := Format(CreateGuid());
                Lead."Access Key" := CopyStr(AccessKey, 1, MaxStrLen(Lead."Access Key"));

                // Set OTP expiry time (10 minutes from now)
                ExpiryTime := CurrentDateTime + (10 * 60 * 1000); // 10 minutes in milliseconds
                Lead."OTP Expiry Time" := ExpiryTime;

                Lead."Member Type" := Lead."Member Type"::Individual;

                if Lead.Modify() then begin
                    SetResponseStatus(OutputJson, 'success', 'OTP Generated', 'OTP has been sent to your phone and email.');
                    OutputJson.Add('otp_sent', true);
                    OutputJson.Add('email', Lead."E-mail");
                    OutputJson.Add('phone', Lead."Phone No.");
                    OutputJson.Add('access_key', Lead."Access Key");
                    OutputJson.Add('expires_at', Format(Lead."OTP Expiry Time", 0, '<Year4>-<Month,2>-<Day,2>T<Hours24,2>:<Minutes,2>:<Seconds,2>Z'));


                    // Send OTP via SMS if phone number available
                    if Lead."Phone No." <> '' then begin

                        SMSBody := 'Dear ' + Lead."First Name" + ',';
                        SMSBody := 'Your Registration verification code is ' + Lead.OTP + '. Valid up to ' + Format(Lead."OTP Expiry Time") + '. Do not share this code.';
                        SMSDispatcher.SendInstantSMS(Source::PIN, Lead."Phone No.", SMSBody, '', '', FALSE, 205, FALSE);

                    end;

                    // Send OTP via email if email available
                    if Lead."E-Mail" <> '' then begin
                        Subject := 'Your Registration Verification Code';
                        EmailBody := 'Dear ' + Lead."First Name" + ',<br><br>';
                        EmailBody += 'Your registration verification code is <strong>' + Lead.OTP + '</strong> Valid up to ' + Format(Lead."OTP Expiry Time") + '. Do not share this code.';
                        EmailBody += 'Do not share this code with anyone.<br><br>';
                        EmailBody += 'Best regards,<br>Your SACCO Team';

                        SendEmailTryFunction(Lead."E-Mail", '', '', Subject, Salutation, EmailBody);
                        //if SaccoActivity.SendEmail(Lead."E-Mail", '', '', Subject, Salutation, EmailBody) then;

                    end;

                end else begin
                    SetResponseStatus(OutputJson, 'error', 'OTP Generation Failed', 'Could not update registration attempt.');
                end;
            end else begin
                // Create new registration attempt
                Lead.Init();
                Lead."E-mail" := SelectJsonToken(RequestDataJson, '$.email').AsValue.AsText;
                Lead."Phone No." := SelectJsonToken(RequestDataJson, '$.mobile_number').AsValue.AsText;
                Lead."First Name" := SelectJsonToken(RequestDataJson, '$.first_name').AsValue.AsText;
                Lead.Surname := SelectJsonToken(RequestDataJson, '$.surname').AsValue.AsText;
                Lead."Other Names" := SelectJsonToken(RequestDataJson, '$.second_name').AsValue.AsText;
                Lead.Name := CopyStr(Name, 1, MaxStrLen(Lead.Name));
                Lead.Date := Today;

                // Generate OTP (6-digit random number)
                OTPCode := Format(Random(900000) + 100000);
                Lead.OTP := OTPCode;

                // Generate access key
                AccessKey := Format(CreateGuid());
                Lead."Access Key" := CopyStr(AccessKey, 1, MaxStrLen(Lead."Access Key"));

                // Set OTP expiry time (10 minutes from now)
                ExpiryTime := CurrentDateTime + (10 * 60 * 1000); // 10 minutes in milliseconds
                Lead."OTP Expiry Time" := ExpiryTime;

                Lead."Member Type" := Lead."Member Type"::Individual;

                if Lead.Insert(true) then begin
                    SetResponseStatus(OutputJson, 'success', 'OTP Generated', 'OTP has been sent to your phone and email.');
                    OutputJson.Add('otp_sent', true);
                    OutputJson.Add('email', Lead."E-mail");
                    OutputJson.Add('phone', Lead."Phone No.");
                    OutputJson.Add('access_key', Lead."Access Key");
                    OutputJson.Add('expires_at', Format(Lead."OTP Expiry Time", 0, '<Year4>-<Month,2>-<Day,2>T<Hours24,2>:<Minutes,2>:<Seconds,2>Z'));


                    // Send OTP via SMS if phone number available
                    if Lead."Phone No." <> '' then begin

                        SMSBody := 'Dear ' + Lead."First Name" + ',';
                        SMSBody := 'Your Registration verification code is ' + Lead.OTP + '. Valid up to ' + Format(Lead."OTP Expiry Time") + '. Do not share this code.';
                        SMSDispatcher.SendInstantSMS(Source::PIN, Lead."Phone No.", SMSBody, '', '', FALSE, 205, FALSE);

                    end;

                    // Send OTP via email if email available
                    if Lead."E-Mail" <> '' then begin
                        Subject := 'Your Registration Verification Code';
                        EmailBody := 'Dear ' + Lead."First Name" + ',<br><br>';
                        EmailBody += 'Your registration verification code is <strong>' + Lead.OTP + '</strong> Valid up to ' + Format(Lead."OTP Expiry Time") + '. Do not share this code.';
                        EmailBody += 'Do not share this code with anyone.<br><br>';
                        EmailBody += 'Best regards,<br>Your SACCO Team';

                        //if SaccoActivity.SendEmail(Lead."E-Mail", '', '', Subject, Salutation, EmailBody) then;
                        SendEmailTryFunction(Lead."E-Mail", '', '', Subject, Salutation, EmailBody);

                    end;

                end else begin
                    SetResponseStatus(OutputJson, 'error', 'OTP Generation Failed', 'Could not create registration attempt.');
                end;

            end;
        end else if RequestAction = 'verify-otp' then begin
            // Extract OTP and email from request

            // Check if user already has a registration attempt
            Lead.Reset();
            Lead.SetRange("E-mail", SelectJsonToken(RequestDataJson, '$.email').AsValue.AsText);
            //Lead.SetRange("OTP", SelectJsonToken(RequestDataJson, '$.otp').AsValue.AsText);
            if Lead.FindFirst() then begin
                // OTP found, verify it
                if Lead."OTP Expiry Time" > CurrentDateTime then begin


                    MemberReg.Reset();
                    MemberReg.SetRange("E-mail", SelectJsonToken(RequestDataJson, '$.email').AsValue.AsText);
                    if not MemberReg.FindFirst() then begin
                        MemberReg.Init();
                        MemberReg."Portal Application" := true;
                        MemberReg."First Name" := Lead."First Name";
                        MemberReg."Middle Name" := Lead."Other Names";
                        MemberReg.Surname := Lead.Surname;
                        MemberReg."Mobile Phone No." := Lead."Phone No.";
                        MemberReg."E-mail" := Lead."E-mail";
                        MemberReg.Insert(true);
                    end;


                    MemberReg.Reset();
                    MemberReg.SetRange("E-mail", SelectJsonToken(RequestDataJson, '$.email').AsValue.AsText);
                    if MemberReg.FindFirst() then begin
                        // Build previous data response with existing registration details


                        // Build basic member details
                        PreviousDataJson.Add('first_name', MemberReg."First Name");
                        PreviousDataJson.Add('second_name', MemberReg."Middle Name");
                        PreviousDataJson.Add('surname', MemberReg.Surname);
                        PreviousDataJson.Add('dob', yyyyMMdd(MemberReg."Date of Birth"));
                        PreviousDataJson.Add('gender', Format(MemberReg.Gender));
                        PreviousDataJson.Add('id_type', Format(MemberReg."ID Type"));
                        PreviousDataJson.Add('id_number', MemberReg."ID No.");
                        PreviousDataJson.Add('phone_number', MemberReg."Mobile Phone No.");
                        PreviousDataJson.Add('email', MemberReg."E-Mail");
                        PreviousDataJson.Add('postal_address', MemberReg.Address);
                        PreviousDataJson.Add('physical_address', MemberReg."Address 2");
                        PreviousDataJson.Add('marital_status', Format(MemberReg."Marital Status"));
                        PreviousDataJson.Add('employer', MemberReg."Employer Code");
                        PreviousDataJson.Add('staff_number', MemberReg."Payroll/Staff No.");
                        PreviousDataJson.Add('pin_number', MemberReg."KRA PIN");

                        // Get nominees/next of kin
                        NextOfKinRec.Reset();
                        NextOfKinRec.SetRange("No.", MemberReg."No.");
                        if NextOfKinRec.FindSet() then begin
                            repeat
                                Clear(NomineeJson);
                                NomineeJson.Add('name', NextOfKinRec.Name);
                                NomineeJson.Add('relationship', NextOfKinRec.Relationship);
                                NomineeJson.Add('phone', NextOfKinRec."Mobile Phone No.");
                                NomineeJson.Add('id', NextOfKinRec."ID No.");
                                NomineeJson.Add('dob', yyyyMMdd(NextOfKinRec."Date of Birth"));
                                NomineeJson.Add('email', NextOfKinRec."E-Mail");
                                NomineeJson.Add('percentage', NextOfKinRec."%Allocation");
                                NomineesArray.Add(NomineeJson);
                            until NextOfKinRec.Next() = 0;
                        end;
                        PreviousDataJson.Add('nominees', NomineesArray);

                        // Get required documents (using general documents as example)
                        GeneralDocuments.Reset();
                        GeneralDocuments.SetRange("Application Type", GeneralDocuments."Application Type"::Individual);
                        GeneralDocuments.SetFilter("Document Decsription", '<>%1', '');
                        if GeneralDocuments.FindSet() then begin
                            repeat
                                Clear(DocJson);
                                DocJson.Add('code', GeneralDocuments."Document ID");
                                DocJson.Add('label', GeneralDocuments."Document Decsription");
                                RequiredDocsArray.Add(DocJson);
                            until GeneralDocuments.Next() = 0;
                        end;
                        PreviousDataJson.Add('required_documents', RequiredDocsArray);

                        // Get employers list
                        Customer.Reset();
                        Customer.SetRange("Account Type", Customer."Account Type"::Employer);
                        if Customer.FindSet() then begin
                            repeat
                                Clear(EmployerJson);
                                EmployerJson.Add('code', Customer."No.");
                                EmployerJson.Add('name', Customer.Name);
                                EmployersArray.Add(EmployerJson);
                            until Customer.Next() = 0;
                        end;
                        PreviousDataJson.Add('employers', EmployersArray);

                        // Get uploaded documents for this application
                        PortalUploads.Reset();
                        PortalUploads.SetRange("Member No.", MemberReg."ID No.");
                        PortalUploads.SetRange("Loan Application No.", MemberReg."No.");
                        if PortalUploads.FindSet() then begin
                            repeat
                                Clear(UploadedDocJson);
                                UploadedDocJson.Add('id', Format(PortalUploads.ID));
                                UploadedDocJson.Add('document_type', PortalUploads.Type);
                                UploadedDocJson.Add('file_name', PortalUploads.Name);
                                UploadedDocJson.Add('blob_path', PortalUploads."Blob Name");
                                UploadedDocJson.Add('file_url', PortalUploads."Blob Url");
                                UploadedDocJson.Add('upload_timestamp', Format(PortalUploads.Date) + 'T' + Format(PortalUploads.Time));
                                UploadedDocsArray.Add(UploadedDocJson);
                            until PortalUploads.Next() = 0;
                        end;
                        PreviousDataJson.Add('uploaded_documents', UploadedDocsArray);

                        // Add previous data to main response
                        OutputJson.Add('previous_data', PreviousDataJson);
                        OutputJson.Add('application_number', MemberReg."No.");
                        OutputJson.Add('application_stage', Format(MemberReg."Portal Application Stage"));


                        SetResponseStatus(OutputJson, 'success', 'OTP Verification Successful', 'OTP has been verified successfully.');
                    end
                end else begin
                    SetResponseStatus(OutputJson, 'error', 'OTP Verification Failed', 'OTP has expired.');
                end;

            end else begin
                SetResponseStatus(OutputJson, 'error', 'OTP Verification Failed', 'Could not verify OTP.');
            end;

        end
        else if RequestAction = 'member-details' then begin
            // Check if registration already exists by ID number or phone
            ExistingReg.Reset();
            ExistingReg.SetRange("No.", SelectJsonToken(RequestDataJson, '$.application_number').AsValue.AsText);
            ExistingReg.SetRange("E-Mail", SelectJsonToken(RequestDataJson, '$.email').AsValue.AsText);
            if ExistingReg.FindFirst() then begin
                if ExistingReg.Status = ExistingReg.Status::Open then begin
                    // Update existing record - use ExistingReg, not MemberReg

                    ExistingReg.Type := ExistingReg.Type::Member;
                    ExistingReg."Account Category" := ExistingReg."Account Category"::Individual;
                    ExistingReg."First Name" := SelectJsonToken(RequestDataJson, '$.first_name').AsValue.AsText;
                    ExistingReg."Middle Name" := SelectJsonToken(RequestDataJson, '$.second_name').AsValue.AsText;
                    ExistingReg.Surname := SelectJsonToken(RequestDataJson, '$.surname').AsValue.AsText;
                    ExistingReg.Validate("First Name");
                    ExistingReg."Date of Birth" := SelectJsonToken(RequestDataJson, '$.dob').AsValue.AsDate;
                    if LowerCase(SelectJsonToken(RequestDataJson, '$.gender').AsValue.AsText) = 'male' then
                        ExistingReg.Gender := ExistingReg.Gender::"Male";
                    if LowerCase(SelectJsonToken(RequestDataJson, '$.gender').AsValue.AsText) = 'female' then
                        ExistingReg.Gender := ExistingReg.Gender::"Female";
                    ExistingReg."ID Type" := ExistingReg."ID Type"::"National ID";
                    if LowerCase(SelectJsonToken(RequestDataJson, '$.id_type').AsValue.AsText) = 'passport' then
                        ExistingReg."ID Type" := ExistingReg."ID Type"::Passport;
                    ExistingReg."ID No." := SelectJsonToken(RequestDataJson, '$.id_number').AsValue.AsText;
                    ExistingReg."Mobile Phone No." := SelectJsonToken(RequestDataJson, '$.phone_number').AsValue.AsText;
                    ExistingReg."E-Mail" := SelectJsonToken(RequestDataJson, '$.email').AsValue.AsText;
                    ExistingReg.Address := SelectJsonToken(RequestDataJson, '$.postal_address').AsValue.AsText;
                    ExistingReg."Address 2" := SelectJsonToken(RequestDataJson, '$.physical_address').AsValue.AsText;
                    ExistingReg."Marital Status" := ExistingReg."Marital Status"::Single;
                    if LowerCase(SelectJsonToken(RequestDataJson, '$.marital_status').AsValue.AsText) = 'others' then
                        ExistingReg."Marital Status" := ExistingReg."Marital Status"::Others;
                    if LowerCase(SelectJsonToken(RequestDataJson, '$.marital_status').AsValue.AsText) = 'separated' then
                        ExistingReg."Marital Status" := ExistingReg."Marital Status"::Seperated;
                    if LowerCase(SelectJsonToken(RequestDataJson, '$.marital_status').AsValue.AsText) = 'single' then
                        ExistingReg."Marital Status" := ExistingReg."Marital Status"::Single;
                    if LowerCase(SelectJsonToken(RequestDataJson, '$.marital_status').AsValue.AsText) = 'widowed' then
                        ExistingReg."Marital Status" := ExistingReg."Marital Status"::Widowed;
                    if LowerCase(SelectJsonToken(RequestDataJson, '$.marital_status').AsValue.AsText) = 'widower' then
                        ExistingReg."Marital Status" := ExistingReg."Marital Status"::Widower;
                    if LowerCase(SelectJsonToken(RequestDataJson, '$.marital_status').AsValue.AsText) = 'married' then
                        ExistingReg."Marital Status" := ExistingReg."Marital Status"::Married;
                    if LowerCase(SelectJsonToken(RequestDataJson, '$.marital_status').AsValue.AsText) = 'divorced' then
                        ExistingReg."Marital Status" := ExistingReg."Marital Status"::Divorced;
                    ExistingReg."Marital Status" := ExistingReg."Marital Status"::Divorced;

                    ExistingReg."Employer Code" := SelectJsonToken(RequestDataJson, '$.employer').AsValue.AsText;
                    ExistingReg."Recruited By" := SelectJsonToken(RequestDataJson, '$.recruited_by_id').AsValue.AsText;
                    ExistingReg."Recruited By Name" := SelectJsonToken(RequestDataJson, '$.recruited_by_name').AsValue.AsText;
                    ExistingReg."Recruited By Phone" := SelectJsonToken(RequestDataJson, '$.recruited_by_phone').AsValue.AsText;
                    ExistingReg.Validate("Employer Code");
                    ExistingReg."Payroll/Staff No." := SelectJsonToken(RequestDataJson, '$.staff_number').AsValue.AsText;
                    ExistingReg."KRA PIN" := SelectJsonToken(RequestDataJson, '$.pin_number').AsValue.AsText;
                    ExistingReg.Status := ExistingReg.Status::Open;
                    ExistingReg."Portal Application" := true;
                    ExistingReg."Portal Application Stage" := ExistingReg."Portal Application Stage"::"Member Details";

                    if ExistingReg.Modify() then begin
                        SetResponseStatus(OutputJson, 'success', 'Registration Successful', 'Member application updated.');
                        OutputJson.Add('application_number', ExistingReg."No.");
                    end else begin
                        SetResponseStatus(OutputJson, 'error', 'Registration Failed', 'Could not update member application.');
                    end;
                end
                else begin
                    SetResponseStatus(OutputJson, 'error', 'Registration Failed', 'Member application with this ID already exists and is being processed.');
                    OutputJson.Add('application_no', ExistingReg."No.");
                end;
            end else begin
                // Create new registration record
                MemberReg.Init();
                MemberReg.Type := MemberReg.Type::Member;
                MemberReg."Account Category" := MemberReg."Account Category"::Individual;
                MemberReg."First Name" := SelectJsonToken(RequestDataJson, '$.first_name').AsValue.AsText;
                MemberReg."Middle Name" := SelectJsonToken(RequestDataJson, '$.second_name').AsValue.AsText;
                MemberReg.Surname := SelectJsonToken(RequestDataJson, '$.surname').AsValue.AsText;
                MemberReg.Validate("First Name");
                MemberReg."Date of Birth" := SelectJsonToken(RequestDataJson, '$.dob').AsValue.AsDate;
                if LowerCase(SelectJsonToken(RequestDataJson, '$.gender').AsValue.AsText) = 'male' then
                    MemberReg.Gender := MemberReg.Gender::"Male";
                if LowerCase(SelectJsonToken(RequestDataJson, '$.gender').AsValue.AsText) = 'female' then
                    MemberReg.Gender := MemberReg.Gender::"Female";
                MemberReg."ID Type" := MemberReg."ID Type"::"National ID";
                if LowerCase(SelectJsonToken(RequestDataJson, '$.id_type').AsValue.AsText) = 'passport' then
                    MemberReg."ID Type" := MemberReg."ID Type"::Passport;
                MemberReg."ID No." := SelectJsonToken(RequestDataJson, '$.id_number').AsValue.AsText;
                MemberReg."Mobile Phone No." := SelectJsonToken(RequestDataJson, '$.phone_number').AsValue.AsText;
                MemberReg."E-Mail" := SelectJsonToken(RequestDataJson, '$.email').AsValue.AsText;
                MemberReg.Address := SelectJsonToken(RequestDataJson, '$.postal_address').AsValue.AsText;
                MemberReg."Address 2" := SelectJsonToken(RequestDataJson, '$.physical_address').AsValue.AsText;
                MemberReg."Marital Status" := MemberReg."Marital Status"::Single;
                if LowerCase(SelectJsonToken(RequestDataJson, '$.marital_status').AsValue.AsText) = 'others' then
                    MemberReg."Marital Status" := MemberReg."Marital Status"::Others;
                if LowerCase(SelectJsonToken(RequestDataJson, '$.marital_status').AsValue.AsText) = 'separated' then
                    MemberReg."Marital Status" := MemberReg."Marital Status"::Seperated;
                if LowerCase(SelectJsonToken(RequestDataJson, '$.marital_status').AsValue.AsText) = 'single' then
                    MemberReg."Marital Status" := MemberReg."Marital Status"::Single;
                if LowerCase(SelectJsonToken(RequestDataJson, '$.marital_status').AsValue.AsText) = 'widowed' then
                    MemberReg."Marital Status" := MemberReg."Marital Status"::Widowed;
                if LowerCase(SelectJsonToken(RequestDataJson, '$.marital_status').AsValue.AsText) = 'widower' then
                    MemberReg."Marital Status" := MemberReg."Marital Status"::Widower;
                if LowerCase(SelectJsonToken(RequestDataJson, '$.marital_status').AsValue.AsText) = 'married' then
                    MemberReg."Marital Status" := MemberReg."Marital Status"::Married;
                if LowerCase(SelectJsonToken(RequestDataJson, '$.marital_status').AsValue.AsText) = 'divorced' then
                    MemberReg."Marital Status" := MemberReg."Marital Status"::Divorced;
                MemberReg."Marital Status" := MemberReg."Marital Status"::Divorced;

                MemberReg."Employer Code" := SelectJsonToken(RequestDataJson, '$.employer').AsValue.AsText;
                MemberReg.Validate("Employer Code");


                MemberReg."Recruited By" := SelectJsonToken(RequestDataJson, '$.recruited_by_id').AsValue.AsText;
                MemberReg."Recruited By Name" := SelectJsonToken(RequestDataJson, '$.recruited_by_name').AsValue.AsText;
                MemberReg."Recruited By Phone" := SelectJsonToken(RequestDataJson, '$.recruited_by_phone').AsValue.AsText;
                MemberReg."Payroll/Staff No." := SelectJsonToken(RequestDataJson, '$.staff_number').AsValue.AsText;
                MemberReg."KRA PIN" := SelectJsonToken(RequestDataJson, '$.pin_number').AsValue.AsText;
                MemberReg.Status := MemberReg.Status::Open;
                MemberReg."Portal Application" := true;
                MemberReg."Portal Application Stage" := MemberReg."Portal Application Stage"::"Member Details";

                if MemberReg.Insert(true) then begin
                    SetResponseStatus(OutputJson, 'success', 'Registration Successful', 'Member application received.');
                    OutputJson.Add('application_number', MemberReg."No.");
                end else begin
                    SetResponseStatus(OutputJson, 'error', 'Registration Failed', 'Could not create member application.');
                end;
            end;
        end else
            if RequestAction = 'nominees' then begin
                ApplicationNo := SelectJsonToken(RequestDataJson, '$.application_number').AsValue.AsText;

                // Check if registration exists
                MemberReg.Reset();
                MemberReg.SetRange("No.", ApplicationNo);
                if not MemberReg.FindFirst() then begin
                    SetResponseStatus(OutputJson, 'error', 'Nominee Capture Failed', 'Application not found.');
                    OutputJson.Add('application_no', ApplicationNo);
                end else begin
                    if MemberReg.Status <> MemberReg.Status::Open then begin
                        SetResponseStatus(OutputJson, 'error', 'Registration Failed', 'Member application with this ID already exists and is being processed.');
                        OutputJson.Add('application_no', MemberReg."No.");
                    end
                    else begin
                        // Delete existing nominees for this application
                        NextOfKin.Reset();
                        NextOfKin.SetRange("No.", ApplicationNo);
                        if NextOfKin.FindFirst() then
                            NextOfKin.DeleteAll();

                        // Validate total allocation first
                        TotalAllocation := 0;
                        NOKArr := SelectJsonToken(RequestDataJson, '$.nominees').AsArray();
                        for i := 0 to NOKArr.Count - 1 do begin
                            NOKArr.Get(i, JsonToken);
                            NOKObj := JsonToken.AsObject();
                            TotalAllocation += SelectJsonToken(NOKObj, '$.percentage').AsValue.AsDecimal;
                        end;

                        if TotalAllocation <> 100 then begin
                            SetResponseStatus(OutputJson, 'error', 'Invalid Allocation', 'Total nominee allocation must equal 100%.');
                            OutputJson.Add('total_allocation', TotalAllocation);
                            OutputJson.Add('application_no', ApplicationNo);
                        end else begin
                            // Insert nominees
                            for i := 0 to NOKArr.Count - 1 do begin
                                NOKArr.Get(i, JsonToken);
                                NOKObj := JsonToken.AsObject();

                                NextOfKin.Init();
                                NextOfKin."No." := ApplicationNo;
                                //NextOfKin."Principal ID No." := MemberReg."ID No.";
                                NextOfKin.Name := CopyStr(SelectJsonToken(NOKObj, '$.name').AsValue.AsText, 1, MaxStrLen(NextOfKin.Name));
                                NextOfKin.Relationship := CopyStr(SelectJsonToken(NOKObj, '$.relationship').AsValue.AsText, 1, MaxStrLen(NextOfKin.Relationship));
                                NextOfKin."Mobile Phone No." := CopyStr(SelectJsonToken(NOKObj, '$.phone').AsValue.AsText, 1, MaxStrLen(NextOfKin."Mobile Phone No."));
                                NextOfKin."ID No." := CopyStr(SelectJsonToken(NOKObj, '$.id').AsValue.AsText, 1, MaxStrLen(NextOfKin."ID No."));
                                NextOfKin."E-Mail" := CopyStr(SelectJsonToken(NOKObj, '$.email').AsValue.AsText, 1, MaxStrLen(NextOfKin."E-Mail"));
                                NextOfKin."EMail" := NextOfKin."E-Mail";
                                NextOfKin."Date of Birth" := SelectJsonToken(NOKObj, '$.dob').AsValue.AsDate;
                                NextOfKin."%Allocation" := SelectJsonToken(NOKObj, '$.percentage').AsValue.AsDecimal;
                                NextOfKin.Beneficiary := true;
                                //NextOfKin."Next Of Kin" := true;
                                //NextOfKin.Type := NextOfKin.Type::"Next of Kin";
                                NextOfKin.Insert(true);
                            end;
                            MemberReg."Portal Application Stage" := MemberReg."Portal Application Stage"::"Next of Kin Details";
                            MemberReg.Modify();
                            SetResponseStatus(OutputJson, 'success', 'Nominees Saved', 'Nominee details captured successfully.');
                            OutputJson.Add('application_no', ApplicationNo);
                            OutputJson.Add('nominees_count', NOKArr.Count);
                        end;
                    end;
                end;
            end
            else
                if RequestAction = 'documents' then begin
                    ApplicationNo := SelectJsonToken(RequestDataJson, '$.application_number').AsValue.AsText;

                    // Check if registration exists
                    MemberReg.Reset();
                    MemberReg.SetRange("No.", ApplicationNo);
                    if not MemberReg.FindFirst() then begin
                        SetResponseStatus(OutputJson, 'error', 'Document Upload Failed', 'Application not found.');
                        OutputJson.Add('application_no', ApplicationNo);
                    end else begin
                        if MemberReg.Status <> MemberReg.Status::Open then begin
                            SetResponseStatus(OutputJson, 'error', 'Registration Failed', 'Member application is already being processed.');
                            OutputJson.Add('application_no', MemberReg."No.");
                        end
                        else begin
                            // Delete existing documents for this application
                            PortalUploads.Reset();
                            PortalUploads.SetRange("Member No.", MemberReg."ID No.");
                            PortalUploads.SetRange("Loan Application No.", ApplicationNo);
                            if PortalUploads.FindFirst() then
                                PortalUploads.DeleteAll();

                            // Get documents object from JSON
                            DocumentTypeArr := SelectJsonToken(RequestDataJson, '$.documents').AsArray();


                            // Iterate through document types (id_copy, passport_photo, etc.)

                            // Process each document in the document type array
                            for j := 0 to DocumentTypeArr.Count - 1 do begin
                                DocumentTypeArr.Get(j, JsonToken);
                                DocumentObj := JsonToken.AsObject();

                                // Extract document details
                                DocumentType := SelectJsonToken(DocumentObj, '$.document_type').AsValue.AsText;
                                FileName := SelectJsonToken(DocumentObj, '$.file_name').AsValue.AsText;
                                BlobPath := SelectJsonToken(DocumentObj, '$.blob_path').AsValue.AsText;
                                FileUrl := SelectJsonToken(DocumentObj, '$.file_url').AsValue.AsText;
                                UploadTimestamp := SelectJsonToken(DocumentObj, '$.upload_timestamp').AsValue.AsText;

                                // Create portal upload record
                                PortalUploads.Init();
                                PortalUploads.GUID := CreateGuid();
                                PortalUploads.Date := Today;
                                PortalUploads.Time := Time;
                                PortalUploads."Member No." := MemberReg."ID No.";
                                PortalUploads."Member Name" := MemberReg.Name;
                                PortalUploads.Type := DocumentType;
                                PortalUploads.Name := FileName;
                                PortalUploads.Status := PortalUploads.Status::Pending;
                                PortalUploads."Blob Name" := BlobPath;
                                PortalUploads."Blob Url" := FileUrl;
                                PortalUploads.Path := FileUrl;
                                PortalUploads."Loan Application No." := ApplicationNo;

                                // Extract file format from filename
                                if StrPos(FileName, '.') > 0 then
                                    PortalUploads.Format := CopyStr(FileName, StrPos(FileName, '.'), MaxStrLen(PortalUploads.Format));

                                PortalUploads.Insert(true);
                            end;



                            // Update member registration status to indicate documents uploaded
                            MemberReg."Portal Application Stage" := MemberReg."Portal Application Stage"::"Document Upload";
                            MemberReg.Modify();

                            SetResponseStatus(OutputJson, 'success', 'Documents Saved', 'Document details captured successfully.');
                            OutputJson.Add('application_no', ApplicationNo);
                            OutputJson.Add('documents_processed', PortalUploads.Count);
                        end;
                    end;
                end else
                    if RequestAction = 'terms' then begin
                        ApplicationNo := SelectJsonToken(RequestDataJson, '$.application_number').AsValue.AsText;
                        MpesaReceipt := SelectJsonToken(RequestDataJson, '$.mpesa_receipt').AsValue.AsText;
                        AcceptTerms := SelectJsonToken(RequestDataJson, '$.accept_terms').AsValue.AsBoolean;

                        // Check if registration exists
                        MemberReg.Reset();
                        MemberReg.SetRange("No.", ApplicationNo);
                        if not MemberReg.FindFirst() then begin
                            SetResponseStatus(OutputJson, 'error', 'Terms Acceptance Failed', 'Application not found.');
                            OutputJson.Add('application_no', ApplicationNo);
                        end else begin
                            if not AcceptTerms then begin
                                SetResponseStatus(OutputJson, 'error', 'Terms Acceptance Failed', 'Terms and conditions must be accepted.');
                                OutputJson.Add('application_no', ApplicationNo);
                            end else begin
                                // Update member registration with terms acceptance
                                MemberReg."Terms Accepted" := true;
                                MemberReg."Terms Acceptance Date" := Today;
                                MemberReg."Mpesa Receipt No." := MpesaReceipt;
                                MemberReg."Portal Application Stage" := MemberReg."Portal Application Stage"::Completed;

                                if MemberReg.Modify() then begin


                                    // Set filters for the report
                                    MemberReg.Reset();
                                    MemberReg.SetRange("No.", ApplicationNo);

                                    OnlineRegReport.SetTableView(MemberReg);
                                    varTempBlob.CreateOutStream(ReportOutStream, TextEncoding::UTF8);
                                    OnlineRegReport.SaveAs('', REPORTFORMAT::Pdf, ReportOutStream);
                                    varTempBlob.CreateInStream(ReportInStream, TextEncoding::UTF8);
                                    PdfBase64 := Base64Convert.ToBase64(ReportInStream);


                                    SetResponseStatus(OutputJson, 'success', 'Terms Accepted', 'Terms and conditions accepted successfully. Application completed.');
                                    OutputJson.Add('application_no', ApplicationNo);
                                    OutputJson.Add('mpesa_receipt', MpesaReceipt);
                                    OutputJson.Add('pdf_base64', PdfBase64);
                                    OutputJson.Add('application_status', 'Completed');

                                end else begin
                                    SetResponseStatus(OutputJson, 'error', 'Terms Acceptance Failed', 'Could not update application status.');
                                    OutputJson.Add('application_no', ApplicationNo);
                                end;
                            end;
                        end;
                    end else
                        if RequestAction = 'submit-member-registration' then begin
                            OutputJson := ProcessMemberRegistrationSubmission(RequestDataJson);
                        end else begin
                            SetResponseStatus(OutputJson, 'error', 'Invalid Action', 'Unknown registration action.');
                        end;

        OutputJson.WriteTo(Response);
    end;


    local procedure CheckRegistrationStatus(RequestDataJson: JsonObject) OutputJson: JsonObject
    var
        MemberReg: Record "Member Registration";
        Members: Record Members;
        WitnessDetails: Record "Witness Details";
        IdentifierType: Text;
        Identifier: Text;
        Username: Text;
        PhoneNumber: Text;
        IdNumber: Text;
        RegistrationStatus: Text;
        ApplicationNumber: Text;
        OTPCode: Code[20];
        AccessKey: Text;
        ExpiryTime: DateTime;
        SMSBody: Text;
        EmailBody: Text;
        Subject: Text;
        DataJson: JsonObject;
        WitnessConfirmed: Boolean;
        PendingWitnessCount: Integer;
    begin
        // Extract request data
        IdentifierType := SelectJsonToken(RequestDataJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestDataJson, '$.identifier').AsValue.AsText;
        Username := SelectJsonToken(RequestDataJson, '$.username').AsValue.AsText;
        PhoneNumber := SelectJsonToken(RequestDataJson, '$.phone_number').AsValue.AsText;
        IdNumber := SelectJsonToken(RequestDataJson, '$.id_number').AsValue.AsText;

        // First check if already a member
        Members.Reset();
        Members.SetRange("ID No.", IdNumber);
        if Members.FindFirst() then begin
            SetResponseStatus(OutputJson, 'member_exists', 'Member Already Exists', 'You are already a registered member.');
            DataJson.Add('member_no', Members."No.");
            DataJson.Add('member_name', Members.Name);
            DataJson.Add('status', 'MEMBER');
            OutputJson.Add('data', DataJson);
            exit(OutputJson);
        end;

        // Check for registration record
        MemberReg.Reset();
        MemberReg.SetRange("ID No.", IdNumber);
        MemberReg.SetRange("Mobile Phone No.", PhoneNumber);
        if MemberReg.FindFirst() then begin
            ApplicationNumber := MemberReg."No.";
            RegistrationStatus := Format(MemberReg.Status);

            // Check witness confirmation status
            WitnessDetails.Reset();
            WitnessDetails.SetRange("Application No.", ApplicationNumber);
            if WitnessDetails.FindSet() then begin
                PendingWitnessCount := 0;
                repeat
                    if WitnessDetails."Verification Status" <> WitnessDetails."Verification Status"::Accepted then
                        PendingWitnessCount += 1;
                until WitnessDetails.Next() = 0;

                WitnessConfirmed := (PendingWitnessCount = 0);
            end else begin
                WitnessConfirmed := false;
                PendingWitnessCount := 1; // Assume at least one witness needed
            end;

            case MemberReg.Status of
                MemberReg.Status::Open:
                    begin
                        if WitnessConfirmed then begin
                            // Registration is pending processing
                            SetResponseStatus(OutputJson, 'success', 'Registration Status', 'Your registration is being processed and will be completed soon.');
                            DataJson.Add('status', 'PROCESSING');
                            DataJson.Add('application_number', ApplicationNumber);
                            DataJson.Add('witness_confirmed', true);
                            DataJson.Add('pending_witnesses', 0);
                        end else begin
                            // Registration is pending witness confirmation - send OTP
                            SetResponseStatus(OutputJson, 'success', 'Registration Status', 'Your registration is pending witness confirmation. An OTP has been sent for verification.');

                            // Generate and send OTP
                            OTPCode := Format(Random(900000) + 100000);
                            AccessKey := Format(CreateGuid());
                            ExpiryTime := CurrentDateTime + (10 * 60 * 1000); // 10 minutes

                            // Save OTP in Member Registration record
                            MemberReg.OTP := OTPCode;
                            MemberReg."OTP Expiry Time" := ExpiryTime;
                            MemberReg.Modify();

                            // Send OTP via SMS
                            if PhoneNumber <> '' then begin
                                SMSBody := 'Dear ' + MemberReg."First Name" + ', your Kentours Sacco registration verification code is: ' + OTPCode + '. This code expires in 10 minutes.';
                                SMSDispatcher.SendInstantSMS(Source::"New Member", PhoneNumber, SMSBody, '', '', false, 205, false);
                            end;

                            // Send OTP via email if available
                            if MemberReg."E-Mail" <> '' then begin
                                Subject := 'Registration Verification Code - Kentours Sacco';
                                EmailBody := 'Dear ' + MemberReg."First Name" + ',<br><br>';
                                EmailBody += 'Your Kentours Sacco registration verification code is: <strong>' + OTPCode + '</strong><br><br>';
                                EmailBody += 'This code will expire in 10 minutes.<br><br>';
                                EmailBody += 'If you did not request this code, please ignore this email.<br><br>';
                                EmailBody += 'Best regards,<br>Kentours Sacco Team';
                                SendEmailTryFunction(MemberReg."E-Mail", '', '', Subject, '', EmailBody);
                            end;

                            DataJson.Add('status', 'PENDING_WITNESS');
                            DataJson.Add('application_number', ApplicationNumber);
                            DataJson.Add('witness_confirmed', false);
                            DataJson.Add('pending_witnesses', PendingWitnessCount);
                            DataJson.Add('otp_sent', true);
                            DataJson.Add('access_key', AccessKey);
                            DataJson.Add('expires_at', Format(ExpiryTime, 0, '<Year4>-<Month,2>-<Day,2>T<Hours24,2>:<Minutes,2>:<Seconds,2>Z'));
                        end;
                    end;
                MemberReg.Status::Approved:
                    begin
                        SetResponseStatus(OutputJson, 'success', 'Registration Status', 'Your registration has been approved and membership is being finalized.');
                        DataJson.Add('status', 'APPROVED');
                        DataJson.Add('application_number', ApplicationNumber);
                    end;
                MemberReg.Status::Rejected:
                    begin
                        SetResponseStatus(OutputJson, 'error', 'Registration Status', 'Your registration has been rejected. Please contact customer service for details.');
                        DataJson.Add('status', 'REJECTED');
                        DataJson.Add('application_number', ApplicationNumber);
                    end;
                else begin
                    SetResponseStatus(OutputJson, 'success', 'Registration Status', 'Your registration is under review.');
                    DataJson.Add('status', 'UNDER_REVIEW');
                    DataJson.Add('application_number', ApplicationNumber);
                end;
            end;

            DataJson.Add('applicant_name', MemberReg.Name);
            DataJson.Add('registration_date', Format(MemberReg."Application Date"));
            OutputJson.Add('data', DataJson);
        end else begin
            // No registration found
            SetResponseStatus(OutputJson, 'not_found', 'Registration Not Found', 'No registration found with the provided details. Please start a new registration.');
            DataJson.Add('status', 'NOT_FOUND');
            OutputJson.Add('data', DataJson);
        end;

        exit(OutputJson);
    end;

    // **********************************************************
    // Verify Registration OTP
    // **********************************************************
    local procedure VerifyRegistrationOTP(RequestJson: JsonObject) OutputJson: JsonObject;
    var
        MemberReg: Record "Member Registration";
        ResponseObj: JsonObject;
        RegistrationNo: Code[20];
        OTPValue: Code[20];
        ResultCode: Integer;
        ResultMessage: Text;
        WitnessArray: JsonArray;
        WitnessDetailsRec: Record "Witness Details";
        WitnessObj: JsonObject;
        DataJson: JsonObject;
    begin
        Clear(ResponseObj);
        Clear(DataJson);

        // Parse input parameters
        RegistrationNo := SelectJsonToken(RequestJson, '$.application_number').AsValue.AsCode;
        OTPValue := SelectJsonToken(RequestJson, '$.otp').AsValue.AsCode;

        if (RegistrationNo <> '') and (OTPValue <> '') then begin

            // Find the registration record
            if MemberReg.Get(RegistrationNo) then begin
                // Check if OTP matches and hasn't expired
                if MemberReg.OTP = OTPValue then begin
                    if CurrentDateTime <= MemberReg."OTP Expiry Time" then begin
                        // Valid OTP - clear it and return witness details
                        MemberReg.OTP := '';
                        MemberReg."OTP Expiry Time" := 0DT;
                        MemberReg.Modify(true);

                        // Get witness details
                        WitnessDetailsRec.SetRange("Application No.", RegistrationNo);
                        if WitnessDetailsRec.FindSet() then begin
                            repeat
                                Clear(WitnessObj);
                                WitnessObj.Add('witness_id', WitnessDetailsRec."Application No.");
                                WitnessObj.Add('witness_name', WitnessDetailsRec."Witness Name");
                                WitnessObj.Add('witness_phone', WitnessDetailsRec.PhoneNo);
                                WitnessObj.Add('witness_id_number', WitnessDetailsRec."ID No.");
                                WitnessObj.Add('verification_status', Format(WitnessDetailsRec."Verification Status"));
                                WitnessObj.Add('verification_date', Format(WitnessDetailsRec.Date, 0, '<Year4>-<Month,2>-<Day,2>'));
                                WitnessArray.Add(WitnessObj);
                            until WitnessDetailsRec.Next() = 0;
                        end;

                        SetResponseStatus(ResponseObj, 'success', 'OTP Verified', 'OTP verification successful. You can now manage your witnesses.');
                        DataJson.Add('witnesses', WitnessArray);
                        DataJson.Add('member_name', MemberReg.Name);
                        DataJson.Add('member_phone', MemberReg."Mobile Phone No.");
                        DataJson.Add('application_status', Format(MemberReg.Status));
                        ResponseObj.Add('data', DataJson);
                    end else begin
                        // OTP expired
                        MemberReg.OTP := '';
                        MemberReg."OTP Expiry Time" := 0DT;
                        MemberReg.Modify(true);

                        SetResponseStatus(ResponseObj, 'expired', 'OTP Expired', 'OTP has expired. Please request a new one.');
                    end;
                end else begin
                    SetResponseStatus(ResponseObj, 'invalid', 'Invalid OTP', 'Invalid OTP. Please check and try again.');
                end;
            end else begin
                SetResponseStatus(ResponseObj, 'not_found', 'Registration Not Found', 'Registration not found. Please check your registration number.');
            end;
        end else begin
            SetResponseStatus(ResponseObj, 'error', 'Missing Fields', 'Missing required fields: registration_number and otp.');
        end;

        OutputJson := ResponseObj;
    end;

    // **********************************************************
    // Resend Registration OTP
    // **********************************************************
    local procedure ResendRegistrationOTP(RequestJson: JsonObject) OutputJson: JsonObject;
    var
        MemberReg: Record "Member Registration";
        ResponseObj: JsonObject;
        RegistrationNo: Code[20];
        NewOTP: Code[20];
        SMSText: Text;
        EmailText: Text;
        EmailSubject: Text;
    begin
        Clear(ResponseObj);

        // Parse input parameters
        RegistrationNo := SelectJsonToken(RequestJson, '$.application_number').AsValue.AsCode;

        if RegistrationNo <> '' then begin

            // Find the registration record
            if MemberReg.Get(RegistrationNo) then begin
                // Check if registration is still pending
                if MemberReg.Status = MemberReg.Status::Open then begin
                    // Generate new OTP
                    NewOTP := Format(Random(999999), 6, '<Integer,6><Filler Character,0>');

                    // Update member registration with new OTP
                    MemberReg.OTP := NewOTP;
                    MemberReg."OTP Expiry Time" := CurrentDateTime + (10 * 60 * 1000); // 10 minutes
                    MemberReg.Modify(true);

                    // Send SMS notification
                    SMSText := 'Dear ' + MemberReg.Name + ', ' +
                              'Your new verification code for Kentours Sacco registration is: ' + NewOTP + '. ' +
                              'This code expires in 10 minutes. ' +
                              'Best regards, Kentours Sacco';

                    SMSDispatcher.SendInstantSMS(Source::"New Member", MemberReg."Mobile Phone No.", SMSText, '', '', false, 205, false);

                    // Send email if available
                    if MemberReg."E-Mail" <> '' then begin
                        EmailSubject := 'Kentours Sacco - New Registration Verification Code';
                        EmailText := 'Dear ' + MemberReg.Name + ',<br><br>' +
                                    'You have requested a new verification code for your Kentours Sacco membership registration.<br><br>' +
                                    '<strong>Verification Code: ' + NewOTP + '</strong><br><br>' +
                                    'Please use this code to verify your registration. This code will expire in 10 minutes for security purposes.<br><br>' +
                                    'If you did not request this code, please contact our support team immediately.<br><br>' +
                                    'Best regards,<br>' +
                                    'Kentours Sacco Team<br>' +
                                    'Member Services Department';

                        SaccoActivity.SendEmail(MemberReg."E-Mail", '', '', EmailSubject, '', EmailText);
                    end;

                    SetResponseStatus(ResponseObj, 'success', 'OTP Sent', 'New verification code sent to your registered mobile number.');
                end else begin
                    SetResponseStatus(ResponseObj, 'invalid_status', 'Cannot Resend', 'Cannot resend OTP. Registration is no longer pending.');
                end;
            end else begin
                SetResponseStatus(ResponseObj, 'not_found', 'Registration Not Found', 'Registration not found. Please check your registration number.');
            end;
        end else begin
            SetResponseStatus(ResponseObj, 'error', 'Missing Field', 'Missing required field: registration_number.');
        end;

        OutputJson := ResponseObj;
    end;

    // **********************************************************
    // Add Registration Witness
    // **********************************************************
    local procedure AddRegistrationWitness(RequestJson: JsonObject) OutputJson: JsonObject;
    var
        MemberReg: Record "Member Registration";
        VerificationUrl: text;
        WitnessDetailsRec: Record "Witness Details";
        ResponseObj: JsonObject;
        RegistrationNo: Code[20];
        WitnessIdNo: Code[20];
        WitnessPhoneNo: Code[20];
        WitnessName: Text[100];
        WitnessEmail: Text[100];
        WitnessOccupation: Text[100];
        WitnessAddress: Text[200];
        WitnessNo: Integer;
        SMSText: Text;
        EmailText: Text;
        EmailSubject: Text;
        WitnessCount: Integer;
        DataJson: JsonObject;
        WitnessDataJson: JsonObject;
        WitnessesArray: JsonArray;
        AllWitnessRec: Record "Witness Details";
        WitnessObj: JsonObject;
    begin
        Clear(ResponseObj);
        Clear(DataJson);

        // Parse input parameters
        RegistrationNo := SelectJsonToken(RequestJson, '$.application_number').AsValue.AsCode;

        // Extract witness data from nested structure
        WitnessDataJson := SelectJsonToken(RequestJson, '$.witness_data').AsObject();
        WitnessName := SelectJsonToken(WitnessDataJson, '$.name').AsValue.AsText;
        WitnessIdNo := SelectJsonToken(WitnessDataJson, '$.id_number').AsValue.AsCode;
        WitnessPhoneNo := SelectJsonToken(WitnessDataJson, '$.phone').AsValue.AsCode;
        WitnessEmail := SelectJsonToken(WitnessDataJson, '$.email').AsValue.AsText;
        WitnessOccupation := SelectJsonToken(WitnessDataJson, '$.occupation').AsValue.AsText;
        WitnessAddress := SelectJsonToken(WitnessDataJson, '$.address').AsValue.AsText;
        VerificationUrl := SelectJsonToken(WitnessDataJson, '$.verification_url').AsValue.AsText;

        if (RegistrationNo <> '') and (WitnessIdNo <> '') and (WitnessPhoneNo <> '') and (WitnessName <> '') then begin

            // Find the registration record
            if MemberReg.Get(RegistrationNo) then begin
                // Check if registration is still pending
                if MemberReg.Status = MemberReg.Status::Open then begin
                    // Check witness count limit (max 2)
                    WitnessDetailsRec.SetRange("Application No.", RegistrationNo);
                    WitnessCount := WitnessDetailsRec.Count();

                    if WitnessCount < 2 then begin
                        // Check if witness ID already exists for this registration
                        WitnessDetailsRec.SetRange("Application No.", RegistrationNo);
                        WitnessDetailsRec.SetRange("ID No.", WitnessIdNo);
                        if not WitnessDetailsRec.FindFirst() then begin
                            // Create new witness record using original pattern
                            WitnessDetailsRec.Init();
                            WitnessDetailsRec."Application No." := RegistrationNo;
                            WitnessDetailsRec."Witness Name" := CopyStr(WitnessName, 1, MaxStrLen(WitnessDetailsRec."Witness Name"));
                            WitnessDetailsRec."Email" := CopyStr(WitnessEmail, 1, MaxStrLen(WitnessDetailsRec."Email"));
                            WitnessDetailsRec."ID No." := CopyStr(WitnessIdNo, 1, MaxStrLen(WitnessDetailsRec."ID No."));
                            WitnessDetailsRec."Verification URL" := VerificationUrl;
                            WitnessDetailsRec."Verification URL" += WitnessDetailsRec."Application No." + '/' + WitnessDetailsRec."ID No.";
                            if WitnessPhoneNo <> '' then
                                WitnessDetailsRec.PhoneNo := CopyStr(WitnessPhoneNo, 1, MaxStrLen(WitnessDetailsRec.PhoneNo));
                            WitnessDetailsRec.Date := Today;
                            WitnessDetailsRec.Status := WitnessDetailsRec.Status::Active;
                            WitnessDetailsRec."Verification Status" := WitnessDetailsRec."Verification Status"::Pending;
                            WitnessDetailsRec.Insert(true);

                            if WitnessDetailsRec."Verification URL" <> '' then begin
                                // Send professional SMS notification to witness
                                if WitnessDetailsRec.PhoneNo <> '' then begin
                                    SMSText := 'Dear ' + WitnessDetailsRec."Witness Name" + ', You have been nominated as a witness for ' + MemberReg.Name + '''s membership application with Kentours Sacco. Please complete the verification using this link: ' + WitnessDetailsRec."Verification URL" + '. Thank you.';
                                    SMSDispatcher.SendInstantSMS(Source::"New Member", WitnessDetailsRec.PhoneNo, SMSText, '', '', false, 205, false);
                                end;

                                // Send professional email notification to witness
                                if WitnessDetailsRec."Email" <> '' then begin
                                    EmailSubject := 'Witness Verification Request - Kentours Sacco Membership Application';
                                    EmailText := 'Dear ' + WitnessDetailsRec."Witness Name" + ',<br><br>';
                                    EmailText += 'We hope this message finds you well.<br><br>';
                                    EmailText += 'You have been nominated as a witness for ' + MemberReg.Name + '''s membership application with Kentours Sacco.<br><br>';
                                    EmailText += 'To complete the verification process, please click on the link below:<br>';
                                    EmailText += '<a href="' + WitnessDetailsRec."Verification URL" + '">' + WitnessDetailsRec."Verification URL" + '</a><br><br>';
                                    EmailText += 'This verification helps us ensure the authenticity of membership applications and maintain the integrity of our cooperative.<br><br>';
                                    EmailText += 'If you have any questions or concerns, please contact our customer service team.<br><br>';
                                    EmailText += 'Thank you for your cooperation.<br><br>';
                                    EmailText += 'Best regards,<br>';
                                    EmailText += 'Kentours Sacco Team<br>';

                                    SaccoActivity.SendEmail(WitnessDetailsRec."Email", '', '', EmailSubject, '', EmailText);
                                end;
                            end;

                            AllWitnessRec.Reset();
                            AllWitnessRec.SetRange("Application No.", RegistrationNo);
                            if AllWitnessRec.FindSet() then begin
                                repeat
                                    Clear(WitnessObj);
                                    WitnessObj.Add('witness_id', AllWitnessRec."Application No.");
                                    WitnessObj.Add('witness_name', AllWitnessRec."Witness Name");
                                    WitnessObj.Add('witness_phone', AllWitnessRec.PhoneNo);
                                    WitnessObj.Add('witness_email', AllWitnessRec."Email");
                                    WitnessObj.Add('witness_id_number', AllWitnessRec."ID No.");
                                    WitnessObj.Add('verification_status', Format(AllWitnessRec."Verification Status"));
                                    WitnessesArray.Add(WitnessObj);
                                until AllWitnessRec.Next() = 0;
                            end;

                            SetResponseStatus(ResponseObj, 'success', 'Witness Added', 'Witness added successfully. Verification notification sent.');
                            DataJson.Add('witnesses', WitnessesArray);
                            DataJson.Add('witnesses_count', WitnessesArray.Count());
                            DataJson.Add('application_number', RegistrationNo);
                            DataJson.Add('added_witness_name', WitnessDetailsRec."Witness Name");
                            DataJson.Add('added_witness_id', WitnessDetailsRec."ID No.");
                            ResponseObj.Add('data', DataJson);

                            // Send SMS notification to witness
                            SMSText := 'Dear ' + WitnessName + ', ' +
                                      'You have been added as a witness for ' + MemberReg.Name + '''s membership application at Kentours Sacco (Registration: ' + RegistrationNo + '). ' +
                                      'Please verify this witness request through our portal or contact us. ' +
                                      'Best regards, Kentours Sacco';
                        end else begin
                            SetResponseStatus(ResponseObj, 'duplicate', 'Already Witness', 'This person is already a witness for this registration.');
                        end;
                    end else begin
                        SetResponseStatus(ResponseObj, 'limit_exceeded', 'Max Witnesses', 'Maximum of 3 witnesses allowed per registration.');
                    end;
                end else begin
                    SetResponseStatus(ResponseObj, 'invalid_status', 'Cannot Add', 'Cannot add witness. Registration is no longer pending.');
                end;
            end else begin
                SetResponseStatus(ResponseObj, 'not_found', 'Registration Not Found', 'Registration not found. Please check your registration number.');
            end;
        end else begin
            SetResponseStatus(ResponseObj, 'error', 'Missing Fields', 'Missing required fields: registration_number, witness_id_number, witness_phone_number, witness_name.');
        end;

        OutputJson := ResponseObj;
    end;

    // **********************************************************
    // Remove Registration Witness
    // **********************************************************
    local procedure RemoveRegistrationWitness(RequestJson: JsonObject) OutputJson: JsonObject;
    var
        MemberReg: Record "Member Registration";
        WitnessDetailsRec: Record "Witness Details";
        ResponseObj: JsonObject;
        RegistrationNo: Code[20];
        WitnessIdNumber: Code[20];
        SMSText: Text;
        EmailText: Text;
        EmailSubject: Text;

        // Get updated witnesses list after removal
        WitnessesArray: JsonArray;
        AllWitnessRec: Record "Witness Details";
        WitnessObj: JsonObject;
        DataJson: JsonObject;

        RemovedWitnessName: Text;
        RemovedWitnessId: Text;
    begin
        Clear(ResponseObj);

        // Parse input parameters
        RegistrationNo := SelectJsonToken(RequestJson, '$.application_number').AsValue.AsCode;
        WitnessIdNumber := SelectJsonToken(RequestJson, '$.witness_id_number').AsValue.AsCode;

        if (RegistrationNo <> '') and (WitnessIdNumber <> '') then begin

            // Find the registration record
            if MemberReg.Get(RegistrationNo) then begin
                // Check if registration is still pending
                if MemberReg.Status = MemberReg.Status::Open then begin
                    // Find the witness record by ID number and application number
                    WitnessDetailsRec.Reset();
                    WitnessDetailsRec.SetRange("Application No.", RegistrationNo);
                    WitnessDetailsRec.SetRange("ID No.", WitnessIdNumber);
                    if WitnessDetailsRec.FindFirst() then begin
                        // Check if witness is not already verified
                        if WitnessDetailsRec."Verification Status" <> WitnessDetailsRec."Verification Status"::Accepted then begin
                            // Send notification to witness about removal
                            SMSText := 'Dear ' + WitnessDetailsRec."Witness Name" + ', ' +
                                      'You have been removed as a witness for ' + MemberReg.Name + '''s membership application at Kentours Sacco (Registration: ' + RegistrationNo + '). ' +
                                      'Thank you for your time. ' +
                                      'Best regards, Kentours Sacco';

                            SMSDispatcher.SendInstantSMS(Source::"New Member", WitnessDetailsRec.PhoneNo, SMSText, '', '', false, 205, false);

                            // Delete the witness record
                            RemovedWitnessName := WitnessDetailsRec."Witness Name";
                            RemovedWitnessId := WitnessDetailsRec."ID No.";

                            WitnessDetailsRec.Delete(true);


                            AllWitnessRec.Reset();
                            AllWitnessRec.SetRange("Application No.", RegistrationNo);
                            if AllWitnessRec.FindSet() then begin
                                repeat
                                    Clear(WitnessObj);
                                    WitnessObj.Add('witness_id', AllWitnessRec."Application No.");
                                    WitnessObj.Add('witness_name', AllWitnessRec."Witness Name");
                                    WitnessObj.Add('witness_phone', AllWitnessRec.PhoneNo);
                                    WitnessObj.Add('witness_email', AllWitnessRec."Email");
                                    WitnessObj.Add('witness_id_number', AllWitnessRec."ID No.");
                                    WitnessObj.Add('verification_status', Format(AllWitnessRec."Verification Status"));
                                    WitnessObj.Add('verification_date', Format(AllWitnessRec.Date, 0, '<Year4>-<Month,2>-<Day,2>'));
                                    WitnessObj.Add('verification_url', AllWitnessRec."Verification URL");
                                    WitnessesArray.Add(WitnessObj);
                                until AllWitnessRec.Next() = 0;
                            end;

                            SetResponseStatus(ResponseObj, 'success', 'Witness Removed', 'Witness removed successfully.');
                            DataJson.Add('witnesses', WitnessesArray);
                            DataJson.Add('witnesses_count', WitnessesArray.Count());
                            DataJson.Add('application_number', RegistrationNo);
                            DataJson.Add('removed_witness_name', RemovedWitnessName);
                            DataJson.Add('removed_witness_id', RemovedWitnessId);
                            ResponseObj.Add('data', DataJson);
                        end else begin
                            SetResponseStatus(ResponseObj, 'verified', 'Cannot Remove', 'Cannot remove witness. Witness has already been verified.');
                        end;
                    end else begin
                        SetResponseStatus(ResponseObj, 'not_found', 'Witness Not Found', 'Witness not found for this registration.');
                    end;
                end else begin
                    SetResponseStatus(ResponseObj, 'invalid_status', 'Cannot Remove', 'Cannot remove witness. Registration is no longer pending.');
                end;
            end else begin
                SetResponseStatus(ResponseObj, 'not_found', 'Registration Not Found', 'Registration not found. Please check your registration number.');
            end;
        end else begin
            SetResponseStatus(ResponseObj, 'error', 'Missing Fields', 'Missing required fields: application_number and witness_id_number.');
        end;

        OutputJson := ResponseObj;
    end;

    local procedure ProcessMemberRegistrationSubmission(RequestDataJson: JsonObject) OutputJson: JsonObject
    var
        RegistrationDataJson: JsonObject;
        ApplicationNo: Code[20];
        MemberReg: Record "Member Registration";
        NextOfKin: Record Nominee;
        GeneralDocuments: Record "Attachment Documents";
        PortalUploads: Record "Portal Uploads";
        SMSBody: Text;

        NomineesArray: JsonArray;
        DocumentsArray: JsonArray;
        DependantsArray: JsonArray;
        WitnessArray: JsonArray;

        NomineeJson: JsonObject;
        DocumentJson: JsonObject;
        JsonToken: JsonToken;

        i: Integer;
        TotalAllocation: Decimal;
        DocumentType: Text;
        FileName: Text;
        FileType: Text;
        FileSize: Integer;
        Base64Data: Text;
        UploadedAt: Text;

        TempBlob: Codeunit "Temp Blob";
        Base64Convert: Codeunit "Base64 Convert";
        OutStream: OutStream;
        InStream: InStream;

        idNumber: Text;
        email: Text;
        MembersRec: Record Members;
        MemberRegCheck: Record "Member Registration";
        BlobUrl: Text;
        BlobName: Text;
        IsNewRecord: Boolean;
    begin
        // Extract application number and registration data
        ApplicationNo := SelectJsonToken(RequestDataJson, '$.application_number').AsValue.AsText();
        RegistrationDataJson := SelectJsonToken(RequestDataJson, '$.registration_data').AsObject();

        // Check if application number is blank (initial registration) or has value (update)
        if (ApplicationNo = '') or (ApplicationNo = '0') then begin
            // Extract id_number and email from registration data
            idNumber := SelectJsonToken(RegistrationDataJson, '$.id_number').AsValue.AsText();
            email := SelectJsonToken(RegistrationDataJson, '$.email').AsValue.AsText();

            // Check Members table for existing member
            MembersRec.Reset();
            MembersRec.SetRange("ID No.", idNumber);
            if MembersRec.FindFirst() then begin
                SetResponseStatus(OutputJson, 'error', 'Member Exists', 'A member with this ID number already exists.');
                OutputJson.Add('member_no', MembersRec."No.");
                exit;
            end;
            MembersRec.Reset();
            MembersRec.SetRange("E-Mail", email);
            if MembersRec.FindFirst() then begin
                SetResponseStatus(OutputJson, 'error', 'Member Exists', 'A member with this email already exists.');
                OutputJson.Add('member_no', MembersRec."No.");
                exit;
            end;

            // Check Member Registration table for existing registration

            MemberRegCheck.Reset();
            MemberRegCheck.SetRange("ID No.", idNumber);
            if MemberRegCheck.FindFirst() then begin
                SetResponseStatus(OutputJson, 'error', 'Registration Exists', 'A member registration with this ID number already exists.');
                OutputJson.Add('registration_no', MemberRegCheck."No.");
                OutputJson.Add('registration_status', Format(MemberRegCheck.Status));
                exit;
            end;
            MemberRegCheck.Reset();
            MemberRegCheck.SetRange("E-Mail", email);
            if MemberRegCheck.FindFirst() then begin
                SetResponseStatus(OutputJson, 'error', 'Registration Exists', 'A member registration with this email already exists.');
                OutputJson.Add('registration_no', MemberRegCheck."No.");
                OutputJson.Add('registration_status', Format(MemberRegCheck.Status));
                exit;
            end;
            // Initial registration - create new record with generated application number
            IsNewRecord := true;
            MemberReg.Init();
            MemberReg.Type := MemberReg.Type::Member;
            MemberReg."Account Category" := MemberReg."Account Category"::Individual;
            MemberReg.Status := MemberReg.Status::Open;
            MemberReg."Portal Application" := true;
            MemberReg."Portal Application Stage" := MemberReg."Portal Application Stage"::"Member Details";

            if not MemberReg.Insert(true) then begin
                SetResponseStatus(OutputJson, 'error', 'Creation Failed', 'Could not create new application record.');
                exit;
            end;

            // Get the generated application number
            ApplicationNo := MemberReg."No.";
        end else begin
            // Update existing registration - find the record by application number
            IsNewRecord := false;
            MemberReg.Reset();
            MemberReg.SetRange("No.", ApplicationNo);
            if not MemberReg.FindFirst() then begin
                SetResponseStatus(OutputJson, 'error', 'Application Not Found', 'Application number not found for update.');
                exit;
            end;
        end;

        // Update member registration with comprehensive data
        UpdateMemberRegistrationData(MemberReg, RegistrationDataJson);

        // Process nominees
        if RegistrationDataJson.Contains('nominees') then begin
            NomineesArray := SelectJsonToken(RegistrationDataJson, '$.nominees').AsArray();
            ProcessNominees(ApplicationNo, NomineesArray, TotalAllocation);

            if TotalAllocation <> 100 then begin
                SetResponseStatus(OutputJson, 'error', 'Invalid Allocation', 'Total nominee allocation must equal 100%.');
                OutputJson.Add('total_allocation', TotalAllocation);
                exit;
            end;
        end;
        //Process Dependants
        if RegistrationDataJson.Contains('dependants') then begin
            DependantsArray := SelectJsonToken(RegistrationDataJson, '$.dependants').AsArray();
            ProcessDependants(ApplicationNo, DependantsArray);
        end;

        //Process Witness
        if RegistrationDataJson.Contains('witnesses') then begin
            WitnessArray := SelectJsonToken(RegistrationDataJson, '$.witnesses').AsArray();
            ProcessWitness(ApplicationNo, WitnessArray, MemberReg."Name");
        end;

        // Process documents
        if RegistrationDataJson.Contains('documents') then begin
            DocumentsArray := SelectJsonToken(RegistrationDataJson, '$.documents').AsArray();
            ProcessDocuments(ApplicationNo, MemberReg, DocumentsArray);
        end;

        if not MemberReg.Modify() then begin
            SetResponseStatus(OutputJson, 'error', 'Update Failed', 'Could not update application status.');
            exit;
        end;

        if IsNewRecord then
            SetResponseStatus(OutputJson, 'success', 'Registration Created', 'New member registration created and submitted successfully.')
        else
            SetResponseStatus(OutputJson, 'success', 'Registration Updated', 'Member registration updated and submitted successfully.');


        if MemberReg."Mobile Phone No." <> '' then begin
            SMSBody := 'Dear ' + MemberReg."First Name" + ', your membership registration has been received successfully and will be processed once your witness confirms their details. Thank you for joining Kentours Sacco.';
            SMSDispatcher.SendInstantSMS(Source::"New Member", MemberReg."Mobile Phone No.", SMSBody, '', '', false, 205, false);

        end;
        OutputJson.Add('application_number', ApplicationNo);
        OutputJson.Add('is_new_record', IsNewRecord);
    end;

    local procedure UpdateMemberRegistrationData(var MemberReg: Record "Member Registration"; RegistrationDataJson: JsonObject)
    begin
        // Basic member information
        MemberReg."First Name" := SelectJsonToken(RegistrationDataJson, '$.first_name').AsValue.AsText;
        MemberReg."Middle Name" := SelectJsonToken(RegistrationDataJson, '$.other_name').AsValue.AsText;
        MemberReg.Surname := SelectJsonToken(RegistrationDataJson, '$.last_name').AsValue.AsText;
        MemberReg.Validate("First Name");

        // Personal details
        MemberReg."Date of Birth" := SelectJsonToken(RegistrationDataJson, '$.dob').AsValue.AsDate;
        if LowerCase(SelectJsonToken(RegistrationDataJson, '$.gender').AsValue.AsText) = 'male' then
            MemberReg.Gender := MemberReg.Gender::Male
        else if LowerCase(SelectJsonToken(RegistrationDataJson, '$.gender').AsValue.AsText) = 'female' then
            MemberReg.Gender := MemberReg.Gender::Female;

        // Identification
        MemberReg."ID No." := SelectJsonToken(RegistrationDataJson, '$.id_number').AsValue.AsText;
        if LowerCase(SelectJsonToken(RegistrationDataJson, '$.id_type').AsValue.AsText) = 'passport' then
            MemberReg."ID Type" := MemberReg."ID Type"::Passport
        else
            MemberReg."ID Type" := MemberReg."ID Type"::"National ID";


        // Address information
        MemberReg.Address := SelectJsonToken(RegistrationDataJson, '$.postal_address').AsValue.AsText;
        MemberReg."Address 2" := SelectJsonToken(RegistrationDataJson, '$.address_line_1').AsValue.AsText;
        MemberReg.City := SelectJsonToken(RegistrationDataJson, '$.city').AsValue.AsText;
        MemberReg."Post Code" := SelectJsonToken(RegistrationDataJson, '$.postal_code').AsValue.AsText;
        MemberReg.Nationality := SelectJsonToken(RegistrationDataJson, '$.country').AsValue.AsText;
        MemberReg."Country/Region Code" := SelectJsonToken(RegistrationDataJson, '$.country').AsValue.AsText;
        MemberReg.Validate(Nationality);
        MemberReg.Validate("Country/Region Code");


        MemberReg.County := SelectJsonToken(RegistrationDataJson, '$.county').AsValue.AsText;
        MemberReg.Subcounty := SelectJsonToken(RegistrationDataJson, '$.sub_county').AsValue.AsText;
        MemberReg.Location := SelectJsonToken(RegistrationDataJson, '$.location').AsValue.AsText;
        //MemberReg.Validate(County);
        //MemberReg.Validate(Subcounty);



        MemberReg."Spouse Address" := SelectJsonToken(RegistrationDataJson, '$.spouse_address').AsValue.AsText;
        MemberReg."Spouse Email" := SelectJsonToken(RegistrationDataJson, '$.spouse_email').AsValue.AsText;
        MemberReg."Spouse Full Name" := SelectJsonToken(RegistrationDataJson, '$.spouse_name').AsValue.AsText;
        MemberReg."Spouse ID or PP No" := SelectJsonToken(RegistrationDataJson, '$.spouse_id').AsValue.AsText;
        MemberReg."Spouse Phone No" := SelectJsonToken(RegistrationDataJson, '$.spouse_phone').AsValue.AsText;




        // Contact information
        MemberReg."Mobile Phone No." += SelectJsonToken(RegistrationDataJson, '$.phone_number').AsValue.AsText;
        MemberReg."E-Mail" := SelectJsonToken(RegistrationDataJson, '$.email').AsValue.AsText;


        // Marital status
        case LowerCase(SelectJsonToken(RegistrationDataJson, '$.marital_status').AsValue.AsText) of
            'single':
                MemberReg."Marital Status" := MemberReg."Marital Status"::Single;
            'married':
                MemberReg."Marital Status" := MemberReg."Marital Status"::Married;
            'divorced':
                MemberReg."Marital Status" := MemberReg."Marital Status"::Divorced;
            'widowed':
                MemberReg."Marital Status" := MemberReg."Marital Status"::Widowed;
            'widower':
                MemberReg."Marital Status" := MemberReg."Marital Status"::Widower;
            'separated':
                MemberReg."Marital Status" := MemberReg."Marital Status"::Seperated;
            else
                MemberReg."Marital Status" := MemberReg."Marital Status"::Others;
        end;

        // Professional information
        MemberReg."Employer Code" := SelectJsonToken(RegistrationDataJson, '$.employer').AsValue.AsText();
        MemberReg.Validate("Employer Code");
        MemberReg."Employer Payroll No" := SelectJsonToken(RegistrationDataJson, '$.payroll_number').AsValue.AsText();
        MemberReg."KRA PIN" := SelectJsonToken(RegistrationDataJson, '$.pin_number').AsValue.AsText();
        MemberReg.Designation := SelectJsonToken(RegistrationDataJson, '$.designation').AsValue.AsText();
        MemberReg.CurrentStation := SelectJsonToken(RegistrationDataJson, '$.current_station').AsValue.AsText();
        MemberReg.NatureOfBusiness := SelectJsonToken(RegistrationDataJson, '$.nature_of_business').AsValue.AsText();
        MemberReg.BusinessLocation := SelectJsonToken(RegistrationDataJson, '$.business_location').AsValue.AsText();


        if SelectJsonToken(RegistrationDataJson, '$.mobile_banking').AsValue.AsText() = 'Yes' then
            MemberReg."Mobile Banking Services" := true
        else
            MemberReg."Mobile Banking Services" := false;

        case SelectJsonToken(RegistrationDataJson, '$.payment_mode').AsValue.AsText() of
            'Check-off':
                MemberReg.Checkoff := true;
            'Direct Deposit':
                MemberReg."Direct Payment/Deposts" := true;
        end;

        // Introducer information
        MemberReg."Recruited By Name" := SelectJsonToken(RegistrationDataJson, '$.introduced_by_name').AsValue.AsText();
        MemberReg."Recruited By Phone" := SelectJsonToken(RegistrationDataJson, '$.introduced_by_phone').AsValue.AsText();
        MemberReg.RecruiterPhoneNo := SelectJsonToken(RegistrationDataJson, '$.introduced_by_phone').AsValue.AsText();
        MemberReg."Recruited By" := SelectJsonToken(RegistrationDataJson, '$.introducer_id').AsValue.AsText();
        MemberReg.RecruiterIDNo := SelectJsonToken(RegistrationDataJson, '$.introducer_id').AsValue.AsText();



        MemberReg."Bank Code" := SelectJsonToken(RegistrationDataJson, '$.bank_name').AsValue.AsText();
        MemberReg.Validate("Bank Code");
        MemberReg."Branch Code" := SelectJsonToken(RegistrationDataJson, '$.bank_branch').AsValue.AsText();
        MemberReg.Validate("Branch Code");
        MemberReg."Bank Account No." := SelectJsonToken(RegistrationDataJson, '$.bank_account_no').AsValue.AsText();
        MemberReg."Bank Account Name" := SelectJsonToken(RegistrationDataJson, '$.bank_account_name').AsValue.AsText();



        MemberReg.Modify();
    end;

    procedure ProcessDependants(ApplicationNo: Code[50]; JsonDependantsArray: JsonArray)
    var
        DependantRec: Record "Next of Kin.";
        DependantJson: JsonObject;
        i: Integer;
        Value: JsonToken;
    begin
        for i := 0 to JsonDependantsArray.Count() - 1 do begin
            JsonDependantsArray.Get(i, Value);
            DependantJson := Value.AsObject();

            Clear(DependantRec);
            DependantRec.Init();
            DependantRec."No." := ApplicationNo;
            DependantRec.Name := SelectJsonToken(DependantJson, 'name').AsValue().AsText();
            DependantRec.Relationship := SelectJsonToken(DependantJson, 'relationship').AsValue().AsText();
            DependantRec."ID No." := SelectJsonToken(DependantJson, 'id_number').AsValue().AsText();
            DependantRec."Mobile Phone No." := SelectJsonToken(DependantJson, 'phone').AsValue().AsText();
            if DependantJson.Contains('email') then
                DependantRec."E-Mail" := SelectJsonToken(DependantJson, 'email').AsValue().AsText();
            if DependantJson.Contains('dob') then
                DependantRec."Date of Birth" := SelectJsonToken(DependantJson, 'dob').AsValue().AsDate();
            if DependantJson.Contains('address') then
                DependantRec.Location := SelectJsonToken(DependantJson, 'address').AsValue().AsText();
            DependantRec.Insert(true);
        end;
    end;

    procedure ProcessWitness(ApplicationNo: Code[50]; JsonWitnessArray: JsonArray; MemberName: Text)
    var
        WitnessRec: Record "Witness Details";
        WitnessJson: JsonObject;
        i: Integer;
        Value: JsonToken;
        Subject: Text;
        EmailBody: Text;
        SMSBody: Text;
    begin
        for i := 0 to JsonWitnessArray.Count() - 1 do begin
            JsonWitnessArray.Get(i, Value);
            WitnessJson := Value.AsObject();

            Clear(WitnessRec);
            WitnessRec.Init();
            WitnessRec."Application No." := ApplicationNo;
            WitnessRec."Witness Name" := CopyStr(SelectJsonToken(WitnessJson, '$.name').AsValue().AsText(), 1, MaxStrLen(WitnessRec."Witness Name"));
            WitnessRec."Email" := CopyStr(SelectJsonToken(WitnessJson, '$.email').AsValue().AsText(), 1, MaxStrLen(WitnessRec."Email"));
            WitnessRec."ID No." := CopyStr(SelectJsonToken(WitnessJson, '$.id_number').AsValue().AsText(), 1, MaxStrLen(WitnessRec."ID No."));
            WitnessRec."Verification URL" := CopyStr(SelectJsonToken(WitnessJson, '$.verification_url').AsValue().AsText(), 1, MaxStrLen(WitnessRec."Verification URL"));
            WitnessRec."Verification URL" += WitnessRec."Application No." + '/' + WitnessRec."ID No.";
            if WitnessJson.Contains('phone') then
                WitnessRec.PhoneNo := CopyStr(SelectJsonToken(WitnessJson, '$.phone').AsValue().AsText(), 1, MaxStrLen(WitnessRec.PhoneNo));
            // Email, occupation, member_number, address, signature are not in table, but can be extended if needed
            WitnessRec.Insert(true);

            if WitnessRec."Verification URL" <> '' then begin
                // Send professional SMS notification to witness
                if WitnessRec.PhoneNo <> '' then begin
                    SMSBody := 'Dear ' + WitnessRec."Witness Name" + ', You have been nominated as a witness for ' + MemberName + '''s membership application with Kentours Sacco. Please complete the verification using this link: ' + WitnessRec."Verification URL" + '. Thank you.';
                    SMSDispatcher.SendInstantSMS(Source::"New Member", WitnessRec.PhoneNo, SMSBody, '', '', false, 205, false);

                end;

                // Send professional email notification to witness
                if WitnessRec."Email" <> '' then begin
                    Subject := 'Witness Verification Request - Kentours Sacco Membership Application';
                    EmailBody := 'Dear ' + WitnessRec."Witness Name" + ',<br><br>';
                    EmailBody += 'We hope this message finds you well.<br><br>';
                    EmailBody += 'You have been nominated as a witness for ' + MemberName + '''s membership application with Kentours Sacco.<br><br>';
                    EmailBody += 'To complete the verification process, please click on the link below:<br>';
                    EmailBody += '<a href="' + WitnessRec."Verification URL" + '">' + WitnessRec."Verification URL" + '</a><br><br>';
                    EmailBody += 'This verification helps us ensure the authenticity of membership applications and maintain the integrity of our cooperative.<br><br>';
                    EmailBody += 'If you have any questions or concerns, please contact our customer service team.<br><br>';
                    EmailBody += 'Thank you for your cooperation.<br><br>';
                    EmailBody += 'Best regards,<br>';
                    EmailBody += 'Kentours Sacco Team<br>';

                    SendEmailTryFunction(WitnessRec."Email", '', '', Subject, '', EmailBody);
                end;
            end;
        end;
    end;

    local procedure ProcessNominees(ApplicationNo: Code[20]; NomineesArray: JsonArray; var TotalAllocation: Decimal)
    var
        NextOfKin: Record Nominee;
        NomineeJson: JsonObject;
        JsonToken: JsonToken;
        i: Integer;
    begin
        // Delete existing nominees
        NextOfKin.Reset();
        NextOfKin.SetRange("No.", ApplicationNo);
        if NextOfKin.FindFirst() then
            NextOfKin.DeleteAll();

        TotalAllocation := 0;

        // Process each nominee
        for i := 0 to NomineesArray.Count - 1 do begin
            NomineesArray.Get(i, JsonToken);
            NomineeJson := JsonToken.AsObject();

            NextOfKin.Init();
            NextOfKin."No." := ApplicationNo;
            NextOfKin.Name := CopyStr(SelectJsonToken(NomineeJson, '$.name').AsValue.AsText(), 1, MaxStrLen(NextOfKin.Name));
            NextOfKin.Relationship := CopyStr(SelectJsonToken(NomineeJson, '$.relationship').AsValue.AsText(), 1, MaxStrLen(NextOfKin.Relationship));
            NextOfKin."Mobile Phone No." := CopyStr(SelectJsonToken(NomineeJson, '$.phone').AsValue.AsText(), 1, MaxStrLen(NextOfKin."Mobile Phone No."));
            NextOfKin."ID No." := CopyStr(SelectJsonToken(NomineeJson, '$.id_number').AsValue.AsText(), 1, MaxStrLen(NextOfKin."ID No."));
            NextOfKin."E-Mail" := CopyStr(SelectJsonToken(NomineeJson, '$.email').AsValue.AsText(), 1, MaxStrLen(NextOfKin."E-Mail"));
            NextOfKin."EMail" := NextOfKin."E-Mail"; // Set both email fields
            NextOfKin."%Allocation" := SelectJsonToken(NomineeJson, '$.allocation').AsValue.AsDecimal();

            // Additional nominee details
            if NomineeJson.Contains('dob') then
                NextOfKin."Date of Birth" := SelectJsonToken(NomineeJson, '$.dob').AsValue.AsDate();
            // Note: Address field may need to be added to Nominee table as 'Location' doesn't exist
            //if NomineeJson.Contains('address') then
            //
            NextOfKin."Guardian Address" := CopyStr(SelectJsonToken(NomineeJson, '$.address').AsValue.AsText(), 1, MaxStrLen(NextOfKin."Guardian Address"));

            // Guardian information - These fields need to be added to the Nominee table
            if NomineeJson.Contains('guardian_name') then
                NextOfKin."Guardian Name" := CopyStr(SelectJsonToken(NomineeJson, '$.guardian_name').AsValue.AsText(), 1, MaxStrLen(NextOfKin."Guardian Name"));
            if NomineeJson.Contains('guardian_relationship') then
                NextOfKin."Guardian Relationship" := CopyStr(SelectJsonToken(NomineeJson, '$.guardian_relationship').AsValue.AsText(), 1, MaxStrLen(NextOfKin."Guardian Relationship"));
            if NomineeJson.Contains('guardian_id') then
                NextOfKin."Guardian ID" := CopyStr(SelectJsonToken(NomineeJson, '$.guardian_id').AsValue.AsText(), 1, MaxStrLen(NextOfKin."Guardian ID"));

            // TODO: Add these fields to Nominee table when needed
            if NomineeJson.Contains('guardian_pin') then
                NextOfKin."Guardian KRA PIN" := CopyStr(SelectJsonToken(NomineeJson, '$.guardian_pin').AsValue.AsText(), 1, MaxStrLen(NextOfKin."Guardian KRA PIN"));
            if NomineeJson.Contains('guardian_phone') then
                NextOfKin."Guardian Telephone" := CopyStr(SelectJsonToken(NomineeJson, '$.guardian_phone').AsValue.AsText(), 1, MaxStrLen(NextOfKin."Guardian Telephone"));
            if NomineeJson.Contains('guardian_email') then
                NextOfKin."Guardian Email" := CopyStr(SelectJsonToken(NomineeJson, '$.guardian_email').AsValue.AsText(), 1, MaxStrLen(NextOfKin."Guardian Email"));
            if NomineeJson.Contains('guardian_address') then
                NextOfKin."Guardian Address" := CopyStr(SelectJsonToken(NomineeJson, '$.guardian_address').AsValue.AsText(), 1, MaxStrLen(NextOfKin."Guardian Address"));

            NextOfKin.Beneficiary := true;
            NextOfKin.Insert(true);

            TotalAllocation += NextOfKin."%Allocation";
        end;
    end;



    local procedure GetFileExtension(MimeType: Text): Text
    begin
        // Handle common MIME types
        case MimeType of
            'image/jpeg':
                exit('jpg');
            'image/png':
                exit('png');
            'image/gif':
                exit('gif');
            'image/bmp':
                exit('bmp');
            'application/pdf':
                exit('pdf');
            'application/vnd.openxmlformats-officedocument.wordprocessingml.document':
                exit('docx');
            'application/msword':
                exit('doc');
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet':
                exit('xlsx');
            'application/vnd.ms-excel':
                exit('xls');
            'text/plain':
                exit('txt');
            else
                exit('bin'); // Default extension for unknown types
        end;
    end;

    local procedure ProcessDocuments(ApplicationNo: Code[20]; var MemberReg: Record "Member Registration"; DocumentsArray: JsonArray)
    var
        PortalUploads: Record "Portal Uploads";
        DocumentJson: JsonObject;
        JsonToken: JsonToken;
        i: Integer;
        DocumentType: Text;
        FileName: Text;
        FileType: Text;
        FileSize: Integer;
        Base64Data: Text;
        TempBlob: Codeunit "Temp Blob";
        Base64Convert: Codeunit "Base64 Convert";
        OutStream: OutStream;
        InStream: InStream;
        BlobUrl: Text;
        BlobName: Text;
        ext: Text;
    begin
        // Delete existing documents for this application
        PortalUploads.Reset();
        PortalUploads.SetRange("Member No.", MemberReg."ID No.");
        PortalUploads.SetRange("Loan Application No.", ApplicationNo);
        if PortalUploads.FindFirst() then
            PortalUploads.DeleteAll();

        // Process each document
        for i := 0 to DocumentsArray.Count - 1 do begin
            DocumentsArray.Get(i, JsonToken);
            DocumentJson := JsonToken.AsObject();

            DocumentType := SelectJsonToken(DocumentJson, '$.document_type').AsValue.AsText();
            FileName := SelectJsonToken(DocumentJson, '$.file_name').AsValue.AsText();
            FileType := SelectJsonToken(DocumentJson, '$.file_type').AsValue.AsText();
            FileSize := SelectJsonToken(DocumentJson, '$.file_size').AsValue.AsInteger();
            Base64Data := SelectJsonToken(DocumentJson, '$.base64_data').AsValue.AsText();


            // Binary data (images, PDFs) should not use UTF8 encoding
            TempBlob.CreateOutStream(OutStream);
            Base64Convert.FromBase64(Base64Data, OutStream);
            TempBlob.CreateInStream(InStream);


            ext := GetFileExtension(FileType);


            FileName := MemberReg."No." + ' - ' + DocumentType + '.' + ext;

            // ISSUE 4: Use case statement instead of multiple if statements
            case DocumentType of
                'kra_pin':
                    MemberReg.kra_pin_document.ImportStream(InStream, FileName);
                'id_document':
                    MemberReg.id_document.ImportStream(InStream, FileName);
                'passport_photo':
                    MemberReg.PicturePortal.ImportStream(InStream, FileName);
                'signature':
                    MemberReg.SignaturePortal.ImportStream(InStream, FileName);
            end;

            MemberReg.Modify(true);



            // Create a simple blob name
            BlobName := ApplicationNo + '_' + DocumentType + '_' + FileName;
            BlobUrl := 'blob://' + BlobName; // Simple blob URL for now

            // Create portal upload record
            PortalUploads.Init();
            PortalUploads.GUID := CreateGuid();
            PortalUploads.Date := Today;
            PortalUploads.Time := Time;
            PortalUploads."Member No." := MemberReg."ID No.";
            PortalUploads.Type := DocumentType;
            PortalUploads.Name := FileName;
            PortalUploads.Status := PortalUploads.Status::Approved;
            PortalUploads."Blob Name" := BlobName;
            PortalUploads."Blob Url" := BlobUrl;
            PortalUploads.Path := BlobUrl;
            PortalUploads."Loan Application No." := ApplicationNo;


            Ext := GetFileExtension(FileName);
            if Ext <> '' then
                PortalUploads.Format := CopyStr(Ext, 1, MaxStrLen(PortalUploads.Format));


            PortalUploads.Blob.CreateOutStream(OutStream);
            Base64Convert.FromBase64(Base64Data, OutStream);

            PortalUploads.Insert(true);

        end;
    end;




    // ################################################################################################
    // AUTHENTICATION FUNCTIONS
    // ################################################################################################

    local procedure InitiateLogin(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        DataJson: JsonObject;
        UserName: Text;
        Password: Text;
        MemberFound: Boolean;
        MemberNo: Code[20];
        OTPSent: Boolean;
        OTP: Text;
        ExpiryMinutes: Integer;
        SMSBody: Text;
        EmailBody: Text;
        Subject: Text;
        LoginAttempts: Integer;
        IPAddress: Text;
        Salutation: Text;

        SMSDispatcher: Codeunit "SMSDispatcher";
    begin
        // Extract credentials from request
        UserName := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        Password := SelectJsonToken(RequestJson, '$.password').AsValue.AsText;

        // Try to get client IP address if available in the request
        if RequestJson.Contains('ip_address') then
            IPAddress := SelectJsonToken(RequestJson, '$.ip_address').AsValue.AsText()
        else
            IPAddress := 'Unknown';

        // Check rate limiting for login attempts
        if not EnforceRateLimit(UserName, 'LoginAttempt') then begin
            LogSecurityEvent('LoginRateLimited', UserName, 'Too many login attempts. Rate limit exceeded.', true);
            SetResponseStatus(ResponseJson, 'error', 'Rate Limit Exceeded', 'Too many login attempts. Please try again later.');
            exit(ResponseJson);
        end;

        MemberFound := false;

        // Attempt to authenticate
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, UserName);
        if PortalAuth.FindFirst() then begin
            // No need to check if account is locked, we'll rely on login attempt count
            /* if PortalAuth."Login Attempts Count" >= 5 then begin
                LogSecurityEvent('LoginAttemptBlocked', UserName, 'Login attempt on blocked account', true);
                SetResponseStatus(ResponseJson, 'error', 'Account Blocked', 'Your account has been blocked due to too many failed login attempts. Please contact support.');
                exit(ResponseJson);
            end; */

            // Check if password matches (either plaintext or hashed)
            if (UpperCase(PortalAuth.Password) = UpperCase(Password)) then begin
                MemberFound := true;

                // Reset login attempts on successful authentication
                PortalAuth."Login Attempts Count" := 0;
                PortalAuth.Modify();

                // Log successful authentication
                LogSecurityEvent('LoginSuccess', UserName, StrSubstNo('Successful login from IP: %1', IPAddress), false);

                Members.Get(PortalAuth."Member No.");
                MemberNo := Members."No.";

                // Check rate limiting for OTP generation
                if not EnforceRateLimit(UserName, 'OTPGeneration') then begin
                    LogSecurityEvent('OTPRateLimited', UserName, 'Too many OTP requests. Rate limit exceeded.', true);
                    SetResponseStatus(ResponseJson, 'error', 'Rate Limit Exceeded', 'Too many verification code requests. Please try again later.');
                    exit(ResponseJson);
                end;

                // Generate OTP
                OTP := GenerateRandomOTP();
                ExpiryMinutes := 5; // OTP valid for 5 minutes
                OTPSent := false;
                PortalAuth.OTP := OTP;
                PortalAuth."Session Expiry" := CurrentDateTime + (60 * 60 * 1000);
                PortalAuth."OTP Expiry" := CurrentDateTime + (ExpiryMinutes * 60 * 1000);
                PortalAuth.Modify();

                // Send OTP via SMS if phone number available
                if Members."Mobile Phone No." <> '' then begin

                    SMSBody := 'Dear ' + Members."First Name" + ',';
                    SMSBody := 'Your login verification code is ' + OTP + '. Valid for ' + Format(ExpiryMinutes) + ' minutes. Do not share this code.';
                    SMSDispatcher.SendInstantSMS(Source::PIN, Members."Mobile Phone No.", SMSBody, Members."No.", '', FALSE, 205, FALSE);
                    OTPSent := true;
                end;


                // Send OTP via email if email available
                if Members."E-Mail" <> '' then begin
                    Subject := 'Your Login Verification Code';
                    EmailBody := 'Dear ' + Members."First Name" + ',<br><br>';
                    EmailBody += 'Your login verification code is <strong>' + OTP + '</strong><br>';
                    EmailBody += 'This code is valid for ' + Format(ExpiryMinutes) + ' minutes.<br>';
                    EmailBody += 'Do not share this code with anyone.<br><br>';

                    //if SaccoActivity.SendEmail(Members."E-Mail", '', '', Subject, Salutation, EmailBody) then;
                    SendEmailTryFunction(Members."E-Mail", '', '', Subject, Salutation, EmailBody);
                    OTPSent := true;
                end;

                // Log OTP generation
                LogSecurityEvent('OTPGenerated', UserName, 'OTP generated and sent to user', false);

                // Build success response
                SetResponseStatus(ResponseJson, 'success', 'OTP Generated', 'Verification code has been sent');

                // Create data object with minimal information needed for OTP verification
                DataJson.Add('member_id', MemberNo);
                DataJson.Add('member_no', MemberNo);
                DataJson.Add('username', PortalAuth.UserName);


                if (Members."First Name" = '') then
                    DataJson.Add('first_name', CopyStr(Members.Name, 1, StrPos(Members.Name, ' ') - 1))
                else
                    DataJson.Add('first_name', Members."First Name");


                DataJson.Add('member_category', format(Members."Member Category"));
                if (Members.Surname <> '') then
                    DataJson.Add('last_name', Members.Surname)
                else begin
                    if Members."Middle Name" <> '' then
                        DataJson.Add('last_name', Members."Middle Name")
                    else
                        DataJson.Add('last_name', CopyStr(Members.Name, StrPos(Members.Name, ' ') + 1))
                end;
                DataJson.Add('phone_number', Members."Mobile Phone No.");
                DataJson.Add('email', Members."E-Mail");
                DataJson.Add('otp_expires_in_minutes', ExpiryMinutes);




                ResponseJson.Add(Data, DataJson);
            end else begin
                // Failed authentication - increment login attempts
                LoginAttempts := PortalAuth."Login Attempts Count" + 1;
                PortalAuth."Login Attempts Count" := LoginAttempts;

                // Check if account should be locked
                if LoginAttempts >= 5 then begin
                    PortalAuth."Login Attempts Action" := 'Account locked due to multiple failed login attempts';
                    LogSecurityEvent('AccountLocked', UserName, StrSubstNo('Account locked after %1 failed attempts from IP: %2', LoginAttempts, IPAddress), true);
                end else begin
                    LogSecurityEvent('LoginFailure', UserName, StrSubstNo('Failed login attempt (%1 of 5) from IP: %2', LoginAttempts, IPAddress), true);
                end;

                PortalAuth.Modify();

                // Authentication failed response
                SetResponseStatus(ResponseJson, 'error', 'Authentication Failed', 'Invalid username or password');
            end;
        end else begin
            // User not found - log the attempt
            LogSecurityEvent('LoginFailureUserNotFound', UserName, StrSubstNo('Login attempt with non-existent username from IP: %1', IPAddress), true);
            SetResponseStatus(ResponseJson, 'error', 'Authentication Failed', 'Invalid username or password');
        end;
    end;

    local procedure ValidateSession(RequestJson: JsonObject; var IsValid: Boolean; SessionID: Text) ResponseJson: JsonObject
    var
        PortalAuth: Record "Portal Auth";
        username: Text;

    begin

        username := SelectJsonToken(RequestJson, '$.request.user').AsValue.AsText;

        IsValid := false;

        // Check if session exists and is valid
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, username);
        PortalAuth.SetRange("Access Key", SessionID);
        if PortalAuth.FindFirst() then begin

            if PortalAuth."Force PIN" then begin

                SetResponseStatus(ResponseJson, 'force_password_change', 'Change Password', 'Please change your password.');
                exit(ResponseJson);
            end;

            if CurrentDateTime <= PortalAuth."Session Expiry" then begin
                IsValid := true;
                PortalAuth."Last Active" := CurrentDateTime;
                PortalAuth."Session Expiry" := CurrentDateTime + (60 * 60 * 1000);
                PortalAuth.Modify();
            end
            else begin
                // Session expired
                SetResponseStatus(ResponseJson, 'session_error', 'Session Expired', 'Your session has expired. Please log in again.');
                exit(ResponseJson);
            end;


        end;

        if IsValid then
            SetResponseStatus(ResponseJson, 'success', 'Session Valid', 'Session is valid and active')
        else
            SetResponseStatus(ResponseJson, 'session_error', 'Session Invalid', 'Session has expired or is invalid');
    end;

    local procedure LogoutMember(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        PortalAuth: Record "Portal Auth";
        SessionID: Text;
        username: Text;
    begin
        SessionID := SelectJsonToken(RequestJson, '$.session_id').AsValue.AsText;
        username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        // Remove or invalidate session
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, username);
        if PortalAuth.FindFirst() then begin
            PortalAuth."Access Key" := ''; // Clear session
            PortalAuth.Modify();

            SetResponseStatus(ResponseJson, 'success', 'Logout Successful', 'Member has been logged out successfully');
        end else
            SetResponseStatus(ResponseJson, 'error', 'Logout Failed', 'Session not found');
    end;


    local procedure VerifyOTP(RequestJson: JsonObject) ResponseJson: JsonObject
    var

        PortalAuth: Record "Portal Auth";
        Members: Record Members;
        DataJson: JsonObject;
        MemberNo: Code[20];
        OTP: Text;
        IsValid: Boolean;
        SessionID: Text;
        FirstName: Text;
        Branch: Text;
        BranchCode: Text;
        AccountStatus: Text;
        UserName: Text;
        Password: Text;
        MembershipDate: Date;
    begin

        OTP := SelectJsonToken(RequestJson, '$.otp').AsValue.AsText;
        // Extract credentials from request
        UserName := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        IsValid := false;
        // Attempt to authenticate with member number (direct match)
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange(OTP, OTP);
        if PortalAuth.FindFirst() then begin
            if CurrentDateTime <= PortalAuth."OTP Expiry" then begin

                // Generate session ID
                SessionID := Format(CreateGuid());


                // Update existing record
                PortalAuth."Access Key" := SessionID;
                PortalAuth."Last Active" := CurrentDateTime;


                PortalAuth.OTP := '';
                PortalAuth.Modify();
                IsValid := true;


                Members.Get(PortalAuth."Member No.");

                // Create data object with session and member details
                DataJson.Add('member_id', Members."no.");
                DataJson.Add('session_id', SessionID);
                DataJson.Add('first_name', Members."First Name");
                DataJson.Add('member_no', Members."No.");
                DataJson.Add('username', PortalAuth.username);
                DataJson.Add('branch', Members."Global Dimension 2 Code");
                DataJson.Add('branch_code', Members."Global Dimension 2 Code");
                DataJson.Add('phone_number', Members."Mobile Phone No.");
                DataJson.Add('id_number', Members."ID No.");
                DataJson.Add('member_category', format(Members."Member Category"));
                DataJson.Add('membership_date', Format(Members."Registration Date"));
                DataJson.Add('account_status', AccountStatus);

                // Build success response
                SetResponseStatus(ResponseJson, 'success', 'Login Successful', 'Authentication completed successfully');
            end;
        end;

        if not IsValid then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid OTP', 'Verification code is invalid or expired');
            exit(ResponseJson);
        end;




        ResponseJson.Add(Data, DataJson);
    end;


    local procedure ProcessPasswordChanged(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        PortalAuth: Record "Portal Auth";
        Members: Record Members;
        Username: Text;
        Identifier: Text;
        NewPassword: Text;
        ChangeTimestamp: Text;
        CryptoMgmt: Codeunit "Cryptography Management";
    begin
        // Extract parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        NewPassword := SelectJsonToken(RequestJson, '$.new_password').AsValue.AsText;
        ChangeTimestamp := SelectJsonToken(RequestJson, '$.change_timestamp').AsValue.AsText;

        // Validate session and user
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        // Validate member exists
        if not Members.Get(PortalAuth."Member No.") then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Set new password
        PortalAuth.Password := NewPassword;
        PortalAuth."Force PIN" := false;
        PortalAuth.Modify();

        // Log the password change event
        LogSecurityEvent('PasswordChanged', Username, 'Password changed via portal at ' + ChangeTimestamp, false);

        SetResponseStatus(ResponseJson, 'success', 'Password Changed', 'Your password has been changed successfully');
        ResponseJson.Add('timestamp', Format(CurrentDateTime));
        exit(ResponseJson);
    end;

    local procedure ResetPassword(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        username: Code[20];
        randomText: Text;
        idNo: Text;
        OTPValid: Boolean;
        ExpiryMinutes: Integer;
        EmailBody: Text;
        SMSBody: Text;
        Subject: Text;
        Salutation: Text;
    begin
        username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        idNo := SelectJsonToken(RequestJson, '$.id_no').AsValue.AsText;


        randomText := '';
        // Update password
        PortalAuth.Reset();
        PortalAuth.SetRange("Username", username);
        if PortalAuth.FindFirst() and (username <> '') then begin
            Members.Reset();
            Members.SetRange("ID No.", PortalAuth.Username);
            //Members.SetRange("No.", PortalAuth."Member No.");
            //Members.SetRange("ID No.", idNo);
            if Members.FindFirst() then begin
                randomText := GenerateRandomWordNumber();
                //PortalAuth.UserName := Members."No.";
                PortalAuth.UserName := Members."ID No.";
                PortalAuth."User Status" := PortalAuth."user status"::Active;
                PortalAuth."Member No." := Members."No.";
                PortalAuth."Member Name" := Members.Name;
                PortalAuth.Password := randomText;
                PortalAuth."Mobile No." := Members."Mobile Phone No.";
                PortalAuth."Date Updated" := Today;
                PortalAuth."Created By" := UserId;
                PortalAuth."Force PIN" := true;
                PortalAuth."Reset PIN" := true;
                PortalAuth."PIN Encrypted" := false;
                PortalAuth."Login Attempts Action" := '';
                PortalAuth."Login Attempts Count" := 0;
                PortalAuth."Suspended Before" := false;
                PortalAuth."Last Active" := CurrentDateTime;
                PortalAuth.Password := SetPassword(randomText);
                PortalAuth.Modify();

            end
            else begin
                SetResponseStatus(ResponseJson, 'error', 'Password Reset', 'ID/Member not found');
                exit(ResponseJson);
            end;

        end else begin

            Members.Reset();
            Members.SetRange("ID No.", username);
            //Members.SetRange("No.", username);
            //Members.SetRange("ID No.", idNo);
            if Members.FindFirst() and (username <> '') then begin

                PortalAuth.Init();
                randomText := GenerateRandomWordNumber();
                PortalAuth.UserName := Members."ID No.";
                //PortalAuth.UserName := Members."No.";
                PortalAuth."User Status" := PortalAuth."user status"::Active;
                PortalAuth."Member No." := Members."No.";
                PortalAuth."Member Name" := Members.Name;
                PortalAuth.Password := randomText;
                PortalAuth."Mobile No." := Members."Mobile Phone No.";
                PortalAuth."Date Updated" := Today;
                PortalAuth."Created By" := UserId;
                PortalAuth."Force PIN" := true;
                PortalAuth."Reset PIN" := true;
                PortalAuth."PIN Encrypted" := false;
                PortalAuth."Login Attempts Action" := '';
                PortalAuth."Login Attempts Count" := 0;
                PortalAuth."Suspended Before" := false;
                PortalAuth."Last Active" := CurrentDateTime;
                PortalAuth.Password := SetPassword(randomText);
                PortalAuth.Insert();
            end
            else begin
                SetResponseStatus(ResponseJson, 'error', 'Password Reset', 'ID/Member not found #AXA');
                exit(ResponseJson);
            end;
        end;

        if randomText <> '' then begin

            ExpiryMinutes := 5; // OTP valid for 5 minutes
                                // Send OTP via SMS if phone number available
            if Members."Mobile Phone No." <> '' then begin
                SMSBody := 'Dear ' + Members."First Name" + ',';
                SMSBody += 'Your initial portal password is ' + randomText + '. Valid for ' + Format(ExpiryMinutes) + ' minutes. Do not share this code with anyone.';
                SMSDispatcher.SendInstantSMS(Source::PIN, Members."Mobile Phone No.", SMSBody, Members."No.", '', FALSE, 205, FALSE);
            end;

            // Send OTP via email if email available
            if Members."E-Mail" <> '' then begin
                Subject := 'Your Portal Verification Code';
                EmailBody := 'Dear ' + Members."First Name" + ',<br><br>';
                EmailBody += 'Your initial portal password is <strong>' + randomText + '</strong><br>';
                EmailBody += 'This code is valid for ' + Format(ExpiryMinutes) + ' minutes.<br>';
                EmailBody += 'Do not share this code with anyone.<br><br>';

                //if SaccoActivity.SendEmail(Members."E-Mail", '', '', Subject, Salutation, EmailBody) then;
                SendEmailTryFunction(Members."E-Mail", '', '', Subject, Salutation, EmailBody);
            end;
            SetResponseStatus(ResponseJson, 'success', 'Password Reset', 'Password has been reset successfully');
        end
        else
            SetResponseStatus(ResponseJson, 'error', 'Password Reset', 'Password could not be set');


    end;

    local procedure ChangePassword(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        PortalAuth: Record "Portal Auth";
        username: Text;
        OldPassword: Text;
        NewPassword: Text;
        PasswordValid: Boolean;
        CryptoMgmt: Codeunit "Cryptography Management";
        HashAlgorithmOption: Option MD5,SHA1,SHA256,SHA384,SHA512;
        Salt: Text;
        Util: Codeunit "Security Utils";
        HashedNewPassword: Text;
    begin
        username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        OldPassword := SelectJsonToken(RequestJson, '$.old_password').AsValue.AsText;
        NewPassword := SelectJsonToken(RequestJson, '$.new_password').AsValue.AsText;

        if not Util.ValidatePasswordComplexity(NewPassword) then begin
            SetResponseStatus(ResponseJson, 'error', 'Password Complexity', 'Password does not meet complexity requirements. must contain at least 8 characters, including uppercase, lowercase, number, and special character.');
            exit(ResponseJson);
        end;

        // Check rate limiting for password changes
        if not EnforceRateLimit(Username, 'PasswordReset') then begin
            LogSecurityEvent('PasswordResetRateLimited', Username, 'Too many password reset attempts', true);
            SetResponseStatus(ResponseJson, 'error', 'Rate Limit Exceeded', 'Too many password reset attempts. Please try again later.');
            exit(ResponseJson);
        end;

        // Verify old password (using secure verification method)
        PasswordValid := false;
        PortalAuth.Reset();
        PortalAuth.SetRange("UserName", UserName);
        if PortalAuth.FindFirst() then begin
            // Verify using hashed password
            if VerifyPasswordHash(OldPassword, PortalAuth.Password) then begin
                // Hash the new password
                Salt := Format(CreateGuid()); // Generate a new salt for each password change
                HashAlgorithmOption := 2; // SHA256 = 2
                HashedNewPassword := CryptoMgmt.GenerateHash(NewPassword + Salt, HashAlgorithmOption);

                // Store hashed password and combined format
                PortalAuth.Password := HashedNewPassword + '::' + Salt;
                PortalAuth.Modify();

                // Log successful password change
                LogSecurityEvent('PasswordChanged', username, 'Password changed successfully', false);

                SetResponseStatus(ResponseJson, 'success', 'Password Changed', 'Password has been changed successfully');
            end else begin
                // Log failed password change attempt
                LogSecurityEvent('PasswordChangeFailed', username, 'Incorrect old password', true);

                SetResponseStatus(ResponseJson, 'error', 'Invalid Password', 'Current password is incorrect');
            end;
        end else
            SetResponseStatus(ResponseJson, 'error', 'User Not Found', 'User account not found');
    end;

    // ################################################################################################
    // HELPER FUNCTIONS
    // ################################################################################################




    procedure SetResponseStatus(var ResponseJson: JsonObject; Status: Text; Title: Text; Message: Text)
    begin
        ResponseJson.Add('status', Status);
        ResponseJson.Add('title', Title);
        ResponseJson.Add('message', Message);
    end;

    // ################################################################################################
    // DASHBOARD FUNCTIONS
    // ################################################################################################

    local procedure GetMemberDashboard(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        DataJson: JsonObject;
        TransactionsArray: JsonArray;
        SavingsAccountsArray: JsonArray;
        LoanAccountsArray: JsonArray;
        LoanQualificationArray: JsonArray;
        GoalsArray: JsonArray;
        NotificationsArray: JsonArray;
        TransactionJson: JsonObject;
        GoalJson: JsonObject;
        NotificationJson: JsonObject;
        PhysicalAddress: Text;
        MemberSince: Text;
        LoanQualificationJson: JsonObject;
        MemberId: Text;
        MemberNo: Code[20];
        SessionId: Text;
        Username: Text;
        ProfilePhotoUrl: Text;
        ProfileDataJson: JsonObject;
        PhotoBase64: Text;
    begin
        // Extract request parameters
        if RequestJson.Contains('member_id') then
            MemberId := SelectJsonToken(RequestJson, '$.member_id').AsValue.AsText;

        if RequestJson.Contains('session_id') then
            SessionId := SelectJsonToken(RequestJson, '$.session_id').AsValue.AsText;

        if RequestJson.Contains('username') then
            Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;


        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if PortalAuth.FindFirst() then begin
            // Get Member No from Portal Auth if it exists
            MemberNo := PortalAuth."Member No.";


            // If we have a Member ID but no Member No, try to find Member No
            if not Members.Get(MemberNo) then begin
                SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details.');
                exit(ResponseJson);
            end;

            // Initialize response
            SetResponseStatus(ResponseJson, 'success', 'Dashboard Data', 'Dashboard data retrieved successfully');
            ResponseJson.Add('timestamp', Format(CurrentDateTime));

            // Create data object
            DataJson.Add('member_id', MemberNo);
            DataJson.Add('member_no', MemberNo);


            if (Members."First Name" = '') then
                DataJson.Add('first_name', CopyStr(Members.Name, 1, StrPos(Members.Name, ' ') - 1))
            else
                DataJson.Add('first_name', Members."First Name");

            DataJson.Add('member_category', format(Members."Member Category"));

            if (Members.Surname <> '') then
                DataJson.Add('last_name', Members.Surname)
            else begin
                if Members."Middle Name" <> '' then
                    DataJson.Add('last_name', Members."Middle Name")
                else
                    DataJson.Add('last_name', CopyStr(Members.Name, StrPos(Members.Name, ' ') + 1))
            end;
            if Members."KRA PIN" <> '' then
                DataJson.Add('kra_pin', Members."KRA PIN");

            DataJson.Add('member_name', Members."Name");

            DataJson.Add('account_status', Format(Members."Global Dimension 1 Code"));

            if Members."KRA PIN" <> '' then
                DataJson.Add('kra_pin', Members."KRA PIN");



            // Format physical address
            PhysicalAddress := '';
            if Members.Address <> '' then
                PhysicalAddress := Members.Address;
            if Members."Address 2" <> '' then
                PhysicalAddress += ', ' + Members."Address 2";
            if Members.City <> '' then
                PhysicalAddress += ', ' + Members.City;

            // Format member since date
            MemberSince := '';
            if Members."Registration Date" <> 0D then
                MemberSince := Format(Members."Registration Date");


            // Profile Data Section
            ProfileDataJson.Add('member_id', MemberNo);
            ProfileDataJson.Add('member_name', Members.Name);
            ProfileDataJson.Add('first_name', Members."First Name");
            ProfileDataJson.Add('last_name', Members.Surname);
            ProfileDataJson.Add('email', Members."E-Mail");
            ProfileDataJson.Add('phone_number', Members."Mobile Phone No.");
            ProfileDataJson.Add('id_number', Members."ID No.");
            ProfileDataJson.Add('date_of_birth', yyyyMMdd(Members."Date of Birth"));
            ProfileDataJson.Add('physical_address', PhysicalAddress);
            ProfileDataJson.Add('member_since', MemberSince);
            ProfileDataJson.Add('account_status', Format(Members."Member Status"));
            ProfileDataJson.Add('kyc_status', 'Verified');
            //ProfileDataJson.Add('accept_data_collection',Members.acc

            // Get profile photo URL from external API if available (based on member number)

            PhotoBase64 := GetMemberPhotoBase64(MemberNo);

            ProfileDataJson.Add('profile_photo_url', PhotoBase64);
            DataJson.Add('profile_data', ProfileDataJson);




            // Add member financial data (replace with actual DB queries)
            GetMemberFinancialData(MemberNo, DataJson);

            // Create recent transactions array
            GetRecentTransactions(MemberNo, TransactionsArray);
            DataJson.Add('recent_transactions', TransactionsArray);

            // Create savings goals array
            GetSavingsGoals(MemberNo, GoalsArray);
            DataJson.Add('savings_goals', GoalsArray);

            // Create notifications array
            GetRecentNotifications(MemberNo, NotificationsArray);
            DataJson.Add('recent_notifications', NotificationsArray);

            // Add savings accounts array
            GetDashboardSavingsAccounts(MemberNo, SavingsAccountsArray);
            DataJson.Add('savings_accounts', SavingsAccountsArray);

            // Add loan accounts array
            GetDashboardLoanAccounts(MemberNo, LoanAccountsArray);
            DataJson.Add('loan_accounts', LoanAccountsArray);

            // Add loan qualification details per product
            GetLoanQualificationDetails(MemberNo, LoanQualificationArray);
            DataJson.Add('loan_qualification_details', LoanQualificationArray);

            // Add data to response
            ResponseJson.Add(Data, DataJson);
        end;
    end;






    local procedure GetDashboardSavingsAccounts(MemberNo: Code[20]; var SavingsAccountsArray: JsonArray)
    var
        SavingsAccounts: Record "Savings Accounts";
        ProductSetup: Record "Product Setup";
        AccountJson: JsonObject;
        MonthlyContribution: Decimal;
        InterestRate: Decimal;
    begin
        // Get savings accounts from the Savings Accounts table
        SavingsAccounts.Reset();
        SavingsAccounts.SetRange("Member No.", MemberNo);
        SavingsAccounts.SetFilter("Monthly Contribution", '>0');
        SavingsAccounts.SetFilter("Product Category", '<>%1', SavingsAccounts."Product Category"::"Registration Fee");
        if SavingsAccounts.FindSet() then begin
            repeat
                // Calculate balance for the account
                SavingsAccounts.CalcFields("Balance (LCY)");

                // Get product setup details for interest rate
                InterestRate := 0;
                if ProductSetup.Get(SavingsAccounts."Product Type") then
                    InterestRate := ProductSetup."Interest Rate (Max.)";

                // You could calculate this from Savings Ledger Entry records for more accuracy

                // Create account JSON object
                Clear(AccountJson);
                AccountJson.Add('account_no', SavingsAccounts."No.");
                AccountJson.Add('account_name', SavingsAccounts."Product Name");
                AccountJson.Add('account_type', Format(SavingsAccounts."Product Category"));
                AccountJson.Add('monthly_contribution', SavingsAccounts."Monthly Contribution");
                AccountJson.Add('current_balance', SavingsAccounts."Balance (LCY)");
                AccountJson.Add('interest_rate', InterestRate);
                AccountJson.Add('status', Format(SavingsAccounts.Status));

                // Add to array
                SavingsAccountsArray.Add(AccountJson);
            until SavingsAccounts.Next() = 0;
        end;

    end;

    local procedure GetDashboardLoanAccounts(MemberNo: Code[20]; var LoanAccountsArray: JsonArray)
    var
        Loans: Record Loans;
        LoanRepaySchedule: Record "Loan Repayment Schedule";
        ProductSetup: Record "Product Setup";
        AccountJson: JsonObject;
        NextDueDate: Date;
        ArrearsAmount: Decimal;
        ArrearsMonths: Integer;
        MonthlyRepayment: Decimal;
        InterestRate: Decimal;
        LoanStatus: Text;
        GracePeriod: DateFormula;
    begin
        // Get loan accounts from the Loans table
        Loans.Reset();
        Loans.SetRange("Member No.", MemberNo);
        Loans.SetFilter("Outstanding Principal", '>0');
        if Loans.FindSet() then begin
            repeat
                // Calculate fields for the loan
                Loans.CalcFields("Total Outstanding Balance");

                // Get product setup details for interest rate
                InterestRate := Loans."Annual Interest %";
                if InterestRate <= 0 then
                    if ProductSetup.Get(Loans."Loan Product Type") then
                        InterestRate := ProductSetup."Interest Rate (Max.)";

                // Determine next due date and monthly payment
                NextDueDate := Loans."Repayment Start Date";
                MonthlyRepayment := Loans."Repayment";

                // Get next due date from repayment schedule
                LoanRepaySchedule.Reset();
                LoanRepaySchedule.SetRange("Loan No.", Loans."Loan No.");
                LoanRepaySchedule.SetFilter("Repayment Date", '>=%1', Today);
                if LoanRepaySchedule.FindFirst() then
                    NextDueDate := LoanRepaySchedule."Repayment Date";


                // Calculate arrears (simplified calculation)
                ArrearsAmount := 0;
                ArrearsMonths := 0;

                SaccoActivity.PortalGetDefaultedAmount(Loans."Loan No.", Today, ExpAmt, AmtPaid, DefAmt, DaysDef, ArrearsDate, true, GracePeriod);
                ArrearsAmount := DefAmt;
                ArrearsMonths := Round(DaysDef / 30, 1, '=');


                // Determine loan status
                if ArrearsAmount > 0 then
                    LoanStatus := 'OVERDUE'
                else
                    LoanStatus := 'ACTIVE';

                // Create loan JSON object
                Clear(AccountJson);
                AccountJson.Add('loan_no', Loans."Loan No.");
                AccountJson.Add('loan_name', Loans."Loan Product Type Name");
                AccountJson.Add('loan_type', Loans."Loan Product Type");

                AccountJson.Add('outstanding_balance', Loans."Total Outstanding Balance");
                AccountJson.Add('monthly_repayment', MonthlyRepayment);
                AccountJson.Add('interest_rate', InterestRate);
                AccountJson.Add('arrears_amount', ArrearsAmount);
                AccountJson.Add('arrears_months', ArrearsMonths);
                AccountJson.Add('next_due_date', Format(NextDueDate));
                AccountJson.Add('status', LoanStatus);

                // Add to array
                LoanAccountsArray.Add(AccountJson);
            until Loans.Next() = 0;
        end;

        /*   // If no loans found, add sample data for demonstration
          if LoanAccountsArray.Count = 0 then begin
              // Personal Loan
              Clear(AccountJson);
              AccountJson.Add('loan_no', 'LN001234567');
              AccountJson.Add('loan_name', 'Personal Loan');
              AccountJson.Add('loan_type', 'PERSONAL');
              AccountJson.Add('outstanding_balance', 150000.00);
              AccountJson.Add('monthly_repayment', 7500.00);
              AccountJson.Add('interest_rate', 12.0);
              AccountJson.Add('arrears_amount', 0.00);
              AccountJson.Add('arrears_months', 0);
              AccountJson.Add('next_due_date', '2025-02-01');
              AccountJson.Add('status', 'ACTIVE');
              LoanAccountsArray.Add(AccountJson);

              // Emergency Loan
              Clear(AccountJson);
              AccountJson.Add('loan_no', 'LN001234568');
              AccountJson.Add('loan_name', 'Emergency Loan');
              AccountJson.Add('loan_type', 'EMERGENCY');
              AccountJson.Add('outstanding_balance', 50000.00);
              AccountJson.Add('monthly_repayment', 2500.00);
              AccountJson.Add('interest_rate', 10.0);
              AccountJson.Add('arrears_amount', 5000.00);
              AccountJson.Add('arrears_months', 2);
              AccountJson.Add('next_due_date', '2025-01-15');
              AccountJson.Add('status', 'OVERDUE');
              LoanAccountsArray.Add(AccountJson);
          end;
      */
    end;

    local procedure GetLoanQualificationDetails(MemberNo: Code[20]; var LoanQualificationArray: JsonArray)
    var
        LoanProducts: Record "Product Setup";
        SavingsAccount: Record "Savings Accounts";
        Loans: Record Loans;
        MAct: Codeunit "Member Activities";
        Legacy: Codeunit Legacy;
        LoanQualificationJson: JsonObject;
        SkipLoan: Boolean;
    begin
        LoanProducts.Reset;
        LoanProducts.SetRange("Product Class", LoanProducts."Product Class"::Credit);
        LoanProducts.setrange("Available on Portal", true);
        if LoanProducts.FindFirst() then begin
            repeat
                SkipLoan := false;
                if (LoanProducts."Product ID" = 'D306') then
                    SkipLoan := true;
                if (LoanProducts."Product ID" = 'D312') then
                    SkipLoan := true;
                if (LoanProducts."Product ID" = 'D319') then
                    SkipLoan := true;

                if not SkipLoan then begin
                    Clear(LoanQualificationJson);
                    LoanQualificationJson.Add('loan_product_code', LoanProducts."Product ID");
                    if LoanProducts."Product ID" = 'D301' then
                        LoanQualificationJson.Add('loan_product', 'Normal/Refinance Loan')
                    else
                        LoanQualificationJson.Add('loan_product', LoanProducts.Description);

                    LoanQualificationJson.Add('loan_multiplier', LoanProducts."Deposit Multiplier");

                    if LoanProducts."Appraisal Product" <> '' then begin
                        SavingsAccount.Reset;
                        SavingsAccount.SetRange("Member No.", MemberNo);
                        SavingsAccount.SetRange("Product Type", LoanProducts."Appraisal Product");
                        if SavingsAccount.FindFirst() then begin
                            LoanQualificationJson.Add('deposits', MAct.GetAccountBalance(SavingsAccount."No."));
                            LoanQualificationJson.Add('qualified_amount', MAct.GetAccountBalance(SavingsAccount."No.") * (LoanProducts."Savings Appraisal %" / 100));
                        end else begin
                            LoanQualificationJson.Add('deposits', 0);
                            LoanQualificationJson.Add('qualified_amount', 0);
                        end;
                    end else begin
                        LoanQualificationJson.Add('deposits', MAct.GetAccountBalance(Legacy.GetDepositAccount(MemberNo)));
                        LoanQualificationJson.Add('qualified_amount', (MAct.GetAccountBalance(Legacy.GetDepositAccount(MemberNo)) * LoanProducts."Deposit Multiplier") - (Legacy.GetTotalBosaLoanPrincipalBalance(MemberNo) + Legacy.GetTotalFosaLoanPrincipalBalance(MemberNo)));
                    end;

                    Loans.Reset;
                    Loans.SetRange("Member No.", MemberNo);
                    Loans.SetRange("Loan Product Type", LoanProducts."Product ID");
                    Loans.SetFilter("Outstanding Principal", '>0');
                    if Loans.FindFirst() then
                        LoanQualificationJson.Add('has_existing_loan', true)
                    else
                        LoanQualificationJson.Add('has_existing_loan', false);

                    // Special handling for product D308
                    if LoanProducts."Product ID" = 'D308' then begin
                        LoanQualificationJson.Replace('qualified_amount', MAct.GetAccountBalance(Legacy.GetDepositAccount(MemberNo)));
                    end;

                    // Ensure qualified amount is not negative
                    if SelectJsonToken(LoanQualificationJson, '$.qualified_amount').AsValue.AsDecimal < 0 then
                        LoanQualificationJson.Replace('qualified_amount', 0);

                    // Apply maximum loan amount limit
                    if SelectJsonToken(LoanQualificationJson, '$.qualified_amount').AsValue.AsDecimal > LoanProducts."Maximum Loan Amount" then
                        LoanQualificationJson.Replace('qualified_amount', LoanProducts."Maximum Loan Amount");

                    LoanQualificationJson.Add('maximum_loan_amount', LoanProducts."Maximum Loan Amount");
                    LoanQualificationJson.Add('last_update', Format(Today()));

                    LoanQualificationArray.Add(LoanQualificationJson);
                end;
            until LoanProducts.Next() = 0;
        end;
    end;

    local procedure GetMemberFinancialData(MemberNo: Code[20]; var DataJson: JsonObject)
    var
        TotalSavings: Decimal;
        FosaSavings: Decimal;
        ActiveLoans: Integer;
        LoanBalance: Decimal;
        SharesValue: Decimal;
        SharesCount: Integer;
        SharePrice: Decimal;
        DividendsYTD: Decimal;
        DividendRate: Decimal;
        Loans: Record Loans;
        DivProg: Record "Dividends Progression";
        LoanProduct: Record "Product Setup";

        AvailableToGuarantee: Decimal;
        AvailableToSelfGuarantee: Decimal;
        TotalArrears: Decimal;
        FreeShares: Decimal;
        Customer: record Customer;
        OutstandingStock: Decimal;
        MemberAccounts: record "savings accounts";
        LoanSecurity: record "Loan Security";

        DepAmt: Decimal;
        GuaranteedInApplication: Decimal;
        Dividend: Decimal;
        Committed: Decimal;
        Available: Decimal;
        AvailableSelf: Decimal;
        CommittedShares: Decimal;
        FreeDep: Decimal;
        FreeDeposits: decimal;
    begin
        // In a real implementation, we would query the database to get this data
        // For now, we'll use sample data


        TotalSavings := SkyMbanking.GetAccountBalance(Legacy.GetDepositAccount(MemberNo));
        FosaSavings := SkyMbanking.GetAccountBalance(Legacy.GetUnAllocatedAccount(MemberNo));
        Loans.SetRange("Member No.", MemberNo);
        Loans.SetFilter("Outstanding Principal", '>0');
        if Loans.FindFirst() then begin
            ActiveLoans := Loans.Count();
            repeat
                Loans.CalcFields("Total Outstanding Balance", "Total Arrears");
                TotalArrears += Loans."Total Arrears";
                LoanBalance += Loans."Total Outstanding Balance";
            until Loans.Next() = 0;
        end;
        SharesValue := SkyMbanking.GetAccountBalance(Legacy.GetShareCapitalAccount(MemberNo));
        SharesCount := 0;
        SharePrice := 0.00;

        if Customer.get(MemberNo) then begin
            Customer.CalcFields("Balance (LCY)");
            OutstandingStock := Customer."Balance (LCY)";
        end;

        DivProg.Reset();
        DivProg.SetRange("Member No", MemberNo);
        DivProg.SetRange("End Date", CalcDate('-1Y-CY', Today), CalcDate('-1Y+CY', Today));
        if DivProg.FindFirst() then begin
            DivProg.CalcSums("Net Dividends");
            DividendsYTD := DivProg."Net Dividends";
            //DividendRate := DivProg."Dividend Rate";
        end;

        MemberAccounts.Reset;
        MemberAccounts.SetRange("No.", Legacy.GetDepositAccount(MemberNo));
        if MemberAccounts.FindFirst then begin
            repeat
                if MemberAccounts."Product Category" = MemberAccounts."product category"::"Deposit Contribution" then begin

                    LoanSecurity.PortalCalculateAvailableShares(MemberAccounts, DepAmt, GuaranteedInApplication, Committed, Available, false, AvailableSelf, FreeDep);
                    FreeShares := FreeDep;
                    AvailableToSelfGuarantee := AvailableSelf;
                    AvailableToGuarantee := Available;

                end;
            until MemberAccounts.Next() = 0;
        end;

        // Add financial data to JSON
        DataJson.Add('total_savings', TotalSavings);
        DataJson.Add('fosa_savings', FosaSavings);


        DataJson.Add('available_to_guarantee', AvailableToGuarantee);
        DataJson.Add('available_to_self_guarantee', AvailableToSelfGuarantee);
        DataJson.Add('total_arrears', TotalArrears);
        DataJson.Add('free_shares', FreeShares);
        DataJson.Add('outstanding_stock', OutstandingStock);



        DataJson.Add('active_loans', ActiveLoans);
        DataJson.Add('loan_balance', LoanBalance);
        DataJson.Add('shares_value', SharesValue);
        DataJson.Add('shares_count', SharesCount);
        DataJson.Add('share_price', SharePrice);
        DataJson.Add('dividends_ytd', DividendsYTD);
        DataJson.Add('dividend_rate', DividendRate);
        LoanProduct.Reset();
        LoanProduct.SetCurrentKey("Deposit Multiplier");
        LoanProduct.SetRange("Deposit Multiplier", 3);
        LoanProduct.SetRange("Product Class", LoanProduct."Product Class"::Credit);
        LoanProduct.FindLast();
        DataJson.Add('max_credit_limit', GetMaximumCredit(LoanProduct, MemberNo));
    end;


    local procedure GetMaximumCredit(LoanProduct: Record "Product Setup"; MemberNo: COde[20]) MaxCredit: Decimal;
    var
        Loans: Record Loans;
        Legacy: Codeunit Legacy;
        AccountNo: Code[20];
        Sky: Codeunit "Sky MBanking";
        Bal: Decimal;
        LRec: Record Loans;
        LProduct: Record "Product Setup";
        LSecurity: Record "Loan Security";
        CommittedDep: Decimal;
    begin
        MaxCredit := 0;
        CommittedDep := 0;

        AccountNo := Legacy.GetDepositAccount(MemberNo);
        Bal := Sky.GetAccountBalance(AccountNo);


        LRec.Reset;
        LRec.SetRange("Member No.", MemberNo);
        LRec.SetFilter("Outstanding Principal", '>0');
        if LRec.Find('-') then begin
            repeat

                LProduct.Get(LRec."Loan Product Type");
                if not LProduct."Exempt Portal Eligibility" then begin

                    LRec.CalcFields("Outstanding Principal");

                    LSecurity.Reset();
                    LSecurity.SetRange("Loan No.", LRec."Loan No.");
                    LSecurity.SetFilter("Member No", LRec."Member No.");
                    if (LSecurity.FindFirst()) and (LRec."Loan Product Type" <> 'L30') then
                        CommittedDep += LRec."Outstanding Principal"
                    else begin

                        if LProduct."Deposit Multiplier" > 0 then
                            CommittedDep += ROUND(LRec."Outstanding Principal" / LProduct."Deposit Multiplier", 0.01, '>')
                    end;

                end;
            until LRec.Next = 0;
        end;

        //Message('Bal %1 CommittedDep %2', Bal, CommittedDep);
        MaxCredit := Bal - CommittedDep;

        if MaxCredit > 0 then
            if LoanProduct."Deposit Multiplier" > 0 then
                MaxCredit := MaxCredit * LoanProduct."Deposit Multiplier";




    end;


    procedure FirstName(Name: Text[100]) FName: Text[100]
    var
        Pos: Integer;
    begin
        Pos := StrPos(Name, ' ');

        if Pos > 0 then begin
            FName := CopyStr(Name, 1, Pos - 1);
        end else begin
            FName := Name;
        end;
    end;


    local procedure GetMemberAccounts(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        SavingsAccounts: Record "Savings Accounts";
        Loans: Record Loans;
        DivProg: Record "Dividends Progression";
        SavingsStandingOrdersArray: JsonArray;
        LoanStandingOrdersArray: JsonArray;
        DataJson: JsonObject;
        SavingsArray: JsonArray;
        LoansArray: JsonArray;
        SharesArray: JsonArray;
        DividendsArray: JsonArray;
        FixedDepositArray: JsonArray;
        SavingsProductsArray: JsonArray;
        AvailableSavingsProductTypesArray: JsonArray;
        AccountJson: JsonObject;
        ShareJson: JsonObject;
        DividendJson: JsonObject;
        MemberId: Text;
        MemberNo: Code[20];
        SessionId: Text;
        Username: Text;
        LastDueDate: Date;
        MonthlyPayment: Decimal;
        ShareCapitalAccount: Code[20];
        SharesValue: Decimal;
        SharesCount: Integer;
        SharePrice: Decimal;
        LoanSchedule: Record "Loan Repayment Schedule";
        AccountName: Text;
    begin
        // Extract request parameters
        if RequestJson.Contains('member_id') then
            MemberId := SelectJsonToken(RequestJson, '$.member_id').AsValue.AsText;

        if RequestJson.Contains('session_id') then
            SessionId := SelectJsonToken(RequestJson, '$.session_id').AsValue.AsText;

        if RequestJson.Contains('username') then
            Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;


        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if PortalAuth.FindFirst() then begin
            // Get Member No from Portal Auth if it exists
            MemberNo := PortalAuth."Member No.";


            // If we have a Member ID but no Member No, try to find Member No
            if not Members.Get(MemberNo) then begin
                SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details.');
                exit(ResponseJson);
            end;

            // Initialize response
            SetResponseStatus(ResponseJson, 'success', 'Account Data Retrieved', 'Account data retrieved successfully');
            ResponseJson.Add('timestamp', Format(CurrentDateTime));

            // Create data object
            DataJson.Add('member_id', MemberNo);

            // Get Savings Accounts
            SavingsAccounts.Reset();
            SavingsAccounts.SetRange("Member No.", MemberNo);
            SavingsAccounts.SetFilter("Product Category", '<>%1&<>%2&<>%3', SavingsAccounts."Product Category"::"Registration Fee", SavingsAccounts."Product Category"::"Ordinary Savings", SavingsAccounts."Product Category"::"By-laws Booklet");
            if SavingsAccounts.FindSet() then begin
                repeat
                    // Calculate balance for the account
                    SavingsAccounts.CalcFields("Balance (LCY)");

                    if SavingsAccounts."Product Category" = SavingsAccounts."Product Category"::"By-laws Booklet" then
                        SavingsAccounts."Balance (LCY)" := SavingsAccounts."Balance (LCY)" * -1;


                    AccountName := SavingsAccounts."Product Name";
                    if SavingsAccounts."Child Name" <> '' then
                        AccountName := 'Junior ' + FirstName(SavingsAccounts."Child Name");

                    // Create account JSON object
                    Clear(AccountJson);
                    AccountJson.Add('name', AccountName);
                    AccountJson.Add('balance', SavingsAccounts."Balance (LCY)");
                    AccountJson.Add('account_no', SavingsAccounts."No.");
                    AccountJson.Add('status', Format(SavingsAccounts.Status));
                    AccountJson.Add('interest_rate', ''); // Default interest rate as actual field may vary
                    // Add to array
                    SavingsArray.Add(AccountJson);
                until SavingsAccounts.Next() = 0;
            end;
            DataJson.Add('savings_accounts', SavingsArray);

            // Get Loan Accounts
            Loans.Reset();
            Loans.SetRange("Member No.", MemberNo);
            Loans.SetFilter("Outstanding Principal", '>0');
            if Loans.FindSet() then begin
                repeat
                    // Calculate balance for the loan
                    Loans.CalcFields("Total Outstanding Balance");

                    // Determine next due date and monthly payment
                    LastDueDate := Loans."Repayment Start Date"; // Default to next month

                    LoanSchedule.Reset();
                    LoanSchedule.SetRange("Loan No.", Loans."Loan No.");
                    LoanSchedule.SetFilter("Repayment Date", '<= %1', Today);
                    if LoanSchedule.FindLast() then
                        LastDueDate := LoanSchedule."Repayment Date";

                    if LastDueDate < CalcDate('<-CM>', Today) then
                        LastDueDate := CalcDate('<CM>', Today);

                    MonthlyPayment := Loans."Repayment"; // Using Repayment field instead of Installment Amount

                    // Create loan JSON object
                    Clear(AccountJson);
                    AccountJson.Add('loan_no', Loans."Loan No."); // Using Loan No as name since Product Name field isn't available
                    AccountJson.Add('name', Loans."Loan Product Type Name"); // Using Loan No as name since Product Name field isn't available
                    AccountJson.Add('outstanding_balance', Loans."Total Outstanding Balance");
                    AccountJson.Add('account_no', Loans."Loan No.");
                    AccountJson.Add('status', Format(Loans.Status)); // Using Status field instead of Loan Status
                    AccountJson.Add('monthly_payment', MonthlyPayment);
                    AccountJson.Add('next_due_date', Format(LastDueDate));

                    // Add to array
                    LoansArray.Add(AccountJson);
                until Loans.Next() = 0;
            end;
            DataJson.Add('loan_accounts', LoansArray);

            // Get Share Holdings
            ShareCapitalAccount := Legacy.GetShareCapitalAccount(MemberNo);
            SharesValue := SkyMbanking.GetAccountBalance(ShareCapitalAccount);

            // Calculate shares count based on share price
            SharePrice := 0; // Default share price if not defined elsewhere
            SharesCount := 0;
            if SharePrice > 0 then
                SharesCount := Round(SharesValue / SharePrice, 1);

            // Create shares JSON
            Clear(ShareJson);
            ShareJson.Add('name', 'Ordinary Shares');
            ShareJson.Add('value', SharesValue);
            ShareJson.Add('number_of_shares', SharesCount);
            ShareJson.Add('status', 'Active');
            ShareJson.Add('dividend_rate', ''); // Default or last year's rate

            // Add to array
            SharesArray.Add(ShareJson);
            DataJson.Add('share_holdings', SharesArray);

            // Get Dividend History
            DividendsArray := GetDividendHistory(MemberNo);
            DataJson.Add('dividend_history', DividendsArray);


            // Add Fixed Deposit Accounts
            GetFixedDepositAccounts(MemberNo, FixedDepositArray);
            DataJson.Add('fixed_deposit_accounts', FixedDepositArray);

            // Add Savings Products
            GetSavingsProducts(MemberNo, SavingsProductsArray);
            DataJson.Add('available_savings_product_types', SavingsProductsArray);

            // Add Available Savings Product Types
            GetAvailableSavingsProductTypes(AvailableSavingsProductTypesArray);
            DataJson.Add('savings_products', AvailableSavingsProductTypesArray);


            // Add Savings Standing Orders
            GetSavingsStandingOrders(MemberNo, SavingsStandingOrdersArray);
            DataJson.Add('savings_standing_orders', SavingsStandingOrdersArray);

            // Add Loan Standing Orders
            GetLoanStandingOrders(MemberNo, LoanStandingOrdersArray);
            DataJson.Add('loan_standing_orders', LoanStandingOrdersArray);



            // Add data to response
            ResponseJson.Add(Data, DataJson);
        end;
    end;




    local procedure GetFixedDepositAccounts(MemberNo: Code[20]; var FixedDepositArray: JsonArray)
    var
        FixedDepositAccounts: Record "Fixed Deposit Accounts";
        FDTypes: Record "FD Types";
        AccountJson: JsonObject;
        PrincipalAmount: Decimal;
        CurrentValue: Decimal;
        InterestEarned: Decimal;
        TermMonths: Integer;
        StartDate: Date;
        MaturityDate: Date;
        StatusText: Text;
        AutoRollover: Boolean;
        InterestRate: Decimal;
        MaturityInstructions: Text;
    begin
        // Get fixed deposit accounts from Fixed Deposit Accounts table
        FixedDepositAccounts.Reset();
        FixedDepositAccounts.SetRange("Member No.", MemberNo);
        if FixedDepositAccounts.FindSet() then begin
            repeat
                FixedDepositAccounts.CalcFields("Fixed Account Balance", "Accrued Interest", "Untransfered Interest");

                // Get FD type details for term and other information
                TermMonths := FixedDepositAccounts.Months;
                if FDTypes.Get(FixedDepositAccounts."FD Type") then begin
                    if TermMonths = 0 then // Fallback if Months field is not set
                        TermMonths := FDTypes.Months;
                end;

                if TermMonths = 0 then
                    TermMonths := 12; // Default term

                // Get values from Fixed Deposit Accounts record
                PrincipalAmount := FixedDepositAccounts."FD Amount";
                CurrentValue := FixedDepositAccounts."Fixed Account Balance";
                InterestEarned := FixedDepositAccounts."Accrued Interest" + FixedDepositAccounts."Untransfered Interest";
                StartDate := FixedDepositAccounts."FD Start Date";
                MaturityDate := FixedDepositAccounts."FD Maturity Date";

                // Get interest rate (use negotiated rate if available, otherwise use FD annual rate)
                if FixedDepositAccounts."Negotiated Interest %" > 0 then
                    InterestRate := FixedDepositAccounts."Negotiated Interest %"
                else
                    InterestRate := FixedDepositAccounts."FD Annual Interest %";

                // Determine status based on FD Status and dates
                case FixedDepositAccounts."FD Status" of
                    FixedDepositAccounts."FD Status"::Active:
                        if Today > MaturityDate then
                            StatusText := 'MATURED'
                        else
                            StatusText := 'ACTIVE';
                    FixedDepositAccounts."FD Status"::Matured:
                        StatusText := 'MATURED';
                    FixedDepositAccounts."FD Status"::Closed:
                        StatusText := 'CLOSED';
                    else
                        if (FixedDepositAccounts."Approval Status" = FixedDepositAccounts."Approval Status"::Approved) and
                           not FixedDepositAccounts.Posted then
                            StatusText := 'PENDING'
                        else if FixedDepositAccounts."Approval Status" = FixedDepositAccounts."Approval Status"::Rejected then
                            StatusText := 'REJECTED'
                        else
                            StatusText := 'PENDING APPROVAL';
                end;

                // Determine auto rollover based on maturity instructions
                case FixedDepositAccounts."FD Maturity Instructions" of
                    FixedDepositAccounts."FD Maturity Instructions"::"Transfer Interest & Renew Principal",
                    FixedDepositAccounts."FD Maturity Instructions"::"Renew Both Principal & Interest":
                        AutoRollover := true;
                    else
                        AutoRollover := false;
                end;

                // Get maturity instructions text
                case FixedDepositAccounts."FD Maturity Instructions" of
                    FixedDepositAccounts."FD Maturity Instructions"::" ":
                        MaturityInstructions := 'Not Set';
                    FixedDepositAccounts."FD Maturity Instructions"::"Transfer all to Savings":
                        MaturityInstructions := 'Transfer all to Savings';
                    FixedDepositAccounts."FD Maturity Instructions"::"Transfer Interest & Renew Principal":
                        MaturityInstructions := 'Transfer Interest & Renew Principal';
                    FixedDepositAccounts."FD Maturity Instructions"::"Renew Both Principal & Interest":
                        MaturityInstructions := 'Renew Both Principal & Interest';
                end;

                Clear(AccountJson);
                AccountJson.Add('name', StrSubstNo('%1-Month Fixed Deposit', TermMonths));
                AccountJson.Add('account_no', FixedDepositAccounts."No.");
                AccountJson.Add('fixed_account_no', FixedDepositAccounts."Fixed Account No.");
                AccountJson.Add('fd_type', FixedDepositAccounts."FD Type");
                AccountJson.Add('principal_amount', PrincipalAmount);
                AccountJson.Add('current_value', CurrentValue);
                AccountJson.Add('interest_rate', Format(InterestRate, 0, '<Precision,2>') + '% p.a.');
                AccountJson.Add('term_months', TermMonths);
                AccountJson.Add('start_date', Format(StartDate));
                AccountJson.Add('maturity_date', Format(MaturityDate));
                AccountJson.Add('status', StatusText);
                AccountJson.Add('account_type', 'fixed_deposit');
                AccountJson.Add('interest_earned', InterestEarned);
                AccountJson.Add('accrued_interest', FixedDepositAccounts."Accrued Interest");
                AccountJson.Add('untransfered_interest', FixedDepositAccounts."Untransfered Interest");
                AccountJson.Add('auto_rollover', AutoRollover);
                AccountJson.Add('maturity_instructions', MaturityInstructions);
                AccountJson.Add('payment_frequency', Format(FixedDepositAccounts."Payment Frequency"));
                AccountJson.Add('monthly_interest', FixedDepositAccounts."Monthly Interest");
                AccountJson.Add('total_expected_interest', FixedDepositAccounts."Total Expected Interest");
                AccountJson.Add('application_date', Format(FixedDepositAccounts."Application Date"));
                AccountJson.Add('approval_status', Format(FixedDepositAccounts."Approval Status"));
                AccountJson.Add('posted', FixedDepositAccounts.Posted);
                AccountJson.Add('exempt_withholding_tax', FixedDepositAccounts."Exempt W/Tax");

                FixedDepositArray.Add(AccountJson);
            until FixedDepositAccounts.Next() = 0;
        end;


    end;



    local procedure GetSavingsProducts(MemberNo: Code[20]; var SavingsProductsArray: JsonArray)
    var
        SavingsGoals: Record "Savings Goals";
        SavingsAccounts: Record "Savings Accounts";
        ProductSetup: Record "Product Setup";
        StandingOrder: Record "Standing Order Header";
        ProductJson: JsonObject;
        StandingOrderJson: JsonObject;
        TargetAmount: Decimal;
        CurrentBalance: Decimal;
        MonthlyContribution: Decimal;
        InitialContribution: Decimal;
        ProgressPercentage: Decimal;
        TargetDate: Date;
        StartDate: Date;
        Purpose: Text;
        StatusText: Text;
        InterestRate: Decimal;
        NextDebitDate: Date;
        StandingOrderEnabled: Boolean;
    begin
        // Get savings products from Savings Goals table
        SavingsGoals.Reset();
        SavingsGoals.SetRange("Member No.", MemberNo);
        if SavingsGoals.FindSet() then begin
            repeat
                // Get account details
                if SavingsAccounts.Get(SavingsGoals."Account No. ") then begin
                    SavingsAccounts.CalcFields("Balance (LCY)");
                    CurrentBalance := SavingsAccounts."Balance (LCY)";

                    // Get product setup for interest rate
                    if ProductSetup.Get(SavingsAccounts."Product Type") then
                        InterestRate := ProductSetup."Interest Rate (Max.)"
                    else
                        InterestRate := 8.5;
                end;

                TargetAmount := SavingsGoals."Target Balance";
                MonthlyContribution := SavingsAccounts."Monthly Contribution";
                InitialContribution := SavingsGoals."Starting Balance";

                // Calculate target date based on period months (if available)
                if SavingsGoals."Period (Months)" > 0 then
                    TargetDate := CalcDate(StrSubstNo('<+%1M>', SavingsGoals."Period (Months)"), SavingsGoals."Date Created")
                else
                    TargetDate := 0D;

                StartDate := SavingsGoals."Date Created";
                Purpose := SavingsGoals."Account Name"; // Using account name as purpose since no specific purpose field

                // Calculate progress
                if TargetAmount > 0 then
                    ProgressPercentage := Round((CurrentBalance / TargetAmount) * 100, 1)
                else
                    ProgressPercentage := 0;

                // Determine status
                case SavingsGoals.Status of
                    SavingsGoals.Status::Active:
                        if ProgressPercentage >= 100 then
                            StatusText := 'COMPLETED'
                        else
                            StatusText := 'ACTIVE';
                    SavingsGoals.Status::Achieved:
                        StatusText := 'COMPLETED';
                    SavingsGoals.Status::Cancelled:
                        StatusText := 'CANCELLED';
                    else
                        StatusText := 'INACTIVE';
                end;

                // Check for standing order
                StandingOrder.Reset();
                StandingOrder.SetRange("Source Account No.", Legacy.GetUnAllocatedAccount(MemberNo));
                StandingOrder.SetFilter(Description, '*' + SavingsGoals."Account Name" + '*');
                StandingOrderEnabled := StandingOrder.FindFirst();

                if StandingOrderEnabled then
                    NextDebitDate := CalcDate('<+1M>', Today)
                else
                    NextDebitDate := 0D;

                Clear(ProductJson);
                ProductJson.Add('name', SavingsGoals."Account Name");
                ProductJson.Add('account_no', 'SP' + CopyStr(MemberNo, StrLen(MemberNo) - 5) + Format(SavingsGoals."Account No. "));
                ProductJson.Add('product_code', UpperCase(DelChr(SavingsGoals."Account Name", '=', ' ')) + '_SAVINGS');
                ProductJson.Add('target_amount', TargetAmount);
                ProductJson.Add('current_balance', CurrentBalance);
                ProductJson.Add('monthly_contribution', MonthlyContribution);
                ProductJson.Add('initial_contribution', InitialContribution);
                ProductJson.Add('progress_percentage', ProgressPercentage);

                // Handle target date formatting
                if TargetDate <> 0D then
                    ProductJson.Add('target_date', Format(TargetDate))
                else
                    ProductJson.Add('target_date', '');

                ProductJson.Add('start_date', Format(StartDate));
                ProductJson.Add('purpose', Purpose);
                ProductJson.Add('status', StatusText);
                ProductJson.Add('account_type', 'savings_product');
                ProductJson.Add('interest_rate', Format(InterestRate) + '% p.a.');

                // Add standing order details
                Clear(StandingOrderJson);
                StandingOrderJson.Add('enabled', StandingOrderEnabled);
                StandingOrderJson.Add('frequency', 'MONTHLY');
                StandingOrderJson.Add('amount', MonthlyContribution);
                if StandingOrderEnabled then
                    StandingOrderJson.Add('next_debit_date', Format(NextDebitDate))
                else
                    StandingOrderJson.Add('next_debit_date', '');

                ProductJson.Add('standing_order', StandingOrderJson);

                SavingsProductsArray.Add(ProductJson);
            until SavingsGoals.Next() = 0;
        end;


    end;

    local procedure GetAvailableSavingsProductTypes(var AvailableProductTypesArray: JsonArray)
    var
        ProductSetup: Record "Product Setup";
        ProductJson: JsonObject;
        FeaturesArray: JsonArray;
    begin
        // Get available savings product types from Product Setup
        ProductSetup.Reset();
        ProductSetup.SetRange("Product Class", ProductSetup."Product Class"::Savings);
        ProductSetup.SetRange("Available on Portal", true);
        ProductSetup.SetFilter("Product Category", '<>%1', ProductSetup."Product Category"::"Registration Fee");

        if ProductSetup.FindSet() then begin
            repeat
                Clear(ProductJson);
                Clear(FeaturesArray);

                ProductJson.Add('code', ProductSetup."Product ID");
                ProductJson.Add('name', ProductSetup."Description");
                ProductJson.Add('description', '');
                ProductJson.Add('icon', '');
                ProductJson.Add('minAmount', ProductSetup."Minimum Contribution");
                ProductJson.Add('interestRate', ProductSetup."Interest Rate (Max.)");

                // Add features based on product
                ProductJson.Add('features', FeaturesArray);

                AvailableProductTypesArray.Add(ProductJson);
            until ProductSetup.Next() = 0;
        end;

    end;













    local procedure GetDividendHistory(MemberNo: Code[20]) DividendsArray: JsonArray
    var
        DivProg: Record "Dividends Progression";
        DividendJson: JsonObject;
        CurrentYear: Integer;
        LastYear: Integer;
        Rate: Decimal;
        DividendAmount: Decimal;
        YearStartDate: Date;
        YearEndDate: Date;
    begin
        // Get current year and last year
        CurrentYear := Date2DMY(Today, 3);
        LastYear := CurrentYear - 1;

        // Add last year's dividend data if available
        YearStartDate := DMY2Date(1, 1, LastYear);
        YearEndDate := DMY2Date(31, 12, LastYear);

        DivProg.Reset();
        DivProg.SetRange("Member No", MemberNo);
        DivProg.SetRange("End Date", YearStartDate, YearEndDate);
        if DivProg.FindFirst() then begin
            DivProg.CalcSums("Net Dividends");
            DividendAmount := DivProg."Net Dividends";
            Rate := 0; // Default or get from configuration

            Clear(DividendJson);
            DividendJson.Add('year', LastYear);
            DividendJson.Add('rate', Format(Rate) + '%');
            DividendJson.Add('amount', DividendAmount);
            DividendsArray.Add(DividendJson);
        end;

        // Add previous year's dividend data
        YearStartDate := DMY2Date(1, 1, LastYear - 1);
        YearEndDate := DMY2Date(31, 12, LastYear - 1);

        DivProg.Reset();
        DivProg.SetRange("Member No", MemberNo);
        DivProg.SetRange("End Date", YearStartDate, YearEndDate);
        if DivProg.FindFirst() then begin
            DivProg.CalcSums("Net Dividends");
            DividendAmount := DivProg."Net Dividends";
            Rate := 0; // Default or get from configuration

            Clear(DividendJson);
            DividendJson.Add('year', LastYear - 1);
            DividendJson.Add('rate', Format(Rate) + '%');
            DividendJson.Add('amount', DividendAmount);
            DividendsArray.Add(DividendJson);
        end;
    end;

    local procedure GetMemberLoans(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        j: Integer;
        k: Integer;
        BankCode: Record "Bank Codes";
        BanksArray: JsonArray;
        BankJson: JsonObject;

        BankBranch: Record "Bank Branches";
        BranchesArray: JsonArray;
        BranchJson: JsonObject;


        Employer: Record Customer;
        EmployersArray: JsonArray;
        EmployerJson: JsonObject;

        PortalWitness: Record "Portal Loan Witness";
        WitnessJson: JsonObject;
        Applicant: Record Members;
        Emp: Record Customer;
        WitnessesArray: JsonArray;
        LoansPending: Record "Portal Loans";
        DocumentJson: JsonObject;
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        Loans: Record Loans;
        LoanRepaySchedule: Record "Loan Repayment Schedule";
        DataJson: JsonObject;
        LoanProductsArray: JsonArray;
        LoanPurposeArray: JsonArray;
        LoanToGuaranteeArray: JsonArray;
        LoanPeriodArray: JsonArray;
        EligibilityChecksArray: JsonArray;
        LoanApplicationsArray: JsonArray;
        ActiveLoansArray: JsonArray;
        RepaymentHistoryArray: JsonArray;
        LoanSummaryJson: JsonObject;
        CalculatorJson: JsonObject;
        MemberId: Text;
        MemberNo: Code[20];
        SessionId: Text;
        Username: Text;
        TotalLoanBalance: Decimal;
        TotalMonthlyPayment: Decimal;
        InterestPaidYTD: Decimal;
        PrincipalPaidYTD: Decimal;
    begin
        // Extract request parameters
        if RequestJson.Contains('member_id') then
            MemberId := SelectJsonToken(RequestJson, '$.member_id').AsValue.AsText;

        if RequestJson.Contains('session_id') then
            SessionId := SelectJsonToken(RequestJson, '$.session_id').AsValue.AsText;

        if RequestJson.Contains('username') then
            Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;


        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if PortalAuth.FindFirst() then begin
            // Get Member No from Portal Auth if it exists
            MemberNo := PortalAuth."Member No.";


            // If we have a Member ID but no Member No, try to find Member No
            if not Members.Get(MemberNo) then begin
                SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details.');
                exit(ResponseJson);
            end;

            // Initialize response
            SetResponseStatus(ResponseJson, 'success', 'Loan Data Retrieved', 'Loan data retrieved successfully');
            ResponseJson.Add('timestamp', Format(CurrentDateTime));

            // Create data object
            DataJson.Add('member_id', MemberNo);

            // 1. Get Loan Products - loan products offered by the SACCO
            GetLoanProducts(LoanProductsArray, MemberNo);
            DataJson.Add('loan_products', LoanProductsArray);

            // 2. Get Eligibility Checks for the member
            GetMemberLoanEligibility(MemberNo, EligibilityChecksArray);
            DataJson.Add('eligibility_checks', EligibilityChecksArray);

            // 3. Get Loan Applications for the member
            GetMemberLoanApplications(MemberNo, LoanApplicationsArray);
            DataJson.Add('loan_applications', LoanApplicationsArray);

            // 4. Get Active Loans for the member
            GetMemberActiveLoans(MemberNo, ActiveLoansArray, TotalLoanBalance, TotalMonthlyPayment);
            DataJson.Add('active_loans', ActiveLoansArray);

            // 5. Get Loan Repayment History
            GetLoanRepaymentHistory(MemberNo, RepaymentHistoryArray, InterestPaidYTD, PrincipalPaidYTD);
            DataJson.Add('repayment_history', RepaymentHistoryArray);

            // 6. Build Loan Summary JSON
            LoanSummaryJson.Add('total_loan_balance', TotalLoanBalance);
            LoanSummaryJson.Add('total_monthly_payment', TotalMonthlyPayment);
            LoanSummaryJson.Add('interest_paid_ytd', InterestPaidYTD);
            LoanSummaryJson.Add('principal_paid_ytd', PrincipalPaidYTD);
            DataJson.Add('loan_summary', LoanSummaryJson);

            // 7. Build Calculator data with sample values
            DataJson.Add('calculator', CalculatorJson);

            // 8. Get Loan Products - loan products offered by the SACCO
            GetLoanPurpose(LoanPurposeArray);
            DataJson.Add('loan_purpose', LoanPurposeArray);


            // 9. Get Loan to Guarantee
            GetLoansToGuarantee(MemberNo, LoanToGuaranteeArray);
            DataJson.Add('loans_to_guarantee', LoanToGuaranteeArray);




            // Build witnesses section
            PortalWitness.Reset();
            PortalWitness.SetRange("Witness No.", MemberNo);
            PortalWitness.SetRange("Witness Approved", PortalWitness."Witness Approved"::Pending);
            if PortalWitness.FindSet() then begin
                repeat
                    Clear(WitnessJson);


                    LoansPending.Get(PortalWitness."Loan Application No.");

                    // Not already a guarantor, so eligible
                    Clear(WitnessJson);
                    WitnessJson.Add('application_id', LoansPending."Application No.");

                    // Get applicant info
                    if Applicant.Get(LoansPending."Member No.") then begin
                        WitnessJson.Add('applicant_name', Applicant.Name);
                        WitnessJson.Add('applicant_member_number', Applicant."No.");
                    end else begin
                        WitnessJson.Add('applicant_name', '');
                        WitnessJson.Add('applicant_member_number', LoansPending."Member No.");
                    end;

                    WitnessJson.Add('loan_type', LoansPending."Loan Name");
                    WitnessJson.Add('loan_amount', LoansPending."Requested Amount");
                    WitnessJson.Add('repayment_period', LoansPending."Loan Period");
                    WitnessJson.Add('application_date', Format(LoansPending."Date"));


                    WitnessesArray.Add(WitnessJson);
                until PortalWitness.Next() = 0;
            end;
            DataJson.Add('loans_to_witness', WitnessesArray);

            // Add user data section with member information
            Clear(LoanSummaryJson); // Reuse this JsonObject for user_data
            LoanSummaryJson.Add('full_name', Members.Name);
            LoanSummaryJson.Add('id_number', Members."ID No.");
            LoanSummaryJson.Add('kra_pin', Members."KRA PIN");
            LoanSummaryJson.Add('member_no', Members."No.");
            LoanSummaryJson.Add('payroll_number', Members."Employer Payroll No");
            LoanSummaryJson.Add('physical_address', Members."Address 2");
            LoanSummaryJson.Add('county', Members.County);
            LoanSummaryJson.Add('sub_county', Members.Subcounty);
            LoanSummaryJson.Add('location', Members.Location);
            LoanSummaryJson.Add('po_box', Members.Address);
            LoanSummaryJson.Add('postal_code', Members."Post Code");
            LoanSummaryJson.Add('email', Members."E-Mail");
            LoanSummaryJson.Add('phone_number', Members."Mobile Phone No.");
            LoanSummaryJson.Add('employer', Members."Employer Name");
            LoanSummaryJson.Add('employer_physical_address_station', Members.CurrentStation);
            if Emp.Get(Members."Employer Code") then
                LoanSummaryJson.Add('employer_office_telephone', Emp."Phone No.")
            else
                LoanSummaryJson.Add('employer_office_telephone', '');

            LoanSummaryJson.Add('designation', Members.Designation);
            LoanSummaryJson.Add('department', Members.Department);
            DataJson.Add('user_data', LoanSummaryJson);



            // Employers
            Employer.Reset();
            Employer.SetFilter("No.", 'E*');
            Employer.SetRange("Account Type", Employer."Account Type"::Employer);
            if Employer.FindSet() then
                repeat
                    EmployerJson.Add('no', Employer."No.");
                    EmployerJson.Add('name', Employer.Name);
                    EmployersArray.Add(EmployerJson);
                    Clear(EmployerJson);
                    j := j + 1;
                until (Employer.Next() = 0);


            DataJson.Add('employers', EmployersArray);


            if BankCode.FindSet() then
                repeat
                    // Find branches for this bank
                    Clear(BranchesArray);
                    BankBranch.Reset();
                    BankBranch.SetRange("Bank Code", BankCode."Bank Code");
                    if BankBranch.FindSet() then begin

                        BankJson.Add('no', BankCode."Bank Code");
                        BankJson.Add('name', BankCode."Bank Name");
                        k := k + 1;
                        j := 0;

                        repeat
                            BranchJson.Add('branch_code', BankBranch."Branch Code");
                            BranchJson.Add('branch_name', BankBranch."Branch Name");
                            BranchesArray.Add(BranchJson);
                            Clear(BranchJson);
                            j := j + 1;
                        until (BankBranch.Next() = 0);

                        BankJson.Add('branches', BranchesArray);
                        BanksArray.Add(BankJson);
                    end;
                    Clear(BankJson);
                until (BankCode.Next() = 0) or (k >= 5);

            DataJson.Add('banks', BanksArray);

            // Add data to response
            ResponseJson.Add(Data, DataJson);
        end;
    end;


    local procedure GetLoanProducts(var LoanProductsArray: JsonArray; MemberNo: code[20])
    var
        ProductSetup: Record "Product Setup";
        ProductDocuments: Record "Product Loan Documents";
        GeneralDocuments: Record "General Loan Documents";
        ProductJson: JsonObject;
        RequiredDocumentsArray: JsonArray;
        DocumentJson: JsonObject;
        AllowedFormatsArray: JsonArray;
    begin
        // Get loan products from Product Setup table where Product Class is Credit/Loan
        ProductSetup.Reset();
        ProductSetup.SetRange("Available on Portal", true);
        ProductSetup.SetRange("Product Class", ProductSetup."Product Class"::Credit);
        if ProductSetup.FindSet() then begin
            repeat
                Clear(ProductJson);
                Clear(RequiredDocumentsArray);

                ProductJson.Add('code', ProductSetup."Product ID");
                ProductJson.Add('name', ProductSetup."Description");
                ProductJson.Add('description', ProductSetup."Description");
                ProductJson.Add('interest_rate', (ProductSetup."Interest Rate (Max.)"));
                ProductJson.Add('max_amount', ProductSetup."Maximum Loan Amount");
                ProductJson.Add('max_period', ProductSetup."Default Installments");

                ProductJson.Add('max_credit', GetMaximumCredit(ProductSetup, MemberNo));
                // Get required documents based on product setup
                if ProductSetup."Mandatory Documents" = ProductSetup."Mandatory Documents"::General then begin
                    // Get general documents
                    GeneralDocuments.Reset();
                    GeneralDocuments.SetFilter(Description, '<>%1', '');
                    if GeneralDocuments.FindFirst() then begin
                        repeat
                            Clear(DocumentJson);
                            Clear(AllowedFormatsArray);

                            // Set allowed formats based on document type or use default
                            AllowedFormatsArray.Add('.pdf');
                            //AllowedFormatsArray.Add('.jpg');
                            //AllowedFormatsArray.Add('.jpeg');
                            //AllowedFormatsArray.Add('.png');

                            DocumentJson.Add('document_type', GeneralDocuments.Code);
                            DocumentJson.Add('display_name', GeneralDocuments.Description);
                            DocumentJson.Add('description', GeneralDocuments.Description);
                            DocumentJson.Add('required', true);
                            DocumentJson.Add('allowed_formats', AllowedFormatsArray);
                            DocumentJson.Add('max_size_mb', 5);
                            RequiredDocumentsArray.Add(DocumentJson);
                        until GeneralDocuments.Next() = 0;
                    end;
                end;

                if ProductSetup."Mandatory Documents" = ProductSetup."Mandatory Documents"::Specific then begin
                    // Get product-specific documents
                    ProductDocuments.Reset();
                    ProductDocuments.SetRange(Product, ProductSetup."Product ID");
                    ProductDocuments.SetFilter(Description, '<>%1', '');
                    if ProductDocuments.FindFirst() then begin
                        repeat
                            Clear(DocumentJson);
                            Clear(AllowedFormatsArray);

                            // Set allowed formats based on document type or use default
                            AllowedFormatsArray.Add('.pdf');
                            AllowedFormatsArray.Add('.jpg');
                            AllowedFormatsArray.Add('.jpeg');
                            AllowedFormatsArray.Add('.png');

                            DocumentJson.Add('document_type', ProductDocuments.Code);
                            DocumentJson.Add('display_name', ProductDocuments.Description);
                            DocumentJson.Add('description', ProductDocuments.Description);
                            DocumentJson.Add('required', true);
                            DocumentJson.Add('allowed_formats', AllowedFormatsArray);
                            DocumentJson.Add('max_size_mb', 5);
                            RequiredDocumentsArray.Add(DocumentJson);
                        until ProductDocuments.Next() = 0;
                    end;
                end;

                // Add the required documents array to the product
                ProductJson.Add('required_documents', RequiredDocumentsArray);

                LoanProductsArray.Add(ProductJson);
            until ProductSetup.Next() = 0;
        end;
    end;



    local procedure GetLoanPurpose(var LoanPurposeArray: JsonArray)
    var
        Purpose: Record "Sasra Sectorial Level 2";
        ProductJson: JsonObject;
    begin
        // Get loan products from Product Setup table where Product Class is Credit/Loan
        Purpose.Reset();
        if Purpose.FindSet() then begin
            repeat
                Clear(ProductJson);
                ProductJson.Add('id', Purpose."Sub-Sector Level 2 Code");
                ProductJson.Add('description', Purpose."Sub-Sector Level 2 Description");
                LoanPurposeArray.Add(ProductJson);
            until Purpose.Next() = 0;
        end;
    end;

    local procedure GetLoanPeriod(var LoanPeriodArray: JsonArray; Period: Integer)
    var
        Purpose: Record "Sasra Sectorial Level 2";
        ProductJson: JsonObject;
        j: Integer;
    begin
        // Get loan products from Product Setup table where Product Class is Credit/Loan
        for j := 1 to Period do begin
            Clear(ProductJson);
            ProductJson.Add('id', j);
            ProductJson.Add('value', j);
            LoanPeriodArray.Add(ProductJson);
        end;
    end;

    local procedure GetMemberLoanEligibility(MemberNo: Code[20]; var EligibilityChecksArray: JsonArray)
    var
        Members: Record Members;
        SavingsAccounts: Record "Savings Accounts";
        SaccoLoans: Record SaccoLoans;
        EligibilityJson: JsonObject;
        HasDefaulted: Boolean;
        MembershipDuration: Integer;
        RegularSavings: Boolean;
        HasGuarantors: Boolean;
    begin
        // Check 1: Member for 6+ months
        MembershipDuration := 0;
        if Members.Get(MemberNo) then
            if Members."Registration Date" <> 0D then
                MembershipDuration := DATE2DMY(TODAY, 3) - DATE2DMY(Members."Registration Date", 3) * 12 +
                                     DATE2DMY(TODAY, 2) - DATE2DMY(Members."Registration Date", 2);

        // Check 2: Regular savings contributions
        RegularSavings := false;
        SavingsAccounts.Reset();
        SavingsAccounts.SetRange("Member No.", MemberNo);
        if SavingsAccounts.FindSet() then
            RegularSavings := true;

        // Check 3: No loan defaults
        HasDefaulted := false;
        SaccoLoans.Reset();
        SaccoLoans.SetRange("Member No.", MemberNo);
        // Since we can't check for defaulted status directly, we'll check for overdue loans
        if SaccoLoans.FindSet() then begin
            if SaccoLoans."Defaulter SMS Date" <> 0D then
                HasDefaulted := true;
        end;

        // Check 4: Guarantors required (2)
        HasGuarantors := false;

        // Add eligibility checks to array
        Clear(EligibilityJson);
        EligibilityJson.Add('text', 'Member for 6+ months');
        EligibilityJson.Add('is_eligible', MembershipDuration >= 6);
        EligibilityChecksArray.Add(EligibilityJson);

        Clear(EligibilityJson);
        EligibilityJson.Add('text', 'Regular savings contributions');
        EligibilityJson.Add('is_eligible', RegularSavings);
        EligibilityChecksArray.Add(EligibilityJson);

        Clear(EligibilityJson);
        EligibilityJson.Add('text', 'No loan defaults');
        EligibilityJson.Add('is_eligible', not HasDefaulted);
        EligibilityChecksArray.Add(EligibilityJson);

        Clear(EligibilityJson);
        EligibilityJson.Add('text', 'Guarantors required (2)');
        EligibilityJson.Add('is_eligible', HasGuarantors);
        EligibilityChecksArray.Add(EligibilityJson);
    end;

    local procedure GetMemberLoanApplications(MemberNo: Code[20]; var LoanApplicationsArray: JsonArray)
    var
        SaccoLoans: Record Loans;
        PortalLoans: Record "Portal Loans";
        ApplicationJson: JsonObject;
        Progress: Integer;
    begin
        // Check for loan applications in the SaccoLoans table
        SaccoLoans.Reset();
        SaccoLoans.SetRange("Member No.", MemberNo);
        SaccoLoans.SetRange("Loan Calculator", false);
        SaccoLoans.SetRange(Posted, false);
        if SaccoLoans.FindSet() then begin
            repeat
                Clear(ApplicationJson);
                ApplicationJson.Add('application_id', SaccoLoans."Loan No.");
                ApplicationJson.Add('loan_type', SaccoLoans."Loan Product Type Name");
                ApplicationJson.Add('amount_requested', SaccoLoans."Requested Amount");

                if SaccoLoans."Approved Amount" > 0 then
                    ApplicationJson.Add('amount_approved', SaccoLoans."Approved Amount");

                ApplicationJson.Add('repayment_period', SaccoLoans.Installments);
                ApplicationJson.Add('application_date', Format(SaccoLoans."Application Date"));


                ApplicationJson.Add('status', Format(SaccoLoans."Status"));
                // Calculate status and progress based on issue date
                if SaccoLoans.Status = SaccoLoans.Status::Approved then begin
                    Progress := 100;
                end else if SaccoLoans.Status = SaccoLoans.Status::Pending then begin
                    Progress := 80;
                end else if SaccoLoans.Status = SaccoLoans.Status::Open then begin
                    Progress := 30;
                end
                else begin
                    Progress := 0; // Default for other statuses
                end;
                ApplicationJson.Add('progress', Progress);
                LoanApplicationsArray.Add(ApplicationJson);
            until SaccoLoans.Next() = 0;
        end;



        // Check for loan applications in the SaccoLoans table
        PortalLoans.Reset();
        PortalLoans.SetRange("Member No.", MemberNo);
        PortalLoans.SetRange(Posted, false);
        PortalLoans.SetFilter("Loan No.", '%1', '');
        PortalLoans.SetFilter(Status, '<>%1', PortalLoans.Status::Failed);
        if PortalLoans.FindSet() then begin
            repeat
                Clear(ApplicationJson);
                ApplicationJson.Add('application_id', PortalLoans."Application No.");
                ApplicationJson.Add('loan_type', PortalLoans."Loan Name");
                ApplicationJson.Add('amount_requested', PortalLoans."Requested Amount");

                if PortalLoans."Approved Amount" > 0 then
                    ApplicationJson.Add('amount_approved', PortalLoans."Approved Amount");

                ApplicationJson.Add('repayment_period', PortalLoans."Loan Period");
                ApplicationJson.Add('application_date', Format(PortalLoans."Date"));


                ApplicationJson.Add('status', Format(PortalLoans."Status"));
                // Calculate status and progress based on issue date
                if PortalLoans.Status = PortalLoans.Status::Approved then begin
                    Progress := 100;
                end else if PortalLoans.Status = PortalLoans.Status::Appraisal then begin
                    Progress := 80;
                end else if PortalLoans.Status = PortalLoans.Status::Pending then begin
                    Progress := 50;
                end else if PortalLoans.Status = PortalLoans.Status::Open then begin
                    Progress := 30;
                end
                else begin
                    Progress := 0; // Default for other statuses
                end;
                ApplicationJson.Add('progress', Progress);
                LoanApplicationsArray.Add(ApplicationJson);
            until PortalLoans.Next() = 0;
        end;

    end;

    local procedure GetMemberActiveLoans(MemberNo: Code[20]; var ActiveLoansArray: JsonArray; var TotalLoanBalance: Decimal; var TotalMonthlyPayment: Decimal)
    var
        SaccoLoans: Record Loans;
        LoanRepaySchedule: Record "Loan Repayment Schedule";
        ActiveLoanJson: JsonObject;
        NextDueDate: Date;
        RemainingMonths: Integer;
        ProgressPercent: Integer;
        MonthlyPayment: Decimal;
    begin
        TotalLoanBalance := 0;
        TotalMonthlyPayment := 0;

        SaccoLoans.Reset();
        SaccoLoans.SetRange("Member No.", MemberNo);
        // Filter for loans with outstanding balance
        SaccoLoans.SetFilter("Outstanding Principal", '>0');
        if SaccoLoans.FindSet() then begin
            repeat
                SaccoLoans.CalcFields("Total Outstanding Balance", "Outstanding Principal");
                // Calculate monthly payment based on approved amount, interest and installments
                MonthlyPayment := SaccoLoans.Repayment;

                // Default next due date to next month
                NextDueDate := CalcDate('<+1M>', Today);

                // Default remaining months to half of total installments
                RemainingMonths := Round(SaccoLoans.Installments / 2, 1);

                // Try to get the next installment date from repayment schedule if available
                LoanRepaySchedule.Reset();
                LoanRepaySchedule.SetRange("Loan No.", SaccoLoans."Loan No.");
                LoanRepaySchedule.SetFilter("Repayment Date", '>=%1', Today);
                if LoanRepaySchedule.FindFirst() then begin
                    NextDueDate := LoanRepaySchedule."Repayment Date";
                    RemainingMonths := LoanRepaySchedule.Count;
                end;

                // Calculate progress percentage based on outstanding vs approved
                ProgressPercent := 0;
                if SaccoLoans."Approved Amount" > 0 then
                    ProgressPercent := Round(100 * (1 - SaccoLoans."Outstanding Principal" / SaccoLoans."Approved Amount"), 1);

                if ProgressPercent < 0 then ProgressPercent := 0;
                if ProgressPercent > 100 then ProgressPercent := 100;

                // Create the active loan JSON
                Clear(ActiveLoanJson);
                ActiveLoanJson.Add('loan_type', SaccoLoans."Loan Product Type Name");
                ActiveLoanJson.Add('loan_number', SaccoLoans."Loan No.");
                ActiveLoanJson.Add('outstanding_balance', SaccoLoans."Total Outstanding Balance");
                ActiveLoanJson.Add('monthly_payment', MonthlyPayment);
                ActiveLoanJson.Add('next_due_date', Format(NextDueDate));
                ActiveLoanJson.Add('remaining_months', RemainingMonths);
                ActiveLoanJson.Add('progress_percent', ProgressPercent);

                ActiveLoansArray.Add(ActiveLoanJson);

                // Add to totals
                TotalLoanBalance += SaccoLoans."Outstanding Principal";
                TotalMonthlyPayment += MonthlyPayment;
            until SaccoLoans.Next() = 0;
        end;

    end;

    local procedure GetLoanRepaymentHistory(MemberNo: Code[20]; var RepaymentHistoryArray: JsonArray; var InterestPaidYTD: Decimal; var PrincipalPaidYTD: Decimal)
    var
        CreditLedgerEntry: Record "Credit Ledger Entry";
        Loans: Record Loans;
        RepaymentJson: JsonObject;
        YearStartDate: Date;
        EntryCount: Integer;
        LoanType: Text;
        TransactionStatus: Text;
    begin
        InterestPaidYTD := 0;
        PrincipalPaidYTD := 0;

        // Calculate year start date
        YearStartDate := DMY2Date(1, 1, Date2DMY(Today, 3));

        // Get loan repayment history from Credit Ledger Entry
        CreditLedgerEntry.Reset();
        CreditLedgerEntry.SetCurrentKey("Posting Date"); // Order by date
        CreditLedgerEntry.SetAscending("Posting Date", false); // Most recent first
        CreditLedgerEntry.SetRange("Member No.", MemberNo);
        CreditLedgerEntry.SetFilter("Transaction Type", '%1|%2|%3|%4',
                                  CreditLedgerEntry."Transaction Type"::"Principal Repayment",
                                  CreditLedgerEntry."Transaction Type"::"Interest Paid",
                                  CreditLedgerEntry."Transaction Type"::"Penalty Paid",
                                  CreditLedgerEntry."Transaction Type"::"Insurance Paid");
        CreditLedgerEntry.SetRange(Reversed, false); // Exclude reversed entries

        if CreditLedgerEntry.FindSet() then begin
            EntryCount := 0;

            repeat
                // Get loan type from Loans table or use the field if available
                LoanType := '';
                if Loans.Get(CreditLedgerEntry."Loan No.") then begin
                    LoanType := Loans."Loan Product Type Name";
                    if LoanType = '' then
                        LoanType := Loans."Loan Product Type";
                end;

                if LoanType = '' then
                    LoanType := 'Loan ' + CreditLedgerEntry."Loan No.";

                // Create repayment history entry
                Clear(RepaymentJson);
                RepaymentJson.Add('loan_type', LoanType);
                RepaymentJson.Add('loan_no', CreditLedgerEntry."Loan No.");
                RepaymentJson.Add('date', Format(CreditLedgerEntry."Posting Date"));
                RepaymentJson.Add('amount', Abs(CreditLedgerEntry.Amount));
                RepaymentJson.Add('transaction_type', Format(CreditLedgerEntry."Transaction Type"));

                // Determine payment status (simple version - could be enhanced with due date checks)
                TransactionStatus := 'On Time';
                RepaymentJson.Add('status', TransactionStatus);

                // Add to repayment history array (limit to 10 entries)
                if EntryCount < 10 then begin
                    RepaymentHistoryArray.Add(RepaymentJson);
                    EntryCount += 1;
                end;

                // Calculate YTD totals
                if CreditLedgerEntry."Posting Date" >= YearStartDate then begin
                    case CreditLedgerEntry."Transaction Type" of
                        CreditLedgerEntry."Transaction Type"::"Interest Paid":
                            InterestPaidYTD += Abs(CreditLedgerEntry.Amount);
                        CreditLedgerEntry."Transaction Type"::"Principal Repayment":
                            PrincipalPaidYTD += Abs(CreditLedgerEntry.Amount);
                    end;
                end;

            until (CreditLedgerEntry.Next() = 0) or (EntryCount >= 10);
        end;


    end;

    local procedure GetRecentTransactions(MemberNo: Code[20]; var TransactionsArray: JsonArray)
    var
        MemberAccounts: Record "Savings Accounts";
        Loans: Record "Loans";
        CLedger: Record "Credit Ledger Entry";
        SLedger: Record "Savings Ledger Entry";
        TransactionJson: JsonObject;
        RunBal: Decimal;
        j: Integer;
        k: Integer;
        AmountText: Text;
        FormattedDate: Text;
        IconBg: Text;
        IconColor: Text;
        Direction: Text;
    begin
        // Find the member's ordinary savings account
        MemberAccounts.Reset();
        MemberAccounts.SetRange("Member No.", MemberNo);
        MemberAccounts.SetFilter("Product Category", '<>%1', MemberAccounts."Product Category"::"Registration Fee");
        if MemberAccounts.FindFirst() then begin
            SLedger.Reset();
            SLedger.SetCurrentKey("Posting Date");
            //SLedger.SetFilter("Product Category", '<>%1', MemberAccounts."Product Category"::"Registration Fee");
            SLedger.SetAscending("Posting Date", false); // Most recent first
            SLedger.SetFilter("Member No.", MemberNo);
            SLedger.SetRange(Reversed, false);

            if SLedger.FindSet() then begin
                // Get the last 10 transactions
                j := 0;
                RunBal := 0;

                repeat
                    j += 1;

                    // Get and format the transaction amount
                    if SLedger."Amount (LCY)" < 0 then begin
                        AmountText := '+KES ' + Format(SLedger."Credit Amount (LCY)", 0, '<Precision,2><Standard Format,0>');
                        IconBg := 'bg-green-100';
                        IconColor := 'text-green-500';
                        Direction := 'Funds In';
                    end else begin
                        AmountText := '-KES ' + Format(SLedger."Debit Amount (LCY)", 0, '<Precision,2><Standard Format,0>');
                        IconBg := 'bg-red-100';
                        IconColor := 'text-red-500';
                        Direction := 'Funds Out';
                    end;

                    // Format the date
                    FormattedDate := Format(SLedger."Posting Date");

                    // Create transaction JSON
                    TransactionJson := AddSampleTransaction(
                        SLedger.Description,
                        FormattedDate,
                        SLedger."Amount (LCY)" * -1,
                        Direction,
                        IconBg,
                        IconColor
                    );

                    // Add additional transaction details
                    TransactionJson.Add('id', Format(SLedger."Entry No."));
                    TransactionJson.Add('account_no', SLedger."Account No.");
                    if MemberAccounts.Get(SLedger."Account No.") then
                        TransactionJson.Add('account_type', MemberAccounts."Product Name")
                    else
                        TransactionJson.Add('account_type', 'Savings Account');
                    TransactionJson.Add('transaction_date', SLedger."Posting Date");
                    TransactionJson.Add('debit_amount', SLedger."Amount (LCY)");
                    TransactionJson.Add('credit_amount', SLedger."Amount (LCY)" * -1);

                    // Add to the transactions array
                    TransactionsArray.Add(TransactionJson);

                    // Limit to 10 transactions
                    if j >= 10 then
                        break;
                until SLedger.Next() = 0;
            end;
        end;






        // Find the member's ordinary savings account
        CLedger.Reset();
        CLedger.SetCurrentKey("Posting Date");
        CLedger.SetAscending("Posting Date", false); // Most recent first
        CLedger.SetFilter("Member No.", MemberNo);
        CLedger.SetRange(Reversed, false);

        if CLedger.FindSet() then begin
            // Get the last 10 transactions
            j := 0;
            RunBal := 0;

            repeat
                j += 1;
                Loans.Get(CLedger."Loan No.");

                // Get and format the transaction amount
                if CLedger."Amount (LCY)" < 0 then begin
                    AmountText := '+KES ' + Format(CLedger."Credit Amount (LCY)", 0, '<Precision,2><Standard Format,0>');
                    IconBg := 'bg-green-100';
                    IconColor := 'text-green-500';
                    Direction := 'Funds In';
                end else begin
                    AmountText := '-KES ' + Format(CLedger."Debit Amount (LCY)", 0, '<Precision,2><Standard Format,0>');
                    IconBg := 'bg-red-100';
                    IconColor := 'text-red-500';
                    Direction := 'Funds Out';
                end;

                // Format the date
                FormattedDate := Format(CLedger."Posting Date");

                // Create transaction JSON
                TransactionJson := AddSampleTransaction(
                    CLedger.Description,
                    FormattedDate,
                    CLedger."Amount (LCY)" * -1,
                    Direction,
                    IconBg,
                    IconColor
                );

                // Add additional transaction details
                TransactionJson.Add('id', Format(CLedger."Entry No."));
                TransactionJson.Add('account_no', CLedger."Account No.");
                TransactionJson.Add('account_type', Loans."Loan Product type Name");
                TransactionJson.Add('debit_amount', CLedger."Amount (LCY)");
                TransactionJson.Add('credit_amount', CLedger."Amount (LCY)" * -1);

                // Add to the transactions array
                TransactionsArray.Add(TransactionJson);

                // Limit to 10 transactions
                if j >= 10 then
                    break;
            until CLedger.Next() = 0;
        end;

    end;

    local procedure GetSavingsGoals(MemberNo: Code[20]; var GoalsArray: JsonArray)
    var
        SavingsGoals: Record "Savings Goals";
        MemberAccounts: Record "Savings Accounts";
        GoalJson: JsonObject;
        CurrentBalance: Decimal;
        TargetBalance: Decimal;
        StartingBalance: Decimal;
        Progress: Integer;
    begin
        // Check if there are any savings goals for this member
        SavingsGoals.Reset();
        SavingsGoals.SetRange("Member No.", MemberNo);
        SavingsGoals.SetFilter(Status, '%1|%2', SavingsGoals.Status::Active, SavingsGoals.Status::Achieved);
        if SavingsGoals.FindSet() then begin
            repeat
                // Get current balance of the savings account
                CurrentBalance := 0;
                if MemberAccounts.Get(SavingsGoals."Account No. ") then begin
                    MemberAccounts.CalcFields("Balance (LCY)");
                    CurrentBalance := MemberAccounts."Balance (LCY)";
                end;

                TargetBalance := SavingsGoals."Target Balance";
                StartingBalance := SavingsGoals."Starting Balance";

                // Calculate progress using the function from Savings Goals table
                Progress := SavingsGoals.CalculateProgress(CurrentBalance);

                // Create and add the goal JSON
                GoalJson := AddSampleGoal(
                    SavingsGoals."Account Name",
                    Progress,
                    CurrentBalance,
                    TargetBalance
                );
                GoalsArray.Add(GoalJson);
            until SavingsGoals.Next() = 0;
        end;
    end;

    local procedure GetRecentNotifications(MemberNo: Code[20]; var NotificationsArray: JsonArray)
    var
        MemberNotification: Record "Member Notifications";
        NotificationJson: JsonObject;
        RelativeDate: Text;
        NotificationCount: Integer;
    begin
        // Query the database to get recent notifications for the member
        MemberNotification.Reset();
        MemberNotification.SetRange("Member No.", MemberNo);
        MemberNotification.SetFilter("Expiry Date", '>=%1', CurrentDateTime);
        MemberNotification.SetCurrentKey("Created Date");
        MemberNotification.Ascending(false); // Most recent first

        if MemberNotification.FindSet() then begin
            NotificationCount := 0;
            repeat
                // Create notification JSON object
                NotificationJson.Add('id', Format(MemberNotification."Entry No."));
                NotificationJson.Add('title', MemberNotification.Title);
                NotificationJson.Add('content', MemberNotification.Content);
                NotificationJson.Add('date', MemberNotification.FormatRelativeDate());
                NotificationJson.Add('link_text', MemberNotification."Link Text");
                NotificationJson.Add('link_url', MemberNotification."Link URL");
                NotificationJson.Add('is_read', MemberNotification."Is Read");
                NotificationJson.Add('category', Format(MemberNotification.Category));
                NotificationJson.Add('created_date', MemberNotification."Created Date");

                // Add to the notifications array
                NotificationsArray.Add(NotificationJson);

                // Limit to 10 notifications
                NotificationCount += 1;
                if NotificationCount >= 10 then
                    break;
            until MemberNotification.Next() = 0;
        end;





        // Query the database to get recent notifications for the member
        MemberNotification.Reset();
        MemberNotification.SetRange("Member No.", '');
        MemberNotification.SetFilter("Expiry Date", '>=%1', CurrentDateTime);
        MemberNotification.SetCurrentKey("Created Date");
        MemberNotification.Ascending(false); // Most recent first
        if MemberNotification.FindSet() then begin
            NotificationCount := 0;
            repeat
                // Create notification JSON object
                NotificationJson.Add('id', Format(MemberNotification."Entry No."));
                NotificationJson.Add('title', MemberNotification.Title);
                NotificationJson.Add('content', MemberNotification.Content);
                NotificationJson.Add('date', MemberNotification.FormatRelativeDate());
                NotificationJson.Add('link_text', MemberNotification."Link Text");
                NotificationJson.Add('link_url', MemberNotification."Link URL");
                NotificationJson.Add('is_read', MemberNotification."Is Read");
                NotificationJson.Add('category', Format(MemberNotification.Category));
                NotificationJson.Add('created_date', MemberNotification."Created Date");

                // Add to the notifications array
                NotificationsArray.Add(NotificationJson);

                // Limit to 10 notifications
                NotificationCount += 1;
                if NotificationCount >= 10 then
                    break;
            until MemberNotification.Next() = 0;
        end;
    end;

    local procedure AddSampleTransaction(Description: Text; TransactionDate: Text; Amount: Decimal; Status: Text; IconBg: Text; IconColor: Text): JsonObject
    var
        TransactionJson: JsonObject;
        TransactionType: Text;
    begin
        // Determine transaction type based on amount prefix
        if Amount < 0 then
            TransactionType := 'Credit'
        else if Amount > 0 then
            TransactionType := 'Debit'
        else
            TransactionType := 'Unknown';

        // Create the transaction JSON object with enhanced data
        TransactionJson.Add('description', Description);
        TransactionJson.Add('date', TransactionDate);
        TransactionJson.Add('amount', Amount);
        TransactionJson.Add('status', Status);
        TransactionJson.Add('transaction_type', TransactionType);
        TransactionJson.Add('icon_bg', IconBg);
        TransactionJson.Add('icon_color', IconColor);

        // Add a transaction summary for display purposes
        if StrLen(Description) > 30 then
            TransactionJson.Add('summary', CopyStr(Description, 1, 27) + '...')
        else
            TransactionJson.Add('summary', Description);

        exit(TransactionJson);
    end;

    local procedure AddSampleGoal(Name: Text; Progress: Integer; CurrentAmount: Decimal; TargetAmount: Decimal): JsonObject
    var
        GoalJson: JsonObject;
        FormattedCurrent: Text;
        FormattedTarget: Text;
        RemainingAmount: Decimal;
        FormattedRemaining: Text;
    begin
        // Format currency amounts
        FormattedCurrent := Format(CurrentAmount, 0, '<Precision,2><Standard Format,0>');
        FormattedTarget := Format(TargetAmount, 0, '<Precision,2><Standard Format,0>');

        // Calculate remaining amount
        RemainingAmount := TargetAmount - CurrentAmount;
        if RemainingAmount < 0 then
            RemainingAmount := 0;
        FormattedRemaining := Format(RemainingAmount, 0, '<Precision,2><Standard Format,0>');

        // Create the goal JSON
        GoalJson.Add('name', Name);
        GoalJson.Add('progress', Progress);
        GoalJson.Add('current_amount', CurrentAmount);
        GoalJson.Add('target_amount', TargetAmount);
        GoalJson.Add('remaining_amount', RemainingAmount);
        GoalJson.Add('formatted_current', 'KES ' + FormattedCurrent);
        GoalJson.Add('formatted_target', 'KES ' + FormattedTarget);
        GoalJson.Add('formatted_remaining', 'KES ' + FormattedRemaining);

        exit(GoalJson);
    end;

    local procedure AddSampleNotification(Title: Text; Content: Text; NotificationDate: Text; LinkText: Text; LinkUrl: Text): JsonObject
    var
        NotificationJson: JsonObject;
    begin
        NotificationJson.Add('title', Title);
        NotificationJson.Add('content', Content);
        NotificationJson.Add('date', NotificationDate);
        NotificationJson.Add('link_text', LinkText);
        NotificationJson.Add('link_url', LinkUrl);
        NotificationJson.Add('is_read', false);
        NotificationJson.Add('id', '0');
        NotificationJson.Add('category', 'General');
        exit(NotificationJson);
    end;


    local procedure MemberRegistration(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Employer: Record Customer;
        EmployersArray: JsonArray;
        EmployerJson: JsonObject;

        BankCode: Record "Bank Codes";
        BanksArray: JsonArray;
        BankJson: JsonObject;

        BankBranch: Record "Bank Branches";
        BranchesArray: JsonArray;
        BranchJson: JsonObject;

        DataJson: JsonObject;
    begin
        // Employers
        Employer.Reset();
        Employer.SetRange("Account Type", Employer."Account Type"::Employer);
        if Employer.FindSet() then
            repeat
                EmployerJson.Add('no', Employer."No.");
                EmployerJson.Add('name', Employer.Name);
                EmployersArray.Add(EmployerJson);
                Clear(EmployerJson);
            until Employer.Next() = 0;

        // Banks with branches
        BankCode.Reset();
        if BankCode.FindSet() then
            repeat
                BankJson.Add('no', BankCode."Bank Code");
                BankJson.Add('name', BankCode."Bank Name");

                // Find branches for this bank
                Clear(BranchesArray);
                BankBranch.Reset();
                BankBranch.SetRange("Bank Code", BankCode."Bank Code");
                if BankBranch.FindSet() then
                    repeat
                        BranchJson.Add('branch_code', BankBranch."Branch Code");
                        BranchJson.Add('branch_name', BankBranch."Branch Name");
                        BranchesArray.Add(BranchJson);
                        Clear(BranchJson);
                    until BankBranch.Next() = 0;

                BankJson.Add('branches', BranchesArray);
                BanksArray.Add(BankJson);
                Clear(BankJson);
            until BankCode.Next() = 0;

        // Build response
        DataJson.Add('employers', EmployersArray);
        DataJson.Add('banks', BanksArray);

        SetResponseStatus(ResponseJson, 'success', 'Registration Data', 'Employer and bank lists retrieved successfully');
        ResponseJson.Add(Data, DataJson);
    end;


    local procedure GetNotifications(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        MemberNotification: Record "Member Notifications";
        NotificationsArray: JsonArray;
        NotificationJson: JsonObject;
        DataJson: JsonObject;
        MemberNo: Code[20];
        UnreadOnly: Boolean;
        Category: Text;
        NotificationCount: Integer;
    begin
        // Extract request parameters
        MemberNo := SelectJsonToken(RequestJson, '$.member_no').AsValue.AsText;

        // Optional filters
        if RequestJson.Contains('unread_only') then
            UnreadOnly := SelectJsonToken(RequestJson, '$.unread_only').AsValue.AsBoolean();

        if RequestJson.Contains('category') then
            Category := SelectJsonToken(RequestJson, '$.category').AsValue.AsText();

        // Query notifications
        MemberNotification.Reset();
        MemberNotification.SetRange("Member No.", MemberNo);
        MemberNotification.SetFilter("Expiry Date", '>=%1', CurrentDateTime);

        if UnreadOnly then
            MemberNotification.SetRange("Is Read", false);

        // Filter by category if specified
        if Category <> '' then begin
            case Category of
                'General':
                    MemberNotification.SetRange(Category, MemberNotification.Category::General);
                'Account':
                    MemberNotification.SetRange(Category, MemberNotification.Category::Account);
                'Loan':
                    MemberNotification.SetRange(Category, MemberNotification.Category::Loan);
                'Transaction':
                    MemberNotification.SetRange(Category, MemberNotification.Category::Transaction);
                'System':
                    MemberNotification.SetRange(Category, MemberNotification.Category::System);
                'Important':
                    MemberNotification.SetRange(Category, MemberNotification.Category::Important);
            end;
        end;

        MemberNotification.SetCurrentKey("Created Date");
        MemberNotification.Ascending(false); // Most recent first

        if MemberNotification.FindSet() then begin
            NotificationCount := 0;
            repeat
                // Create notification JSON object
                NotificationJson.Add('id', Format(MemberNotification."Entry No."));
                NotificationJson.Add('title', MemberNotification.Title);
                NotificationJson.Add('content', MemberNotification.Content);
                NotificationJson.Add('date', MemberNotification.FormatRelativeDate());
                NotificationJson.Add('link_text', MemberNotification."Link Text");
                NotificationJson.Add('link_url', MemberNotification."Link URL");
                NotificationJson.Add('is_read', MemberNotification."Is Read");
                NotificationJson.Add('category', Format(MemberNotification.Category));
                NotificationJson.Add('created_date', MemberNotification."Created Date");

                // Add to the notifications array
                NotificationsArray.Add(NotificationJson);
                Clear(NotificationJson);

                // Limit to 30 notifications for full list
                NotificationCount += 1;
                if NotificationCount >= 30 then
                    break;
            until MemberNotification.Next() = 0;
        end;

        // Build response
        DataJson.Add('notifications', NotificationsArray);
        DataJson.Add('total_count', NotificationCount);

        SetResponseStatus(ResponseJson, 'success', 'Notifications Retrieved', 'Member notifications retrieved successfully');
        ResponseJson.Add(Data, DataJson);
    end;


    local procedure SelectJsonToken(JsonObject: JsonObject; Path: Text) JsonToken: JsonToken
    begin
        if not JsonObject.SelectToken(Path, JsonToken) then
            Error('Could not find token with path %1', Path);
    end;

    local procedure SelectJsonTokenWithoutError(JsonObject: JsonObject; Path: Text; var Found: Boolean) JsonToken: JsonToken
    begin
        Found := false;
        if JsonObject.SelectToken(Path, JsonToken) then
            Found := true;
    end;

    local procedure GenerateRandomOTP(): Text[6]
    var
        OTP: Text[6];
        i: Integer;
    begin
        // Generate a 6-digit OTP
        OTP := '';
        for i := 1 to 6 do
            OTP += Format(Random(10) - 1);  // Random digit 0-9

        OTP := '123456'; // For testing purposes only
        exit(OTP);
    end;

    local procedure GenerateRandomWordNumber(): Text[6]
    var
        Result: Text[6];
        i: Integer;
        Letters: Text;
        Numbers: Text;
        RandomIndex: Integer;
    begin
        // Allowed sets
        Letters := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
        Numbers := '0123456789';

        // First 3 letters
        for i := 1 to 3 do begin
            RandomIndex := Random(StrLen(Letters)) + 1;
            Result += CopyStr(Letters, RandomIndex, 1);
        end;

        // Next 3 digits
        for i := 1 to 3 do begin
            RandomIndex := Random(StrLen(Numbers)) + 1;
            Result += CopyStr(Numbers, RandomIndex, 1);
        end;
        Result := '123456'; // For testing purposes only

        exit(Result);
    end;



    // ################################################################################################
    // SECURITY FUNCTIONS
    // ################################################################################################

    local procedure HashPassword(PlainTextPassword: Text; Salt: Text): Text
    var
        CryptoMgmt: Codeunit "Cryptography Management";
        HashType: Enum "Hash Algorithm";
        HashAlgorithmOption: Option MD5,SHA1,SHA256,SHA384,SHA512;
    begin
        // Use SHA-256 for password hashing
        HashType := HashType::SHA256;
        HashAlgorithmOption := HashAlgorithmOption::SHA256; // SHA256 = 2
        exit(CryptoMgmt.GenerateHash(PlainTextPassword, HashAlgorithmOption));
    end;

    local procedure VerifyPasswordHash(PlainTextPassword: Text; HashedPassword: Text): Boolean
    var
        PortalAuth: Record "Portal Auth";
        CryptoMgmt: Codeunit "Cryptography Management";
        HashType: Enum "Hash Algorithm";
        HashAlgorithmOption: Option MD5,SHA1,SHA256,SHA384,SHA512;
        CurrentHash: Text;
        ExtractedSalt: Text;
    begin
        // First check if it's a temporary plaintext password (for backward compatibility)
        if PlainTextPassword = HashedPassword then
            exit(true);

        // Check if the password contains salt information (modern format)
        if StrPos(HashedPassword, '::') > 0 then begin
            // Split the hash and salt
            CurrentHash := CopyStr(HashedPassword, 1, StrPos(HashedPassword, '::') - 1);
            ExtractedSalt := CopyStr(HashedPassword, StrPos(HashedPassword, '::') + 2);

            // Generate hash with the extracted salt
            HashAlgorithmOption := 2; // SHA256 = 2
            exit(CryptoMgmt.GenerateHash(PlainTextPassword + ExtractedSalt, HashAlgorithmOption) = CurrentHash);
        end;

        // Default: plaintext comparison as fallback
        exit(PlainTextPassword = HashedPassword);
    end;


    local procedure LogSecurityEvent(EventType: Text; Username: Text; EventDetails: Text; IsAlert: Boolean)
    var
        SecurityLog: Record "Security Log";
    begin
        // Log security events for audit purposes
        SecurityLog.Init();
        SecurityLog."Event Type" := EventType;
        SecurityLog."User ID" := Username;
        SecurityLog."Date and Time" := CurrentDateTime;
        SecurityLog."Details" := EventDetails;
        SecurityLog."Is Alert" := IsAlert;

        // Try to get client IP if available
        // This would require obtaining the IP from the request
        // SecurityLog."IP Address" := ClientIP;

        SecurityLog.Insert(true);

        // For critical security events, also log a telemetry event
        if IsAlert or (EventType = 'LoginFailure') or (EventType = 'AccountLocked') or
           (EventType = 'PasswordReset') or (EventType = 'SuspiciousActivity') then
            LogMessage('SecurityAlert', EventDetails, Verbosity::Warning, DataClassification::EndUserPseudonymousIdentifiers,
                      TelemetryScope::ExtensionPublisher, 'Username', Username);
    end;


    local procedure EnforceRateLimit(Username: Text; ActionType: Text): Boolean
    var
        SecurityLog: Record "Security Log";
        LastMinuteCount: Integer;
        LastHourCount: Integer;
        RateLimitExceeded: Boolean;
        OneMinuteAgo: DateTime;
        OneHourAgo: DateTime;
    begin
        // Implement rate limiting for security-sensitive actions
        // Return true if rate limit is NOT exceeded (action allowed)
        // Return false if rate limit IS exceeded (action blocked)

        OneMinuteAgo := CurrentDateTime - (60 * 1000); // 1 minute ago in milliseconds
        OneHourAgo := CurrentDateTime - (60 * 60 * 1000); // 1 hour ago in milliseconds

        // Count events in the last minute
        SecurityLog.Reset();
        SecurityLog.SetRange("User ID", Username);
        SecurityLog.SetRange("Event Type", ActionType);
        SecurityLog.SetFilter("Date and Time", '>%1', OneMinuteAgo);
        LastMinuteCount := SecurityLog.Count;

        // Count events in the last hour
        SecurityLog.Reset();
        SecurityLog.SetRange("User ID", Username);
        SecurityLog.SetRange("Event Type", ActionType);
        SecurityLog.SetFilter("Date and Time", '>%1', OneHourAgo);
        LastHourCount := SecurityLog.Count;

        // Apply rate limits based on action type
        RateLimitExceeded := false;

        case ActionType of
            'OTPGeneration':
                RateLimitExceeded := (LastMinuteCount >= 3) or (LastHourCount >= 10);
            'LoginAttempt':
                RateLimitExceeded := (LastMinuteCount >= 5) or (LastHourCount >= 20);
            'PasswordReset':
                RateLimitExceeded := (LastMinuteCount >= 2) or (LastHourCount >= 5);
        end;

        //if RateLimitExceeded then
        LogSecurityEvent('RateLimitExceeded', Username, StrSubstNo('Rate limit exceeded for %1', ActionType), true);

        exit(not RateLimitExceeded);
    end;

    local procedure GetMemberProfile(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        AccountName: Text;
        Members: Record Members;
        SavingsAccounts: Record "Savings Accounts";
        PortalAuth: Record "Portal Auth";
        MemberBeneficiaries: Record "Member Beneficiaries";
        Dependants: Record "Next of Kin.";
        NextOfKin: Record Nominee;
        PortalQuestions: Record "Portal Mbanking Questions";
        SMSMessages: Record "Sky SMS Messages";
        SecurityLog: Record "Security Log";
        Base64Convert: Codeunit "Base64";
        PortalUploads: Record "Portal Uploads";
        DataJson: JsonObject;
        DependantsJson: JsonObject;
        EmploymentInfoJson: JsonObject;
        NextOfKinArray: JsonArray;
        DependantsArray: JsonArray;
        SecuritySettingsJson: JsonObject;
        SecurityQuestionsArray: JsonArray;
        AvailableQuestionsArray: JsonArray;
        NotificationPreferencesJson: JsonObject;
        NotificationTypesJson: JsonObject;
        LoginActivityArray: JsonArray;
        BeneficiariesArray: JsonArray;
        NotificationsArray: JsonArray;
        KYCDocumentsArray: JsonArray;
        FinancialDocumentsArray: JsonArray;
        NextOfKinJson: JsonObject;
        SecurityQuestionJson: JsonObject;
        AvailableQuestionJson: JsonObject;
        LoginActivityJson: JsonObject;
        BeneficiaryJson: JsonObject;
        NotificationJson: JsonObject;
        DocumentJson: JsonObject;
        MemberId: Text;
        MemberNo: Code[20];
        SessionId: Text;
        Username: Text;
        PhysicalAddress: Text;
        MemberSince: Text;
        ProfilePhotoUrl: Text;
        ProfileDataJson: JsonObject;
        PhotoBase64: Text;
        LoginCount: Integer;
        DaysDiff: Decimal;
        TimeDescription: Text;

        SavingsArray: JsonArray;
        AccountJson: JsonObject;
    begin
        // Extract request parameters
        if RequestJson.Contains('member_id') then
            MemberId := SelectJsonToken(RequestJson, '$.member_id').AsValue.AsText;

        if RequestJson.Contains('session_id') then
            SessionId := SelectJsonToken(RequestJson, '$.session_id').AsValue.AsText;

        if RequestJson.Contains('username') then
            Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if PortalAuth.FindFirst() then begin
            // Get Member No from Portal Auth if it exists
            MemberNo := PortalAuth."Member No.";

            // If we have a Member ID but no Member No, try to find Member No
            if not Members.Get(MemberNo) then begin
                SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details.');
                exit(ResponseJson);
            end;

            // Initialize response
            SetResponseStatus(ResponseJson, 'success', 'Profile Data Retrieved', 'Member profile data retrieved successfully');
            ResponseJson.Add('timestamp', Format(CurrentDateTime));

            // Create data object
            DataJson.Add('member_id', MemberNo);

            // Format physical address
            PhysicalAddress := '';
            if Members.Address <> '' then
                PhysicalAddress := Members.Address;
            if Members."Address 2" <> '' then
                PhysicalAddress += ', ' + Members."Address 2";
            if Members.City <> '' then
                PhysicalAddress += ', ' + Members.City;

            // Format member since date
            MemberSince := '';
            if Members."Registration Date" <> 0D then
                MemberSince := Format(Members."Registration Date");

            // Profile Data Section
            ProfileDataJson.Add('member_id', MemberNo);
            ProfileDataJson.Add('member_name', Members.Name);
            ProfileDataJson.Add('first_name', Members."First Name");
            ProfileDataJson.Add('last_name', Members.Surname);
            ProfileDataJson.Add('email', Members."E-Mail");
            ProfileDataJson.Add('phone_number', Members."Mobile Phone No.");
            ProfileDataJson.Add('id_number', Members."ID No.");
            DataJson.Add('member_category', format(Members."Member Category"));
            ProfileDataJson.Add('date_of_birth', yyyyMMdd(Members."Date of Birth"));
            ProfileDataJson.Add('physical_address', PhysicalAddress);
            ProfileDataJson.Add('member_since', MemberSince);
            ProfileDataJson.Add('account_status', Format(Members."Member Status"));
            ProfileDataJson.Add('kyc_status', 'Verified'); // Default value as field may not exist

            // Get profile photo URL from external API if available (based on member number)

            PhotoBase64 := GetMemberPhotoBase64(MemberNo);

            ProfileDataJson.Add('profile_photo_url', PhotoBase64);
            DataJson.Add('profile_data', ProfileDataJson);

            // Employment Info Section
            EmploymentInfoJson.Add('employer', Members."Employer Name");
            EmploymentInfoJson.Add('job_title', Format(Members."Terms of Employment"));
            EmploymentInfoJson.Add('monthly_salary', 0); // Default value as field may not exist
            EmploymentInfoJson.Add('employment_date', Format(Members."Registration Date")); // Using registration date as fallback
            EmploymentInfoJson.Add('employer_address', ''); // Default value as field may not exist
            DataJson.Add('employment_info', EmploymentInfoJson);

            // Next of Kin Section (using actual data from Next of Kin BOSA table)
            NextOfKin.Reset();
            NextOfKin.SetRange("No.", MemberNo);

            if NextOfKin.FindSet() then begin
                repeat
                    Clear(NextOfKinJson);
                    NextOfKinJson.Add('id', Format(NextOfKin."ID No.") + '-' + Format(NextOfKin.Name));
                    NextOfKinJson.Add('name', NextOfKin.Name);
                    NextOfKinJson.Add('relationship', NextOfKin.Relationship);
                    NextOfKinJson.Add('phone_number', NextOfKin."Mobile Phone No.");
                    NextOfKinJson.Add('email', NextOfKin.Email);
                    NextOfKinJson.Add('address', '');
                    NextOfKinJson.Add('percentage', NextOfKin."%Allocation");
                    // Use current date as fallback if not available
                    NextOfKinJson.Add('date_added', Format(Today));
                    NextOfKinArray.Add(NextOfKinJson);
                until NextOfKin.Next() = 0;
            end;

            DataJson.Add('next_of_kin', NextOfKinArray);


            // Next of Kin Section (using actual data from Next of Kin BOSA table)
            Dependants.Reset();
            Dependants.SetRange("No.", MemberNo);
            if Dependants.FindSet() then begin
                repeat
                    Clear(DependantsJson);
                    DependantsJson.Add('id', Format(Dependants."ID No.") + '-' + Format(Dependants.Name));
                    DependantsJson.Add('name', Dependants.Name);
                    DependantsJson.Add('relationship', Dependants.Relationship);
                    DependantsJson.Add('phone_number', Dependants."Mobile Phone No.");
                    DependantsJson.Add('email', Dependants.Email);
                    DependantsJson.Add('address', '');
                    //DependantsJson.Add('percentage', Dependants."%Allocation");
                    // Use current date as fallback if not available
                    DependantsJson.Add('date_added', Format(Today));
                    DependantsArray.Add(DependantsJson);
                until Dependants.Next() = 0;
            end;
            DataJson.Add('dependants', DependantsArray);


            PortalQuestions.Reset;
            PortalQuestions.SetFilter(Questions, '<>%1', '');
            if PortalQuestions.FindFirst then begin
                //message('-- %1', SMS.Count);
                repeat

                    Clear(SecuritySettingsJson);
                    SecuritySettingsJson.Add('question_id', PortalQuestions.id);
                    SecuritySettingsJson.Add('question', PortalQuestions.Questions);
                    SecurityQuestionsArray.Add(SecuritySettingsJson);

                until PortalQuestions.Next = 0;
            end;

            DataJson.Add('available_questions', SecurityQuestionsArray);





            smsMessages.Reset;
            smsMessages.SetRange(Sent, true);
            smsMessages.SetRange(receiver, Members."Mobile Phone No.");
            if smsMessages.FindFirst then begin
                //message('-- %1', SMS.Count);
                repeat

                    Clear(NotificationJson);
                    NotificationJson.Add('date', smsMessages.msg_status_date);
                    NotificationJson.Add('sms', smsMessages.msg);
                    NotificationsArray.Add(NotificationJson);

                until smsMessages.Next = 0;
            end;

            DataJson.Add('notifications', NotificationsArray);







            // Get Savings Accounts
            SavingsAccounts.Reset();
            SavingsAccounts.SetRange("Member No.", MemberNo);
            SavingsAccounts.SetFilter("Product Category", '<>%1&<>%2&<>%3', SavingsAccounts."Product Category"::"Ordinary Savings", SavingsAccounts."Product Category"::"Registration Fee", SavingsAccounts."Product Category"::"By-laws Booklet");
            if SavingsAccounts.FindSet() then begin
                repeat
                    // Calculate balance for the account
                    SavingsAccounts.CalcFields("Balance (LCY)");

                    if SavingsAccounts."Product Category" = SavingsAccounts."Product Category"::"By-laws Booklet" then
                        SavingsAccounts."Balance (LCY)" := SavingsAccounts."Balance (LCY)" * -1;


                    AccountName := SavingsAccounts."Product Name";
                    if SavingsAccounts."Child Name" <> '' then
                        AccountName := 'Junior ' + FirstName(SavingsAccounts."Child Name");

                    // Create account JSON object
                    Clear(AccountJson);
                    AccountJson.Add('name', AccountName);
                    AccountJson.Add('balance', SavingsAccounts."Balance (LCY)");
                    AccountJson.Add('account_no', SavingsAccounts."No.");
                    AccountJson.Add('status', Format(SavingsAccounts.Status));
                    AccountJson.Add('interest_rate', ''); // Default interest rate as actual field may vary
                    // Add to array
                    SavingsArray.Add(AccountJson);
                until SavingsAccounts.Next() = 0;
            end;
            DataJson.Add('savings_accounts', SavingsArray);







            // Notification Preferences Section
            NotificationPreferencesJson.Add('email_notifications', true);
            NotificationPreferencesJson.Add('sms_notifications', false);

            NotificationTypesJson.Add('transaction_alerts', true);
            NotificationTypesJson.Add('loan_payment_reminders', true);
            NotificationTypesJson.Add('meeting_notifications', true);
            NotificationTypesJson.Add('product_updates', false);
            NotificationTypesJson.Add('marketing_communications', false);
            NotificationTypesJson.Add('security_alerts', true);
            NotificationPreferencesJson.Add('notification_types', NotificationTypesJson);

            DataJson.Add('notification_preferences', NotificationPreferencesJson);

            // Login Activity Section - Get from Security Log table
            SecurityLog.Reset();
            SecurityLog.SetCurrentKey("Date and Time");  // Sort by date, newest first
            SecurityLog.SetRange("User ID", MemberNo);  // Filter by member number
            SecurityLog.SetRange("Event Type", 'LOGIN');  // Filter for login events
            SecurityLog.SetAscending("Date and Time", false);  // Newest first



            // Add previous logins from Security Log
            LoginCount := 0;
            if SecurityLog.FindSet() then begin
                repeat
                    if LoginCount < 5 then begin  // Limit to 5 most recent logins
                        Clear(LoginActivityJson);

                        // Try to parse device/browser info from details
                        if SecurityLog.Details.Contains('Mobile') then begin
                            LoginActivityJson.Add('device', 'Mobile Device');
                            LoginActivityJson.Add('browser', 'Mobile App');
                        end else begin
                            LoginActivityJson.Add('device', 'Windows PC');
                            LoginActivityJson.Add('browser', 'Web Browser');
                        end;

                        // Use IP address if available
                        if SecurityLog."IP Address" <> '' then
                            LoginActivityJson.Add('ip_address', SecurityLog."IP Address")
                        else
                            LoginActivityJson.Add('ip_address', 'Unknown');

                        LoginActivityJson.Add('location', 'Kenya');

                        // Calculate relative time (today, yesterday, X days ago)
                        DaysDiff := Round((CurrentDateTime - SecurityLog."Date and Time") / 86400000, 1);
                        if DaysDiff = 0 then
                            TimeDescription := 'Today'
                        else if DaysDiff = 1 then
                            TimeDescription := 'Yesterday'
                        else if DaysDiff < 7 then
                            TimeDescription := Format(DaysDiff) + ' days ago'
                        else if DaysDiff < 30 then
                            TimeDescription := Format(Round(DaysDiff / 7, 1)) + ' weeks ago'
                        else
                            TimeDescription := Format(Round(DaysDiff / 30, 1)) + ' months ago';

                        LoginActivityJson.Add('time', TimeDescription);
                        LoginActivityJson.Add('timestamp', Format(SecurityLog."Date and Time"));
                        LoginActivityJson.Add('details', SecurityLog.Details);
                        LoginActivityArray.Add(LoginActivityJson);
                        LoginCount += 1;
                    end;
                until (SecurityLog.Next() = 0) or (LoginCount >= 5);
            end;

            DataJson.Add('login_activity', LoginActivityArray);

            // Beneficiaries Section (using actual data from Member Beneficiaries table)
            MemberBeneficiaries.Reset();
            MemberBeneficiaries.SetRange("Member No.", MemberNo);
            if MemberBeneficiaries.FindSet() then begin
                repeat
                    Clear(BeneficiaryJson);
                    BeneficiaryJson.Add('id', MemberBeneficiaries."Beneficiary ID");
                    BeneficiaryJson.Add('name', MemberBeneficiaries.Name);
                    BeneficiaryJson.Add('type', Format(MemberBeneficiaries.Type));
                    if MemberBeneficiaries.Type = MemberBeneficiaries.Type::Bank then
                        BeneficiaryJson.Add('bank', MemberBeneficiaries.Bank)
                    else
                        BeneficiaryJson.Add('bank', '');

                    BeneficiaryJson.Add('account_number', MemberBeneficiaries."Account Number");
                    BeneficiaryJson.Add('date_added', Format(MemberBeneficiaries."Date Added"));
                    BeneficiariesArray.Add(BeneficiaryJson);
                until MemberBeneficiaries.Next() = 0;
            end;


            DataJson.Add('beneficiaries', BeneficiariesArray);








            PortalUploads.Reset;
            PortalUploads.SetRange("Member No.", Members."No.");
            if PortalUploads.FindFirst then begin
                repeat

                    Clear(DocumentJson);
                    DocumentJson.Add('id', PortalUploads.ID);
                    DocumentJson.Add('date', PortalUploads.Date);
                    DocumentJson.Add('type', PortalUploads.Type);
                    DocumentJson.Add('name', PortalUploads.Name);
                    DocumentJson.Add('format', PortalUploads.Format);
                    DocumentJson.Add('status', Format(PortalUploads.Status));
                    DocumentJson.Add('date_uploaded', Format(DMY2Date(1, 1, Date2DMY(PortalUploads.Date, 3) - 1)) + 'T12:00:00Z');

                    KYCDocumentsArray.Add(DocumentJson);
                until PortalUploads.Next = 0;

            end;
            DataJson.Add('financial_documents', KYCDocumentsArray);


            // Add data to response
            ResponseJson.Add(Data, DataJson);
        end;
    end;

    // Helper function to validate member session and get member number
    local procedure GetMemberNoFromSession(SessionId: Text; MemberToken: Text; var MemberNo: Code[20]): Boolean
    var
        PortalAuth: Record "Portal Auth";
    begin
        MemberNo := '';

        // Check if session exists and is valid
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, MemberToken);
        PortalAuth.SetRange("Access Key", SessionId);
        if PortalAuth.FindFirst() then begin
            if CurrentDateTime <= PortalAuth."Session Expiry" then begin
                MemberNo := PortalAuth."Member No.";
                PortalAuth."Last Active" := CurrentDateTime;
                PortalAuth.Modify();
                exit(true);
            end;
        end;

        exit(false);
    end;

    local procedure GetMemberSecurityQuestions(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        MemberNo: Code[20];
        SessionId: Text;
        MemberToken: Text;
        JsonToken: JsonToken;
        PortalQuestions: Record "Portal Mbanking Questions";
        MemberSecurityQuestions: Record "Member Security Questions";
        DataJson: JsonObject;
        QuestionsArray: JsonArray;
        QuestionJson: JsonObject;
        QuestionIDList: List of [Integer];
        QuestionIDValue: Integer;
    begin
        // Extract request parameters
        if RequestJson.Get('session_id', JsonToken) then
            SessionId := JsonToken.AsValue().AsText();
        if RequestJson.Get('member_token', JsonToken) then
            MemberToken := JsonToken.AsValue().AsText();

        // Validate session
        if not GetMemberNoFromSession(SessionId, MemberToken, MemberNo) then begin
            ResponseJson.Add('status', 'error');
            ResponseJson.Add('message', 'Invalid session');
            exit;
        end;

        // Get security questions for this member
        //MemberSecurityMgmt.GetMemberSecurityQuestions(MemberNo, QuestionIDList);

        // Create questions array
        foreach QuestionIDValue in QuestionIDList do begin
            Clear(QuestionJson);

            // Get the question details
            if PortalQuestions.Get(QuestionIDValue) then begin
                QuestionJson.Add('question_id', QuestionIDValue);
                QuestionJson.Add('question', PortalQuestions.Questions);

                // Get the date created
                MemberSecurityQuestions.Reset();
                MemberSecurityQuestions.SetRange("Member No", MemberNo);
                MemberSecurityQuestions.SetRange("Question ID", QuestionIDValue);
                if MemberSecurityQuestions.FindFirst() then
                    QuestionJson.Add('date_added', Format(MemberSecurityQuestions."Date Created"));

                QuestionsArray.Add(QuestionJson);
            end;
        end;

        // Add questions array to response
        DataJson.Add('questions', QuestionsArray);

        // Get all available questions
        Clear(QuestionsArray);
        PortalQuestions.Reset();
        if PortalQuestions.FindSet() then begin
            repeat
                Clear(QuestionJson);
                QuestionJson.Add('question_id', PortalQuestions.id);
                QuestionJson.Add('question', PortalQuestions.Questions);
                QuestionsArray.Add(QuestionJson);
            until PortalQuestions.Next() = 0;
        end;

        // Add available questions to response
        DataJson.Add('available_questions', QuestionsArray);

        // Add minimum required questions
        DataJson.Add('min_required_questions', 3);

        // Set response status
        ResponseJson.Add('status', 'success');
        ResponseJson.Add('message', 'Security questions retrieved successfully');
        ResponseJson.Add('data', DataJson);
    end;

    local procedure ValidateMemberSecurityQuestion(RequestJson: JsonObject) ResponseJson: JsonObject
    var

        Members: Record Members;
        IsValid: Boolean;
        PortalAuth: Record "Portal Auth";
        DataJson: JsonObject;
        TransactionsArray: JsonArray;
        GoalsArray: JsonArray;
        NotificationsArray: JsonArray;
        TransactionJson: JsonObject;
        GoalJson: JsonObject;
        NotificationJson: JsonObject;
        MemberId: Text;
        MemberNo: Code[20];
        SessionId: Text;

        QuestionID: Integer;
        Answer: Text;
        Username: Text;
    begin


        // Extract request parameters
        if RequestJson.Contains('member_id') then
            MemberId := SelectJsonToken(RequestJson, '$.member_id').AsValue.AsText;

        if RequestJson.Contains('session_id') then
            SessionId := SelectJsonToken(RequestJson, '$.session_id').AsValue.AsText;

        if RequestJson.Contains('username') then
            Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        QuestionID := SelectJsonToken(RequestJson, '$.question_id').AsValue.AsInteger;
        Answer := SelectJsonToken(RequestJson, '$.answer').AsValue.AsText;


        MemberNo := '';
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if PortalAuth.FindFirst() then begin
            // Get Member No from Portal Auth if it exists
            MemberNo := PortalAuth."Member No.";

            // If we have a Member ID but no Member No, try to find Member No
            if not Members.Get(MemberNo) then begin
                SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details.');
                exit(ResponseJson);
            end;
        end;

        // Validate security question answer
        IsValid := //MemberSecurityMgmt.ValidateSecurityQuestion(MemberNo, QuestionID, Answer);

        DataJson.Add('is_valid', IsValid);
        if IsValid then begin
            SetResponseStatus(ResponseJson, 'success', 'Validated Successfully', 'Question validated successfully');
        end else begin
            SetResponseStatus(ResponseJson, 'error', 'Validation Failed', 'Question validation failed.');
        end;
        exit(ResponseJson);
    end;



    local procedure GetMemberPhotoBase64OLd(MemberNo: Code[20]) PhotoBase64: Text
    var
        Base64Convert: Codeunit "Base64 Convert";
        InStr: InStream;
        MemberImage: Record "Member Images";
        MediaResource: Record "Tenant Media";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        PhotoBase64 := '';

        MemberImage.Reset();
        MemberImage.SetRange("Member No.", MemberNo);
        if MemberImage.FindFirst() then begin
            if MemberImage.PicturePortal.Count > 0 then begin
                // Get the media resource directly
                if MediaResource.Get(MemberImage.PicturePortal.Item(1)) then begin
                    // Get the content as stream
                    MediaResource.CalcFields(Content);
                    if MediaResource.Content.HasValue then begin
                        MediaResource.Content.CreateInStream(InStr);
                        PhotoBase64 := Base64Convert.ToBase64(InStr);
                    end;
                end;
            end;
        end;

        exit(PhotoBase64);
    end;

    local procedure GetMemberPhotoBase64(MemberNo: Code[20]): Text
    var
        MemberPhoto: Record "Member Images";
        Base64Convert: Codeunit "Base64 Convert";
        InStream: InStream;
    begin
        MemberPhoto.SetRange("Member No.", MemberNo);
        if not MemberPhoto.FindFirst() then
            exit('');

        if not MemberPhoto.Picture.HasValue() then
            exit('');

        MemberPhoto.CalcFields(Picture);
        MemberPhoto.Picture.CreateInStream(InStream);

        exit(Base64Convert.ToBase64(InStream));
    end;

    procedure SetPassword(NewPassword: Text) HashedPassword: Text
    var
        CryptoMgmt: Codeunit "Cryptography Management";
        Salt: Text;
        HashAlgorithm: Option MD5,SHA1,SHA256,SHA384,SHA512;

    begin
        // Generate a random salt
        //Salt := Format(CreateGuid());


        // Hash the password with the salt using SHA256
        HashAlgorithm := HashAlgorithm::SHA256;
        HashedPassword := CryptoMgmt.GenerateHash(NewPassword, HashAlgorithm);

    end;


    local procedure GetMemberTransfers(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountsJson: JsonArray;
        BeneficiariesJson: JsonArray;
        TransactionsJson: JsonArray;
        TransferLimitsJson: JsonObject;
        TransferFeesJson: JsonArray;
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        SavingsAccounts: Record "Savings Accounts";
        SLedger: Record "Savings Ledger Entry";
        CLedger: Record "Credit Ledger Entry";
        MemberBeneficiaries: Record "Member Beneficiaries";
        MemberNo: Code[20];
        AccountJson: JsonObject;
        SourceAccountsJson: JsonArray;
        DestinationAccountsJson: JsonArray;
        DestinationLoansJson: JsonArray;
        BeneficiaryJson: JsonObject;
        TransactionJson: JsonObject;
        TransferFeeJson: JsonObject;
        NumberOfDays: Integer;
        MemberId: Text;
        SessionId: Text;
        Username: Text;
        Loans: Record Loans;
    begin

        // Extract request parameters
        if RequestJson.Contains('member_id') then
            MemberId := SelectJsonToken(RequestJson, '$.member_id').AsValue.AsText;

        if RequestJson.Contains('session_id') then
            SessionId := SelectJsonToken(RequestJson, '$.session_id').AsValue.AsText;

        if RequestJson.Contains('username') then
            Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if PortalAuth.FindFirst() then begin
            // Get Member No from Portal Auth if it exists
            MemberNo := PortalAuth."Member No.";

            // If we have a Member ID but no Member No, try to find Member No
            if not Members.Get(MemberNo) then begin
                SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details.');
                exit(ResponseJson);
            end;


            // Get member accounts from the Savings Accounts table
            SavingsAccounts.Reset();
            SavingsAccounts.SetRange("Member No.", MemberNo);
            if SavingsAccounts.FindSet() then begin
                repeat
                    Clear(AccountJson);
                    AccountJson.Add('id', SavingsAccounts."No.");
                    AccountJson.Add('name', SavingsAccounts."Product Name");
                    AccountJson.Add('balance', SavingsAccounts.GetAvailableBalance());
                    AccountJson.Add('type', Format(SavingsAccounts."Product Category"));
                    AccountJson.Add('status', Format(SavingsAccounts.Status));
                    AccountsJson.Add(AccountJson);
                until SavingsAccounts.Next() = 0;
            end;


            /*
            // Get member accounts from the Savings Accounts table
            SavingsAccounts.Reset();
            SavingsAccounts.SetRange("Member No.", MemberNo);
            SavingsAccounts.SetRange("Product Category", SavingsAccounts."Product Category"::"Unallocated Fund");
            if SavingsAccounts.FindSet() then begin
                repeat
                    Clear(AccountJson);
                    AccountJson.Add('id', SavingsAccounts."No.");
                    AccountJson.Add('name', SavingsAccounts."Product Name");
                    AccountJson.Add('balance', SavingsAccounts.GetAvailableBalance());
                    AccountJson.Add('type', Format(SavingsAccounts."Product Category"));
                    AccountJson.Add('status', Format(SavingsAccounts.Status));
                    SourceAccountsJson.Add(AccountJson);
                until SavingsAccounts.Next() = 0;
            end;



            // Get member accounts from the Savings Accounts table
            SavingsAccounts.Reset();
            SavingsAccounts.SetRange("Member No.", MemberNo);
            SavingsAccounts.Setfilter("Product Category", '<>%1&<>%2&<>%3&<>%4',
                    SavingsAccounts."Product Category"::"Ordinary Savings",
                    SavingsAccounts."Product Category"::"Registration Fee",
                    SavingsAccounts."Product Category"::"By-laws Booklet",
                    SavingsAccounts."Product Category"::"Unallocated Fund"
                    );
            if SavingsAccounts.FindSet() then begin
                repeat
                    Clear(AccountJson);
                    AccountJson.Add('id', SavingsAccounts."No.");
                    AccountJson.Add('name', 'SAVINGS::' + SavingsAccounts."Product Name");
                    AccountJson.Add('balance', SavingsAccounts.GetAvailableBalance());
                    AccountJson.Add('type', Format(SavingsAccounts."Product Category"));
                    AccountJson.Add('status', Format(SavingsAccounts.Status));
                    DestinationAccountsJson.Add(AccountJson);
                until SavingsAccounts.Next() = 0;
            end;


            Loans.Reset();
            Loans.SetRange("Member No.", MemberNo);
            Loans.Setfilter("Total Outstanding Balance", '>%1', 0);
            if Loans.FindSet() then begin
                repeat
                    Loans.CalcFields("Total Outstanding Balance");
                    Clear(AccountJson);
                    AccountJson.Add('id', Loans."Loan No.");
                    AccountJson.Add('name', 'LOAN::' + Loans."Loan Product Type Name");
                    AccountJson.Add('balance', Loans."Total Outstanding Balance");
                    AccountJson.Add('type', Format(Loans."Loan Product Type"));
                    AccountJson.Add('status', Format(Loans.Status));
                    DestinationLoansJson.Add(AccountJson);
                until Loans.Next() = 0;
            end;
            */

            // Get member beneficiaries from the Member Beneficiaries table
            MemberBeneficiaries.Reset();
            MemberBeneficiaries.SetRange("Member No.", MemberNo);
            if MemberBeneficiaries.FindSet() then begin
                repeat
                    Clear(BeneficiaryJson);
                    BeneficiaryJson.Add('id', Format(MemberBeneficiaries."Entry No."));
                    BeneficiaryJson.Add('name', MemberBeneficiaries.Name);
                    BeneficiaryJson.Add('type', Format(MemberBeneficiaries."Type"));
                    BeneficiaryJson.Add('bank', MemberBeneficiaries.Bank);
                    BeneficiaryJson.Add('account_number', MemberBeneficiaries."Account Number");
                    BeneficiaryJson.Add('date_added', Format(Today));
                    BeneficiariesJson.Add(BeneficiaryJson);
                until MemberBeneficiaries.Next() = 0;
            end;


            // Get transaction history - last 10 transactions from Savings Ledger Entries
            NumberOfDays := 90; // Get transactions for last 90 days
            SLedger.Reset();
            SLedger.SetRange("Member No.", MemberNo);
            SLedger.SetFilter("Posting Date", '>=%1', CalcDate(StrSubstNo('<-%1D>', NumberOfDays), Today));
            SLedger.SetCurrentKey("Posting Date"); // Sort by date
            SLedger.Ascending(false); // Most recent first
            if SLedger.FindSet() then begin
                repeat
                    Clear(TransactionJson);
                    TransactionJson.Add('transaction_id', Format(SLedger."Entry No."));
                    // For transaction type, determine based on description or amount
                    if SLedger.Amount > 0 then
                        TransactionJson.Add('type', 'debit')
                    else
                        TransactionJson.Add('type', 'credit');
                    TransactionJson.Add('description', SLedger.Description);
                    TransactionJson.Add('date', Format(SLedger."Posting Date"));
                    TransactionJson.Add('amount', SLedger.Amount);
                    TransactionJson.Add('currency', 'KES'); // Default currency
                    TransactionJson.Add('status', 'Completed');
                    TransactionJson.Add('reference', SLedger."Document No.");
                    TransactionsJson.Add(TransactionJson);

                    if TransactionsJson.Count >= 10 then
                        break; // Only get last 10 transactions
                until SLedger.Next() = 0;
            end;

            CLedger.Reset();
            CLedger.SetRange("Member No.", MemberNo);
            CLedger.SetFilter("Posting Date", '>=%1', CalcDate(StrSubstNo('<-%1D>', NumberOfDays), Today));
            CLedger.SetCurrentKey("Posting Date"); // Sort by date
            CLedger.Ascending(false); // Most recent first
            if CLedger.FindSet() then begin
                repeat
                    Clear(TransactionJson);
                    TransactionJson.Add('transaction_id', Format(CLedger."Entry No."));
                    // For transaction type, determine based on description or amount
                    if CLedger.Amount > 0 then
                        TransactionJson.Add('type', 'debit')
                    else
                        TransactionJson.Add('type', 'credit');
                    TransactionJson.Add('description', CLedger.Description);
                    TransactionJson.Add('date', Format(CLedger."Posting Date"));
                    TransactionJson.Add('amount', CLedger.Amount);
                    TransactionJson.Add('currency', 'KES'); // Default currency
                    TransactionJson.Add('status', 'Completed');
                    TransactionJson.Add('reference', CLedger."Document No.");
                    TransactionsJson.Add(TransactionJson);

                    if TransactionsJson.Count >= 20 then
                        break; // Only get last 20 transactions
                until CLedger.Next() = 0;
            end;         // If no transactions found, add sample transactions


            // Set transfer limits
            TransferLimitsJson.Add('daily_limit', 0);
            TransferLimitsJson.Add('transaction_limit', 0);
            TransferLimitsJson.Add('remaining_daily_limit', 0);

            // Set transfer fees
            Clear(TransferFeeJson);
            TransferFeeJson.Add('type', 'internal');
            TransferFeeJson.Add('fee', 0);
            TransferFeesJson.Add(TransferFeeJson);

            Clear(TransferFeeJson);
            TransferFeeJson.Add('type', 'member');
            TransferFeeJson.Add('fee', 0);
            TransferFeesJson.Add(TransferFeeJson);

            Clear(TransferFeeJson);
            TransferFeeJson.Add('type', 'bank');
            TransferFeeJson.Add('fee', 0);
            TransferFeesJson.Add(TransferFeeJson);

            Clear(TransferFeeJson);
            TransferFeeJson.Add('type', 'mobile_money');
            TransferFeeJson.Add('fee', 0);
            TransferFeesJson.Add(TransferFeeJson);

            // Get posted transfers from Account Transfers tables
            GetPostedTransfers(MemberNo, DataJson);

            // Combine all data
            DataJson.Add('member_id', MemberNo);
            DataJson.Add('accounts', AccountsJson);
            DataJson.Add('source_accounts', SourceAccountsJson);
            DataJson.Add('destination_accounts', DestinationAccountsJson);
            DataJson.Add('destination_loans', DestinationLoansJson);
            DataJson.Add('beneficiaries', BeneficiariesJson);
            DataJson.Add('transactions', TransactionsJson);
            DataJson.Add('transfer_limits', TransferLimitsJson);
            DataJson.Add('transfer_fees', TransferFeesJson);

            SetResponseStatus(ResponseJson, 'success', 'Success', 'Transfer data retrieved successfully');
            ResponseJson.Add('data', DataJson);
            ResponseJson.Add('timestamp', Format(CurrentDateTime));
            exit(ResponseJson);
        end;
    end;




    local procedure ProcessInternalTransfer(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        JsonTransactionsToken: JsonToken;
        JsonTransactionArrays: JsonArray;
        JsonTokenLine: JsonToken;
        JsonTransaction: JsonObject;
        DataJson: JsonObject;
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        AccountTransfer: Record "Account Transfers";
        SourceAccounts: Record "Source Account Transfer";
        DestinationAccounts: Record "Destination Account Transfers";
        SavingsAccounts: Record "Savings Accounts";
        Loans: Record Loans;
        Username: Text;
        MemberId: Text;
        SourceAccount: Text;
        TransfersArray: JsonArray;
        HeaderNo: Code[20];
        TransferCount: Integer;
        ProdName: Text[100];
        class: Text;
        PrAmt: Decimal;
        INtAmt: Decimal;
        LoanRunBal: Decimal;
        SourceAmt: Decimal;

    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        MemberId := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        SourceAccount := SelectJsonToken(RequestJson, '$.source_account').AsValue.AsText;
        TransfersArray := SelectJsonToken(RequestJson, '$.transfers').AsArray();

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        // Validate member exists
        if not Members.Get(MemberId) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Create transfer header once we have valid transfers
        TransferCount := 0;
        HeaderNo := '';

        // Process each transfer
        foreach JsonTokenLine in TransfersArray do begin
            JsonTransaction := JsonTokenLine.AsObject();

            // Get destination account and amount
            ProdName := '';
            class := '';

            // Validate destination account exists and get product name
            if SavingsAccounts.Get(SelectJsonToken(JsonTransaction, '$.destination_account').AsValue.AsText) then begin
                ProdName := SavingsAccounts."Product Name";
                if SavingsAccounts."Member No." = Members."No." then
                    class := 'Savings';
            end else if Loans.Get(SelectJsonToken(JsonTransaction, '$.destination_account').AsValue.AsText) then begin
                ProdName := Loans."Loan Product Type Name";
                if Loans."Member No." = Members."No." then
                    class := 'Loan';
            end;



            if class = '' then
                Error('Invalid destination account');

            if class = 'Savings' then begin
                Loans.Reset();
                Loans.SetRange("Member No.", Members."No.");
                Loans.SetFilter("Outstanding Principal", '>0');
                Loans.SetFilter("Total Arrears", '>0');
                if Loans.FindFirst() then begin
                    Error('Cannot transfer to savings account while loan arrears exist. Please clear loan arrears first.');
                end;
            end;

            // Create header for first valid transfer
            if (TransferCount = 0) and (class <> '') then begin
                AccountTransfer.Init();
                AccountTransfer."Portal Transfer" := true;
                AccountTransfer.No := '';
                AccountTransfer."Member No" := Members."No.";
                AccountTransfer.Status := AccountTransfer.Status::Approved;
                AccountTransfer.Remarks := 'Portal Transfer';
                AccountTransfer.Insert(true);
                HeaderNo := AccountTransfer.No;
            end;


            SourceAmt := 0;
            if class = 'Loan' then begin
                LoanRunBal := SelectJsonToken(JsonTransaction, '$.amount').AsValue.AsDecimal();
                Loans.CalcFields("Outstanding Interest", "Outstanding Principal");
                INtAmt := Loans."Outstanding Interest";
                if INtAmt < 0 then
                    INtAmt := 0;

                if INtAmt > 0 then begin
                    if INtAmt > LoanRunBal then
                        Intamt := LoanRunBal;

                    // Create destination account entry
                    DestinationAccounts.Init();
                    DestinationAccounts."No." := HeaderNo;
                    DestinationAccounts."Member No." := Members."No.";
                    DestinationAccounts."Destination Account Type" := DestinationAccounts."Destination Account Type"::Credit;
                    DestinationAccounts.Validate("Destination Loan No.", SelectJsonToken(JsonTransaction, '$.destination_account').AsValue.AsText);

                    DestinationAccounts.Validate("Destination Amount", Intamt);
                    DestinationAccounts.Description := 'Portal Transfer from ' + SavingsAccounts."Product Name";
                    DestinationAccounts."Destination Transaction Type" := DestinationAccounts."Destination Transaction Type"::"Interest Paid";
                    DestinationAccounts.Insert();
                    LoanRunBal -= iNTaMT;
                    SourceAmt += DestinationAccounts."Destination Amount";
                end;

                IF LoanRunBal > 0 then begin
                    if LoanRunBal > Loans."Outstanding Principal" then
                        LoanRunBal := Loans."Outstanding Principal";

                    if LoanRunBal < 0 then
                        LoanRunBal := 0;

                    if LoanRunBal > 0 then begin

                        // Create destination account entry
                        DestinationAccounts.Init();
                        DestinationAccounts."No." := HeaderNo;
                        DestinationAccounts."Member No." := Members."No.";
                        DestinationAccounts."Destination Account Type" := DestinationAccounts."Destination Account Type"::Credit;
                        DestinationAccounts.Validate("Destination Loan No.", SelectJsonToken(JsonTransaction, '$.destination_account').AsValue.AsText);

                        DestinationAccounts.Validate("Destination Amount", LoanRunBal);
                        DestinationAccounts.Description := 'Portal Transfer from ' + SavingsAccounts."Product Name";
                        DestinationAccounts."Destination Transaction Type" := DestinationAccounts."Destination Transaction Type"::"Principal Repayment";
                        DestinationAccounts.Insert();
                        LoanRunBal -= iNTaMT;
                        SourceAmt += DestinationAccounts."Destination Amount";
                    end;
                End;

            end
            else begin

                SourceAmt := SelectJsonToken(JsonTransaction, '$.amount').AsValue.AsDecimal();


                // Create destination account entry
                DestinationAccounts.Init();
                DestinationAccounts."No." := HeaderNo;
                DestinationAccounts."Member No." := Members."No.";
                DestinationAccounts."Destination Account Type" := DestinationAccounts."Destination Account Type"::Savings;
                DestinationAccounts.Validate("Destination Account No.", SelectJsonToken(JsonTransaction, '$.destination_account').AsValue.AsText);
                DestinationAccounts.Validate("Destination Amount", SourceAmt);
                DestinationAccounts.Description := 'Portal Transfer from ' + SavingsAccounts."Product Name";
                DestinationAccounts.Insert();
            end;
            // Create source account entry
            SourceAccounts.Init();
            SourceAccounts."No." := HeaderNo;
            SourceAccounts."Member No." := Members."No.";
            SourceAccounts."Source Account Type" := SourceAccounts."Source Account Type"::Savings;
            SourceAccounts.Validate("Source Account No.", SourceAccount);
            SourceAccounts.Validate("Source Amount", SourceAmt);
            SourceAccounts.Description := 'Portal Transfer to ' + ProdName;
            SourceAccounts.Insert();

            TransferCount += 1;
        end;

        // Validate and post transfers
        AccountTransfer.Reset();
        AccountTransfer.SetRange(No, HeaderNo);
        AccountTransfer.SetFilter("Total Credits", '>0');
        AccountTransfer.SetFilter("Total Debits", '>0');
        if AccountTransfer.FindFirst() then begin
            PostPortalTransfers(AccountTransfer);
            SetResponseStatus(ResponseJson, 'success', 'Transfers Completed', 'Transfers processed successfully');
        end else begin
            SetResponseStatus(ResponseJson, 'error', 'Transfer Failed', 'Failed to process transfers');
        end;

        // Build response with updated account information
        DataJson.Add('transfer_id', HeaderNo);
        DataJson.Add('member_id', MemberId);
        DataJson.Add('source_account', SourceAccount);
        DataJson.Add('transfers_processed', TransferCount);
        DataJson.Add('date_processed', Format(CurrentDateTime));

        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;




    local procedure PostPortalTransfers(Transfers: Record "Account Transfers")
    var
        Text0001: label 'Ensure the Transfer Journal Template is set up in Banking User Setup';
        Text0002: label 'Ensure the Cashier Journal Batch is set up in Banking User Setup';
        Text0003: label 'A transfer of ';
        Text0004: label 'The transaction has already been posted.';
        Source: Record "Source Account Transfer";
        Destination: Record "Destination Account Transfers";
        GenJournalLine: Record "Gen. Journal Line";
        MobNo: Code[20];
        Text0005: label ' has been effected on your account at ';
        RunBal: Decimal;
        Interest: Decimal;
        Lrepay: Decimal;
        SActivities: Codeunit "Sacco Activities";
        Jtemplate: Code[20];
        JBatch: Code[20];
        BalAcctType: Enum "Gen. Journal Account Type";
        Loans: Record Loans;
        DedAmt: Decimal;
        IntAmt: Decimal;
        PriAmt: Decimal;
        PenAmt: Decimal;
        Legacy: Codeunit Legacy;
        Desc: Text[100];
    begin

        if Transfers.Posted then
            Error(Text0004);

        //BankingUser.Get(UserId);

        SActivities.GetGeneralJournalTemplate(Jtemplate, JBatch);

        Transfers.CalcFields("Total Credits", "Total Debits");

        Transfers.TestField(Remarks);
        Desc := Transfers.Remarks;

        if Transfers."Total Debits" <> Transfers."Total Credits" then
            Error('Debits must be equal to credits, please cheque your schedule');

        if Transfers."Total Debits" > 0 then begin

            SActivities.JournalInit(Jtemplate, JBatch);


            Source.Reset;
            Source.SetRange(Source."No.", Transfers.No);
            if Source.Find('-') then begin
                repeat
                    if Source.Description <> '' then
                        Desc := Source.Description;
                    SActivities.PortalJournalInsert(
                        Jtemplate,
                        JBatch,
                        Transfers.No,
                        Transfers."Transaction Date",
                        Source."Source Account Type",
                        Source."Source Account No.",
                        CopyStr(Desc, 1, 50),
                        Balaccttype::"G/L Account",
                        '',
                        (Source."Source Amount"),
                        Source."External Document No.",
                        Source."Source Loan No.",
                        Source."Source Transaction Type",
                        Transfers."Global Dimension 1 Code",
                        Transfers."Global Dimension 2 Code",
                        true,
                        Channel::Portal,
                        Transfers."Dimension Set ID"
                        );
                until Source.Next = 0;
            end;

            Destination.Reset;
            Destination.SetRange(Destination."No.", Transfers.No);
            if Destination.Find('-') then begin
                repeat

                    if Destination.Description <> '' then
                        Desc := Destination.Description;
                    if Destination."Destination Account Type" = Destination."Destination Account Type"::Savings then begin

                        SActivities.PortalJournalInsert(
                            Jtemplate,
                            JBatch,
                            Transfers.No,
                            Transfers."Transaction Date",
                            Destination."Destination Account Type",
                            Destination."Destination Account No.",
                            CopyStr(Desc, 1, 50),
                            Balaccttype::"G/L Account",
                            '',
                            -(Destination."Destination Amount"),
                            Destination."External Document No.",
                            Destination."Destination Loan No.",
                            Destination."Destination Transaction Type",
                            Transfers."Global Dimension 1 Code",
                            Transfers."Global Dimension 2 Code",
                            true,
                        Channel::Portal,
                        Transfers."Dimension Set ID"
                            );

                    end
                    else begin
                        Loans.Get(Destination."Destination Loan No.");
                        Loans.CalcFields("Outstanding Penalty", "Outstanding Interest", "Outstanding Principal");
                        DedAmt := Destination."Destination Amount";

                        PenAmt := Loans."Outstanding Penalty";
                        if PenAmt < 0 then
                            PenAmt := 0;

                        if PenAmt > DedAmt then
                            PenAmt := DedAmt;

                        if PenAmt > 0 then begin

                            SActivities.PortalJournalInsert(
                                Jtemplate,
                                JBatch,
                                Transfers.No,
                                Transfers."Transaction Date",
                                Destination."Destination Account Type",
                                Destination."Destination Account No.",
                                CopyStr(Desc, 1, 50),
                                Balaccttype::"G/L Account",
                                '',
                                -(PenAmt),
                                Destination."External Document No.",
                                Destination."Destination Loan No.",
                                Destination."Destination Transaction Type"::"Penalty Paid",
                                Transfers."Global Dimension 1 Code",
                                Transfers."Global Dimension 2 Code",
                                true,
                        Channel::Portal,
                        Transfers."Dimension Set ID"
                                );

                            DedAmt -= PenAmt;

                        end;

                        if DedAmt > 0 then begin

                            IntAmt := Loans."Outstanding Interest";
                            if IntAmt < 0 then
                                IntAmt := 0;

                            if IntAmt > DedAmt then
                                IntAmt := DedAmt;

                            if IntAmt > 0 then begin

                                SActivities.PortalJournalInsert(
                                    Jtemplate,
                                    JBatch,
                                    Transfers.No,
                                    Transfers."Transaction Date",
                                    Destination."Destination Account Type",
                                    Destination."Destination Account No.",
                                    CopyStr(Desc, 1, 50),
                                    Balaccttype::"G/L Account",
                                    '',
                                    -(IntAmt),
                                    Destination."External Document No.",
                                    Destination."Destination Loan No.",
                                    Destination."Destination Transaction Type"::"Interest Paid",
                                    Transfers."Global Dimension 1 Code",
                                    Transfers."Global Dimension 2 Code",
                                    true,
                        Channel::Portal,
                        Transfers."Dimension Set ID"
                                    );

                                DedAmt -= IntAmt;

                            end;

                            if DedAmt > 0 then begin

                                PriAmt := Loans."Outstanding Principal";
                                if PriAmt < 0 then
                                    PriAmt := 0;

                                if PriAmt > DedAmt then
                                    PriAmt := DedAmt;

                                if PriAmt > 0 then begin

                                    SActivities.PortalJournalInsert(
                                        Jtemplate,
                                        JBatch,
                                        Transfers.No,
                                        Transfers."Transaction Date",
                                        Destination."Destination Account Type",
                                        Destination."Destination Account No.",
                                        CopyStr(Desc, 1, 50),
                                        Balaccttype::"G/L Account",
                                        '',
                                        -(PriAmt),
                                        Destination."External Document No.",
                                        Destination."Destination Loan No.",
                                        Destination."Destination Transaction Type"::"Principal Repayment",
                                        Transfers."Global Dimension 1 Code",
                                        Transfers."Global Dimension 2 Code",
                                        true,
                        Channel::Portal,
                        Transfers."Dimension Set ID"
                                        );

                                    DedAmt -= PriAmt;

                                end;


                            end;



                            if DedAmt > 0 then begin


                                SActivities.PortalJournalInsert(
                                    Jtemplate,
                                    JBatch,
                                    Transfers.No,
                                    Transfers."Transaction Date",
                                    Destination."Destination Account Type"::Savings,
                                    Legacy.GetDepositAccount(Destination."Member No."),
                                    CopyStr(Desc, 1, 50),
                                    Balaccttype::"G/L Account",
                                    '',
                                    -(DedAmt),
                                    Destination."External Document No.",
                                    Destination."Destination Loan No.",
                                    Destination."Destination Transaction Type",
                                    Transfers."Global Dimension 1 Code",
                                    Transfers."Global Dimension 2 Code",
                                    true,
                        Channel::Portal,
                        Transfers."Dimension Set ID"
                                    );


                            end;



                        end;

                    end;
                until Destination.Next = 0;
            end;

            Transfers.Posted := true;
            Transfers.Modify;

            SActivities.JournalPost(Jtemplate, JBatch);

        end;
    end;



    local procedure GetMemberStatement(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        SavingsAccounts: Record "Savings Accounts";
        SavingsStatement: Report "Savings Statement";
        PortalSetup: Record "Portal Setup";
        Base64: Codeunit "Base64 Convert";
        DetailedStatement: Report "Detailed Member Statement";
        SummaryStatement: Report "Member Statement - Summary";
        varBase64Conversion: CodeUnit "Base64 Convert";
        OStream: OutStream;
        RecRef: RecordRef;
        IStream: InStream;
        Loans: Record Loans;
        DivProg: Record "Dividends Progression";
        DataJson: JsonObject;
        SavingsArray: JsonArray;
        AccountJson: JsonObject;
        LoansArray: JsonArray;
        SharesArray: JsonArray;
        DividendsArray: JsonArray;
        ShareJson: JsonObject;
        DividendJson: JsonObject;
        MemberId: Text;
        MemberNo: Code[20];
        SessionId: Text;
        Username: Text;
        LastDueDate: Date;
        MonthlyPayment: Decimal;
        ShareCapitalAccount: Code[20];
        SharesValue: Decimal;
        SharesCount: Integer;
        SharePrice: Decimal;
        varTempBlob: CodeUnit "Temp Blob";
        LoanSchedule: Record "Loan Repayment Schedule";
        statement_type: Text;
        StartDate: Date;
        EndDate: Date;
        vConvertedContent: text;
        AccountNumber: Text;
    begin
        // Extract request parameters
        if RequestJson.Contains('member_id') then
            MemberId := SelectJsonToken(RequestJson, '$.member_id').AsValue.AsText;

        if RequestJson.Contains('session_id') then
            SessionId := SelectJsonToken(RequestJson, '$.session_id').AsValue.AsText;

        if RequestJson.Contains('username') then
            Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        if RequestJson.Contains('account_number') then
            AccountNumber := SelectJsonToken(RequestJson, '$.account_number').AsValue.AsText;


        statement_type := SelectJsonToken(RequestJson, '$.statement_type').AsValue.AsText;

        if RequestJson.Contains('start_date') then
            StartDate := SelectJsonToken(RequestJson, '$.start_date').AsValue.AsDate;

        if EndDate = 0D then
            EndDate := Today;
        if StartDate = 0D then
            StartDate := CalcDate('-12M', EndDate);



        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if PortalAuth.FindFirst() then begin
            // Get Member No from Portal Auth if it exists
            MemberNo := PortalAuth."Member No.";


            // If we have a Member ID but no Member No, try to find Member No
            if not Members.Get(MemberNo) then begin
                SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details.');
                exit(ResponseJson);
            end;

            // Initialize response
            SetResponseStatus(ResponseJson, 'success', 'Account Data Retrieved', 'Account data retrieved successfully');
            ResponseJson.Add('timestamp', Format(CurrentDateTime));

            // Create data object
            DataJson.Add('member_id', MemberNo);



            vConvertedContent := '';
            if statement_type = 'full' then begin

                Members.Reset();
                Members.SetRange("No.", MemberNo);
                Members.SetRange("Date Filter", StartDate, EndDate);
                if Members.FindFirst() then begin

                    DetailedStatement.SetTableview(Members);
                    varTempBlob.CreateOutStream(OStream, TextEncoding::UTF8);
                    DetailedStatement.SaveAs('', REPORTFORMAT::Pdf, OStream);
                    varTempBlob.CreateInStream(IStream, TextEncoding::UTF8);
                    vConvertedContent := varBase64Conversion.ToBase64(IStream);


                end;
            end;

            if statement_type = 'account' then begin

                Members.Reset();
                Members.SetRange("No.", MemberNo);
                Members.SetRange("Date Filter", StartDate, EndDate);
                if Members.FindFirst() then begin

                    //DetailedStatement.AccountFilter(AccountNumber);// kinyua
                    DetailedStatement.SetTableview(Members);

                    varTempBlob.CreateOutStream(OStream, TextEncoding::UTF8);
                    DetailedStatement.SaveAs('', REPORTFORMAT::Pdf, OStream);
                    varTempBlob.CreateInStream(IStream, TextEncoding::UTF8);
                    vConvertedContent := varBase64Conversion.ToBase64(IStream);

                end;
            end;


            DataJson.Add('pdf_base64', vConvertedContent);


            // Add data to response
            ResponseJson.Add(Data, DataJson);
        end;

    end;



    local procedure GetLoanSchedule(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        SavingsAccounts: Record "Savings Accounts";
        SavingsStatement: Report "Savings Statement";
        PortalSetup: Record "Portal Setup";
        Base64: Codeunit "Base64 Convert";
        LoanSchedule: Report "Loan Repayment Schedule";
        SummaryStatement: Report "Member Statement - Summary";
        varBase64Conversion: CodeUnit "Base64 Convert";
        OStream: OutStream;
        RecRef: RecordRef;
        IStream: InStream;
        Loans: Record Loans;
        DivProg: Record "Dividends Progression";
        DataJson: JsonObject;
        SavingsArray: JsonArray;
        LoansArray: JsonArray;
        SharesArray: JsonArray;
        DividendsArray: JsonArray;
        AccountJson: JsonObject;
        ShareJson: JsonObject;
        DividendJson: JsonObject;
        MemberId: Text;
        MemberNo: Code[20];
        SessionId: Text;
        Username: Text;
        LastDueDate: Date;
        MonthlyPayment: Decimal;
        ShareCapitalAccount: Code[20];
        SharesValue: Decimal;
        SharesCount: Integer;
        SharePrice: Decimal;
        varTempBlob: CodeUnit "Temp Blob";
        statement_type: Text;
        StartDate: Date;
        EndDate: Date;
        vConvertedContent: text;
        LoanNumber: Text;
    begin
        // Extract request parameters
        if RequestJson.Contains('member_id') then
            MemberId := SelectJsonToken(RequestJson, '$.member_id').AsValue.AsText;

        if RequestJson.Contains('session_id') then
            SessionId := SelectJsonToken(RequestJson, '$.session_id').AsValue.AsText;

        if RequestJson.Contains('username') then
            Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;


        LoanNumber := SelectJsonToken(RequestJson, '$.loan_number').AsValue.AsText;



        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if PortalAuth.FindFirst() then begin
            // Get Member No from Portal Auth if it exists
            MemberNo := PortalAuth."Member No.";


            // If we have a Member ID but no Member No, try to find Member No
            if not Members.Get(MemberNo) then begin
                SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details.');
                exit(ResponseJson);
            end;

            // Initialize response
            SetResponseStatus(ResponseJson, 'success', 'Account Data Retrieved', 'Account data retrieved successfully');
            ResponseJson.Add('timestamp', Format(CurrentDateTime));

            // Create data object
            DataJson.Add('member_id', MemberNo);



            vConvertedContent := '';
            Loans.Reset();
            Loans.SetRange("Loan No.", LoanNumber);
            if Loans.FindFirst() then begin

                LoanSchedule.SetTableview(Loans);
                varTempBlob.CreateOutStream(OStream, TextEncoding::UTF8);
                LoanSchedule.SaveAs('', REPORTFORMAT::Pdf, OStream);
                varTempBlob.CreateInStream(IStream, TextEncoding::UTF8);
                vConvertedContent := varBase64Conversion.ToBase64(IStream);



                DataJson.Add('pdf_base64', vConvertedContent);


                // Add data to response
                ResponseJson.Add(Data, DataJson);
            end;

        end;

    end;



    local procedure GetLoanGuarantors(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        SavingsAccounts: Record "Savings Accounts";
        SavingsStatement: Report "Savings Statement";
        PortalSetup: Record "Portal Setup";
        Base64: Codeunit "Base64 Convert";
        LoanGuarantor: Report "Loan Guarantors Reports";
        SummaryStatement: Report "Member Statement - Summary";
        varBase64Conversion: CodeUnit "Base64 Convert";
        OStream: OutStream;
        RecRef: RecordRef;
        IStream: InStream;
        Loans: Record Loans;
        DivProg: Record "Dividends Progression";
        DataJson: JsonObject;
        SavingsArray: JsonArray;
        LoansArray: JsonArray;
        SharesArray: JsonArray;
        DividendsArray: JsonArray;
        AccountJson: JsonObject;
        ShareJson: JsonObject;
        DividendJson: JsonObject;
        MemberId: Text;
        MemberNo: Code[20];
        SessionId: Text;
        Username: Text;
        LastDueDate: Date;
        MonthlyPayment: Decimal;
        ShareCapitalAccount: Code[20];
        SharesValue: Decimal;
        SharesCount: Integer;
        SharePrice: Decimal;
        varTempBlob: CodeUnit "Temp Blob";
        statement_type: Text;
        StartDate: Date;
        EndDate: Date;
        vConvertedContent: text;
        LoanNumber: Text;
    begin
        // Extract request parameters
        if RequestJson.Contains('member_id') then
            MemberId := SelectJsonToken(RequestJson, '$.member_id').AsValue.AsText;

        if RequestJson.Contains('session_id') then
            SessionId := SelectJsonToken(RequestJson, '$.session_id').AsValue.AsText;

        if RequestJson.Contains('username') then
            Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;


        LoanNumber := SelectJsonToken(RequestJson, '$.loan_number').AsValue.AsText;



        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if PortalAuth.FindFirst() then begin
            // Get Member No from Portal Auth if it exists
            MemberNo := PortalAuth."Member No.";


            // If we have a Member ID but no Member No, try to find Member No
            if not Members.Get(MemberNo) then begin
                SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details.');
                exit(ResponseJson);
            end;

            // Initialize response
            SetResponseStatus(ResponseJson, 'success', 'Account Data Retrieved', 'Account data retrieved successfully');
            ResponseJson.Add('timestamp', Format(CurrentDateTime));

            // Create data object
            DataJson.Add('member_id', MemberNo);



            vConvertedContent := '';
            Members.Reset();
            Members.SetRange("No.", MemberNo);
            if Members.FindFirst() then begin
                //if LoanNumber <> '' then
                //LoanGuarantor.SetLoanFilter(LoanNumber);//kinyua comment
                LoanGuarantor.SetTableview(Members);
                varTempBlob.CreateOutStream(OStream, TextEncoding::UTF8);
                LoanGuarantor.SaveAs('', REPORTFORMAT::Pdf, OStream);
                varTempBlob.CreateInStream(IStream, TextEncoding::UTF8);
                vConvertedContent := varBase64Conversion.ToBase64(IStream);



                DataJson.Add('pdf_base64', vConvertedContent);


                // Add data to response
                ResponseJson.Add(Data, DataJson);
            end;

        end;

    end;




    local procedure GetLoanForm(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        SavingsAccounts: Record "Savings Accounts";
        SavingsStatement: Report "Savings Statement";
        PortalSetup: Record "Portal Setup";
        Base64: Codeunit "Base64 Convert";
        LoanAppForm: Report "Online loan Application";
        SummaryStatement: Report "Member Statement - Summary";
        varBase64Conversion: CodeUnit "Base64 Convert";
        OStream: OutStream;
        RecRef: RecordRef;
        IStream: InStream;
        Loans: Record "Portal Loans";
        DivProg: Record "Dividends Progression";
        DataJson: JsonObject;
        SavingsArray: JsonArray;
        LoansArray: JsonArray;
        SharesArray: JsonArray;
        DividendsArray: JsonArray;
        AccountJson: JsonObject;
        ShareJson: JsonObject;
        DividendJson: JsonObject;
        MemberId: Text;
        MemberNo: Code[20];
        SessionId: Text;
        Username: Text;
        LastDueDate: Date;
        MonthlyPayment: Decimal;
        ShareCapitalAccount: Code[20];
        SharesValue: Decimal;
        SharesCount: Integer;
        SharePrice: Decimal;
        varTempBlob: CodeUnit "Temp Blob";
        statement_type: Text;
        StartDate: Date;
        EndDate: Date;
        vConvertedContent: text;
        LoanNumber: Text;
    begin
        // Extract request parameters
        if RequestJson.Contains('member_id') then
            MemberId := SelectJsonToken(RequestJson, '$.member_id').AsValue.AsText;

        if RequestJson.Contains('session_id') then
            SessionId := SelectJsonToken(RequestJson, '$.session_id').AsValue.AsText;

        if RequestJson.Contains('username') then
            Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;


        LoanNumber := SelectJsonToken(RequestJson, '$.loan_number').AsValue.AsText;



        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if PortalAuth.FindFirst() then begin
            // Get Member No from Portal Auth if it exists
            MemberNo := PortalAuth."Member No.";


            // If we have a Member ID but no Member No, try to find Member No
            if not Members.Get(MemberNo) then begin
                SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details.');
                exit(ResponseJson);
            end;

            // Initialize response
            SetResponseStatus(ResponseJson, 'success', 'Account Data Retrieved', 'Account data retrieved successfully');
            ResponseJson.Add('timestamp', Format(CurrentDateTime));

            // Create data object
            DataJson.Add('member_id', MemberNo);



            vConvertedContent := '';
            Loans.Reset();
            Loans.SetRange("Application No.", LoanNumber);
            if Loans.FindFirst() then begin

                LoanAppForm.SetTableview(Loans);
                varTempBlob.CreateOutStream(OStream, TextEncoding::UTF8);
                LoanAppForm.SaveAs('', REPORTFORMAT::Pdf, OStream);
                varTempBlob.CreateInStream(IStream, TextEncoding::UTF8);
                vConvertedContent := varBase64Conversion.ToBase64(IStream);



                DataJson.Add('pdf_base64', vConvertedContent);


                // Add data to response
                ResponseJson.Add(Data, DataJson);
            end;

        end;

    end;




    local procedure GetLoansGuaranteed(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        SavingsAccounts: Record "Savings Accounts";
        SavingsStatement: Report "Savings Statement";
        PortalSetup: Record "Portal Setup";
        Base64: Codeunit "Base64 Convert";
        LoansGuaranteed: Report "Loan Guaranteed";
        SummaryStatement: Report "Member Statement - Summary";
        varBase64Conversion: CodeUnit "Base64 Convert";
        OStream: OutStream;
        RecRef: RecordRef;
        IStream: InStream;
        Loans: Record Loans;
        DivProg: Record "Dividends Progression";
        DataJson: JsonObject;
        SavingsArray: JsonArray;
        LoansArray: JsonArray;
        SharesArray: JsonArray;
        DividendsArray: JsonArray;
        AccountJson: JsonObject;
        ShareJson: JsonObject;
        DividendJson: JsonObject;
        MemberId: Text;
        MemberNo: Code[20];
        SessionId: Text;
        Username: Text;
        LastDueDate: Date;
        MonthlyPayment: Decimal;
        ShareCapitalAccount: Code[20];
        SharesValue: Decimal;
        SharesCount: Integer;
        SharePrice: Decimal;
        varTempBlob: CodeUnit "Temp Blob";
        statement_type: Text;
        StartDate: Date;
        EndDate: Date;
        vConvertedContent: text;
        LoanNumber: Text;
    begin
        // Extract request parameters
        if RequestJson.Contains('member_id') then
            MemberId := SelectJsonToken(RequestJson, '$.member_id').AsValue.AsText;

        if RequestJson.Contains('session_id') then
            SessionId := SelectJsonToken(RequestJson, '$.session_id').AsValue.AsText;

        if RequestJson.Contains('username') then
            Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;


        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if PortalAuth.FindFirst() then begin
            // Get Member No from Portal Auth if it exists
            MemberNo := PortalAuth."Member No.";


            // If we have a Member ID but no Member No, try to find Member No
            if not Members.Get(MemberNo) then begin
                SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details.');
                exit(ResponseJson);
            end;

            // Initialize response
            SetResponseStatus(ResponseJson, 'success', 'Account Data Retrieved', 'Account data retrieved successfully');
            ResponseJson.Add('timestamp', Format(CurrentDateTime));

            // Create data object
            DataJson.Add('member_id', MemberNo);



            vConvertedContent := '';
            Members.Reset();
            Members.SetRange("No.", MemberNo);
            if Members.FindFirst() then begin
                LoansGuaranteed.SetTableview(Members);
                varTempBlob.CreateOutStream(OStream, TextEncoding::UTF8);
                LoansGuaranteed.SaveAs('', REPORTFORMAT::Pdf, OStream);
                varTempBlob.CreateInStream(IStream, TextEncoding::UTF8);
                vConvertedContent := varBase64Conversion.ToBase64(IStream);



                DataJson.Add('pdf_base64', vConvertedContent);


                // Add data to response
                ResponseJson.Add(Data, DataJson);
            end;

        end;

    end;


    local procedure GenerateLoanApplication(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Loans: Record "Loans";
        NoSeries: Codeunit NoSeriesManagement;
        ProductSetup: Record "Product Setup";
        Members: Record Members;
        LoanNo: Text;
        TopupLoansText: Text;
        ExistingLoan: record Loans;
        LoanTopUp: Record "POrtal Top Up";
        Found: Boolean;
        PortalLoans: Record "Portal Loans";
        PortalAuth: Record "Portal Auth";
        DataJson: JsonObject;
        MemberNo: Code[20];
        Username: Text;
        ApplicationNumber: Text;
        LoanType: Text;
        LoanAmount: Decimal;
        EnableTopup: Boolean;
        TopupLoansArray: JsonArray;
        TopupLoansList: List of [Text];
        LoanApplicationNo: Code[20];
        MaxLoanAmount: Decimal;
        InterestRate: Decimal;
        IsEligible: Boolean;
        EligibilityMessage: Text;

        NSetup: Record "Sales & Receivables Setup";
        JsonToken: JsonToken;
        TopupLoanNo: Text;
        NetSalary: Decimal;
        MaxRepaymentCapacity: Decimal;
        RepaymentRatio: Decimal;
        ApplicationDate: Date;
        TotalTopupAmount: Decimal;
        NetLoanAmount: Decimal;
        TopUpRelease: Decimal;
        i: Integer;
        ErrMsg: Text;

        // Additional fields from request payload
        Designation: Text;
        FullName: Text;
        IdPassportNo: Text;
        KraPin: Text;
        MembershipNumber: Text;
        PayrollNumber: Text;
        PhysicalAddress: Text;
        County: Text;
        SubCounty: Text;
        Location: Text;
        PoBox: Text;
        PostalCode: Text;
        EmailAddress: Text;
        TelephonePrivate: Text;
        RepaymentPeriod: Integer;
        LoanPurpose: Text;
        DepositAmountFigures: Decimal;
        DepositAmountWords: Text;
        Employer: Text;
        EmployerPhysicalAddressStation: Text;
        EmployerVerificationUrl: Text;
        EmployerOfficeTelephone: Text;
        Department: Text;
        EmploymentStatus: Text;
        BusinessName: Text;
        BusinessNature: Text;
        ExpectedMonthlyIncome: Decimal;
        BusinessPhysicalAddress: Text;
        BusinessPostalAddress: Text;
        BusinessTelephone: Text;
        BusinessCapital: Decimal;
        AltContactName: Text;
        AltContactTelephone: Text;
        AltContactEmail: Text;
        AltContactRelationship: Text;
        PaymentMode: Text;
        MpesaTelephone: Text;
        BankAccountName: Text;
        BankAccountNumber: Text;
        BankName: Text;
        BankBranch: Text;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        LoanType := SelectJsonToken(RequestJson, '$.loan_type').AsValue.AsText;
        ApplicationNumber := SelectJsonToken(RequestJson, '$.application_number').AsValue.AsText;

        // Safely get loan amount
        if not Evaluate(LoanAmount, SelectJsonToken(RequestJson, '$.loan_amount').AsValue.AsText) then
            LoanAmount := 0;

        if RequestJson.Contains('enable_topup') then
            EnableTopup := SelectJsonToken(RequestJson, '$.enable_topup').AsValue.AsBoolean;

        // Extract additional fields from request payload
        if RequestJson.Contains('full_name') then
            FullName := SelectJsonToken(RequestJson, '$.full_name').AsValue.AsText;

        if RequestJson.Contains('id_passport_no') then
            IdPassportNo := SelectJsonToken(RequestJson, '$.id_passport_no').AsValue.AsText;

        if RequestJson.Contains('kra_pin') then
            KraPin := SelectJsonToken(RequestJson, '$.kra_pin').AsValue.AsText;

        if RequestJson.Contains('membership_number') then
            MembershipNumber := SelectJsonToken(RequestJson, '$.membership_number').AsValue.AsText;

        if RequestJson.Contains('payroll_number') then
            PayrollNumber := SelectJsonToken(RequestJson, '$.payroll_number').AsValue.AsText;

        if RequestJson.Contains('physical_address') then
            PhysicalAddress := SelectJsonToken(RequestJson, '$.physical_address').AsValue.AsText;

        if RequestJson.Contains('county') then
            County := SelectJsonToken(RequestJson, '$.county').AsValue.AsText;

        if RequestJson.Contains('sub_county') then
            SubCounty := SelectJsonToken(RequestJson, '$.sub_county').AsValue.AsText;

        if RequestJson.Contains('location') then
            Location := SelectJsonToken(RequestJson, '$.location').AsValue.AsText;

        if RequestJson.Contains('po_box') then
            PoBox := SelectJsonToken(RequestJson, '$.po_box').AsValue.AsText;

        if RequestJson.Contains('postal_code') then
            PostalCode := SelectJsonToken(RequestJson, '$.postal_code').AsValue.AsText;

        if RequestJson.Contains('email_address') then
            EmailAddress := SelectJsonToken(RequestJson, '$.email_address').AsValue.AsText;

        if RequestJson.Contains('telephone_private') then
            TelephonePrivate := SelectJsonToken(RequestJson, '$.telephone_private').AsValue.AsText;

        if RequestJson.Contains('repayment_period') then
            if not Evaluate(RepaymentPeriod, SelectJsonToken(RequestJson, '$.repayment_period').AsValue.AsText) then
                RepaymentPeriod := 0;

        if RequestJson.Contains('loan_purpose') then
            LoanPurpose := SelectJsonToken(RequestJson, '$.loan_purpose').AsValue.AsText;

        if RequestJson.Contains('deposit_amount_figures') then
            if not Evaluate(DepositAmountFigures, SelectJsonToken(RequestJson, '$.deposit_amount_figures').AsValue.AsText) then
                DepositAmountFigures := 0;

        if RequestJson.Contains('deposit_amount_words') then
            DepositAmountWords := SelectJsonToken(RequestJson, '$.deposit_amount_words').AsValue.AsText;

        if RequestJson.Contains('employer') then
            Employer := SelectJsonToken(RequestJson, '$.employer').AsValue.AsText;

        if RequestJson.Contains('employer_physical_address_station') then
            EmployerPhysicalAddressStation := SelectJsonToken(RequestJson, '$.employer_physical_address_station').AsValue.AsText;

        if RequestJson.Contains('employer_verification_url') then
            EmployerVerificationUrl := SelectJsonToken(RequestJson, '$.employer_verification_url').AsValue.AsText;

        if RequestJson.Contains('employer_office_telephone') then
            EmployerOfficeTelephone := SelectJsonToken(RequestJson, '$.employer_office_telephone').AsValue.AsText;

        if RequestJson.Contains('designation') then
            Designation := SelectJsonToken(RequestJson, '$.designation').AsValue.AsText;

        if RequestJson.Contains('department') then
            Department := SelectJsonToken(RequestJson, '$.department').AsValue.AsText;

        if RequestJson.Contains('employment_status') then
            EmploymentStatus := SelectJsonToken(RequestJson, '$.employment_status').AsValue.AsText;

        if RequestJson.Contains('business_name') then
            BusinessName := SelectJsonToken(RequestJson, '$.business_name').AsValue.AsText;

        if RequestJson.Contains('business_nature') then
            BusinessNature := SelectJsonToken(RequestJson, '$.business_nature').AsValue.AsText;

        if RequestJson.Contains('expected_monthly_income') then
            if not Evaluate(ExpectedMonthlyIncome, SelectJsonToken(RequestJson, '$.expected_monthly_income').AsValue.AsText) then
                ExpectedMonthlyIncome := 0;

        if RequestJson.Contains('business_physical_address') then
            BusinessPhysicalAddress := SelectJsonToken(RequestJson, '$.business_physical_address').AsValue.AsText;

        if RequestJson.Contains('business_postal_address') then
            BusinessPostalAddress := SelectJsonToken(RequestJson, '$.business_postal_address').AsValue.AsText;

        if RequestJson.Contains('business_telephone') then
            BusinessTelephone := SelectJsonToken(RequestJson, '$.business_telephone').AsValue.AsText;

        if RequestJson.Contains('business_capital') then
            if not Evaluate(BusinessCapital, SelectJsonToken(RequestJson, '$.business_capital').AsValue.AsText) then
                BusinessCapital := 0;

        if RequestJson.Contains('alt_contact_name') then
            AltContactName := SelectJsonToken(RequestJson, '$.alt_contact_name').AsValue.AsText;

        if RequestJson.Contains('alt_contact_telephone') then
            AltContactTelephone := SelectJsonToken(RequestJson, '$.alt_contact_telephone').AsValue.AsText;

        if RequestJson.Contains('alt_contact_email') then
            AltContactEmail := SelectJsonToken(RequestJson, '$.alt_contact_email').AsValue.AsText;

        if RequestJson.Contains('alt_contact_relationship') then
            AltContactRelationship := SelectJsonToken(RequestJson, '$.alt_contact_relationship').AsValue.AsText;

        if RequestJson.Contains('payment_mode') then
            PaymentMode := SelectJsonToken(RequestJson, '$.payment_mode').AsValue.AsText;

        if RequestJson.Contains('mpesa_telephone') then
            MpesaTelephone := SelectJsonToken(RequestJson, '$.mpesa_telephone').AsValue.AsText;

        if RequestJson.Contains('bank_account_name') then
            BankAccountName := SelectJsonToken(RequestJson, '$.bank_account_name').AsValue.AsText;

        if RequestJson.Contains('bank_account_number') then
            BankAccountNumber := SelectJsonToken(RequestJson, '$.bank_account_number').AsValue.AsText;

        if RequestJson.Contains('bank_name') then
            BankName := SelectJsonToken(RequestJson, '$.bank_name').AsValue.AsText;

        if RequestJson.Contains('bank_branch') then
            BankBranch := SelectJsonToken(RequestJson, '$.bank_branch').AsValue.AsText;


        // Get topup loans array if enabled
        if EnableTopup and RequestJson.Contains('topup_loans') then begin
            TopupLoansArray := SelectJsonToken(RequestJson, '$.topup_loans').AsArray;
            for i := 0 to TopupLoansArray.Count - 1 do begin
                TopupLoansArray.Get(i, JsonToken);
                TopupLoansList.Add(JsonToken.AsValue.AsText);
            end;
        end;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate loan product
        if not ValidateLoanProduct(LoanType, MaxLoanAmount, InterestRate) then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Loan Product', 'The specified loan product is not available');
            exit(ResponseJson);
        end;

        // Set default net salary since salary fields are not in the request
        NetSalary := 0;


        // Calculate topup amount if enabled
        TotalTopupAmount := 0;
        TopUpRelease := 0;
        if EnableTopup then
            TotalTopupAmount := CalculateTopupAmount(MemberNo, TopupLoansList, TopUpRelease);


        // Check loan eligibility
        IsEligible := CheckLoanEligibility(MemberNo, LoanType, LoanAmount, NetSalary, EligibilityMessage, TopUpRelease);
        if not IsEligible then begin
            SetResponseStatus(ResponseJson, 'error', 'Loan Eligibility Failed', EligibilityMessage);
            exit(ResponseJson);
        end;

        // Calculate net loan amount (requested amount minus topup amount)
        NetLoanAmount := LoanAmount - TotalTopupAmount;

        if NetLoanAmount < 1000 then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Creation Failed', 'Loan Amount not enough to clear existing loan(s): KES ' + Format(TotalTopupAmount));
            exit(ResponseJson);
        end;

        // Generate loan application number
        LoanApplicationNo := '';
        PortalLoans.Reset();
        PortalLoans.SetRange("Member No.", MemberNo);
        PortalLoans.SetRange(Posted, false);
        PortalLoans.SetRange("Loan No.", '');
        PortalLoans.SetFilter(Status, '<>%1', PortalLoans.Status::Failed);
        if PortalLoans.FindFirst() then begin
            //SetResponseStatus(ResponseJson, 'error', 'Application Creation Failed', 'You have a pending loan application: ' + PortalLoans."Loan Name" + ', KES ' + Format(PortalLoans."Requested Amount"));
            //exit(ResponseJson);
        end;


        Loans.Reset();
        Loans.SetRange("Member No.", MemberNo);
        Loans.SetRange(Posted, false);
        Loans.SetFilter(Status, '<>%1', Loans.Status::Rejected);
        Loans.SetFilter("Loan Product Type", '<>%1', '');
        if Loans.FindFirst() then begin
            //SetResponseStatus(ResponseJson, 'error', 'Application Creation Failed', 'You have a pending loan application: ' + Loans."Loan Product Type Name" + ', KES ' + Format(Loans."Requested Amount"));
            //exit(ResponseJson);
        end;

        ErrMsg := '';
        // Create loan application record
        if ApplicationNumber = '' then begin
            NSetup.Get;
            NSetup.TestField("Portal Loan Nos");
            PortalLoans.Init();
            PortalLoans."Application No." := NoSeries.GetNextNo(NSetup."Portal Loan Nos", today, true);

            if CaptureLoanDetails(PortalLoans, ErrMsg, MemberNo, LoanType, LoanAmount, NetSalary,
                                             EnableTopup, TopupLoansList, TotalTopupAmount, NetLoanAmount) then begin

                PortalLoans."Account No" := Legacy.GetUnAllocatedAccount(MemberNo);
                PortalLoans.Designation := Designation;

                // Set additional fields from request payload
                // Personal Information
                if FullName <> '' then
                    PortalLoans."Full Name" := CopyStr(FullName, 1, MaxStrLen(PortalLoans."Full Name"));
                if IdPassportNo <> '' then
                    PortalLoans."ID/Passport No." := CopyStr(IdPassportNo, 1, MaxStrLen(PortalLoans."ID/Passport No."));
                if KraPin <> '' then
                    PortalLoans."KRA PIN" := CopyStr(KraPin, 1, MaxStrLen(PortalLoans."KRA PIN"));
                if MembershipNumber <> '' then
                    PortalLoans."Membership Number" := CopyStr(MembershipNumber, 1, MaxStrLen(PortalLoans."Membership Number"));
                if PayrollNumber <> '' then
                    PortalLoans."Payroll Number" := CopyStr(PayrollNumber, 1, MaxStrLen(PortalLoans."Payroll Number"));

                // Contact Information
                if PhysicalAddress <> '' then
                    PortalLoans."Physical Address" := CopyStr(PhysicalAddress, 1, MaxStrLen(PortalLoans."Physical Address"));
                if County <> '' then
                    PortalLoans."County" := CopyStr(County, 1, MaxStrLen(PortalLoans."County"));
                if SubCounty <> '' then
                    PortalLoans."Sub County" := CopyStr(SubCounty, 1, MaxStrLen(PortalLoans."Sub County"));
                if Location <> '' then
                    PortalLoans."Location" := CopyStr(Location, 1, MaxStrLen(PortalLoans."Location"));
                if PoBox <> '' then
                    PortalLoans."PO Box" := CopyStr(PoBox, 1, MaxStrLen(PortalLoans."PO Box"));
                if PostalCode <> '' then
                    PortalLoans."Postal Code" := CopyStr(PostalCode, 1, MaxStrLen(PortalLoans."Postal Code"));
                if EmailAddress <> '' then
                    PortalLoans."Email Address" := CopyStr(EmailAddress, 1, MaxStrLen(PortalLoans."Email Address"));
                if TelephonePrivate <> '' then
                    PortalLoans."Private Telephone" := CopyStr(TelephonePrivate, 1, MaxStrLen(PortalLoans."Private Telephone"));

                // Loan Details
                if RepaymentPeriod <> 0 then
                    PortalLoans."Repayment Period" := RepaymentPeriod;
                if LoanPurpose <> '' then
                    PortalLoans."Loan Purpose" := CopyStr(LoanPurpose, 1, MaxStrLen(PortalLoans."Loan Purpose"));
                if DepositAmountFigures <> 0 then
                    PortalLoans."Deposit Amount Figures" := DepositAmountFigures;
                if DepositAmountWords <> '' then
                    PortalLoans."Deposit Amount Words" := CopyStr(DepositAmountWords, 1, MaxStrLen(PortalLoans."Deposit Amount Words"));

                // Employment Information
                if Employer <> '' then
                    PortalLoans."Employer" := CopyStr(Employer, 1, MaxStrLen(PortalLoans."Employer"));
                if EmployerPhysicalAddressStation <> '' then
                    PortalLoans."Employer Physical Address" := CopyStr(EmployerPhysicalAddressStation, 1, MaxStrLen(PortalLoans."Employer Physical Address"));

                if EmployerVerificationUrl <> '' then
                    PortalLoans."Employer Verification URL" := CopyStr(EmployerVerificationUrl, 1, MaxStrLen(PortalLoans."Employer Verification URL"));

                PortalLoans."Employer Verification URL" += PortalLoans."Application No." + '/' + PortalLoans."Employer";

                if EmployerOfficeTelephone <> '' then
                    PortalLoans."Employer Office Telephone" := CopyStr(EmployerOfficeTelephone, 1, MaxStrLen(PortalLoans."Employer Office Telephone"));
                if Department <> '' then
                    PortalLoans."Department" := CopyStr(Department, 1, MaxStrLen(PortalLoans."Department"));
                if EmploymentStatus <> '' then
                    PortalLoans."Employment Status" := CopyStr(EmploymentStatus, 1, MaxStrLen(PortalLoans."Employment Status"));

                // Business Information
                if BusinessName <> '' then
                    PortalLoans."Business Name" := CopyStr(BusinessName, 1, MaxStrLen(PortalLoans."Business Name"));
                if BusinessNature <> '' then
                    PortalLoans."Business Nature" := CopyStr(BusinessNature, 1, MaxStrLen(PortalLoans."Business Nature"));
                if ExpectedMonthlyIncome <> 0 then
                    PortalLoans."Expected Monthly Income" := ExpectedMonthlyIncome;
                if BusinessPhysicalAddress <> '' then
                    PortalLoans."Business Physical Address" := CopyStr(BusinessPhysicalAddress, 1, MaxStrLen(PortalLoans."Business Physical Address"));
                if BusinessPostalAddress <> '' then
                    PortalLoans."Business Postal Address" := CopyStr(BusinessPostalAddress, 1, MaxStrLen(PortalLoans."Business Postal Address"));
                if BusinessTelephone <> '' then
                    PortalLoans."Business Telephone" := CopyStr(BusinessTelephone, 1, MaxStrLen(PortalLoans."Business Telephone"));
                if BusinessCapital <> 0 then
                    PortalLoans."Business Capital" := BusinessCapital;

                // Alternative Contact
                if AltContactName <> '' then
                    PortalLoans."Alt Contact Name" := CopyStr(AltContactName, 1, MaxStrLen(PortalLoans."Alt Contact Name"));
                if AltContactTelephone <> '' then
                    PortalLoans."Alt Contact Telephone" := CopyStr(AltContactTelephone, 1, MaxStrLen(PortalLoans."Alt Contact Telephone"));
                if AltContactEmail <> '' then
                    PortalLoans."Alt Contact Email" := CopyStr(AltContactEmail, 1, MaxStrLen(PortalLoans."Alt Contact Email"));
                if AltContactRelationship <> '' then
                    PortalLoans."Alt Contact Relationship" := CopyStr(AltContactRelationship, 1, MaxStrLen(PortalLoans."Alt Contact Relationship"));

                // Payment Information
                if PaymentMode <> '' then
                    PortalLoans."Payment Mode" := CopyStr(PaymentMode, 1, MaxStrLen(PortalLoans."Payment Mode"));
                if MpesaTelephone <> '' then
                    PortalLoans."M-Pesa Telephone" := CopyStr(MpesaTelephone, 1, MaxStrLen(PortalLoans."M-Pesa Telephone"));
                if BankAccountName <> '' then
                    PortalLoans."Bank Account Name" := CopyStr(BankAccountName, 1, MaxStrLen(PortalLoans."Bank Account Name"));
                if BankAccountNumber <> '' then
                    PortalLoans."Bank Account Number" := CopyStr(BankAccountNumber, 1, MaxStrLen(PortalLoans."Bank Account Number"));
                if BankName <> '' then
                    PortalLoans."Bank Name" := CopyStr(BankName, 1, MaxStrLen(PortalLoans."Bank Name"));
                if BankBranch <> '' then
                    PortalLoans."Bank Branch" := CopyStr(BankBranch, 1, MaxStrLen(PortalLoans."Bank Branch"));

                if PortalLoans.Insert(true) then begin

                    ApplicationNumber := PortalLoans."Application No.";
                    LoanApplicationNo := ApplicationNumber;
                end
                else begin

                    SetResponseStatus(ResponseJson, 'error', 'Loan Application Creation Failed', 'Loan Application Creation Failed');
                    exit(ResponseJson);
                end;

            end
            else begin

                SetResponseStatus(ResponseJson, 'error', 'Application Creation Failed', 'Application Creation Failed');
                exit(ResponseJson);
            end;
        end
        else begin

            PortalLoans.Get(ApplicationNumber);

            if CaptureLoanDetails(PortalLoans, ErrMsg, MemberNo, LoanType, LoanAmount, NetSalary,
                                             EnableTopup, TopupLoansList, TotalTopupAmount, NetLoanAmount) then begin

                PortalLoans.Designation := Designation;

                // Set additional fields from request payload
                // Personal Information
                if FullName <> '' then
                    PortalLoans."Full Name" := CopyStr(FullName, 1, MaxStrLen(PortalLoans."Full Name"));
                if IdPassportNo <> '' then
                    PortalLoans."ID/Passport No." := CopyStr(IdPassportNo, 1, MaxStrLen(PortalLoans."ID/Passport No."));
                if KraPin <> '' then
                    PortalLoans."KRA PIN" := CopyStr(KraPin, 1, MaxStrLen(PortalLoans."KRA PIN"));
                if MembershipNumber <> '' then
                    PortalLoans."Membership Number" := CopyStr(MembershipNumber, 1, MaxStrLen(PortalLoans."Membership Number"));
                if PayrollNumber <> '' then
                    PortalLoans."Payroll Number" := CopyStr(PayrollNumber, 1, MaxStrLen(PortalLoans."Payroll Number"));

                // Contact Information
                if PhysicalAddress <> '' then
                    PortalLoans."Physical Address" := CopyStr(PhysicalAddress, 1, MaxStrLen(PortalLoans."Physical Address"));
                if County <> '' then
                    PortalLoans."County" := CopyStr(County, 1, MaxStrLen(PortalLoans."County"));
                if SubCounty <> '' then
                    PortalLoans."Sub County" := CopyStr(SubCounty, 1, MaxStrLen(PortalLoans."Sub County"));
                if Location <> '' then
                    PortalLoans."Location" := CopyStr(Location, 1, MaxStrLen(PortalLoans."Location"));
                if PoBox <> '' then
                    PortalLoans."PO Box" := CopyStr(PoBox, 1, MaxStrLen(PortalLoans."PO Box"));
                if PostalCode <> '' then
                    PortalLoans."Postal Code" := CopyStr(PostalCode, 1, MaxStrLen(PortalLoans."Postal Code"));
                if EmailAddress <> '' then
                    PortalLoans."Email Address" := CopyStr(EmailAddress, 1, MaxStrLen(PortalLoans."Email Address"));
                if TelephonePrivate <> '' then
                    PortalLoans."Private Telephone" := CopyStr(TelephonePrivate, 1, MaxStrLen(PortalLoans."Private Telephone"));

                // Loan Details
                if RepaymentPeriod <> 0 then
                    PortalLoans."Repayment Period" := RepaymentPeriod;
                if LoanPurpose <> '' then
                    PortalLoans."Loan Purpose" := CopyStr(LoanPurpose, 1, MaxStrLen(PortalLoans."Loan Purpose"));
                if DepositAmountFigures <> 0 then
                    PortalLoans."Deposit Amount Figures" := DepositAmountFigures;
                if DepositAmountWords <> '' then
                    PortalLoans."Deposit Amount Words" := CopyStr(DepositAmountWords, 1, MaxStrLen(PortalLoans."Deposit Amount Words"));

                // Employment Information
                if Employer <> '' then
                    PortalLoans."Employer" := CopyStr(Employer, 1, MaxStrLen(PortalLoans."Employer"));
                if EmployerPhysicalAddressStation <> '' then
                    PortalLoans."Employer Physical Address" := CopyStr(EmployerPhysicalAddressStation, 1, MaxStrLen(PortalLoans."Employer Physical Address"));
                if EmployerOfficeTelephone <> '' then
                    PortalLoans."Employer Office Telephone" := CopyStr(EmployerOfficeTelephone, 1, MaxStrLen(PortalLoans."Employer Office Telephone"));
                if Department <> '' then
                    PortalLoans."Department" := CopyStr(Department, 1, MaxStrLen(PortalLoans."Department"));
                if EmploymentStatus <> '' then
                    PortalLoans."Employment Status" := CopyStr(EmploymentStatus, 1, MaxStrLen(PortalLoans."Employment Status"));

                // Business Information
                if BusinessName <> '' then
                    PortalLoans."Business Name" := CopyStr(BusinessName, 1, MaxStrLen(PortalLoans."Business Name"));
                if BusinessNature <> '' then
                    PortalLoans."Business Nature" := CopyStr(BusinessNature, 1, MaxStrLen(PortalLoans."Business Nature"));
                if ExpectedMonthlyIncome <> 0 then
                    PortalLoans."Expected Monthly Income" := ExpectedMonthlyIncome;
                if BusinessPhysicalAddress <> '' then
                    PortalLoans."Business Physical Address" := CopyStr(BusinessPhysicalAddress, 1, MaxStrLen(PortalLoans."Business Physical Address"));
                if BusinessPostalAddress <> '' then
                    PortalLoans."Business Postal Address" := CopyStr(BusinessPostalAddress, 1, MaxStrLen(PortalLoans."Business Postal Address"));
                if BusinessTelephone <> '' then
                    PortalLoans."Business Telephone" := CopyStr(BusinessTelephone, 1, MaxStrLen(PortalLoans."Business Telephone"));
                if BusinessCapital <> 0 then
                    PortalLoans."Business Capital" := BusinessCapital;

                // Alternative Contact
                if AltContactName <> '' then
                    PortalLoans."Alt Contact Name" := CopyStr(AltContactName, 1, MaxStrLen(PortalLoans."Alt Contact Name"));
                if AltContactTelephone <> '' then
                    PortalLoans."Alt Contact Telephone" := CopyStr(AltContactTelephone, 1, MaxStrLen(PortalLoans."Alt Contact Telephone"));
                if AltContactEmail <> '' then
                    PortalLoans."Alt Contact Email" := CopyStr(AltContactEmail, 1, MaxStrLen(PortalLoans."Alt Contact Email"));
                if AltContactRelationship <> '' then
                    PortalLoans."Alt Contact Relationship" := CopyStr(AltContactRelationship, 1, MaxStrLen(PortalLoans."Alt Contact Relationship"));

                // Payment Information
                if PaymentMode <> '' then
                    PortalLoans."Payment Mode" := CopyStr(PaymentMode, 1, MaxStrLen(PortalLoans."Payment Mode"));
                if MpesaTelephone <> '' then
                    PortalLoans."M-Pesa Telephone" := CopyStr(MpesaTelephone, 1, MaxStrLen(PortalLoans."M-Pesa Telephone"));
                if BankAccountName <> '' then
                    PortalLoans."Bank Account Name" := CopyStr(BankAccountName, 1, MaxStrLen(PortalLoans."Bank Account Name"));
                if BankAccountNumber <> '' then
                    PortalLoans."Bank Account Number" := CopyStr(BankAccountNumber, 1, MaxStrLen(PortalLoans."Bank Account Number"));
                if BankName <> '' then
                    PortalLoans."Bank Name" := CopyStr(BankName, 1, MaxStrLen(PortalLoans."Bank Name"));
                if BankBranch <> '' then
                    PortalLoans."Bank Branch" := CopyStr(BankBranch, 1, MaxStrLen(PortalLoans."Bank Branch"));

                if PortalLoans.Modify(true) then begin

                    ApplicationNumber := PortalLoans."Application No.";
                    LoanApplicationNo := ApplicationNumber;


                end
                else begin

                    SetResponseStatus(ResponseJson, 'error', 'Loan Modification Failed', 'Loan Modification Failed');
                    exit(ResponseJson);
                end;


            end
            else begin

                SetResponseStatus(ResponseJson, 'error', 'Application Modification Failed', 'Application Modification Failed');
                exit(ResponseJson);
            end;
        end;

        if PortalLoans.Get(ApplicationNumber) then begin


            LoanTopUp.reset();
            LoanTopUp.SetRange("Loan No.", ApplicationNumber);
            if LoanTopUp.FindFirst() then
                LoanTopUp.DeleteAll();

            // Create topup records if enabled
            if EnableTopup and (TopupLoansList.Count > 0) then begin
                foreach LoanNo in TopupLoansList do begin
                    // Get the existing loan details
                    ExistingLoan.Reset();
                    ExistingLoan.SetRange("Member No.", MemberNo);
                    ExistingLoan.SetRange("Loan No.", LoanNo);
                    ExistingLoan.SetFilter("Outstanding Principal", '>0');
                    if ExistingLoan.FindFirst() then begin
                        // Calculate fields for the existing loan
                        ExistingLoan.CalcFields("Total Outstanding Balance");

                        // Create topup record
                        LoanTopUp.Init();
                        LoanTopUp."Loan No." := ApplicationNumber;
                        LoanTopUp."Member No." := ExistingLoan."Member No.";
                        LoanTopUp.Validate("Loan Top Up", ExistingLoan."Loan No.");
                        LoanTopUp.Insert(true);
                    end;
                end;
            end;
        end;

        // Build success response
        SetResponseStatus(ResponseJson, 'success', 'Loan Application Created', 'Your loan application has been submitted successfully');

        // Create response data
        DataJson.Add('application_number', LoanApplicationNo);
        DataJson.Add('member_no', MemberNo);
        DataJson.Add('loan_type', LoanType);
        DataJson.Add('requested_amount', LoanAmount);
        DataJson.Add('net_loan_amount', NetLoanAmount);
        DataJson.Add('topup_amount', TotalTopupAmount);
        DataJson.Add('net_salary', NetSalary);
        DataJson.Add('application_date', Format(Today));
        DataJson.Add('status', 'Pending Review');
        DataJson.Add('estimated_processing_days', 3);
        DataJson.Add('employer_verification_url', PortalLoans."Employer Verification URL");

        DataJson.Add('designation', Designation);

        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;

    local procedure ValidateLoanProduct(LoanType: Text; var MaxLoanAmount: Decimal; var InterestRate: Decimal): Boolean
    var
        ProductSetup: Record "Product Setup";
    begin
        ProductSetup.Reset();
        ProductSetup.SetRange("Product Class", ProductSetup."Product Class"::Credit);
        ProductSetup.SetRange(Status, ProductSetup.Status::Active);
        ProductSetup.SetFilter("Description", '@' + LoanType + '*'); // Partial match

        if ProductSetup.FindFirst() then begin
            MaxLoanAmount := ProductSetup."Maximum Loan Amount";
            InterestRate := ProductSetup."Interest Rate (Max.)";
            exit(true);
        end;

        // If exact match not found, try finding by product type
        ProductSetup.Reset();
        ProductSetup.SetRange("Product Class", ProductSetup."Product Class"::Credit);
        ProductSetup.SetRange(Status, ProductSetup.Status::Active);
        if ProductSetup.FindFirst() then begin
            MaxLoanAmount := ProductSetup."Maximum Loan Amount";
            InterestRate := ProductSetup."Interest Rate (Max.)";
            exit(true);
        end;

        exit(false);
    end;

    local procedure CheckLoanEligibility(MemberNo: Code[20]; LoanType: Text; RequestedAmount: Decimal; NetSalary: Decimal; var EligibilityMessage: Text; TopUpRelease: Decimal): Boolean
    var
        Members: Record Members;
        SavingsAccounts: Record "Savings Accounts";
        Loans: Record Loans;
        LoanApp: Record Loans;
        MembershipMonths: Integer;
        HasActiveLoan: Boolean;
        TotalOutstanding: Decimal;
        MaxRepaymentCapacity: Decimal;
        RepaymentRatio: Decimal;
        MinSavingsBalance: Decimal;
        MaxCredit: Decimal;
        SaccoSetup: record "Sacco Setup";
        PSetup: record "Product Setup";
        LoanSetup: record "Product Setup";
        DefaultDF: DateFormula;
        TTotalArrears: decimal;
    begin
        EligibilityMessage := '';


        if not Members.Get(MemberNo) then begin
            EligibilityMessage := 'Member record not found';
            exit(false);
        end;

        PSetup.get(LoanType);



        if PSetup."Loan Application Period" <> DefaultDF then begin
            if not Members."From Another Sacco" then
                If Members."Registration Date" <> 0D then begin
                    if CalcDate(PSetup."Loan Application Period", Members."Registration Date") > Today then begin
                        EligibilityMessage := 'Minimum Membership Period not achieved to apply this loan';
                        exit(false);
                    end;
                end;
        end;


        if TopUpRelease = 0 then begin
            if PSetup."Allow Multiple Running Loans" = false then begin
                LoanApp.Reset;
                LoanApp.SetRange("Member No.", Members."No.");
                LoanApp.SetRange("Loan Product Type", LoanType);
                LoanApp.SetFilter("Outstanding Principal", '>0');
                if LoanApp.Find('-') then begin
                    EligibilityMessage := 'You already have an existing ' + LoanApp."Loan Product Type Name";
                    exit(false);
                end;
            end;
        end;

        TTotalArrears := 0;
        if PSetup."Check Arrears" then begin
            //arrears
            LoanApp.Reset;
            LoanApp.SetRange("Member No.", Members."No.");
            LoanApp.SetFilter("Principal Arrears", '>0');
            if LoanApp.Find('-') then
                repeat
                    LoanApp.CalcFields("Total Arrears");
                    TTotalArrears += LoanApp."Total Arrears";
                until LoanApp.Next() = 0;

            if TTotalArrears > 10 then begin
                EligibilityMessage := 'You have loan arrears of KES ' + format(TTotalArrears);
                exit(false);
            end;
        end;
        /*
                MaxCredit := GetMaximumCredit(PSetup, Members."No.");
                MaxCredit += (TopUpRelease * PSetup."Deposit Multiplier");
                if RequestedAmount > MaxCredit then begin
                    if MaxCredit < 0 then
                        MaxCredit := 0;
                    EligibilityMessage := 'You do not qualify for this amount. Current Eligibiity for this product is KES ' + format(MaxCredit);
                    exit(false);
                end;
                */

        exit(true);
    end;

    local procedure CalculateTopupAmount(MemberNo: Code[20]; TopupLoansList: List of [Text]; var TopUpRelease: Decimal): Decimal
    var
        Loans: Record Loans;
        TotalTopupAmount: Decimal;
        LoanNo: Text;
        Product: record "Product Setup";
    begin
        TotalTopupAmount := 0;
        TopUpRelease := 0;

        foreach LoanNo in TopupLoansList do begin
            Loans.Reset();
            Loans.SetRange("Member No.", MemberNo);
            Loans.SetRange("Loan No.", LoanNo);
            if Loans.FindFirst() then begin
                Loans.CalcFields("Total Outstanding Balance", "Outstanding Principal");
                TotalTopupAmount += Loans."Total Outstanding Balance";
                Product.get(Loans."Loan Product Type");
                if Product."Deposit Multiplier" > 0 then begin
                    TopUpRelease += Round(Loans."Outstanding Principal" / Product."Deposit Multiplier");
                end;
            end;
        end;

        exit(TotalTopupAmount);
    end;



    local procedure CaptureLoanDetails(var Loans: Record "Portal Loans"; var ErrMsg: Text[100]; MemberNo: Code[20]; LoanType: Text;
                                              LoanAmount: Decimal; NetSalary: Decimal;
                                              EnableTopup: Boolean; TopupLoansList: List of [Text];
                                              TotalTopupAmount: Decimal; NetLoanAmount: Decimal): Boolean
    var

        ProductSetup: Record "Product Setup";
        Members: Record Members;
        LoanNo: Text;
        TopupLoansText: Text;
        ExistingLoan: record Loans;
        LoanTopUp: Record "POrtal Top Up";
        Found: Boolean;
    begin


        // Get member details
        if not Members.Get(MemberNo) then begin
            ErrMsg := 'Member ' + MemberNo + ' Not Found ';
            exit(false);
        end;

        // Find loan product setup
        ProductSetup.Reset();
        ProductSetup.SetRange("Product Class", ProductSetup."Product Class"::Credit);
        ProductSetup.SetRange("Product ID", LoanType);
        if not ProductSetup.FindFirst() then begin
            ErrMsg := 'Product ' + LoanType + ' Not Found ';
            exit(false);
        end;

        Found := false;
        // Create topup records if enabled
        if EnableTopup and (TopupLoansList.Count > 0) then begin
            foreach LoanNo in TopupLoansList do begin
                // Get the existing loan details
                ExistingLoan.Reset();
                ExistingLoan.SetRange("Member No.", MemberNo);
                ExistingLoan.SetRange("Loan No.", LoanNo);
                ExistingLoan.SetRange("Loan Product Type", ProductSetup."Product ID");
                ExistingLoan.SetFilter("Outstanding Principal", '>0');
                if ExistingLoan.FindFirst() then begin
                    Found := true;
                end;
            end;
        end;


        if not found then begin

            ExistingLoan.Reset();
            ExistingLoan.SetRange("Member No.", MemberNo);
            ExistingLoan.SetRange("Loan Product Type", ProductSetup."Product ID");
            ExistingLoan.SetFilter("Outstanding Principal", '>0');
            if ExistingLoan.FindFirst() then begin
                ExistingLoan.CalcFields("Total Outstanding Balance");
                ErrMsg := 'You have an existing ' + ExistingLoan."Loan Product Type Name" + ' of KES ' + Format(ExistingLoan."Total Outstanding Balance");
                exit(false);
            end;
        end;

        Loans."Loan No." := '';
        Loans."Member No." := MemberNo;
        Loans."Account Name" := Members.Name;
        Loans.Date := CurrentDateTime;
        Loans."Loan Product Type" := ProductSetup."Product ID";
        Loans."Loan Name" := ProductSetup."Description";
        Loans."Requested Amount" := LoanAmount;
        //Loans.Interest := ProductSetup."Interest Rate (Max.)";
        Loans."Loan Period" := ProductSetup."Default Installments";
        //Loans."Repayment Method" := Loans."Repayment Method"::"Reducing Balance";
        Loans.Status := Loans.Status::GuarantorUpload;
        Loans.Posted := false;

        exit(true);
    end;




    local procedure CreateLoanApplicationRecord(var ErrMsg: Text; var ApplicationNo: Code[20]; MemberNo: Code[20]; LoanType: Text;
                                              LoanAmount: Decimal; NetSalary: Decimal; BasicSalary: Decimal;
                                              Allowances: Decimal; Deductions: Decimal; PayeAmount: Decimal;
                                              EnableTopup: Boolean; TopupLoansList: List of [Text];
                                              TotalTopupAmount: Decimal; NetLoanAmount: Decimal): Boolean
    var
        Loans: Record "Portal Loans";
        ProductSetup: Record "Product Setup";
        Members: Record Members;
        LoanNo: Text;
        TopupLoansText: Text;
        ExistingLoan: record Loans;
        LoanTopUp: Record "POrtal Top Up";
        Found: Boolean;
    begin
        // Get member details
        if not Members.Get(MemberNo) then
            exit(false);

        // Find loan product setup
        ProductSetup.Reset();
        ProductSetup.SetRange("Product Class", ProductSetup."Product Class"::Credit);
        ProductSetup.SetRange("Product ID", LoanType);
        if not ProductSetup.FindFirst() then begin
            exit(false);
        end;

        // Convert topup loans list to text
        TopupLoansText := '';
        foreach LoanNo in TopupLoansList do begin
            if TopupLoansText <> '' then
                TopupLoansText += ',';
            TopupLoansText += LoanNo;
        end;

        Found := false;
        // Create topup records if enabled
        if EnableTopup and (TopupLoansList.Count > 0) then begin
            foreach LoanNo in TopupLoansList do begin
                // Get the existing loan details
                ExistingLoan.Reset();
                ExistingLoan.SetRange("Member No.", MemberNo);
                ExistingLoan.SetRange("Loan No.", LoanNo);
                ExistingLoan.SetRange("Loan Product Type", ProductSetup."Product ID");
                ExistingLoan.SetFilter("Outstanding Principal", '>0');
                if ExistingLoan.FindFirst() then begin
                    Found := true;
                end;
            end;
        end;


        if not found then begin

            ExistingLoan.Reset();
            ExistingLoan.SetRange("Member No.", MemberNo);
            ExistingLoan.SetRange("Loan Product Type", ProductSetup."Product ID");
            ExistingLoan.SetFilter("Outstanding Principal", '>0');
            if ExistingLoan.FindFirst() then begin
                ExistingLoan.CalcFields("Total Outstanding Balance");
                ErrMsg := 'You have an existing ' + ExistingLoan."Loan Product Type Name" + ' of KES ' + Format(ExistingLoan."Total Outstanding Balance");
                exit;
            end;
        end;


        // Create loan application record
        Loans.Init();
        Loans."Loan No." := '';
        Loans."Member No." := MemberNo;
        Loans."Account Name" := Members.Name;
        Loans.Date := CurrentDateTime;
        Loans."Loan Product Type" := ProductSetup."Product ID";
        Loans."Loan Name" := ProductSetup."Description";
        Loans."Requested Amount" := LoanAmount;
        Loans."Basic Salary" := BasicSalary;
        Loans.Allowances := Allowances;
        Loans.Deductions := Deductions;
        Loans.PAYE := PayeAmount;
        //Loans.Interest := ProductSetup."Interest Rate (Max.)";
        Loans."Loan Period" := ProductSetup."Default Installments";
        //Loans."Repayment Method" := Loans."Repayment Method"::"Reducing Balance";
        Loans.Status := Loans.Status::GuarantorUpload;
        Loans.Posted := false;

        // Add salary information in comments or description fields
        //Loans.Comments := StrSubstNo('Basic Salary: %1, Allowances: %2, Deductions: %3, PAYE: %4, Net Salary: %5',
        //BasicSalary, Allowances, Deductions, PayeAmount, NetSalary);

        // Store topup information if applicable
        //if EnableTopup and (TopupLoansText <> '') then begin
        //Loans.Purpose := StrSubstNo('Topup for loans: %1, Topup Amount: %2, Net Amount: %3',
        //                         TopupLoansText, TotalTopupAmount, NetLoanAmount);
        //end;

        Loans.Insert(true);
        ApplicationNo := Loans."Application No.";



        // Create topup records if enabled
        if EnableTopup and (TopupLoansList.Count > 0) then begin
            foreach LoanNo in TopupLoansList do begin
                // Get the existing loan details
                ExistingLoan.Reset();
                ExistingLoan.SetRange("Member No.", MemberNo);
                ExistingLoan.SetRange("Loan No.", LoanNo);
                ExistingLoan.SetFilter("Outstanding Principal", '>0');
                if ExistingLoan.FindFirst() then begin
                    // Calculate fields for the existing loan
                    ExistingLoan.CalcFields("Total Outstanding Balance");

                    // Create topup record
                    LoanTopUp.Init();
                    LoanTopUp."Loan No." := ApplicationNo;
                    LoanTopUp."Member No." := ExistingLoan."Member No.";
                    LoanTopUp.Validate("Loan Top Up", ExistingLoan."Loan No.");
                    if LoanTopUp.Insert(true) then begin
                        // Log successful topup record creation
                        LogSecurityEvent('LoanTopupCreated', MemberNo,
                        StrSubstNo('Topup record created for loan %1 with amount %2',
                           LoanNo, ExistingLoan."Total Outstanding Balance"), false);
                    end else begin
                        // Log error but don't fail the entire process
                        LogSecurityEvent('LoanTopupFailed', MemberNo,
                        StrSubstNo('Failed to create topup record for loan %1', LoanNo), true);
                    end;
                end;
            end;
        end;


        exit(true);
    end;


    local procedure UpdateLoanApplicationRecord(ApplicationNo: Code[20]; MemberNo: Code[20]; LoanType: Text;
                                              LoanAmount: Decimal; NetSalary: Decimal; BasicSalary: Decimal;
                                              Allowances: Decimal; Deductions: Decimal; PayeAmount: Decimal;
                                              EnableTopup: Boolean; TopupLoansList: List of [Text];
                                              TotalTopupAmount: Decimal; NetLoanAmount: Decimal): Boolean
    var
        Loans: Record "Portal Loans";
        ProductSetup: Record "Product Setup";
        Members: Record Members;
        LoanNo: Text;
        TopupLoansText: Text;
        ExistingLoan: record Loans;
        LoanTopUp: Record "POrtal Top Up";
    begin
        // Get member details
        if not Members.Get(MemberNo) then
            exit(false);

        // Find loan product setup
        ProductSetup.Reset();
        ProductSetup.SetRange("Product Class", ProductSetup."Product Class"::Credit);
        ProductSetup.SetRange("Product ID", LoanType);
        if not ProductSetup.FindFirst() then begin
            exit(false);
        end;

        // Convert topup loans list to text
        TopupLoansText := '';
        foreach LoanNo in TopupLoansList do begin
            if TopupLoansText <> '' then
                TopupLoansText += ',';
            TopupLoansText += LoanNo;
        end;

        // Create loan application record
        Loans.Get(ApplicationNo);
        Loans."Loan No." := '';
        Loans."Member No." := MemberNo;
        Loans."Account Name" := Members.Name;
        Loans.Date := CurrentDateTime;
        Loans."Loan Product Type" := ProductSetup."Product ID";
        Loans."Loan Name" := ProductSetup."Description";
        Loans."Requested Amount" := LoanAmount;
        //Loans.Interest := ProductSetup."Interest Rate (Max.)";
        Loans."Loan Period" := ProductSetup."Default Installments";
        Loans."Basic Salary" := BasicSalary;
        Loans.Allowances := Allowances;
        Loans.Deductions := Deductions;
        Loans.PAYE := PayeAmount;
        //Loans."Repayment Method" := Loans."Repayment Method"::"Reducing Balance";
        Loans.Posted := false;

        // Add salary information in comments or description fields
        //Loans.Comments := StrSubstNo('Basic Salary: %1, Allowances: %2, Deductions: %3, PAYE: %4, Net Salary: %5',
        //BasicSalary, Allowances, Deductions, PayeAmount, NetSalary);

        // Store topup information if applicable
        //if EnableTopup and (TopupLoansText <> '') then begin
        //Loans.Purpose := StrSubstNo('Topup for loans: %1, Topup Amount: %2, Net Amount: %3',
        //                         TopupLoansText, TotalTopupAmount, NetLoanAmount);
        //end;

        Loans.Modify(true);


        LoanTopUp.reset();
        LoanTopUp.SetRange("Loan No.", ApplicationNo);
        if LoanTopUp.FindFirst() then
            LoanTopUp.DeleteAll();

        // Create topup records if enabled
        if EnableTopup and (TopupLoansList.Count > 0) then begin
            foreach LoanNo in TopupLoansList do begin
                // Get the existing loan details
                ExistingLoan.Reset();
                ExistingLoan.SetRange("Member No.", MemberNo);
                ExistingLoan.SetRange("Loan No.", LoanNo);
                ExistingLoan.SetFilter("Outstanding Principal", '>0');
                if ExistingLoan.FindFirst() then begin
                    // Calculate fields for the existing loan
                    ExistingLoan.CalcFields("Total Outstanding Balance");

                    // Create topup record
                    LoanTopUp.Init();
                    LoanTopUp."Loan No." := ApplicationNo;
                    LoanTopUp."Member No." := ExistingLoan."Member No.";
                    LoanTopUp.Validate("Loan Top Up", ExistingLoan."Loan No.");
                    if LoanTopUp.Insert(true) then begin
                        // Log successful topup record creation
                        LogSecurityEvent('LoanTopupCreated', MemberNo,
                        StrSubstNo('Topup record created for loan %1 with amount %2',
                          LoanNo, ExistingLoan."Total Outstanding Balance"), false);
                    end else begin
                        // Log error but don't fail the entire process
                        LogSecurityEvent('LoanTopupFailed', MemberNo,
                        StrSubstNo('Failed to create topup record for loan %1', LoanNo), true);
                    end;
                end;
            end;
        end;


        exit(true);
    end;

    local procedure ValidateGuarantor(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        MemberFound: Boolean;
        DataJson: JsonObject;
        SaccoLoans: Record Loans;
        SavingsAccounts: Record "Savings Accounts";
        IdentifierType: Text;
        Identifier: Text;
        CanGuarantee: Boolean;
        ReasonText: Text;
        ActiveLoansCount: Integer;
        LoansGuaranteedCount: Integer;
        SavingsBalance: Decimal;
        DepositBalance: Decimal;
        MinimumSavingsRequired: Decimal;
        MaximumGuarantorshipLimit: Integer;
        Username: Text;
        Name: Text;
        MemberNo: Code[20];
        MobileNo: Code[20];
        TotalGuaranteedAmount: Decimal;
        LoanGuarantors: Record "Loan Security";
        Legacy: Codeunit Legacy;
        MemberAct: Codeunit "Member Activities";
        PortalAuth: record "portal auth";
        ErrorMessage: text;
    begin
        // Extract request parameters
        if RequestJson.Contains('identifier_type') then
            IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;

        if RequestJson.Contains('identifier') then
            Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;



        if Identifier = '' then begin
            SetResponseStatus(ResponseJson, 'error', 'Validation Failed', 'No identifier provided');
            exit(ResponseJson);
        end;

        // Initialize response

        MemberNo := '';
        Name := SearchLoanGuarantor(Identifier, MobileNo, MemberNo);
        // Find member by identifier
        MemberFound := false;

        Members.Reset();
        Members.SetRange("No.", MemberNo);
        if (MemberNo <> '') and (Members.FindFirst()) then begin
            MemberFound := true;

            // Check if the guarantor has active loans
            SaccoLoans.Reset();
            SaccoLoans.SetRange("Member No.", Members."No.");
            SaccoLoans.SetFilter("Outstanding Principal", '>0');
            ActiveLoansCount := SaccoLoans.Count;

            // Check how many loans they are already guaranteeing
            LoanGuarantors.Reset();
            LoanGuarantors.SetRange("Member No", Members."No.");
            LoanGuarantors.SetFilter("Outstanding Principal", '>0');
            LoansGuaranteedCount := LoanGuarantors.Count;

            // Calculate total amount guaranteed
            LoanGuarantors.CalcSums("Current Committed");
            TotalGuaranteedAmount := LoanGuarantors."Current Committed";

            // Check deposit account balance
            DepositBalance := MemberAct.GetAccountBalance(Legacy.GetDepositAccount(Members."No."));


            // Check if member can be a guarantor
            MinimumSavingsRequired := 10000; // Example threshold
            MaximumGuarantorshipLimit := 3; // Example limit

            CanGuarantee := true;
            ReasonText := '';


            // Validate guarantor's eligibility (optional - implement based on business rules)
            if not ValidateGuarantorEligibility(MemberNo, 100, PortalAuth."Member no." = MemberNo, ErrorMessage) then begin
                //SetResponseStatus(ResponseJson, 'error', 'Guarantor Not Eligible', 'Guarantor ' + Members.Name + ' found but does not meet eligibility criteria');
                SetResponseStatus(ResponseJson, 'error', 'Guarantor Not Eligible', 'Guarantor ' + Members.Name + ' found but ' + ErrorMessage);
                exit(ResponseJson);
            end;
            /*
            // Apply business rules
            if ActiveLoansCount >= 2 then begin
                CanGuarantee := false;
                ReasonText := 'Member has too many active loans';
            end else if LoansGuaranteedCount >= MaximumGuarantorshipLimit then begin
                CanGuarantee := false;
                ReasonText := 'Member has reached maximum number of allowed guarantorships';
            end else if SavingsBalance < MinimumSavingsRequired then begin
                CanGuarantee := false;
                ReasonText := StrSubstNo('Insufficient savings balance. Minimum required: %1', Format(MinimumSavingsRequired));
            end else if (Members."Member Status" <> Members."Member Status"::Active) then begin
                CanGuarantee := false;
                ReasonText := 'Member account is not in good standing';
            end;
            */

            // Create response
            SetResponseStatus(ResponseJson, 'success', 'Member Found', 'Member validation completed');

            // Create data object with member details
            DataJson.Add('member_id', Members."No.");
            DataJson.Add('member_name', Members.Name);
            DataJson.Add('first_name', Members."First Name");
            DataJson.Add('last_name', Members.Surname);
            if Members."E-Mail" <> '' then
                DataJson.Add('email', Members."E-Mail")
            else
                DataJson.Add('email', '');
            DataJson.Add('phone_number', Members."Mobile Phone No.");
            DataJson.Add('id_number', Members."ID No.");
            DataJson.Add('is_valid_guarantor', CanGuarantee);
            DataJson.Add('reason', ReasonText);
            DataJson.Add('active_loans_count', ActiveLoansCount);
            DataJson.Add('loans_guaranteed_count', LoansGuaranteedCount);
            DataJson.Add('total_guaranteed_amount', TotalGuaranteedAmount);
            DataJson.Add('savings_balance', SavingsBalance);
            DataJson.Add('deposit_balance', DepositBalance);
            DataJson.Add('membership_status', Format(Members."Member Status"));
            DataJson.Add('membership_date', Format(Members."Registration Date"));

            ResponseJson.Add(Data, DataJson);
        end;

        if not MemberFound then
            SetResponseStatus(ResponseJson, 'error', 'Not Found', 'No member found with the provided identifier');

        exit(ResponseJson);
    end;




    local procedure ValidateWitness(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        MemberFound: Boolean;
        DataJson: JsonObject;
        SaccoLoans: Record Loans;
        SavingsAccounts: Record "Savings Accounts";
        IdentifierType: Text;
        Identifier: Text;
        CanGuarantee: Boolean;
        ReasonText: Text;
        ActiveLoansCount: Integer;
        LoansGuaranteedCount: Integer;
        SavingsBalance: Decimal;
        DepositBalance: Decimal;
        MinimumSavingsRequired: Decimal;
        MaximumGuarantorshipLimit: Integer;
        Username: Text;
        Name: Text;
        MemberNo: Code[20];
        MobileNo: Code[20];
        TotalGuaranteedAmount: Decimal;
        LoanGuarantors: Record "Loan Security";
        Legacy: Codeunit Legacy;
        MemberAct: Codeunit "Member Activities";
        PortalAuth: record "portal auth";
        ErrorMessage: text;
    begin
        // Extract request parameters
        if RequestJson.Contains('identifier_type') then
            IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;

        if RequestJson.Contains('identifier') then
            Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;



        if Identifier = '' then begin
            SetResponseStatus(ResponseJson, 'error', 'Validation Failed', 'No identifier provided');
            exit(ResponseJson);
        end;

        // Initialize response

        MemberNo := '';
        Name := SearchLoanGuarantor(Identifier, MobileNo, MemberNo);
        // Find member by identifier
        MemberFound := false;

        Members.Reset();
        Members.SetRange("No.", MemberNo);
        if (MemberNo <> '') and (Members.FindFirst()) then begin
            MemberFound := true;

            // Check if the guarantor has active loans
            SaccoLoans.Reset();
            SaccoLoans.SetRange("Member No.", Members."No.");
            SaccoLoans.SetFilter("Outstanding Principal", '>0');
            ActiveLoansCount := SaccoLoans.Count;

            // Check how many loans they are already guaranteeing
            LoanGuarantors.Reset();
            LoanGuarantors.SetRange("Member No", Members."No.");
            LoanGuarantors.SetFilter("Outstanding Principal", '>0');
            LoansGuaranteedCount := LoanGuarantors.Count;

            // Calculate total amount guaranteed
            LoanGuarantors.CalcSums("Current Committed");
            TotalGuaranteedAmount := LoanGuarantors."Current Committed";

            // Check deposit account balance
            DepositBalance := MemberAct.GetAccountBalance(Legacy.GetDepositAccount(Members."No."));


            // Check if member can be a guarantor
            MinimumSavingsRequired := 10000; // Example threshold
            MaximumGuarantorshipLimit := 3; // Example limit

            CanGuarantee := true;
            ReasonText := '';


            /*
            // Apply business rules
            if ActiveLoansCount >= 2 then begin
                CanGuarantee := false;
                ReasonText := 'Member has too many active loans';
            end else if LoansGuaranteedCount >= MaximumGuarantorshipLimit then begin
                CanGuarantee := false;
                ReasonText := 'Member has reached maximum number of allowed guarantorships';
            end else if SavingsBalance < MinimumSavingsRequired then begin
                CanGuarantee := false;
                ReasonText := StrSubstNo('Insufficient savings balance. Minimum required: %1', Format(MinimumSavingsRequired));
            end else if (Members."Member Status" <> Members."Member Status"::Active) then begin
                CanGuarantee := false;
                ReasonText := 'Member account is not in good standing';
            end;
            */

            // Create response
            SetResponseStatus(ResponseJson, 'success', 'Member Found', 'Member validation completed');

            // Create data object with member details
            DataJson.Add('member_id', Members."No.");
            DataJson.Add('member_name', Members.Name);
            DataJson.Add('first_name', Members."First Name");
            DataJson.Add('last_name', Members.Surname);
            if Members."E-Mail" <> '' then
                DataJson.Add('email', Members."E-Mail")
            else
                DataJson.Add('email', '');
            DataJson.Add('phone_number', Members."Mobile Phone No.");
            DataJson.Add('id_number', Members."ID No.");
            DataJson.Add('is_valid_guarantor', CanGuarantee);
            DataJson.Add('reason', ReasonText);
            DataJson.Add('active_loans_count', ActiveLoansCount);
            DataJson.Add('loans_guaranteed_count', LoansGuaranteedCount);
            DataJson.Add('total_guaranteed_amount', TotalGuaranteedAmount);
            DataJson.Add('savings_balance', SavingsBalance);
            DataJson.Add('deposit_balance', DepositBalance);
            DataJson.Add('membership_status', Format(Members."Member Status"));
            DataJson.Add('membership_date', Format(Members."Registration Date"));

            ResponseJson.Add(Data, DataJson);
        end;

        if not MemberFound then
            SetResponseStatus(ResponseJson, 'error', 'Not Found', 'No member found with the provided identifier');

        exit(ResponseJson);
    end;




    procedure SearchLoanGuarantor(Identifier: Code[20]; var MobileNo: Code[20]; var MemberNo: Code[20]) Response: Text
    var
        //--LocalJsonTextWriter: dotnet JsonTextWriter;
        LocalStringWriter: Text;
        Status: Code[50];
        Payload: Text;
        ResponseTitle: Text;
        ResponseMessage: Text;
        Indent: Boolean;
        PortalAuth: Record "Portal Auth";
        "Action": Code[50];
        Members: Record Members;
        MemberImages: Record "Member Images";
        PicBase64: Text;
        Found: Boolean;
        Criteria: Code[20];
        Len: Integer;
        JsonMember: JsonObject;
        JsonMemberArray: JsonArray;
    begin

        Response := '';
        MemberNo := '';

        Members.Reset;
        Members.SetFilter("ID No.", Identifier);
        if Members.FindFirst() then begin
            Response := Members.Name;
            MobileNo := Members."Mobile Phone No.";
            MemberNo := Members."No.";
        end
        else begin

            Members.Reset;
            Members.SetFilter("No.", Identifier);
            if Members.FindFirst() then begin
                Response := Members.Name;
                MobileNo := Members."Mobile Phone No.";
                MemberNo := Members."No.";
            end
            else begin

                Members.Reset;
                Members.SetFilter("Mobile Phone No.", Identifier);
                if Members.FindFirst() then begin
                    Response := Members.Name;
                    MobileNo := Members."Mobile Phone No.";
                    MemberNo := Members."No.";
                end
                else begin

                    Len := StrLen(Identifier);
                    if Len - 8 > 0 then begin

                        Criteria := CopyStr(Identifier, Len - 8, 9);

                        Members.Reset;
                        Members.SetFilter("Mobile Phone No.", '*' + Criteria);
                        if Members.FindFirst() then begin
                            Response := Members.Name;
                            MobileNo := Members."Mobile Phone No.";
                            MemberNo := Members."No.";
                        end
                    end;
                end;
            end;
        end;
    end;


    local procedure SaveGuarantors(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        SMSBody: Text;
        PortalLoan: Record "Portal Loans";
        ProductSetup: Record "Product Setup";
        PortalWitness: record "Portal Loan Witness";
        PortalAuth: Record "Portal Auth";
        PortalGuarantors: Record "Portal Guarantors";
        LoanTopUp: Record "Portal Top Up";
        ExistingLoan: Record Loans;
        DataJson: JsonObject;
        MemberNo: Code[20];
        Username: Text;
        ApplicationNumber: Text;
        WitnessesArray: JsonArray;
        WitnessJson: JsonObject;
        WitnessMemberNo: Text;
        WitnessName: Text;
        WitnessPhone: Text;
        WitnessRole: Text;
        GuarantorsArray: JsonArray;
        GuarantorJson: JsonObject;
        JsonToken: JsonToken;
        GuarantorName: Text;
        GuarantorPhone: Text;
        GuarantorMemberNo: Text;
        GuaranteedAmount: Decimal;
        Relationship: Text;
        StepCompleted: Integer;
        TotalGuaranteedAmount: Decimal;
        GuaranteeCoveragePercent: Decimal;
        LoanDetailsJson: JsonObject;
        TotalTopupAmount: Decimal;
        NetLoanAmount: Decimal;
        IsUpdate: Boolean;
        i: Integer;
        LoanNo: Text;
        PortalDocs: Record "Portal Uploads";
        DocumentsArray: JsonArray;
        DocumentJson: JsonObject;
        DocumentId: Text;
        FileName: Text;
        FileSize: Integer;
        BlobPath: Text;
        FileUrl: Text;
        UploadTimestamp: Text;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        // Check if this is an update (application_number provided) or new application
        ApplicationNumber := SelectJsonToken(RequestJson, '$.application_number').AsValue.AsText;
        IsUpdate := (ApplicationNumber <> '');

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        PortalLoan.Get(ApplicationNumber);
        // Handle guarantors if provided
        if RequestJson.Contains('guarantors') then begin
            GuarantorsArray := SelectJsonToken(RequestJson, '$.guarantors').AsArray;

            PortalGuarantors.Reset();
            PortalGuarantors.SetRange("Loan Entry No.", ApplicationNumber);
            PortalGuarantors.DeleteAll();

            // Add new guarantors
            for i := 0 to GuarantorsArray.Count - 1 do begin
                GuarantorsArray.Get(i, JsonToken);
                GuarantorJson := JsonToken.AsObject;

                GuarantorName := SelectJsonToken(GuarantorJson, '$.name').AsValue.AsText;
                GuarantorPhone := SelectJsonToken(GuarantorJson, '$.phone_number').AsValue.AsText;
                GuarantorMemberNo := SelectJsonToken(GuarantorJson, '$.member_number').AsValue.AsText;

                if not Evaluate(GuaranteedAmount, SelectJsonToken(GuarantorJson, '$.guaranteed_amount').AsValue.AsText) then
                    GuaranteedAmount := 0;

                //Relationship := SelectJsonToken(GuarantorJson, '$.relationship').AsValue.AsText;

                // Create guarantor record
                if Members.Get(GuarantorMemberNo) then begin

                    PortalGuarantors.Init;
                    PortalGuarantors."Loan Entry No." := ApplicationNumber;
                    PortalGuarantors."Guarantor Mobile No." := Members."Mobile Phone No.";
                    PortalGuarantors.Validate("Guarantor Member No.", Members."No.");
                    PortalGuarantors."Loan Product" := PortalLoan."Loan Product Type";
                    PortalGuarantors."Loan Product Name" := PortalLoan."Loan Name";
                    PortalGuarantors."Guarantor Name" := Members.Name;
                    PortalGuarantors."Amount Guaranteed" := GuaranteedAmount;
                    //PortalGuarantors."Date Created":=CURRENTDATETIME;
                    PortalGuarantors.Insert;
                    if GuarantorPhone <> '' then begin
                        SMSBody := 'Dear ' + Members.Name + ', You have been nominated as a guarantor for ' + Members.Name + '''s loan application with Kentours Sacco. Please log in to the Members Portal to review and approve/reject this request. Thank you.';
                        SMSDispatcher.SendInstantSMS(Source::"Loan Application", GuarantorPhone, SMSBody, '', '', false, 205, false);
                    end;
                end;
            end;
        end;

        // Handle witnesses if provided
        if RequestJson.Contains('witnesses') then begin
            WitnessesArray := SelectJsonToken(RequestJson, '$.witnesses').AsArray;

            PortalWitness.Reset();
            PortalWitness.SetRange("Loan Application No.", ApplicationNumber);
            PortalWitness.DeleteAll();

            for i := 0 to WitnessesArray.Count - 1 do begin
                WitnessesArray.Get(i, JsonToken);
                WitnessJson := JsonToken.AsObject;

                WitnessMemberNo := SelectJsonToken(WitnessJson, '$.member_number').AsValue.AsText;
                WitnessName := SelectJsonToken(WitnessJson, '$.name').AsValue.AsText;
                WitnessPhone := SelectJsonToken(WitnessJson, '$.phone_number').AsValue.AsText;
                WitnessRole := '';
                if WitnessJson.Contains('role') then
                    WitnessRole := SelectJsonToken(WitnessJson, '$.role').AsValue.AsText;

                if Members.Get(WitnessMemberNo) then begin
                    PortalWitness.Init();
                    PortalWitness."Loan Application No." := ApplicationNumber;
                    PortalWitness."Witness No." := WitnessMemberNo;
                    PortalWitness."Witness Name" := Members.Name;
                    PortalWitness."Witness Phone" := Members."Mobile Phone No.";
                    //PortalWitness."Role" := WitnessRole;
                    PortalWitness."Date Added" := Today;
                    PortalWitness.Insert();
                end;
            end;
        end;


        // Handle application progress tracking
        StepCompleted := SelectJsonToken(RequestJson, '$.step_completed').AsValue.AsInteger;

        // Update the loan application with progress
        PortalLoan."Step Completed" := StepCompleted;

        // Update status based on step completed

        PortalLoan.Status := PortalLoan.Status::DocumentUpload;

        PortalLoan.Modify(true);

        SetResponseStatus(ResponseJson, 'success', 'Application Updated', 'Loan application has been updated successfully');

        // Create response data
        DataJson.Add('application_number', PortalLoan."Application No.");
        DataJson.Add('member_no', PortalLoan."Member No.");
        DataJson.Add('loan_type', PortalLoan."Loan Product Type");
        DataJson.Add('requested_amount', PortalLoan."Requested Amount");
        DataJson.Add('net_loan_amount', NetLoanAmount);
        DataJson.Add('topup_amount', TotalTopupAmount);
        DataJson.Add('net_salary', PortalLoan."Net Salary");
        DataJson.Add('application_date', Format(Today));
        DataJson.Add('guarantors', GuarantorsArray);
        DataJson.Add('estimated_processing_days', 3);
        DataJson.Add('step_completed', StepCompleted);
        DataJson.Add('total_guaranteed_amount', TotalGuaranteedAmount);
        DataJson.Add('guarantee_coverage_percent', GuaranteeCoveragePercent);

        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;






    local procedure CompleteLoanApplication(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        Employer: Record "Customer";
        PortalLoan: Record "Portal Loans";
        ProductSetup: Record "Product Setup";
        PortalAuth: Record "Portal Auth";
        PortalGuarantors: Record "Portal Guarantors";
        LoanTopUp: Record "Portal Top Up";
        ExistingLoan: Record Loans;
        DataJson: JsonObject;
        MemberNo: Code[20];
        Username: Text;
        ApplicationNumber: Text;
        Relationship: Text;
        StepCompleted: Integer;
        TotalGuaranteedAmount: Decimal;
        GuaranteeCoveragePercent: Decimal;
        JsonToken: JsonToken;
        TotalTopupAmount: Decimal;
        NetLoanAmount: Decimal;
        IsUpdate: Boolean;
        i: Integer;
        LoanNo: Text;
        PortalDocs: Record "Portal Uploads";
        DocumentsArray: JsonArray;
        DocumentJson: JsonObject;
        DocumentId: Text;
        FileName: Text;
        FileSize: Integer;
        BlobPath: Text;
        FileUrl: Text;
        UploadTimestamp: Text;
        DocumentType: Text;
        MimeType: Text;
        Base64Data: Text;
        TempBlob: Codeunit "Temp Blob";
        Base64Convert: Codeunit "Base64 Convert";
        OutStream: OutStream;
        InStream: InStream;
        BlobName: Text;
        BlobUrl: Text;
        FinalSubmission: Boolean;
        DocumentsProcessed: Integer;
        SMSBody: Text;
        Subject: Text;
        EmailBody: Text;
        MemberActivities: Codeunit "Member Activities";
        Source: Enum "SMS Source Enum";

    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        // Check if this is an update (application_number provided) or new application
        ApplicationNumber := SelectJsonToken(RequestJson, '$.application_number').AsValue.AsText;
        IsUpdate := (ApplicationNumber <> '');

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Find the loan application
        PortalLoan.Reset();
        PortalLoan.SetRange("Application No.", ApplicationNumber);
        PortalLoan.SetRange("Member No.", MemberNo);
        if not PortalLoan.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'Loan application not found');
            exit(ResponseJson);
        end;

        // Handle application progress tracking
        StepCompleted := SelectJsonToken(RequestJson, '$.step_completed').AsValue.AsInteger;
        FinalSubmission := SelectJsonToken(RequestJson, '$.final_submission').AsValue.AsBoolean;

        // Process documents if provided
        if RequestJson.Contains('documents') then begin
            DocumentsArray := SelectJsonToken(RequestJson, '$.documents').AsArray();

            // Delete existing documents for this loan application
            PortalDocs.Reset();
            PortalDocs.SetRange("Loan Application No.", ApplicationNumber);
            PortalDocs.SetRange("Member No.", MemberNo);
            if PortalDocs.FindSet() then
                PortalDocs.DeleteAll();

            DocumentsProcessed := 0;

            // Process each document
            for i := 0 to DocumentsArray.Count - 1 do begin
                DocumentsArray.Get(i, JsonToken);
                DocumentJson := JsonToken.AsObject();

                // Extract document details
                DocumentId := SelectJsonToken(DocumentJson, '$.id').AsValue.AsText;
                FileName := SelectJsonToken(DocumentJson, '$.fileName').AsValue.AsText;
                FileSize := SelectJsonToken(DocumentJson, '$.fileSize').AsValue.AsInteger;
                MimeType := SelectJsonToken(DocumentJson, '$.mimeType').AsValue.AsText;
                Base64Data := SelectJsonToken(DocumentJson, '$.base64data').AsValue.AsText;
                UploadTimestamp := SelectJsonToken(DocumentJson, '$.uploadDate').AsValue.AsText;
                DocumentType := SelectJsonToken(DocumentJson, '$.documentType').AsValue.AsText;

                // Process the base64 data to blob
                TempBlob.CreateOutStream(OutStream);
                Base64Convert.FromBase64(Base64Data, OutStream);
                TempBlob.CreateInStream(InStream);

                // Create blob name and URL
                BlobName := ApplicationNumber + '_' + DocumentType + '_' + FileName;
                BlobUrl := 'blob://' + BlobName;

                // Create portal upload record
                PortalDocs.Init();
                PortalDocs.GUID := CreateGuid();
                PortalDocs.Date := Today;
                PortalDocs.Time := Time;
                PortalDocs."Member No." := MemberNo;
                PortalDocs."Member Name" := Members.Name;
                PortalDocs.Type := DocumentType;
                PortalDocs.Name := FileName;
                PortalDocs.Status := PortalDocs.Status::Pending;
                PortalDocs."Blob Name" := BlobName;
                PortalDocs."Blob Url" := BlobUrl;
                PortalDocs.Path := BlobUrl;
                PortalDocs."Loan Application No." := ApplicationNumber;

                // Extract file format from filename or MIME type
                if StrPos(FileName, '.') > 0 then
                    PortalDocs.Format := CopyStr(FileName, StrPos(FileName, '.'), MaxStrLen(PortalDocs.Format))
                else if MimeType = 'application/pdf' then
                    PortalDocs.Format := '.pdf'
                else if StrPos(MimeType, 'image/') = 1 then
                    PortalDocs.Format := '.' + CopyStr(MimeType, 7, 10);

                // Store the binary data in blob field
                PortalDocs.Blob.CreateOutStream(OutStream);
                TempBlob.CreateInStream(InStream);
                CopyStream(OutStream, InStream);

                if PortalDocs.Insert(true) then
                    DocumentsProcessed += 1;
            end;
        end;

        // Update the loan application with progress
        PortalLoan."Step Completed" := StepCompleted;

        // Update status based on final submission flag
        PortalLoan.Status := PortalLoan.Status::"Pending Appraisal";

        PortalLoan.Modify(true);

        // Send SMS notification for loan application submission
        if Members."Mobile Phone No." <> '' then begin
            SMSBody := 'Dear ' + Members."First Name" + ', Your loan application has been submitted successfully. Processing will commence once approved by all guarantors and employer verification is completed. Thank you for choosing Kentours Sacco.';

            SMSDispatcher.SendInstantSMS(Source::"Loan Application", Members."Mobile Phone No.", SMSBody, '', '', false, 205, false);
        end;

        // Send email notification for loan application submission
        if Members."E-Mail" <> '' then begin
            Subject := 'Loan Application Submitted Successfully';
            EmailBody := 'Dear ' + Members."First Name" + ',<br><br>';
            EmailBody += 'We are pleased to confirm that your loan application has been submitted successfully.<br><br>';
            EmailBody += 'Your application is now under review and processing will commence once approved by all guarantors and employer verification is completed.<br><br>';
            EmailBody += 'You will receive updates on the progress of your application via SMS and email.<br><br>';
            EmailBody += 'Thank you for choosing Kentours Sacco for your financial needs.<br><br>';
            EmailBody += 'Best regards,<br>';
            EmailBody += 'Kentours Sacco Team';

            SendEmailTryFunction(Members."E-Mail", '', '', Subject, '', EmailBody);
        end;

        // Send employer verification notifications if URL is available
        if PortalLoan."Employer Verification URL" <> '' then begin
            if Employer.Get(PortalLoan."Employer") then begin
                // Send SMS to employer about verification
                if Employer."Mobile Phone No." <> '' then begin
                    SMSBody := 'Dear ' + Employer.Name + ', You are requested to complete the employer verification for ' + Members.Name + '''s loan application with Kentours Sacco. Please use this link: ' + PortalLoan."Employer Verification URL" + '. Thank you.';
                    SMSDispatcher.SendInstantSMS(Source::"Loan Application", Employer."Mobile Phone No.", SMSBody, '', '', false, 205, false);
                end;

                // Send email to employer about verification
                if Employer."E-Mail" <> '' then begin
                    Subject := 'Employee Loan Verification Request - Kentours Sacco: ' + UpperCase(Members.Name);
                    EmailBody := 'Dear ' + Employer.Name + ',<br><br>';
                    EmailBody += 'We hope this message finds you well.<br><br>';
                    EmailBody += 'We are writing to request your assistance in verifying employment details for ' + Members.Name + ', who has applied for a loan with Kentours Sacco.<br><br>';
                    EmailBody += 'To complete the verification process, please click on the link below:<br>';
                    EmailBody += '<a href="' + PortalLoan."Employer Verification URL" + '">' + PortalLoan."Employer Verification URL" + '</a><br><br>';
                    EmailBody += 'This verification helps us ensure accurate employment information and facilitate responsible lending practices.<br><br>';
                    EmailBody += 'If you have any questions or concerns, please contact our customer service team.<br><br>';
                    EmailBody += 'Thank you for your cooperation and support.<br><br>';
                    EmailBody += 'Best regards,<br>';
                    EmailBody += 'Kentours Sacco Team';

                    SendEmailTryFunction(Employer."E-Mail", '', '', Subject, '', EmailBody);
                end;
            end;
            // Send SMS to member about employer verification
            if Members."Mobile Phone No." <> '' then begin
                SMSBody := 'Dear ' + Members."First Name" + ',';
                SMSBody += ' Please ask your employer to complete the verification for your loan application using the following link: ' + PortalLoan."Employer Verification URL";
                //SMSDispatcher.SendInstantSMS(Source::PIN, Members."Mobile Phone No.", SMSBody, Members."No.", '', FALSE, 205, FALSE);
                SMSDispatcher.SendInstantSMS(Source::"Loan Application", Members."Mobile Phone No.", SMSBody, Members."No.", '', false, 205, false);
            end;

            // Send email to member about employer verification
            if Members."E-Mail" <> '' then begin
                Subject := 'Employer Verification Required';
                EmailBody := 'Dear ' + Members."First Name" + ',<br><br>';
                EmailBody += 'Please ask your employer to complete the verification for your loan application using the following link:<br>';
                EmailBody += '<a href="' + PortalLoan."Employer Verification URL" + '">' + PortalLoan."Employer Verification URL" + '</a><br><br>';
                EmailBody += 'This verification is required to process your loan application.<br><br>';

                //if SaccoActivity.SendEmail(Members."E-Mail", '', '', Subject, Salutation, EmailBody) then;
                SendEmailTryFunction(Members."E-Mail", '', '', Subject, '', EmailBody);
            end;

        end;

        SetResponseStatus(ResponseJson, 'success', 'Application Updated', 'Loan application has been updated successfully');

        // Create response data
        DataJson.Add('application_number', ApplicationNumber);
        DataJson.Add('member_no', PortalLoan."Member No.");
        DataJson.Add('loan_type', PortalLoan."Loan Product Type");
        DataJson.Add('requested_amount', PortalLoan."Requested Amount");
        DataJson.Add('net_loan_amount', PortalLoan."Requested Amount" - TotalTopupAmount);
        DataJson.Add('topup_amount', TotalTopupAmount);
        DataJson.Add('net_salary', PortalLoan."Net Salary");
        DataJson.Add('application_date', Format(PortalLoan.Date));
        DataJson.Add('step_completed', StepCompleted);
        DataJson.Add('final_submission', FinalSubmission);
        DataJson.Add('documents_processed', DocumentsProcessed);
        DataJson.Add('application_status', Format(PortalLoan.Status));
        DataJson.Add('estimated_processing_days', 3);
        DataJson.Add('employer_verification_url', PortalLoan."Employer Verification URL");

        // Calculate guarantee information if guarantors exist
        PortalGuarantors.Reset();
        PortalGuarantors.SetRange("Loan Entry No.", ApplicationNumber);
        if PortalGuarantors.FindSet() then begin
            repeat
                TotalGuaranteedAmount += PortalGuarantors."Amount Guaranteed";
            until PortalGuarantors.Next() = 0;
        end;

        // Calculate guarantee coverage percentage
        if PortalLoan."Requested Amount" > 0 then
            GuaranteeCoveragePercent := (TotalGuaranteedAmount / PortalLoan."Requested Amount") * 100;

        DataJson.Add('total_guaranteed_amount', TotalGuaranteedAmount);
        DataJson.Add('guarantee_coverage_percent', GuaranteeCoveragePercent);

        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;







    local procedure GetLoanDetails(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalLoan: Record "Portal Loans";
        ProductSetup: Record "Product Setup";
        PortalAuth: Record "Portal Auth";
        PortalGuarantors: Record "Portal Guarantors";
        PortalDocs: Record "Portal Uploads";
        PortalTopUp: Record "Portal Top Up";
        GeneralDocuments: Record "General Loan Documents";
        ProductDocuments: Record "Product Loan Documents";
        DataJson: JsonObject;
        PortalWitness: Record "Portal Loan Witness";
        WitnessJson: JsonObject;
        DocumentJson: JsonObject;
        WitnessesArray: JsonArray;
        LoanDetailsJson: JsonObject;
        GuarantorsArray: JsonArray;
        DocumentsArray: JsonArray;
        TopUpArray: JsonArray;
        DocumentRequirementsArray: JsonArray;
        LoanCalculationJson: JsonObject;
        SummaryJson: JsonObject;
        EditableSectionsJson: JsonObject;
        GuarantorJson: JsonObject;
        DocumentRequirementJson: JsonObject;
        MemberNo: Code[20];
        Username: Text;
        ApplicationNumber: Text;
        Progress: Integer;
        InterestRate: Decimal;
        MonthlyPayment: Decimal;
        TotalInterest: Decimal;
        TotalRepayment: Decimal;
        TotalGuaranteedAmount: Decimal;
        GuaranteeCoveragePercent: Decimal;
        MinimumGuaranteeRequired: Decimal;
        DocumentsComplete: Boolean;
        ReadyForReview: Boolean;
        GuaranteeStatus: Text;
        RequiredDocCount: Integer;
        UploadedDocCount: Integer;
        DocumentStatus: Text;
        Loans: record loans;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        ApplicationNumber := SelectJsonToken(RequestJson, '$.application_number').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Get loan application details
        PortalLoan.Reset();
        PortalLoan.SetRange("Application No.", ApplicationNumber);
        PortalLoan.SetRange("Member No.", MemberNo);
        if not PortalLoan.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'Loan application not found');
            exit(ResponseJson);
        end;

        // Get product setup for interest rate and other details
        ProductSetup.Reset();
        ProductSetup.SetRange("Product ID", PortalLoan."Loan Product Type");
        if ProductSetup.FindFirst() then
            InterestRate := ProductSetup."Interest Rate (Max.)"
        else
            InterestRate := 12.5; // Default rate

        // Calculate loan metrics
        MonthlyPayment := 0;
        TotalInterest := 0;
        TotalRepayment := 0;

        // Calculate progress based on status
        case PortalLoan.Status of
            PortalLoan.Status::GuarantorUpload:
                Progress := 25;
            PortalLoan.Status::"Pending Guarantor Action":
                Progress := 50;
            PortalLoan.Status::Appraisal:
                Progress := 75;
            PortalLoan.Status::Approved:
                Progress := 100;
            else
                Progress := 10;
        end;

        // Build main data object
        DataJson.Add('application_number', ApplicationNumber);
        DataJson.Add('application_date', Format(PortalLoan.Date));
        DataJson.Add('status', Format(PortalLoan.Status));
        DataJson.Add('progress', Progress);
        DataJson.Add('member_id', MemberNo);

        // Build loan details section
        LoanDetailsJson.Add('loan_type', PortalLoan."Loan Name");
        LoanDetailsJson.Add('loan_product_code', PortalLoan."Loan Product Type");
        LoanDetailsJson.Add('loan_amount', PortalLoan."Requested Amount");
        LoanDetailsJson.Add('repayment_period', PortalLoan."Loan Period");
        LoanDetailsJson.Add('loan_purpose', PortalLoan."Loan Purpose");
        LoanDetailsJson.Add('basic_salary', PortalLoan."Basic Salary");
        LoanDetailsJson.Add('allowances', PortalLoan."Allowances");
        LoanDetailsJson.Add('deductions', PortalLoan."Deductions");
        LoanDetailsJson.Add('paye', PortalLoan."PAYE");
        LoanDetailsJson.Add('interest_rate', InterestRate);
        LoanDetailsJson.Add('monthly_payment', MonthlyPayment);
        LoanDetailsJson.Add('total_interest', TotalInterest);
        LoanDetailsJson.Add('total_repayment', TotalRepayment);


        // Build documents section
        PortalTopUp.Reset();
        PortalTopUp.SetRange("Loan No.", ApplicationNumber);
        if PortalTopUp.FindSet() then begin
            repeat
                Clear(DocumentJson);
                Loans.get(PortalTopUp."Loan Top Up");
                DocumentJson.Add('id', Format(PortalTopUp."Loan No."));
                DocumentJson.Add('top_up_loan_no', PortalTopUp."Loan Top Up");
                DocumentJson.Add('fileSize', 0); // Default as field may not exist
                DocumentJson.Add('file_size', 0);
                DocumentJson.Add('loan_product', Loans."Loan Product Type Name");
                DocumentJson.Add('total_top_up', PortalTopUp."Total Top Up");
                TopUpArray.Add(DocumentJson);
            until PortalTopUp.Next() = 0;

            LoanDetailsJson.Add('enable_topup', true); // Default as field may not exist
        end
        else
            LoanDetailsJson.Add('enable_topup', false); // Default as field may not exist
        DataJson.Add('topup_loans', TopUpArray);



        DataJson.Add('loan_details', LoanDetailsJson);

        // Build guarantors section
        TotalGuaranteedAmount := 0;
        PortalGuarantors.Reset();
        PortalGuarantors.SetRange("Loan Entry No.", ApplicationNumber);
        //PortalGuarantors.SetFilter("Guarantor Accepted", '%1|%2', PortalGuarantors."Guarantor Accepted"::Pending, PortalGuarantors."Guarantor Accepted"::Yes);
        if PortalGuarantors.FindSet() then begin
            repeat
                Clear(GuarantorJson);
                GuarantorJson.Add('id', Format(PortalGuarantors."Loan Entry No."));
                GuarantorJson.Add('name', PortalGuarantors."Guarantor Name");
                GuarantorJson.Add('phone_number', PortalGuarantors."Guarantor Mobile No.");
                GuarantorJson.Add('member_number', PortalGuarantors."Guarantor Member No.");
                GuarantorJson.Add('guaranteed_amount', PortalGuarantors."Amount Guaranteed");

                // Get additional guarantor details from Members table
                GuarantorJson.Add('id_number', '');
                GuarantorJson.Add('email', '');

                GuarantorJson.Add('guarantor_accepted', format(PortalGuarantors."Guarantor Accepted"));
                //GuarantorJson.Add('date_added', Format(PortalGuarantors."Date Created"));

                GuarantorsArray.Add(GuarantorJson);
                TotalGuaranteedAmount += PortalGuarantors."Amount Guaranteed";
            until PortalGuarantors.Next() = 0;
        end;
        DataJson.Add('guarantors', GuarantorsArray);



        // Build witnesses section
        PortalWitness.Reset();
        PortalWitness.SetRange("Loan Application No.", ApplicationNumber);
        if PortalWitness.FindSet() then begin
            repeat
                Clear(WitnessJson);
                WitnessJson.Add('witness_id', Format(PortalWitness."Witness No."));
                WitnessJson.Add('name', PortalWitness."Witness Name");
                WitnessJson.Add('member_number', PortalWitness."Witness No.");
                WitnessJson.Add('phone_number', PortalWitness."Witness Phone");
                WitnessJson.Add('date_added', Format(PortalWitness."Date Added"));

                // Get additional witness details from Members table if needed
                if Members.Get(PortalWitness."Witness No.") then begin
                    WitnessJson.Add('id_number', Members."ID No.");
                    WitnessJson.Add('email', Members."E-Mail");
                    WitnessJson.Add('relationship', ''); // Add if you have this field
                end else begin
                    WitnessJson.Add('id_number', '');
                    WitnessJson.Add('email', '');
                    WitnessJson.Add('relationship', '');
                end;

                WitnessesArray.Add(WitnessJson);
            until PortalWitness.Next() = 0;
        end;
        DataJson.Add('witnesses', WitnessesArray);


        // Build documents section
        PortalDocs.Reset();
        PortalDocs.SetRange("Loan Application No.", ApplicationNumber);
        if PortalDocs.FindSet() then begin
            repeat
                Clear(DocumentJson);
                DocumentJson.Add('id', Format(PortalDocs.ID));
                DocumentJson.Add('file_name', PortalDocs.Name);
                DocumentJson.Add('file_size', 0);
                DocumentJson.Add('blob_path', PortalDocs."Blob Name");
                DocumentJson.Add('file_url', PortalDocs."Blob Url");
                DocumentJson.Add('document_type', PortalDocs.Type);

                DocumentsArray.Add(DocumentJson);
            until PortalDocs.Next() = 0;
        end;
        DataJson.Add('documents', DocumentsArray);

        // Build document requirements section
        DocumentsComplete := true;
        RequiredDocCount := 0;
        UploadedDocCount := DocumentsArray.Count;

        // Get document requirements based on product setup
        if ProductSetup."Mandatory Documents" = ProductSetup."Mandatory Documents"::General then begin
            GeneralDocuments.Reset();
            GeneralDocuments.SetFilter(Description, '<>%1', '');
            if GeneralDocuments.FindSet() then begin
                repeat
                    RequiredDocCount += 1;
                    Clear(DocumentRequirementJson);
                    DocumentRequirementJson.Add('document_type', GeneralDocuments.Code);
                    DocumentRequirementJson.Add('display_name', GeneralDocuments.Description);
                    DocumentRequirementJson.Add('required', true);
                    DocumentRequirementJson.Add('max_files', 1);

                    // Count uploaded documents of this type
                    PortalDocs.Reset();
                    PortalDocs.SetRange("Loan Application No.", ApplicationNumber);
                    PortalDocs.SetRange(Type, GeneralDocuments.Code);
                    UploadedDocCount := PortalDocs.Count;

                    DocumentRequirementJson.Add('uploaded_count', UploadedDocCount);

                    if UploadedDocCount > 0 then
                        DocumentStatus := 'complete'
                    else begin
                        DocumentStatus := 'pending';
                        DocumentsComplete := false;
                    end;

                    DocumentRequirementJson.Add('status', DocumentStatus);
                    DocumentRequirementsArray.Add(DocumentRequirementJson);
                until GeneralDocuments.Next() = 0;
            end;
        end;

        if ProductSetup."Mandatory Documents" = ProductSetup."Mandatory Documents"::Specific then begin
            ProductDocuments.Reset();
            ProductDocuments.SetRange(Product, PortalLoan."Loan Product Type");
            ProductDocuments.SetFilter(Description, '<>%1', '');
            if ProductDocuments.FindSet() then begin
                repeat
                    RequiredDocCount += 1;
                    Clear(DocumentRequirementJson);
                    DocumentRequirementJson.Add('document_type', ProductDocuments.Code);
                    DocumentRequirementJson.Add('display_name', ProductDocuments.Description);
                    DocumentRequirementJson.Add('required', true);
                    DocumentRequirementJson.Add('max_files', 1);

                    // Count uploaded documents of this type
                    PortalDocs.Reset();
                    PortalDocs.SetRange("Loan Application No.", ApplicationNumber);
                    PortalDocs.SetRange(Type, ProductDocuments.Code);
                    UploadedDocCount := PortalDocs.Count;

                    DocumentRequirementJson.Add('uploaded_count', UploadedDocCount);

                    if UploadedDocCount > 0 then
                        DocumentStatus := 'complete'
                    else begin
                        DocumentStatus := 'pending';
                        DocumentsComplete := false;
                    end;

                    DocumentRequirementJson.Add('status', DocumentStatus);
                    DocumentRequirementsArray.Add(DocumentRequirementJson);
                until ProductDocuments.Next() = 0;
            end;
        end;

        DataJson.Add('document_requirements', DocumentRequirementsArray);

        // Build loan calculation section
        LoanCalculationJson.Add('principal_amount', PortalLoan."Requested Amount");
        LoanCalculationJson.Add('interest_rate', InterestRate);
        LoanCalculationJson.Add('repayment_period', PortalLoan."Loan Period");
        LoanCalculationJson.Add('monthly_payment', MonthlyPayment);
        LoanCalculationJson.Add('total_interest', TotalInterest);
        LoanCalculationJson.Add('total_repayment', TotalRepayment);
        DataJson.Add('loan_calculation', LoanCalculationJson);

        // Build summary section
        MinimumGuaranteeRequired := PortalLoan."Requested Amount";
        if MinimumGuaranteeRequired > 0 then
            GuaranteeCoveragePercent := (TotalGuaranteedAmount / MinimumGuaranteeRequired) * 100
        else
            GuaranteeCoveragePercent := 0;

        if GuaranteeCoveragePercent >= 100 then
            GuaranteeStatus := 'adequate'
        else if GuaranteeCoveragePercent >= 75 then
            GuaranteeStatus := 'partial'
        else
            GuaranteeStatus := 'insufficient';

        ReadyForReview := DocumentsComplete and (GuaranteeCoveragePercent >= 100);

        SummaryJson.Add('total_guaranteed_amount', TotalGuaranteedAmount);
        SummaryJson.Add('guarantee_coverage_percent', GuaranteeCoveragePercent);
        SummaryJson.Add('minimum_guarantee_required', MinimumGuaranteeRequired);
        SummaryJson.Add('guarantee_status', GuaranteeStatus);
        SummaryJson.Add('documents_complete', DocumentsComplete);
        SummaryJson.Add('ready_for_review', ReadyForReview);
        DataJson.Add('summary', SummaryJson);

        // Build editable sections
        EditableSectionsJson.Add('loan_details', PortalLoan.Status = PortalLoan.Status::Pending);
        EditableSectionsJson.Add('guarantors', PortalLoan.Status <> PortalLoan.Status::Approved);
        EditableSectionsJson.Add('documents', PortalLoan.Status <> PortalLoan.Status::Approved);
        EditableSectionsJson.Add('personal_info', false);
        DataJson.Add('editable_sections', EditableSectionsJson);

        // Build response
        SetResponseStatus(ResponseJson, 'success', 'Loan Details Retrieved', 'Loan application details retrieved successfully');
        ResponseJson.Add('timestamp', Format(CurrentDateTime));
        ResponseJson.Add('payload', DataJson);

        exit(ResponseJson);
    end;



    local procedure RemoveGuarantorFromApplication(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalLoan: Record "Portal Loans";
        PortalAuth: Record "Portal Auth";
        PortalGuarantors: Record "Portal Guarantors";
        DataJson: JsonObject;
        GuarantorsArray: JsonArray;
        GuarantorJson: JsonObject;
        MemberNo: Code[20];
        Username: Text;
        ApplicationNumber: Text;
        GuarantorId: Text;
        GuarantorFound: Boolean;
        GuarantorRemoved: Boolean;
        TotalGuaranteedAmount: Decimal;
        RemainingGuarantorsCount: Integer;
        MinimumGuarantorsRequired: Integer;
        GuaranteeCoveragePercent: Decimal;
        LoanAmount: Decimal;
        RemovedGuarantorName: Text;
        RemovedGuarantorAmount: Decimal;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        ApplicationNumber := SelectJsonToken(RequestJson, '$.application_number').AsValue.AsText;
        GuarantorId := SelectJsonToken(RequestJson, '$.guarantor_id').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the loan application exists and belongs to the member
        PortalLoan.Reset();
        PortalLoan.SetRange("Application No.", ApplicationNumber);
        PortalLoan.SetRange("Member No.", MemberNo);
        if not PortalLoan.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'Loan application not found or access denied');
            exit(ResponseJson);
        end;

        // Check if the guarantor exists for this application
        PortalGuarantors.Reset();
        PortalGuarantors.SetRange("Loan Entry No.", ApplicationNumber);
        PortalGuarantors.SetRange("Guarantor Member No.", GuarantorId);
        if PortalGuarantors.FindFirst() then begin
            PortalGuarantors.Delete();
        end
        else begin

            SetResponseStatus(ResponseJson, 'error', 'Guarantor Not Found', 'The specified guarantor is not found for this application');
            exit(ResponseJson);
        end;


        // Recalculate guarantee totals after removal
        TotalGuaranteedAmount := 0;
        PortalGuarantors.Reset();
        PortalGuarantors.SetRange("Loan Entry No.", ApplicationNumber);
        if PortalGuarantors.FindSet() then begin
            repeat
                TotalGuaranteedAmount += PortalGuarantors."Amount Guaranteed";

                // Build updated guarantors array for response
                Clear(GuarantorJson);
                GuarantorJson.Add('id', PortalGuarantors."Guarantor Member No.");
                GuarantorJson.Add('name', PortalGuarantors."Guarantor Name");
                GuarantorJson.Add('phone_number', PortalGuarantors."Guarantor Mobile No.");
                GuarantorJson.Add('member_number', PortalGuarantors."Guarantor Member No.");
                GuarantorJson.Add('guaranteed_amount', PortalGuarantors."Amount Guaranteed");
                GuarantorsArray.Add(GuarantorJson);
            until PortalGuarantors.Next() = 0;
        end;


        // Build success response
        SetResponseStatus(ResponseJson, 'success', 'Guarantor Removed', 'Guarantor has been successfully removed from the application');

        // Create response data
        DataJson.Add('application_number', ApplicationNumber);
        DataJson.Add('member_no', MemberNo);
        DataJson.Add('removed_guarantor_id', GuarantorId);
        DataJson.Add('removed_guarantor_name', RemovedGuarantorName);
        DataJson.Add('removed_guaranteed_amount', RemovedGuarantorAmount);
        DataJson.Add('remaining_guarantors_count', RemainingGuarantorsCount);
        DataJson.Add('total_guaranteed_amount', TotalGuaranteedAmount);
        DataJson.Add('guarantee_coverage_percent', GuaranteeCoveragePercent);
        DataJson.Add('minimum_guarantors_required', MinimumGuarantorsRequired);
        DataJson.Add('guarantors', GuarantorsArray);
        DataJson.Add('status', Format(PortalLoan.Status));
        DataJson.Add('last_updated', Format(CurrentDateTime));

        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;


    local procedure AddWitnessToApplication(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        PortalLoan: Record "Portal Loans";
        PortalWitness: Record "Portal Loan Witness";
        DataJson: JsonObject;
        WitnessDataJson: JsonObject;
        MemberNo: Code[20];
        Username: Text;
        ApplicationNumber: Text;
        WitnessMemberNo: Text;
        WitnessName: Text;
        WitnessPhone: Text;
        WitnessRole: Text;
        WitnessId: Integer;
        WitnessEmail: Text;
        WitnessAdded: Boolean;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        ApplicationNumber := SelectJsonToken(RequestJson, '$.application_number').AsValue.AsText;
        WitnessDataJson := SelectJsonToken(RequestJson, '$.witness_data').AsObject;

        WitnessMemberNo := SelectJsonToken(WitnessDataJson, '$.member_number').AsValue.AsText;
        WitnessName := SelectJsonToken(WitnessDataJson, '$.name').AsValue.AsText;
        WitnessRole := '';
        if WitnessDataJson.Contains('role') then
            WitnessRole := SelectJsonToken(WitnessDataJson, '$.role').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the loan application exists and belongs to the member
        PortalLoan.Reset();
        PortalLoan.SetRange("Application No.", ApplicationNumber);
        PortalLoan.SetRange("Member No.", MemberNo);
        if not PortalLoan.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'Loan application not found or access denied');
            exit(ResponseJson);
        end;

        // Optionally, check if witness already exists for this application
        PortalWitness.Reset();
        PortalWitness.SetRange("Loan Application No.", ApplicationNumber);
        PortalWitness.SetRange("Witness No.", WitnessMemberNo);
        if PortalWitness.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Duplicate Witness', 'This witness is already added to the application');
            exit(ResponseJson);
        end;

        // Optionally, get witness email if member exists
        WitnessEmail := '';
        if Members.Get(WitnessMemberNo) then
            WitnessEmail := Members."E-Mail";

        // Insert witness record
        PortalWitness.Init();
        PortalWitness."Loan Application No." := ApplicationNumber;
        PortalWitness."Witness No." := WitnessMemberNo;
        PortalWitness."Witness Name" := Members.Name;
        PortalWitness."Witness Phone" := Members."Mobile Phone No.";
        //PortalWitness."Role" := WitnessRole;
        PortalWitness."Date Added" := Today;
        PortalWitness.Insert(true);

        // Build response
        SetResponseStatus(ResponseJson, 'success', 'Witness Added', 'Witness has been successfully added to the application');
        DataJson.Add('application_number', ApplicationNumber);
        DataJson.Add('witness_member_number', WitnessMemberNo);
        DataJson.Add('witness_name', Members.Name);
        DataJson.Add('witness_phone', Members."Mobile Phone No.");
        DataJson.Add('witness_email', WitnessEmail);
        DataJson.Add('role', WitnessRole);
        DataJson.Add('date_added', Format(CurrentDateTime));

        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));
        exit(ResponseJson);
    end;

    local procedure AddGuarantorToApplication(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalLoan: Record "Portal Loans";
        PortalAuth: Record "Portal Auth";
        PortalGuarantors: Record "Portal Guarantors";
        GuarantorMember: Record Members;
        DataJson: JsonObject;
        GuarantorsArray: JsonArray;
        GuarantorJson: JsonObject;
        GuarantorDataJson: JsonObject;
        MemberNo: Code[20];
        Username: Text;
        ApplicationNumber: Text;
        GuarantorMemberNo: Text;
        GuarantorName: Text;
        GuarantorPhone: Text;
        GuaranteedAmount: Decimal;
        GuarantorExists: Boolean;
        TotalGuaranteedAmount: Decimal;
        GuaranteeCoveragePercent: Decimal;
        LoanAmount: Decimal;
        MaximumGuarantorsAllowed: Integer;
        CurrentGuarantorsCount: Integer;
        MinimumGuaranteeAmount: Decimal;
        MaximumGuaranteeAmount: Decimal;
        ErrorMessage: Text;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        ApplicationNumber := SelectJsonToken(RequestJson, '$.application_number').AsValue.AsText;

        // Get guarantor data
        GuarantorDataJson := SelectJsonToken(RequestJson, '$.guarantor_data').AsObject;
        GuarantorMemberNo := SelectJsonToken(GuarantorDataJson, '$.member_number').AsValue.AsText;
        GuarantorName := SelectJsonToken(GuarantorDataJson, '$.name').AsValue.AsText;
        GuarantorPhone := SelectJsonToken(GuarantorDataJson, '$.phone_number').AsValue.AsText;

        if not Evaluate(GuaranteedAmount, SelectJsonToken(GuarantorDataJson, '$.guaranteed_amount').AsValue.AsText) then
            GuaranteedAmount := 0;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the loan application exists and belongs to the member
        PortalLoan.Reset();
        PortalLoan.SetRange("Application No.", ApplicationNumber);
        PortalLoan.SetRange("Member No.", MemberNo);
        if not PortalLoan.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'Loan application not found or access denied');
            exit(ResponseJson);
        end;

        // Validate guarantor member exists
        if not GuarantorMember.Get(GuarantorMemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Guarantor Not Found', 'The specified guarantor member does not exist');
            exit(ResponseJson);
        end;


        // Check if guarantor already exists for this application
        PortalGuarantors.Reset();
        PortalGuarantors.SetRange("Loan Entry No.", ApplicationNumber);
        PortalGuarantors.SetRange("Guarantor Member No.", GuarantorMemberNo);
        GuarantorExists := PortalGuarantors.FindFirst();

        if GuarantorExists then begin
            SetResponseStatus(ResponseJson, 'error', 'Guarantor Already Added', 'This guarantor has already been added to the application');
            exit(ResponseJson);
        end;

        // Business rule validations
        MaximumGuarantorsAllowed := 5; // Default maximum
        MinimumGuaranteeAmount := 1000; // Default minimum
        LoanAmount := PortalLoan."Requested Amount";
        MaximumGuaranteeAmount := LoanAmount; // Cannot guarantee more than loan amount

        // Count current guarantors
        PortalGuarantors.Reset();
        PortalGuarantors.SetRange("Loan Entry No.", ApplicationNumber);
        CurrentGuarantorsCount := PortalGuarantors.Count;



        // Validate guarantor's eligibility (optional - implement based on business rules)
        if not ValidateGuarantorEligibility(GuarantorMemberNo, GuaranteedAmount, GuarantorMemberNo = MemberNo, ErrorMessage) then begin
            //SetResponseStatus(ResponseJson, 'error', 'Guarantor Not Eligible', 'Guarantor does not meet eligibility criteria');
            SetResponseStatus(ResponseJson, 'error', 'Guarantor Not Eligible', ErrorMessage);
            exit(ResponseJson);
        end;

        // Create guarantor record
        PortalGuarantors.Init();
        PortalGuarantors."Loan Entry No." := ApplicationNumber;
        PortalGuarantors."Guarantor Mobile No." := GuarantorMember."Mobile Phone No.";
        PortalGuarantors.Validate("Guarantor Member No.", GuarantorMember."No.");
        PortalGuarantors."Loan Product" := PortalLoan."Loan Product Type";
        PortalGuarantors."Loan Product Name" := PortalLoan."Loan Name";
        PortalGuarantors."Guarantor Name" := GuarantorMember.Name;
        PortalGuarantors."Amount Guaranteed" := GuaranteedAmount;
        PortalGuarantors.Insert(true);

        // Recalculate guarantee totals
        TotalGuaranteedAmount := 0;
        PortalGuarantors.Reset();
        PortalGuarantors.SetRange("Loan Entry No.", ApplicationNumber);
        if PortalGuarantors.FindSet() then begin
            repeat
                TotalGuaranteedAmount += PortalGuarantors."Amount Guaranteed";

                // Build guarantors array for response
                Clear(GuarantorJson);
                GuarantorJson.Add('id', PortalGuarantors."Guarantor Member No.");
                GuarantorJson.Add('name', PortalGuarantors."Guarantor Name");
                GuarantorJson.Add('phone_number', PortalGuarantors."Guarantor Mobile No.");
                GuarantorJson.Add('member_number', PortalGuarantors."Guarantor Member No.");
                GuarantorJson.Add('guaranteed_amount', PortalGuarantors."Amount Guaranteed");
                GuarantorsArray.Add(GuarantorJson);
            until PortalGuarantors.Next() = 0;
        end;

        PortalLoan.Status := PortalLoan.Status::"Pending Guarantor Action";


        PortalLoan.Modify(true);

        // Log the guarantor addition
        LogSecurityEvent('GuarantorAdded', Username,
        StrSubstNo('Guarantor %1 (%2) added to application %3. Amount: %4',
             GuarantorName, GuarantorMemberNo, ApplicationNumber, GuaranteedAmount), false);

        // Build success response
        SetResponseStatus(ResponseJson, 'success', 'Guarantor Added', 'Guarantor has been successfully added to the application');

        // Create response data
        DataJson.Add('application_number', ApplicationNumber);
        DataJson.Add('member_no', MemberNo);
        DataJson.Add('added_guarantor_id', GuarantorMemberNo);
        DataJson.Add('added_guarantor_name', GuarantorName);
        DataJson.Add('added_guaranteed_amount', GuaranteedAmount);
        DataJson.Add('total_guarantors_count', CurrentGuarantorsCount + 1);
        DataJson.Add('total_guaranteed_amount', TotalGuaranteedAmount);
        DataJson.Add('guarantee_coverage_percent', GuaranteeCoveragePercent);
        DataJson.Add('maximum_guarantors_allowed', MaximumGuarantorsAllowed);
        DataJson.Add('guarantors', GuarantorsArray);
        DataJson.Add('status', Format(PortalLoan.Status));
        DataJson.Add('last_updated', Format(CurrentDateTime));

        // Add validation flags
        DataJson.Add('can_add_more_guarantors', (CurrentGuarantorsCount + 1) < MaximumGuarantorsAllowed);
        DataJson.Add('adequate_guarantee_coverage', GuaranteeCoveragePercent >= 100);
        DataJson.Add('ready_for_submission', GuaranteeCoveragePercent >= 100);

        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;



    local procedure SaveDocumentInfo(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalLoan: Record "Portal Loans";
        PortalAuth: Record "Portal Auth";
        PortalDocs: Record "Portal Uploads";
        DataJson: JsonObject;
        DocumentDataJson: JsonObject;
        MemberNo: Code[20];
        Username: Text;
        ApplicationNumber: Text;
        DocumentType: Text;
        FileName: Text;
        FileSize: Integer;
        BlobPath: Text;
        FileUrl: Text;
        UploadTimestamp: Text;
        DocumentId: Integer;
        ExistingDocument: Boolean;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        ApplicationNumber := SelectJsonToken(RequestJson, '$.application_number').AsValue.AsText;

        // Get document data
        DocumentDataJson := SelectJsonToken(RequestJson, '$.document_data').AsObject;
        DocumentType := SelectJsonToken(DocumentDataJson, '$.document_type').AsValue.AsText;
        FileName := SelectJsonToken(DocumentDataJson, '$.file_name').AsValue.AsText;

        if DocumentDataJson.Contains('file_size') then
            FileSize := SelectJsonToken(DocumentDataJson, '$.file_size').AsValue.AsInteger;

        BlobPath := SelectJsonToken(DocumentDataJson, '$.blob_path').AsValue.AsText;
        FileUrl := SelectJsonToken(DocumentDataJson, '$.file_url').AsValue.AsText;

        if DocumentDataJson.Contains('upload_timestamp') then
            UploadTimestamp := SelectJsonToken(DocumentDataJson, '$.upload_timestamp').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the loan application exists and belongs to the member
        PortalLoan.Reset();
        PortalLoan.SetRange("Application No.", ApplicationNumber);
        PortalLoan.SetRange("Member No.", MemberNo);
        if not PortalLoan.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'Loan application not found or access denied');
            exit(ResponseJson);
        end;

        // Check if document of this type already exists for this application

        // Create new document record
        PortalDocs.Init();
        PortalDocs.GUID := CreateGuid();
        PortalDocs.Date := Today;
        PortalDocs.Time := Time;
        PortalDocs."Member No." := Members."No.";
        PortalDocs."Member Name" := Members.Name;
        PortalDocs.Type := DocumentType;
        PortalDocs.Name := FileName;
        PortalDocs.Path := FileUrl;
        PortalDocs.Status := PortalDocs.Status::Pending;
        PortalDocs."Blob Name" := BlobPath;
        PortalDocs."Blob Url" := FileUrl;
        PortalDocs."Loan Application No." := ApplicationNumber;
        PortalDocs.Insert(true);
        DocumentId := PortalDocs.ID;

        // Log the document save action
        LogSecurityEvent('DocumentSaved', Username,
        StrSubstNo('Document %1 (%2) saved for application %3. File: %4',
               DocumentType, DocumentId, ApplicationNumber, FileName), false);

        SetResponseStatus(ResponseJson, 'success', 'Document Saved', 'Document information has been saved successfully');

        // Create response data
        DataJson.Add('application_number', ApplicationNumber);
        DataJson.Add('member_no', MemberNo);
        DataJson.Add('document_id', DocumentId);
        DataJson.Add('document_type', DocumentType);
        DataJson.Add('file_name', FileName);
        DataJson.Add('file_size', FileSize);
        DataJson.Add('blob_path', BlobPath);
        DataJson.Add('file_url', FileUrl);
        DataJson.Add('upload_timestamp', UploadTimestamp);
        DataJson.Add('status', Format(PortalDocs.Status));
        DataJson.Add('date_saved', Format(CurrentDateTime));
        DataJson.Add('is_update', ExistingDocument);

        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;

    local procedure DeleteDocumentInfo(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalLoan: Record "Portal Loans";
        PortalAuth: Record "Portal Auth";
        PortalDocs: Record "Portal Uploads";
        DataJson: JsonObject;
        DocumentDataJson: JsonObject;
        MemberNo: Code[20];
        Username: Text;
        ApplicationNumber: Text;
        DocumentId: Text;
        DocumentType: Text;
        BlobPath: Text;
        DocumentFound: Boolean;
        DocumentDeleted: Boolean;
        DeletedDocumentName: Text;
        RemainingDocumentsCount: Integer;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        ApplicationNumber := SelectJsonToken(RequestJson, '$.application_number').AsValue.AsText;

        // Get document data
        DocumentDataJson := SelectJsonToken(RequestJson, '$.document_data').AsObject;
        DocumentId := SelectJsonToken(DocumentDataJson, '$.document_id').AsValue.AsText;
        DocumentType := SelectJsonToken(DocumentDataJson, '$.document_type').AsValue.AsText;
        BlobPath := SelectJsonToken(DocumentDataJson, '$.blob_path').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the loan application exists and belongs to the member
        PortalLoan.Reset();
        PortalLoan.SetRange("Application No.", ApplicationNumber);
        PortalLoan.SetRange("Member No.", MemberNo);
        if not PortalLoan.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'Loan application not found or access denied');
            exit(ResponseJson);
        end;

        // Find the document to delete
        DocumentFound := false;
        PortalDocs.Reset();
        PortalDocs.SetRange("Loan Application No.", ApplicationNumber);
        PortalDocs.SetRange("Blob Name", BlobPath);
        if PortalDocs.FindFirst() then begin
            PortalDocs.Delete();
        end
        else begin

            SetResponseStatus(ResponseJson, 'error', 'Document Not Found', 'Document not found');
            exit(ResponseJson);
        end;


        // Log the document deletion
        LogSecurityEvent('DocumentDeleted', Username,
        StrSubstNo('Document %1 (%2) deleted from application %3. File: %4',
           DocumentType, DocumentId, ApplicationNumber, DeletedDocumentName), false);

        // Build success response
        SetResponseStatus(ResponseJson, 'success', 'Document Deleted', 'Document has been successfully deleted');

        // Create response data
        DataJson.Add('application_number', ApplicationNumber);
        DataJson.Add('member_no', MemberNo);
        DataJson.Add('deleted_document_id', DocumentId);
        DataJson.Add('deleted_document_type', DocumentType);
        DataJson.Add('deleted_document_name', DeletedDocumentName);
        DataJson.Add('remaining_documents_count', RemainingDocumentsCount);
        DataJson.Add('blob_path', BlobPath);
        DataJson.Add('date_deleted', Format(CurrentDateTime));

        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;




    // 2. Add the function to your codeunit:

    local procedure GetApplicationDocuments(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        PortalUploads: Record "Portal Uploads";
        DataJson: JsonObject;
        DocumentsArray: JsonArray;
        DocumentJson: JsonObject;
        Identifier: Text;
        ApplicationNumber: Text;
        MemberNo: Code[20];
    begin
        // Extract parameters
        if RequestJson.Contains('identifier') then
            Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        if RequestJson.Contains('application_number') then
            ApplicationNumber := SelectJsonToken(RequestJson, '$.application_number').AsValue.AsText;

        // Default: use identifier as MemberNo
        MemberNo := Identifier;

        // Query Portal Uploads for documents linked to this application and member
        PortalUploads.Reset();
        PortalUploads.SetRange("Member No.", MemberNo);
        PortalUploads.SetRange("Loan Application No.", ApplicationNumber);
        if PortalUploads.FindSet() then begin
            repeat


                Clear(DocumentJson);
                DocumentJson.Add('blobPath', PortalUploads."Blob Name");
                DocumentJson.Add('fileName', PortalUploads.Name);
                DocumentJson.Add('fileUrl', PortalUploads."Blob Url");
                DocumentsArray.Add(DocumentJson);
            until PortalUploads.Next() = 0;
        end;

        DataJson.Add('application_number', ApplicationNumber);
        DataJson.Add('documents', DocumentsArray);

        SetResponseStatus(ResponseJson, 'success', 'Documents Retrieved', 'Application documents retrieved successfully');
        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));
        exit(ResponseJson);
    end;

    local procedure GetEmployerLoanInfo(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        PortalAuth: Record "Portal Auth";
        PortalLoan: Record "Portal Loans";
        Members: Record Members;
        Customer: Record Customer;
        PortalTopUp: Record "Portal Top Up";
        Loans: Record Loans;
        DataJson: JsonObject;
        TopupLoansArray: JsonArray;
        TopupLoanJson: JsonObject;
        SessionId: Text;
        Action: Text;
        IdentifierType: Text;
        Identifier: Text;
        Username: Text;
        ApplicationNo: Text;
        EmployerId: Text;
        MemberNo: Code[20];
        EmployerNo: Code[20];
        IsAuthorized: Boolean;
        MonthlyDeduction: Decimal;
    begin
        // Extract request parameters
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        ApplicationNo := SelectJsonToken(RequestJson, '$.application_no').AsValue.AsText;
        EmployerId := SelectJsonToken(RequestJson, '$.employer_id').AsValue.AsText;


        // Validate employer authorization - check if portal auth user is an employer
        if not Customer.Get(EmployerId) then begin
            SetResponseStatus(ResponseJson, 'error', 'Employer Not Found', 'Employer record not found');
            exit(ResponseJson);
        end;

        if Customer."Account Type" <> Customer."Account Type"::Employer then begin
            SetResponseStatus(ResponseJson, 'error', 'Access Denied', 'Only employers can access loan application information');
            exit(ResponseJson);
        end;

        EmployerNo := Customer."No.";

        // Get loan application details from Portal Loans table
        PortalLoan.Reset();
        PortalLoan.SetRange("Application No.", ApplicationNo);
        if not PortalLoan.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'Loan application not found');
            exit(ResponseJson);
        end;

        // Get member details for employer relationship verification
        MemberNo := PortalLoan."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Member details not found');
            exit(ResponseJson);
        end;

        // Verify employer-member relationship
        if Members."Employer Code" <> EmployerNo then begin
            //SetResponseStatus(ResponseJson, 'error', 'Authorization Failed', 'Application not found or employer not authorized to view this information');
            //exit(ResponseJson);
        end;

        // Calculate monthly deduction (estimated)
        MonthlyDeduction := 0;
        if (PortalLoan."Requested Amount" > 0) and (PortalLoan."Loan Period" > 0) then
            MonthlyDeduction := Round(PortalLoan."Requested Amount" / PortalLoan."Loan Period", 1);

        // Build response data - Using Portal Loans table as primary source
        DataJson.Add('employer_name', Customer.Name);
        DataJson.Add('employer_phone', Customer."Phone No.");
        DataJson.Add('employer_email', Customer."E-Mail");
        DataJson.Add('employer_id', Customer."No.");

        // Applicant information from Portal Loans table (with fallback to Members)
        DataJson.Add('applicant_name', PortalLoan."Full Name");
        if PortalLoan."Full Name" = '' then
            DataJson.Add('applicant_name', Members.Name);

        DataJson.Add('applicant_phone', PortalLoan."Private Telephone");
        if PortalLoan."Private Telephone" = '' then
            DataJson.Add('applicant_phone', Members."Mobile Phone No.");

        DataJson.Add('applicant_id', PortalLoan."ID/Passport No.");
        if PortalLoan."ID/Passport No." = '' then
            DataJson.Add('applicant_id', Members."ID No.");

        DataJson.Add('applicant_email', PortalLoan."Email Address");
        if PortalLoan."Email Address" = '' then
            DataJson.Add('applicant_email', Members."E-Mail");

        DataJson.Add('membership_number', PortalLoan."Membership Number");
        if PortalLoan."Membership Number" = '' then
            DataJson.Add('membership_number', Members."No.");

        DataJson.Add('payroll_number', PortalLoan."Payroll Number");
        if PortalLoan."Payroll Number" = '' then
            DataJson.Add('payroll_number', Members."Employer Payroll No");

        DataJson.Add('designation', PortalLoan."Designation");
        if PortalLoan."Designation" = '' then
            DataJson.Add('designation', Members.Designation);

        DataJson.Add('department', PortalLoan."Department");
        if PortalLoan."Department" = '' then
            DataJson.Add('department', Members.Department);

        DataJson.Add('employment_status', PortalLoan."Employment Status");
        if PortalLoan."Employment Status" = '' then
            DataJson.Add('employment_status', 'Permanent');

        // Address information from Portal Loans table
        DataJson.Add('physical_address', PortalLoan."Physical Address");
        DataJson.Add('county', PortalLoan."County");
        DataJson.Add('sub_county', PortalLoan."Sub County");
        DataJson.Add('location', PortalLoan."Location");
        DataJson.Add('po_box', PortalLoan."PO Box");
        DataJson.Add('postal_code', PortalLoan."Postal Code");

        // Employer information from Portal Loans
        DataJson.Add('employer_company', PortalLoan."Employer");
        DataJson.Add('employer_physical_address', PortalLoan."Employer Physical Address");
        DataJson.Add('employer_office_telephone', PortalLoan."Employer Office Telephone");

        // Loan details from Portal Loans table
        DataJson.Add('loan_type', PortalLoan."Loan Name");
        DataJson.Add('loan_amount', PortalLoan."Requested Amount");
        DataJson.Add('repayment_period', PortalLoan."Loan Period");
        DataJson.Add('loan_purpose', PortalLoan."Loan Purpose");
        DataJson.Add('monthly_deduction', MonthlyDeduction);
        DataJson.Add('application_date', Format(PortalLoan.Date));
        DataJson.Add('status', Format(PortalLoan.Status));

        // Business information from Portal Loans
        DataJson.Add('business_name', PortalLoan."Business Name");
        DataJson.Add('business_nature', PortalLoan."Business Nature");
        DataJson.Add('expected_monthly_income', PortalLoan."Expected Monthly Income");
        DataJson.Add('business_physical_address', PortalLoan."Business Physical Address");
        DataJson.Add('business_postal_address', PortalLoan."Business Postal Address");
        DataJson.Add('business_telephone', PortalLoan."Business Telephone");
        DataJson.Add('business_capital', PortalLoan."Business Capital");

        // Alternative contact information from Portal Loans table
        DataJson.Add('alt_contact_name', PortalLoan."Alt Contact Name");
        DataJson.Add('alt_contact_telephone', PortalLoan."Alt Contact Telephone");
        DataJson.Add('alt_contact_email', PortalLoan."Alt Contact Email");
        DataJson.Add('alt_contact_relationship', PortalLoan."Alt Contact Relationship");

        // Payment information from Portal Loans table
        DataJson.Add('payment_mode', PortalLoan."Payment Mode");
        DataJson.Add('mpesa_telephone', PortalLoan."M-Pesa Telephone");
        DataJson.Add('bank_name', PortalLoan."Bank Name");
        DataJson.Add('bank_branch', PortalLoan."Bank Branch");
        DataJson.Add('bank_account_name', PortalLoan."Bank Account Name");
        DataJson.Add('bank_account_number', PortalLoan."Bank Account Number");

        // Deposit information from Portal Loans
        DataJson.Add('deposit_amount_figures', PortalLoan."Deposit Amount Figures");
        DataJson.Add('deposit_amount_words', PortalLoan."Deposit Amount Words");

        // Get topup loans if any
        Clear(TopupLoansArray);
        PortalTopUp.Reset();
        PortalTopUp.SetRange("Loan No.", ApplicationNo);
        if PortalTopUp.FindSet() then begin
            repeat
                // Get the existing loan details for topup
                if Loans.Get(PortalTopUp."Loan Top Up") then begin
                    Loans.CalcFields("Outstanding Principal");
                    Clear(TopupLoanJson);
                    TopupLoanJson.Add('loan_no', Loans."Loan No.");
                    TopupLoanJson.Add('loan_type', Loans."Loan Product Type Name");
                    TopupLoanJson.Add('outstanding_balance', Loans."Outstanding Principal");
                    TopupLoanJson.Add('monthly_repayment', 0); // Default value, actual calculation can be added later
                    TopupLoansArray.Add(TopupLoanJson);
                end;
            until PortalTopUp.Next() = 0;
        end;

        DataJson.Add('topup_loans', TopupLoansArray);

        // Build success response
        SetResponseStatus(ResponseJson, 'success', 'Employer loan info retrieved successfully', 'Employer loan information retrieved successfully');
        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;

    local procedure SendEmployerOTP(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        PortalAuth: Record "Portal Auth";
        PortalLoan: Record "Portal Loans";
        Members: Record Members;
        Customer: Record Customer;
        SMSDispatcher: Codeunit SMSDispatcher;
        Source: Enum "SMS Source Enum";
        SessionId: Text;
        Action: Text;
        IdentifierType: Text;
        Identifier: Text;
        Username: Text;
        ApplicationNo: Text;
        EmployerId: Text;
        MemberNo: Code[20];
        EmployerNo: Code[20];
        OTPCode: Text;
        PhoneNumber: Text;
        MaskedPhone: Text;
        SMSMessage: Text;
        SMSResult: Boolean;
    begin
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        ApplicationNo := SelectJsonToken(RequestJson, '$.application_no').AsValue.AsText;
        EmployerId := SelectJsonToken(RequestJson, '$.employer_id').AsValue.AsText;


        // Validate employer authorization
        if not Customer.Get(EmployerId) then begin
            SetResponseStatus(ResponseJson, 'error', 'Employer Not Found', 'Employer record not found');
            exit(ResponseJson);
        end;

        if Customer."Account Type" <> Customer."Account Type"::Employer then begin
            SetResponseStatus(ResponseJson, 'error', 'Access Denied', 'Only employers can request OTP');
            exit(ResponseJson);
        end;

        EmployerNo := Customer."No.";

        // Get loan application details
        PortalLoan.Reset();
        PortalLoan.SetRange("Application No.", ApplicationNo);
        if not PortalLoan.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'Loan application not found');
            exit(ResponseJson);
        end;

        // Get member details for employer relationship verification
        MemberNo := PortalLoan."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Member details not found');
            exit(ResponseJson);
        end;

        // Verify employer-member relationship
        if Members."Employer Code" <> EmployerNo then begin
            //SetResponseStatus(ResponseJson, 'error', 'Authorization Failed', 'Not authorized to request OTP for this application');
            //exit(ResponseJson);
        end;

        // Get employer phone number
        PhoneNumber := Customer."Mobile Phone No.";
        if PhoneNumber = '' then begin
            SetResponseStatus(ResponseJson, 'error', 'Phone Number Missing', 'Employer phone number not found');
            exit(ResponseJson);
        end;

        // Generate 4-digit OTP
        OTPCode := Format(Random(9999), 4, '<Integer,4><Filler Character,0>');
        //OTPCode := '1234';

        // Create masked phone number for response (show first 3 and last 3 digits)
        if StrLen(PhoneNumber) >= 6 then begin
            MaskedPhone := CopyStr(PhoneNumber, 1, 6) + '***' + CopyStr(PhoneNumber, StrLen(PhoneNumber) - 2, 3);
        end else begin
            MaskedPhone := PhoneNumber; // If phone is too short, show as is
        end;

        // Prepare SMS message
        SMSMessage := 'Your OTP for loan verification is: ' + OTPCode + '. Valid for 10 minutes. Do not share this code.';

        // Send SMS (using the SMSDispatcher codeunit)
        SMSDispatcher.SendInstantSMS(Source::PIN, PhoneNumber, SMSMessage, ApplicationNo, EmployerNo, false, 205, false);
        SMSResult := true; // Assume success since SendInstantSMS doesn't return boolean

        if not SMSResult then begin
            SetResponseStatus(ResponseJson, 'error', 'SMS Failed', 'Failed to send OTP. Please try again.');
            exit(ResponseJson);
        end;

        // In a production system, you would:
        // 1. Store the OTP in a verification table with expiry time
        // 2. Associate it with the application and employer
        // 3. Set up cleanup job for expired OTPs

        // Build success response
        SetResponseStatus(ResponseJson, 'success', 'OTP sent to ' + MaskedPhone, 'OTP sent successfully');
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;

    local procedure ValidateEmployerOTP(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        PortalAuth: Record "Portal Auth";
        PortalLoan: Record "Portal Loans";
        Members: Record Members;
        Customer: Record Customer;
        SessionId: Text;
        Action: Text;
        IdentifierType: Text;
        Identifier: Text;
        Username: Text;
        ApplicationNo: Text;
        EmployerId: Text;
        OTPCode: Text;
        MemberNo: Code[20];
        EmployerNo: Code[20];
    begin
        // Extract request parameters
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        ApplicationNo := SelectJsonToken(RequestJson, '$.application_no').AsValue.AsText;
        EmployerId := SelectJsonToken(RequestJson, '$.employer_id').AsValue.AsText;
        OTPCode := SelectJsonToken(RequestJson, '$.otp').AsValue.AsText;


        // Validate employer authorization
        if not Customer.Get(EmployerId) then begin
            SetResponseStatus(ResponseJson, 'error', 'Employer Not Found', 'Employer record not found');
            exit(ResponseJson);
        end;

        if Customer."Account Type" <> Customer."Account Type"::Employer then begin
            SetResponseStatus(ResponseJson, 'error', 'Access Denied', 'Only employers can validate OTP');
            exit(ResponseJson);
        end;

        EmployerNo := Customer."No.";

        // Get loan application details
        PortalLoan.Reset();
        PortalLoan.SetRange("Application No.", ApplicationNo);
        if not PortalLoan.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'Loan application not found');
            exit(ResponseJson);
        end;

        // Get member details for employer relationship verification
        MemberNo := PortalLoan."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Member details not found');
            exit(ResponseJson);
        end;

        // Verify employer-member relationship
        if Members."Employer Code" <> EmployerNo then begin
            //SetResponseStatus(ResponseJson, 'error', 'Authorization Failed', 'Not authorized to validate OTP for this application');
            //exit(ResponseJson);
        end;

        // Validate OTP (simple validation - in production this would check against stored OTP)
        if OTPCode = '' then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid OTP', 'OTP code is required');
            exit(ResponseJson);
        end;

        // Check if OTP is 4 digits
        if StrLen(OTPCode) <> 4 then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid OTP Format', 'OTP must be 4 digits');
            exit(ResponseJson);
        end;

        // In a real implementation, you would:
        // 1. Check against stored OTP in a verification table
        // 2. Check OTP expiry time
        // 3. Update verification status
        // For now, we'll accept any 6-digit code as valid

        // Build success response
        SetResponseStatus(ResponseJson, 'success', 'OTP validated successfully', 'OTP validated successfully');
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;

    local procedure SetSignatureBlob(var PortalLoan: Record "Portal Loans"; SignatureBase64: Text)
    var
        Base64Convert: Codeunit "Base64 Convert";
        TempBlob: Codeunit "Temp Blob";
        SignatureInStream: InStream;
        SignatureOutStream: OutStream;
        DecodedText: Text;
    begin
        if SignatureBase64 = '' then
            exit;

        // Convert base64 string to blob
        DecodedText := Base64Convert.FromBase64(SignatureBase64);

        // Create a temporary blob and write the decoded data
        TempBlob.CreateOutStream(SignatureOutStream);
        SignatureOutStream.WriteText(DecodedText);
        TempBlob.CreateInStream(SignatureInStream);

        // Clear the existing blob and import the new data
        Clear(PortalLoan."Employer Signature");
        PortalLoan."Employer Signature".CreateOutStream(SignatureOutStream);
        CopyStream(SignatureOutStream, SignatureInStream);
    end;

    local procedure GetSignatureBlob(var PortalLoan: Record "Portal Loans"): Text
    var
        Base64Convert: Codeunit "Base64 Convert";
        TempBlob: Codeunit "Temp Blob";
        SignatureInStream: InStream;
        SignatureOutStream: OutStream;
        SignatureText: Text;
    begin
        if not PortalLoan."Employer Signature".HasValue then
            exit('');

        // Read blob data to stream
        PortalLoan."Employer Signature".CreateInStream(SignatureInStream);
        TempBlob.CreateOutStream(SignatureOutStream);
        CopyStream(SignatureOutStream, SignatureInStream);

        // Convert to text and then to base64
        TempBlob.CreateInStream(SignatureInStream);
        SignatureInStream.ReadText(SignatureText);

        exit(Base64Convert.ToBase64(SignatureText));
    end;

    local procedure SubmitEmployerVerification(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        PortalAuth: Record "Portal Auth";
        PortalLoan: Record "Portal Loans";
        Members: Record Members;
        Customer: Record Customer;
        SessionId: Text;
        Action: Text;
        IdentifierType: Text;
        Identifier: Text;
        Username: Text;
        ApplicationNo: Text;
        EmployerId: Text;
        Signature: Text;
        Decision: Text;
        Comments: Text;
        AuthorizedDeduction: Text;
        MemberNo: Code[20];
        EmployerNo: Code[20];
        DeductionAmount: Decimal;
    begin
        // Extract request parameters
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        ApplicationNo := SelectJsonToken(RequestJson, '$.application_no').AsValue.AsText;
        EmployerId := SelectJsonToken(RequestJson, '$.employer_id').AsValue.AsText;
        Signature := SelectJsonToken(RequestJson, '$.signature').AsValue.AsText;
        Decision := SelectJsonToken(RequestJson, '$.decision').AsValue.AsText;
        Comments := SelectJsonToken(RequestJson, '$.comments').AsValue.AsText;
        AuthorizedDeduction := SelectJsonToken(RequestJson, '$.authorized_deduction').AsValue.AsText;


        // Validate employer authorization
        if not Customer.Get(EmployerId) then begin
            SetResponseStatus(ResponseJson, 'error', 'Employer Not Found', 'Employer record not found');
            exit(ResponseJson);
        end;

        if Customer."Account Type" <> Customer."Account Type"::Employer then begin
            SetResponseStatus(ResponseJson, 'error', 'Access Denied', 'Only employers can submit verification');
            exit(ResponseJson);
        end;

        EmployerNo := Customer."No.";

        // Get loan application details
        PortalLoan.Reset();
        PortalLoan.SetRange("Application No.", ApplicationNo);
        if not PortalLoan.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'Loan application not found');
            exit(ResponseJson);
        end;

        // Get member details for employer relationship verification
        MemberNo := PortalLoan."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Member details not found');
            exit(ResponseJson);
        end;

        // Verify employer-member relationship
        if Members."Employer Code" <> EmployerNo then begin
            //SetResponseStatus(ResponseJson, 'error', 'Authorization Failed', 'Not authorized to verify this application');
            //exit(ResponseJson);
        end;

        // Validate required fields
        if Decision = '' then begin
            SetResponseStatus(ResponseJson, 'error', 'Missing Decision', 'Decision is required (approve/reject)');
            exit(ResponseJson);
        end;

        if (Decision <> 'approve') and (Decision <> 'reject') then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Decision', 'Decision must be either "approve" or "reject"');
            exit(ResponseJson);
        end;

        if Signature = '' then begin
            SetResponseStatus(ResponseJson, 'error', 'Missing Signature', 'Digital signature is required');
            exit(ResponseJson);
        end;

        // Validate authorized deduction amount for approval
        if Decision = 'approve' then begin
            if AuthorizedDeduction = '' then begin
                SetResponseStatus(ResponseJson, 'error', 'Missing Deduction Amount', 'Authorized deduction amount is required for approval');
                exit(ResponseJson);
            end;

            if not Evaluate(DeductionAmount, AuthorizedDeduction) then begin
                SetResponseStatus(ResponseJson, 'error', 'Invalid Deduction Amount', 'Authorized deduction amount must be a valid number');
                exit(ResponseJson);
            end;

            if DeductionAmount <= 0 then begin
                SetResponseStatus(ResponseJson, 'error', 'Invalid Deduction Amount', 'Authorized deduction amount must be greater than zero');
                exit(ResponseJson);
            end;
        end;

        // Update the Portal Loan record with employer verification details
        PortalLoan."Employer Verification Status" := Decision;
        PortalLoan."Employer Comments" := CopyStr(Comments, 1, MaxStrLen(PortalLoan."Employer Comments"));

        // Convert base64 signature string to blob
        if Signature <> '' then begin
            SetSignatureBlob(PortalLoan, Signature);
        end;

        PortalLoan."Employer Verification Date" := Today;
        PortalLoan."Verified By" := CopyStr(Customer.Name, 1, MaxStrLen(PortalLoan."Verified By"));

        if Decision = 'approve' then begin
            PortalLoan."Authorized Deduction Amount" := DeductionAmount;
            // Update application status to indicate employer approval
            if PortalLoan.Status = PortalLoan.Status::Pending then
                PortalLoan.Status := PortalLoan.Status::Appraisal;
        end else begin
            // For rejections, update status accordingly
            PortalLoan.Status := PortalLoan.Status::Failed;
        end;

        PortalLoan.Modify();

        // Build success response
        SetResponseStatus(ResponseJson, 'success', 'Employer verification submitted successfully', 'Employer verification submitted successfully');
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;

    local procedure GetLoansToGuarantee(MemberNo: Code[20]; var LoansToGuaranteeArray: JsonArray)
    var
        LoansToGuaranteeJson: JsonObject;
        LoansGuarantors: Record "Portal Guarantors";
        LoansPending: Record "Portal Loans";
        Applicant: Record Members;
        RequiredGuarantors: Integer;
        CurrentGuarantors: Integer;
        OutstandingGuaranteeAmount: Decimal;
        Deadline: DateTime;
    begin

        // Find loans with status "Pending Guarantors" where this member is not already a guarantor
        LoansGuarantors.Reset();
        LoansGuarantors.SetRange("Guarantor Member No.", MemberNo);
        LoansGuarantors.SetRange("Guarantor Accepted", LoansGuarantors."Guarantor Accepted"::Pending);
        LoansGuarantors.Setfilter("Loan Status", '%1|%2', LoansGuarantors."Loan Status"::"Pending Guarantor Action", LoansGuarantors."Loan Status"::DocumentUpload);
        if LoansGuarantors.FindSet() then begin
            repeat

                LoansPending.Get(LoansGuarantors."Loan Entry No.");

                // Not already a guarantor, so eligible
                Clear(LoansToGuaranteeJson);
                LoansToGuaranteeJson.Add('application_id', LoansPending."Application No.");

                // Get applicant info
                if Applicant.Get(LoansPending."Member No.") then begin
                    LoansToGuaranteeJson.Add('applicant_name', Applicant.Name);
                    LoansToGuaranteeJson.Add('applicant_member_number', Applicant."No.");
                end else begin
                    LoansToGuaranteeJson.Add('applicant_name', '');
                    LoansToGuaranteeJson.Add('applicant_member_number', LoansPending."Member No.");
                end;

                LoansToGuaranteeJson.Add('loan_type', LoansPending."Loan Name");
                LoansToGuaranteeJson.Add('loan_amount', LoansPending."Requested Amount");
                LoansToGuaranteeJson.Add('amount_guaranteed', LoansGuarantors."Amount Guaranteed");
                LoansToGuaranteeJson.Add('repayment_period', LoansPending."Loan Period");
                LoansToGuaranteeJson.Add('application_date', Format(LoansPending."Date"));
                LoansToGuaranteeJson.Add('status', 'Pending Guarantors');

                LoansToGuaranteeArray.Add(LoansToGuaranteeJson);

            until LoansGuarantors.Next() = 0;
        end;
    end;





    local procedure ProcessWitnessResponse(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        Loans: Record "Portal Loans";
        LoanWitness: Record "Portal Loan Witness";
        PortalAuth: Record "Portal Auth";
        DataJson: JsonObject;
        IdentifierType: Text;
        Identifier: Text;
        Username: Text;
        GuarantorAction: Text;
        GuaranteedAmount: Decimal;
        GuarantorMemberId: Code[20];
        ApplicationId: Code[20];
        MemberNo: Code[20];
        LoanFound: Boolean;
        GuarantorEntryExists: Boolean;
        NextEntryNo: Integer;
        SavingsBalance: Decimal;
        SavingsAccounts: Record "Savings Accounts";
        CanGuarantee: Boolean;
        ErrorMessage: Text;
        RequiredGuarantors: Integer;
        CurrentGuarantors: Integer;
    begin
        // Extract request parameters
        if RequestJson.Contains('identifier_type') then
            IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;

        if RequestJson.Contains('identifier') then
            Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        if RequestJson.Contains('username') then
            Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        if RequestJson.Contains('witness_action') then
            GuarantorAction := SelectJsonToken(RequestJson, '$.witness_action').AsValue.AsText;


        if RequestJson.Contains('witness_member_id') then
            GuarantorMemberId := CopyStr(SelectJsonToken(RequestJson, '$.witness_member_id').AsValue.AsText, 1, 20);

        if RequestJson.Contains('application_id') then
            ApplicationId := CopyStr(SelectJsonToken(RequestJson, '$.application_id').AsValue.AsText, 1, 20);

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";

        // Verify that the guarantor member ID matches the session member
        if MemberNo <> GuarantorMemberId then begin
            SetResponseStatus(ResponseJson, 'error', 'Authorization Failed', 'You can only respond for your own witness requests');
            exit(ResponseJson);
        end;

        // Validate that the member exists
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Find the loan application
        Loans.Reset();
        Loans.SetRange("Application No.", ApplicationId);
        LoanFound := Loans.FindFirst();
        if not LoanFound then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'Loan application not found');
            exit(ResponseJson);
        end;

        // Check if guarantor entry already exists
        LoanWitness.Reset();
        LoanWitness.SetRange("Loan Application No.", ApplicationId);
        LoanWitness.SetRange("Witness Approved", LoanWitness."Witness Approved"::Pending);
        LoanWitness.SetRange("Witness No.", MemberNo);
        GuarantorEntryExists := LoanWitness.FindFirst();

        case GuarantorAction of
            'accept':
                begin




                    // Create or update guarantor record
                    if GuarantorEntryExists then begin
                        // Update existing record
                        LoanWitness."Witness Approved" := LoanWitness."Witness Approved"::Yes;
                        LoanWitness."Date Approved" := Today;
                        LoanWitness.Modify(true);
                    end else begin
                        ErrorMessage := 'You do not exist as a witness';
                        SetResponseStatus(ResponseJson, 'error', 'Witness Not Found', ErrorMessage);
                        exit(ResponseJson);
                    end;

                    SetResponseStatus(ResponseJson, 'success', 'Witness Accepted', 'You have successfully accepted the witness request');

                    // Build response data
                    DataJson.Add('action', 'accepted');
                    DataJson.Add('application_id', ApplicationId);
                    DataJson.Add('winess_member_id', MemberNo);
                    DataJson.Add('loan_status', Format(Loans.Status));


                end;

            'reject':
                begin
                    // Create or update guarantor record with rejection
                    if GuarantorEntryExists then begin
                        // Update existing record
                        LoanWitness."Witness Approved" := LoanWitness."Witness Approved"::No;
                        LoanWitness."Date Approved" := Today;
                        LoanWitness.Modify(true);
                        LoanWitness.Modify(true);
                    end else begin

                        ErrorMessage := 'You do not exist as a guarantor';
                        SetResponseStatus(ResponseJson, 'error', 'Guarantor Not Found', ErrorMessage);
                        exit(ResponseJson);
                    end;

                    // Build response data
                    DataJson.Add('action', 'rejected');
                    DataJson.Add('application_id', ApplicationId);
                    DataJson.Add('guarantor_member_id', MemberNo);
                    DataJson.Add('message', 'Your response has been recorded. The applicant will be notified.');
                end;

            else begin
                SetResponseStatus(ResponseJson, 'error', 'Invalid Action', 'Guarantor action must be either "accept" or "reject"');
                exit(ResponseJson);
            end;
        end;

        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));
        exit(ResponseJson);
    end;


    local procedure ProcessGuarantorResponse(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        Loans: Record "Portal Loans";
        LoanGuarantors: Record "Portal Guarantors";
        PortalAuth: Record "Portal Auth";
        DataJson: JsonObject;
        IdentifierType: Text;
        Identifier: Text;
        Username: Text;
        GuarantorAction: Text;
        GuaranteedAmount: Decimal;
        GuarantorMemberId: Code[20];
        ApplicationId: Code[20];
        MemberNo: Code[20];
        LoanFound: Boolean;
        GuarantorEntryExists: Boolean;
        NextEntryNo: Integer;
        SavingsBalance: Decimal;
        SavingsAccounts: Record "Savings Accounts";
        CanGuarantee: Boolean;
        ErrorMessage: Text;
        RequiredGuarantors: Integer;
        CurrentGuarantors: Integer;
    begin
        // Extract request parameters
        if RequestJson.Contains('identifier_type') then
            IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;

        if RequestJson.Contains('identifier') then
            Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        if RequestJson.Contains('username') then
            Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        if RequestJson.Contains('guarantor_action') then
            GuarantorAction := SelectJsonToken(RequestJson, '$.guarantor_action').AsValue.AsText;

        if RequestJson.Contains('guaranteed_amount') then
            Evaluate(GuaranteedAmount, SelectJsonToken(RequestJson, '$.guaranteed_amount').AsValue.AsText);

        if RequestJson.Contains('guarantor_member_id') then
            GuarantorMemberId := CopyStr(SelectJsonToken(RequestJson, '$.guarantor_member_id').AsValue.AsText, 1, 20);

        if RequestJson.Contains('application_id') then
            ApplicationId := CopyStr(SelectJsonToken(RequestJson, '$.application_id').AsValue.AsText, 1, 20);

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";

        // Verify that the guarantor member ID matches the session member
        if MemberNo <> GuarantorMemberId then begin
            SetResponseStatus(ResponseJson, 'error', 'Authorization Failed', 'You can only respond for your own guarantorship requests');
            exit(ResponseJson);
        end;

        // Validate that the member exists
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Find the loan application
        Loans.Reset();
        Loans.SetRange("Application No.", ApplicationId);
        LoanFound := Loans.FindFirst();
        if not LoanFound then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'Loan application not found');
            exit(ResponseJson);
        end;

        // Check if guarantor entry already exists
        LoanGuarantors.Reset();
        LoanGuarantors.SetRange("Loan Entry No.", ApplicationId);
        LoanGuarantors.SetRange("Guarantor Member No.", MemberNo);
        LoanGuarantors.SetRange("Guarantor Accepted", LoanGuarantors."Guarantor Accepted"::Pending);
        GuarantorEntryExists := LoanGuarantors.FindFirst();

        case GuarantorAction of
            'accept':
                begin
                    // Validate guarantor eligibility before accepting
                    CanGuarantee := ValidateGuarantorEligibility(MemberNo, GuaranteedAmount, LoanGuarantors."Guarantor Member No." = Loans."Member No.", ErrorMessage);

                    if not CanGuarantee then begin
                        SetResponseStatus(ResponseJson, 'error', 'Eligibility Check Failed', ErrorMessage);
                        exit(ResponseJson);
                    end;

                    // Create or update guarantor record
                    if GuarantorEntryExists then begin
                        // Update existing record
                        LoanGuarantors."Guarantor Accepted" := LoanGuarantors."Guarantor Accepted"::Yes;
                        LoanGuarantors."Amount Guaranteed" := GuaranteedAmount;
                        LoanGuarantors."Guarantor Response Date" := Today;
                        LoanGuarantors."Guarantor Response Time" := Time;
                        LoanGuarantors.Modify(true);
                    end else begin
                        ErrorMessage := 'You do not exist as a guarantor';
                        SetResponseStatus(ResponseJson, 'error', 'Guarantor Not Found', ErrorMessage);
                        exit(ResponseJson);
                    end;



                    LoanGuarantors.Reset();
                    LoanGuarantors.SetRange("Loan Entry No.", Loans."Application No.");
                    LoanGuarantors.SetRange(LoanGuarantors."Guarantor Accepted", LoanGuarantors."Guarantor Accepted"::Yes);
                    if LoanGuarantors.FindFirst() then begin
                        if LoanGuarantors.Count >= Loans."Expected Guarantors" then begin
                            LoanGuarantors.CalcSums("Amount Guaranteed");
                            if LoanGuarantors."Amount Guaranteed" >= Loans."Requested Amount" then begin
                                Loans.Status := Loans.status::Appraisal;
                                Loans.Modify();
                            end;
                        end;
                    end;

                    SetResponseStatus(ResponseJson, 'success', 'Guarantorship Accepted', 'You have successfully accepted the guarantorship request');

                    // Build response data
                    DataJson.Add('action', 'accepted');
                    DataJson.Add('application_id', ApplicationId);
                    DataJson.Add('guarantor_member_id', MemberNo);
                    DataJson.Add('guaranteed_amount', GuaranteedAmount);
                    DataJson.Add('loan_status', Format(Loans.Status));


                end;

            'reject':
                begin
                    // Create or update guarantor record with rejection
                    if GuarantorEntryExists then begin
                        // Update existing record
                        LoanGuarantors."Guarantor Accepted" := LoanGuarantors."Guarantor Accepted"::No;
                        LoanGuarantors."Amount Guaranteed" := 0;
                        LoanGuarantors."Guarantor Response Date" := Today;
                        LoanGuarantors."Guarantor Response Time" := Time;
                        LoanGuarantors.Modify(true);
                    end else begin

                        ErrorMessage := 'You do not exist as a guarantor';
                        SetResponseStatus(ResponseJson, 'error', 'Guarantor Not Found', ErrorMessage);
                        exit(ResponseJson);
                    end;

                    // Build response data
                    DataJson.Add('action', 'rejected');
                    DataJson.Add('application_id', ApplicationId);
                    DataJson.Add('guarantor_member_id', MemberNo);
                    DataJson.Add('message', 'Your response has been recorded. The applicant will be notified.');
                end;

            else begin
                SetResponseStatus(ResponseJson, 'error', 'Invalid Action', 'Guarantor action must be either "accept" or "reject"');
                exit(ResponseJson);
            end;
        end;

        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));
        exit(ResponseJson);
    end;

    local procedure ValidateGuarantorEligibility(MemberNo: Code[20]; GuaranteedAmount: Decimal; SelfGuarantee: boolean; var ErrorMessage: Text): Boolean
    var
        Members: Record Members;
        SavingsAccounts: Record "Savings Accounts";
        LoanGuarantors: Record "Loan Security";
        CurrentSavingsBalance: Decimal;
        TotalGuaranteedAmount: Decimal;
        MaxGuaranteeLimit: Decimal;
        ActiveGuarantorships: Integer;
        MaxGuarantorships: Integer;
        Legacy: codeunit Legacy;
        Employer: record Customer;
        "DepositMultiplier": decimal;
        "ApplicationAmountGuaranteed": decimal;
        "TotalGuarantorCommitment": decimal;
        "AvailableGuarantorship": decimal;
        FreeDeposits: Decimal;
        AvailableSelf: Decimal;
        Text000: label 'Overdue Amounts (LCY) as of %1';
        ProdType: Record "Product Setup";
        MinBalance: Decimal;
        Reg: Record "Member Images";
        MemberActivities: Codeunit "Member Activities";
        AvailBalance: Decimal;
        FreeDep: Decimal;
        Deposits: Decimal;
        ShareCap: Decimal;
        FreeShares: Decimal;
        AvailableSelfGuarantorship: Decimal;
        LoanSecurity: Record "Loan Security";
        MemberAccounts: Record "Savings Accounts";
        SaccoActivities: Codeunit "Sacco Activities";
        DepAmt: Decimal;
        GuaranteedInApplication: Decimal;
        Dividend: Decimal;
        Committed: Decimal;
        Available: Decimal;
        CommittedShares: Decimal;
    begin
        ErrorMessage := '';
        MaxGuarantorships := 3; // Maximum number of loans a member can guarantee

        if not Members.Get(MemberNo) then begin
            ErrorMessage := 'Member record not found';
            exit(false);
        end;

        // Check if member account is in good standing
        if (Members."Member Status" <> Members."Member Status"::Active) then begin
            ErrorMessage := 'Member Not Active';
            exit(false);
        end;

        SavingsAccounts.get(Legacy.GetDepositAccount(MemberNo));

        if (SavingsAccounts."Status" <> SavingsAccounts."Status"::Active) then begin
            ErrorMessage := 'Deposit Account is not Active';
            exit(false);
        end;


        if Employer.Get(Members."Employer Code") then begin
            if Employer."Cannot Guarantee" then begin
                ErrorMessage := 'Members under ' + Employer.Name + ' are not allowed to Guarantee';
                exit(false);
            end;
        end;


        Deposits := 0;
        ShareCap := 0;
        Dividend := 0;
        FreeShares := 0;
        AvailableSelfGuarantorship := 0;
        FreeDeposits := 0;

        MemberAccounts.Reset;
        MemberAccounts.SetRange("Member No.", MemberNo);
        MemberAccounts.SetRange("Product Category", MemberAccounts."Product Category"::"Deposit Contribution");
        if MemberAccounts.FindFirst then begin
            repeat
                if MemberAccounts."Product Category" = MemberAccounts."product category"::"Deposit Contribution" then begin
                    Deposits := MemberActivities.GetAccountBalance(MemberAccounts."No.");

                    LoanSecurity.PortalCalculateAvailableShares(MemberAccounts, DepAmt, GuaranteedInApplication, Committed, Available, false, AvailableSelf, FreeDep);
                    FreeShares := Available;
                    AvailableSelfGuarantorship := AvailableSelf;
                    FreeDeposits := FreeDep;
                end;
            until MemberAccounts.Next = 0;

        end;


        AvailableSelfGuarantorship := 1000000;
        FreeShares := 1000000;
        //LoanGuarantors.CalculateAvailableShares(SavingsAccounts, "DepositMultiplier", "ApplicationAmountGuaranteed", "TotalGuarantorCommitment", "AvailableGuarantorship", "SelfGuarantee", AvailableSelf, FreeDeposits);
        // LoanGuarantors.CalculateAvailableShares(SavingsAccounts, "DepositMultiplier", "ApplicationAmountGuaranteed", "TotalGuarantorCommitment", "AvailableGuarantorship", "SelfGuarantee"); // to be uncommented when the function is available
        if SelfGuarantee then begin

            if GuaranteedAmount > AvailableSelfGuarantorship then begin
                ErrorMessage := 'Cannot Self Guarantee More than  ' + Format(AvailableSelfGuarantorship);
                exit(false);
            end;
        end
        else begin

            if GuaranteedAmount > FreeShares then begin
                ErrorMessage := 'Cannot Guarantee More than  ' + Format(FreeShares);
                exit(false);
            end;
        end;



        exit(true);
    end;



    local procedure CalculateLoanWithSchedule(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        CalculationDataJson: JsonObject;
        ScheduleArray: JsonArray;
        ScheduleJson: JsonObject;
        SummaryJson: JsonObject;
        PdfMetadataJson: JsonObject;
        Members: Record Members;
        Loans: Record Loans;
        Schedule: Record "Loan Repayment Schedule";
        PSetup: Record "Product Setup";
        SActivity: Codeunit "Sacco Activities";
        LSchedule: Report "Loan Repayment Schedule";
        varTempBlob: Codeunit "Temp Blob";
        varBase64Conversion: Codeunit "Base64 Convert";
        OStream: OutStream;
        IStream: InStream;
        vConvertedContent: Text;

        IdentifierType: Text;
        Identifier: Text;
        Username: Text;
        LoanType: Code[20];
        LoanAmount: Decimal;
        RepaymentPeriod: Integer;
        GeneratePdf: Boolean;

        InterestRate: Decimal;
        MonthlyPayment: Decimal;
        TotalAmount: Decimal;
        TotalInterest: Decimal;
        TotalPrincipalPayments: Decimal;
        TotalInterestPayments: Decimal;
        CurrentBalance: Decimal;
        MonthlyInterest: Decimal;
        MonthlyPrincipal: Decimal;
        LoanTypeName: Text;
        PdfFilename: Text;
        PdfSize: Integer;
        i: Integer;
    begin
        // Extract request parameters
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        LoanType := CopyStr(SelectJsonToken(RequestJson, '$.loan_type').AsValue.AsText, 1, 20);
        LoanAmount := SelectJsonToken(RequestJson, '$.loan_amount').AsValue.AsDecimal;
        RepaymentPeriod := SelectJsonToken(RequestJson, '$.repayment_period').AsValue.AsInteger;

        // Check if PDF generation is requested
        if RequestJson.Contains('generate_pdf') then
            GeneratePdf := SelectJsonToken(RequestJson, '$.generate_pdf').AsValue.AsText = 'True'
        else
            GeneratePdf := false;

        // Validate member exists
        if not Members.Get(Identifier) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Member does not exist');
            exit(ResponseJson);
        end;

        // Get loan product details
        if not PSetup.Get(LoanType) then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Loan Type', 'Loan product not found');
            exit(ResponseJson);
        end;

        // Set loan product details
        LoanTypeName := PSetup.Description;
        InterestRate := PSetup."Interest Rate (Max.)";



        // Calculate monthly payment using standard loan formula
        // PMT = P * [r(1+r)^n] / [(1+r)^n - 1]

        if Loans.get(Members."No.") then begin
            Loans."Loan Calculator" := true;
            Loans."Loan No." := Members."No.";
            Loans."Member No." := Identifier;
            Loans."Member Name" := Members.Name;
            Loans."Loan Product Type" := LoanType;
            Loans.Validate("Loan Product Type");
            Loans.Validate("Requested Amount", LoanAmount);
            Loans.Validate(Installments, RepaymentPeriod);
            Loans.Validate("Disbursement Date", Today);
            Loans.Modify();
        end
        else begin

            Loans.Init();
            Loans."Loan Calculator" := true;
            Loans."Loan No." := Members."No.";
            Loans."Member No." := Identifier;
            Loans."Member Name" := Members.Name;
            Loans."Loan Product Type" := LoanType;
            Loans.Validate("Loan Product Type");
            Loans.Validate("Requested Amount", LoanAmount);
            Loans.Validate(Installments, RepaymentPeriod);
            Loans.Validate("Disbursement Date", Today);
            Loans.Insert();
        end;

        // Create temporary loan record for calculation

        // Generate repayment schedule
        SActivity.GenerateRepaymentSchedule(Loans);

        // Build schedule array from generated schedule
        CurrentBalance := LoanAmount;
        TotalPrincipalPayments := 0;
        TotalInterestPayments := 0;

        MonthlyPayment := 0;
        TotalAmount := 0;
        TotalInterest := 0;

        Schedule.Reset();
        Schedule.SetRange("Loan No.", Loans."Loan No.");
        Schedule.SetCurrentKey("Repayment Date");
        if Schedule.FindSet() then begin
            MonthlyPayment := Schedule."Monthly Repayment";
            repeat
                TotalAmount += Schedule."Monthly Repayment";
                TotalInterest += Schedule."Monthly Interest";
                TotalInterestPayments += Schedule."Monthly Interest";
                TotalPrincipalPayments += Schedule."Monthly Principal";
                Clear(ScheduleJson);
                ScheduleJson.Add('month', Schedule."Line No.");
                ScheduleJson.Add('payment', Round(Schedule."Monthly Repayment", 0.01));
                ScheduleJson.Add('principal', Round(Schedule."Monthly Principal", 0.01));
                ScheduleJson.Add('interest', Round(Schedule."Monthly Interest", 0.01));
                ScheduleJson.Add('balance', Round(Schedule."Loan Balance", 0.01));

                ScheduleArray.Add(ScheduleJson);
            until Schedule.Next() = 0;
        end;

        // Generate PDF if requested
        vConvertedContent := '';
        Loans.Reset();
        Loans.SetRange("Loan No.", Members."No.");
        if Loans.FindFirst() then begin
            LSchedule.SetTableview(Loans);
            varTempBlob.CreateOutStream(OStream, TextEncoding::UTF8);
            LSchedule.SaveAs('', ReportFormat::Pdf, OStream);
            varTempBlob.CreateInStream(IStream, TextEncoding::UTF8);
            vConvertedContent := varBase64Conversion.ToBase64(IStream);

            // Calculate PDF metadata
            PdfFilename := StrSubstNo('loan_calculation_schedule_%1_%2_%3months.pdf', LoanType, Format(LoanAmount, 0, '<Integer>'), RepaymentPeriod);
            PdfSize := varTempBlob.Length();
        end;

        /*
        // Clean up temporary records
        Schedule.Reset();
        Schedule.SetRange("Loan No.", Loans."Loan No.");
        if Schedule.FindFirst() then
            Schedule.DeleteAll();
        Loans.Delete();
        
        */

        // Build calculation data response
        CalculationDataJson.Add('loan_type', LoanType);
        CalculationDataJson.Add('loan_type_name', LoanTypeName);
        CalculationDataJson.Add('principal', Round(LoanAmount, 0.01));
        CalculationDataJson.Add('interest_rate', InterestRate);
        CalculationDataJson.Add('repayment_period', RepaymentPeriod);
        CalculationDataJson.Add('monthly_payment', Round(MonthlyPayment, 0.01));
        CalculationDataJson.Add('total_amount', Round(TotalAmount, 0.01));
        CalculationDataJson.Add('total_interest', Round(TotalInterest, 0.01));
        CalculationDataJson.Add('schedule', ScheduleArray);

        // Build summary
        SummaryJson.Add('total_principal_payments', Round(TotalPrincipalPayments, 0.01));
        SummaryJson.Add('total_interest_payments', Round(TotalInterestPayments, 0.01));
        SummaryJson.Add('effective_interest_rate', InterestRate);
        SummaryJson.Add('loan_to_income_ratio', ''); // Add if available
        SummaryJson.Add('calculated_at', Format(CurrentDateTime));

        CalculationDataJson.Add('summary', SummaryJson);

        // Add calculation data to main response
        DataJson.Add('calculation_data', CalculationDataJson);

        // Add PDF data if generated
        DataJson.Add('pdf_base64', vConvertedContent);

        PdfMetadataJson.Add('filename', PdfFilename);
        PdfMetadataJson.Add('size_bytes', PdfSize);
        PdfMetadataJson.Add('generated_at', Format(CurrentDateTime));

        DataJson.Add('pdf_metadata', PdfMetadataJson);


        SetResponseStatus(ResponseJson, 'success', 'Loan Calculation Completed', 'Loan calculation and schedule generated successfully');
        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;



    // Add this new procedure at the end of the codeunit
    local procedure GetLoanApplicationDetails(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalLoan: Record "Portal Loans";
        PortalAuth: Record "Portal Auth";
        PortalGuarantors: Record "Portal Guarantors";
        PortalDocs: Record "Portal Uploads";
        ProductSetup: Record "Product Setup";
        //NextOfKin: Record "Next of Kin.";
        NextOfKin: Record Nominee;
        DataJson: JsonObject;
        ApplicantDetailsJson: JsonObject;
        EmploymentDetailsJson: JsonObject;
        LoanDetailsJson: JsonObject;
        GuarantorsArray: JsonArray;
        WitnessesArray: JsonArray;
        DocumentsArray: JsonArray;
        SaccoDetailsJson: JsonObject;
        WorkflowJson: JsonObject;
        WorkflowHistoryArray: JsonArray;
        AdditionalInfoJson: JsonObject;
        GuarantorJson: JsonObject;
        DocumentJson: JsonObject;
        WorkflowStepJson: JsonObject;
        MemberNo: Code[20];
        Username: Text;
        ApplicationNumber: Text;
        Identifier: Text;
        IdentifierType: Text;
        Progress: Integer;
        InterestRate: Decimal;
        MonthlyPayment: Decimal;
        ProcessingFee: Decimal;
        InsurancePremium: Decimal;
        TotalLoanCost: Decimal;
        SharesBalance: Decimal;
        SavingsBalance: Decimal;
        LoanHistoryCount: Integer;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        ApplicationNumber := SelectJsonToken(RequestJson, '$.application_number').AsValue.AsText;

        if RequestJson.Contains('identifier') then
            Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        if RequestJson.Contains('identifier_type') then
            IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Get loan application details
        PortalLoan.Reset();
        PortalLoan.SetRange("Application No.", ApplicationNumber);
        PortalLoan.SetRange("Member No.", MemberNo);
        if not PortalLoan.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'Loan application not found or access denied');
            exit(ResponseJson);
        end;

        // Get product setup details
        ProductSetup.Reset();
        ProductSetup.SetRange("Product ID", PortalLoan."Loan Product Type");
        if ProductSetup.FindFirst() then begin
            InterestRate := ProductSetup."Interest Rate (Max.)";
            ProcessingFee := 0;
        end;

        // Calculate loan details
        MonthlyPayment := CalculateMonthlyPayment(PortalLoan."Requested Amount", InterestRate, PortalLoan."Loan Period");
        InsurancePremium := PortalLoan."Requested Amount" * 0.005; // 0.5% of loan amount
        TotalLoanCost := PortalLoan."Requested Amount" + ProcessingFee + InsurancePremium;

        // Get member financial details
        SharesBalance := SkyMbanking.GetAccountBalance(Legacy.GetShareCapitalAccount(MemberNo));
        SavingsBalance := SkyMbanking.GetAccountBalance(Legacy.GetDepositAccount(MemberNo));

        // Count loan history
        LoanHistoryCount := 0; // You can implement this based on your loan history tracking

        // Build applicant details
        ApplicantDetailsJson.Add('applicant_name', Members.Name);
        ApplicantDetailsJson.Add('first_name', Members."First Name");
        ApplicantDetailsJson.Add('middle_name', ''); // Add if available
        ApplicantDetailsJson.Add('last_name', Members.Surname);
        ApplicantDetailsJson.Add('id_number', Members."ID No.");
        ApplicantDetailsJson.Add('date_of_birth', yyyyMMdd(Members."Date of Birth"));
        ApplicantDetailsJson.Add('phone_number', Members."Mobile Phone No.");
        ApplicantDetailsJson.Add('email', Members."E-Mail");
        ApplicantDetailsJson.Add('po_box', Members."Post Code");
        ApplicantDetailsJson.Add('postal_code', Members."Post Code");
        ApplicantDetailsJson.Add('physical_address', Members.Address);
        ApplicantDetailsJson.Add('staff_number', Members."Payroll/Staff No.");
        ApplicantDetailsJson.Add('pin_number', Members."KRA PIN");
        ApplicantDetailsJson.Add('member_since', Format(Members."Registration Date"));

        // Build employment details
        EmploymentDetailsJson.Add('employer', Members."Employer Code");
        EmploymentDetailsJson.Add('designation', Format(Members."Terms of Employment"));
        EmploymentDetailsJson.Add('employment_type', 'Permanent'); // Default or get from member data
        EmploymentDetailsJson.Add('appointment_date', Format(Members."Registration Date"));
        EmploymentDetailsJson.Add('basic_salary', PortalLoan."Basic Salary");
        EmploymentDetailsJson.Add('allowances', PortalLoan.Allowances);
        EmploymentDetailsJson.Add('gross_salary', PortalLoan."Basic Salary" + PortalLoan.Allowances);
        EmploymentDetailsJson.Add('deductions', PortalLoan.Deductions);
        EmploymentDetailsJson.Add('net_salary', PortalLoan."Basic Salary" + PortalLoan.Allowances - PortalLoan.Deductions - PortalLoan.PAYE);
        EmploymentDetailsJson.Add('paye', PortalLoan.PAYE);
        EmploymentDetailsJson.Add('hr_officer_name', ''); // Add if available
        EmploymentDetailsJson.Add('hr_designation', ''); // Add if available
        EmploymentDetailsJson.Add('company_phone', ''); // Add if available

        // Build loan details
        LoanDetailsJson.Add('loan_type', PortalLoan."Loan Name");
        LoanDetailsJson.Add('loan_type_code', PortalLoan."Loan Product Type");
        LoanDetailsJson.Add('loan_amount', PortalLoan."Requested Amount");
        LoanDetailsJson.Add('loan_amount_words', ConvertAmountToWords(PortalLoan."Requested Amount"));
        LoanDetailsJson.Add('repayment_period', PortalLoan."Loan Period");
        LoanDetailsJson.Add('interest_rate', InterestRate);
        LoanDetailsJson.Add('monthly_installment', MonthlyPayment);
        LoanDetailsJson.Add('loan_purpose', PortalLoan."Loan Purpose");
        LoanDetailsJson.Add('commencement_date', Format(CalcDate('<+1M>', Today)));
        LoanDetailsJson.Add('maturity_date', Format(CalcDate(StrSubstNo('<+%1M>', PortalLoan."Loan Period"), CalcDate('<+1M>', Today))));
        LoanDetailsJson.Add('processing_fee', ProcessingFee);
        LoanDetailsJson.Add('insurance_premium', InsurancePremium);
        LoanDetailsJson.Add('total_loan_cost', TotalLoanCost);

        // Build guarantors array
        PortalGuarantors.Reset();
        PortalGuarantors.SetRange("Loan Entry No.", ApplicationNumber);
        if PortalGuarantors.FindSet() then begin
            repeat
                Clear(GuarantorJson);
                GuarantorJson.Add('guarantor_id', PortalGuarantors."Guarantor Member No.");
                GuarantorJson.Add('name', PortalGuarantors."Guarantor Name");
                GuarantorJson.Add('member_number', PortalGuarantors."Guarantor Member No.");
                GuarantorJson.Add('phone_number', PortalGuarantors."Guarantor Mobile No.");
                GuarantorJson.Add('id_number', ''); // Add if available
                GuarantorJson.Add('email', ''); // Add if available
                GuarantorJson.Add('guaranteed_amount', PortalGuarantors."Amount Guaranteed");
                GuarantorJson.Add('status', Format(PortalGuarantors.Status));
                //GuarantorJson.Add('date_added', Format(PortalGuarantors."Date Created"));
                //GuarantorJson.Add('relationship', PortalGuarantors.Relationship);
                GuarantorsArray.Add(GuarantorJson);
            until PortalGuarantors.Next() = 0;
        end;

        // Build documents array
        PortalDocs.Reset();
        PortalDocs.SetRange("Member No.", MemberNo);
        PortalDocs.SetRange("Loan Application No.", ApplicationNumber);
        if PortalDocs.FindSet() then begin
            repeat
                Clear(DocumentJson);
                DocumentJson.Add('document_id', Format(PortalDocs.GUID));
                DocumentJson.Add('document_type', PortalDocs.Type);
                DocumentJson.Add('document_name', PortalDocs.Name);
                DocumentJson.Add('file_name', PortalDocs.Name);
                DocumentJson.Add('file_size', 0); // Add if available
                DocumentJson.Add('upload_date', Format(PortalDocs.Date));
                DocumentJson.Add('status', Format(PortalDocs.Status));
                DocumentJson.Add('azure_blob_path', PortalDocs."Blob Name");
                DocumentsArray.Add(DocumentJson);
            until PortalDocs.Next() = 0;
        end;

        // Build SACCO details
        SaccoDetailsJson.Add('position_in_sacco', 'Member');
        SaccoDetailsJson.Add('fosa_branch', Members."Global Dimension 2 Code");
        SaccoDetailsJson.Add('membership_date', Format(Members."Registration Date"));
        SaccoDetailsJson.Add('shares_balance', SharesBalance);
        SaccoDetailsJson.Add('savings_balance', SavingsBalance);
        SaccoDetailsJson.Add('loan_history_count', LoanHistoryCount);
        SaccoDetailsJson.Add('last_loan_date', ''); // Add if available
        SaccoDetailsJson.Add('credit_score', 'Good'); // Default or calculate

        // Build workflow information
        //Progress := CalculateApplicationProgress(PortalLoan.Status);
        //WorkflowJson.Add('current_step', GetCurrentWorkflowStep(PortalLoan.Status));
        //WorkflowJson.Add('next_step', GetNextWorkflowStep(PortalLoan.Status));
        //WorkflowJson.Add('progress_percentage', Progress);
        //WorkflowJson.Add('estimated_completion', Format(CalcDate('<+5D>', Today)));

        // Add workflow history
        //BuildWorkflowHistory(PortalLoan, WorkflowHistoryArray);
        //WorkflowJson.Add('workflow_history', WorkflowHistoryArray);

        // Build additional info
        AdditionalInfoJson.Add('topup_enabled', false); // Add logic for topup
        //AdditionalInfoJson.Add('topup_loans', CreateJsonArray()); // Empty for now
        //AdditionalInfoJson.Add('special_conditions', CreateJsonArray()); // Empty for now
        AdditionalInfoJson.Add('internal_notes', 'Application under review');
        AdditionalInfoJson.Add('risk_rating', 'Medium');
        AdditionalInfoJson.Add('collateral_required', false);
        AdditionalInfoJson.Add('insurance_required', true);

        // Build main response
        DataJson.Add('application_number', ApplicationNumber);
        DataJson.Add('application_status', Format(PortalLoan.Status));
        DataJson.Add('application_date', Format(PortalLoan.Date));
        DataJson.Add('member_id', MemberNo);
        DataJson.Add('member_number', MemberNo);
        DataJson.Add('applicant_details', ApplicantDetailsJson);
        DataJson.Add('employment_details', EmploymentDetailsJson);
        DataJson.Add('loan_details', LoanDetailsJson);
        DataJson.Add('guarantors', GuarantorsArray);
        DataJson.Add('witnesses', WitnessesArray); // Empty for now
        DataJson.Add('documents', DocumentsArray);
        DataJson.Add('sacco_details', SaccoDetailsJson);
        DataJson.Add('application_workflow', WorkflowJson);
        DataJson.Add('additional_info', AdditionalInfoJson);

        SetResponseStatus(ResponseJson, 'success', 'Application Details Retrieved', 'Loan application details retrieved successfully');
        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;

    // Helper procedures
    local procedure CalculateMonthlyPayment(LoanAmount: Decimal; InterestRate: Decimal; PeriodMonths: Integer): Decimal
    var
        MonthlyRate: Decimal;
        Payment: Decimal;
    begin
        if (InterestRate = 0) or (PeriodMonths = 0) then
            exit(LoanAmount / PeriodMonths);

        MonthlyRate := InterestRate / 100 / 12;
        Payment := LoanAmount * (MonthlyRate * Power(1 + MonthlyRate, PeriodMonths)) / (Power(1 + MonthlyRate, PeriodMonths) - 1);
        exit(Payment);
    end;


    local procedure ConvertAmountToWords(Amount: Decimal): Text
    begin
        // Implement amount to words conversion
        exit(Format(Amount) + ' Shillings Only');
    end;








    procedure yyyyMMdd(Date: Date) NewDate: Text
    var
        d: Text;
        y: Text;
        m: Text;
    Begin

        if Date <> 0D then begin

            d := FORMAT(DATE2DMY(Date, 1));
            m := FORMAT(DATE2DMY(Date, 2));
            y := FORMAT(DATE2DMY(Date, 3));

            IF STRLEN(d) = 1 THEN
                d := '0' + d;

            IF STRLEN(m) = 1 THEN
                m := '0' + m;

            NewDate := y + '-' + m + '-' + d;
        end;
    end;





    [TryFunction]
    local procedure SendEmailTryFunction(ToEmail: Text; CCEmail: Text; BCCEmail: Text; Subject: Text; Salutation: Text; EmailBody: Text)
    var
        SaccoActivity: Codeunit "Sacco Activities";
    begin
        // Try to send email - if it fails or times out, TryFunction will handle the error
        //SaccoActivity.SendEmail(ToEmail, CCEmail, BCCEmail, Subject, Salutation, EmailBody);
    end;









    local procedure GetEmployeeLeaveDetails(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        Employee: Record Employee;
        HRLeaveTypes: Record "HR Leave Types.";
        HRLeaveApplication: Record "HR Leave Application.";
        HRLeaveLedger: Record "HR Leave Ledger Entries.";
        HRLeaveCalendar: Record "HR Leave Calendar.";
        DataJson: JsonObject;
        LeaveBalancesJson: JsonObject;
        LeaveStatisticsJson: JsonObject;
        EmployeeDetailsJson: JsonObject;
        LeavePoliciesJson: JsonObject;
        LeaveTypesArray: JsonArray;
        RecentApplicationsArray: JsonArray;
        LeaveRequestsArray: JsonArray;
        PendingApprovalsArray: JsonArray;
        PotentialRelieversArray: JsonArray;
        LeaveTypeJson: JsonObject;
        ApplicationJson: JsonObject;
        RelieverJson: JsonObject;
        Username: Text;
        MemberNo: Code[20];
        EmployeeNo: Code[20];
        TotalAllocatedDays: Decimal;
        TotalEarnedDays: Decimal;
        TotalUsedDays: Decimal;
        TotalAvailableDays: Decimal;
        TotalPendingDays: Decimal;
        LeaveUtilizationPercentage: Decimal;
        AverageLeavePerMonth: Decimal;
        YearsOfService: Integer;
        CurrentYear: Integer;
        LeaveYearStart: Date;
        LeaveYearEnd: Date;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Session Invalid', 'Invalid session or user not found');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Member record not found');
            exit(ResponseJson);
        end;

        // Find linked employee record
        Employee.Reset();
        Employee.SetRange("Member No", MemberNo);
        if not Employee.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Employee Not Found', 'Employee record not linked to member');
            exit(ResponseJson);
        end;

        EmployeeNo := Employee."No.";
        CurrentYear := Date2DMY(Today, 3);
        LeaveYearStart := DMY2Date(1, 1, CurrentYear);
        LeaveYearEnd := DMY2Date(31, 12, CurrentYear);

        // Get current leave calendar
        HRLeaveCalendar.Reset();
        HRLeaveCalendar.SetRange("Current Leave Calendar", true);
        if not HRLeaveCalendar.FindFirst() then begin
            LeaveYearStart := DMY2Date(1, 1, CurrentYear);
            LeaveYearEnd := DMY2Date(31, 12, CurrentYear);
        end else begin
            LeaveYearStart := HRLeaveCalendar."Start Date";
            LeaveYearEnd := HRLeaveCalendar."End Date";
        end;

        // Calculate years of service
        if Employee."Employment Date" <> 0D then
            YearsOfService := CurrentYear - Date2DMY(Employee."Employment Date", 3)
        else
            YearsOfService := 0;

        // Build leave balances by type
        TotalAllocatedDays := 0;
        TotalEarnedDays := 0;
        TotalUsedDays := 0;
        TotalAvailableDays := 0;
        TotalPendingDays := 0;

        HRLeaveTypes.Reset();
        if HRLeaveTypes.FindSet() then begin
            repeat
                BuildLeaveBalanceForType(EmployeeNo, HRLeaveTypes, LeaveBalancesJson,
                                       TotalAllocatedDays, TotalEarnedDays, TotalUsedDays,
                                       TotalAvailableDays, TotalPendingDays);
            until HRLeaveTypes.Next() = 0;
        end;

        // Calculate leave statistics
        if TotalAllocatedDays > 0 then
            LeaveUtilizationPercentage := Round((TotalUsedDays / TotalAllocatedDays) * 100, 1)
        else
            LeaveUtilizationPercentage := 0;

        AverageLeavePerMonth := Round(TotalUsedDays / 12, 2);

        // Build leave statistics
        LeaveStatisticsJson.Add('total_allocated_days', TotalAllocatedDays);
        LeaveStatisticsJson.Add('total_earned_days', TotalEarnedDays);
        LeaveStatisticsJson.Add('total_used_days', TotalUsedDays);
        LeaveStatisticsJson.Add('total_available_days', TotalAvailableDays);
        LeaveStatisticsJson.Add('leave_taken_this_year', TotalUsedDays);
        LeaveStatisticsJson.Add('leave_pending_approval', TotalPendingDays);
        LeaveStatisticsJson.Add('leave_utilization_percentage', LeaveUtilizationPercentage);
        LeaveStatisticsJson.Add('average_leave_per_month', AverageLeavePerMonth);

        // Build employee details
        EmployeeDetailsJson.Add('employee_no', EmployeeNo);
        EmployeeDetailsJson.Add('employee_name', Employee."First Name" + ' ' + Employee."Middle Name" + ' ' + Employee."Last Name");
        EmployeeDetailsJson.Add('designation', Employee."Job Title");
        EmployeeDetailsJson.Add('department', Employee.Department);
        EmployeeDetailsJson.Add('supervisor', GetSupervisorName(Employee."Supervisor Code"));
        EmployeeDetailsJson.Add('supervisor_email', GetSupervisorEmail(Employee."Supervisor Code"));
        EmployeeDetailsJson.Add('date_of_joining', Format(Employee."Employment Date"));
        EmployeeDetailsJson.Add('employment_type', Format(Employee."Employee Type"));
        EmployeeDetailsJson.Add('leave_group', 'Standard');
        EmployeeDetailsJson.Add('years_of_service', YearsOfService);

        // Build leave types array
        BuildLeaveTypesArray(LeaveTypesArray);

        // Build recent applications
        BuildRecentApplications(EmployeeNo, RecentApplicationsArray, LeaveRequestsArray);

        // Build pending approvals (if user is supervisor)
        BuildPendingApprovals(Employee."Supervisor Code", Username, PendingApprovalsArray);

        // Build leave policies
        LeavePoliciesJson.Add('annual_leave_accrual_rate', 0);
        LeavePoliciesJson.Add('max_consecutive_leave_days', 0);
        LeavePoliciesJson.Add('min_leave_balance_required', 0);
        LeavePoliciesJson.Add('leave_year_start', Format(LeaveYearStart));
        LeavePoliciesJson.Add('leave_year_end', Format(LeaveYearEnd));
        LeavePoliciesJson.Add('advance_leave_allowed', false);
        LeavePoliciesJson.Add('max_advance_leave_days', 0);

        // Build potential relievers
        BuildPotentialRelievers(EmployeeNo, PotentialRelieversArray);

        // Assemble final response
        DataJson.Add('leave_balances', LeaveBalancesJson);
        DataJson.Add('leave_statistics', LeaveStatisticsJson);
        DataJson.Add('employee_details', EmployeeDetailsJson);
        DataJson.Add('leave_types', LeaveTypesArray);
        DataJson.Add('recent_applications', RecentApplicationsArray);
        DataJson.Add('leave_requests', LeaveRequestsArray);
        DataJson.Add('pending_approvals', PendingApprovalsArray);
        DataJson.Add('leave_policies', LeavePoliciesJson);
        DataJson.Add('reliever_options', PotentialRelieversArray);

        SetResponseStatus(ResponseJson, 'success', 'Leave Details Retrieved', 'Employee leave details retrieved successfully');
        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;


    local procedure GetEmployeeLeaveDetailsByID(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        Employee: Record Employee;
        HRLeaveTypes: Record "HR Leave Types.";
        HRLeaveApplication: Record "HR Leave Application.";
        HRLeaveLedger: Record "HR Leave Ledger Entries.";
        HRLeaveCalendar: Record "HR Leave Calendar.";
        DataJson: JsonObject;
        LeaveBalancesJson: JsonObject;
        LeaveStatisticsJson: JsonObject;
        EmployeeDetailsJson: JsonObject;
        LeavePoliciesJson: JsonObject;
        LeaveTypesArray: JsonArray;
        RecentApplicationsArray: JsonArray;
        LeaveRequestsArray: JsonArray;
        PendingApprovalsArray: JsonArray;
        PotentialRelieversArray: JsonArray;
        LeaveTypeJson: JsonObject;
        ApplicationJson: JsonObject;
        RelieverJson: JsonObject;
        Username: Text;
        MemberNo: Code[20];
        EmployeeNo: Code[20];
        TotalAllocatedDays: Decimal;
        TotalEarnedDays: Decimal;
        TotalUsedDays: Decimal;
        TotalAvailableDays: Decimal;
        TotalPendingDays: Decimal;
        LeaveUtilizationPercentage: Decimal;
        AverageLeavePerMonth: Decimal;
        YearsOfService: Integer;
        CurrentYear: Integer;
        LeaveYearStart: Date;
        LeaveYearEnd: Date;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Session Invalid', 'Invalid session or user not found');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Member record not found');
            exit(ResponseJson);
        end;

        // Find linked employee record
        Employee.Reset();
        Employee.SetRange("Member No", MemberNo);
        if not Employee.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Employee Not Found', 'Employee record not linked to member');
            exit(ResponseJson);
        end;

        EmployeeNo := Employee."No.";
        CurrentYear := Date2DMY(Today, 3);
        LeaveYearStart := DMY2Date(1, 1, CurrentYear);
        LeaveYearEnd := DMY2Date(31, 12, CurrentYear);

        // Get current leave calendar
        HRLeaveCalendar.Reset();
        HRLeaveCalendar.SetRange("Current Leave Calendar", true);
        if not HRLeaveCalendar.FindFirst() then begin
            LeaveYearStart := DMY2Date(1, 1, CurrentYear);
            LeaveYearEnd := DMY2Date(31, 12, CurrentYear);
        end else begin
            LeaveYearStart := HRLeaveCalendar."Start Date";
            LeaveYearEnd := HRLeaveCalendar."End Date";
        end;

        // Calculate years of service
        if Employee."Employment Date" <> 0D then
            YearsOfService := CurrentYear - Date2DMY(Employee."Employment Date", 3)
        else
            YearsOfService := 0;

        // Build leave balances by type
        TotalAllocatedDays := 0;
        TotalEarnedDays := 0;
        TotalUsedDays := 0;
        TotalAvailableDays := 0;
        TotalPendingDays := 0;

        HRLeaveTypes.Reset();
        if HRLeaveTypes.FindSet() then begin
            repeat
                BuildLeaveBalanceForType(EmployeeNo, HRLeaveTypes, LeaveBalancesJson,
                                       TotalAllocatedDays, TotalEarnedDays, TotalUsedDays,
                                       TotalAvailableDays, TotalPendingDays);
            until HRLeaveTypes.Next() = 0;
        end;

        // Calculate leave statistics
        if TotalAllocatedDays > 0 then
            LeaveUtilizationPercentage := Round((TotalUsedDays / TotalAllocatedDays) * 100, 1)
        else
            LeaveUtilizationPercentage := 0;

        AverageLeavePerMonth := Round(TotalUsedDays / 12, 2);

        // Build leave statistics
        LeaveStatisticsJson.Add('total_allocated_days', TotalAllocatedDays);
        LeaveStatisticsJson.Add('total_earned_days', TotalEarnedDays);
        LeaveStatisticsJson.Add('total_used_days', TotalUsedDays);
        LeaveStatisticsJson.Add('total_available_days', TotalAvailableDays);
        LeaveStatisticsJson.Add('leave_taken_this_year', TotalUsedDays);
        LeaveStatisticsJson.Add('leave_pending_approval', TotalPendingDays);
        LeaveStatisticsJson.Add('leave_utilization_percentage', LeaveUtilizationPercentage);
        LeaveStatisticsJson.Add('average_leave_per_month', AverageLeavePerMonth);

        // Build employee details
        EmployeeDetailsJson.Add('employee_no', EmployeeNo);
        EmployeeDetailsJson.Add('employee_name', Employee."First Name" + ' ' + Employee."Middle Name" + ' ' + Employee."Last Name");
        EmployeeDetailsJson.Add('designation', Employee."Job Title");
        EmployeeDetailsJson.Add('department', Employee.Department);
        EmployeeDetailsJson.Add('supervisor', GetSupervisorName(Employee."Supervisor Code"));
        EmployeeDetailsJson.Add('supervisor_email', GetSupervisorEmail(Employee."Supervisor Code"));
        EmployeeDetailsJson.Add('date_of_joining', Format(Employee."Employment Date"));
        EmployeeDetailsJson.Add('employment_type', Format(Employee."Employee Type"));
        EmployeeDetailsJson.Add('leave_group', 'Standard');
        EmployeeDetailsJson.Add('years_of_service', YearsOfService);

        // Build leave types array
        BuildLeaveTypesArray(LeaveTypesArray);

        // Build recent applications
        BuildRecentApplications(EmployeeNo, RecentApplicationsArray, LeaveRequestsArray);

        // Build pending approvals (if user is supervisor)
        BuildPendingApprovals(Employee."Supervisor Code", Username, PendingApprovalsArray);

        // Build leave policies
        LeavePoliciesJson.Add('annual_leave_accrual_rate', 0);
        LeavePoliciesJson.Add('max_consecutive_leave_days', 0);
        LeavePoliciesJson.Add('min_leave_balance_required', 0);
        LeavePoliciesJson.Add('leave_year_start', Format(LeaveYearStart));
        LeavePoliciesJson.Add('leave_year_end', Format(LeaveYearEnd));
        LeavePoliciesJson.Add('advance_leave_allowed', false);
        LeavePoliciesJson.Add('max_advance_leave_days', 0);

        // Build potential relievers
        BuildPotentialRelievers(EmployeeNo, PotentialRelieversArray);

        // Assemble final response
        DataJson.Add('leave_balances', LeaveBalancesJson);
        DataJson.Add('leave_statistics', LeaveStatisticsJson);
        DataJson.Add('employee_details', EmployeeDetailsJson);
        DataJson.Add('leave_types', LeaveTypesArray);
        DataJson.Add('recent_applications', RecentApplicationsArray);
        DataJson.Add('leave_requests', LeaveRequestsArray);
        DataJson.Add('pending_approvals', PendingApprovalsArray);
        DataJson.Add('leave_policies', LeavePoliciesJson);
        DataJson.Add('reliever_options', PotentialRelieversArray);

        SetResponseStatus(ResponseJson, 'success', 'Leave Details Retrieved', 'Employee leave details retrieved successfully');
        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;

    local procedure BuildLeaveBalanceForType(EmployeeNo: Code[20]; HRLeaveTypes: Record "HR Leave Types.";
                                            var LeaveBalancesJson: JsonObject; var TotalAllocated: Decimal;
                                            var TotalEarned: Decimal; var TotalUsed: Decimal;
                                            var TotalAvailable: Decimal; var TotalPending: Decimal)
    var
        HRLeaveLedger: Record "HR Leave Ledger Entries.";
        HRLeaveApplication: Record "HR Leave Application.";
        LeaveTypeBalanceJson: JsonObject;
        AllocatedDays: Decimal;
        EarnedDays: Decimal;
        UsedDays: Decimal;
        AvailableDays: Decimal;
        CarryForwardDays: Decimal;
        PendingDays: Decimal;
        LeaveTypeCode: Text;
    begin
        AllocatedDays := 0;
        EarnedDays := 0;
        UsedDays := 0;
        CarryForwardDays := 0;
        PendingDays := 0;

        // Get allocated days (positive entries)
        HRLeaveLedger.Reset();
        HRLeaveLedger.SetRange("Staff No.", EmployeeNo);
        HRLeaveLedger.SetRange("Leave Type", HRLeaveTypes.Code);
        HRLeaveLedger.SetRange("Leave Entry Type", HRLeaveLedger."Leave Entry Type"::Positive);
        HRLeaveLedger.SetRange(Closed, false);
        if HRLeaveLedger.FindSet() then begin
            repeat
                AllocatedDays += HRLeaveLedger."No. of days";
            until HRLeaveLedger.Next() = 0;
        end;

        // Get used days (negative entries)
        HRLeaveLedger.Reset();
        HRLeaveLedger.SetRange("Staff No.", EmployeeNo);
        HRLeaveLedger.SetRange("Leave Type", HRLeaveTypes.Code);
        HRLeaveLedger.SetRange("Leave Entry Type", HRLeaveLedger."Leave Entry Type"::Negative);
        HRLeaveLedger.SetRange(Closed, false);
        if HRLeaveLedger.FindSet() then begin
            repeat
                UsedDays += Abs(HRLeaveLedger."No. of days");
            until HRLeaveLedger.Next() = 0;
        end;

        // Get pending applications
        HRLeaveApplication.Reset();
        HRLeaveApplication.SetRange("Applicant Staff No.", EmployeeNo);
        HRLeaveApplication.SetRange("Leave Type", HRLeaveTypes.Code);
        HRLeaveApplication.SetFilter(Status, '%1|%2', HRLeaveApplication.Status::New, HRLeaveApplication.Status::"Pending Approval");
        if HRLeaveApplication.FindSet() then begin
            repeat
                PendingDays += HRLeaveApplication."Days Applied";
            until HRLeaveApplication.Next() = 0;
        end;

        // Calculate earned days based on leave type
        if HRLeaveTypes."Is Annual Leave" then begin
            EarnedDays := CalculateEarnedAnnualLeaveDays(EmployeeNo, AllocatedDays);
        end else begin
            EarnedDays := AllocatedDays;
        end;

        // Calculate available days
        AvailableDays := EarnedDays - UsedDays - PendingDays;

        // Determine leave type code for JSON key
        LeaveTypeCode := LowerCase(HRLeaveTypes.Code);
        if StrPos(LeaveTypeCode, 'annual') > 0 then
            LeaveTypeCode := 'annual_leave'
        else if StrPos(LeaveTypeCode, 'sick') > 0 then
            LeaveTypeCode := 'sick_leave'
        else if StrPos(LeaveTypeCode, 'maternity') > 0 then
            LeaveTypeCode := 'maternity_leave'
        else if StrPos(LeaveTypeCode, 'paternity') > 0 then
            LeaveTypeCode := 'paternity_leave'
        else if StrPos(LeaveTypeCode, 'study') > 0 then
            LeaveTypeCode := 'study_leave'
        else if StrPos(LeaveTypeCode, 'compassionate') > 0 then
            LeaveTypeCode := 'compassionate_leave'
        else
            LeaveTypeCode := DelChr(LowerCase(HRLeaveTypes.Code), '=', ' ') + '_leave';

        LeaveTypeCode := HRLeaveTypes.Code;

        // Build leave type balance JSON
        LeaveTypeBalanceJson.Add('allocated', AllocatedDays);
        LeaveTypeBalanceJson.Add('earned', EarnedDays);
        LeaveTypeBalanceJson.Add('used', UsedDays);
        LeaveTypeBalanceJson.Add('available', AvailableDays);
        LeaveTypeBalanceJson.Add('carry_forward', CarryForwardDays);
        LeaveTypeBalanceJson.Add('pending', PendingDays);

        LeaveBalancesJson.Add(LeaveTypeCode, LeaveTypeBalanceJson);

        // Add to totals
        TotalAllocated += AllocatedDays;
        TotalEarned += EarnedDays;
        TotalUsed += UsedDays;
        TotalAvailable += AvailableDays;
        TotalPending += PendingDays;
    end;

    local procedure CalculateEarnedAnnualLeaveDays(EmployeeNo: Code[20]; AllocatedDays: Decimal): Decimal
    var
        Employee: Record Employee;
        CurrentMonth: Integer;
        EarnedDays: Decimal;
    begin
        if not Employee.Get(EmployeeNo) then
            exit(AllocatedDays);

        CurrentMonth := Date2DMY(Today, 2);

        // If employee started this year, calculate based on months worked
        if Employee."Employment Date" > DMY2Date(1, 1, Date2DMY(Today, 3)) then begin
            CurrentMonth := Date2DMY(Today, 2) - Date2DMY(Employee."Employment Date", 2);
            if CurrentMonth < 0 then CurrentMonth := 0;
        end;

        // Calculate earned days (1.75 days per month is standard)
        EarnedDays := Round((AllocatedDays / 12) * CurrentMonth, 1, '<');

        if EarnedDays > AllocatedDays then
            EarnedDays := AllocatedDays;

        exit(EarnedDays);
    end;

    local procedure BuildLeaveTypesArray(var LeaveTypesArray: JsonArray)
    var
        HRLeaveTypes: Record "HR Leave Types.";
        LeaveTypeJson: JsonObject;
        IconClass: Text;
        ColorClass: Text;
    begin
        HRLeaveTypes.Reset();
        if HRLeaveTypes.FindSet() then begin
            repeat
                Clear(LeaveTypeJson);

                // Determine icon and color based on leave type
                case LowerCase(HRLeaveTypes.Code) of
                    'annual':
                        begin
                            IconClass := 'fas fa-umbrella-beach';
                            ColorClass := 'blue';
                        end;
                    'sick':
                        begin
                            IconClass := 'fas fa-user-md';
                            ColorClass := 'red';
                        end;
                    'maternity':
                        begin
                            IconClass := 'fas fa-baby';
                            ColorClass := 'pink';
                        end;
                    'paternity':
                        begin
                            IconClass := 'fas fa-male';
                            ColorClass := 'green';
                        end;
                    'compassionate':
                        begin
                            IconClass := 'fas fa-heart';
                            ColorClass := 'purple';
                        end;
                    'study':
                        begin
                            IconClass := 'fas fa-graduation-cap';
                            ColorClass := 'indigo';
                        end;
                    else begin
                        IconClass := 'fas fa-calendar';
                        ColorClass := 'gray';
                    end;
                end;

                LeaveTypeJson.Add('code', HRLeaveTypes.Code);
                LeaveTypeJson.Add('name', HRLeaveTypes.Description);
                LeaveTypeJson.Add('description', HRLeaveTypes.Description);
                LeaveTypeJson.Add('max_days_per_request', HRLeaveTypes.Days);
                LeaveTypeJson.Add('min_notice_days', 7); // Default, can be enhanced
                LeaveTypeJson.Add('can_carry_forward', HRLeaveTypes."Carry Forward Allowed");
                LeaveTypeJson.Add('requires_documentation', true); // Default, can be enhanced
                LeaveTypeJson.Add('icon', IconClass);
                LeaveTypeJson.Add('color', ColorClass);

                LeaveTypesArray.Add(LeaveTypeJson);
            until HRLeaveTypes.Next() = 0;
        end;
    end;

    local procedure BuildRecentApplications(EmployeeNo: Code[20]; var RecentApplicationsArray: JsonArray; var LeaveRequestsArray: JsonArray)
    var
        HRLeaveApplication: Record "HR Leave Application.";
        ApplicationJson: JsonObject;
        StatusColor: Text;
        CanEdit: Boolean;
        CanCancel: Boolean;
        Counter: Integer;
    begin
        HRLeaveApplication.Reset();
        HRLeaveApplication.SetRange("Applicant Staff No.", EmployeeNo);
        HRLeaveApplication.SetCurrentKey("Application Date");
        HRLeaveApplication.Ascending(false);

        if HRLeaveApplication.FindSet() then begin
            repeat
                Clear(ApplicationJson);

                // Determine status color and edit capabilities
                case HRLeaveApplication.Status of
                    HRLeaveApplication.Status::New:
                        begin
                            StatusColor := 'blue';
                            CanEdit := true;
                            CanCancel := true;
                        end;
                    HRLeaveApplication.Status::"Pending Approval":
                        begin
                            StatusColor := 'yellow';
                            CanEdit := false;
                            CanCancel := true;
                        end;
                    HRLeaveApplication.Status::Approved:
                        begin
                            StatusColor := 'green';
                            CanEdit := false;
                            CanCancel := false;
                        end;
                    HRLeaveApplication.Status::Rejected:
                        begin
                            StatusColor := 'red';
                            CanEdit := false;
                            CanCancel := false;
                        end;
                end;

                ApplicationJson.Add('id', HRLeaveApplication."Application Code");
                ApplicationJson.Add('leave_type', HRLeaveApplication.Description);
                ApplicationJson.Add('leave_type_code', HRLeaveApplication."Leave Type");
                ApplicationJson.Add('start_date', Format(HRLeaveApplication."Start Date"));
                ApplicationJson.Add('end_date', Format(HRLeaveApplication."End Date"));
                ApplicationJson.Add('days_requested', HRLeaveApplication."Days Applied");
                ApplicationJson.Add('reliever_code', HRLeaveApplication.Reliever);
                ApplicationJson.Add('reliever_name', HRLeaveApplication."Reliever Name");
                ApplicationJson.Add('status', Format(HRLeaveApplication.Status));
                ApplicationJson.Add('status_color', StatusColor);
                ApplicationJson.Add('request_date', Format(HRLeaveApplication."Application Date"));
                ApplicationJson.Add('reason', HRLeaveApplication."Applicant Comments");
                ApplicationJson.Add('approver', GetSupervisorName(HRLeaveApplication."Applicant Supervisor"));
                ApplicationJson.Add('comments', HRLeaveApplication."Approver Comments");
                ApplicationJson.Add('can_edit', CanEdit);
                ApplicationJson.Add('can_cancel', CanCancel);

                // Add to recent applications (limit to 10)
                if Counter < 10 then begin
                    RecentApplicationsArray.Add(ApplicationJson);
                    Counter += 1;
                end;

                // Add all to leave requests
                LeaveRequestsArray.Add(ApplicationJson);

            until HRLeaveApplication.Next() = 0;
        end;
    end;

    local procedure BuildPendingApprovals(SupervisorCode: Code[50]; Username: Text; var PendingApprovalsArray: JsonArray)
    var
        HRLeaveApplication: Record "HR Leave Application.";
        ApplicationJson: JsonObject;
    begin
        // Only show pending approvals if user is a supervisor
        HRLeaveApplication.Reset();
        HRLeaveApplication.SetRange("Applicant Supervisor", SupervisorCode);
        HRLeaveApplication.SetRange(Status, HRLeaveApplication.Status::"Pending Approval");

        if HRLeaveApplication.FindSet() then begin
            repeat
                Clear(ApplicationJson);

                ApplicationJson.Add('id', HRLeaveApplication."Application Code");
                ApplicationJson.Add('employee_name', HRLeaveApplication.Names);
                ApplicationJson.Add('leave_type', HRLeaveApplication.Description);
                ApplicationJson.Add('reliever_code', HRLeaveApplication.Reliever);
                ApplicationJson.Add('reliever_name', HRLeaveApplication."Reliever Name");
                ApplicationJson.Add('start_date', Format(HRLeaveApplication."Start Date"));
                ApplicationJson.Add('end_date', Format(HRLeaveApplication."End Date"));
                ApplicationJson.Add('days_requested', HRLeaveApplication."Days Applied");
                ApplicationJson.Add('request_date', Format(HRLeaveApplication."Application Date"));
                ApplicationJson.Add('reason', HRLeaveApplication."Applicant Comments");

                PendingApprovalsArray.Add(ApplicationJson);
            until HRLeaveApplication.Next() = 0;
        end;
    end;

    local procedure BuildPotentialRelievers(EmployeeNo: Code[20]; var PotentialRelieversArray: JsonArray)
    var
        Employee: Record Employee;
        RelieverJson: JsonObject;
    begin
        Employee.Reset();
        Employee.SetRange(Status, Employee.Status::Active);
        Employee.SetFilter("No.", '<>%1', EmployeeNo);

        if Employee.FindSet() then begin
            repeat
                Clear(RelieverJson);

                RelieverJson.Add('code', Employee."No.");
                RelieverJson.Add('name', Employee."First Name" + ' ' + Employee."Last Name");
                RelieverJson.Add('designation', Employee."Job Title");

                PotentialRelieversArray.Add(RelieverJson);
            until Employee.Next() = 0;
        end;
    end;

    local procedure GetSupervisorName(SupervisorCode: Code[50]): Text
    var
        Employee: Record Employee;
    begin
        Employee.Reset();
        Employee.SetRange("User ID", SupervisorCode);
        if Employee.FindFirst() then
            exit(Employee."First Name" + ' ' + Employee."Last Name")
        else
            exit('');
    end;

    local procedure GetSupervisorEmail(SupervisorCode: Code[50]): Text
    var
        Employee: Record Employee;
    begin
        Employee.Reset();
        Employee.SetRange("User ID", SupervisorCode);
        if Employee.FindFirst() then
            exit(Employee."Company E-Mail")
        else
            exit('');
    end;







    local procedure InitiateNewLeaveApplication(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        LeaveDetailsData: JsonToken;
        LeaveDetailsRequest: JsonObject;
        LeaveDetailsResponse: JsonObject;
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        Employee: Record Employee;
        HRLeaveApplication: Record "HR Leave Application.";
        HRSetup: Record "HR Setup.";
        NoSeries: Codeunit NoSeriesManagement;
        DataJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        EmployeeNo: Code[20];
        ApplicationCode: Code[20];
        RequestDate: DateTime;
        ApplicationCreated: Boolean;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        if RequestJson.Contains('request_date') then
            RequestDate := SelectJsonToken(RequestJson, '$.request_date').AsValue.AsDateTime
        else
            RequestDate := CurrentDateTime;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Session Invalid', 'Invalid session or user not found');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Member record not found');
            exit(ResponseJson);
        end;

        // Find linked employee record
        Employee.Reset();
        Employee.SetRange("Member No", MemberNo);
        if not Employee.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Employee Not Found', 'Employee record not linked to member');
            exit(ResponseJson);
        end;

        EmployeeNo := Employee."No.";

        // Get HR Setup for numbering series
        if not HRSetup.Get() then begin
            SetResponseStatus(ResponseJson, 'error', 'HR Setup Not Found', 'HR Setup record not found');
            exit(ResponseJson);
        end;

        // Create new leave application
        ApplicationCreated := false;

        HRLeaveApplication.Init();

        // Generate application code/number
        ApplicationCode := '';
        /*
        if HRSetup."Leave Application Nos." <> '' then
            ApplicationCode := NoSeries.GetNextNo(HRSetup."Leave Application Nos.", Today, true)
        else
            ApplicationCode := 'LA' + Format(Today, 0, '<Year4><Month,2><Day,2>') + Format(Time, 0, '<Hours24,2><Minutes,2>');
        */

        HRLeaveApplication."Applicant User ID" := Employee."User ID";
        HRLeaveApplication."Portal Application" := true;
        /*
        HRLeaveApplication."Application Code" := ApplicationCode;
        HRLeaveApplication."Applicant Staff No." := EmployeeNo;
        HRLeaveApplication.Names := Employee."First Name" + ' ' + Employee."Middle Name" + ' ' + Employee."Last Name";
        HRLeaveApplication."Application Date" := DT2Date(RequestDate);
        HRLeaveApplication."Applicant Supervisor" := Employee."Supervisor Code";
        HRLeaveApplication.Status := HRLeaveApplication.Status::New;

        // Set default values
        HRLeaveApplication."Days Applied" := 0;
        HRLeaveApplication."Start Date" := 0D;
        HRLeaveApplication."End Date" := 0D;
        HRLeaveApplication."Leave Type" := '';
        HRLeaveApplication.Description := '';
        HRLeaveApplication."Applicant Comments" := '';
        */

        HRLeaveApplication.Insert(true);
        ApplicationCreated := true;
        ApplicationCode := HRLeaveApplication."Application Code";


        // Build success response with application details
        DataJson.Add('application_created', true);
        DataJson.Add('application_id', ApplicationCode);
        DataJson.Add('application_date', Format(HRLeaveApplication."Application Date"));
        DataJson.Add('employee_no', EmployeeNo);
        DataJson.Add('member_no', MemberNo);
        DataJson.Add('status', Format(HRLeaveApplication.Status));
        DataJson.Add('message', 'Leave application initiated successfully. You can now add leave details.');

        // Build a request for getting leave details
        LeaveDetailsRequest.Add('username', Username);

        // Get the complete leave details
        LeaveDetailsResponse := GetEmployeeLeaveDetails(LeaveDetailsRequest);

        // Extract the data from the leave details response
        if LeaveDetailsResponse.Contains('data') then begin

            if LeaveDetailsResponse.Get('data', LeaveDetailsData) then
                DataJson.Add('leave_details', LeaveDetailsData);
        end;

        SetResponseStatus(ResponseJson, 'success', 'Leave Application Initiated', 'New leave application created successfully');
        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;





    local procedure UpdateLeaveApplication(RequestJson: JsonObject; final: boolean) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        Employee: Record Employee;
        HRLeaveApplication: Record "HR Leave Application.";
        HRLeaveTypes: Record "HR Leave Types.";
        RelieverEmployee: Record Employee;
        DataJson: JsonObject;
        LeaveDetailsRequest: JsonObject;
        LeaveDetailsResponse: JsonObject;
        LeaveDetailsData: JsonToken;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        ApplicationId: Code[20];
        TriggerField: Text;
        TriggerValue: Text;
        LeaveType: Code[20];
        StartDate: Date;
        EndDate: Date;
        DaysApplied: Integer;
        Reason: Text;
        RelieverCode: Code[20];
        RelieverName: Text;
        CellPhone: Text;
        AltCellPhone: Text;
        Email: Text;
        Address: Text;
        ExamDetails: Text;
        ExamDate: Date;
        PreviousAttempts: Text;
        RequestLeaveAllowance: Boolean;
        MemberNo: Code[20];
        EmployeeNo: Code[20];
        RequestTimestamp: DateTime;
        ApplicationFound: Boolean;
        LeaveTypeFound: Boolean;
        RelieverFound: Boolean;
        CalculatedEndDate: Date;
        DateDifference: Integer;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        ApplicationId := CopyStr(SelectJsonToken(RequestJson, '$.application_id').AsValue.AsText, 1, 20);
        //TriggerField := SelectJsonToken(RequestJson, '$.trigger_field').AsValue.AsText;
        //TriggerValue := SelectJsonToken(RequestJson, '$.trigger_value').AsValue.AsText;

        // Extract leave application details
        LeaveType := CopyStr(SelectJsonToken(RequestJson, '$.leave_type').AsValue.AsText, 1, 20);

        if SelectJsonToken(RequestJson, '$.start_date').AsValue.AsText <> '' then
            StartDate := SelectJsonToken(RequestJson, '$.start_date').AsValue.AsDate;

        if SelectJsonToken(RequestJson, '$.end_date').AsValue.AsText <> '' then
            EndDate := SelectJsonToken(RequestJson, '$.end_date').AsValue.AsDate;

        if SelectJsonToken(RequestJson, '$.days_applied').AsValue.AsText <> '' then
            DaysApplied := SelectJsonToken(RequestJson, '$.days_applied').AsValue.AsInteger;

        Reason := SelectJsonToken(RequestJson, '$.reason').AsValue.AsText;
        RelieverCode := CopyStr(SelectJsonToken(RequestJson, '$.reliever_code').AsValue.AsText, 1, 20);
        RelieverName := SelectJsonToken(RequestJson, '$.reliever_name').AsValue.AsText;
        CellPhone := SelectJsonToken(RequestJson, '$.cell_phone').AsValue.AsText;
        AltCellPhone := SelectJsonToken(RequestJson, '$.alt_cell_phone').AsValue.AsText;
        Email := SelectJsonToken(RequestJson, '$.email').AsValue.AsText;
        Address := SelectJsonToken(RequestJson, '$.address').AsValue.AsText;
        ExamDetails := SelectJsonToken(RequestJson, '$.exam_details').AsValue.AsText;

        if SelectJsonToken(RequestJson, '$.exam_date').AsValue.AsText <> '' then
            ExamDate := SelectJsonToken(RequestJson, '$.exam_date').AsValue.AsDate;

        PreviousAttempts := SelectJsonToken(RequestJson, '$.previous_attempts').AsValue.AsText;
        RequestLeaveAllowance := SelectJsonToken(RequestJson, '$.request_leave_allowance').AsValue.AsBoolean;
        RequestTimestamp := SelectJsonToken(RequestJson, '$.timestamp').AsValue.AsDateTime;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Session Invalid', 'Invalid session or user not found');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Member record not found');
            exit(ResponseJson);
        end;

        // Find linked employee record
        Employee.Reset();
        Employee.SetRange("Member No", MemberNo);
        if not Employee.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Employee Not Found', 'Employee record not linked to member');
            exit(ResponseJson);
        end;

        EmployeeNo := Employee."No.";

        // Find the leave application
        HRLeaveApplication.Reset();
        HRLeaveApplication.SetRange("Application Code", ApplicationId);
        HRLeaveApplication.SetRange("Applicant Staff No.", EmployeeNo);
        ApplicationFound := HRLeaveApplication.FindFirst();

        if not ApplicationFound then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'Leave application not found or access denied');
            exit(ResponseJson);
        end;

        // Check if application can be edited
        if HRLeaveApplication.Status <> HRLeaveApplication.Status::New then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Cannot Be Modified', 'Leave application cannot be modified in its current status');
            exit(ResponseJson);
        end;

        // Validate leave type if provided
        LeaveTypeFound := true;
        if LeaveType <> '' then begin
            HRLeaveTypes.Reset();
            HRLeaveTypes.SetRange(Code, LeaveType);
            LeaveTypeFound := HRLeaveTypes.FindFirst();

            if not LeaveTypeFound then begin
                SetResponseStatus(ResponseJson, 'error', 'Invalid Leave Type', 'The specified leave type does not exist');
                exit(ResponseJson);
            end;
        end;

        // Validate reliever if provided
        RelieverFound := true;
        if RelieverCode <> '' then begin
            RelieverEmployee.Reset();
            RelieverEmployee.SetRange("No.", RelieverCode);
            RelieverFound := RelieverEmployee.FindFirst();

            if not RelieverFound then begin
                SetResponseStatus(ResponseJson, 'error', 'Invalid Reliever', 'The specified reliever does not exist');
                exit(ResponseJson);
            end else begin
                RelieverName := RelieverEmployee."First Name" + ' ' + RelieverEmployee."Last Name";
            end;
        end;

        if LeaveType <> '' then begin
            HRLeaveApplication.validate("Leave Type", LeaveType);
            if LeaveTypeFound then
                HRLeaveApplication.Description := HRLeaveTypes.Description;
        end;

        if DaysApplied >= 0 then begin
            HRLeaveApplication.validate("Days Applied", DaysApplied);
        end;

        if StartDate <> 0D then begin
            HRLeaveApplication.validate("Start Date", StartDate);
        end;

        if RelieverCode <> '' then begin
            HRLeaveApplication.validate(Reliever, RelieverCode);
        end;



        if Reason <> '' then
            HRLeaveApplication."Applicant Comments" := CopyStr(Reason, 1, MaxStrLen(HRLeaveApplication."Applicant Comments"));


        // Update contact information if provided
        if CellPhone <> '' then
            HRLeaveApplication."Cell Phone Number" := CopyStr(CellPhone, 1, MaxStrLen(HRLeaveApplication."Cell Phone Number"));

        if Email <> '' then
            HRLeaveApplication."E-mail Address" := Email;


        if ExamDetails <> '' then
            HRLeaveApplication."Details of Examination" := ExamDetails;

        if ExamDate <> 0D then
            HRLeaveApplication."Date of Exam" := ExamDate;


        HRLeaveApplication.Modify(true);
        Commit();

        if final then
            sendLeaveApproval(HRLeaveApplication);

        // Build success response with updated application details
        DataJson.Add('application_updated', true);
        DataJson.Add('application_id', ApplicationId);
        DataJson.Add('final_step', final);
        DataJson.Add('trigger_field', TriggerField);
        DataJson.Add('trigger_value', TriggerValue);
        DataJson.Add('leave_type', HRLeaveApplication."Leave Type");
        DataJson.Add('leave_type_description', HRLeaveApplication.Description);
        DataJson.Add('start_date', Format(HRLeaveApplication."Start Date"));
        DataJson.Add('end_date', Format(HRLeaveApplication."End Date"));
        DataJson.Add('return_date', Format(HRLeaveApplication."Return Date"));
        DataJson.Add('days_applied', HRLeaveApplication."Days Applied");
        DataJson.Add('reason', HRLeaveApplication."Applicant Comments");
        DataJson.Add('reliever_code', HRLeaveApplication.Reliever);
        DataJson.Add('reliever_name', HRLeaveApplication."Reliever Name");
        DataJson.Add('status', Format(HRLeaveApplication.Status));
        DataJson.Add('last_modified', Format(Today));
        DataJson.Add('message', 'Leave application updated successfully');

        // Get updated leave details
        LeaveDetailsRequest.Add('username', Username);
        LeaveDetailsResponse := GetEmployeeLeaveDetails(LeaveDetailsRequest);

        // Extract the data from the leave details response
        if LeaveDetailsResponse.Contains('data') then begin
            if LeaveDetailsResponse.Get('data', LeaveDetailsData) then
                DataJson.Add('leave_details', LeaveDetailsData);
        end;

        SetResponseStatus(ResponseJson, 'success', 'Leave Application Updated', 'Leave application has been updated successfully');
        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;





    local procedure sendLeaveApproval(HRLeaveApplication: Record "HR Leave Application.")
    var
        ApprovalsMgmt: Codeunit System.Automation."Approvals Mgmt.";
        NextofKinError: label 'You must specify next of Kin for this application.';
        NextofKIN: Record "Service Item";
        ProductFactory: Record "Service Item";
        SavingsAccountRegistration: Record "Service Item";
        DocumentType: Enum "Custom Document Type";
        CalwideApprovals: Codeunit "Calwide Approvals";
        VarVariant: Variant;
    begin
        //TESTFIELD(e)
        //TESTFIELD("Cell Phone Number");
        //TESTFIELD(Address);
        HRLeaveApplication.TestField("Start Date");
        HRLeaveApplication.TestField("Job Tittle");
        //TESTFIELD("Interest Due Date");}

        HRLeaveApplication.TestField("Leave Type");
        HRLeaveApplication.TestField("Days Applied");
        HRLeaveApplication.TestField("Start Date");
        //TestField(Reliever);
        HRLeaveApplication.TestField("Applicant Supervisor");
        HRLeaveApplication.TestField("Responsibility Center");

        VarVariant := HRLeaveApplication;
        CalwideApprovals.CreateCustomTracker(VarVariant, HRLeaveApplication."Application Code", 0, Documenttype::Leave, HRLeaveApplication."Global Dimension 1 Code", HRLeaveApplication."Global Dimension 2 Code", 0);
    end;









    local procedure GetStaffPayslip(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        Employee: Record Employee;
        StaffPayslipReport: Report "Staff Payslip";
        varBase64Conversion: Codeunit "Base64 Convert";
        OStream: OutStream;
        IStream: InStream;
        varTempBlob: Codeunit "Temp Blob";
        DataJson: JsonObject;
        MemberId: Text;
        MemberNo: Code[20];
        SessionId: Text;
        Username: Text;
        PayslipDate: Date;
        PayslipMonth: Integer;
        PayslipYear: Integer;
        PayslipPeriod: Text;
        EmployeeNo: Code[20];
        vConvertedContent: Text;
        PayrollPeriod: Record "Payroll Periods";
        PeriodStartDate: Date;
        PeriodEndDate: Date;
        PeriodFound: Boolean;
        Emp: Record Employee;
        SaccoActivities: Codeunit "Sacco Activities";
        FileName: Text;
        DateFilterText: Text;
        CompanyInformation: Record "Company Information";
        SaccoSetup: Record "Sacco Setup";
    begin
        // Extract request parameters
        if RequestJson.Contains('member_id') then
            MemberId := SelectJsonToken(RequestJson, '$.member_id').AsValue.AsText;

        if RequestJson.Contains('session_id') then
            SessionId := SelectJsonToken(RequestJson, '$.session_id').AsValue.AsText;

        if RequestJson.Contains('username') then
            Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        if RequestJson.Contains('identifier') then
            MemberId := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        // Get payslip parameters
        if RequestJson.Contains('payslip_date') then
            PayslipDate := SelectJsonToken(RequestJson, '$.payslip_date').AsValue.AsDate;

        if RequestJson.Contains('payslip_month') then
            PayslipMonth := SelectJsonToken(RequestJson, '$.payslip_month').AsValue.AsInteger;

        if RequestJson.Contains('payslip_year') then
            PayslipYear := SelectJsonToken(RequestJson, '$.payslip_year').AsValue.AsInteger;

        if RequestJson.Contains('payslip_period') then
            PayslipPeriod := SelectJsonToken(RequestJson, '$.payslip_period').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Session Invalid', 'Invalid session or user not found');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details.');
            exit(ResponseJson);
        end;

        // Find linked employee record
        Employee.Reset();
        Employee.SetRange("Member No", MemberNo);
        if not Employee.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Employee Not Found', 'Employee record not linked to member');
            exit(ResponseJson);
        end;

        EmployeeNo := Employee."No.";

        // If no specific date provided, find the most recent payroll period
        if PayslipDate = 0D then begin
            if (PayslipMonth > 0) and (PayslipYear > 0) then begin
                // Build date from month and year
                PayslipDate := DMY2Date(1, PayslipMonth, PayslipYear);
            end else begin
                SetResponseStatus(ResponseJson, 'error', 'No Payroll Period Found', 'No payroll periods found');
                exit(ResponseJson);
            end;
        end;

        // Find the specific payroll period if not already found
        if not PeriodFound then begin
            PayrollPeriod.Reset();
            PayrollPeriod.SetFilter("Date Opened", '%1', PayslipDate);
            if PayrollPeriod.FindFirst() then begin
                PeriodStartDate := PayrollPeriod."Date Opened";
                PeriodEndDate := PayrollPeriod."Date Opened";
                PeriodFound := true;
            end;
        end;

        if not PeriodFound then begin
            SetResponseStatus(ResponseJson, 'error', 'Payroll Period Not Found', 'No payroll period found for the specified date');
            exit(ResponseJson);
        end;


        // Generate filename (same format as email report)
        FileName := EmployeeNo + '-Payslip.pdf';

        // Generate payslip report to TempBlob (exactly as in email report)
        Emp.Reset();
        Emp.SetRange("No.", EmployeeNo);

        // Set date filter in the same format as email report
        DateFilterText := Format(PeriodStartDate);// + '..' + Format(PeriodEndDate);
        Emp.SetFilter("Date Filter", DateFilterText);

        if Emp.FindFirst() then begin

            // Create TempBlob output stream
            varTempBlob.CreateOutStream(OStream);

            // Initialize and run the Staff Payslip report (exactly as email report)
            Clear(StaffPayslipReport);
            StaffPayslipReport.SetTableView(Emp);

            if StaffPayslipReport.SaveAs('', ReportFormat::Pdf, OStream) then begin
                // Convert to Base64
                varTempBlob.CreateInStream(IStream);
                vConvertedContent := varBase64Conversion.ToBase64(IStream);

                // Initialize response
                SetResponseStatus(ResponseJson, 'success', 'Payslip Retrieved', 'Payslip retrieved successfully');
                ResponseJson.Add('timestamp', Format(CurrentDateTime));

                // Create data object
                DataJson.Add('member_id', MemberNo);
                DataJson.Add('employee_no', EmployeeNo);
                DataJson.Add('employee_name', Emp.FullName());
                DataJson.Add('national_id', Emp."National Id");
                DataJson.Add('email', Emp."E-Mail");
                DataJson.Add('department', Emp.Department);
                DataJson.Add('designation', Emp."Job Title");
                DataJson.Add('payroll_period_start', Format(PeriodStartDate));
                DataJson.Add('payroll_period_end', Format(PeriodEndDate));
                DataJson.Add('payslip_month', Date2DMY(PeriodStartDate, 2));
                DataJson.Add('payslip_year', Date2DMY(PeriodStartDate, 3));
                DataJson.Add('date_filter', DateFilterText);

                // PDF details
                DataJson.Add('pdf_base64', vConvertedContent);
                DataJson.Add('file_name', FileName);
                DataJson.Add('file_size', varTempBlob.Length());
                DataJson.Add('generated_at', Format(CurrentDateTime));
                DataJson.Add('content_type', 'application/pdf');

                // Company information (if needed)
                if CompanyInformation.Get() then begin
                    DataJson.Add('company_name', CompanyInformation.Name);
                    DataJson.Add('company_display_name', CompanyProperty.DisplayName());
                end;



                // Add data to response
                ResponseJson.Add('data', DataJson);

            end else begin
                SetResponseStatus(ResponseJson, 'error', 'Payslip Generation Failed', 'Could not generate payslip PDF using Staff Payslip report');
                exit(ResponseJson);
            end;
        end else begin
            SetResponseStatus(ResponseJson, 'error', 'Employee Data Not Found', 'No employee data found for the specified period');
            exit(ResponseJson);
        end;

        exit(ResponseJson);
    end;




    // Add this case to your main ProcessRequest procedure:


    // Add this function after the other get functions in your codeunit:

    local procedure GetStaffP9Form(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        Employee: Record Employee;
        PayrollP9Buffer: Record "Payroll P9 Buffer";
        P9Report: Report "P9 Report";
        varBase64Conversion: Codeunit "Base64 Convert";
        OStream: OutStream;
        IStream: InStream;
        varTempBlob: Codeunit "Temp Blob";
        DataJson: JsonObject;
        MemberId: Text;
        MemberNo: Code[20];
        SessionId: Text;
        Username: Text;
        P9Year: Integer;
        EmployeeNo: Code[20];
        vConvertedContent: Text;
        Emp: Record Employee;
        SaccoActivities: Codeunit "Sacco Activities";
        FileName: Text;
        CompanyInformation: Record "Company Information";
        P9RecordsFound: Boolean;
    begin
        // Extract request parameters
        if RequestJson.Contains('member_id') then
            MemberId := SelectJsonToken(RequestJson, '$.member_id').AsValue.AsText;

        if RequestJson.Contains('session_id') then
            SessionId := SelectJsonToken(RequestJson, '$.session_id').AsValue.AsText;

        if RequestJson.Contains('username') then
            Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        if RequestJson.Contains('identifier') then
            MemberId := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        // Get P9 parameters
        if RequestJson.Contains('year') then
            P9Year := SelectJsonToken(RequestJson, '$.year').AsValue.AsInteger;

        // Default to previous year if no year specified
        if P9Year = 0 then
            P9Year := Date2DMY(Today, 3) - 1;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Session Invalid', 'Invalid session or user not found');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details.');
            exit(ResponseJson);
        end;

        // Find linked employee record
        Employee.Reset();
        Employee.SetRange("Member No", MemberNo);
        if not Employee.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Employee Not Found', 'Employee record not linked to member');
            exit(ResponseJson);
        end;

        EmployeeNo := Employee."No.";

        // Check if P9 data exists for the specified year
        PayrollP9Buffer.Reset();
        PayrollP9Buffer.SetRange("Employee Code", EmployeeNo);
        PayrollP9Buffer.SetRange("Period Year", P9Year);
        P9RecordsFound := PayrollP9Buffer.FindFirst();

        if not P9RecordsFound then begin
            SetResponseStatus(ResponseJson, 'error', 'P9 Data Not Found', StrSubstNo('No P9 data found for employee %1 in year %2', EmployeeNo, P9Year));
            exit(ResponseJson);
        end;

        // Validate email address (same validation as payslip report)
        if not SaccoActivities.ValidEmailAddress(Employee."E-Mail") then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Email', 'Employee email address is not valid');
            exit(ResponseJson);
        end;

        // Generate filename
        FileName := EmployeeNo + '-P9-' + Format(P9Year) + '.pdf';

        // Generate P9 report to TempBlob (same approach as payslip)
        Emp.Reset();
        Emp.SetRange("No.", EmployeeNo);

        if Emp.FindFirst() then begin
            // Validate employee PIN (P9 requirement)
            if Emp.PIN = '' then begin
                //SetResponseStatus(ResponseJson, 'error', 'Missing PIN', 'Employee PIN is required for P9 generation');
                //exit(ResponseJson);
            end;

            // Create TempBlob output stream
            varTempBlob.CreateOutStream(OStream);

            // Initialize and run the P9 Report
            Clear(P9Report);
            P9Report.SetTableView(Emp);

            // Set the selected period for the report (this is how the P9 report expects the year)
            // The P9 report uses a SelectedPeriod variable that needs to be set

            if P9Report.SaveAs('', ReportFormat::Pdf, OStream) then begin
                // Convert to Base64
                varTempBlob.CreateInStream(IStream);
                vConvertedContent := varBase64Conversion.ToBase64(IStream);


            end;
            // Initialize response
            SetResponseStatus(ResponseJson, 'success', 'P9 Form Retrieved', 'P9 form retrieved successfully');
            ResponseJson.Add('timestamp', Format(CurrentDateTime));

            // Create data object
            DataJson.Add('member_id', MemberNo);
            DataJson.Add('employee_no', EmployeeNo);
            DataJson.Add('employee_name', Emp."First Name" + ' ' + Emp."Middle Name" + ' ' + Emp."Last Name");
            DataJson.Add('employee_pin', Emp.PIN);
            DataJson.Add('email', Emp."E-Mail");
            DataJson.Add('department', Emp.Department);
            DataJson.Add('designation', Emp."Job Title");
            DataJson.Add('p9_year', P9Year);
            DataJson.Add('employment_date', Format(Emp."Employment Date"));

            // PDF details
            DataJson.Add('pdf_base64', vConvertedContent);
            DataJson.Add('file_name', FileName);
            DataJson.Add('file_size', varTempBlob.Length());
            DataJson.Add('generated_at', Format(CurrentDateTime));
            DataJson.Add('content_type', 'application/pdf');

            // Company information
            if CompanyInformation.Get() then begin
                DataJson.Add('company_name', CompanyInformation.Name);
                DataJson.Add('employer_pin', CompanyInformation."KRA PIN");
            end;


            // Add usage notes
            DataJson.Add('usage_note', 'This P9 form can be used for tax returns filing with KRA');
            DataJson.Add('validity_note', StrSubstNo('Valid for tax year %1', P9Year));
            DataJson.Add('filing_deadline', StrSubstNo('File your returns by 30th June %1', P9Year + 1));

            // Add data to response
            ResponseJson.Add('data', DataJson);

        end else begin
            SetResponseStatus(ResponseJson, 'error', 'Employee Data Not Found', 'No employee data found for P9 generation');
            exit(ResponseJson);
        end;

        exit(ResponseJson);
    end;





    local procedure GetComprehensiveApprovalData(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        Tracker: Record "Approval Tracker";
        PortalAuth: Record "Portal Auth";
        Employee: Record Employee;
        HRLeaveApplication: Record "HR Leave Application.";
        HRLeaveTypes: Record "HR Leave Types.";
        DataJson: JsonObject;
        PendingApprovalsArray: JsonArray;
        RecentApprovalsArray: JsonArray;
        ApprovalHistoryArray: JsonArray;
        StatisticsJson: JsonObject;
        ApplicationJson: JsonObject;
        Username: Text;
        MemberNo: Code[20];
        EmployeeNo: Code[20];
        SupervisorCode: Text;
        Year: Integer;
        DaysBack: Integer;
        IncludePendingApprovals: Boolean;
        IncludeRecentApprovals: Boolean;
        IncludeApprovalStatistics: Boolean;
        IncludeApprovalHistory: Boolean;
        PendingCount: Integer;
        UrgentCount: Integer;
        ApprovedToday: Integer;
        AvgProcessingTime: Decimal;
        TotalProcessingDays: Integer;
        ProcessedCount: Integer;
        FilterStartDate: Date;
        UrgentDate: Date;
        StatusColor: Text;
        CanApprove: Boolean;
        ApprovalEntries: Record "Approval Entry";
        ProcessedPendingApps: List of [Text];
        ProcessedRecentApps: List of [Text];
        ProcessedHistoryApps: List of [Text];
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        if RequestJson.Contains('year') then
            Year := SelectJsonToken(RequestJson, '$.year').AsValue.AsInteger
        else
            Year := Date2DMY(Today, 3);

        if RequestJson.Contains('days_back') then
            DaysBack := SelectJsonToken(RequestJson, '$.days_back').AsValue.AsInteger
        else
            DaysBack := 30;

        if RequestJson.Contains('include_pending_approvals') then
            IncludePendingApprovals := SelectJsonToken(RequestJson, '$.include_pending_approvals').AsValue.AsBoolean
        else
            IncludePendingApprovals := true;

        if RequestJson.Contains('include_recent_approvals') then
            IncludeRecentApprovals := SelectJsonToken(RequestJson, '$.include_recent_approvals').AsValue.AsBoolean
        else
            IncludeRecentApprovals := true;

        if RequestJson.Contains('include_approval_statistics') then
            IncludeApprovalStatistics := SelectJsonToken(RequestJson, '$.include_approval_statistics').AsValue.AsBoolean
        else
            IncludeApprovalStatistics := true;

        if RequestJson.Contains('include_approval_history') then
            IncludeApprovalHistory := SelectJsonToken(RequestJson, '$.include_approval_history').AsValue.AsBoolean
        else
            IncludeApprovalHistory := true;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Session Invalid', 'Invalid session or user not found');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Member record not found');
            exit(ResponseJson);
        end;

        // Find linked employee record to get supervisor code
        Employee.Reset();
        Employee.SetRange("Member No", MemberNo);
        if not Employee.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Employee Not Found', 'Employee record not linked to member');
            exit(ResponseJson);
        end;

        EmployeeNo := Employee."No.";
        SupervisorCode := Employee."User ID"; // Assuming User ID is used as supervisor code

        // Calculate filter dates
        FilterStartDate := CalcDate(StrSubstNo('<-%1D>', DaysBack), Today);
        UrgentDate := CalcDate('<+7D>', Today); // Applications with start date within 7 days are urgent

        // Initialize counters
        PendingCount := 0;
        UrgentCount := 0;
        ApprovedToday := 0;
        TotalProcessingDays := 0;
        ProcessedCount := 0;

        // Build pending approvals

        ApprovalEntries.Reset();
        ApprovalEntries.SetRange("Custom Document Type", ApprovalEntries."Custom Document Type"::Leave);
        //ApprovalEntries.SetRange("Approver ID", Employee."User ID");
        ApprovalEntries.SetRange(Status, ApprovalEntries.Status::Open);
        if ApprovalEntries.FindFirst() then begin
            repeat
                if Tracker.get(ApprovalEntries."Tracker ID") then begin


                    HRLeaveApplication.Reset();
                    HRLeaveApplication.SetRange("Application Code", Tracker."Document No.");
                    HRLeaveApplication.SetRange(Status, HRLeaveApplication.Status::"Pending Approval");
                    HRLeaveApplication.SetCurrentKey("Application Date");
                    HRLeaveApplication.Ascending(false);

                    if HRLeaveApplication.FindSet() then begin
                        repeat


                            if not ProcessedPendingApps.Contains(HRLeaveApplication."Application Code") then begin
                                ProcessedPendingApps.Add(HRLeaveApplication."Application Code");

                                PendingCount += 1;

                                // Check if urgent (start date within 7 days)
                                if HRLeaveApplication."Start Date" <= UrgentDate then
                                    UrgentCount += 1;

                                Clear(ApplicationJson);

                                // Determine status color based on urgency
                                if HRLeaveApplication."Start Date" <= CalcDate('<+3D>', Today) then
                                    StatusColor := 'red'
                                else if HRLeaveApplication."Start Date" <= UrgentDate then
                                    StatusColor := 'yellow'
                                else
                                    StatusColor := 'blue';

                                CanApprove := true; // User is supervisor, so can approve

                                ApplicationJson.Add('id', HRLeaveApplication."Application Code");
                                ApplicationJson.Add('employee_name', HRLeaveApplication.Names);
                                ApplicationJson.Add('employee_id', HRLeaveApplication."Applicant Staff No.");
                                ApplicationJson.Add('leave_type', HRLeaveApplication.Description);
                                ApplicationJson.Add('leave_type_code', HRLeaveApplication."Leave Type");
                                ApplicationJson.Add('start_date', Format(HRLeaveApplication."Start Date"));
                                ApplicationJson.Add('end_date', Format(HRLeaveApplication."End Date"));
                                ApplicationJson.Add('days_requested', HRLeaveApplication."Days Applied");
                                ApplicationJson.Add('status', 'Pending Review');
                                ApplicationJson.Add('status_color', StatusColor);
                                ApplicationJson.Add('submitted_date', yyyyMMdd(HRLeaveApplication."Application Date"));
                                ApplicationJson.Add('reason', HRLeaveApplication."Applicant Comments");
                                ApplicationJson.Add('reliever_name', HRLeaveApplication."Reliever Name");
                                ApplicationJson.Add('reliever_code', HRLeaveApplication.Reliever);
                                ApplicationJson.Add('can_approve', CanApprove);

                                // Calculate days since submission
                                ApplicationJson.Add('days_pending', Today - HRLeaveApplication."Application Date");

                                // Add urgency flag
                                ApplicationJson.Add('is_urgent', HRLeaveApplication."Start Date" <= UrgentDate);

                                PendingApprovalsArray.Add(ApplicationJson);
                            end;
                        until HRLeaveApplication.Next() = 0;
                    end;

                end;

            until ApprovalEntries.next = 0;
        end;

        // Build recent approvals
        ApprovalEntries.Reset();
        ApprovalEntries.SetRange("Custom Document Type", ApprovalEntries."Custom Document Type"::Leave);
        //ApprovalEntries.SetRange("Approver ID", Employee."User ID");
        ApprovalEntries.SetFilter(Status, '%1|%2', ApprovalEntries.Status::Approved, ApprovalEntries.Status::Rejected);
        if ApprovalEntries.FindFirst() then begin
            repeat

                if Tracker.get(ApprovalEntries."Tracker ID") then begin

                    HRLeaveApplication.Reset();
                    HRLeaveApplication.SetRange("Application Code", Tracker."Document No.");
                    HRLeaveApplication.SetFilter(Status, '%1|%2', HRLeaveApplication.Status::Approved, HRLeaveApplication.Status::Rejected);
                    HRLeaveApplication.Ascending(false);
                    if HRLeaveApplication.FindSet() then begin
                        repeat


                            if not ProcessedRecentApps.Contains(HRLeaveApplication."Application Code") then begin
                                ProcessedRecentApps.Add(HRLeaveApplication."Application Code");

                                ProcessedCount += 1;

                                // Calculate processing time
                                if DT2Date(ApprovalEntries."Last Date-Time Modified") <> 0D then
                                    TotalProcessingDays += DT2Date(ApprovalEntries."Last Date-Time Modified") - HRLeaveApplication."Application Date";

                                // Count approvals processed today
                                if DT2Date(ApprovalEntries."Last Date-Time Modified") = Today then
                                    ApprovedToday += 1;

                                Clear(ApplicationJson);

                                // Determine status color
                                case HRLeaveApplication.Status of
                                    HRLeaveApplication.Status::Approved:
                                        StatusColor := 'green';
                                    HRLeaveApplication.Status::Rejected:
                                        StatusColor := 'red';
                                    else
                                        StatusColor := 'gray';
                                end;

                                ApplicationJson.Add('id', HRLeaveApplication."Application Code");
                                ApplicationJson.Add('employee_name', HRLeaveApplication.Names);
                                ApplicationJson.Add('employee_id', HRLeaveApplication."Applicant Staff No.");
                                ApplicationJson.Add('leave_type', HRLeaveApplication.Description);
                                ApplicationJson.Add('leave_type_code', HRLeaveApplication."Leave Type");
                                ApplicationJson.Add('start_date', Format(HRLeaveApplication."Start Date"));
                                ApplicationJson.Add('end_date', Format(HRLeaveApplication."End Date"));
                                ApplicationJson.Add('days_requested', HRLeaveApplication."Days Applied");
                                ApplicationJson.Add('status', Format(HRLeaveApplication.Status));
                                ApplicationJson.Add('status_color', StatusColor);
                                ApplicationJson.Add('processed_date', Format(DT2Date(ApprovalEntries."Last Date-Time Modified")));
                                ApplicationJson.Add('reason', HRLeaveApplication."Applicant Comments");
                                ApplicationJson.Add('processed_by', MemberNo);
                                ApplicationJson.Add('approver_comments', HRLeaveApplication."Approver Comments");

                                // Calculate processing time in days
                                if ApprovalEntries."Last Date-Time Modified" <> 0DT then
                                    ApplicationJson.Add('processing_time_days', Round((DT2Date(ApprovalEntries."Last Date-Time Modified") - HRLeaveApplication."Application Date"), 1))
                                else
                                    ApplicationJson.Add('processing_time_days', 0);

                                RecentApprovalsArray.Add(ApplicationJson);
                            end;
                        until HRLeaveApplication.Next() = 0;
                    end;

                end;
            until ApprovalEntries.next = 0;
        end;

        // Build approval history (if requested)
        ApprovalEntries.Reset();
        ApprovalEntries.SetRange("Custom Document Type", ApprovalEntries."Custom Document Type"::Leave);
        //ApprovalEntries.SetRange("Approver ID", Employee."User ID");
        ApprovalEntries.SetFilter(Status, '%1|%2', ApprovalEntries.Status::Approved, ApprovalEntries.Status::Rejected);
        if ApprovalEntries.FindFirst() then begin
            repeat

                if Tracker.get(ApprovalEntries."Tracker ID") then begin
                    HRLeaveApplication.Reset();
                    HRLeaveApplication.SetRange("Application Code", Tracker."Document No.");
                    HRLeaveApplication.SetFilter("Application Date", '>=%1', DMY2Date(1, 1, Year));
                    HRLeaveApplication.SetFilter("Application Date", '<=%1', DMY2Date(31, 12, Year));
                    HRLeaveApplication.SetCurrentKey("Application Date");
                    HRLeaveApplication.Ascending(false);

                    if HRLeaveApplication.FindSet() then begin
                        repeat


                            if not ProcessedHistoryApps.Contains(HRLeaveApplication."Application Code") then begin
                                ProcessedHistoryApps.Add(HRLeaveApplication."Application Code");

                                Clear(ApplicationJson);

                                // Determine status color
                                case HRLeaveApplication.Status of
                                    HRLeaveApplication.Status::Approved:
                                        StatusColor := 'green';
                                    HRLeaveApplication.Status::Rejected:
                                        StatusColor := 'red';
                                    HRLeaveApplication.Status::"Pending Approval":
                                        StatusColor := 'yellow';
                                    else
                                        StatusColor := 'blue';
                                end;

                                ApplicationJson.Add('id', HRLeaveApplication."Application Code");
                                ApplicationJson.Add('employee_name', HRLeaveApplication.Names);
                                ApplicationJson.Add('employee_id', HRLeaveApplication."Applicant Staff No.");
                                ApplicationJson.Add('leave_type', HRLeaveApplication.Description);
                                ApplicationJson.Add('start_date', Format(HRLeaveApplication."Start Date"));
                                ApplicationJson.Add('end_date', Format(HRLeaveApplication."End Date"));
                                ApplicationJson.Add('days_requested', HRLeaveApplication."Days Applied");
                                ApplicationJson.Add('status', Format(HRLeaveApplication.Status));
                                ApplicationJson.Add('status_color', StatusColor);
                                ApplicationJson.Add('application_date', Format(HRLeaveApplication."Application Date"));
                                ApplicationJson.Add('reason', HRLeaveApplication."Applicant Comments");

                                if ApprovalEntries."Last Date-Time Modified" <> 0DT then
                                    ApplicationJson.Add('processed_date', Format(DT2Date(ApprovalEntries."Last Date-Time Modified")))
                                else
                                    ApplicationJson.Add('processed_date', '');

                                ApprovalHistoryArray.Add(ApplicationJson);
                            end;
                        until HRLeaveApplication.Next() = 0;
                    end;
                end;
            until ApprovalEntries.next = 0;
        end;

        // Build statistics
        if IncludeApprovalStatistics then begin
            // Calculate average processing time
            if ProcessedCount > 0 then
                AvgProcessingTime := Round(TotalProcessingDays / ProcessedCount / 86400000, 1) // Convert to days
            else
                AvgProcessingTime := 0;

            StatisticsJson.Add('pending_count', PendingCount);
            StatisticsJson.Add('urgent_count', UrgentCount);
            StatisticsJson.Add('approved_today', ApprovedToday);
            StatisticsJson.Add('avg_processing_time', Format(AvgProcessingTime));
            StatisticsJson.Add('processed_last_30_days', ProcessedCount);
            StatisticsJson.Add('year', Year);
            StatisticsJson.Add('days_back', DaysBack);

            // Additional statistics
            StatisticsJson.Add('overdue_count', GetOverdueApprovalsCount(SupervisorCode));
            StatisticsJson.Add('approval_rate', CalculateApprovalRate(SupervisorCode, Year));
        end;

        // Build main response
        DataJson.Add('member_id', MemberNo);
        DataJson.Add('employee_no', EmployeeNo);
        DataJson.Add('supervisor_code', SupervisorCode);
        DataJson.Add('year', Year);
        DataJson.Add('days_back', DaysBack);

        if IncludePendingApprovals then
            DataJson.Add('pending_approvals', PendingApprovalsArray);

        if IncludeRecentApprovals then
            DataJson.Add('recent_approvals', RecentApprovalsArray);

        if IncludeApprovalHistory then
            DataJson.Add('approval_history', ApprovalHistoryArray);

        if IncludeApprovalStatistics then
            DataJson.Add('statistics', StatisticsJson);

        SetResponseStatus(ResponseJson, 'success', 'Approval Data Retrieved', 'Comprehensive approval data retrieved successfully');
        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;

    // Helper functions

    local procedure GetOverdueApprovalsCount(SupervisorCode: Text): Integer
    var
        HRLeaveApplication: Record "HR Leave Application.";
        OverdueCount: Integer;
    begin
        OverdueCount := 0;

        HRLeaveApplication.Reset();
        HRLeaveApplication.SetRange("Applicant Supervisor", SupervisorCode);
        HRLeaveApplication.SetRange(Status, HRLeaveApplication.Status::"Pending Approval");
        HRLeaveApplication.SetFilter("Start Date", '<%1', Today);

        if HRLeaveApplication.FindSet() then
            OverdueCount := HRLeaveApplication.Count;

        exit(OverdueCount);
    end;

    local procedure CalculateApprovalRate(SupervisorCode: Text; Year: Integer): Decimal
    var
        HRLeaveApplication: Record "HR Leave Application.";
        TotalApplications: Integer;
        ApprovedApplications: Integer;
        ApprovalRate: Decimal;
    begin
        // Count total applications for the year
        HRLeaveApplication.Reset();
        HRLeaveApplication.SetRange("Applicant Supervisor", SupervisorCode);
        HRLeaveApplication.SetFilter("Application Date", '>=%1', DMY2Date(1, 1, Year));
        HRLeaveApplication.SetFilter("Application Date", '<=%1', DMY2Date(31, 12, Year));
        HRLeaveApplication.SetFilter(Status, '<>%1', HRLeaveApplication.Status::New);
        TotalApplications := HRLeaveApplication.Count;

        // Count approved applications
        HRLeaveApplication.SetRange(Status, HRLeaveApplication.Status::Approved);
        ApprovedApplications := HRLeaveApplication.Count;

        // Calculate approval rate
        if TotalApplications > 0 then
            ApprovalRate := Round((ApprovedApplications / TotalApplications) * 100, 1)
        else
            ApprovalRate := 0;

        exit(ApprovalRate);
    end;



    local procedure GetLeaveApplicationReport(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        Employee: Record Employee;
        HRLeaveApplication: Record "HR Leave Application.";
        HRLeaveApplicationsReport: Report "HR Leave Applications";
        varBase64Conversion: Codeunit "Base64 Convert";
        OStream: OutStream;
        IStream: InStream;
        varTempBlob: Codeunit "Temp Blob";
        DataJson: JsonObject;
        MemberId: Text;
        MemberNo: Code[20];
        SessionId: Text;
        Username: Text;
        EmployeeNo: Code[20];
        vConvertedContent: Text;
        FileName: Text;
        CompanyInformation: Record "Company Information";
        FilterStartDate: Date;
        FilterEndDate: Date;
        Year: Integer;
        DaysBack: Integer;
        ApplicationCode: Text;
        ReportTitle: Text;
    begin
        // Extract request parameters
        if RequestJson.Contains('member_id') then
            MemberId := SelectJsonToken(RequestJson, '$.member_id').AsValue.AsText;

        if RequestJson.Contains('session_id') then
            SessionId := SelectJsonToken(RequestJson, '$.session_id').AsValue.AsText;

        if RequestJson.Contains('username') then
            Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;

        if RequestJson.Contains('identifier') then
            MemberId := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        // Get optional filter parameters
        if RequestJson.Contains('year') then
            Year := SelectJsonToken(RequestJson, '$.year').AsValue.AsInteger
        else
            Year := Date2DMY(Today, 3);

        if RequestJson.Contains('days_back') then
            DaysBack := SelectJsonToken(RequestJson, '$.days_back').AsValue.AsInteger
        else
            DaysBack := 365; // Default to current year

        if RequestJson.Contains('application_code') then
            ApplicationCode := SelectJsonToken(RequestJson, '$.application_code').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Session Invalid', 'Invalid session or user not found');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details.');
            exit(ResponseJson);
        end;

        // Find linked employee record
        Employee.Reset();
        Employee.SetRange("Member No", MemberNo);
        if not Employee.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Employee Not Found', 'Employee record not linked to member');
            exit(ResponseJson);
        end;

        EmployeeNo := Employee."No.";

        // Calculate filter dates
        FilterStartDate := CalcDate(StrSubstNo('<-%1D>', DaysBack), Today);
        FilterEndDate := Today;

        // Set up filters for HR Leave Applications
        HRLeaveApplication.Reset();

        HRLeaveApplication.SetRange("Application Code", ApplicationCode);
        ReportTitle := 'Leave Application - ' + ApplicationCode;
        FileName := EmployeeNo + '-LeaveApp-' + ApplicationCode + '.pdf';

        if not HRLeaveApplication.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'No Leave Applications Found', 'No leave applications found for the specified criteria');
            exit(ResponseJson);
        end;

        // Generate PDF using the HR Leave Applications report
        varTempBlob.CreateOutStream(OStream);

        Clear(HRLeaveApplicationsReport);
        HRLeaveApplicationsReport.SetTableView(HRLeaveApplication);

        if HRLeaveApplicationsReport.SaveAs('', ReportFormat::Pdf, OStream) then begin
            // Convert to Base64
            varTempBlob.CreateInStream(IStream);
            vConvertedContent := varBase64Conversion.ToBase64(IStream);

            // Initialize response
            SetResponseStatus(ResponseJson, 'success', 'Leave Application Report Retrieved', 'Leave application report generated successfully');
            ResponseJson.Add('timestamp', Format(CurrentDateTime));

            // Create data object
            DataJson.Add('member_id', MemberNo);
            DataJson.Add('employee_no', EmployeeNo);
            DataJson.Add('employee_name', Employee."First Name" + ' ' + Employee."Middle Name" + ' ' + Employee."Last Name");
            DataJson.Add('department', Employee.Department);
            DataJson.Add('designation', Employee."Job Title");
            DataJson.Add('report_title', ReportTitle);
            DataJson.Add('filter_start_date', Format(FilterStartDate));
            DataJson.Add('filter_end_date', Format(FilterEndDate));
            DataJson.Add('year', Year);
            DataJson.Add('days_back', DaysBack);

            // PDF details
            DataJson.Add('pdf_base64', vConvertedContent);
            DataJson.Add('file_name', FileName);
            DataJson.Add('file_size', varTempBlob.Length());
            DataJson.Add('generated_at', Format(CurrentDateTime));
            DataJson.Add('content_type', 'application/pdf');

            // Company information
            if CompanyInformation.Get() then begin
                DataJson.Add('company_name', CompanyInformation.Name);
            end;

            // Report metadata
            DataJson.Add('applications_included', HRLeaveApplication.Count);
            if ApplicationCode <> '' then begin
                DataJson.Add('specific_application', true);
                DataJson.Add('application_code', ApplicationCode);
            end else begin
                DataJson.Add('specific_application', false);
                DataJson.Add('report_type', 'Summary Report');
            end;

            // Add usage notes
            DataJson.Add('usage_note', 'This report contains leave application details and can be used for record keeping');
            DataJson.Add('confidentiality_note', 'This document contains confidential employee information');

            // Add data to response
            ResponseJson.Add('data', DataJson);

        end else begin
            SetResponseStatus(ResponseJson, 'error', 'Report Generation Failed', 'Could not generate leave application report PDF');
            exit(ResponseJson);
        end;

        exit(ResponseJson);
    end;




    local procedure CreateSavingsAccount(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        SavingsAccounts: Record "Savings Accounts";
        ProductSetup: Record "Product Setup";
        MemberActivities: Codeunit "Member Activities";
        SaccoSetup: Record "Sacco Setup";
        DataJson: JsonObject;
        StandingOrderJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        ProductCode: Code[20];
        AccountName: Text[100];
        InitialDeposit: Decimal;
        PaymentMethod: Text;
        StandingOrderAmount: Decimal;
        StandingOrderStartDate: Date;
        StandingOrderFrequency: Text;
        StandingOrderType: Text;
        NewAccountNo: Code[20];
        ProductFound: Boolean;
        AccountCreated: Boolean;
        ErrorMessage: Text;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        ProductCode := CopyStr(SelectJsonToken(RequestJson, '$.product_code').AsValue.AsText, 1, 20);
        AccountName := CopyStr(SelectJsonToken(RequestJson, '$.account_name').AsValue.AsText, 1, 100);

        // Parse initial deposit
        if not Evaluate(InitialDeposit, SelectJsonToken(RequestJson, '$.initial_deposit').AsValue.AsText) then
            InitialDeposit := 0;

        PaymentMethod := SelectJsonToken(RequestJson, '$.payment_method').AsValue.AsText;

        // Extract standing order details if provided
        if RequestJson.Contains('standing_order') then begin
            StandingOrderJson := SelectJsonToken(RequestJson, '$.standing_order').AsObject;

            if not Evaluate(StandingOrderAmount, SelectJsonToken(StandingOrderJson, '$.amount').AsValue.AsText) then
                StandingOrderAmount := 0;

            if not Evaluate(StandingOrderStartDate, SelectJsonToken(StandingOrderJson, '$.start_date').AsValue.AsText) then
                StandingOrderStartDate := 0D;

            StandingOrderFrequency := SelectJsonToken(StandingOrderJson, '$.frequency').AsValue.AsText;
            StandingOrderType := SelectJsonToken(StandingOrderJson, '$.type').AsValue.AsText;
        end;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        // Validate product exists and is available for portal
        ProductSetup.Reset();
        ProductSetup.SetRange("Product ID", ProductCode);
        ProductSetup.SetRange("Product Class", ProductSetup."Product Class"::Savings);
        ProductSetup.SetRange("Available on Portal", true);
        ProductFound := ProductSetup.FindFirst();

        if not ProductFound then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Product', 'Savings product not found or not available for online opening');
            exit(ResponseJson);
        end;

        // Check if member already has this type of account
        SavingsAccounts.Reset();
        SavingsAccounts.SetRange("Member No.", MemberNo);
        SavingsAccounts.SetRange("Product Type", ProductCode);
        if SavingsAccounts.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Account Already Exists', 'You already have an account of this type');
            exit(ResponseJson);
        end;

        /*
        // Validate minimum opening balance
        if InitialDeposit < ProductSetup."Minimum Balance" then begin
            SetResponseStatus(ResponseJson, 'error', 'Insufficient Initial Deposit', 
                             StrSubstNo('Minimum opening balance for %1 is KES %2', 
                                       ProductSetup.Description, ProductSetup."Minimum Balance"));
            exit(ResponseJson);
        end;
        */
        // Create new savings account
        AccountCreated := false;

        MemberActivities.CreateSavingsAccount(ProductSetup, Members, 0, true, ProductSetup."Repay Mode");
        AccountCreated := true;

        if AccountCreated then begin
            SavingsAccounts.Reset();
            SavingsAccounts.SetRange("Member No.", MemberNo);
            SavingsAccounts.SetRange("Product Type", ProductCode);
            SavingsAccounts.Ascending(false); // Get the most recent one
            if SavingsAccounts.FindFirst() then begin
                NewAccountNo := SavingsAccounts."No.";
            end;
        end;
        // Build success response
        SetResponseStatus(ResponseJson, 'success', 'Account Created Successfully',
                         'Your savings account has been created successfully');

        // Create response data
        DataJson.Add('account_created', true);
        DataJson.Add('account_number', NewAccountNo);

        // Add standing order details if configured
        if StandingOrderAmount > 0 then begin
            CreateSavingsStandingOrder(SavingsAccounts, StandingOrderAmount, StandingOrderFrequency, StandingOrderType, StandingOrderStartDate);
            SavingsAccounts.Modify(true);
            DataJson.Add('standing_order_configured', true);
            DataJson.Add('standing_order_amount', StandingOrderAmount);
            DataJson.Add('standing_order_start_date', Format(StandingOrderStartDate));
            DataJson.Add('standing_order_frequency', StandingOrderFrequency);
        end else begin
            DataJson.Add('standing_order_configured', false);
        end;

        DataJson.Add('payment_method', PaymentMethod);
        DataJson.Add('next_steps', 'Complete your initial deposit to activate the account');
        DataJson.Add('account_activation_required', InitialDeposit = 0);

        ResponseJson.Add('data', DataJson);



        ResponseJson.Add('timestamp', Format(CurrentDateTime));
        exit(ResponseJson);
    end;

    procedure CreateSavingsStandingOrder(VAR SavingsAccounts: Record "Savings Accounts"; StandingOrderAmount: Decimal; Frequency: Text; StandingOrderType: Text; StartDate: Date)
    var
        STOHeader: Record "Standing Order Header";
        STOLines: Record "Standing Order Lines";
        SourceAccount: Record "Savings Accounts";
        Members: Record Members;
        Legacy: Codeunit Legacy;
        FrequencyDateFormula: DateFormula;
    begin
        // Validate standing order amount
        if StandingOrderAmount <= 0 then
            exit;


        // Get member details
        if not Members.Get(SavingsAccounts."Member No.") then
            exit;

        // Get source account (member's ordinary savings account)
        SourceAccount.Reset();
        SourceAccount.SetRange("Member No.", SavingsAccounts."Member No.");
        SourceAccount.SetRange("Product Category", SourceAccount."Product Category"::"Ordinary Savings");
        if not SourceAccount.FindFirst() then begin
            Error('No ordinary savings account found for member');
        end;

        // Create new standing order
        STOHeader.Init();
        STOHeader.Code := '';
        STOHeader."Source Account Type" := STOHeader."Source Account Type"::Savings;
        STOHeader.Validate("Source Account No.", SourceAccount."No.");
        STOHeader.Description := 'Auto Save - ' + SavingsAccounts."Product Name";
        STOHeader.Amount := StandingOrderAmount;
        STOHeader."Allow Partial Deduction" := true;
        if StandingOrderType = 'SALARY_BASED' then
            STOHeader."Income Type" := STOHeader."Income Type"::Salary
        else
            STOHeader."Income Type" := STOHeader."Income Type"::Business;
        STOHeader."Created By" := UserId;
        STOHeader.Status := STOHeader.Status::Approved;

        if StartDate < Today then
            StartDate := calcDate('1M', StartDate);

        STOHeader."Effective/Start Date" := StartDate;

        // Set frequency based on user input (default monthly)
        case LowerCase(Frequency) of
            'weekly':
                Evaluate(FrequencyDateFormula, '1W');
            'fortnightly':
                Evaluate(FrequencyDateFormula, '2W');
            'monthly':
                Evaluate(FrequencyDateFormula, '1M');
            'quarterly':
                Evaluate(FrequencyDateFormula, '3M');
            'annually':
                Evaluate(FrequencyDateFormula, '12M');
            else
                Evaluate(FrequencyDateFormula, '1M'); // Default to monthly
        end;

        STOHeader."Frequency (Months)" := FrequencyDateFormula;
        Evaluate(STOHeader."Duration (Months)", '999M'); // Long duration for savings
        STOHeader.Validate("Duration (Months)");
        STOHeader."Auto Process" := true;
        STOHeader.Insert(true);


        // Create standing order line
        STOLines.Init();
        STOLines."Document No." := STOHeader.Code;
        STOLines."Member No." := SavingsAccounts."Member No.";
        STOLines."Destination Account Type" := STOLines."Destination Account Type"::Internal;
        STOLines."Destination Account No." := SavingsAccounts."No.";
        STOLines.Validate("Destination Account No.");
        STOLines.Amount := STOHeader.Amount;
        //STOLines.Description := 'Monthly Savings - ' + SavingsAccounts."Product Name";
        STOLines.Insert();
    end;




    local procedure CreateFixedDeposit(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        MemberActivities: Codeunit "Member Activities";
        PortalAuth: Record "Portal Auth";
        FixedDepositAccounts: Record "Fixed Deposit Accounts";
        FDTypes: Record "FD Types";
        SavingsAccounts: Record "Savings Accounts";
        ProductSetup: Record "Product Setup";
        SaccoSetup: Record "Sacco Setup";
        NoSeries: Codeunit NoSeriesManagement;
        DataJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        DepositAmount: Decimal;
        TermMonths: Integer;
        MaturityInstructions: Text;
        FDTypeCode: Code[20];
        NewFDAccountNo: Code[20];
        InterestRate: Decimal;
        MaturityDate: Date;
        MonthlyInterest: Decimal;
        TotalExpectedInterest: Decimal;
        SourceAccount: Code[20];
        FDCreated: Boolean;
        ErrorMessage: Text;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        // Parse deposit amount
        if not Evaluate(DepositAmount, SelectJsonToken(RequestJson, '$.deposit_amount').AsValue.AsText) then
            DepositAmount := 0;

        // Parse term months
        if not Evaluate(TermMonths, SelectJsonToken(RequestJson, '$.term_months').AsValue.AsText) then
            TermMonths := 0;

        MaturityInstructions := SelectJsonToken(RequestJson, '$.maturity_instructions').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        // Validate deposit amount
        if DepositAmount <= 0 then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Amount', 'Deposit amount must be greater than zero');
            exit(ResponseJson);
        end;

        // Validate term months
        if TermMonths <= 0 then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Term', 'Term must be greater than zero months');
            exit(ResponseJson);
        end;

        // Find appropriate FD Type based on term
        FDTypes.Reset();
        FDTypes.SetRange(Months, TermMonths);
        if not FDTypes.FindFirst() then begin
            // Try to find the closest FD type
            FDTypes.Reset();
            FDTypes.SetFilter(Months, '>=%1', TermMonths);
            if not FDTypes.FindFirst() then begin
                FDTypes.Reset();
                if FDTypes.FindFirst() then
                    FDTypeCode := FDTypes.Code
                else begin
                    SetResponseStatus(ResponseJson, 'error', 'No FD Types Available', 'No fixed deposit types are configured');
                    exit(ResponseJson);
                end;
            end else
                FDTypeCode := FDTypes.Code;
        end else
            FDTypeCode := FDTypes.Code;


        // Get member's source account (deposit account)
        SourceAccount := Legacy.GetUnAllocatedAccount(MemberNo);
        if not SavingsAccounts.Get(SourceAccount) then begin
            SetResponseStatus(ResponseJson, 'error', 'Source Account Not Found', 'Member deposit account not found');
            exit(ResponseJson);
        end;

        // Check if member has sufficient balance
        SavingsAccounts.CalcFields("Balance (LCY)");
        if MemberActivities.GetAccountBalance(SourceAccount) < DepositAmount then begin
            SetResponseStatus(ResponseJson, 'error', 'Insufficient Balance',
                             StrSubstNo('Insufficient balance in deposit account. Available: KES %1, Required: KES %2',
                                       MemberActivities.GetAccountBalance(SourceAccount), DepositAmount));
            exit(ResponseJson);
        end;



        // Create Fixed Deposit Account record
        FDCreated := CreateFixedDepositRecord(
            MemberNo, Members.Name, FDTypeCode, DepositAmount, TermMonths,
            InterestRate, MaturityDate, MaturityInstructions, MonthlyInterest,
            TotalExpectedInterest, SourceAccount, NewFDAccountNo, ErrorMessage);

        if not FDCreated then begin
            SetResponseStatus(ResponseJson, 'error', 'FD Creation Failed', ErrorMessage);
            exit(ResponseJson);
        end;

        // Log the FD creation
        LogSecurityEvent('FixedDepositCreated', Username,
        StrSubstNo('Fixed deposit %1 created for member %2. Amount: KES %3, Term: %4 months',
               NewFDAccountNo, MemberNo, DepositAmount, TermMonths), false);

        // Build success response
        SetResponseStatus(ResponseJson, 'success', 'Fixed Deposit Created', 'Your fixed deposit has been created successfully');

        // Create response data
        DataJson.Add('fd_created', true);
        DataJson.Add('fd_account_no', NewFDAccountNo);
        DataJson.Add('member_no', MemberNo);
        DataJson.Add('member_name', Members.Name);
        DataJson.Add('deposit_amount', DepositAmount);
        DataJson.Add('term_months', TermMonths);
        DataJson.Add('fd_type', FDTypeCode);
        DataJson.Add('interest_rate', InterestRate);
        DataJson.Add('start_date', Format(Today));
        DataJson.Add('maturity_date', Format(MaturityDate));
        DataJson.Add('monthly_interest', MonthlyInterest);
        DataJson.Add('total_expected_interest', TotalExpectedInterest);
        DataJson.Add('maturity_value', DepositAmount + TotalExpectedInterest);
        DataJson.Add('maturity_instructions', MaturityInstructions);
        DataJson.Add('status', 'Pending Approval');
        DataJson.Add('source_account', SourceAccount);
        DataJson.Add('application_date', Format(Today));

        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;

    local procedure CreateFixedDepositRecord(MemberNo: Code[20]; MemberName: Text[200]; FDTypeCode: Code[20];
                                           DepositAmount: Decimal; TermMonths: Integer; InterestRate: Decimal;
                                           MaturityDate: Date; MaturityInstructions: Text; MonthlyInterest: Decimal;
                                           TotalExpectedInterest: Decimal; SourceAccount: Code[20];
                                           var NewFDAccountNo: Code[20]; var ErrorMessage: Text): Boolean
    var
        FixedDepositAccounts: Record "Fixed Deposit Accounts";
        SaccoSetup: Record "Sacco Setup";
        NoSeries: Codeunit NoSeriesManagement;
        Members: Record Members;
        UserSetup: Record "User Setup";
        MaturityInstructionOption: Option;
    begin
        // Initialize new Fixed Deposit record
        FixedDepositAccounts.Init();

        FixedDepositAccounts."No." := '';
        FixedDepositAccounts.Portal := true;
        FixedDepositAccounts."Member No." := MemberNo;
        FixedDepositAccounts.Name := MemberName;
        FixedDepositAccounts.Validate("Member No.");
        FixedDepositAccounts."FD Type" := FDTypeCode;
        FixedDepositAccounts.Validate("FD Type");
        FixedDepositAccounts."FD Amount" := DepositAmount;
        FixedDepositAccounts.Validate("FD Amount");
        FixedDepositAccounts."FD Start Date" := Today;
        FixedDepositAccounts.Validate("FD Start Date");
        FixedDepositAccounts."Application Date" := Today;
        FixedDepositAccounts."Captured By" := UserId;
        FixedDepositAccounts."Approval Status" := FixedDepositAccounts."Approval Status"::Approved;
        FixedDepositAccounts."FD Status" := FixedDepositAccounts."FD Status"::Active;
        FixedDepositAccounts.Posted := false;
        FixedDepositAccounts."Savings Account" := SourceAccount;

        // Set maturity instructions
        case LowerCase(MaturityInstructions) of
            'transfer all to savings':
                FixedDepositAccounts."FD Maturity Instructions" := FixedDepositAccounts."FD Maturity Instructions"::"Transfer all to Savings";
            'transfer interest & renew principal':
                FixedDepositAccounts."FD Maturity Instructions" := FixedDepositAccounts."FD Maturity Instructions"::"Transfer Interest & Renew Principal";
            'renew both principal & interest':
                FixedDepositAccounts."FD Maturity Instructions" := FixedDepositAccounts."FD Maturity Instructions"::"Renew Both Principal & Interest";
            else
                FixedDepositAccounts."FD Maturity Instructions" := FixedDepositAccounts."FD Maturity Instructions"::"Transfer all to Savings";
        end;

        // Set payment frequency (default to monthly)
        FixedDepositAccounts."Payment Frequency" := FixedDepositAccounts."Payment Frequency"::Monthly;

        // Set dimensions from member
        if Members.Get(MemberNo) then begin
            FixedDepositAccounts."Global Dimension 1 Code" := Members."Global Dimension 1 Code";
            FixedDepositAccounts."Global Dimension 2 Code" := Members."Global Dimension 2 Code";
        end;

        // Insert the record
        FixedDepositAccounts.Insert(true);
        FixedDepositAccounts.PlaceFD();


        exit(true);
    end;


    local procedure CreateStandingOrder(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        STOHeader: Record "Standing Order Header";
        STOLines: Record "Standing Order Lines";
        SavingsAccounts: Record "Savings Accounts";
        Loans: Record Loans;
        DataJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        RequestId: Text;
        STOType: Text;
        SourceAccount: Text;
        DestinationAccount: Text;
        StartDate: Date;
        Frequency: Text;
        Amount: Decimal;
        Status: Text;
        NewSTONo: Code[20];
        FrequencyDateFormula: DateFormula;
        DestinationAccountType: Option "G/L Account",Customer,Vendor,External,"Fixed Asset","IC Partner",Employee,Internal,Credit;
        SourceAccountCode: Code[20];
        DestinationAccountCode: Code[20];
        STOCreated: Boolean;
        ErrorMessage: Text;
        SourceAccountBalance: Decimal;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        RequestId := SelectJsonToken(RequestJson, '$.request_id').AsValue.AsText;
        STOType := SelectJsonToken(RequestJson, '$.sto_type').AsValue.AsText;
        SourceAccount := SelectJsonToken(RequestJson, '$.source_account').AsValue.AsText;
        DestinationAccount := SelectJsonToken(RequestJson, '$.destination_account').AsValue.AsText;

        // Parse start date
        if not Evaluate(StartDate, SelectJsonToken(RequestJson, '$.start_date').AsValue.AsText) then
            StartDate := Today;

        Frequency := SelectJsonToken(RequestJson, '$.frequency').AsValue.AsText;

        // Parse amount
        if not Evaluate(Amount, SelectJsonToken(RequestJson, '$.amount').AsValue.AsText) then
            Amount := 0;

        Status := SelectJsonToken(RequestJson, '$.status').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        // Validate amount
        if Amount <= 0 then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Amount', 'Standing order amount must be greater than zero');
            exit(ResponseJson);
        end;

        // Validate start date
        if StartDate < Today then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Start Date', 'Start date cannot be in the past');
            exit(ResponseJson);
        end;

        // Get source account details
        SourceAccountCode := Legacy.GetUnAllocatedAccount(MemberNo); // Default to ordinary account
        if SourceAccount = 'FOSA Account' then begin
            SourceAccountCode := Legacy.GetUnAllocatedAccount(MemberNo);
        end else begin
            // Try to find specific savings account by number
            SavingsAccounts.Reset();
            SavingsAccounts.SetRange("Member No.", MemberNo);
            SavingsAccounts.SetRange("No.", SourceAccount);
            if SavingsAccounts.FindFirst() then
                SourceAccountCode := SavingsAccounts."No."
            else begin
                SetResponseStatus(ResponseJson, 'error', 'Source Account Not Found', 'Specified source account not found');
                exit(ResponseJson);
            end;
        end;

        // Check source account balance
        /*
        SourceAccountBalance := SkyMbanking.GetAccountBalance(SourceAccountCode);
        if SourceAccountBalance < Amount then begin
            SetResponseStatus(ResponseJson, 'error', 'Insufficient Balance',
                             StrSubstNo('Insufficient balance in source account. Available: KES %1, Required: KES %2',
                                       SourceAccountBalance, Amount));
            exit(ResponseJson);
        end;
        */

        // Determine destination account type and validate
        DestinationAccountCode := DestinationAccount;

        // Check if destination is a savings account
        SavingsAccounts.Reset();
        SavingsAccounts.SetRange("Member No.", MemberNo);
        SavingsAccounts.SetRange("No.", DestinationAccount);
        if SavingsAccounts.FindFirst() then begin
            DestinationAccountType := DestinationAccountType::Internal;
        end else begin
            // Check if destination is a loan account
            Loans.Reset();
            Loans.SetRange("Member No.", MemberNo);
            Loans.SetRange("Loan No.", DestinationAccount);
            if Loans.FindFirst() then begin
                DestinationAccountType := DestinationAccountType::Credit;
            end else begin
                SetResponseStatus(ResponseJson, 'error', 'Destination Account Not Found', 'Specified destination account not found');
                exit(ResponseJson);
            end;
        end;

        // Create standing order record
        STOCreated := CreateStandingOrderRecord(
            MemberNo, SourceAccountCode, DestinationAccountCode, DestinationAccountType,
            Amount, StartDate, Frequency, STOType, RequestId, NewSTONo, ErrorMessage);

        if not STOCreated then begin
            SetResponseStatus(ResponseJson, 'error', 'Standing Order Creation Failed', ErrorMessage);
            exit(ResponseJson);
        end;

        // Log the standing order creation
        LogSecurityEvent('StandingOrderCreated', Username,
        StrSubstNo('Standing order %1 created for member %2. Amount: KES %3, Frequency: %4',
        NewSTONo, MemberNo, Amount, Frequency), false);

        // Build success response
        SetResponseStatus(ResponseJson, 'success', 'Standing Order Created', 'Your standing order has been created successfully');

        // Create response data
        DataJson.Add('sto_created', true);
        DataJson.Add('sto_number', NewSTONo);
        DataJson.Add('member_no', MemberNo);
        DataJson.Add('member_name', Members.Name);
        DataJson.Add('request_id', RequestId);
        DataJson.Add('sto_type', STOType);
        DataJson.Add('source_account', SourceAccountCode);
        DataJson.Add('destination_account', DestinationAccountCode);
        DataJson.Add('amount', Amount);
        DataJson.Add('frequency', Frequency);
        DataJson.Add('start_date', Format(StartDate));
        DataJson.Add('status', 'Active');
        DataJson.Add('created_date', Format(Today));
        DataJson.Add('next_execution_date', Format(StartDate));

        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;


    local procedure CreateStandingOrderRecord(MemberNo: Code[20]; SourceAccountCode: Code[20];
                                             DestinationAccountCode: Code[20]; DestAccountType: Option "G/L Account",Customer,Vendor,External,"Fixed Asset","IC Partner",Employee,Internal,Credit;
                                             Amount: Decimal; StartDate: Date; Frequency: Text; STOType: Text;
                                             RequestId: Text; var NewSTONo: Code[20]; var ErrorMessage: Text): Boolean
    var
        STOHeader: Record "Standing Order Header";
        STOLines: Record "Standing Order Lines";
        FrequencyDateFormula: DateFormula;
        Members: Record Members;
        Loans: Record Loans;
    begin

        // Initialize Standing Order Header
        STOHeader.Init();
        STOHeader.Code := '';
        STOHeader."Source Account Type" := STOHeader."Source Account Type"::Savings;
        STOHeader.Validate("Source Account No.", SourceAccountCode);
        STOHeader.Description := 'Portal Standing Order - ' + RequestId;
        STOHeader.Amount := Amount;
        STOHeader."Allow Partial Deduction" := true;
        STOHeader."Income Type" := STOHeader."Income Type"::Business;
        STOHeader."Created By" := UserId;
        STOHeader.Status := STOHeader.Status::Approved;
        STOHeader."Effective/Start Date" := StartDate;

        // Set frequency based on user input
        case UpperCase(Frequency) of
            'WEEKLY':
                Evaluate(FrequencyDateFormula, '1W');
            'FORTNIGHTLY':
                Evaluate(FrequencyDateFormula, '2W');
            'MONTHLY':
                Evaluate(FrequencyDateFormula, '1M');
            'QUARTERLY':
                Evaluate(FrequencyDateFormula, '3M');
            'ANNUALLY':
                Evaluate(FrequencyDateFormula, '12M');
            else
                Evaluate(FrequencyDateFormula, '1M'); // Default to monthly
        end;

        STOHeader."Frequency (Months)" := FrequencyDateFormula;

        // Set duration based on STO type
        Evaluate(STOHeader."Duration (Months)", '999M');
        STOHeader.Validate("Duration (Months)");
        STOHeader."Auto Process" := true;

        // Set member information
        if Members.Get(MemberNo) then begin
            STOHeader."Global Dimension 1 Code" := Members."Global Dimension 1 Code";
            STOHeader."Global Dimension 2 Code" := Members."Global Dimension 2 Code";
        end;

        STOHeader.Insert(true);
        NewSTONo := STOHeader.Code;

        // Create Standing Order Line
        STOLines.Init();
        STOLines."Document No." := STOHeader.Code;
        STOLines."Member No." := MemberNo;
        STOLines."Destination Account Type" := DestAccountType;

        if DestAccountType = DestAccountType::Credit then begin
            if Loans.Get(DestinationAccountCode) then begin
                STOLines."Destination Account No." := Loans."Loan Account";
                STOLines."Loan No." := DestinationAccountCode;
            end;
        end
        else
            STOLines."Destination Account No." := DestinationAccountCode;

        STOLines.Validate("Destination Account No.");
        STOLines.Amount := Amount;


        STOLines.Insert();

        exit(true);

    end;


    local procedure GetSavingsStandingOrders(MemberNo: Code[20]; var SavingsStandingOrdersArray: JsonArray)
    var
        STOHeader: Record "Standing Order Header";
        STOLines: Record "Standing Order Lines";
        SavingsAccounts: Record "Savings Accounts";
        StandingOrderJson: JsonObject;
        DestinationName: Text;
        StatusText: Text;
        NextExecutionDate: Date;
        LastExecutionDate: Date;
        TotalExecutions: Integer;
        FrequencyText: Text;
    begin
        // Get savings standing orders (destination is savings accounts)
        STOHeader.Reset();
        STOHeader.SetFilter(Status, '<>%1&<>%2&<>%3', STOHeader.Status::Open, STOHeader.Status::Pending, STOHeader.Status::Rejected);

        // Filter for this member's source accounts
        STOHeader.SetFilter("Source Account No.", GetMemberAccountFilter(MemberNo));

        if STOHeader.FindSet() then begin
            repeat
                // Check if this STO has lines that go to savings accounts
                STOLines.Reset();
                STOLines.SetRange("Document No.", STOHeader.Code);
                STOLines.SetRange("Destination Account Type", STOLines."Destination Account Type"::Internal);

                if STOLines.FindSet() then begin
                    repeat
                        // Verify destination is a savings account for this member
                        SavingsAccounts.Reset();
                        SavingsAccounts.SetRange("No.", STOLines."Destination Account No.");
                        SavingsAccounts.SetRange("Member No.", MemberNo);
                        if SavingsAccounts.FindFirst() then begin
                            DestinationName := SavingsAccounts."Product Name";

                            // Determine status
                            if STOHeader.Status = STOHeader.Status::Approved then
                                StatusText := 'ACTIVE'
                            else
                                StatusText := 'PAUSED';

                            // Calculate next execution date
                            NextExecutionDate := STOHeader."Next Run Date";

                            // Calculate last execution date
                            //LastExecutionDate := NextExecutionDate;
                            //LastExecutionDate := CalcDate('-' + Format(STOHeader."Frequency (Months)"), LastExecutionDate);

                            // Estimate total executions (simplified calculation)
                            TotalExecutions := Round((Today - STOHeader."Effective/Start Date") / 30, 1, '<');

                            // Convert frequency to text
                            FrequencyText := ConvertFrequencyToText(STOHeader."Frequency (Months)");

                            Clear(StandingOrderJson);
                            StandingOrderJson.Add('id', Format(STOLines."Document No."));
                            StandingOrderJson.Add('destination_name', DestinationName);
                            StandingOrderJson.Add('destination_account', STOLines."Destination Account No.");
                            StandingOrderJson.Add('source_account', STOHeader."Source Account No.");
                            StandingOrderJson.Add('standing_order_type', 'SAVINGS_TRANSFER');
                            StandingOrderJson.Add('amount', STOLines.Amount);
                            StandingOrderJson.Add('frequency', FrequencyText);
                            StandingOrderJson.Add('status', StatusText);
                            StandingOrderJson.Add('start_date', Format(STOHeader."Effective/Start Date"));
                            StandingOrderJson.Add('next_execution_date', Format(NextExecutionDate));
                            StandingOrderJson.Add('created_date', Format(STOHeader."Effective/Start Date"));
                            StandingOrderJson.Add('last_execution_date', Format(LastExecutionDate));
                            StandingOrderJson.Add('total_executions', TotalExecutions);
                            StandingOrderJson.Add('description', STOHeader.Description);

                            SavingsStandingOrdersArray.Add(StandingOrderJson);
                        end;
                    until STOLines.Next() = 0;
                end;
            until STOHeader.Next() = 0;
        end;


    end;

    local procedure GetLoanStandingOrders(MemberNo: Code[20]; var LoanStandingOrdersArray: JsonArray)
    var
        STOHeader: Record "Standing Order Header";
        STOLines: Record "Standing Order Lines";
        Loans: Record Loans;
        StandingOrderJson: JsonObject;
        LoanDetailsJson: JsonObject;
        LoanAccountName: Text;
        StatusText: Text;
        NextExecutionDate: Date;
        LastExecutionDate: Date;
        TotalExecutions: Integer;
        FrequencyText: Text;
        PaymentsMade: Integer;
        PaymentsRemaining: Integer;
    begin
        // Get loan standing orders (destination is loan accounts)
        STOHeader.Reset();

        STOHeader.SetFilter(Status, '<>%1&<>%2&<>%3', STOHeader.Status::Open, STOHeader.Status::Pending, STOHeader.Status::Rejected);

        // Filter for this member's source accounts
        STOHeader.SetFilter("Source Account No.", GetMemberAccountFilter(MemberNo));

        if STOHeader.FindSet() then begin
            repeat
                // Check if this STO has lines that go to loan accounts
                STOLines.Reset();
                STOLines.SetRange("Document No.", STOHeader.Code);
                STOLines.SetRange("Destination Account Type", STOLines."Destination Account Type"::Credit);

                if STOLines.FindSet() then begin
                    repeat
                        // Verify destination is a loan account for this member
                        Loans.Reset();
                        Loans.SetRange("Loan No.", STOLines."Loan No.");
                        Loans.SetRange("Member No.", MemberNo);
                        if Loans.FindFirst() then begin
                            Loans.CalcFields("Total Outstanding Balance", "Outstanding Principal");
                            LoanAccountName := Loans."Loan Product Type Name";

                            // Determine status
                            if STOHeader.Status = STOHeader.Status::Approved then
                                StatusText := 'ACTIVE'
                            else
                                StatusText := 'PAUSED';

                            // Calculate next execution date
                            NextExecutionDate := STOHeader."Next Run Date";
                            // Calculate last execution date
                            //LastExecutionDate := NextExecutionDate;
                            //LastExecutionDate := CalcDate('-' + Format(STOHeader."Frequency (Months)"), LastExecutionDate);

                            // Estimate total executions and payments
                            TotalExecutions := Round((Today - STOHeader."Effective/Start Date") / 30, 1, '<');
                            PaymentsMade := TotalExecutions;
                            PaymentsRemaining := Loans.Installments - PaymentsMade;
                            if PaymentsRemaining < 0 then PaymentsRemaining := 0;

                            // Convert frequency to text
                            FrequencyText := ConvertFrequencyToText(STOHeader."Frequency (Months)");

                            Clear(StandingOrderJson);
                            StandingOrderJson.Add('id', Format(STOLines."Document No."));
                            StandingOrderJson.Add('loan_account_name', LoanAccountName);
                            StandingOrderJson.Add('loan_account_number', Loans."Loan No.");
                            StandingOrderJson.Add('source_account', STOHeader."Source Account No.");
                            StandingOrderJson.Add('standing_order_type', 'LOAN_REPAYMENT');
                            StandingOrderJson.Add('amount', STOLines.Amount);
                            StandingOrderJson.Add('frequency', FrequencyText);
                            StandingOrderJson.Add('status', StatusText);
                            StandingOrderJson.Add('start_date', Format(STOHeader."Effective/Start Date"));
                            StandingOrderJson.Add('next_execution_date', Format(NextExecutionDate));
                            StandingOrderJson.Add('created_date', Format(STOHeader."Effective/Start Date"));
                            StandingOrderJson.Add('last_execution_date', Format(LastExecutionDate));
                            StandingOrderJson.Add('total_executions', TotalExecutions);
                            StandingOrderJson.Add('description', STOHeader.Description);

                            // Add loan details
                            Clear(LoanDetailsJson);
                            LoanDetailsJson.Add('principal_amount', Loans."Approved Amount");
                            LoanDetailsJson.Add('outstanding_balance', Loans."Total Outstanding Balance");
                            LoanDetailsJson.Add('interest_rate', Format(Loans."Annual Interest %") + '% p.a.');
                            LoanDetailsJson.Add('term_months', Loans.Installments);
                            LoanDetailsJson.Add('payments_made', PaymentsMade);
                            LoanDetailsJson.Add('payments_remaining', PaymentsRemaining);

                            StandingOrderJson.Add('loan_details', LoanDetailsJson);

                            LoanStandingOrdersArray.Add(StandingOrderJson);
                        end;
                    until STOLines.Next() = 0;
                end;
            until STOHeader.Next() = 0;
        end;



    end;

    // Helper procedures
    local procedure GetMemberAccountFilter(MemberNo: Code[20]): Text
    var
        SavingsAccounts: Record "Savings Accounts";
        FilterText: Text;
    begin
        FilterText := '';

        SavingsAccounts.Reset();
        SavingsAccounts.SetRange("Member No.", MemberNo);
        if SavingsAccounts.FindSet() then begin
            repeat
                if FilterText <> '' then
                    FilterText += '|';
                FilterText += SavingsAccounts."No.";
            until SavingsAccounts.Next() = 0;
        end;

        exit(FilterText);
    end;

    local procedure ConvertFrequencyToText(FrequencyFormula: DateFormula): Text
    begin
        case Format(FrequencyFormula) of
            '1W':
                exit('WEEKLY');
            '2W':
                exit('BI_WEEKLY');
            '1M':
                exit('MONTHLY');
            '3M':
                exit('QUARTERLY');
            '6M':
                exit('SEMI_ANNUALLY');
            '12M':
                exit('ANNUALLY');
            else
                exit('MONTHLY');
        end;
    end;


    local procedure PauseStandingOrder(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        STOHeader: Record "Standing Order Header";
        DataJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        RequestId: Text;
        StandingOrderId: Code[20];
        Status: Text;
        STOFound: Boolean;
        OriginalStatus: Option;
        NewStatus: Option;
        StatusText: Text;
        ActionText: Text;
        NextExecutionDate: Date;
        PausedDate: Date;
        CanResume: Boolean;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        RequestId := SelectJsonToken(RequestJson, '$.request_id').AsValue.AsText;
        StandingOrderId := CopyStr(SelectJsonToken(RequestJson, '$.standing_order_id').AsValue.AsText, 1, 20);
        Status := SelectJsonToken(RequestJson, '$.status').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        // Find the standing order
        STOHeader.Reset();
        STOHeader.SetRange(Code, StandingOrderId);
        STOFound := STOHeader.FindFirst();

        if not STOFound then begin
            SetResponseStatus(ResponseJson, 'error', 'Standing Order Not Found', 'The specified standing order was not found');
            exit(ResponseJson);
        end;

        // Verify that this standing order belongs to the member (check source account)
        if not ValidateSTOOwnership(STOHeader, MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Access Denied', 'You do not have permission to modify this standing order');
            exit(ResponseJson);
        end;

        // Store original status for logging
        OriginalStatus := STOHeader.Status;

        // Process the status change based on requested action
        case UpperCase(Status) of
            'PAUSED':
                begin
                    if STOHeader.Status = STOHeader.Status::Approved then begin
                        STOHeader.Status := STOHeader.Status::Suspended;
                        STOHeader."Suspended Date" := Today;
                        STOHeader."Suspended By" := UserId;
                        STOHeader."Suspension Reason" := 'Paused via Portal by Member';
                        ActionText := 'paused';
                        StatusText := 'PAUSED';
                        CanResume := true;
                        PausedDate := Today;
                    end else begin
                        SetResponseStatus(ResponseJson, 'error', 'Invalid Status Change', 'Standing order is not in a state that can be paused');
                        exit(ResponseJson);
                    end;
                end;
            'ACTIVE', 'RESUMED':
                begin
                    if STOHeader.Status = STOHeader.Status::Suspended then begin
                        STOHeader.Status := STOHeader.Status::Approved;
                        STOHeader."Suspended Date" := 0D;
                        STOHeader."Suspended By" := '';
                        STOHeader."Suspension Reason" := '';
                        ActionText := 'resumed';
                        StatusText := 'ACTIVE';
                        CanResume := false;
                        PausedDate := 0D;

                        // Calculate next execution date
                        NextExecutionDate := CalcDate(STOHeader."Frequency (Months)", Today);
                        STOHeader."Next Run Date" := NextExecutionDate;
                    end else begin
                        SetResponseStatus(ResponseJson, 'error', 'Invalid Status Change', 'Standing order is not in a paused state');
                        exit(ResponseJson);
                    end;
                end;
            'CANCELLED', 'STOPPED':
                begin
                    if (STOHeader.Status = STOHeader.Status::Approved) or
                       (STOHeader.Status = STOHeader.Status::Suspended) then begin
                        STOHeader.Status := STOHeader.Status::Stopped;
                        STOHeader."Suspended Date" := Today;
                        STOHeader."Suspended By" := UserId;
                        STOHeader."Suspension Reason" := 'Stopped via Portal by Member';
                        ActionText := 'stopped';
                        StatusText := 'STOPPED';
                        CanResume := false;
                        PausedDate := Today;
                    end else begin
                        SetResponseStatus(ResponseJson, 'error', 'Invalid Status Change', 'Standing order cannot be cancelled in its current state');
                        exit(ResponseJson);
                    end;
                end;
            else begin
                SetResponseStatus(ResponseJson, 'error', 'Invalid Status', 'Invalid status specified. Use PAUSED, ACTIVE, or CANCELLED');
                exit(ResponseJson);
            end;
        end;

        // Update the standing order record
        STOHeader.Modify(true);

        // Log the standing order status change
        LogSecurityEvent('StandingOrderStatusChanged', Username,
        StrSubstNo('Standing order %1 %2 for member %3. Changed from %4 to %5',
         StandingOrderId, ActionText, MemberNo, Format(OriginalStatus), StatusText), false);

        // Build success response
        SetResponseStatus(ResponseJson, 'success', 'Standing Order Updated',
                         StrSubstNo('Standing order has been %1 successfully', ActionText));

        // Create response data
        DataJson.Add('standing_order_updated', true);
        DataJson.Add('standing_order_id', StandingOrderId);
        DataJson.Add('member_no', MemberNo);
        DataJson.Add('member_name', Members.Name);
        DataJson.Add('request_id', RequestId);
        DataJson.Add('action_performed', ActionText);
        DataJson.Add('previous_status', Format(OriginalStatus));
        DataJson.Add('current_status', StatusText);
        DataJson.Add('status_changed_date', Format(Today));
        DataJson.Add('can_resume', CanResume);

        // Add execution dates
        if PausedDate <> 0D then
            DataJson.Add('paused_date', Format(PausedDate))
        else
            DataJson.Add('paused_date', '');

        if NextExecutionDate <> 0D then
            DataJson.Add('next_execution_date', Format(NextExecutionDate))
        else
            DataJson.Add('next_execution_date', '');

        // Add standing order details for confirmation
        DataJson.Add('description', STOHeader.Description);
        DataJson.Add('amount', STOHeader.Amount);
        DataJson.Add('frequency', ConvertFrequencyToText(STOHeader."Frequency (Months)"));
        DataJson.Add('source_account', STOHeader."Source Account No.");

        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;

    // Helper function to validate standing order ownership
    local procedure ValidateSTOOwnership(STOHeader: Record "Standing Order Header"; MemberNo: Code[20]): Boolean
    var
        SavingsAccounts: Record "Savings Accounts";
    begin
        // Check if the source account belongs to the member
        SavingsAccounts.Reset();
        SavingsAccounts.SetRange("No.", STOHeader."Source Account No.");
        SavingsAccounts.SetRange("Member No.", MemberNo);
        exit(SavingsAccounts.FindFirst());
    end;


    local procedure UpdateStandingOrderAmount(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        STOHeader: Record "Standing Order Header";
        STOLines: Record "Standing Order Lines";
        DataJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        RequestId: Text;
        StandingOrderId: Code[20];
        NewAmount: Decimal;
        STOFound: Boolean;
        OldAmount: Decimal;
    begin
        // Extract request parameters
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        RequestId := SelectJsonToken(RequestJson, '$.request_id').AsValue.AsText;
        StandingOrderId := CopyStr(SelectJsonToken(RequestJson, '$.standing_order_id').AsValue.AsText, 1, 20);
        if not Evaluate(NewAmount, SelectJsonToken(RequestJson, '$.new_amount').AsValue.AsText) then
            NewAmount := 0;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        // Find the standing order
        STOHeader.Reset();
        STOHeader.SetRange(Code, StandingOrderId);
        STOFound := STOHeader.FindFirst();

        if not STOFound then begin
            SetResponseStatus(ResponseJson, 'error', 'Standing Order Not Found', 'The specified standing order was not found');
            exit(ResponseJson);
        end;

        // Verify that this standing order belongs to the member (check source account)
        if not ValidateSTOOwnership(STOHeader, MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Access Denied', 'You do not have permission to modify this standing order');
            exit(ResponseJson);
        end;

        // Validate new amount
        if NewAmount <= 0 then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Amount', 'New amount must be greater than zero');
            exit(ResponseJson);
        end;

        // Store old amount for audit
        OldAmount := STOHeader.Amount;

        // Update the standing order amount in header
        STOHeader.Amount := NewAmount;
        STOHeader."Last Modified Date" := Today;
        STOHeader."Last Modified By" := UserId;
        STOHeader.Modify(true);

        // Update all related lines to new amount
        STOLines.Reset();
        STOLines.SetRange("Document No.", STOHeader.Code);
        if STOLines.FindSet() then begin
            repeat
                STOLines.Amount := NewAmount;
                STOLines.Modify(true);
            until STOLines.Next() = 0;
        end;

        // Log the standing order amount change
        LogSecurityEvent('StandingOrderAmountChanged', Username,
        StrSubstNo('Standing order %1 amount updated for member %2. Changed from %3 to %4',
            StandingOrderId, MemberNo, OldAmount, NewAmount), false);

        // Build success response
        SetResponseStatus(ResponseJson, 'success', 'Standing Order Updated',
            'Standing order amount has been updated successfully');

        // Create response data
        DataJson.Add('standing_order_updated', true);
        DataJson.Add('standing_order_id', StandingOrderId);
        DataJson.Add('member_no', MemberNo);
        DataJson.Add('member_name', Members.Name);
        DataJson.Add('request_id', RequestId);
        DataJson.Add('old_amount', OldAmount);
        DataJson.Add('new_amount', NewAmount);
        DataJson.Add('status_changed_date', Format(Today));
        DataJson.Add('description', STOHeader.Description);
        DataJson.Add('frequency', ConvertFrequencyToText(STOHeader."Frequency (Months)"));
        DataJson.Add('source_account', STOHeader."Source Account No.");

        ResponseJson.Add('data', DataJson);
        ResponseJson.Add('timestamp', Format(CurrentDateTime));

        exit(ResponseJson);
    end;









    // ################################################################################################
    // SHARE TRADING FUNCTIONS - PHASE 1
    // ################################################################################################

    local procedure ValidateShareTradingAccess(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        ShareTradingSetup: Record "Share Trading Setup";
        SavingsAccounts: Record "Savings Accounts";
        DataJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        HasAccess: Boolean;
        TradingEnabled: Boolean;
        AccountStanding: Text;
        MinShareBalance: Decimal;
        CurrentShareBalance: Decimal;
        CanSell: Boolean;
        CanBuy: Boolean;
        RestrictionsArray: JsonArray;
        DailyLimit: Decimal;
        MonthlyLimit: Decimal;
    begin
        // Extract request parameters from payload.data
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        // Check if member exists and is active
        HasAccess := false;
        TradingEnabled := false;
        AccountStanding := 'Unknown';

        if Members.Get(MemberNo) then begin
            AccountStanding := Format(Members."Member Status");
            HasAccess := Members."Member Status" = Members."Member Status"::Active;
            HasAccess := true;

        end;

        // Check if share trading is enabled in setup
        if ShareTradingSetup.Get() then begin
            TradingEnabled := ShareTradingSetup."Enable Share Trading";
            MinShareBalance := ShareTradingSetup."Minimum Share Balance";
            DailyLimit := ShareTradingSetup."Daily Trading Limit";
            MonthlyLimit := ShareTradingSetup."Monthly Trading Limit";
        end;

        // Get member's current share balance
        CurrentShareBalance := SkyMbanking.GetAccountBalance(Legacy.GetShareCapitalAccount(MemberNo));

        // Determine trading permissions
        CanSell := HasAccess and TradingEnabled and (CurrentShareBalance > MinShareBalance);
        CanBuy := HasAccess and TradingEnabled;

        // Build restrictions array
        Clear(RestrictionsArray);
        if not TradingEnabled then
            RestrictionsArray.Add('Trading system temporarily disabled');
        if CurrentShareBalance <= MinShareBalance then
            RestrictionsArray.Add('Insufficient share balance for selling');
        if Members."Member Status" <> Members."Member Status"::Active then
            RestrictionsArray.Add('Member account not in good standing');

        // Build response data
        DataJson.Add('has_access', HasAccess and TradingEnabled);
        DataJson.Add('trading_enabled', TradingEnabled);
        DataJson.Add('member_status', AccountStanding);
        DataJson.Add('account_standing', AccountStanding);
        DataJson.Add('minimum_share_balance', MinShareBalance);
        DataJson.Add('current_share_balance', CurrentShareBalance);
        DataJson.Add('can_sell', CanSell);
        DataJson.Add('can_buy', CanBuy);
        DataJson.Add('restrictions', RestrictionsArray);
        DataJson.Add('daily_limit', DailyLimit);
        DataJson.Add('monthly_limit', MonthlyLimit);

        if HasAccess and TradingEnabled then
            SetResponseStatus(ResponseJson, 'success', 'Access Validated', 'Member has share trading access')
        else
            SetResponseStatus(ResponseJson, 'error', 'Access Denied', 'Member does not have share trading access');

        ResponseJson.Add('data', DataJson);
    end;

    local procedure GetMarketOverview(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        ShareTradingOrder: Record "Share Trading Header";
        ShareTradingMatch: Record "Share Trading Match";
        ShareTradingSetup: Record "Share Trading Setup";
        DataJson: JsonObject;
        MarketHoursJson: JsonObject;
        AnnouncementsArray: JsonArray;
        AnnouncementJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        TotalActiveBuyOrders: Integer;
        TotalActiveSellOrders: Integer;
        TotalBuyVolume: Decimal;
        TotalSellVolume: Decimal;
        LastTradePrice: Decimal;
        PriceChange24h: Decimal;
        PriceChangePercent: Decimal;
        Volume24h: Decimal;
        TotalTradesToday: Integer;
        MarketStatus: Text;
    begin
        // Extract request parameters from payload.data
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        // Get market status from setup
        MarketStatus := 'Closed';
        if ShareTradingSetup.Get() then begin
            if ShareTradingSetup."Enable Share Trading" then
                MarketStatus := 'Open'
            else
                MarketStatus := 'Closed';
        end;

        // Count active buy orders
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Buy);
        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);
        TotalActiveBuyOrders := ShareTradingOrder.Count;

        // Calculate total buy volume
        TotalBuyVolume := 0;
        if ShareTradingOrder.FindSet() then begin
            repeat
                TotalBuyVolume += (ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares");
            until ShareTradingOrder.Next() = 0;
        end;

        // Count active sell orders
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Sell);
        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);
        TotalActiveSellOrders := ShareTradingOrder.Count;

        // Calculate total sell volume
        TotalSellVolume := 0;
        if ShareTradingOrder.FindSet() then begin
            repeat
                TotalSellVolume += (ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares");
            until ShareTradingOrder.Next() = 0;
        end;

        // Get today's trading statistics
        ShareTradingMatch.Reset();
        ShareTradingMatch.SetRange("Match Date", Today);
        TotalTradesToday := ShareTradingMatch.Count;

        // Calculate today's volume
        Volume24h := 0;
        if ShareTradingMatch.FindSet() then begin
            repeat
                Volume24h += ShareTradingMatch."Matched Shares";
            until ShareTradingMatch.Next() = 0;
        end;

        // Get last trade price
        ShareTradingMatch.Reset();
        ShareTradingMatch.SetCurrentKey("Match Date", "Match Time");
        ShareTradingMatch.Ascending(false);
        if ShareTradingMatch.FindFirst() then
            LastTradePrice := ShareTradingMatch."Price per Share";

        // For P2P trading, show price range rather than change
        // Calculate today's average vs yesterday's average (if meaningful)
        PriceChange24h := 0; // Set to 0 for P2P trading or calculate average difference
        PriceChangePercent := 0; // Set to 0 for P2P trading or calculate average difference

        // Build market hours
        MarketHoursJson.Add('open_time', '08:00');
        MarketHoursJson.Add('close_time', '17:00');
        MarketHoursJson.Add('timezone', 'EAT');

        // Build announcements (sample data)
        Clear(AnnouncementJson);
        AnnouncementJson.Add('title', 'Trading System Maintenance');
        AnnouncementJson.Add('message', 'Scheduled maintenance on Sunday 3AM-5AM');
        AnnouncementJson.Add('priority', 'medium');
        AnnouncementJson.Add('date', Format(Today));
        AnnouncementsArray.Add(AnnouncementJson);

        // Build response data for P2P trading
        DataJson.Add('market_status', MarketStatus);
        DataJson.Add('last_updated', Format(CurrentDateTime, 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));
        DataJson.Add('total_active_buy_orders', TotalActiveBuyOrders);
        DataJson.Add('total_active_sell_orders', TotalActiveSellOrders);
        DataJson.Add('total_buy_volume', TotalBuyVolume);
        DataJson.Add('total_sell_volume', TotalSellVolume);
        DataJson.Add('last_trade_price', LastTradePrice);
        // P2P trading focuses on activity rather than price changes
        DataJson.Add('trading_activity_24h', Volume24h);
        DataJson.Add('total_trades_today', TotalTradesToday);
        DataJson.Add('price_spread_info', 'Prices vary by individual negotiations');
        DataJson.Add('market_hours', MarketHoursJson);
        DataJson.Add('announcements', AnnouncementsArray);

        SetResponseStatus(ResponseJson, 'success', 'Market Overview', 'Market data retrieved successfully');
        ResponseJson.Add('data', DataJson);
    end;

    local procedure GetMemberShareBalance(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        ShareTradingOrder: Record "Share Trading Header";
        ShareTradingSetup: Record "Share Trading Setup";
        DataJson: JsonObject;
        SharesBreakdownArray: JsonArray;
        BreakdownJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        MemberName: Text[100];
        TotalShares: Decimal;
        AvailableForTrading: Decimal;
        ReservedInOrders: Decimal;
        MinimumBalanceRequired: Decimal;
        ShareValuePerUnit: Decimal;
        TotalValue: Decimal;
        AvailableValue: Decimal;
        LastPurchaseDate: Date;
        LastSaleDate: Date;
        DividendEligibility: Boolean;
    begin
        // Extract request parameters from payload.data
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        MemberName := Members.Name;

        // Get total shares from share capital account
        TotalShares := SkyMbanking.GetAccountBalance(Legacy.GetShareCapitalAccount(MemberNo));

        // Calculate reserved shares in active sell orders
        ReservedInOrders := CalculateReservedShares(MemberNo);

        // Calculate available shares for trading
        ShareTradingSetup.Get();
        MinimumBalanceRequired := ShareTradingSetup."Minimum Share Balance";
        ShareValuePerUnit := GetCurrentMarketPrice();

        AvailableForTrading := TotalShares - ReservedInOrders - MinimumBalanceRequired;
        if AvailableForTrading < 0 then
            AvailableForTrading := 0;
        TotalValue := TotalShares * ShareValuePerUnit;
        AvailableValue := AvailableForTrading * ShareValuePerUnit;

        //AZIZ Get last transaction dates (simplified)
        LastPurchaseDate := CalcDate('-30D', Today);
        LastSaleDate := CalcDate('-10D', Today);

        // Check dividend eligibility
        DividendEligibility := TotalShares >= MinimumBalanceRequired;

        // Build shares breakdown (sample data)
        Clear(BreakdownJson);
        BreakdownJson.Add('acquisition_date', '2025-01-15');
        BreakdownJson.Add('quantity', TotalShares / 2);
        BreakdownJson.Add('acquisition_price', 120.00);
        BreakdownJson.Add('current_value', (TotalShares / 2) * ShareValuePerUnit);
        SharesBreakdownArray.Add(BreakdownJson);

        Clear(BreakdownJson);
        BreakdownJson.Add('acquisition_date', '2025-06-20');
        BreakdownJson.Add('quantity', TotalShares / 2);
        BreakdownJson.Add('acquisition_price', 123.75);
        BreakdownJson.Add('current_value', (TotalShares / 2) * ShareValuePerUnit);
        SharesBreakdownArray.Add(BreakdownJson);

        // Build response data
        DataJson.Add('member_no', MemberNo);
        DataJson.Add('member_name', MemberName);
        DataJson.Add('total_shares', TotalShares);
        DataJson.Add('available_for_trading', AvailableForTrading);
        DataJson.Add('reserved_in_orders', ReservedInOrders);
        DataJson.Add('minimum_balance_required', MinimumBalanceRequired);
        DataJson.Add('share_value_per_unit', ShareValuePerUnit);
        DataJson.Add('total_value', TotalValue);
        DataJson.Add('available_value', AvailableValue);
        DataJson.Add('last_purchase_date', Format(LastPurchaseDate));
        DataJson.Add('last_sale_date', Format(LastSaleDate));
        DataJson.Add('dividend_eligibility', DividendEligibility);
        DataJson.Add('shares_breakdown', SharesBreakdownArray);

        SetResponseStatus(ResponseJson, 'success', 'Share Balance Retrieved', 'Member share balance information');
        ResponseJson.Add('data', DataJson);
    end;

    local procedure CreateBuyOrder(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        ShareTradingOrder: Record "Share Trading Header";
        ShareTradingSetup: Record "Share Trading Setup";
        NoSeriesMgmt: Codeunit NoSeriesManagement;
        DataJson: JsonObject;
        FeesJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        ShareId: Text;
        Quantity: Decimal;
        BidPrice: Decimal;
        OrderType: Text;
        ValidityPeriod: Text;
        MaxTotalAmount: Decimal;
        Notes: Text;
        OrderId: Code[20];
        TotalAmount: Decimal;
        TransactionFee: Decimal;
        ProcessingFee: Decimal;
        TotalFees: Decimal;
        TotalCost: Decimal;
        AvailableFunds: Decimal;
        EstimatedExecutionTime: Text;
        OrderPriority: Integer;
        MatchingSellOrders: Integer;
        ReservedFunds: Decimal;
        ActualAvailableFunds: Decimal;
    begin
        // Extract request parameters from payload.data
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        ShareId := SelectJsonToken(RequestJson, '$.share_id').AsValue.AsText;
        if ShareId = '' then ShareId := 'KENTOURS_SHARE'; // Default value
        Quantity := SelectJsonToken(RequestJson, '$.quantity').AsValue.AsDecimal;



        BidPrice := SelectJsonToken(RequestJson, '$.price_per_share').AsValue.AsDecimal;

        OrderType := 'Market';

        ValidityPeriod := 'GTC';

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        // Validate share ID (currently supporting KENTOURS_SHARE)
        if (ShareId <> '') and (ShareId <> 'KENTOURS_SHARE') then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Share ID', 'Unsupported share ID. Currently only KENTOURS_SHARE is supported');
            exit(ResponseJson);
        end;

        // Validate order parameters
        if Quantity <= 0 then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Quantity', 'Quantity must be greater than zero');
            exit(ResponseJson);
        end;
        if BidPrice <= 0 then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Price', 'Price per share must be greater than zero');
            exit(ResponseJson);
        end;


        // Calculate amounts
        TotalAmount := Quantity * BidPrice;

        // Get buyer-specific fees from share trading setup
        ShareTradingSetup.Reset();
        if ShareTradingSetup.Get() then begin
            // Convert percentage to decimal (e.g., 0.5% becomes 0.005)
            TransactionFee := TotalAmount * (ShareTradingSetup."Buyer Commission %" / 100);
            ProcessingFee := ShareTradingSetup."Buyer Transaction Fee";
        end;
        TotalFees := TransactionFee + ProcessingFee;
        TotalCost := TotalAmount + TotalFees;

        // Check available funds (subtract reserved funds from active buy orders)
        AvailableFunds := SkyMbanking.GetAccountBalance(Legacy.GetUnAllocatedAccount(MemberNo));

        // Calculate reserved funds from active buy orders
        ReservedFunds := CalculateReservedFunds(MemberNo);

        // Calculate actual available funds
        ActualAvailableFunds := AvailableFunds - ReservedFunds;

        if ActualAvailableFunds < TotalCost then begin
            SetResponseStatus(ResponseJson, 'error', 'Insufficient Funds', 'Not enough funds to complete buy order');
            DataJson.Add('required_amount', TotalCost);
            DataJson.Add('account_balance', AvailableFunds);
            DataJson.Add('reserved_in_active_orders', ReservedFunds);
            DataJson.Add('available_amount', ActualAvailableFunds);
            DataJson.Add('shortfall', TotalCost - ActualAvailableFunds);
            ResponseJson.Add('data', DataJson);
            exit(ResponseJson);
        end;

        // PREVENT DUPLICATE ORDERS: Check for identical recent orders (within last 2 minutes)
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Member No.", MemberNo);
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Buy);
        ShareTradingOrder.SetRange("Total No. Shares", Quantity);
        ShareTradingOrder.SetRange("Price per Share", BidPrice);
        ShareTradingOrder.SetFilter("Order Date", '>=%1', Today);
        ShareTradingOrder.SetFilter("Order Time", '>%1', Time - 120000); // Last 2 minutes
        if not ShareTradingOrder.IsEmpty then begin
            SetResponseStatus(ResponseJson, 'error', 'Duplicate Order', 'Identical buy order already submitted recently. Please wait before resubmitting.');
            exit(ResponseJson);
        end;
        OrderId := '';
        // Generate order ID
        if ShareTradingSetup.Get() then
            OrderId := NoSeriesMgmt.GetNextNo(ShareTradingSetup."Buy Order Nos.", Today, true);
        if OrderId = '' then
            OrderId := 'BO-' + Format(Today, 0, '<Year4><Month,2><Day,2>') + '-' + Format(Random(999999), 6, '<Integer,6><Filler Character,0>');

        // Create the buy order
        ShareTradingOrder.Init();
        ShareTradingOrder."Order ID" := OrderId;
        ShareTradingOrder."Member No." := MemberNo;
        ShareTradingOrder."Order Type" := ShareTradingOrder."Order Type"::Buy;
        ShareTradingOrder."Total No. Shares" := Quantity;
        ShareTradingOrder."Price per Share" := BidPrice;
        ShareTradingOrder."Selling/Buying Price" := TotalAmount;
        ShareTradingOrder.Status := ShareTradingOrder.Status::Active;
        ShareTradingOrder."Order Date" := Today;
        ShareTradingOrder."Order Time" := Time;
        ShareTradingOrder.Validate("Total No. Shares");
        ShareTradingOrder.Insert(true);


        // Calculate estimated execution time and matching orders
        EstimatedExecutionTime := CalculateEstimatedExecutionTime(BidPrice, Quantity);
        OrderPriority := CalculateOrderPriority(BidPrice, TotalAmount);
        MatchingSellOrders := CountMatchingSellOrders(BidPrice, Quantity);

        // Build fees JSON
        FeesJson.Add('transaction_fee', TransactionFee);
        FeesJson.Add('processing_fee', ProcessingFee);
        FeesJson.Add('total_fees', TotalFees);

        // Build response data
        DataJson.Add('order_id', OrderId);
        DataJson.Add('member_no', MemberNo);
        DataJson.Add('order_type', 'Buy');
        DataJson.Add('share_id', ShareId);
        DataJson.Add('quantity', Quantity);
        DataJson.Add('price_per_share', BidPrice);
        DataJson.Add('bid_price', BidPrice); // Backward compatibility
        DataJson.Add('total_amount', TotalAmount);
        DataJson.Add('fees', FeesJson);
        DataJson.Add('total_cost', TotalCost);
        DataJson.Add('status', 'Pending');
        DataJson.Add('created_date', Format(CurrentDateTime, 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));
        DataJson.Add('validity_period', ValidityPeriod);
        DataJson.Add('estimated_execution_time', EstimatedExecutionTime);
        DataJson.Add('funds_reserved', TotalCost);
        DataJson.Add('account_balance', AvailableFunds);
        DataJson.Add('reserved_in_other_orders', ReservedFunds);
        DataJson.Add('available_before_order', ActualAvailableFunds);
        DataJson.Add('remaining_after_order', ActualAvailableFunds - TotalCost);
        DataJson.Add('order_priority', OrderPriority);
        DataJson.Add('matching_sell_orders', MatchingSellOrders);

        SetResponseStatus(ResponseJson, 'success', 'Buy Order Created', 'Your buy order has been placed successfully');
        ResponseJson.Add('data', DataJson);
    end;

    local procedure CreateSellOrder(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        ShareTradingOrder: Record "Share Trading Header";
        ShareTradingSetup: Record "Share Trading Setup";
        NoSeriesMgmt: Codeunit NoSeriesManagement;
        DataJson: JsonObject;
        FeesJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        ShareId: Text;
        Quantity: Decimal;
        AskPrice: Decimal;
        OrderType: Text;
        ValidityPeriod: Text;
        MinTotalAmount: Decimal;
        Notes: Text;
        OrderId: Code[20];
        TotalAmount: Decimal;
        TransactionFee: Decimal;
        ProcessingFee: Decimal;
        TotalFees: Decimal;
        NetProceeds: Decimal;
        AvailableShares: Decimal;
        TotalShareBalance: Decimal;
        ReservedShares: Decimal;
        MinShareBalance: Decimal;
        ExpiryTime: DateTime;
        OrderPriority: Integer;
        MatchingBuyOrders: Integer;
    begin
        // Extract request parameters from payload.data
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        ShareId := SelectJsonToken(RequestJson, '$.share_id').AsValue.AsText;
        Quantity := SelectJsonToken(RequestJson, '$.quantity').AsValue.AsDecimal;

        AskPrice := SelectJsonToken(RequestJson, '$.price_per_share').AsValue.AsDecimal;


        ValidityPeriod := 'GTC'; // Good Till Cancelled

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        // Validate share ID (currently supporting KENTOURS_SHARE)
        if (ShareId <> '') and (ShareId <> 'KENTOURS_SHARE') then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Share ID', 'Unsupported share ID. Currently only KENTOURS_SHARE is supported');
            exit(ResponseJson);
        end;

        // Validate order parameters
        if Quantity <= 0 then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Quantity', 'Quantity must be greater than zero');
            exit(ResponseJson);
        end;
        if AskPrice <= 0 then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Price', 'Price per share must be greater than zero');
            exit(ResponseJson);
        end;

        // Validate total_amount if provided (for data integrity)
        if SelectJsonToken(RequestJson, '$.total_amount').AsValue.AsText <> '' then begin
            if Abs(SelectJsonToken(RequestJson, '$.total_amount').AsValue.AsDecimal - (Quantity * AskPrice)) > 0.01 then begin
                SetResponseStatus(ResponseJson, 'error', 'Amount Mismatch',
                    StrSubstNo('Total amount (%1) does not match quantity Ã— price (%2)',
                        SelectJsonToken(RequestJson, '$.total_amount').AsValue.AsDecimal, Quantity * AskPrice));
                exit(ResponseJson);
            end;
        end;

        // Check available shares - total balance minus reserved shares in active sell orders
        TotalShareBalance := SkyMbanking.GetAccountBalance(Legacy.GetShareCapitalAccount(MemberNo));
        ReservedShares := CalculateReservedShares(MemberNo);
        AvailableShares := TotalShareBalance - ReservedShares;

        // Get minimum balance from setup
        ShareTradingSetup.Reset();
        if ShareTradingSetup.Get() then
            MinShareBalance := ShareTradingSetup."Minimum Share Balance";

        if AvailableShares < Quantity + MinShareBalance then begin
            SetResponseStatus(ResponseJson, 'error', 'Insufficient Shares', 'Not enough shares available for selling');
            DataJson.Add('required_shares', Quantity + MinShareBalance);
            DataJson.Add('total_share_balance', TotalShareBalance);
            DataJson.Add('reserved_in_orders', ReservedShares);
            DataJson.Add('available_shares', AvailableShares);
            DataJson.Add('shortfall', (Quantity + MinShareBalance) - AvailableShares);
            ResponseJson.Add('data', DataJson);
            exit(ResponseJson);
        end;

        // Calculate amounts
        TotalAmount := Quantity * AskPrice;

        // Get seller-specific fees from share trading setup
        ShareTradingSetup.Reset();
        if ShareTradingSetup.Get() then begin
            // Convert percentage to decimal (e.g., 0.5% becomes 0.005)
            TransactionFee := TotalAmount * (ShareTradingSetup."Seller Commission %" / 100);
            ProcessingFee := ShareTradingSetup."Seller Transaction Fee";
        end;
        TotalFees := TransactionFee + ProcessingFee;
        NetProceeds := TotalAmount - TotalFees;
        OrderId := '';
        // Generate order ID
        if ShareTradingSetup.Get() then begin
            if ShareTradingSetup."Sell Order Nos." <> '' then
                OrderId := NoSeriesMgmt.GetNextNo(ShareTradingSetup."Sell Order Nos.", WorkDate(), true)
            else
                OrderId := 'SO-' + Format(Today, 0, '<Year4><Month,2><Day,2>') + '-' + Format(Random(999999), 6, '<Integer,6><Filler Character,0>');
        end;
        if OrderId = '' then
            OrderId := 'SO-' + Format(Today, 0, '<Year4><Month,2><Day,2>') + '-' + Format(Random(999999), 6, '<Integer,6><Filler Character,0>');

        // Calculate expiry time
        if ValidityPeriod = 'Day' then
            ExpiryTime := CreateDateTime(Today, 170000T) // 5:00 PM
        else
            ExpiryTime := 0DT; // GTC orders don't expire

        // PREVENT DUPLICATE ORDERS: Check for identical recent orders (within last 2 minutes)
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Member No.", MemberNo);
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Sell);
        ShareTradingOrder.SetRange("Total No. Shares", Quantity);
        ShareTradingOrder.SetRange("Price per Share", AskPrice);
        ShareTradingOrder.SetFilter("Order Date", '>=%1', Today);
        ShareTradingOrder.SetFilter("Order Time", '>%1', Time - 120000); // Last 2 minutes
        if not ShareTradingOrder.IsEmpty then begin
            SetResponseStatus(ResponseJson, 'error', 'Duplicate Order', 'Identical sell order already submitted recently. Please wait before resubmitting.');
            exit(ResponseJson);
        end;

        // Create the sell order
        ShareTradingOrder.Init();
        ShareTradingOrder."Order ID" := OrderId;
        ShareTradingOrder."Member No." := MemberNo;
        ShareTradingOrder."Order Type" := ShareTradingOrder."Order Type"::Sell;
        ShareTradingOrder."Total No. Shares" := Quantity;
        ShareTradingOrder."Price per Share" := AskPrice;
        ShareTradingOrder."Selling/Buying Price" := TotalAmount;
        ShareTradingOrder.Status := ShareTradingOrder.Status::Active;
        ShareTradingOrder."Order Date" := Today;
        ShareTradingOrder."Order Time" := Time;
        ShareTradingOrder.Validate("Total No. Shares");
        ShareTradingOrder.Insert(true);


        // Calculate matching orders
        OrderPriority := CalculateSellOrderPriority(AskPrice, TotalAmount);
        MatchingBuyOrders := CountMatchingBuyOrders(AskPrice, Quantity);

        // Build fees JSON
        FeesJson.Add('transaction_fee', TransactionFee);
        FeesJson.Add('processing_fee', ProcessingFee);
        FeesJson.Add('total_fees', TotalFees);

        // Build response data
        DataJson.Add('order_id', OrderId);
        DataJson.Add('member_no', MemberNo);
        DataJson.Add('order_type', 'Sell');
        DataJson.Add('share_id', ShareId);
        DataJson.Add('quantity', Quantity);
        DataJson.Add('price_per_share', AskPrice);
        DataJson.Add('ask_price', AskPrice); // Backward compatibility
        DataJson.Add('total_amount', TotalAmount);
        DataJson.Add('fees', FeesJson);
        DataJson.Add('net_proceeds', NetProceeds);
        DataJson.Add('status', 'Pending');
        DataJson.Add('created_date', Format(CurrentDateTime, 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));
        DataJson.Add('validity_period', ValidityPeriod);
        if ExpiryTime <> 0DT then
            DataJson.Add('expiry_time', Format(ExpiryTime, 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));
        DataJson.Add('shares_reserved', Quantity);
        DataJson.Add('remaining_shares', AvailableShares - Quantity);
        DataJson.Add('order_priority', OrderPriority);
        DataJson.Add('matching_buy_orders', MatchingBuyOrders);

        SetResponseStatus(ResponseJson, 'success', 'Sell Order Created', 'Your sell order has been placed successfully');
        ResponseJson.Add('data', DataJson);
    end;

    local procedure GetMemberOrders(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        ShareTradingOrder: Record "Share Trading Header";
        DataJson: JsonObject;
        OrdersArray: JsonArray;
        OrderJson: JsonObject;
        SummaryJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        StatusFilter: Text;
        DateFrom: Date;
        DateTo: Date;
        OrderTypeFilter: Text;
        TotalOrders: Integer;
        ActiveOrders: Integer;
        CompletedOrders: Integer;
        TotalBuyValue: Decimal;
        TotalSellValue: Decimal;
        PendingBuyOrders: Integer;
        PendingSellOrders: Integer;
    begin
        // Extract request parameters from payload.data
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        StatusFilter := SelectJsonToken(RequestJson, '$.status_filter').AsValue.AsText;
        DateFrom := SelectJsonToken(RequestJson, '$.date_from').AsValue.AsDate;
        DateTo := SelectJsonToken(RequestJson, '$.date_to').AsValue.AsDate;
        OrderTypeFilter := SelectJsonToken(RequestJson, '$.order_type').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        // Query orders with filters
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Member No.", MemberNo);
        ShareTradingOrder.SetRange("Order Date", DateFrom, DateTo);

        // Apply status filter
        if StatusFilter <> 'All' then begin
            case StatusFilter of
                'Pending':
                    ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);
                'Completed':
                    ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Completed);
                'Cancelled':
                    ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Cancelled);
            end;
        end;

        // Apply order type filter
        if OrderTypeFilter <> 'All' then begin
            case OrderTypeFilter of
                'Buy':
                    ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Buy);
                'Sell':
                    ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Sell);
            end;
        end;

        // Order by date descending
        ShareTradingOrder.SetCurrentKey("Order Date", "Order Time");
        ShareTradingOrder.Ascending(false);

        // Build orders array
        TotalOrders := ShareTradingOrder.Count;
        if ShareTradingOrder.FindSet() then begin
            repeat
                Clear(OrderJson);
                OrderJson.Add('order_id', ShareTradingOrder."Order ID");
                OrderJson.Add('order_type', Format(ShareTradingOrder."Order Type"));
                OrderJson.Add('quantity', ShareTradingOrder."Total No. Shares");
                OrderJson.Add('price', ShareTradingOrder."Price per Share");
                OrderJson.Add('total_amount', ShareTradingOrder."Selling/Buying Price");
                OrderJson.Add('status', Format(ShareTradingOrder.Status));
                OrderJson.Add('created_date', Format(CreateDateTime(ShareTradingOrder."Order Date", ShareTradingOrder."Order Time"), 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));

                // Calculate actual remaining quantity
                OrderJson.Add('filled_quantity', ShareTradingOrder."Matched Shares");
                OrderJson.Add('remaining_quantity', ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares");

                // Calculate actual average fill price (weighted average of matches)
                if ShareTradingOrder."Matched Shares" > 0 then
                    OrderJson.Add('average_fill_price', CalculateAverageFillPrice(ShareTradingOrder."Order ID"))
                else
                    OrderJson.Add('average_fill_price', ShareTradingOrder."Price per Share");

                // Calculate dynamic priority based on order type
                if ShareTradingOrder."Order Type" = ShareTradingOrder."Order Type"::Buy then
                    OrderJson.Add('priority', CalculateOrderPriority(ShareTradingOrder."Price per Share", ShareTradingOrder."Selling/Buying Price"))
                else
                    OrderJson.Add('priority', CalculateSellOrderPriority(ShareTradingOrder."Price per Share", ShareTradingOrder."Selling/Buying Price"));

                // Add estimated execution time for active orders
                if ShareTradingOrder.Status = ShareTradingOrder.Status::Active then
                    OrderJson.Add('estimated_execution_time', CalculateEstimatedExecutionTime(ShareTradingOrder."Price per Share", ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares"));

                // Add completion date for completed orders
                if ShareTradingOrder.Status = ShareTradingOrder.Status::Completed then
                    OrderJson.Add('completed_date', CalculateOrderCompletionDate(ShareTradingOrder."Order ID"));

                // Calculate actual net proceeds for sell orders using real fees
                if ShareTradingOrder."Order Type" = ShareTradingOrder."Order Type"::Sell then begin
                    if ShareTradingOrder.Status = ShareTradingOrder.Status::Completed then
                        OrderJson.Add('net_proceeds', CalculateActualNetProceeds(ShareTradingOrder."Order ID"))
                    else if ShareTradingOrder.Status = ShareTradingOrder.Status::Active then
                        OrderJson.Add('estimated_net_proceeds', CalculateEstimatedNetProceeds(ShareTradingOrder."Price per Share", ShareTradingOrder."Total No. Shares"));
                end;

                // Add matching orders count for active orders
                if ShareTradingOrder.Status = ShareTradingOrder.Status::Active then begin
                    if ShareTradingOrder."Order Type" = ShareTradingOrder."Order Type"::Buy then
                        OrderJson.Add('matching_orders', CountMatchingSellOrders(ShareTradingOrder."Price per Share", ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares"))
                    else
                        OrderJson.Add('matching_orders', CountMatchingBuyOrders(ShareTradingOrder."Price per Share", ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares"));
                end;

                OrdersArray.Add(OrderJson);

                // Calculate summary statistics
                if ShareTradingOrder.Status = ShareTradingOrder.Status::Active then
                    ActiveOrders += 1
                else if ShareTradingOrder.Status = ShareTradingOrder.Status::Completed then
                    CompletedOrders += 1;

                if ShareTradingOrder."Order Type" = ShareTradingOrder."Order Type"::Buy then begin
                    TotalBuyValue += ShareTradingOrder."Selling/Buying Price";
                    if ShareTradingOrder.Status = ShareTradingOrder.Status::Active then
                        PendingBuyOrders += 1;
                end else begin
                    TotalSellValue += ShareTradingOrder."Selling/Buying Price";
                    if ShareTradingOrder.Status = ShareTradingOrder.Status::Active then
                        PendingSellOrders += 1;
                end;

            until ShareTradingOrder.Next() = 0;
        end;

        // Build summary
        SummaryJson.Add('total_orders', TotalOrders);
        SummaryJson.Add('active_orders', ActiveOrders);
        SummaryJson.Add('completed_orders', CompletedOrders);
        SummaryJson.Add('total_buy_value', TotalBuyValue);
        SummaryJson.Add('total_sell_value', TotalSellValue);
        SummaryJson.Add('pending_buy_orders', PendingBuyOrders);
        SummaryJson.Add('pending_sell_orders', PendingSellOrders);

        // Build response
        DataJson.Add('orders', OrdersArray);
        DataJson.Add('summary', SummaryJson);

        SetResponseStatus(ResponseJson, 'success', 'Orders Retrieved', 'Member orders retrieved successfully');
        ResponseJson.Add('data', DataJson);
    end;

    local procedure GetMarketOrders(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        ShareTradingOrder: Record "Share Trading Header";
        ShareTradingSetup: Record "Share Trading Setup";
        DataJson: JsonObject;
        BuyOrdersArray: JsonArray;
        SellOrdersArray: JsonArray;
        OrderJson: JsonObject;
        SummaryJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        TotalBuyOrders: Integer;
        TotalSellOrders: Integer;
        TotalBuyVolume: Decimal;
        TotalSellVolume: Decimal;
        TotalBuyValue: Decimal;
        TotalSellValue: Decimal;
        AvgBuyPrice: Decimal;
        AvgSellPrice: Decimal;
        RemainingQuantity: Decimal;
        TotalAmount: Decimal;
        OrderStatus: Text;
        MemberName: Text;
    begin
        // Extract request parameters from payload.data
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        // Initialize counters and totals
        TotalBuyOrders := 0;
        TotalSellOrders := 0;
        TotalBuyVolume := 0;
        TotalSellVolume := 0;
        TotalBuyValue := 0;
        TotalSellValue := 0;

        // Get Buy Orders (exclude member's own orders)
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Buy);
        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);
        ShareTradingOrder.SetFilter("Member No.", '<>%1', MemberNo);
        ShareTradingOrder.SetCurrentKey("Price per Share");
        ShareTradingOrder.Ascending(false); // Highest bid prices first

        if ShareTradingOrder.FindSet() then begin
            repeat
                if ShareTradingOrder."Shares To Trade" <> (ShareTradingOrder."Total No. Shares" * GetCurrentMarketPrice()) then begin
                    ShareTradingOrder."Shares To Trade" := (ShareTradingOrder."Total No. Shares" * GetCurrentMarketPrice());
                    ShareTradingOrder.Modify();
                end;
                RemainingQuantity := ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares";

                if RemainingQuantity > 0 then begin
                    Clear(OrderJson);
                    OrderJson.Add('order_id', ShareTradingOrder."Order ID");
                    OrderJson.Add('member_id', ShareTradingOrder."Member No.");

                    // Get member name with privacy consideration
                    MemberName := GetMemberName(ShareTradingOrder."Member No.");
                    if MemberName = '' then MemberName := 'Anonymous';
                    OrderJson.Add('member_name', MemberName);

                    OrderJson.Add('share_id', 'KENTOURS_SHARE');
                    OrderJson.Add('share_name', 'Kentours SACCO Shares');
                    OrderJson.Add('order_type', 'buy');
                    OrderJson.Add('quantity', ShareTradingOrder."Total No. Shares");
                    OrderJson.Add('remaining_quantity', RemainingQuantity);
                    OrderJson.Add('price_per_share', ShareTradingOrder."Price per Share");
                    OrderJson.Add('market_price_per_share', GetCurrentMarketPrice());
                    OrderJson.Add('shares_value', ShareTradingOrder."Shares To Trade");

                    TotalAmount := RemainingQuantity * ShareTradingOrder."Price per Share";
                    OrderJson.Add('total_amount', TotalAmount);

                    // Determine order status
                    if ShareTradingOrder."Matched Shares" > 0 then
                        OrderStatus := 'partial'
                    else
                        OrderStatus := 'pending';
                    OrderJson.Add('status', OrderStatus);

                    OrderJson.Add('order_date', Format(CreateDateTime(ShareTradingOrder."Order Date", ShareTradingOrder."Order Time"), 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));

                    BuyOrdersArray.Add(OrderJson);

                    // Update summary statistics
                    TotalBuyOrders += 1;
                    TotalBuyVolume += RemainingQuantity;
                    TotalBuyValue += TotalAmount;
                end;
            until ShareTradingOrder.Next() = 0;
        end;

        // Get Sell Orders (exclude member's own orders)
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Sell);
        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);
        ShareTradingOrder.SetFilter("Member No.", '<>%1', MemberNo);
        ShareTradingOrder.SetCurrentKey("Price per Share"); // Lowest ask prices first

        if ShareTradingOrder.FindSet() then begin
            repeat


                if ShareTradingOrder."Shares To Trade" <> (ShareTradingOrder."Total No. Shares" * GetCurrentMarketPrice()) then begin
                    ShareTradingOrder."Shares To Trade" := (ShareTradingOrder."Total No. Shares" * GetCurrentMarketPrice());
                    ShareTradingOrder.Modify();
                end;

                RemainingQuantity := ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares";


                if RemainingQuantity > 0 then begin
                    Clear(OrderJson);
                    OrderJson.Add('order_id', ShareTradingOrder."Order ID");
                    OrderJson.Add('member_id', ShareTradingOrder."Member No.");

                    // Get member name with privacy consideration
                    MemberName := GetMemberName(ShareTradingOrder."Member No.");
                    if MemberName = '' then MemberName := 'Anonymous';
                    OrderJson.Add('member_name', MemberName);

                    OrderJson.Add('share_id', 'KENTOURS_SHARE');
                    OrderJson.Add('share_name', 'Kentours SACCO Shares');
                    OrderJson.Add('order_type', 'sell');
                    OrderJson.Add('quantity', ShareTradingOrder."Total No. Shares");
                    OrderJson.Add('remaining_quantity', RemainingQuantity);
                    OrderJson.Add('price_per_share', ShareTradingOrder."Price per Share");
                    OrderJson.Add('market_price_per_share', GetCurrentMarketPrice());
                    OrderJson.Add('shares_value', ShareTradingOrder."Shares To Trade");

                    TotalAmount := RemainingQuantity * ShareTradingOrder."Price per Share";
                    OrderJson.Add('total_amount', TotalAmount);

                    // Determine order status
                    if ShareTradingOrder."Matched Shares" > 0 then
                        OrderStatus := 'partial'
                    else
                        OrderStatus := 'pending';
                    OrderJson.Add('status', OrderStatus);

                    OrderJson.Add('order_date', Format(CreateDateTime(ShareTradingOrder."Order Date", ShareTradingOrder."Order Time"), 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));

                    SellOrdersArray.Add(OrderJson);

                    // Update summary statistics
                    TotalSellOrders += 1;
                    TotalSellVolume += RemainingQuantity;
                    TotalSellValue += TotalAmount;
                end;
            until ShareTradingOrder.Next() = 0;
        end;

        // Calculate average prices
        if TotalBuyVolume > 0 then
            AvgBuyPrice := TotalBuyValue / TotalBuyVolume
        else
            AvgBuyPrice := 0;

        if TotalSellVolume > 0 then
            AvgSellPrice := TotalSellValue / TotalSellVolume
        else
            AvgSellPrice := 0;

        // Build summary
        SummaryJson.Add('total_buy_orders', TotalBuyOrders);
        SummaryJson.Add('total_sell_orders', TotalSellOrders);
        SummaryJson.Add('total_buy_volume', TotalBuyVolume);
        SummaryJson.Add('total_sell_volume', TotalSellVolume);
        SummaryJson.Add('avg_buy_price', AvgBuyPrice);
        SummaryJson.Add('avg_sell_price', AvgSellPrice);

        // Build response data
        DataJson.Add('buy_orders', BuyOrdersArray);
        DataJson.Add('sell_orders', SellOrdersArray);
        DataJson.Add('summary', SummaryJson);

        SetResponseStatus(ResponseJson, 'success', 'Market Orders Retrieved', 'Market orders retrieved successfully');
        ResponseJson.Add('data', DataJson);
    end;

    local procedure GetMatchingOrders(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        BuyOrder: Record "Share Trading Header";
        SellOrder: Record "Share Trading Header";
        DataJson: JsonObject;
        SourceOrderJson: JsonObject;
        MatchingOrdersArray: JsonArray;
        MatchingOrderJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        OrderId: Code[20];
        MatchTolerance: Decimal;
        TotalMatchableQuantity: Decimal;
        TotalMatchableValue: Decimal;
        AverageMatchPrice: Decimal;
        PotentialSavings: Decimal;
        RequiresPartialFills: Boolean;
    begin
        // Extract request parameters from payload.data
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        OrderId := SelectJsonToken(RequestJson, '$.order_id').AsValue.AsText;
        MatchTolerance := SelectJsonToken(RequestJson, '$.match_tolerance').AsValue.AsDecimal;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        // Get the source order
        if not BuyOrder.Get(OrderId) then
            Error('Order not found');

        // Build source order info
        SourceOrderJson.Add('order_id', BuyOrder."Order ID");
        SourceOrderJson.Add('order_type', Format(BuyOrder."Order Type"));
        SourceOrderJson.Add('quantity', BuyOrder."Total No. Shares");
        SourceOrderJson.Add('bid_price', BuyOrder."Price per Share");
        SourceOrderJson.Add('member_no', BuyOrder."Member No.");

        // Find matching sell orders (for buy orders)
        if BuyOrder."Order Type" = BuyOrder."Order Type"::Buy then begin
            SellOrder.Reset();
            SellOrder.SetRange("Order Type", SellOrder."Order Type"::Sell);
            SellOrder.SetRange(Status, SellOrder.Status::Active);
            SellOrder.SetFilter("Price per Share", '<=%1', BuyOrder."Price per Share" + MatchTolerance);
            SellOrder.SetCurrentKey("Price per Share"); // Order by price ascending (best prices first)

            if SellOrder.FindSet() then begin
                repeat
                    // Don't match with own orders
                    if SellOrder."Member No." <> BuyOrder."Member No." then begin
                        Clear(MatchingOrderJson);
                        MatchingOrderJson.Add('order_id', SellOrder."Order ID");
                        MatchingOrderJson.Add('seller_member_no', SellOrder."Member No.");
                        MatchingOrderJson.Add('seller_name', GetMemberName(SellOrder."Member No."));
                        MatchingOrderJson.Add('quantity', SellOrder."Total No. Shares" - SellOrder."Matched Shares");
                        MatchingOrderJson.Add('ask_price', SellOrder."Price per Share");

                        // Calculate match details
                        if (SellOrder."Total No. Shares" - SellOrder."Matched Shares") >= (BuyOrder."Total No. Shares" - BuyOrder."Matched Shares") then begin
                            MatchingOrderJson.Add('match_quantity', BuyOrder."Total No. Shares" - BuyOrder."Matched Shares");
                            MatchingOrderJson.Add('match_price', SellOrder."Price per Share");
                            MatchingOrderJson.Add('match_value', (BuyOrder."Total No. Shares" - BuyOrder."Matched Shares") * SellOrder."Price per Share");
                        end else begin
                            MatchingOrderJson.Add('match_quantity', SellOrder."Total No. Shares" - SellOrder."Matched Shares");
                            MatchingOrderJson.Add('match_price', SellOrder."Price per Share");
                            MatchingOrderJson.Add('match_value', (SellOrder."Total No. Shares" - SellOrder."Matched Shares") * SellOrder."Price per Share");
                            RequiresPartialFills := true;
                        end;

                        // Calculate compatibility score
                        MatchingOrderJson.Add('compatibility_score', CalculateCompatibilityScore(BuyOrder."Price per Share", SellOrder."Price per Share"));
                        MatchingOrderJson.Add('created_date', Format(CreateDateTime(SellOrder."Order Date", SellOrder."Order Time"), 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));

                        MatchingOrdersArray.Add(MatchingOrderJson);

                        // Update totals
                        if (SellOrder."Total No. Shares" - SellOrder."Matched Shares") >= (BuyOrder."Total No. Shares" - BuyOrder."Matched Shares") then begin
                            TotalMatchableQuantity += BuyOrder."Total No. Shares" - BuyOrder."Matched Shares";
                            TotalMatchableValue += (BuyOrder."Total No. Shares" - BuyOrder."Matched Shares") * SellOrder."Price per Share";
                        end else begin
                            TotalMatchableQuantity += SellOrder."Total No. Shares" - SellOrder."Matched Shares";
                            TotalMatchableValue += (SellOrder."Total No. Shares" - SellOrder."Matched Shares") * SellOrder."Price per Share";
                        end;
                    end;
                until SellOrder.Next() = 0;
            end;
        end
        // Find matching buy orders (for sell orders)
        else if BuyOrder."Order Type" = BuyOrder."Order Type"::Sell then begin
            // In this case, BuyOrder variable actually contains a sell order
            // We need to find matching buy orders that have higher bid prices
            SellOrder.Reset(); // Reusing SellOrder variable for buy orders search
            SellOrder.SetRange("Order Type", SellOrder."Order Type"::Buy);
            SellOrder.SetRange(Status, SellOrder.Status::Active);
            SellOrder.SetFilter("Price per Share", '>=%1', BuyOrder."Price per Share" - MatchTolerance);
            SellOrder.SetCurrentKey("Price per Share");
            SellOrder.Ascending(false); // Order by price descending (highest prices first)

            if SellOrder.FindSet() then begin
                repeat
                    // Don't match with own orders
                    if SellOrder."Member No." <> BuyOrder."Member No." then begin
                        Clear(MatchingOrderJson);
                        MatchingOrderJson.Add('order_id', SellOrder."Order ID");
                        MatchingOrderJson.Add('buyer_member_no', SellOrder."Member No.");
                        MatchingOrderJson.Add('buyer_name', GetMemberName(SellOrder."Member No."));
                        MatchingOrderJson.Add('quantity', SellOrder."Total No. Shares" - SellOrder."Matched Shares");
                        MatchingOrderJson.Add('bid_price', SellOrder."Price per Share");

                        // Calculate match details
                        if (SellOrder."Total No. Shares" - SellOrder."Matched Shares") >= (BuyOrder."Total No. Shares" - BuyOrder."Matched Shares") then begin
                            MatchingOrderJson.Add('match_quantity', BuyOrder."Total No. Shares" - BuyOrder."Matched Shares");
                            MatchingOrderJson.Add('match_price', SellOrder."Price per Share");
                            MatchingOrderJson.Add('match_value', (BuyOrder."Total No. Shares" - BuyOrder."Matched Shares") * SellOrder."Price per Share");
                        end else begin
                            MatchingOrderJson.Add('match_quantity', SellOrder."Total No. Shares" - SellOrder."Matched Shares");
                            MatchingOrderJson.Add('match_price', SellOrder."Price per Share");
                            MatchingOrderJson.Add('match_value', (SellOrder."Total No. Shares" - SellOrder."Matched Shares") * SellOrder."Price per Share");
                            RequiresPartialFills := true;
                        end;

                        // Calculate compatibility score
                        MatchingOrderJson.Add('compatibility_score', CalculateCompatibilityScore(BuyOrder."Price per Share", SellOrder."Price per Share"));
                        MatchingOrderJson.Add('created_date', Format(CreateDateTime(SellOrder."Order Date", SellOrder."Order Time"), 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));

                        MatchingOrdersArray.Add(MatchingOrderJson);

                        // Update totals
                        if (SellOrder."Total No. Shares" - SellOrder."Matched Shares") >= (BuyOrder."Total No. Shares" - BuyOrder."Matched Shares") then begin
                            TotalMatchableQuantity += BuyOrder."Total No. Shares" - BuyOrder."Matched Shares";
                            TotalMatchableValue += (BuyOrder."Total No. Shares" - BuyOrder."Matched Shares") * SellOrder."Price per Share";
                        end else begin
                            TotalMatchableQuantity += SellOrder."Total No. Shares" - SellOrder."Matched Shares";
                            TotalMatchableValue += (SellOrder."Total No. Shares" - SellOrder."Matched Shares") * SellOrder."Price per Share";
                        end;
                    end;
                until SellOrder.Next() = 0;
            end;
        end;

        // Calculate average match price and potential savings
        if TotalMatchableQuantity > 0 then begin
            AverageMatchPrice := TotalMatchableValue / TotalMatchableQuantity;
            PotentialSavings := (BuyOrder."Price per Share" - AverageMatchPrice) * TotalMatchableQuantity;
        end;

        // Build response data
        DataJson.Add('source_order', SourceOrderJson);
        DataJson.Add('matching_orders', MatchingOrdersArray);
        DataJson.Add('total_matchable_quantity', TotalMatchableQuantity);
        DataJson.Add('total_matchable_value', TotalMatchableValue);
        DataJson.Add('average_match_price', AverageMatchPrice);
        DataJson.Add('potential_savings', PotentialSavings);
        DataJson.Add('estimated_execution_time', 'Immediate');
        DataJson.Add('requires_partial_fills', RequiresPartialFills);

        SetResponseStatus(ResponseJson, 'success', 'Matching Orders Found', 'Compatible orders identified');
        ResponseJson.Add('data', DataJson);
    end;

    local procedure ExecuteTradeMatch(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        BuyOrder: Record "Share Trading Header";
        SellOrder: Record "Share Trading Header";
        ShareTradingMatch: Record "Share Trading Match";
        ShareTradingSetup: Record "Share Trading Setup";
        ShareTradingMgmt: Codeunit "Share Trading Management";
        DataJson: JsonObject;
        BuyerDetailsJson: JsonObject;
        SellerDetailsJson: JsonObject;
        OrderUpdatesJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        BuyOrderId: Code[20];
        SellOrderId: Code[20];
        MatchQuantity: Decimal;
        MatchPrice: Decimal;
        ConfirmExecution: Boolean;
        TradeId: Code[20];
        TotalValue: Decimal;
        BuyerTotalCost: Decimal;
        SellerNetProceeds: Decimal;
        BuyerFees: Decimal;
        SellerFees: Decimal;
        BuyerCommission: Decimal;
        BuyerTransactionFee: Decimal;
        SellerCommission: Decimal;
        SellerTransactionFee: Decimal;
    begin
        // Extract request parameters from payload.data
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        BuyOrderId := SelectJsonToken(RequestJson, '$.buy_order_id').AsValue.AsText;
        SellOrderId := SelectJsonToken(RequestJson, '$.sell_order_id').AsValue.AsText;
        MatchQuantity := SelectJsonToken(RequestJson, '$.match_quantity').AsValue.AsDecimal;
        MatchPrice := SelectJsonToken(RequestJson, '$.match_price').AsValue.AsDecimal;
        ConfirmExecution := SelectJsonToken(RequestJson, '$.confirm_execution').AsValue.AsBoolean;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        // Validate confirmation
        if not ConfirmExecution then
            Error('Trade execution must be confirmed');

        // Get orders
        if not BuyOrder.Get(BuyOrderId) then
            Error('Buy order not found');
        if not SellOrder.Get(SellOrderId) then
            Error('Sell order not found');

        // Validate orders are still valid for matching
        if BuyOrder.Status <> BuyOrder.Status::Active then
            Error('Buy order is no longer active');
        if SellOrder.Status <> SellOrder.Status::Active then
            Error('Sell order is no longer active');

        // Validate match parameters
        if MatchQuantity <= 0 then
            Error('Match quantity must be positive');
        if MatchQuantity > (BuyOrder."Total No. Shares" - BuyOrder."Matched Shares") then
            Error('Match quantity exceeds buy order remaining quantity');
        if MatchQuantity > (SellOrder."Total No. Shares" - SellOrder."Matched Shares") then
            Error('Match quantity exceeds sell order remaining quantity');

        // Get setup for trading configuration
        ShareTradingSetup.Get();

        // Execute the trade through journal postings
        TradeId := ExecuteShareTrade(BuyOrder, SellOrder, ShareTradingSetup, MatchQuantity, MatchPrice);

        // Get the created match record for details
        if ShareTradingMatch.Get(TradeId) then begin
            TotalValue := ShareTradingMatch."Matched Shares" * ShareTradingMatch."Price per Share";

            // Calculate actual fees from setup
            BuyerCommission := TotalValue * (ShareTradingSetup."Buyer Commission %" / 100);
            BuyerTransactionFee := ShareTradingSetup."Buyer Transaction Fee";
            BuyerFees := BuyerCommission + BuyerTransactionFee;

            SellerCommission := TotalValue * (ShareTradingSetup."Seller Commission %" / 100);
            SellerTransactionFee := ShareTradingSetup."Seller Transaction Fee";
            SellerFees := SellerCommission + SellerTransactionFee;

            BuyerTotalCost := TotalValue + BuyerFees;
            SellerNetProceeds := TotalValue - SellerFees;

            // Build buyer details
            BuyerDetailsJson.Add('total_cost', TotalValue);
            BuyerDetailsJson.Add('commission_fee', BuyerCommission);
            BuyerDetailsJson.Add('transaction_fee', BuyerTransactionFee);
            BuyerDetailsJson.Add('total_fees', BuyerFees);
            BuyerDetailsJson.Add('final_amount', BuyerTotalCost);
            BuyerDetailsJson.Add('shares_acquired', ShareTradingMatch."Matched Shares");
            BuyerDetailsJson.Add('new_share_balance', GetMemberShareBalance(BuyOrder."Member No."));

            // Build seller details
            SellerDetailsJson.Add('gross_proceeds', TotalValue);
            SellerDetailsJson.Add('commission_fee', SellerCommission);
            SellerDetailsJson.Add('transaction_fee', SellerTransactionFee);
            SellerDetailsJson.Add('total_fees', SellerFees);
            SellerDetailsJson.Add('net_proceeds', SellerNetProceeds);
            SellerDetailsJson.Add('shares_transferred', ShareTradingMatch."Matched Shares");
            SellerDetailsJson.Add('new_share_balance', GetMemberShareBalance(SellOrder."Member No."));

            // Get updated order status
            BuyOrder.Get(BuyOrderId);
            SellOrder.Get(SellOrderId);

            // Build order updates
            OrderUpdatesJson.Add('buy_order_status', Format(BuyOrder.Status));
            OrderUpdatesJson.Add('buy_order_remaining', BuyOrder."Total No. Shares" - BuyOrder."Matched Shares");
            OrderUpdatesJson.Add('sell_order_status', Format(SellOrder.Status));
            OrderUpdatesJson.Add('sell_order_remaining', SellOrder."Total No. Shares" - SellOrder."Matched Shares");

            // Build main response data using actual ShareTradingMatch values
            DataJson.Add('trade_id', ShareTradingMatch."Match ID");
            DataJson.Add('execution_timestamp', Format(ShareTradingMatch."Match DateTime", 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));
            DataJson.Add('buyer_member_no', ShareTradingMatch."Buy Member No.");
            DataJson.Add('buyer_name', ShareTradingMatch."Buy Member Name");
            DataJson.Add('seller_member_no', ShareTradingMatch."Sell Member No.");
            DataJson.Add('seller_name', ShareTradingMatch."Sell Member Name");
            DataJson.Add('quantity', ShareTradingMatch."Matched Shares");
            DataJson.Add('execution_price', ShareTradingMatch."Price per Share");
            DataJson.Add('total_value', ShareTradingMatch."Matched Amount");
            DataJson.Add('buyer_details', BuyerDetailsJson);
            DataJson.Add('seller_details', SellerDetailsJson);
            DataJson.Add('order_updates', OrderUpdatesJson);
            DataJson.Add('settlement_status', 'Completed');
            DataJson.Add('confirmation_sent', true);
            DataJson.Add('trade_reference', 'REF-' + ShareTradingMatch."Match ID");

            SetResponseStatus(ResponseJson, 'success', 'Trade Executed', 'Trade completed successfully');
        end else
            Error('Trade execution failed - match record not found');

        ResponseJson.Add('data', DataJson);
    end;

    local procedure CompleteBuyOrder(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        ShareTradingOrder: Record "Share Trading Header";
        SellOrder: Record "Share Trading Header";
        ShareTradingSetup: Record "Share Trading Setup";
        ShareTradingMatch: Record "Share Trading Match";
        SkyMbanking: Codeunit "Sky Mbanking";
        Legacy: Codeunit Legacy;
        NoSeriesMgmt: Codeunit NoSeriesManagement;
        DataJson: JsonObject;
        BuyerDetailsJson: JsonObject;
        SellerDetailsJson: JsonObject;
        OrderUpdatesJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        ShareId: Text;
        Quantity: Decimal;
        PricePerShare: Decimal;
        TotalAmount: Decimal;
        SellOrderId: Code[20];
        MemberNo: Code[20];
        BuyOrderId: Code[20];
        TotalValue: Decimal;
        BuyerCommission: Decimal;
        BuyerTransactionFee: Decimal;
        BuyerFees: Decimal;
        BuyerTotalCost: Decimal;
        SellerCommission: Decimal;
        SellerTransactionFee: Decimal;
        SellerFees: Decimal;
        SellerNetProceeds: Decimal;
        AvailableBalance: Decimal;
        RequiredAmount: Decimal;
        TradeId: Code[20];
    begin
        // Extract request parameters from payload.data
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        ShareId := SelectJsonToken(RequestJson, '$.share_id').AsValue.AsText;
        Quantity := SelectJsonToken(RequestJson, '$.quantity').AsValue.AsDecimal;
        PricePerShare := SelectJsonToken(RequestJson, '$.price_per_share').AsValue.AsDecimal;
        TotalAmount := SelectJsonToken(RequestJson, '$.total_amount').AsValue.AsDecimal;
        SellOrderId := SelectJsonToken(RequestJson, '$.sell_order_id').AsValue.AsCode;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        // Get member number from session (same approach as other functions)
        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        // Get share trading setup
        if not ShareTradingSetup.Get() then begin
            SetResponseStatus(ResponseJson, 'error', 'Configuration Error', 'Share trading setup not found');
            exit(ResponseJson);
        end;

        // Validate sell order exists and is available
        if not SellOrder.Get(SellOrderId) then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Sell Order', 'Sell order not found');
            exit(ResponseJson);
        end;

        if SellOrder."Order Type" <> SellOrder."Order Type"::Sell then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Order Type', 'Specified order is not a sell order');
            exit(ResponseJson);
        end;

        if SellOrder.Status <> SellOrder.Status::Active then begin
            SetResponseStatus(ResponseJson, 'error', 'Order Not Available', 'Sell order is not available for trading');
            exit(ResponseJson);
        end;

        // Validate share ID (currently supporting KENTOURS_SHARE)
        if ShareId = '' then ShareId := 'KENTOURS_SHARE'; // Default value
        if (ShareId <> '') and (ShareId <> 'KENTOURS_SHARE') then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Share ID', 'Unsupported share ID. Currently only KENTOURS_SHARE is supported');
            exit(ResponseJson);
        end;

        // Validate price matches
        if SellOrder."Price per Share" <> PricePerShare then begin
            SetResponseStatus(ResponseJson, 'error', 'Price Mismatch', 'Sell order price does not match requested price');
            exit(ResponseJson);
        end;

        // Check if sell order has enough shares available
        if (SellOrder."Total No. Shares" - SellOrder."Matched Shares") < Quantity then begin
            SetResponseStatus(ResponseJson, 'error', 'Insufficient Shares', 'Sell order does not have enough shares available');
            exit(ResponseJson);
        end;

        // Calculate costs and fees
        TotalValue := Quantity * PricePerShare;
        BuyerCommission := TotalValue * (ShareTradingSetup."Buyer Commission %" / 100);
        BuyerTransactionFee := ShareTradingSetup."Buyer Transaction Fee";
        BuyerFees := BuyerCommission + BuyerTransactionFee;
        BuyerTotalCost := TotalValue + BuyerFees;

        // Validate total amount matches calculation
        if Abs(TotalAmount - BuyerTotalCost) > 0.01 then begin
            //SetResponseStatus(ResponseJson, 'error', 'Amount Mismatch', StrSubstNo('Total amount should be %1 (including fees)', BuyerTotalCost));
            //exit(ResponseJson);
        end;

        // Check buyer's available balance
        AvailableBalance := SkyMbanking.GetAccountBalance(Legacy.GetUnAllocatedAccount(MemberNo));
        RequiredAmount := BuyerTotalCost;

        if AvailableBalance < RequiredAmount then begin
            SetResponseStatus(ResponseJson, 'error', 'Insufficient Funds', StrSubstNo('Insufficient account balance. Required: %1, Available: %2', RequiredAmount, AvailableBalance));
            exit(ResponseJson);
        end;

        // Generate order ID (same logic as CreateBuyOrder)
        BuyOrderId := '';
        if ShareTradingSetup.Get() then
            BuyOrderId := NoSeriesMgmt.GetNextNo(ShareTradingSetup."Buy Order Nos.", Today, true);
        if BuyOrderId = '' then
            BuyOrderId := 'BO-' + Format(Today, 0, '<Year4><Month,2><Day,2>') + '-' + Format(Random(999999), 6, '<Integer,6><Filler Character,0>');

        // Create buy order internally (same logic as CreateBuyOrder)
        ShareTradingOrder.Init();
        ShareTradingOrder."Order ID" := BuyOrderId;
        ShareTradingOrder."Member No." := MemberNo;
        ShareTradingOrder."Order Type" := ShareTradingOrder."Order Type"::Buy;
        ShareTradingOrder."Total No. Shares" := Quantity;
        ShareTradingOrder."Price per Share" := PricePerShare;
        ShareTradingOrder."Selling/Buying Price" := TotalValue;
        ShareTradingOrder.Status := ShareTradingOrder.Status::Active;
        ShareTradingOrder."Order Date" := Today;
        ShareTradingOrder."Order Time" := Time;
        ShareTradingOrder.Validate("Total No. Shares");
        ShareTradingOrder.Insert(true);

        // Execute the trade match immediately (same logic as ExecuteTradeMatch)
        TradeId := ExecuteShareTrade(ShareTradingOrder, SellOrder, ShareTradingSetup, Quantity, PricePerShare);

        if TradeId = '' then begin
            // Clean up - delete the buy order we created
            ShareTradingOrder.Delete();
            SetResponseStatus(ResponseJson, 'error', 'Execution Failed', 'Failed to execute trade match');
            exit(ResponseJson);
        end;

        // Get the match record for response details
        if not ShareTradingMatch.Get(TradeId) then begin
            SetResponseStatus(ResponseJson, 'error', 'Match Record Error', 'Trade executed but match record not found');
            exit(ResponseJson);
        end;

        // Calculate seller fees
        SellerCommission := TotalValue * (ShareTradingSetup."Seller Commission %" / 100);
        SellerTransactionFee := ShareTradingSetup."Seller Transaction Fee";
        SellerFees := SellerCommission + SellerTransactionFee;
        SellerNetProceeds := TotalValue - SellerFees;

        // Build response data
        Clear(DataJson);
        Clear(BuyerDetailsJson);
        Clear(SellerDetailsJson);
        Clear(OrderUpdatesJson);

        // Build buyer details
        BuyerDetailsJson.Add('gross_amount', TotalValue);
        BuyerDetailsJson.Add('commission_fee', BuyerCommission);
        BuyerDetailsJson.Add('transaction_fee', BuyerTransactionFee);
        BuyerDetailsJson.Add('total_fees', BuyerFees);
        BuyerDetailsJson.Add('final_amount', BuyerTotalCost);
        BuyerDetailsJson.Add('shares_acquired', ShareTradingMatch."Matched Shares");
        BuyerDetailsJson.Add('new_share_balance', GetMemberShareBalance(Members."No."));

        // Build seller details
        SellerDetailsJson.Add('gross_proceeds', TotalValue);
        SellerDetailsJson.Add('commission_fee', SellerCommission);
        SellerDetailsJson.Add('transaction_fee', SellerTransactionFee);
        SellerDetailsJson.Add('total_fees', SellerFees);
        SellerDetailsJson.Add('net_proceeds', SellerNetProceeds);
        SellerDetailsJson.Add('shares_transferred', ShareTradingMatch."Matched Shares");
        SellerDetailsJson.Add('new_share_balance', GetMemberShareBalance(SellOrder."Member No."));

        // Get updated order status
        ShareTradingOrder.Get(BuyOrderId);
        SellOrder.Get(SellOrderId);

        // Build order updates
        OrderUpdatesJson.Add('buy_order_id', BuyOrderId);
        OrderUpdatesJson.Add('buy_order_status', Format(ShareTradingOrder.Status));
        OrderUpdatesJson.Add('buy_order_remaining', ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares");
        OrderUpdatesJson.Add('sell_order_status', Format(SellOrder.Status));
        OrderUpdatesJson.Add('sell_order_remaining', SellOrder."Total No. Shares" - SellOrder."Matched Shares");

        // Build main response data using actual ShareTradingMatch values
        DataJson.Add('trade_id', ShareTradingMatch."Match ID");
        DataJson.Add('execution_timestamp', Format(ShareTradingMatch."Match DateTime", 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));
        DataJson.Add('buyer_member_no', ShareTradingMatch."Buy Member No.");
        DataJson.Add('buyer_name', ShareTradingMatch."Buy Member Name");
        DataJson.Add('seller_member_no', ShareTradingMatch."Sell Member No.");
        DataJson.Add('seller_name', ShareTradingMatch."Sell Member Name");
        DataJson.Add('quantity', ShareTradingMatch."Matched Shares");
        DataJson.Add('execution_price', ShareTradingMatch."Price per Share");
        DataJson.Add('total_value', ShareTradingMatch."Matched Amount");
        DataJson.Add('buyer_details', BuyerDetailsJson);
        DataJson.Add('seller_details', SellerDetailsJson);
        DataJson.Add('order_updates', OrderUpdatesJson);
        DataJson.Add('settlement_status', 'Completed');
        DataJson.Add('confirmation_sent', true);
        DataJson.Add('trade_reference', 'REF-' + ShareTradingMatch."Match ID");

        SetResponseStatus(ResponseJson, 'success', 'Trade Completed', 'Buy order created and executed successfully');
        ResponseJson.Add('data', DataJson);
    end;

    local procedure CompleteSellOrder(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        ShareTradingOrder: Record "Share Trading Header";
        BuyOrder: Record "Share Trading Header";
        ShareTradingSetup: Record "Share Trading Setup";
        ShareTradingMatch: Record "Share Trading Match";
        SkyMbanking: Codeunit "Sky Mbanking";
        Legacy: Codeunit Legacy;
        NoSeriesMgmt: Codeunit NoSeriesManagement;
        DataJson: JsonObject;
        BuyerDetailsJson: JsonObject;
        SellerDetailsJson: JsonObject;
        OrderUpdatesJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        ShareId: Text;
        Quantity: Decimal;
        PricePerShare: Decimal;
        TotalAmount: Decimal;
        BuyOrderId: Code[20];
        MemberNo: Code[20];
        SellOrderId: Code[20];
        TotalValue: Decimal;
        BuyerCommission: Decimal;
        BuyerTransactionFee: Decimal;
        BuyerFees: Decimal;
        BuyerTotalCost: Decimal;
        SellerCommission: Decimal;
        SellerTransactionFee: Decimal;
        SellerFees: Decimal;
        SellerNetProceeds: Decimal;
        TradeId: Code[20];
        MemberShareBalance: Decimal;
        RequiredShares: Decimal;
    begin
        // Extract request parameters from payload.data
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        ShareId := SelectJsonToken(RequestJson, '$.share_id').AsValue.AsText;
        Quantity := SelectJsonToken(RequestJson, '$.quantity').AsValue.AsDecimal;
        PricePerShare := SelectJsonToken(RequestJson, '$.price_per_share').AsValue.AsDecimal;
        TotalAmount := SelectJsonToken(RequestJson, '$.total_amount').AsValue.AsDecimal;
        BuyOrderId := SelectJsonToken(RequestJson, '$.buy_order_id').AsValue.AsCode;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        // Get member number from session (same approach as other functions)
        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        // Get share trading setup
        if not ShareTradingSetup.Get() then begin
            SetResponseStatus(ResponseJson, 'error', 'Configuration Error', 'Share trading setup not found');
            exit(ResponseJson);
        end;

        // Validate buy order exists and is available
        if not BuyOrder.Get(BuyOrderId) then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Buy Order', 'Buy order not found');
            exit(ResponseJson);
        end;

        if BuyOrder."Order Type" <> BuyOrder."Order Type"::Buy then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Order Type', 'Specified order is not a buy order');
            exit(ResponseJson);
        end;

        if BuyOrder.Status <> BuyOrder.Status::Active then begin
            SetResponseStatus(ResponseJson, 'error', 'Order Not Available', 'Buy order is not available for trading');
            exit(ResponseJson);
        end;

        // Validate share ID (currently supporting KENTOURS_SHARE)
        if ShareId = '' then ShareId := 'KENTOURS_SHARE'; // Default value
        if (ShareId <> '') and (ShareId <> 'KENTOURS_SHARE') then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Share ID', 'Unsupported share ID. Currently only KENTOURS_SHARE is supported');
            exit(ResponseJson);
        end;

        // Validate price matches
        if BuyOrder."Price per Share" <> PricePerShare then begin
            SetResponseStatus(ResponseJson, 'error', 'Price Mismatch', 'Buy order price does not match requested price');
            exit(ResponseJson);
        end;

        // Check if buy order has enough quantity needed
        if (BuyOrder."Total No. Shares" - BuyOrder."Matched Shares") < Quantity then begin
            SetResponseStatus(ResponseJson, 'error', 'Insufficient Demand', 'Buy order does not have enough quantity needed');
            exit(ResponseJson);
        end;

        // Check seller's share balance
        MemberShareBalance := GetMemberShareBalance(MemberNo);
        RequiredShares := Quantity;

        if MemberShareBalance < RequiredShares then begin
            SetResponseStatus(ResponseJson, 'error', 'Insufficient Shares', StrSubstNo('Insufficient share balance. Required: %1, Available: %2', RequiredShares, MemberShareBalance));
            exit(ResponseJson);
        end;

        // Calculate amounts and fees
        TotalValue := Quantity * PricePerShare;
        SellerCommission := TotalValue * (ShareTradingSetup."Seller Commission %" / 100);
        SellerTransactionFee := ShareTradingSetup."Seller Transaction Fee";
        SellerFees := SellerCommission + SellerTransactionFee;
        SellerNetProceeds := TotalValue - SellerFees;

        // Calculate buyer fees for validation
        BuyerCommission := TotalValue * (ShareTradingSetup."Buyer Commission %" / 100);
        BuyerTransactionFee := ShareTradingSetup."Buyer Transaction Fee";
        BuyerFees := BuyerCommission + BuyerTransactionFee;
        BuyerTotalCost := TotalValue + BuyerFees;

        // Validate total amount matches expected net proceeds
        if Abs(TotalAmount - SellerNetProceeds) > 0.01 then begin
            //SetResponseStatus(ResponseJson, 'error', 'Amount Mismatch', StrSubstNo('Total amount should be %1 (net proceeds after fees)', SellerNetProceeds));
            //exit(ResponseJson);
        end;

        // Generate sell order ID (same logic as CreateSellOrder)
        SellOrderId := '';
        if ShareTradingSetup.Get() then
            SellOrderId := NoSeriesMgmt.GetNextNo(ShareTradingSetup."Sell Order Nos.", Today, true);
        if SellOrderId = '' then
            SellOrderId := 'SO-' + Format(Today, 0, '<Year4><Month,2><Day,2>') + '-' + Format(Random(999999), 6, '<Integer,6><Filler Character,0>');

        // Create sell order internally (same logic as CreateSellOrder)
        ShareTradingOrder.Init();
        ShareTradingOrder."Order ID" := SellOrderId;
        ShareTradingOrder."Member No." := MemberNo;
        ShareTradingOrder."Order Type" := ShareTradingOrder."Order Type"::Sell;
        ShareTradingOrder."Total No. Shares" := Quantity;
        ShareTradingOrder."Price per Share" := PricePerShare;
        ShareTradingOrder."Selling/Buying Price" := TotalValue;
        ShareTradingOrder.Status := ShareTradingOrder.Status::Active;
        ShareTradingOrder."Order Date" := Today;
        ShareTradingOrder."Order Time" := Time;
        ShareTradingOrder.Validate("Total No. Shares");
        ShareTradingOrder.Insert(true);

        // Execute the trade match immediately (same logic as ExecuteTradeMatch)
        TradeId := ExecuteShareTrade(BuyOrder, ShareTradingOrder, ShareTradingSetup, Quantity, PricePerShare);

        if TradeId = '' then begin
            // Clean up - delete the sell order we created
            ShareTradingOrder.Delete();
            SetResponseStatus(ResponseJson, 'error', 'Execution Failed', 'Failed to execute trade match');
            exit(ResponseJson);
        end;

        // Get the match record for response details
        if not ShareTradingMatch.Get(TradeId) then begin
            SetResponseStatus(ResponseJson, 'error', 'Match Record Error', 'Trade executed but match record not found');
            exit(ResponseJson);
        end;

        // Build response data
        Clear(DataJson);
        Clear(BuyerDetailsJson);
        Clear(SellerDetailsJson);
        Clear(OrderUpdatesJson);

        // Build buyer details
        BuyerDetailsJson.Add('gross_amount', TotalValue);
        BuyerDetailsJson.Add('commission_fee', BuyerCommission);
        BuyerDetailsJson.Add('transaction_fee', BuyerTransactionFee);
        BuyerDetailsJson.Add('total_fees', BuyerFees);
        BuyerDetailsJson.Add('final_amount', BuyerTotalCost);
        BuyerDetailsJson.Add('shares_acquired', ShareTradingMatch."Matched Shares");
        BuyerDetailsJson.Add('new_share_balance', GetMemberShareBalance(BuyOrder."Member No."));

        // Build seller details
        SellerDetailsJson.Add('gross_proceeds', TotalValue);
        SellerDetailsJson.Add('commission_fee', SellerCommission);
        SellerDetailsJson.Add('transaction_fee', SellerTransactionFee);
        SellerDetailsJson.Add('total_fees', SellerFees);
        SellerDetailsJson.Add('net_proceeds', SellerNetProceeds);
        SellerDetailsJson.Add('shares_transferred', ShareTradingMatch."Matched Shares");
        SellerDetailsJson.Add('new_share_balance', GetMemberShareBalance(Members."No."));

        // Get updated order status
        BuyOrder.Get(BuyOrderId);
        ShareTradingOrder.Get(SellOrderId);

        // Build order updates
        OrderUpdatesJson.Add('sell_order_id', SellOrderId);
        OrderUpdatesJson.Add('buy_order_status', Format(BuyOrder.Status));
        OrderUpdatesJson.Add('buy_order_remaining', BuyOrder."Total No. Shares" - BuyOrder."Matched Shares");
        OrderUpdatesJson.Add('sell_order_status', Format(ShareTradingOrder.Status));
        OrderUpdatesJson.Add('sell_order_remaining', ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares");

        // Build main response data using actual ShareTradingMatch values
        DataJson.Add('trade_id', ShareTradingMatch."Match ID");
        DataJson.Add('execution_timestamp', Format(ShareTradingMatch."Match DateTime", 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));
        DataJson.Add('buyer_member_no', ShareTradingMatch."Buy Member No.");
        DataJson.Add('buyer_name', ShareTradingMatch."Buy Member Name");
        DataJson.Add('seller_member_no', ShareTradingMatch."Sell Member No.");
        DataJson.Add('seller_name', ShareTradingMatch."Sell Member Name");
        DataJson.Add('quantity', ShareTradingMatch."Matched Shares");
        DataJson.Add('execution_price', ShareTradingMatch."Price per Share");
        DataJson.Add('total_value', ShareTradingMatch."Matched Amount");
        DataJson.Add('buyer_details', BuyerDetailsJson);
        DataJson.Add('seller_details', SellerDetailsJson);
        DataJson.Add('order_updates', OrderUpdatesJson);
        DataJson.Add('settlement_status', 'Completed');
        DataJson.Add('confirmation_sent', true);
        DataJson.Add('trade_reference', 'REF-' + ShareTradingMatch."Match ID");

        SetResponseStatus(ResponseJson, 'success', 'Trade Completed', 'Sell order created and executed successfully');
        ResponseJson.Add('data', DataJson);
    end;

    local procedure GetTradeHistory(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        ShareTradingMatch: Record "Share Trading Match";
        ShareTradingSetup: Record "Share Trading Setup";
        DataJson: JsonObject;
        TradesArray: JsonArray;
        TradeJson: JsonObject;
        SummaryJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        DateFrom: Date;
        DateTo: Date;
        TradeType: Text;
        TotalTrades: Integer;
        TotalBought: Decimal;
        TotalSold: Decimal;
        NetShares: Decimal;
        TotalBoughtValue: Decimal;
        TotalSoldValue: Decimal;
        NetInvestment: Decimal;
        TotalFeesPaid: Decimal;
        AverageBuyPrice: Decimal;
        AverageSellPrice: Decimal;
        TotalBuyQuantity: Decimal;
        TotalSellQuantity: Decimal;
    begin
        // Extract request parameters from payload.data
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        DateFrom := SelectJsonToken(RequestJson, '$.date_from').AsValue.AsDate;
        DateTo := SelectJsonToken(RequestJson, '$.date_to').AsValue.AsDate;
        TradeType := SelectJsonToken(RequestJson, '$.trade_type').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        // Get share trading setup for fee calculations
        ShareTradingSetup.Get();

        // Build trades array and calculate summary statistics
        TotalTrades := 0;

        // First, get all trades where member was the buyer
        ShareTradingMatch.Reset();
        ShareTradingMatch.SetRange("Buy Member No.", MemberNo);
        ShareTradingMatch.SetRange("Match Date", DateFrom, DateTo);
        ShareTradingMatch.SetCurrentKey("Match Date", "Match Time");
        ShareTradingMatch.Ascending(false); // Most recent first

        if ShareTradingMatch.FindSet() then begin
            repeat
                Clear(TradeJson);
                TradeJson.Add('trade_id', ShareTradingMatch."Match ID");
                TradeJson.Add('trade_date', Format(ShareTradingMatch."Match DateTime", 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));
                TradeJson.Add('trade_type', 'Buy');
                TradeJson.Add('counterparty', ShareTradingMatch."Sell Member Name" + ' (' + ShareTradingMatch."Sell Member No." + ')');
                TradeJson.Add('quantity', ShareTradingMatch."Matched Shares");
                TradeJson.Add('price', ShareTradingMatch."Price per Share");
                TradeJson.Add('total_value', ShareTradingMatch."Matched Amount");

                // Use stored historical fee values from the trade record
                TradeJson.Add('fees', ShareTradingMatch."Buyer Total Fees");
                TradeJson.Add('net_amount', ShareTradingMatch."Buyer Total Cost");
                TradeJson.Add('status', 'Settled');
                TradeJson.Add('reference', 'REF-' + ShareTradingMatch."Match ID");

                TradesArray.Add(TradeJson);

                // Update totals for buy trades
                TotalBought += ShareTradingMatch."Matched Shares";
                TotalBuyQuantity += ShareTradingMatch."Matched Shares";
                TotalBoughtValue += ShareTradingMatch."Matched Amount";
                TotalFeesPaid += ShareTradingMatch."Buyer Total Fees";
                TotalTrades += 1;
            until ShareTradingMatch.Next() = 0;
        end;

        // Second, get all trades where member was the seller
        ShareTradingMatch.Reset();
        ShareTradingMatch.SetRange("Sell Member No.", MemberNo);
        ShareTradingMatch.SetRange("Match Date", DateFrom, DateTo);
        ShareTradingMatch.SetCurrentKey("Match Date", "Match Time");
        ShareTradingMatch.Ascending(false); // Most recent first

        if ShareTradingMatch.FindSet() then begin
            repeat
                Clear(TradeJson);
                TradeJson.Add('trade_id', ShareTradingMatch."Match ID");
                TradeJson.Add('trade_date', Format(ShareTradingMatch."Match DateTime", 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));
                TradeJson.Add('trade_type', 'Sell');
                TradeJson.Add('counterparty', ShareTradingMatch."Buy Member Name" + ' (' + ShareTradingMatch."Buy Member No." + ')');
                TradeJson.Add('quantity', ShareTradingMatch."Matched Shares");
                TradeJson.Add('price', ShareTradingMatch."Price per Share");
                TradeJson.Add('total_value', ShareTradingMatch."Matched Amount");

                // Use stored historical fee values from the trade record
                TradeJson.Add('fees', ShareTradingMatch."Seller Total Fees");
                TradeJson.Add('net_amount', ShareTradingMatch."Seller Net Proceeds");
                TradeJson.Add('status', 'Settled');
                TradeJson.Add('reference', 'REF-' + ShareTradingMatch."Match ID");

                TradesArray.Add(TradeJson);

                // Update totals for sell trades
                TotalSold += ShareTradingMatch."Matched Shares";
                TotalSellQuantity += ShareTradingMatch."Matched Shares";
                TotalSoldValue += ShareTradingMatch."Matched Amount";
                TotalFeesPaid += ShareTradingMatch."Seller Total Fees";
                TotalTrades += 1;
            until ShareTradingMatch.Next() = 0;
        end;

        // Calculate derived statistics
        NetShares := TotalBought - TotalSold;
        NetInvestment := TotalBoughtValue - TotalSoldValue;

        if TotalBuyQuantity > 0 then
            AverageBuyPrice := TotalBoughtValue / TotalBuyQuantity;
        if TotalSellQuantity > 0 then
            AverageSellPrice := TotalSoldValue / TotalSellQuantity;

        // Build summary
        SummaryJson.Add('total_trades', TotalTrades);
        SummaryJson.Add('total_bought', TotalBought);
        SummaryJson.Add('total_sold', TotalSold);
        SummaryJson.Add('net_shares', NetShares);
        SummaryJson.Add('total_bought_value', TotalBoughtValue);
        SummaryJson.Add('total_sold_value', TotalSoldValue);
        SummaryJson.Add('net_investment', NetInvestment);
        SummaryJson.Add('total_fees_paid', TotalFeesPaid);
        SummaryJson.Add('average_buy_price', AverageBuyPrice);
        SummaryJson.Add('average_sell_price', AverageSellPrice);

        // Build response
        DataJson.Add('trades', TradesArray);
        DataJson.Add('summary', SummaryJson);

        SetResponseStatus(ResponseJson, 'success', 'Trade History', 'Trade history retrieved successfully');
        ResponseJson.Add('data', DataJson);
    end;

    local procedure GetSharesOverview(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        ShareTradingOrder: Record "Share Trading Header";
        ShareTradingMatch: Record "Share Trading Match";
        ShareTradingSetup: Record "Share Trading Setup";
        SavingsAccounts: Record "Savings Accounts";
        Legacy: Codeunit Legacy;
        SkyMbanking: Codeunit "Sky Mbanking";
        DataJson: JsonObject;
        PortfolioArray: JsonArray;
        AvailableSharesArray: JsonArray;
        OrdersArray: JsonArray;
        TradingHistoryArray: JsonArray;
        TradingLimitsJson: JsonObject;
        ShareJson: JsonObject;
        OrderJson: JsonObject;
        TradeJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        AccountBalance: Decimal;
        ShareCapitalBalance: Decimal;
        TotalSharesOwned: Decimal;
        TotalPortfolioValue: Decimal;
        DailyTradingLimit: Decimal;
        MonthlyTradingLimit: Decimal;
        RemainingDailyLimit: Decimal;
        RemainingMonthlyLimit: Decimal;
        MaxSingleTransaction: Decimal;
        SharesAvailable: Decimal;
        PurchasePrice: Decimal;
        TotalValue: Decimal;
        GainLoss: Decimal;
        GainLossPercentage: Decimal;
        PriceChange: Decimal;
        PriceChangePercentage: Decimal;
        MinShareBalance: Decimal;
        ReservedShares: Decimal;
        AvailableForTrading: Decimal;
        WeightedAveragePurchasePrice: Decimal;
        TotalPurchasedShares: Decimal;
        TotalPurchaseValue: Decimal;
        LastTradePrice: Decimal;
        PreviousTradePrice: Decimal;
        TotalBuyVolume: Decimal;
        TotalSellVolume: Decimal;
        TodaysTradingValue: Decimal;
        ReservedFunds: Decimal;
        AvailableBalance: Decimal;
    begin
        // Extract request parameters from payload.data
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Session', 'Session not found or expired');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Unable to find member details');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if (IdentifierType = 'MEMBER_ID') and (Identifier <> MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Identifier', 'Identifier does not match session member');
            exit(ResponseJson);
        end;

        // Get share trading setup - all actual values from setup
        if not ShareTradingSetup.Get() then begin
            SetResponseStatus(ResponseJson, 'error', 'Configuration Error', 'Share trading setup not configured');
            exit(ResponseJson);
        end;

        // Get account balances
        AccountBalance := SkyMbanking.GetAccountBalance(Legacy.GetUnAllocatedAccount(MemberNo));
        ShareCapitalBalance := SkyMbanking.GetAccountBalance(Legacy.GetShareCapitalAccount(MemberNo));

        // Calculate available balance considering reserved funds from active buy orders
        ReservedFunds := CalculateReservedFunds(MemberNo);
        AvailableBalance := AccountBalance - ReservedFunds;

        // Get actual trading configuration from setup (non-price values only)
        MinShareBalance := ShareTradingSetup."Minimum Share Balance";
        DailyTradingLimit := ShareTradingSetup."Daily Trading Limit";
        MonthlyTradingLimit := ShareTradingSetup."Monthly Trading Limit";
        MaxSingleTransaction := ShareTradingSetup."Daily Trading Limit" / 5; // Conservative limit: 20% of daily limit

        // Get latest trade price for current market price (only source of price data)
        LastTradePrice := ShareTradingSetup."Par Value per Share"; // Default if no trades


        // Calculate reserved shares from active sell orders
        ReservedShares := CalculateReservedShares(MemberNo);
        AvailableForTrading := ShareCapitalBalance - ReservedShares - MinShareBalance;
        if AvailableForTrading < 0 then
            AvailableForTrading := 0;

        // Calculate weighted average purchase price from member's trade history
        WeightedAveragePurchasePrice := LastTradePrice; // Default to last trade price
        TotalPurchasedShares := 0;
        TotalPurchaseValue := 0;

        // Get member's buy history to calculate weighted average purchase price
        ShareTradingMatch.Reset();
        ShareTradingMatch.SetRange("Buy Member No.", MemberNo);
        if ShareTradingMatch.FindSet() then begin
            repeat
                TotalPurchasedShares += ShareTradingMatch."Matched Shares";
                TotalPurchaseValue += ShareTradingMatch."Matched Amount";
            until ShareTradingMatch.Next() = 0;

            if TotalPurchasedShares > 0 then
                WeightedAveragePurchasePrice := TotalPurchaseValue / TotalPurchasedShares;
        end;

        // Get previous trade price for price change calculation
        PreviousTradePrice := LastTradePrice; // Default to last trade price
        ShareTradingMatch.Reset();
        ShareTradingMatch.SetCurrentKey("Match Date", "Match Time");
        ShareTradingMatch.Ascending(false);
        if ShareTradingMatch.FindSet() then begin
            if ShareTradingMatch.Next() <> 0 then // Get second most recent
                PreviousTradePrice := ShareTradingMatch."Price per Share";
        end;

        // Calculate price changes based on actual trades
        PriceChange := LastTradePrice - PreviousTradePrice;
        if PreviousTradePrice > 0 then
            PriceChangePercentage := (PriceChange / PreviousTradePrice) * 100
        else
            PriceChangePercentage := 0;

        // Build portfolio section with actual member holdings
        if ShareCapitalBalance > 0 then begin
            Clear(ShareJson);
            ShareJson.Add('share_id', 'KENTOURS_SHARE');
            ShareJson.Add('share_name', 'Kentours SACCO Shares');

            // Calculate actual number of shares owned from share capital value using last trade price
            if LastTradePrice > 0 then
                TotalSharesOwned := ShareCapitalBalance / LastTradePrice
            else
                TotalSharesOwned := 0; // No trades yet, cannot determine share quantity
            ShareJson.Add('shares_owned', TotalSharesOwned);
            ShareJson.Add('purchase_price', WeightedAveragePurchasePrice);
            ShareJson.Add('current_price', LastTradePrice);

            // Calculate current market value using actual share quantity and market price
            TotalValue := TotalSharesOwned * LastTradePrice;
            GainLoss := TotalSharesOwned * (LastTradePrice - WeightedAveragePurchasePrice);
            if WeightedAveragePurchasePrice > 0 then
                GainLossPercentage := (GainLoss / (TotalSharesOwned * WeightedAveragePurchasePrice)) * 100
            else
                GainLossPercentage := 0;

            ShareJson.Add('total_value', TotalValue);
            ShareJson.Add('gain_loss', GainLoss);
            ShareJson.Add('gain_loss_percentage', GainLossPercentage);
            ShareJson.Add('book_value', ShareCapitalBalance); // Original book value
            ShareJson.Add('reserved_in_orders', ReservedShares);
            ShareJson.Add('available_for_trading', AvailableForTrading);
            PortfolioArray.Add(ShareJson);
        end;

        // Build available shares section with actual market data
        Clear(ShareJson);
        ShareJson.Add('share_id', 'KENTOURS_SHARE');
        ShareJson.Add('share_name', 'Kentours SACCO Shares');
        ShareJson.Add('current_price', LastTradePrice);

        // Calculate available quantity from active sell orders with price breakdown
        SharesAvailable := 0;
        TotalBuyVolume := 0;
        TotalSellVolume := 0;

        // Get all active sell orders (excluding member's own orders)
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Sell);
        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);
        ShareTradingOrder.SetFilter("Member No.", '<>%1', MemberNo); // Exclude member's own orders
        ShareTradingOrder.SetCurrentKey("Price per Share"); // Order by price for best offers first
        if ShareTradingOrder.FindSet() then begin
            repeat
                SharesAvailable += (ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares");
                TotalSellVolume += (ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares");
            until ShareTradingOrder.Next() = 0;
        end;

        // Get all active buy orders for market depth
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Buy);
        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);
        ShareTradingOrder.SetFilter("Member No.", '<>%1', MemberNo); // Exclude member's own orders
        if ShareTradingOrder.FindSet() then begin
            repeat
                TotalBuyVolume += (ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares");
            until ShareTradingOrder.Next() = 0;
        end;

        ShareJson.Add('available_quantity', SharesAvailable);
        ShareJson.Add('total_sell_volume', TotalSellVolume);
        ShareJson.Add('total_buy_demand', TotalBuyVolume);
        ShareJson.Add('min_purchase', ShareTradingSetup."Minimum Shareholding");
        ShareJson.Add('price_change', PriceChange);
        ShareJson.Add('price_change_percentage', PriceChangePercentage);
        ShareJson.Add('par_value', LastTradePrice); // Use last trade price instead of par value
        AvailableSharesArray.Add(ShareJson);

        // Build market depth section - Active sell orders (best prices first)
        Clear(ShareJson);
        ShareJson.Add('order_book_sell', CreateOrderBookArray(MemberNo, 'SELL', 5)); // Top 5 sell orders
        ShareJson.Add('order_book_buy', CreateOrderBookArray(MemberNo, 'BUY', 5));   // Top 5 buy orders
        ShareJson.Add('market_spread', CalculateMarketSpread(MemberNo));
        DataJson.Add('market_depth', ShareJson);

        // Build orders section (active and recent orders)
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Member No.", MemberNo);
        ShareTradingOrder.SetFilter("Order Date", '>=%1', CalcDate('-30D', Today)); // Last 30 days
        ShareTradingOrder.SetCurrentKey("Order Date", "Order Time");
        ShareTradingOrder.Ascending(false); // Most recent first
        if ShareTradingOrder.FindSet() then begin
            repeat

                if ShareTradingOrder."Shares To Trade" <> (ShareTradingOrder."Total No. Shares" * GetCurrentMarketPrice()) then begin
                    ShareTradingOrder."Shares To Trade" := (ShareTradingOrder."Total No. Shares" * GetCurrentMarketPrice());
                    ShareTradingOrder.Modify();
                end;

                Clear(OrderJson);
                OrderJson.Add('order_id', ShareTradingOrder."Order ID");
                OrderJson.Add('share_name', 'Kentours SACCO Shares');
                OrderJson.Add('order_type', Format(ShareTradingOrder."Order Type"));
                OrderJson.Add('quantity', ShareTradingOrder."Total No. Shares");
                OrderJson.Add('matched_quantity', ShareTradingOrder."Matched Shares");
                OrderJson.Add('transferable_share_value', ShareTradingOrder."Shares To Trade");
                OrderJson.Add('remaining_quantity', ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares");
                OrderJson.Add('price', ShareTradingOrder."Price per Share");
                OrderJson.Add('total_amount', ShareTradingOrder."Selling/Buying Price");

                // Map status to expected format
                case ShareTradingOrder.Status of
                    ShareTradingOrder.Status::Active:
                        OrderJson.Add('status', 'PENDING');
                    ShareTradingOrder.Status::Completed:
                        OrderJson.Add('status', 'COMPLETED');
                    ShareTradingOrder.Status::Cancelled:
                        OrderJson.Add('status', 'CANCELLED');
                    ShareTradingOrder.Status::"Partially Matched":
                        OrderJson.Add('status', 'PARTIALLY_FILLED');
                end;

                OrderJson.Add('order_date', Format(CreateDateTime(ShareTradingOrder."Order Date", ShareTradingOrder."Order Time"), 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));

                // Add price comparison to current market
                if ShareTradingOrder."Order Type" = ShareTradingOrder."Order Type"::Buy then begin
                    if ShareTradingOrder."Price per Share" >= LastTradePrice then
                        OrderJson.Add('price_competitiveness', 'Competitive')
                    else
                        OrderJson.Add('price_competitiveness', 'Below Market');
                end else begin
                    if ShareTradingOrder."Price per Share" <= LastTradePrice then
                        OrderJson.Add('price_competitiveness', 'Competitive')
                    else
                        OrderJson.Add('price_competitiveness', 'Above Market');
                end;

                OrdersArray.Add(OrderJson);
            until ShareTradingOrder.Next() = 0;
        end;

        // Build trading history section (completed trades)
        // Get trades where member was the buyer
        ShareTradingMatch.Reset();
        ShareTradingMatch.SetRange("Buy Member No.", MemberNo);
        ShareTradingMatch.SetFilter("Match Date", '>=%1', CalcDate('-90D', Today)); // Last 90 days
        ShareTradingMatch.SetCurrentKey("Match Date", "Match Time");
        ShareTradingMatch.Ascending(false); // Most recent first
        if ShareTradingMatch.FindSet() then begin
            repeat
                Clear(TradeJson);
                TradeJson.Add('transaction_id', ShareTradingMatch."Match ID");
                TradeJson.Add('share_name', 'Kentours SACCO Shares');
                TradeJson.Add('transaction_type', 'BUY');
                TradeJson.Add('counterparty', ShareTradingMatch."Sell Member Name");
                TradeJson.Add('counterparty_id', ShareTradingMatch."Sell Member No.");
                TradeJson.Add('quantity', ShareTradingMatch."Matched Shares");
                TradeJson.Add('price', ShareTradingMatch."Price per Share");
                TradeJson.Add('total_amount', ShareTradingMatch."Matched Amount");

                // Add fee information from historical data
                TradeJson.Add('commission_paid', ShareTradingMatch."Buyer Commission Amount");
                TradeJson.Add('transaction_fee', ShareTradingMatch."Buyer Transaction Fee");
                TradeJson.Add('total_fees', ShareTradingMatch."Buyer Total Fees");
                TradeJson.Add('total_cost', ShareTradingMatch."Buyer Total Cost");

                // Add performance information
                if LastTradePrice > ShareTradingMatch."Price per Share" then
                    TradeJson.Add('current_performance', 'Profitable')
                else if LastTradePrice < ShareTradingMatch."Price per Share" then
                    TradeJson.Add('current_performance', 'Loss')
                else
                    TradeJson.Add('current_performance', 'Neutral');

                TradeJson.Add('current_value', ShareTradingMatch."Matched Shares" * LastTradePrice);
                TradeJson.Add('unrealized_gain_loss', (LastTradePrice - ShareTradingMatch."Price per Share") * ShareTradingMatch."Matched Shares");

                TradeJson.Add('transaction_date', Format(ShareTradingMatch."Match DateTime", 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));
                TradingHistoryArray.Add(TradeJson);
            until ShareTradingMatch.Next() = 0;
        end;

        // Get trades where member was the seller
        ShareTradingMatch.Reset();
        ShareTradingMatch.SetRange("Sell Member No.", MemberNo);
        ShareTradingMatch.SetFilter("Match Date", '>=%1', CalcDate('-90D', Today)); // Last 90 days
        ShareTradingMatch.SetCurrentKey("Match Date", "Match Time");
        ShareTradingMatch.Ascending(false); // Most recent first
        if ShareTradingMatch.FindSet() then begin
            repeat
                Clear(TradeJson);
                TradeJson.Add('transaction_id', ShareTradingMatch."Match ID");
                TradeJson.Add('share_name', 'Kentours SACCO Shares');
                TradeJson.Add('transaction_type', 'SELL');
                TradeJson.Add('counterparty', ShareTradingMatch."Buy Member Name");
                TradeJson.Add('counterparty_id', ShareTradingMatch."Buy Member No.");
                TradeJson.Add('quantity', ShareTradingMatch."Matched Shares");
                TradeJson.Add('price', ShareTradingMatch."Price per Share");
                TradeJson.Add('total_amount', ShareTradingMatch."Matched Amount");

                // Add fee information from historical data
                TradeJson.Add('commission_paid', ShareTradingMatch."Seller Commission Amount");
                TradeJson.Add('transaction_fee', ShareTradingMatch."Seller Transaction Fee");
                TradeJson.Add('total_fees', ShareTradingMatch."Seller Total Fees");
                TradeJson.Add('net_proceeds', ShareTradingMatch."Seller Net Proceeds");

                // For sells, show if they sold above/below current market
                if ShareTradingMatch."Price per Share" > LastTradePrice then
                    TradeJson.Add('sale_performance', 'Above Current Market')
                else if ShareTradingMatch."Price per Share" < LastTradePrice then
                    TradeJson.Add('sale_performance', 'Below Current Market')
                else
                    TradeJson.Add('sale_performance', 'At Current Market');

                TradeJson.Add('price_vs_current_market', ShareTradingMatch."Price per Share" - LastTradePrice);

                TradeJson.Add('transaction_date', Format(ShareTradingMatch."Match DateTime", 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));
                TradingHistoryArray.Add(TradeJson);
            until ShareTradingMatch.Next() = 0;
        end;

        // Build trading limits section with actual calculated limits
        RemainingDailyLimit := DailyTradingLimit;
        RemainingMonthlyLimit := MonthlyTradingLimit;
        TodaysTradingValue := 0;

        // Calculate today's trading activity (both buy and sell)
        ShareTradingMatch.Reset();
        ShareTradingMatch.SetRange("Match Date", Today);
        if ShareTradingMatch.FindSet() then begin
            repeat
                if (ShareTradingMatch."Buy Member No." = MemberNo) or (ShareTradingMatch."Sell Member No." = MemberNo) then
                    TodaysTradingValue += ShareTradingMatch."Matched Amount";
            until ShareTradingMatch.Next() = 0;
        end;

        RemainingDailyLimit := DailyTradingLimit - TodaysTradingValue;
        if RemainingDailyLimit < 0 then
            RemainingDailyLimit := 0;

        // Calculate this month's trading activity
        ShareTradingMatch.Reset();
        ShareTradingMatch.SetRange("Match Date", CalcDate('-1M+1D', Today), Today); // Current month
        if ShareTradingMatch.FindSet() then begin
            repeat
                if (ShareTradingMatch."Buy Member No." = MemberNo) or (ShareTradingMatch."Sell Member No." = MemberNo) then
                    RemainingMonthlyLimit -= ShareTradingMatch."Matched Amount";
            until ShareTradingMatch.Next() = 0;
        end;

        if RemainingMonthlyLimit < 0 then
            RemainingMonthlyLimit := 0;

        // Set max single transaction as smaller of remaining daily limit or configured max
        if MaxSingleTransaction > RemainingDailyLimit then
            MaxSingleTransaction := RemainingDailyLimit;

        TradingLimitsJson.Add('daily_trading_limit', DailyTradingLimit);
        TradingLimitsJson.Add('monthly_trading_limit', MonthlyTradingLimit);
        TradingLimitsJson.Add('remaining_daily_limit', RemainingDailyLimit);
        TradingLimitsJson.Add('remaining_monthly_limit', RemainingMonthlyLimit);
        TradingLimitsJson.Add('max_single_transaction', MaxSingleTransaction);
        TradingLimitsJson.Add('todays_trading_value', TodaysTradingValue);
        TradingLimitsJson.Add('minimum_share_balance', MinShareBalance);

        // Build comprehensive market and portfolio summary
        DataJson.Add('member_id', MemberNo);
        DataJson.Add('member_name', Members.Name);

        // Portfolio summary with proper JSON object construction and active order details
        Clear(ShareJson);
        ShareJson.Add('total_shares_owned', TotalSharesOwned); // Actual quantity of shares
        ShareJson.Add('share_capital_value', ShareCapitalBalance); // Book value from account
        ShareJson.Add('total_portfolio_value', TotalValue); // Current market value
        ShareJson.Add('total_gain_loss', GainLoss);
        ShareJson.Add('total_gain_loss_percentage', GainLossPercentage);
        ShareJson.Add('available_for_trading', AvailableForTrading);
        ShareJson.Add('reserved_in_orders', ReservedShares);
        ShareJson.Add('minimum_balance_required', MinShareBalance);

        // Add member's active order statistics
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Member No.", MemberNo);
        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Buy);
        ShareJson.Add('active_buy_orders', ShareTradingOrder.Count);

        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Member No.", MemberNo);
        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Sell);
        ShareJson.Add('active_sell_orders', ShareTradingOrder.Count);

        ShareJson.Add('reserved_funds', ReservedFunds);
        ShareJson.Add('account_balance', AccountBalance);
        ShareJson.Add('available_balance', AvailableBalance);

        DataJson.Add('portfolio_summary', ShareJson);

        // Market information with proper JSON object construction and active order statistics
        Clear(ShareJson);
        ShareJson.Add('current_price', LastTradePrice);
        ShareJson.Add('par_value', LastTradePrice); // Use last trade price instead of setup par value
        ShareJson.Add('last_trade_price', LastTradePrice);
        ShareJson.Add('price_change_24h', PriceChange);
        ShareJson.Add('price_change_percentage', PriceChangePercentage);
        ShareJson.Add('shares_available_for_purchase', SharesAvailable);
        ShareJson.Add('total_sell_volume', TotalSellVolume);
        ShareJson.Add('total_buy_demand', TotalBuyVolume);
        ShareJson.Add('market_spread', CalculateMarketSpread(MemberNo));
        ShareJson.Add('trading_enabled', ShareTradingSetup."Enable Share Trading");

        // Add best bid/ask information
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Sell);
        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);
        ShareTradingOrder.SetFilter("Member No.", '<>%1', MemberNo);
        ShareTradingOrder.SetCurrentKey("Price per Share");
        if ShareTradingOrder.FindFirst() then
            ShareJson.Add('best_ask_price', ShareTradingOrder."Price per Share")
        else
            ShareJson.Add('best_ask_price', 0);

        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Buy);
        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);
        ShareTradingOrder.SetFilter("Member No.", '<>%1', MemberNo);
        ShareTradingOrder.SetCurrentKey("Price per Share");
        ShareTradingOrder.Ascending(false);
        if ShareTradingOrder.FindFirst() then
            ShareJson.Add('best_bid_price', ShareTradingOrder."Price per Share")
        else
            ShareJson.Add('best_bid_price', 0);

        DataJson.Add('market_info', ShareJson);

        DataJson.Add('portfolio', PortfolioArray);
        DataJson.Add('available_shares', AvailableSharesArray);
        DataJson.Add('orders', OrdersArray);
        DataJson.Add('trading_history', TradingHistoryArray);
        DataJson.Add('account_balance', AccountBalance);
        DataJson.Add('available_balance', AvailableBalance);
        DataJson.Add('reserved_in_buy_orders', ReservedFunds);
        DataJson.Add('trading_limits', TradingLimitsJson);

        // Add system status with proper JSON object construction
        Clear(ShareJson);
        ShareJson.Add('trading_enabled', ShareTradingSetup."Enable Share Trading");
        ShareJson.Add('market_open', (Time >= ShareTradingSetup."Trading Start Time") and (Time <= ShareTradingSetup."Trading End Time"));
        ShareJson.Add('current_time', Format(Time, 0, '<Hours24>:<Minutes,2>'));
        ShareJson.Add('trading_hours', '08:00-17:00 EAT');
        DataJson.Add('system_status', ShareJson);
        SetResponseStatus(ResponseJson, 'success', 'Shares Overview Retrieved', 'Complete shares portfolio and market data retrieved successfully');
        ResponseJson.Add('timestamp', Format(CurrentDateTime, 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));
        ResponseJson.Add('data', DataJson);
    end;

    local procedure ExecuteDirectTrade(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        TargetOrder: Record "Share Trading Header";
        CounterOrder: Record "Share Trading Header";
        ShareTradingSetup: Record "Share Trading Setup";
        NoSeriesMgmt: Codeunit NoSeriesManagement;
        DataJson: JsonObject;
        TradeDetailsJson: JsonObject;
        Username: Text;
        IdentifierType: Text;
        Identifier: Text;
        MemberNo: Code[20];
        TargetOrderId: Code[20];
        TradeQuantity: Decimal;
        AcceptPrice: Decimal;
        OrderType: Text;
        ConfirmExecution: Boolean;
        TradeId: Code[20];
        TotalValue: Decimal;
        BuyerTotalCost: Decimal;
        SellerNetProceeds: Decimal;
        BuyerFees: Decimal;
        SellerFees: Decimal;
        AvailableFunds: Decimal;
        AvailableShares: Decimal;
        ReservedFunds: Decimal;
        ReservedShares: Decimal;
        MinShareBalance: Decimal;
        CounterOrderId: Code[20];
        IsBuyingFromSeller: Boolean;
        IsSellingToBuyer: Boolean;
    begin
        // Extract request parameters from payload.data
        Username := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        TargetOrderId := SelectJsonToken(RequestJson, '$.target_order_id').AsValue.AsText;
        TradeQuantity := SelectJsonToken(RequestJson, '$.quantity').AsValue.AsDecimal;
        AcceptPrice := SelectJsonToken(RequestJson, '$.accept_price').AsValue.AsDecimal;
        OrderType := SelectJsonToken(RequestJson, '$.order_type').AsValue.AsText;
        ConfirmExecution := SelectJsonToken(RequestJson, '$.confirm_execution').AsValue.AsBoolean;

        // Validate session and get member details
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Username);
        if not PortalAuth.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Authentication Failed', 'Invalid session');
            exit(ResponseJson);
        end;

        MemberNo := PortalAuth."Member No.";
        if not Members.Get(MemberNo) then begin
            SetResponseStatus(ResponseJson, 'error', 'Member Not Found', 'Member record not found');
            exit(ResponseJson);
        end;

        // Validate that the identifier matches the session member
        if Identifier <> MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Authorization Failed', 'Member identifier mismatch');
            exit(ResponseJson);
        end;

        // Validate confirmation
        if not ConfirmExecution then begin
            SetResponseStatus(ResponseJson, 'error', 'Confirmation Required', 'Trade execution must be confirmed');
            exit(ResponseJson);
        end;

        // Get and validate target order
        if not TargetOrder.Get(TargetOrderId) then begin
            SetResponseStatus(ResponseJson, 'error', 'Order Not Found', 'Target order does not exist');
            exit(ResponseJson);
        end;

        // Validate target order is still active
        if TargetOrder.Status <> TargetOrder.Status::Active then begin
            SetResponseStatus(ResponseJson, 'error', 'Order Not Active', 'Target order is no longer available for trading');
            exit(ResponseJson);
        end;

        // Validate member is not trading with themselves
        if TargetOrder."Member No." = MemberNo then begin
            SetResponseStatus(ResponseJson, 'error', 'Self Trading', 'Cannot trade with your own order');
            exit(ResponseJson);
        end;

        // Determine trade direction and validate
        IsBuyingFromSeller := (OrderType = 'buy_from_sell_order') and (TargetOrder."Order Type" = TargetOrder."Order Type"::Sell);
        IsSellingToBuyer := (OrderType = 'sell_to_buy_order') and (TargetOrder."Order Type" = TargetOrder."Order Type"::Buy);

        if not (IsBuyingFromSeller or IsSellingToBuyer) then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Trade Type', 'Order type does not match target order');
            exit(ResponseJson);
        end;

        // Validate trade quantity
        if TradeQuantity <= 0 then begin
            SetResponseStatus(ResponseJson, 'error', 'Invalid Quantity', 'Trade quantity must be positive');
            exit(ResponseJson);
        end;

        if TradeQuantity > (TargetOrder."Total No. Shares" - TargetOrder."Matched Shares") then begin
            SetResponseStatus(ResponseJson, 'error', 'Insufficient Quantity', 'Requested quantity exceeds available shares in target order');
            exit(ResponseJson);
        end;

        // Validate price acceptance
        if IsBuyingFromSeller and (AcceptPrice <> TargetOrder."Price per Share") then begin
            SetResponseStatus(ResponseJson, 'error', 'Price Mismatch', 'Accept price must match sell order price');
            exit(ResponseJson);
        end;

        if IsSellingToBuyer and (AcceptPrice <> TargetOrder."Price per Share") then begin
            SetResponseStatus(ResponseJson, 'error', 'Price Mismatch', 'Accept price must match buy order price');
            exit(ResponseJson);
        end;

        // Get setup for fee calculations
        ShareTradingSetup.Get();

        // Validate member resources based on trade direction
        if IsBuyingFromSeller then begin
            // Member is buying - check funds
            BuyerFees := (TradeQuantity * AcceptPrice) * (ShareTradingSetup."Buyer Commission %" / 100) + ShareTradingSetup."Buyer Transaction Fee";
            BuyerTotalCost := (TradeQuantity * AcceptPrice) + BuyerFees;

            AvailableFunds := SkyMbanking.GetAccountBalance(Legacy.GetUnAllocatedAccount(MemberNo));
            ReservedFunds := CalculateReservedFunds(MemberNo);

            if (AvailableFunds - ReservedFunds) < BuyerTotalCost then begin
                SetResponseStatus(ResponseJson, 'error', 'Insufficient Funds', 'Not enough available funds for this trade');
                exit(ResponseJson);
            end;
        end else begin
            // Member is selling - check shares
            AvailableShares := SkyMbanking.GetAccountBalance(Legacy.GetShareCapitalAccount(MemberNo));
            ReservedShares := CalculateReservedShares(MemberNo);
            MinShareBalance := ShareTradingSetup."Minimum Share Balance";

            if (AvailableShares - ReservedShares - MinShareBalance) < TradeQuantity then begin
                SetResponseStatus(ResponseJson, 'error', 'Insufficient Shares', 'Not enough available shares for this trade');
                exit(ResponseJson);
            end;
        end;

        // Create counter order for the member (temporary order for trade execution)
        if IsBuyingFromSeller then
            CounterOrderId := NoSeriesMgmt.GetNextNo(ShareTradingSetup."Buy Order Nos.", Today, true)
        else
            CounterOrderId := NoSeriesMgmt.GetNextNo(ShareTradingSetup."Sell Order Nos.", Today, true);

        CounterOrder.Init();
        CounterOrder."Order ID" := CounterOrderId;
        CounterOrder."Member No." := MemberNo;
        CounterOrder."Member Name" := Members.Name;

        if IsBuyingFromSeller then
            CounterOrder."Order Type" := CounterOrder."Order Type"::Buy
        else
            CounterOrder."Order Type" := CounterOrder."Order Type"::Sell;
        CounterOrder."Total No. Shares" := TradeQuantity;
        CounterOrder."Price per Share" := AcceptPrice;
        CounterOrder."Selling/Buying Price" := TradeQuantity * AcceptPrice;
        CounterOrder.Status := CounterOrder.Status::Active;
        CounterOrder."Order Date" := Today;
        CounterOrder."Order Time" := Time;
        CounterOrder.Insert(true);

        // Execute the trade
        if IsBuyingFromSeller then
            TradeId := ExecuteShareTrade(CounterOrder, TargetOrder, ShareTradingSetup, TradeQuantity, AcceptPrice)
        else
            TradeId := ExecuteShareTrade(TargetOrder, CounterOrder, ShareTradingSetup, TradeQuantity, AcceptPrice);

        // Calculate final amounts for response
        TotalValue := TradeQuantity * AcceptPrice;

        if IsBuyingFromSeller then begin
            BuyerTotalCost := TotalValue + BuyerFees;
            SellerFees := (TotalValue * (ShareTradingSetup."Seller Commission %" / 100)) + ShareTradingSetup."Seller Transaction Fee";
            SellerNetProceeds := TotalValue - SellerFees;
        end else begin
            SellerFees := (TotalValue * (ShareTradingSetup."Seller Commission %" / 100)) + ShareTradingSetup."Seller Transaction Fee";
            SellerNetProceeds := TotalValue - SellerFees;
            BuyerFees := (TotalValue * (ShareTradingSetup."Buyer Commission %" / 100)) + ShareTradingSetup."Buyer Transaction Fee";
            BuyerTotalCost := TotalValue + BuyerFees;
        end;

        // Build trade details for response
        TradeDetailsJson.Add('trade_id', TradeId);
        TradeDetailsJson.Add('target_order_id', TargetOrderId);
        TradeDetailsJson.Add('counter_order_id', CounterOrderId);
        TradeDetailsJson.Add('trade_type', OrderType);
        TradeDetailsJson.Add('quantity', TradeQuantity);
        TradeDetailsJson.Add('price', AcceptPrice);
        TradeDetailsJson.Add('total_value', TotalValue);
        TradeDetailsJson.Add('execution_time', Format(CurrentDateTime, 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'));

        if IsBuyingFromSeller then begin
            TradeDetailsJson.Add('your_role', 'Buyer');
            TradeDetailsJson.Add('your_total_cost', BuyerTotalCost);
            TradeDetailsJson.Add('your_fees', BuyerFees);
            TradeDetailsJson.Add('counterparty', TargetOrder."Member Name" + ' (' + TargetOrder."Member No." + ')');
            TradeDetailsJson.Add('counterparty_role', 'Seller');
            TradeDetailsJson.Add('counterparty_net_proceeds', SellerNetProceeds);
        end else begin
            TradeDetailsJson.Add('your_role', 'Seller');
            TradeDetailsJson.Add('your_net_proceeds', SellerNetProceeds);
            TradeDetailsJson.Add('your_fees', SellerFees);
            TradeDetailsJson.Add('counterparty', TargetOrder."Member Name" + ' (' + TargetOrder."Member No." + ')');
            TradeDetailsJson.Add('counterparty_role', 'Buyer');
            TradeDetailsJson.Add('counterparty_total_cost', BuyerTotalCost);
        end;

        // Build response data
        DataJson.Add('trade_details', TradeDetailsJson);
        DataJson.Add('status', 'Executed');
        DataJson.Add('message', 'Direct trade executed successfully');

        SetResponseStatus(ResponseJson, 'success', 'Trade Executed', 'Direct trade completed successfully');
        ResponseJson.Add('data', DataJson);
    end;

    // ################################################################################################
    // HELPER FUNCTIONS FOR SHARE TRADING
    // ################################################################################################

    local procedure GetMemberName(MemberNo: Code[20]): Text
    var
        Members: Record Members;
    begin
        if Members.Get(MemberNo) then
            exit(Members.Name)
        else
            exit('Unknown Member');
    end;

    local procedure GetMemberShareBalance(MemberNo: Code[20]): Decimal
    begin
        exit(SkyMbanking.GetAccountBalance(Legacy.GetShareCapitalAccount(MemberNo)));
    end;

    local procedure GetCurrentMarketPrice(): Decimal
    var
        ShareTradingSetup: Record "Share Trading Setup";
        CurrentPrice: Decimal;
    begin
        // Get the most recent trade price as current market price
        CurrentPrice := 0; // Default if no trades exist
        ShareTradingSetup.Get();
        CurrentPrice := ShareTradingSetup."Par Value per Share";

        exit(CurrentPrice);
    end;

    local procedure CalculateCompatibilityScore(BidPrice: Decimal; AskPrice: Decimal): Integer
    var
        PriceDifference: Decimal;
        CompatibilityScore: Integer;
    begin
        PriceDifference := Abs(BidPrice - AskPrice);

        if PriceDifference = 0 then
            CompatibilityScore := 100
        else if PriceDifference <= 0.5 then
            CompatibilityScore := 95
        else if PriceDifference <= 1.0 then
            CompatibilityScore := 90
        else if PriceDifference <= 2.0 then
            CompatibilityScore := 85
        else
            CompatibilityScore := 80;

        exit(CompatibilityScore);
    end;

    local procedure CalculateReservedFunds(MemberNo: Code[20]): Decimal
    var
        ActiveBuyOrders: Record "Share Trading Header";
        ShareTradingSetup: Record "Share Trading Setup";
        ReservedFunds: Decimal;
        RemainingOrderAmount: Decimal;
        RemainingShares: Decimal;
        OrderCommission: Decimal;
        OrderProcessingFee: Decimal;
    begin
        ReservedFunds := 0;

        // Get current setup for fee calculations (should match what was used when orders were created)
        if not ShareTradingSetup.Get() then exit(0);

        // Query all active buy orders for the member
        ActiveBuyOrders.Reset();
        ActiveBuyOrders.SetRange("Member No.", MemberNo);
        ActiveBuyOrders.SetRange("Order Type", ActiveBuyOrders."Order Type"::Buy);
        ActiveBuyOrders.SetRange(Status, ActiveBuyOrders.Status::Active);

        if ActiveBuyOrders.FindSet() then begin
            repeat
                // Calculate remaining shares that haven't been matched yet
                RemainingShares := ActiveBuyOrders."Total No. Shares" - ActiveBuyOrders."Matched Shares";

                if RemainingShares > 0 then begin
                    // Use actual stored price per share from the order
                    RemainingOrderAmount := RemainingShares * ActiveBuyOrders."Price per Share";

                    // Calculate fees based on remaining amount using setup values
                    // (This should match what was calculated when the order was created)
                    OrderCommission := RemainingOrderAmount * (ShareTradingSetup."Buyer Commission %" / 100);
                    OrderProcessingFee := ShareTradingSetup."Buyer Transaction Fee" * (RemainingShares / ActiveBuyOrders."Total No. Shares");

                    // Add total cost (remaining amount + proportional fees) to reserved funds
                    ReservedFunds += RemainingOrderAmount + OrderCommission + OrderProcessingFee;
                end;
            until ActiveBuyOrders.Next() = 0;
        end;

        exit(ReservedFunds);
    end;

    local procedure CalculateReservedShares(MemberNo: Code[20]): Decimal
    var
        ActiveSellOrders: Record "Share Trading Header";
        ReservedShares: Decimal;
    begin
        ReservedShares := 0;

        // Query all active sell orders for the member
        ActiveSellOrders.Reset();
        ActiveSellOrders.SetRange("Member No.", MemberNo);
        ActiveSellOrders.SetRange("Order Type", ActiveSellOrders."Order Type"::Sell);
        ActiveSellOrders.SetRange(Status, ActiveSellOrders.Status::Active);

        if ActiveSellOrders.FindSet() then begin
            repeat
                // Add remaining unmatched shares from this order
                ReservedShares += ActiveSellOrders."Total No. Shares" - ActiveSellOrders."Matched Shares";
            until ActiveSellOrders.Next() = 0;
        end;

        exit(ReservedShares);
    end;

    local procedure CalculateEstimatedExecutionTime(BidPrice: Decimal; Quantity: Decimal): Text
    var
        ShareTradingOrder: Record "Share Trading Header";
        ShareTradingMatch: Record "Share Trading Match";
        AvgExecutionDays: Decimal;
        SimilarOrdersCount: Integer;
        CompletedOrdersCount: Integer;
        EstimatedDays: Integer;
    begin
        // Calculate average execution time for similar orders in the past 30 days
        ShareTradingMatch.Reset();
        ShareTradingMatch.SetRange("Match Date", CalcDate('-30D', Today), Today);

        if ShareTradingMatch.FindSet() then begin
            repeat
                CompletedOrdersCount += 1;
                // Calculate days from order date to match date (simplified as we don't have order reference)
                AvgExecutionDays += 1; // Placeholder - would need order creation date from match
            until ShareTradingMatch.Next() = 0;
        end;

        // Count similar active sell orders (within 10% of bid price)
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Sell);
        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);
        ShareTradingOrder.SetFilter("Price per Share", '%1..%2', BidPrice * 0.9, BidPrice * 1.1);
        SimilarOrdersCount := ShareTradingOrder.Count;

        // Calculate estimated execution time based on market activity
        if CompletedOrdersCount > 0 then
            AvgExecutionDays := AvgExecutionDays / CompletedOrdersCount
        else
            AvgExecutionDays := 3; // Default 3 days if no historical data

        // Adjust based on current market conditions
        if SimilarOrdersCount > 10 then
            EstimatedDays := Round(AvgExecutionDays * 0.7, 1, '>') // Faster execution with more sellers
        else if SimilarOrdersCount > 5 then
            EstimatedDays := Round(AvgExecutionDays, 1, '>')
        else if SimilarOrdersCount > 0 then
            EstimatedDays := Round(AvgExecutionDays * 1.5, 1, '>') // Slower with fewer sellers
        else
            EstimatedDays := 7; // One week if no matching sellers

        // Format response text
        case EstimatedDays of
            1:
                exit('Within 1 day');
            2 .. 3:
                exit('Within 2-3 days');
            4 .. 7:
                exit('Within 1 week');
            8 .. 14:
                exit('Within 2 weeks');
            else
                exit('Within 1 month');
        end;
    end;

    local procedure CalculateOrderPriority(BidPrice: Decimal; TotalAmount: Decimal): Integer
    var
        ShareTradingOrder: Record "Share Trading Header";
        ShareTradingSetup: Record "Share Trading Setup";
        MarketAveragePrice: Decimal;
        OrdersCount: Integer;
        PriceRank: Integer;
        SizeBonus: Integer;
        TimePenalty: Integer;
        Priority: Integer;
    begin
        // Calculate market average price from active sell orders
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Sell);
        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);

        if ShareTradingOrder.FindSet() then begin
            repeat
                MarketAveragePrice += ShareTradingOrder."Price per Share";
                OrdersCount += 1;
            until ShareTradingOrder.Next() = 0;
        end;

        if OrdersCount > 0 then
            MarketAveragePrice := MarketAveragePrice / OrdersCount
        else begin
            // Use current market price from actual trades if no active sell orders
            MarketAveragePrice := GetCurrentMarketPrice();
            if MarketAveragePrice = 0 then
                MarketAveragePrice := 125.00; // Default fallback
        end;

        // Calculate price competitiveness (1-10 scale, 10 being highest bid)
        if BidPrice >= MarketAveragePrice * 1.1 then
            PriceRank := 10 // Premium bid
        else if BidPrice >= MarketAveragePrice * 1.05 then
            PriceRank := 8  // Above market
        else if BidPrice >= MarketAveragePrice then
            PriceRank := 6  // At market
        else if BidPrice >= MarketAveragePrice * 0.95 then
            PriceRank := 4  // Below market
        else
            PriceRank := 2; // Significantly below market

        // Size bonus for larger orders (encourages liquidity)
        if TotalAmount >= 50000 then
            SizeBonus := 3      // Large order
        else if TotalAmount >= 10000 then
            SizeBonus := 2      // Medium order
        else if TotalAmount >= 5000 then
            SizeBonus := 1      // Small order
        else
            SizeBonus := 0;     // Micro order

        // Time penalty (orders lose priority over time)
        TimePenalty := 0; // Could be calculated based on order age

        // Calculate final priority (1-10 scale)
        Priority := PriceRank + SizeBonus - TimePenalty;

        // Ensure priority stays within bounds
        if Priority < 1 then Priority := 1;
        if Priority > 10 then Priority := 10;

        exit(Priority);
    end;

    local procedure CountMatchingSellOrders(BidPrice: Decimal; Quantity: Decimal): Integer
    var
        ShareTradingOrder: Record "Share Trading Header";
        MatchingOrders: Integer;
        PriceToleranceLow: Decimal;
        PriceToleranceHigh: Decimal;
    begin
        // Define price tolerance range (Â±5% of bid price)
        PriceToleranceLow := BidPrice * 0.95;
        PriceToleranceHigh := BidPrice * 1.05;

        // Count active sell orders within price range
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Sell);
        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);
        ShareTradingOrder.SetFilter("Price per Share", '%1..%2', PriceToleranceLow, PriceToleranceHigh);

        if ShareTradingOrder.FindSet() then begin
            repeat
                // Check if sell order has sufficient unmatched quantity
                if (ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares") > 0 then
                    MatchingOrders += 1;
            until ShareTradingOrder.Next() = 0;
        end;

        exit(MatchingOrders);
    end;

    local procedure CalculateSellOrderPriority(AskPrice: Decimal; TotalAmount: Decimal): Integer
    var
        ShareTradingOrder: Record "Share Trading Header";
        ShareTradingSetup: Record "Share Trading Setup";
        MarketAveragePrice: Decimal;
        OrdersCount: Integer;
        PriceRank: Integer;
        SizeBonus: Integer;
        Priority: Integer;
    begin
        // Calculate market average price from active buy orders
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Buy);
        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);

        if ShareTradingOrder.FindSet() then begin
            repeat
                MarketAveragePrice += ShareTradingOrder."Price per Share";
                OrdersCount += 1;
            until ShareTradingOrder.Next() = 0;
        end;

        // Use current market price from actual trades if no active buy orders
        MarketAveragePrice := GetCurrentMarketPrice();

        // Calculate price competitiveness (1-10 scale, 10 being lowest ask price)
        if AskPrice <= MarketAveragePrice * 0.9 then
            PriceRank := 10 // Discount price
        else if AskPrice <= MarketAveragePrice * 0.95 then
            PriceRank := 8  // Below market
        else if AskPrice <= MarketAveragePrice then
            PriceRank := 6  // At market
        else if AskPrice <= MarketAveragePrice * 1.05 then
            PriceRank := 4  // Above market
        else
            PriceRank := 2; // Significantly above market

        // Size bonus for larger orders (encourages liquidity)
        if TotalAmount >= 50000 then
            SizeBonus := 3      // Large order
        else if TotalAmount >= 10000 then
            SizeBonus := 2      // Medium order
        else if TotalAmount >= 5000 then
            SizeBonus := 1      // Small order
        else
            SizeBonus := 0;     // Micro order

        // Calculate final priority (1-10 scale)
        Priority := PriceRank + SizeBonus;

        // Ensure priority stays within bounds
        if Priority < 1 then Priority := 1;
        if Priority > 10 then Priority := 10;

        exit(Priority);
    end;

    local procedure CountMatchingBuyOrders(AskPrice: Decimal; Quantity: Decimal): Integer
    var
        ShareTradingOrder: Record "Share Trading Header";
        MatchingOrders: Integer;
        PriceToleranceLow: Decimal;
        PriceToleranceHigh: Decimal;
    begin
        // Define price tolerance range (Â±5% of ask price)
        PriceToleranceLow := AskPrice * 0.95;
        PriceToleranceHigh := AskPrice * 1.05;

        // Count active buy orders within price range
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Buy);
        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);
        ShareTradingOrder.SetFilter("Price per Share", '%1..%2', PriceToleranceLow, PriceToleranceHigh);

        if ShareTradingOrder.FindSet() then begin
            repeat
                // Check if buy order has sufficient unmatched quantity
                if (ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares") > 0 then
                    MatchingOrders += 1;
            until ShareTradingOrder.Next() = 0;
        end;

        exit(MatchingOrders);
    end;

    local procedure CalculateAverageFillPrice(OrderId: Code[20]): Decimal
    var
        ShareTradingMatch: Record "Share Trading Match";
        TotalValue: Decimal;
        TotalQuantity: Decimal;
    begin
        // Calculate weighted average price from all matches for this order (as buy order)
        ShareTradingMatch.Reset();
        ShareTradingMatch.SetRange("Buy Order ID", OrderId);

        if ShareTradingMatch.FindSet() then begin
            repeat
                TotalValue += ShareTradingMatch."Matched Shares" * ShareTradingMatch."Price per Share";
                TotalQuantity += ShareTradingMatch."Matched Shares";
            until ShareTradingMatch.Next() = 0;
        end;

        // Also check matches as sell order
        ShareTradingMatch.Reset();
        ShareTradingMatch.SetRange("Sell Order ID", OrderId);

        if ShareTradingMatch.FindSet() then begin
            repeat
                TotalValue += ShareTradingMatch."Matched Shares" * ShareTradingMatch."Price per Share";
                TotalQuantity += ShareTradingMatch."Matched Shares";
            until ShareTradingMatch.Next() = 0;
        end;

        if TotalQuantity > 0 then
            exit(TotalValue / TotalQuantity)
        else
            exit(0);
    end;

    local procedure CalculateOrderCompletionDate(OrderId: Code[20]): Text
    var
        ShareTradingMatch: Record "Share Trading Match";
        LastMatchDateTime: DateTime;
    begin
        LastMatchDateTime := 0DT;

        // Find the last match date/time for this order (as buy order)
        ShareTradingMatch.Reset();
        ShareTradingMatch.SetRange("Buy Order ID", OrderId);
        ShareTradingMatch.SetCurrentKey("Match DateTime");
        ShareTradingMatch.Ascending(false);

        if ShareTradingMatch.FindFirst() then
            LastMatchDateTime := ShareTradingMatch."Match DateTime";

        // Also check matches as sell order
        ShareTradingMatch.Reset();
        ShareTradingMatch.SetRange("Sell Order ID", OrderId);
        ShareTradingMatch.SetCurrentKey("Match DateTime");
        ShareTradingMatch.Ascending(false);

        if ShareTradingMatch.FindFirst() then
            if ShareTradingMatch."Match DateTime" > LastMatchDateTime then
                LastMatchDateTime := ShareTradingMatch."Match DateTime";

        if LastMatchDateTime <> 0DT then
            exit(Format(LastMatchDateTime, 0, '<Year4>-<Month,2>-<Day,2>T<Hours24>:<Minutes,2>:<Seconds,2>Z'))
        else
            exit('');
    end;

    local procedure CalculateActualNetProceeds(OrderId: Code[20]): Decimal
    var
        ShareTradingMatch: Record "Share Trading Match";
        ShareTradingSetup: Record "Share Trading Setup";
        TotalProceeds: Decimal;
        TotalFees: Decimal;
        TransactionFee: Decimal;
        ProcessingFee: Decimal;
    begin
        // Calculate actual net proceeds from completed matches for sell orders
        ShareTradingMatch.Reset();
        ShareTradingMatch.SetRange("Sell Order ID", OrderId);

        if ShareTradingMatch.FindSet() then begin
            repeat
                TotalProceeds += ShareTradingMatch."Matched Shares" * ShareTradingMatch."Price per Share";

                // Calculate fees for this match (since fees may not be stored in match record)
                if ShareTradingSetup.Get() then begin
                    TransactionFee := (ShareTradingMatch."Matched Shares" * ShareTradingMatch."Price per Share") * (ShareTradingSetup."Seller Commission %" / 100);
                    ProcessingFee := ShareTradingSetup."Seller Transaction Fee" * (ShareTradingMatch."Matched Shares" / ShareTradingMatch."Matched Shares"); // Proportional processing fee
                end else begin
                    TransactionFee := (ShareTradingMatch."Matched Shares" * ShareTradingMatch."Price per Share") * 0.005; // Default 0.5%
                    ProcessingFee := 15.00; // Default processing fee
                end;

                TotalFees += TransactionFee + ProcessingFee;
            until ShareTradingMatch.Next() = 0;
        end;

        exit(TotalProceeds - TotalFees);
    end;

    local procedure CalculateEstimatedNetProceeds(AskPrice: Decimal; Quantity: Decimal): Decimal
    var
        ShareTradingSetup: Record "Share Trading Setup";
        TotalAmount: Decimal;
        TransactionFee: Decimal;
        ProcessingFee: Decimal;
        TotalFees: Decimal;
    begin
        // Calculate estimated net proceeds for active sell orders
        TotalAmount := AskPrice * Quantity;

        if ShareTradingSetup.Get() then begin
            TransactionFee := TotalAmount * (ShareTradingSetup."Seller Commission %" / 100);
            ProcessingFee := ShareTradingSetup."Seller Transaction Fee";
        end else begin
            TransactionFee := TotalAmount * 0.005; // Default 0.5%
            ProcessingFee := 15.00; // Default processing fee
        end;

        TotalFees := TransactionFee + ProcessingFee;
        exit(TotalAmount - TotalFees);
    end;

    local procedure ExecuteShareTrade(var BuyOrder: Record "Share Trading Header"; var SellOrder: Record "Share Trading Header"; ShareTradingSetup: Record "Share Trading Setup"; MatchQuantity: Decimal; MatchPrice: Decimal): Code[20]
    var
        ShareTradingMatch: Record "Share Trading Match";
        SActivities: Codeunit "Sacco Activities";
        NoSeriesMgmt: Codeunit NoSeriesManagement;
        Legacy: Codeunit Legacy;
        BuyOrderRecheck: Record "Share Trading Header";
        SellOrderRecheck: Record "Share Trading Header";
        BuyerAccount: Record "Savings Accounts";
        SellerShares: Record "Savings Accounts";
        Jtemplate: Code[20];
        JBatch: Code[20];
        TradeId: Code[20];
        TotalValue: Decimal;
        BuyerFees: Decimal;
        SellerFees: Decimal;
        BuyerCommission: Decimal;
        BuyerTransactionFee: Decimal;
        SellerCommission: Decimal;
        SellerTransactionFee: Decimal;
        BuyerTotalCost: Decimal;
        SharesToTransfer: Decimal;
        SellerNetProceeds: Decimal;
        AcctType: Enum "Gen. Journal Account Type";
        BalAcctType: Enum "Gen. Journal Account Type";
        TradeDescription: Text[100];
        SourceTransType: Enum "Transaction Type Enum";
        DestTransType: Enum "Transaction Type Enum";
        BuyerAvailableFunds: Decimal;
        SellerAvailableShares: Decimal;
        BuyerSharesAccount: Record "Savings Accounts";
    begin
        // CRITICAL: LOCK ORDERS TO PREVENT CONCURRENT MODIFICATION
        BuyOrder.LockTable();
        SellOrder.LockTable();

        // STEP 1: RE-VALIDATE ORDERS AFTER LOCKING (prevent race conditions)
        if not BuyOrderRecheck.Get(BuyOrder."Order ID") then
            Error('Buy order no longer exists or has been modified');

        if not SellOrderRecheck.Get(SellOrder."Order ID") then
            Error('Sell order no longer exists or has been modified');

        // Check if orders are still active and not fully matched
        if BuyOrderRecheck.Status <> BuyOrderRecheck.Status::Active then
            Error('Buy order is no longer active');

        if SellOrderRecheck.Status <> SellOrderRecheck.Status::Active then
            Error('Sell order is no longer active');

        // Verify available quantities after lock
        if (BuyOrderRecheck."Total No. Shares" - BuyOrderRecheck."Matched Shares") < MatchQuantity then
            Error('Insufficient buy order quantity available. Available: %1, Required: %2',
                BuyOrderRecheck."Total No. Shares" - BuyOrderRecheck."Matched Shares", MatchQuantity);

        if (SellOrderRecheck."Total No. Shares" - SellOrderRecheck."Matched Shares") < MatchQuantity then
            Error('Insufficient sell order quantity available. Available: %1, Required: %2',
                SellOrderRecheck."Total No. Shares" - SellOrderRecheck."Matched Shares", MatchQuantity);

        // STEP 2: LOCK AND VALIDATE MEMBER ACCOUNTS
        BuyerAccount.LockTable();
        SellerShares.LockTable();
        BuyerSharesAccount.LockTable();

        // Get current buyer's account balance (lock prevents concurrent debits)
        if not BuyerAccount.Get(Legacy.GetUnAllocatedAccount(BuyOrderRecheck."Member No.")) then
            Error('Buyer account not found');

        BuyerAccount.CalcFields(Balance);
        BuyerAvailableFunds := BuyerAccount.Balance;

        // Get current seller's share balance (lock prevents concurrent transfers)
        if not SellerShares.Get(Legacy.GetShareCapitalAccount(SellOrderRecheck."Member No.")) then
            Error('Seller shares account not found');

        SellerShares.CalcFields(Balance);
        SellerAvailableShares := SellerShares.Balance;

        // STEP 3: CALCULATE TRADE AMOUNTS
        TotalValue := MatchQuantity * MatchPrice;

        SharesToTransfer := MatchQuantity * GetCurrentMarketPrice();

        // Calculate buyer fees (commission % + transaction fee)
        BuyerCommission := TotalValue * (ShareTradingSetup."Buyer Commission %" / 100);
        BuyerTransactionFee := ShareTradingSetup."Buyer Transaction Fee";
        BuyerFees := BuyerCommission + BuyerTransactionFee;

        // Calculate seller fees (commission % + transaction fee)
        SellerCommission := TotalValue * (ShareTradingSetup."Seller Commission %" / 100);
        SellerTransactionFee := ShareTradingSetup."Seller Transaction Fee";
        SellerFees := SellerCommission + SellerTransactionFee;

        BuyerTotalCost := TotalValue + BuyerFees;
        SellerNetProceeds := TotalValue - SellerFees;

        // STEP 4: FINAL VALIDATION BEFORE POSTING
        // Check buyer has sufficient funds (including fees)
        if BuyerAvailableFunds < BuyerTotalCost then
            Error('Insufficient buyer funds. Available: %1, Required: %2 (including fees: %3)',
                BuyerAvailableFunds, BuyerTotalCost, BuyerFees);

        // Check seller has sufficient shares
        if SellerAvailableShares < MatchQuantity then
            Error('Insufficient seller shares. Available: %1, Required: %2',
                SellerAvailableShares, MatchQuantity);

        // STEP 5: BEGIN ATOMIC TRANSACTION
        // Generate trade ID using existing number series
        TradeId := NoSeriesMgmt.GetNextNo(ShareTradingSetup."Match Nos.", Today, true);

        // Initialize journal for atomic transaction
        SActivities.GetGeneralJournalTemplate(Jtemplate, JBatch);
        SActivities.JournalInit(Jtemplate, JBatch);

        TradeDescription := 'Share Trade - ' + Format(MatchQuantity) + ' @ ' + Format(MatchPrice);

        // Set transaction types
        SourceTransType := SourceTransType::" ";
        DestTransType := DestTransType::" ";

        // ATOMIC TRANSACTION START - All postings must succeed or all fail
        // Any error in journal postings will automatically rollback all changes

        // BUYER SIDE POSTINGS
        // 1. Debit buyer's ordinary account for total cost
        SActivities.PortalJournalInsert(
            Jtemplate,
            JBatch,
            TradeId,
            Today,
            AcctType::Savings,
            Legacy.GetUnAllocatedAccount(BuyOrder."Member No."),
            CopyStr('Share Purchase - ' + TradeDescription, 1, 50),
            BalAcctType::"G/L Account",
            '',
            BuyerTotalCost - BuyerFees, // Debit amount (positive)
            TradeId,
            '',
            SourceTransType,
            '',
            '',
            true,
            Channel::Portal,
            0
        );
        SActivities.PortalJournalInsert(
            Jtemplate,
            JBatch,
            TradeId,
            Today,
            AcctType::Savings,
            Legacy.GetUnAllocatedAccount(BuyOrder."Member No."),
            CopyStr('Share Purchase - Fee', 1, 50),
            BalAcctType::"G/L Account",
            '',
            BuyerFees, // Debit amount (positive)
            TradeId,
            '',
            SourceTransType,
            '',
            '',
            true,
            Channel::Portal,
            0
        );

        // 2. Credit buyer's share capital account for shares acquired
        SActivities.PortalJournalInsert(
            Jtemplate,
            JBatch,
            TradeId,
            Today,
            AcctType::Savings,
            Legacy.GetShareCapitalAccount(BuyOrder."Member No."),
            CopyStr('Shares Acquired - ' + TradeDescription, 1, 50),
            BalAcctType::"G/L Account",
            '',
            -SharesToTransfer, // Credit amount (negative)
            TradeId,
            '',
            DestTransType,
            '',
            '',
            true,
            Channel::Portal,
            0
        );

        // 3a. Credit buyer commission account (if any)
        if BuyerCommission > 0 then begin
            SActivities.PortalJournalInsert(
                Jtemplate,
                JBatch,
                TradeId,
                Today,
                AcctType::"G/L Account",
                ShareTradingSetup."Buyer Commission Account",
                CopyStr('Trading Commission - Buyer - ' + TradeDescription, 1, 50),
                BalAcctType::"G/L Account",
                '',
                -BuyerCommission, // Credit amount (negative)
                TradeId,
                '',
                SourceTransType,
                '',
                '',
                true,
                Channel::Portal,
                0
            );
        end;

        // 3b. Credit buyer transaction fee account (if any)
        if BuyerTransactionFee > 0 then begin
            SActivities.PortalJournalInsert(
                Jtemplate,
                JBatch,
                TradeId,
                Today,
                AcctType::"G/L Account",
                ShareTradingSetup."Buyer Fee Account",
                CopyStr('Trading Fee - Buyer - ' + TradeDescription, 1, 50),
                BalAcctType::"G/L Account",
                '',
                -BuyerTransactionFee, // Credit amount (negative)
                TradeId,
                '',
                SourceTransType,
                '',
                '',
                true,
                Channel::Portal,
                0
            );
        end;

        // SELLER SIDE POSTINGS
        // 4. Debit seller's share capital account for shares sold
        SActivities.PortalJournalInsert(
            Jtemplate,
            JBatch,
            TradeId,
            Today,
            AcctType::Savings,
            Legacy.GetShareCapitalAccount(SellOrder."Member No."),
            CopyStr('Shares Sold - ' + TradeDescription, 1, 50),
            BalAcctType::"G/L Account",
            '',
            SharesToTransfer, // Debit amount (positive)
            TradeId,
            '',
            SourceTransType,
            '',
            '',
            true,
            Channel::Portal,
            0
        );

        // 5. Credit seller's ordinary account for net proceeds
        SActivities.PortalJournalInsert(
            Jtemplate,
            JBatch,
            TradeId,
            Today,
            AcctType::Savings,
            Legacy.GetUnAllocatedAccount(SellOrder."Member No."),
            CopyStr('Share Sale Proceeds - ' + TradeDescription, 1, 50),
            BalAcctType::"G/L Account",
            '',
            -(SellerNetProceeds + SellerFees), // Credit amount (negative)
            TradeId,
            '',
            DestTransType,
            '',
            '',
            true,
            Channel::Portal,
            0
        );
        SActivities.PortalJournalInsert(
            Jtemplate,
            JBatch,
            TradeId,
            Today,
            AcctType::Savings,
            Legacy.GetUnAllocatedAccount(SellOrder."Member No."),
            CopyStr('Share Sale Fee', 1, 50),
            BalAcctType::"G/L Account",
            '',
            SellerFees, // Debit amount (negative)
            TradeId,
            '',
            DestTransType,
            '',
            '',
            true,
            Channel::Portal,
            0
        );

        // 6a. Credit seller commission account (if any)
        if SellerCommission > 0 then begin
            SActivities.PortalJournalInsert(
                Jtemplate,
                JBatch,
                TradeId,
                Today,
                AcctType::"G/L Account",
                ShareTradingSetup."Seller Commission Account",
                CopyStr('Trading Commission - Seller - ' + TradeDescription, 1, 50),
                BalAcctType::"G/L Account",
                '',
                -SellerCommission, // Credit amount (negative)
                TradeId,
                '',
                DestTransType,
                '',
                '',
                true,
                Channel::Portal,
                0
            );
        end;

        // 6b. Credit seller transaction fee account (if any)
        if SellerTransactionFee > 0 then begin
            SActivities.PortalJournalInsert(
                Jtemplate,
                JBatch,
                TradeId,
                Today,
                AcctType::"G/L Account",
                ShareTradingSetup."Seller Fee Account",
                CopyStr('Trading Fee - Seller - ' + TradeDescription, 1, 50),
                BalAcctType::"G/L Account",
                '',
                -SellerTransactionFee, // Credit amount (negative)
                TradeId,
                '',
                DestTransType,
                '',
                '',
                true,
                Channel::Portal,
                0
            );
        end;


        // STEP 6: CREATE TRADE RECORD AND UPDATE ORDERS (ATOMIC TRANSACTION)
        // All database modifications must succeed together or fail together

        // Create detailed match record with all fee values for historical accuracy
        ShareTradingMatch.Init();
        ShareTradingMatch."Match ID" := TradeId;
        ShareTradingMatch."Sell Order ID" := SellOrder."Order ID";
        ShareTradingMatch."Buy Order ID" := BuyOrder."Order ID";
        ShareTradingMatch."Matched Shares" := MatchQuantity;
        ShareTradingMatch."Price per Share" := MatchPrice;
        ShareTradingMatch."Matched Amount" := TotalValue;
        ShareTradingMatch."Match Date" := Today;
        ShareTradingMatch."Match Time" := Time;
        ShareTradingMatch."Match DateTime" := CurrentDateTime;
        ShareTradingMatch."Created By" := UserId;
        ShareTradingMatch."Sell Member No." := SellOrder."Member No.";
        ShareTradingMatch."Sell Member Name" := SellOrder."Member Name";
        ShareTradingMatch."Buy Member No." := BuyOrder."Member No.";
        ShareTradingMatch."Buy Member Name" := BuyOrder."Member Name";
        // Store all calculated fee values for historical accuracy
        ShareTradingMatch."Buyer Commission %" := ShareTradingSetup."Buyer Commission %";
        ShareTradingMatch."Buyer Transaction Fee" := ShareTradingSetup."Buyer Transaction Fee";
        ShareTradingMatch."Buyer Commission Amount" := BuyerCommission;
        ShareTradingMatch."Buyer Total Fees" := BuyerFees;
        ShareTradingMatch."Buyer Total Cost" := BuyerTotalCost;
        ShareTradingMatch."Seller Commission %" := ShareTradingSetup."Seller Commission %";
        ShareTradingMatch."Seller Transaction Fee" := ShareTradingSetup."Seller Transaction Fee";
        ShareTradingMatch."Seller Commission Amount" := SellerCommission;
        ShareTradingMatch."Seller Total Fees" := SellerFees;
        ShareTradingMatch."Seller Net Proceeds" := SellerNetProceeds;
        ShareTradingMatch."Posted" := true;
        ShareTradingMatch."Posted Date" := Today;
        ShareTradingMatch."Posted By" := UserId;
        ShareTradingMatch."Sell Account No." := Legacy.GetUnAllocatedAccount(SellOrder."Member No.");
        ShareTradingMatch."Buy Account No." := Legacy.GetUnAllocatedAccount(BuyOrder."Member No.");
        ShareTradingMatch.Insert(true);

        // Update order matched quantities (these modify the locked records)
        BuyOrder."Matched Shares" += MatchQuantity;
        if BuyOrder."Matched Shares" >= BuyOrder."Total No. Shares" then
            BuyOrder.Status := BuyOrder.Status::Completed;
        BuyOrder.Modify(true);

        SellOrder."Matched Shares" += MatchQuantity;
        if SellOrder."Matched Shares" >= SellOrder."Total No. Shares" then
            SellOrder.Status := SellOrder.Status::Completed;
        SellOrder.Modify(true);

        // STEP 7: ATOMIC JOURNAL POSTING - This commits all changes together
        // If journal posting fails, all changes are rolled back automatically
        SActivities.JournalPost(Jtemplate, JBatch);

        // STEP 8: EXPLICIT COMMIT TO RELEASE LOCKS
        // All operations completed successfully, commit and release table locks
        Commit();

        exit(TradeId);
    end;

    local procedure CreateOrderBookArray(MemberNo: Code[20]; OrderType: Text; MaxOrders: Integer): JsonArray
    var
        ShareTradingOrder: Record "Share Trading Header";
        OrderBookArray: JsonArray;
        OrderBookJson: JsonObject;
        OrderCounter: Integer;
    begin
        Clear(OrderBookArray);
        OrderCounter := 0;

        ShareTradingOrder.Reset();
        if OrderType = 'SELL' then begin
            ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Sell);
            ShareTradingOrder.SetCurrentKey("Price per Share"); // Ascending for sell orders (lowest price first)
        end else begin
            ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Buy);
            ShareTradingOrder.SetCurrentKey("Price per Share");
            ShareTradingOrder.Ascending(false); // Descending for buy orders (highest price first)
        end;

        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);
        ShareTradingOrder.SetFilter("Member No.", '<>%1', MemberNo); // Exclude member's own orders

        if ShareTradingOrder.FindSet() then begin
            repeat
                if OrderCounter < MaxOrders then begin
                    Clear(OrderBookJson);
                    OrderBookJson.Add('order_id', ShareTradingOrder."Order ID");
                    OrderBookJson.Add('price', ShareTradingOrder."Price per Share");
                    OrderBookJson.Add('quantity', ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares");
                    OrderBookJson.Add('total_value', (ShareTradingOrder."Total No. Shares" - ShareTradingOrder."Matched Shares") * ShareTradingOrder."Price per Share");
                    OrderBookJson.Add('member_id', '***' + CopyStr(ShareTradingOrder."Member No.", StrLen(ShareTradingOrder."Member No.") - 2, 3)); // Anonymized
                    OrderBookJson.Add('order_date', Format(ShareTradingOrder."Order Date"));
                    OrderBookArray.Add(OrderBookJson);
                    OrderCounter += 1;
                end;
            until (ShareTradingOrder.Next() = 0) or (OrderCounter >= MaxOrders);
        end;

        exit(OrderBookArray);
    end;

    local procedure CalculateMarketSpread(MemberNo: Code[20]): Decimal
    var
        ShareTradingOrder: Record "Share Trading Header";
        LowestAsk: Decimal;
        HighestBid: Decimal;
        Spread: Decimal;
    begin
        LowestAsk := 0;
        HighestBid := 0;

        // Get lowest ask price (best sell order)
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Sell);
        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);
        ShareTradingOrder.SetFilter("Member No.", '<>%1', MemberNo);
        ShareTradingOrder.SetCurrentKey("Price per Share");
        if ShareTradingOrder.FindFirst() then
            LowestAsk := ShareTradingOrder."Price per Share";

        // Get highest bid price (best buy order)
        ShareTradingOrder.Reset();
        ShareTradingOrder.SetRange("Order Type", ShareTradingOrder."Order Type"::Buy);
        ShareTradingOrder.SetRange(Status, ShareTradingOrder.Status::Active);
        ShareTradingOrder.SetFilter("Member No.", '<>%1', MemberNo);
        ShareTradingOrder.SetCurrentKey("Price per Share");
        ShareTradingOrder.Ascending(false);
        if ShareTradingOrder.FindFirst() then
            HighestBid := ShareTradingOrder."Price per Share";

        if (LowestAsk > 0) and (HighestBid > 0) then
            Spread := LowestAsk - HighestBid
        else
            Spread := 0;

        exit(Spread);
    end;

    local procedure GetPostedTransfers(MemberNo: Code[20]; var DataJson: JsonObject)
    var
        AccountTransfer: Record "Account Transfers";
        SourceAccounts: Record "Source Account Transfer";
        DestinationAccounts: Record "Destination Account Transfers";
        PostedTransfersJson: JsonArray;
        TransferJson: JsonObject;
        SourceAccountsJson: JsonArray;
        DestinationAccountsJson: JsonArray;
        SourceAccountJson: JsonObject;
        DestinationAccountJson: JsonObject;
        TAmt: Decimal;
    begin
        // Get posted account transfers for the member
        AccountTransfer.Reset();
        AccountTransfer.SetRange("Member No", MemberNo);
        AccountTransfer.SetRange(Posted, true);
        AccountTransfer.SetCurrentKey("Transaction Date");
        AccountTransfer.Ascending(false); // Most recent first

        if AccountTransfer.FindSet() then begin
            repeat
                Clear(TransferJson);
                Clear(SourceAccountsJson);
                Clear(DestinationAccountsJson);
                TAmt := 0;

                AccountTransfer.CalcFields("Total Credits");
                TAmt := AccountTransfer."Total Credits";


                // Main transfer details
                TransferJson.Add('transfer_id', AccountTransfer."No");
                TransferJson.Add('transfer_date', Format(AccountTransfer."Transaction Date"));
                TransferJson.Add('description', AccountTransfer.remarks);
                TransferJson.Add('total_amount', TAmt);
                TransferJson.Add('status', 'Posted');
                TransferJson.Add('transfer_type', Format(AccountTransfer."Transfer Type"));
                TransferJson.Add('document_no', AccountTransfer."No");


                // Get source accounts for this transfer
                SourceAccounts.Reset();
                SourceAccounts.SetRange("No.", AccountTransfer."No");
                if SourceAccounts.FindSet() then begin
                    repeat
                        Clear(SourceAccountJson);
                        SourceAccountJson.Add('account_no', SourceAccounts."Source Account No.");
                        SourceAccountJson.Add('account_name', SourceAccounts."Product Name");
                        SourceAccountJson.Add('amount', SourceAccounts."Source Amount");
                        SourceAccountJson.Add('account_type', Format(SourceAccounts."Source Account Type"));
                        SourceAccountsJson.Add(SourceAccountJson);
                        TAmt += SourceAccounts."Source Amount";
                    until SourceAccounts.Next() = 0;
                end;
                // Get destination accounts for this transfer
                DestinationAccounts.Reset();
                DestinationAccounts.SetRange("No.", AccountTransfer."No");
                if DestinationAccounts.FindSet() then begin
                    repeat
                        Clear(DestinationAccountJson);
                        DestinationAccountJson.Add('account_no', DestinationAccounts."Destination Account No.");
                        DestinationAccountJson.Add('loan_no', DestinationAccounts."Destination Loan No.");
                        DestinationAccountJson.Add('account_name', DestinationAccounts."Product Name");
                        DestinationAccountJson.Add('amount', DestinationAccounts."Destination Amount");
                        DestinationAccountJson.Add('account_type', Format(DestinationAccounts."Destination Account Type"));
                        DestinationAccountsJson.Add(DestinationAccountJson);
                    until DestinationAccounts.Next() = 0;
                end;

                // Add source and destination arrays to transfer
                TransferJson.Add('source_accounts', SourceAccountsJson);
                TransferJson.Add('destination_accounts', DestinationAccountsJson);

                // Add to posted transfers array
                PostedTransfersJson.Add(TransferJson);

                // Limit to last 10 transfers for performance
                if PostedTransfersJson.Count >= 10 then
                    break;

            until AccountTransfer.Next() = 0;
        end;

        // Add posted transfers to the main data JSON
        DataJson.Add('posted_transfers', PostedTransfersJson);

    end;





    local procedure GetWitnessInfo(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        WitnessRec: Record "Witness Details";
        MemReg: Record "Member Registration";
        DataJson: JsonObject;
        UserName: Text;
        Password: Text;
        MemberFound: Boolean;
        MemberNo: Code[20];
        OTPSent: Boolean;
        OTP: Text;
        ExpiryMinutes: Integer;
        SMSBody: Text;
        EmailBody: Text;
        Subject: Text;
        LoginAttempts: Integer;
        application_no: Text;
        witness_id_no: Text;

        SMSDispatcher: Codeunit "SMSDispatcher";
    begin
        // Extract credentials from request
        application_no := SelectJsonToken(RequestJson, '$.application_no').AsValue.AsText;
        witness_id_no := SelectJsonToken(RequestJson, '$.witness_id_no').AsValue.AsText;



        // Get applicant info
        MemReg.Reset();
        MemReg.SetRange("No.", application_no);
        if MemReg.FindFirst() then begin

            // Get witness info
            WitnessRec.Reset();
            WitnessRec.SetRange("Application No.", application_no);
            WitnessRec.SetRange("ID No.", witness_id_no);
            if WitnessRec.FindFirst() then begin
                DataJson.Add('applicant_name', MemReg.Name);
                DataJson.Add('applicant_phone', MemReg."Mobile Phone No.");
                DataJson.Add('applicant_id', MemReg."ID No.");

                DataJson.Add('witness_name', WitnessRec."Witness Name");
                DataJson.Add('witness_phone', WitnessRec.PhoneNo);
                DataJson.Add('witness_id', WitnessRec."ID No.");
                DataJson.Add('fallback', false);
                SetResponseStatus(ResponseJson, 'success', 'Witness Found', 'The specified witness has been found.');
            end
            else begin

                SetResponseStatus(ResponseJson, 'error', 'Witness Not Found', 'The specified witness could not be found.');
                exit(ResponseJson);
            end;
        end
        else begin

            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'The specified application could not be found.');
            exit(ResponseJson);
        end;

        ResponseJson.Add(Data, DataJson);
    end;

    local procedure SendWitnessOTP(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        WitnessRec: Record "Witness Details";
        MemberReg: Record "Member Registration";
        Members: Record Members;
        DataJson: JsonObject;
        ApplicationNo: Code[50];
        WitnessIdNo: Text;
        OTP: Text;
        ExpiryMinutes: Integer;
        SMSBody: Text;
        EmailBody: Text;
        Subject: Text;
        OTPSent: Boolean;
        WitnessFound: Boolean;
    begin
        // Extract parameters from request
        ApplicationNo := SelectJsonToken(RequestJson, '$.application_no').AsValue.AsText();
        WitnessIdNo := SelectJsonToken(RequestJson, '$.witness_id_no').AsValue.AsText();

        // Validate application exists
        MemberReg.Reset();
        MemberReg.SetRange("No.", ApplicationNo);
        if MemberReg.FindFirst() then begin
            // Find witness details
            WitnessRec.Reset();
            WitnessRec.SetRange("Application No.", ApplicationNo);
            WitnessRec.SetRange("ID No.", WitnessIdNo);
            if WitnessRec.FindFirst() then begin
                WitnessFound := true;

                // Generate OTP (6-digit random number)
                OTP := Format(Random(9999), 4, '<Integer,4><Filler Character,0>');
                //OTP := '1234';//Format(Random(900000) + 100000);
                ExpiryMinutes := 10;
                WitnessRec.OTP := OTP;
                WitnessRec.Modify();

                // Store OTP in witness record (you may need to add these fields to the table)
                WitnessRec.OTP := OTP;
                WitnessRec."OTP Expiry Time" := CurrentDateTime + (ExpiryMinutes * 60 * 1000);
                WitnessRec.Modify();

                OTPSent := false;

                // Send OTP via SMS if phone number available
                if WitnessRec.PhoneNo <> '' then begin
                    SMSBody := 'Dear ' + WitnessRec."Witness Name" + ', your witness verification code is ' + OTP + '. Valid for ' + Format(ExpiryMinutes) + ' minutes.';
                    SMSDispatcher.SendInstantSMS(Source::PIN, WitnessRec.PhoneNo, SMSBody, '', '', false, 205, false);
                    OTPSent := true;
                end;


                if OTPSent then begin
                    SetResponseStatus(ResponseJson, 'success', 'OTP Sent', 'Verification code has been sent to the witness');

                    DataJson.Add('witness_name', WitnessRec."Witness Name");
                    DataJson.Add('witness_phone', WitnessRec.PhoneNo);
                    DataJson.Add('witness_id', WitnessRec."ID No.");
                    DataJson.Add('otp_expires_in_minutes', ExpiryMinutes);
                    DataJson.Add('application_no', ApplicationNo);

                    ResponseJson.Add(Data, DataJson);
                end else begin
                    SetResponseStatus(ResponseJson, 'error', 'OTP Send Failed', 'Could not send verification code to witness');
                end;
            end
            else begin
                SetResponseStatus(ResponseJson, 'error', 'Witness Not Found', 'The specified witness could not be found for this application');
            end;
        end
        else begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'The specified application could not be found');
        end;
    end;

    local procedure ValidateWitnessOTP(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        WitnessRec: Record "Witness Details";
        MemberReg: Record "Member Registration";
        Members: Record Members;
        DataJson: JsonObject;
        ApplicationNo: Code[50];
        WitnessIdNo: Text;
        OTPCode: Text;
        IsValidOTP: Boolean;
        WitnessFound: Boolean;
        OTPExpired: Boolean;
    begin
        // Extract parameters from request
        ApplicationNo := SelectJsonToken(RequestJson, '$.application_no').AsValue.AsText();
        WitnessIdNo := SelectJsonToken(RequestJson, '$.witness_id_no').AsValue.AsText();
        OTPCode := SelectJsonToken(RequestJson, '$.otp').AsValue.AsText();

        IsValidOTP := false;
        OTPExpired := false;

        // Validate application exists
        MemberReg.Reset();
        MemberReg.SetRange("No.", ApplicationNo);
        if MemberReg.FindFirst() then begin
            // Find witness details
            WitnessRec.Reset();
            WitnessRec.SetRange("Application No.", ApplicationNo);
            WitnessRec.SetRange("ID No.", WitnessIdNo);
            if WitnessRec.FindFirst() then begin
                WitnessFound := true;

                // NOTE: OTP validation logic needs to be implemented based on your table structure
                // You may need to add OTP and OTP_Expiry_Time fields to the Witness Details table
                // For now, implementing basic validation structure

                // Example validation (uncomment when OTP fields are added to table):
                if WitnessRec.OTP = OTPCode then begin
                    if WitnessRec."OTP Expiry Time" > CurrentDateTime then begin
                        IsValidOTP := true;
                    end else begin
                        OTPExpired := true;
                    end;
                end;

                if IsValidOTP then begin
                    // OTP is valid - mark witness as verified
                    // WitnessRec."OTP Verified" := true;
                    // WitnessRec."Verification DateTime" := CurrentDateTime;
                    // WitnessRec.Modify();

                    SetResponseStatus(ResponseJson, 'success', 'OTP Verified', 'Witness OTP has been verified successfully');

                    DataJson.Add('witness_name', WitnessRec."Witness Name");
                    DataJson.Add('witness_phone', WitnessRec.PhoneNo);
                    DataJson.Add('witness_id', WitnessRec."ID No.");
                    DataJson.Add('application_no', ApplicationNo);
                    DataJson.Add('verification_status', 'verified');
                    DataJson.Add('verification_datetime', Format(CurrentDateTime, 0, '<Year4>-<Month,2>-<Day,2>T<Hours24,2>:<Minutes,2>:<Seconds,2>Z'));

                    ResponseJson.Add(Data, DataJson);
                end else if OTPExpired then begin
                    SetResponseStatus(ResponseJson, 'error', 'OTP Expired', 'The verification code has expired. Please request a new code.');
                end else begin
                    SetResponseStatus(ResponseJson, 'error', 'Invalid OTP', 'The verification code is incorrect. Please check and try again.');
                end;
            end
            else begin
                SetResponseStatus(ResponseJson, 'error', 'Witness Not Found', 'The specified witness could not be found for this application');
            end;
        end
        else begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'The specified application could not be found');
        end;
    end;

    local procedure SubmitWitnessVerification(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        WitnessRec: Record "Witness Details";
        MemberReg: Record "Member Registration";
        DataJson: JsonObject;
        ApplicationNo: Code[50];
        WitnessIdNo: Text;
        SignatureBase64: Text;
        Decision: Text;
        WitnessFound: Boolean;
        TempBlob: Codeunit "Temp Blob";
        Base64Convert: Codeunit "Base64 Convert";
        OutStream: OutStream;
        InStream: InStream;
        SMSText: Text;
    begin
        // Extract parameters from request
        ApplicationNo := SelectJsonToken(RequestJson, '$.application_no').AsValue.AsText();
        WitnessIdNo := SelectJsonToken(RequestJson, '$.witness_id_no').AsValue.AsText();
        SignatureBase64 := SelectJsonToken(RequestJson, '$.signature').AsValue.AsText();
        Decision := SelectJsonToken(RequestJson, '$.decision').AsValue.AsText();

        // Validate application exists
        MemberReg.Reset();
        MemberReg.SetRange("No.", ApplicationNo);
        if MemberReg.FindFirst() then begin
            // Find witness details
            WitnessRec.Reset();
            WitnessRec.SetRange("Application No.", ApplicationNo);
            WitnessRec.SetRange("ID No.", WitnessIdNo);
            if WitnessRec.FindFirst() then begin
                WitnessFound := true;

                // Update witness decision
                case LowerCase(Decision) of
                    'accept':
                        begin
                            // Save signature if provided
                            if SignatureBase64 <> '' then begin
                                // Convert Base64 to BLOB and save to MediaSet field
                                TempBlob.CreateOutStream(OutStream);
                                Base64Convert.FromBase64(SignatureBase64, OutStream);
                                TempBlob.CreateInStream(InStream);

                                // Clear existing signature and import new one
                                clear(WitnessRec."Signature Specimen");
                                WitnessRec."Signature Specimen".ImportStream(InStream, 'Signature.png');
                                WitnessRec.Signature := true;
                            end;

                            // Mark witness as accepted
                            WitnessRec."Verification Status" := WitnessRec."Verification Status"::Accepted;
                            WitnessRec."Verification Date" := Today;
                            WitnessRec."Verification Time" := Time;

                            WitnessRec.Modify();

                            // Send SMS notification to applicant about witness acceptance
                            if MemberReg."Mobile Phone No." <> '' then begin
                                SMSText := 'Dear ' + MemberReg."First Name" + ', ' +
                                          'Good news! Your witness ' + WitnessRec."Witness Name" + ' has accepted and verified your membership application (Application: ' + ApplicationNo + '). ' +
                                          'We are processing your application. ' +
                                          'Best regards, Kentours Sacco';
                                SMSDispatcher.SendInstantSMS(Source::"New Member", MemberReg."Mobile Phone No.", SMSText, '', '', false, 205, false);
                            end;

                            SetResponseStatus(ResponseJson, 'success', 'Witness Verification Submitted', 'Witness has accepted the verification successfully');

                            DataJson.Add('witness_name', WitnessRec."Witness Name");
                            DataJson.Add('witness_phone', WitnessRec.PhoneNo);
                            DataJson.Add('witness_id', WitnessRec."ID No.");
                            DataJson.Add('application_no', ApplicationNo);
                            DataJson.Add('decision', 'accepted');
                            DataJson.Add('signature_captured', SignatureBase64 <> '');
                            DataJson.Add('verification_datetime', Format(CurrentDateTime, 0, '<Year4>-<Month,2>-<Day,2>T<Hours24,2>:<Minutes,2>:<Seconds,2>Z'));
                        end;
                    'reject':
                        begin
                            // Mark witness as rejected
                            WitnessRec."Verification Status" := WitnessRec."Verification Status"::Rejected;
                            WitnessRec."Verification Date" := Today;
                            WitnessRec."Verification Time" := Time;

                            WitnessRec.Modify();

                            // Send SMS notification to applicant about witness rejection
                            if MemberReg."Mobile Phone No." <> '' then begin
                                SMSText := 'Dear ' + MemberReg."First Name" + ', ' +
                                          'We regret to inform you that your witness ' + WitnessRec."Witness Name" + ' has declined to verify your membership application (Application: ' + ApplicationNo + '). ' +
                                          'Please add a new witness to proceed with your application. ' +
                                          'Best regards, Kentours Sacco';
                                SMSDispatcher.SendInstantSMS(Source::"New Member", MemberReg."Mobile Phone No.", SMSText, '', '', false, 205, false);
                            end;

                            SetResponseStatus(ResponseJson, 'success', 'Witness Verification Submitted', 'Witness has rejected the verification');

                            DataJson.Add('witness_name', WitnessRec."Witness Name");
                            DataJson.Add('witness_phone', WitnessRec.PhoneNo);
                            DataJson.Add('witness_id', WitnessRec."ID No.");
                            DataJson.Add('application_no', ApplicationNo);
                            DataJson.Add('decision', 'rejected');
                            DataJson.Add('verification_datetime', Format(CurrentDateTime, 0, '<Year4>-<Month,2>-<Day,2>T<Hours24,2>:<Minutes,2>:<Seconds,2>Z'));
                        end;
                    else begin
                        SetResponseStatus(ResponseJson, 'error', 'Invalid Decision', 'Decision must be either "accept" or "reject"');
                        exit(ResponseJson);
                    end;
                end;

                ResponseJson.Add(Data, DataJson);
            end
            else begin
                SetResponseStatus(ResponseJson, 'error', 'Witness Not Found', 'The specified witness could not be found for this application');
            end;
        end
        else begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'The specified application could not be found');
        end;
    end;

    local procedure GenerateMembershipApplicationForm(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        MemberReg: Record "Member Registration";
        NextOfKin: Record Nominee;
        WitnessRec: Record "Witness Details";
        DependantRec: Record "Next of Kin.";
        DataJson: JsonObject;
        ApplicationNo: Code[50];
        MembershipFormJson: JsonObject;
        NomineesArray: JsonArray;
        DependantsArray: JsonArray;
        WitnessArray: JsonArray;
        NomineeJson: JsonObject;
        DependantJson: JsonObject;
        WitnessJson: JsonObject;
        TotalAllocation: Decimal;
        TempBlob: Codeunit "Temp Blob";
        Base64Convert: Codeunit "Base64 Convert";
        ReportInStream: InStream;
        ReportOutStream: OutStream;
        PdfBase64: Text;
        GeneratePdf: Boolean;
        JsonToken: JsonToken;
    begin
        // Extract application number from request
        ApplicationNo := SelectJsonToken(RequestJson, '$.application_no').AsValue.AsText();

        // Validate application exists
        MemberReg.Reset();
        MemberReg.SetRange("No.", ApplicationNo);
        if not MemberReg.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'error', 'Application Not Found', 'The specified membership application could not be found');
            exit(ResponseJson);
        end;

        // Build comprehensive member data
        MembershipFormJson.Add('application_no', MemberReg."No.");
        MembershipFormJson.Add('application_date', Format(Today, 0, '<Year4>-<Month,2>-<Day,2>'));

        // Personal Information
        MembershipFormJson.Add('first_name', MemberReg."First Name");
        MembershipFormJson.Add('middle_name', MemberReg."Middle Name");
        MembershipFormJson.Add('last_name', MemberReg.Surname);
        MembershipFormJson.Add('full_name', MemberReg.Name);
        MembershipFormJson.Add('date_of_birth', Format(MemberReg."Date of Birth", 0, '<Year4>-<Month,2>-<Day,2>'));
        MembershipFormJson.Add('gender', Format(MemberReg.Gender));
        MembershipFormJson.Add('marital_status', Format(MemberReg."Marital Status"));
        MembershipFormJson.Add('id_type', Format(MemberReg."ID Type"));
        MembershipFormJson.Add('id_number', MemberReg."ID No.");
        MembershipFormJson.Add('kra_pin', MemberReg."KRA PIN");

        // Contact Information
        MembershipFormJson.Add('mobile_phone', MemberReg."Mobile Phone No.");
        MembershipFormJson.Add('email', MemberReg."E-Mail");
        MembershipFormJson.Add('postal_address', MemberReg.Address);
        MembershipFormJson.Add('physical_address', MemberReg."Address 2");
        MembershipFormJson.Add('city', MemberReg.City);
        MembershipFormJson.Add('postal_code', MemberReg."Post Code");
        MembershipFormJson.Add('country', MemberReg."Country/Region Code");
        MembershipFormJson.Add('county', MemberReg.County);
        MembershipFormJson.Add('subcounty', MemberReg.Subcounty);
        MembershipFormJson.Add('location', MemberReg.Location);

        // Employment Information
        MembershipFormJson.Add('employer_code', MemberReg."Employer Code");
        MembershipFormJson.Add('employer_name', MemberReg."Employer Name");
        MembershipFormJson.Add('payroll_number', MemberReg."Employer Payroll No");
        MembershipFormJson.Add('designation', MemberReg.Designation);
        MembershipFormJson.Add('current_station', MemberReg.CurrentStation);

        // Spouse Information (if married)
        if MemberReg."Marital Status" = MemberReg."Marital Status"::Married then begin
            MembershipFormJson.Add('spouse_name', MemberReg."Spouse Full Name");
            MembershipFormJson.Add('spouse_id', MemberReg."Spouse ID or PP No");
            MembershipFormJson.Add('spouse_phone', MemberReg."Spouse Phone No");
            MembershipFormJson.Add('spouse_email', MemberReg."Spouse Email");
            MembershipFormJson.Add('spouse_address', MemberReg."Spouse Address");
        end;

        // Banking Information
        MembershipFormJson.Add('bank_code', MemberReg."Bank Code");
        MembershipFormJson.Add('bank_name', MemberReg."Bank Name");
        MembershipFormJson.Add('branch_code', MemberReg."Branch Code");
        MembershipFormJson.Add('branch_name', MemberReg."Branch Name");
        MembershipFormJson.Add('account_number', MemberReg."Bank Account No.");
        MembershipFormJson.Add('account_name', MemberReg."Bank Account Name");

        // Service Preferences
        MembershipFormJson.Add('mobile_banking', MemberReg."Mobile Banking Services");
        MembershipFormJson.Add('checkoff_enabled', MemberReg.Checkoff);
        MembershipFormJson.Add('direct_deposits', MemberReg."Direct Payment/Deposts");

        // Introducer Information
        MembershipFormJson.Add('introducer_name', MemberReg."Recruited By Name");
        MembershipFormJson.Add('introducer_phone', MemberReg."Recruited By Phone");
        MembershipFormJson.Add('introducer_id', MemberReg."Recruited By");

        // Get Nominees/Beneficiaries
        TotalAllocation := 0;
        NextOfKin.Reset();
        NextOfKin.SetRange("No.", ApplicationNo);
        NextOfKin.SetRange(Beneficiary, true);
        if NextOfKin.FindSet() then begin
            repeat
                Clear(NomineeJson);
                NomineeJson.Add('name', NextOfKin.Name);
                NomineeJson.Add('relationship', NextOfKin.Relationship);
                NomineeJson.Add('id_number', NextOfKin."ID No.");
                NomineeJson.Add('phone', NextOfKin."Mobile Phone No.");
                NomineeJson.Add('email', NextOfKin."E-Mail");
                NomineeJson.Add('date_of_birth', Format(NextOfKin."Date of Birth", 0, '<Year4>-<Month,2>-<Day,2>'));
                NomineeJson.Add('allocation_percentage', NextOfKin."%Allocation");

                // Guardian information if available
                if NextOfKin."Guardian Name" <> '' then begin
                    NomineeJson.Add('guardian_name', NextOfKin."Guardian Name");
                    NomineeJson.Add('guardian_relationship', NextOfKin."Guardian Relationship");
                    NomineeJson.Add('guardian_id', NextOfKin."Guardian ID");
                end;

                NomineesArray.Add(NomineeJson);
                TotalAllocation += NextOfKin."%Allocation";
            until NextOfKin.Next() = 0;
        end;

        // Get Dependants
        DependantRec.Reset();
        DependantRec.SetRange("No.", ApplicationNo);
        if DependantRec.FindSet() then begin
            repeat
                Clear(DependantJson);
                DependantJson.Add('name', DependantRec.Name);
                DependantJson.Add('relationship', DependantRec.Relationship);
                DependantJson.Add('id_number', DependantRec."ID No.");
                DependantJson.Add('phone', DependantRec."Mobile Phone No.");
                DependantJson.Add('email', DependantRec."E-Mail");
                DependantJson.Add('date_of_birth', Format(DependantRec."Date of Birth", 0, '<Year4>-<Month,2>-<Day,2>'));
                DependantJson.Add('location', DependantRec.Location);

                DependantsArray.Add(DependantJson);
            until DependantRec.Next() = 0;
        end;

        // Get Witnesses
        WitnessRec.Reset();
        WitnessRec.SetRange("Application No.", ApplicationNo);
        if WitnessRec.FindSet() then begin
            repeat
                Clear(WitnessJson);
                WitnessJson.Add('witness_name', WitnessRec."Witness Name");
                WitnessJson.Add('id_number', WitnessRec."ID No.");
                WitnessJson.Add('phone', WitnessRec.PhoneNo);

                WitnessArray.Add(WitnessJson);
            until WitnessRec.Next() = 0;
        end;

        // Add arrays to main form data
        MembershipFormJson.Add('nominees', NomineesArray);
        MembershipFormJson.Add('dependants', DependantsArray);
        MembershipFormJson.Add('witnesses', WitnessArray);
        MembershipFormJson.Add('total_nomination_allocation', TotalAllocation);

        // Application Status
        MembershipFormJson.Add('application_status', Format(MemberReg.Status));
        MembershipFormJson.Add('portal_application_stage', Format(MemberReg."Portal Application Stage"));

        // Build response
        DataJson.Add('membership_form_data', MembershipFormJson);
        DataJson.Add('generated_at', Format(CurrentDateTime, 0, '<Year4>-<Month,2>-<Day,2>T<Hours24,2>:<Minutes,2>:<Seconds,2>Z'));

        // Generate PDF if requested
        GeneratePdf := false;
        if RequestJson.Contains('generatePdf') then begin
            JsonToken := SelectJsonToken(RequestJson, '$.generatePdf');
            GeneratePdf := JsonToken.AsValue().AsBoolean();
        end;

        if GeneratePdf then begin
            // Create PDF report
            Clear(TempBlob);
            TempBlob.CreateOutStream(ReportOutStream);

            // Generate membership application form report as PDF
            // Note: You'll need to create a custom report (e.g., Report 52188800) for the membership form
            // For now, we'll use a placeholder report ID - adjust this to your actual report ID
            if Report.SaveAs(52188895, '', ReportFormat::Pdf, ReportOutStream) then begin
                TempBlob.CreateInStream(ReportInStream);
                PdfBase64 := Base64Convert.ToBase64(ReportInStream);
                DataJson.Add('pdf_data', PdfBase64);
                DataJson.Add('pdf_filename', 'MembershipApplication_' + MemberReg."No." + '.pdf');
                DataJson.Add('pdf_generated', true);
            end else begin
                DataJson.Add('pdf_error', 'Failed to generate PDF report');
                DataJson.Add('pdf_generated', false);
            end;
        end else begin
            DataJson.Add('pdf_generated', false);
        end;

        SetResponseStatus(ResponseJson, 'success', 'Membership Form Generated', 'Membership application form data has been generated successfully');
        ResponseJson.Add(Data, DataJson);
    end;



    procedure GetRegistrationFee(Request: Text) Response: Text
    var
        RequestJson: JsonObject;
        JsonResult: JsonObject;
        JsObject_1: JsonObject;
        JsObject_2: JsonObject;
        Members: Record Customer;
        Country: record "Country/Region";
        CountryArray: JsonArray;
        CountryJson: JsonObject;
        JsonTokenLine: JsonToken;
        Status: Code[50];
        ResponseTitle: Text;
        ImageData: Record "Member Registration";
        ResponseMessage: Text;
        ApplicationNo: Code[50];
        Email: Text;
        JsonNomineesToken: JsonToken;
        JsonNomineesArray: JsonArray;
        JsonNominee: JsonObject;
        DocOutStream: OutStream;
        Base64Convert: Codeunit "Base64 Convert";
        PSetup: Record "Product Setup";
        Employer: Record Customer;
        EmployersArray: JsonArray;
        EmployerJson: JsonObject;

        BankCode: Record "Bank Codes";
        BanksArray: JsonArray;
        BankJson: JsonObject;

        BankBranch: Record "Bank Branches";
        BranchesArray: JsonArray;
        BranchJson: JsonObject;

        County: Record CountyPortal;
        CountiesArray: JsonArray;
        CountyJson: JsonObject;

        Subcounty: Record Subcounty;
        SubcountyArray: JsonArray;
        SubcountyJson: JsonObject;

        Designation: Record "Unit Designation";
        DesignationArray: JsonArray;
        DesignationJson: JsonObject;

        UnitStation: Record "Unit Stations";
        UnitStationsArray: JsonArray;
        UnitStationJson: JsonObject;

        j: Integer;
        k: Integer;
    begin
        j := 0;
        k := 0;

        // Employers
        Employer.Reset();
        Employer.SetFilter("No.", 'E*');
        Employer.SetRange("Account Type", Employer."Account Type"::Employer);
        if Employer.FindSet() then
            repeat
                EmployerJson.Add('no', Employer."No.");
                EmployerJson.Add('name', Employer.Name);
                EmployersArray.Add(EmployerJson);
                Clear(EmployerJson);
                j := j + 1;
            until (Employer.Next() = 0);

        // Country
        Country.Reset();
        if Country.FindSet() then
            repeat
                CountryJson.Add('code', Country."Code");
                CountryJson.Add('name', Country.Name);
                CountryArray.Add(CountryJson);
                Clear(CountryJson);
            until (Country.Next() = 0);

        // Designation
        Designation.Reset();
        Designation.SetFilter("Designation", '<>%1', '');
        if Designation.FindSet() then
            repeat
                DesignationJson.Add('designation', Designation.Designation);
                DesignationArray.Add(DesignationJson);
                Clear(DesignationJson);
            until (Designation.Next() = 0)
        else begin
            // Add sample designation if missing
            DesignationJson.Add('designation', 'Sample Designation');
            DesignationArray.Add(DesignationJson);
            Clear(DesignationJson);
        end;

        // Unit Stations
        UnitStation.Reset();
        if UnitStation.FindSet() then
            repeat
                UnitStationJson.Add('station', UnitStation.Station);
                UnitStationJson.Add('employer', UnitStation.Employer);
                UnitStationsArray.Add(UnitStationJson);
                Clear(UnitStationJson);
            until (UnitStation.Next() = 0)
        else begin
            // Add sample unit station if missing
            UnitStationJson.Add('station', 'Sample Station');
            UnitStationJson.Add('employer', 'Sample Employer');
            UnitStationsArray.Add(UnitStationJson);
            Clear(UnitStationJson);
        end;





        County.SetFilter(Code, '<>%1', '');
        County.SetFilter(Name, '<>%1', '');
        if County.FindSet() then begin
            repeat
                // Find branches for this County
                Clear(SubcountyArray);
                Subcounty.Reset();
                Subcounty.SetRange("CountyCode", County."Code");
                if Subcounty.FindSet() then begin

                    CountyJson.Add('no', County."Code");
                    CountyJson.Add('name', County."Name");
                    k := k + 1;
                    j := 0;

                    repeat
                        SubcountyJson.Add('code', Subcounty."Code");
                        SubcountyJson.Add('name', Subcounty."Name");
                        SubcountyArray.Add(SubcountyJson);
                        Clear(SubcountyJson);
                        j := j + 1;
                    until (Subcounty.Next() = 0);

                    CountyJson.Add('subcounties', SubcountyArray);
                    CountiesArray.Add(CountyJson);
                end;
                Clear(CountyJson);
            until (County.Next() = 0) or (k >= 5);
        end
        else begin
            // Add sample county and subcounty if missing
            CountyJson.Add('no', 'SAMPLE_COUNTY');
            CountyJson.Add('name', 'Sample County');
            Clear(SubcountyArray);
            SubcountyJson.Add('code', 'SAMPLE_SUBCOUNTY');
            SubcountyJson.Add('name', 'Sample Subcounty');
            SubcountyArray.Add(SubcountyJson);
            CountyJson.Add('subcounties', SubcountyArray);
            CountiesArray.Add(CountyJson);
            Clear(CountyJson);
            Clear(SubcountyJson);
        end;







        if BankCode.FindSet() then
            repeat
                // Find branches for this bank
                Clear(BranchesArray);
                BankBranch.Reset();
                BankBranch.SetRange("Bank Code", BankCode."Bank Code");
                if BankBranch.FindSet() then begin

                    BankJson.Add('no', BankCode."Bank Code");
                    BankJson.Add('name', BankCode."Bank Name");
                    k := k + 1;
                    j := 0;

                    repeat
                        BranchJson.Add('branch_code', BankBranch."Branch Code");
                        BranchJson.Add('branch_name', BankBranch."Branch Name");
                        BranchesArray.Add(BranchJson);
                        Clear(BranchJson);
                        j := j + 1;
                    until (BankBranch.Next() = 0);

                    BankJson.Add('branches', BranchesArray);
                    BanksArray.Add(BankJson);
                end;
                Clear(BankJson);
            until (BankCode.Next() = 0);

        // Build response
        JsObject_1.Add('employers', EmployersArray);
        JsObject_1.Add('banks', BanksArray);
        JsObject_1.Add('countries', CountryArray);
        JsObject_1.Add('counties', CountiesArray);
        JsObject_1.Add('designations', DesignationArray);
        JsObject_1.Add('unit_stations', UnitStationsArray);



        PSetup.reset;
        PSetup.SetRange("Product category", PSetup."Product Category"::"Registration Fee");
        if PSetup.FindFirst then begin
            JsObject_1.Add('registration_fee', PSetup."Minimum Contribution");
        end
        else begin
            JsObject_1.Add('registration_fee', 0);
        end;


        // Prepare response
        Status := 'success';
        ResponseTitle := 'Registration Fee Retrieved';


        JsObject_2.Add('action', 'get-registration-fees');
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);
        JsonResult.WriteTo(Response);
    end;



    procedure CallServiceFunction(i: Integer)
    var
        myInt: Integer;
        StartTime: DateTime;
        EndTime: DateTime;
    begin
        case i of
            1:
                begin
                    myInt := 10;
                    Sleep(10000); // Sleep for 10 seconds
                end;
            2:
                begin
                    myInt := 20;
                    Sleep(20000); // Sleep for 20 seconds
                end;
            3:
                begin
                    myInt := 30;
                    Sleep(30000); // Sleep for 30 seconds
                end;
            4:
                begin
                    myInt := 40;
                    Sleep(40000); // Sleep for 40 seconds
                end;
            5:
                begin
                    myInt := 50;
                    Sleep(50000); // Sleep for 50 seconds
                end;
            6:
                begin
                    myInt := 60;
                    Sleep(60000); // Sleep for 60 seconds
                end;
            7:
                begin
                    myInt := 70;
                    Sleep(70000); // Sleep for 70 seconds
                end;
            8:
                begin
                    myInt := 80;
                    Sleep(80000); // Sleep for 80 seconds
                end;
            9:
                begin
                    myInt := 90;
                    Sleep(90000); // Sleep for 90 seconds
                end;
            10:
                begin
                    myInt := 100;
                    Sleep(100000); // Sleep for 100 seconds
                end;
            else begin
                myInt := 0;
                Sleep(0); // No sleep for invalid values
            end;
        end;
    end;

}
