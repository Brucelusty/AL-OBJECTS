codeunit 50041 "Members Portal"
{
    trigger OnRun()
    begin


    end;

    var
        SMSDispatcher: Codeunit SMSDispatcher;
        PSetup: Record "Product Setup";
        Title: Label 'title';
        Message: Label 'message';
        Status: Label 'status';
        Data: Label 'data';
        Response: Text;
        ResponseStatus: Text;
        JsonHeader: JsonArray;
        ResponseTitle: Text;
        ResponseMessage: Text;
        GracePeriod: DateFormula;

    // ################################################################################################
    // MAIN FUNCTIONS
    // ################################################################################################



    procedure ProcessRequest(Request: Text) Response: Text;
    var
        RequestJson: JsonObject;
        OutputJson: JsonObject;
        RequestDataJson: JsonObject;
        RequestAction: Text;
        SessionId: Text;
        SessionValid: Boolean;
        Id: Text;
        RequestLogin: Boolean;
    begin
        if not RequestJson.ReadFrom(Request) then
            Error('Invalid Json Input');

        SessionId := SelectJsonToken(RequestJson, '$.request.session_id').AsValue.AsText;
        Id := SelectJsonToken(RequestJson, '$.request.session_id').AsValue.AsText;
        RequestAction := SelectJsonToken(RequestJson, '$.request.action').AsValue.AsText;
        RequestDataJson := SelectJsonToken(RequestJson, '$.request.payload.data').AsObject();
        ValidateRequestHash(RequestJson);
        SessionValid := true;
        RequestLogin := false;

        if not (RequestAction in ['member-login']) then begin
            if not (RequestAction in ['register']) then
                SessionValid := ValidateUserSession(RequestJson, RequestDataJson, RequestLogin);
        end;

        if SessionValid then begin
            case RequestAction of
                'member-login':
                    begin
                        OutputJson := MemberLogin(RequestDataJson);
                    end;
                'register':
                    begin
                        OutputJson := RegisterMember(RequestDataJson);
                    end;
                'member-profile':
                    begin
                        OutputJson := GetMemberProfile(RequestDataJson);
                    end;
                'member-chats':
                    begin
                        OutputJson := GetMemberChat(RequestDataJson);
                    end;
                'submit-chat':
                    begin
                        OutputJson := SubmitChat(RequestDataJson);
                    end;
                'dashboard':
                    begin
                        OutputJson := Dashboard(RequestDataJson);
                    end;
                'account-summary':
                    begin
                        OutputJson := AccountSummary(RequestDataJson);
                    end;
                'account-statement':
                    begin
                        OutputJson := AccountStatement(RequestDataJson);
                    end;
                'dividend-slip':
                    begin
                        OutputJson := DividendSlip(RequestDataJson);
                    end;
                'loan-summary':
                    begin
                        OutputJson := LoanSummary(RequestDataJson);
                    end;
                'loan-statement':
                    begin
                        OutputJson := LoanStatement(RequestDataJson);
                    end;
                'loans-guaranteed':
                    begin
                        OutputJson := LoansGuaranteed(RequestDataJson);
                    end;
                'loan-guarantors':
                    begin
                        OutputJson := LoanGuarantorsReport(RequestDataJson);
                    end;
                'loan-collateral':
                    begin
                        OutputJson := LoanCollateral(RequestDataJson);
                    end;
                'loan-product':
                    begin
                        OutputJson := LoanProducts(RequestDataJson);
                    end;
                'submit-loan-calculator':
                    begin
                        OutputJson := SubmitLoanCalculator(RequestDataJson);
                    end;
                'validate-guarantor':
                    begin
                        OutputJson := ValidateGuarantor(RequestDataJson);
                    end;
                'add-guarantor':
                    begin
                        OutputJson := AddGuarantor(RequestDataJson);
                    end;
                'remove-guarantor':
                    begin
                        OutputJson := RemoveGuarantor(RequestDataJson);
                    end;
                'loan-application':
                    begin
                        OutputJson := ApplyLoan(RequestDataJson);
                    end;
                'loans-in-application':
                    begin
                        OutputJson := LoansInApplication(RequestDataJson);
                    end;
                'loans-to-guarantee':
                    begin
                        OutputJson := LoansToGuarantee(RequestDataJson);
                    end;
                'guarantor-action':
                    begin
                        OutputJson := GuarantorAction(RequestDataJson);
                    end;

                'account-transfer':
                    begin
                        OutputJson := GetSavingsLoansRepaymentAccounts(RequestDataJson);
                    end;

                'submit-account-transfer':
                    begin
                        OutputJson := SubmitAccountTransfer(RequestDataJson);
                    end;

                'loans-to-approve':
                    begin
                        OutputJson := LoansToApprove(RequestDataJson);
                    end;

                'approver-action':
                    begin
                        OutputJson := ApproverAction(RequestDataJson);
                    end;
                'submit-change-request':
                    begin
                        OutputJson := SubmitChangeRequest(RequestDataJson);
                    end;
                'submit-file-upload':
                    begin
                        OutputJson := SubmitFileUpload(RequestDataJson);
                    end;
                'change-password':
                    begin
                        OutputJson := ChangePassword(RequestDataJson);
                    end;
                'pesa-out-request':
                    begin
                        OutputJson := PESAOUTRequest(RequestDataJson);
                    end;
                'pesa-out-confirmation':
                    begin
                        OutputJson := PESAOUTConfirmation(RequestDataJson);
                    end;
                'internal-funds-transfer':
                    begin
                        OutputJson := InternalFundsTransfer(RequestDataJson);
                    end;
                'pesa-in-confirmation':
                    begin
                        OutputJson := PESAINConfirmation(RequestDataJson);
                    end;
                'get-loan-types':
                    begin
                        OutputJson := GetLoanTypes(RequestDataJson);
                    end;
                'check-loan-limit':
                    begin
                        OutputJson := CheckLoanLimit(RequestDataJson);
                    end;
                'get-outstanding-loans':
                    begin
                        OutputJson := GetOutstandingLoans(RequestDataJson);
                    end;
                'get-transaction-charges':
                    begin
                        OutputJson := GetTransCharge(RequestDataJson);
                    end;
                'virtual-member-registration':
                    begin
                        OutputJson := VirtualMemberRegistration(RequestDataJson);
                    end;
            end;
        end
        else begin
            if RequestLogin then
                SetResponseStatus(OutputJson, 'login', 'Session Terminated', 'Session Terminated')
            else
                SetResponseStatus(OutputJson, 'error', '401 Unauthorized', 'Your request could not be processed');
        end;

        Response := WrapResponse(RequestJson, OutputJson);
    end;


    // ################################################################################################
    // REQUEST PROCESSING PROCEDURES 
    // ################################################################################################



    local procedure MemberLogin(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        //--//--LocalJsonTextWriter: dotnet JsonTextWriter;

        SAC: Codeunit "Sacco Activities";
        FiveMinutes: Integer;
        Subject: Label 'OTP';
        Salutation: Text;
        Body: Text;
        Msg: Text;
        Source: Enum "SMS Source Enum";

        LocalStringWriter: Text;
        SkyMbanking: Codeunit "Sky MBanking";
        Status: Code[50];
        Payload: Text;
        ResponseTitle: Text;
        ResponseMessage: Text;
        Indent: Boolean;
        PortalAuth: Record "Portal Auth";
        "Action": Code[50];
        JsObject_1: JsonObject;
        JsObject_2: JsonObject;
        Members: Record Members;
        UserName: Text;
        Password: Text;
        AccessKey: Text;
        DenyAccess: Boolean;
        DataJson: JsonObject;
        CommitteeMember: Record "Board Committee Members";
        Suspended: Boolean;
        Blocked: Boolean;
    begin
        Indent := true;

        UserName := SelectJsonToken(RequestJson, '$.username').AsValue.AsText;
        Password := SelectJsonToken(RequestJson, '$.password').AsValue.AsText;
        AccessKey := SelectJsonToken(RequestJson, '$.accesskey').AsValue.AsText;
        Suspended := false;
        Blocked := false;



        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Login Attempts Action", 'BLOCKED');
        if PortalAuth.FindFirst then begin
            Blocked := true;
        end;

        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Login Attempts Action", 'SUSPENDED');
        if PortalAuth.FindFirst then begin
            if PortalAuth."Login Attempts Action Expiry" < CurrentDateTime then begin
                PortalAuth."Login Attempts Count" := 0;
                PortalAuth."Login Attempts Action" := '';
                PortalAuth.Modify();
            end
            else
                Suspended := true;
        end;


        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        if PortalAuth.FindFirst then begin
            PortalAuth."Login Attempts Count" += 1;
            PortalAuth.Modify();
        end;


        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.Setfilter("Login Attempts Count", '>%1', 5);
        if PortalAuth.FindFirst then begin
            if PortalAuth."Login Attempts Action" = '' then begin
                PortalAuth."Login Attempts Action" := 'SUSPENDED';
                if PortalAuth."Suspended Before" then
                    PortalAuth."Login Attempts Action" := 'BLOCKED';
                PortalAuth."Suspended Before" := true;
                // Define a duration of 5 minutes
                FiveMinutes := 5 * 60000; // 5 minutes * 60000 milliseconds
                PortalAuth."Login Attempts Action Expiry" := CurrentDateTime + FiveMinutes;
                PortalAuth.Modify();
            end;
        end;


        DenyAccess := false;

        IF Suspended or Blocked then begin
            if Suspended then
                SetResponseStatus(ResponseJson, 'error', 'Error', 'Maximum Attempts Reached: Try Again after 5 minutes');
            if Blocked then
                SetResponseStatus(ResponseJson, 'error', 'Error', 'Your Account has been Blocked: Kindly Contact the Sacco');
        end
        else begin

            PortalAuth.Reset;
            PortalAuth.SetRange(UserName, UserName);
            PortalAuth.SetRange(Password, Sha256Hash(Password));
            if PortalAuth.FindFirst then begin

                PortalAuth."lOGIN Attempts Count" := 0;
                PortalAuth."Suspended Before" := false;
                PortalAuth."Login Attempts Action" := '';
                PortalAuth.Modify();

                if ((PortalAuth."Login Attempts Action" = 'SUSPEND') or (PortalAuth."OTP Attempts Action" = 'SUSPEND')) then begin
                    if ((PortalAuth."Login Attempts Action" = 'SUSPEND') and (PortalAuth."OTP Attempts Action" <> 'SUSPEND')) then begin
                        if (PortalAuth."Login Attempts Action Expiry" > CurrentDatetime) then begin
                            SetResponseStatus(ResponseJson, 'error', 'Error', 'Member is Suspended');
                            DenyAccess := true;
                        end;
                    end;


                    if ((PortalAuth."Login Attempts Action" <> 'SUSPEND') and (PortalAuth."OTP Attempts Action" = 'SUSPEND')) then begin
                        if (PortalAuth."OTP Attempts Action Expiry" > CurrentDatetime) then begin
                            SetResponseStatus(ResponseJson, 'error', 'Error', 'Member is Suspended');
                            DenyAccess := true;
                        end;
                    end;

                    if ((PortalAuth."Login Attempts Action" = 'SUSPEND') and (PortalAuth."OTP Attempts Action" = 'SUSPEND')) then begin
                        if (PortalAuth."Login Attempts Action Expiry" > PortalAuth."OTP Attempts Action Expiry") then begin
                            if (PortalAuth."Login Attempts Action Expiry" > CurrentDatetime) then begin
                                SetResponseStatus(ResponseJson, 'error', 'Error', 'Member is Suspended');
                                DenyAccess := true;
                            end;
                        end
                        else begin
                            if (PortalAuth."OTP Attempts Action Expiry" > CurrentDatetime) then begin
                                SetResponseStatus(ResponseJson, 'error', 'Error', 'Member is Suspended');
                                DenyAccess := true;
                            end;
                        end;
                    end;
                end;


                if (PortalAuth."User Status" = PortalAuth."user status"::Inactive) or (PortalAuth."User Status" = PortalAuth."user status"::" ") then begin
                    SetResponseStatus(ResponseJson, 'error', 'Error', 'Member is Blocked');
                    DenyAccess := true;
                end;


                if not DenyAccess then begin
                    SetResponseStatus(ResponseJson, 'success', 'Success', 'Login Success');
                    PortalAuth."Access Key" := AccessKey;
                    PortalAuth.OTP := SkyMbanking.RandomPIN;
                    PortalAuth.Modify;


                    Members.get(PortalAuth."Member No.");

                    if PortalAuth."Member Name" <> Members.Name then begin

                        PortalAuth."Member Name" := Members.Name;
                        PortalAuth.Modify();
                    end;
                    if Members."E-Mail" <> '' then begin
                        Salutation := 'Dear ' + ' ' + SkyMbanking.FirstName(Members.Name);
                        Body := 'Your ' + CompanyName + ' Portal Login OTP is ' + PortalAuth.OTP;
                        //if SAC.SendEmail(Members."E-Mail", '', '', Subject, Salutation, Body) then;
                    end;

                    //
                    Msg := 'Dear ' + SkyMbanking.FirstName(Members.Name) + ' your ' + CompanyName + ' Portal Login OTP is ' + PortalAuth.OTP;
                    //SkyMbanking.SendSms(Source::PIN, Members."Mobile Phone No.", Msg, Members."No.", '', FALSE, 205, FALSE);
                    SMSDispatcher.SendInstantSms(Source::PIN, Members."Mobile Phone No.", Msg, Members."No.", '', FALSE, 205, FALSE);



                    if (PortalAuth."Force PIN") then begin
                        SetResponseStatus(ResponseJson, 'force_pin', 'Force Pin', 'Change Password');
                    end;


                    DataJson.Add('member_no', PortalAuth."Member No.");
                    DataJson.Add('member_name', Members."Name");
                    DataJson.Add('username', PortalAuth.UserName);
                    DataJson.Add('otp', PortalAuth.OTP);

                    CommitteeMember.reset;
                    CommitteeMember.setrange("Member No.", Members."No.");
                    if CommitteeMember.findfirst then
                        DataJson.Add('committee_member', 'Yes')
                    else
                        DataJson.Add('committee_member', 'No');

                end;
            end
            else begin

                SetResponseStatus(ResponseJson, 'error', 'Error', 'Member Login Failed: Invalid credentials');
            end;

        end;


        ResponseJson.Add(Data, DataJson);

    end;


    local procedure RegisterMember(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        //--//--LocalJsonTextWriter: dotnet JsonTextWriter;

        SAC: Codeunit "Sacco Activities";
        Subject: Label 'SACCO PORTAL REGISTRATION';
        Salutation: Text;
        Body: Text;
        Msg: Text;
        Source: Enum "SMS Source Enum";

        LocalStringWriter: Text;
        SkyMbanking: Codeunit "Sky MBanking";
        Status: Code[50];
        Payload: Text;
        ResponseTitle: Text;
        ResponseMessage: Text;
        Indent: Boolean;
        PortalAuth: Record "Portal Auth";
        "Action": Code[50];
        JsObject_1: JsonObject;
        JsObject_2: JsonObject;
        Members: Record Members;
        mno: Text;
        idno: Text;
        email: Text;
        DenyAccess: Boolean;
        DataJson: JsonObject;
        CommitteeMember: Record "Board Committee Members";
    begin
        Indent := true;

        mno := SelectJsonToken(RequestJson, '$.mno').AsValue.AsText;
        idno := SelectJsonToken(RequestJson, '$.idno').AsValue.AsText;
        email := SelectJsonToken(RequestJson, '$.email').AsValue.AsText;




        DenyAccess := false;

        Members.Reset();
        Members.SetRange("No.", mno);
        Members.SetRange("ID No.", idno);
        //Members.SetRange("E-Mail", email);
        if Members.findfirst then begin

            SetResponseStatus(ResponseJson, 'success', 'Success', 'Member Found');
            PortalAuth.Reset;
            PortalAuth.SetRange(UserName, Members."No.");
            if PortalAuth.FindFirst then begin

                PortalAuth.UserName := Members."No.";
                PortalAuth."User Status" := PortalAuth."user status"::Active;
                PortalAuth."Member No." := Members."No.";
                PortalAuth."Member Name" := Members.Name;
                PortalAuth.Password := SkyMbanking.RandomPIN;
                PortalAuth."Mobile No." := Members."Mobile Phone No.";
                PortalAuth."Date Updated" := Today;
                PortalAuth."Created By" := UserId;
                PortalAuth."Force PIN" := true;
                PortalAuth."Reset PIN" := true;
                PortalAuth."PIN Encrypted" := false;
                PortalAuth.OTP := PortalAuth.Password;
                PortalAuth."Login Attempts Action" := '';
                PortalAuth."Login Attempts Count" := 0;
                PortalAuth."Suspended Before" := false;

                PortalAuth.Modify;

                //
                Msg := 'Dear ' + SkyMbanking.FirstName(Members.Name) + ' your Initial Sacco Portal Password is ' + PortalAuth.Password + '. Your Username is ' + PortalAuth.UserName;
                //SkyMbanking.SendSms(Source::PIN, Members."Mobile Phone No.", Msg, Members."No.", '', FALSE, 205, FALSE);
                SMSDispatcher.SendInstantSms(Source::PIN, Members."Mobile Phone No.", Msg, Members."No.", '', FALSE, 205, FALSE);



                if Members."E-Mail" <> '' then begin
                    Salutation := 'Dear ' + ' ' + SkyMbanking.FirstName(Members.Name);
                    Body := 'Your Initial Sacco Portal Password is ' + PortalAuth.Password + '. Your Username is ' + PortalAuth.UserName;
                    //if SAC.SendEmail(Members."E-Mail", '', '', Subject, Salutation, Body) then;
                end;

                PortalAuth.Password := Sha256Hash(PortalAuth.Password);

                PortalAuth.Modify;
                //send Email
                //SendEmailNotification(PortalAuth."Member No.", PortalAuth.password);
                DataJson.Add('member_no', PortalAuth."Member No.");
                DataJson.Add('member_name', Members."Name");
                DataJson.Add('username', PortalAuth.UserName);
                DataJson.Add('otp', PortalAuth.OTP);

                CommitteeMember.reset;
                CommitteeMember.setrange("Member No.", Members."No.");
                if CommitteeMember.findfirst then
                    DataJson.Add('committee_member', 'Yes')
                else
                    DataJson.Add('committee_member', 'No');

            end
            else begin

                PortalAuth.Init;
                PortalAuth.UserName := Members."No.";
                PortalAuth."User Status" := PortalAuth."user status"::Active;
                PortalAuth."Member No." := Members."No.";
                PortalAuth."Member Name" := Members.Name;
                PortalAuth.Password := SkyMbanking.RandomPIN;
                PortalAuth."Mobile No." := Members."Mobile Phone No.";
                PortalAuth."Date Created" := Today;
                PortalAuth."Force PIN" := true;
                PortalAuth."Reset PIN" := true;
                PortalAuth.OTP := PortalAuth.Password;
                PortalAuth."Login Attempts Action" := '';
                PortalAuth."Login Attempts Count" := 0;
                PortalAuth."Suspended Before" := false;
                PortalAuth.Insert;
                //
                Msg := 'Dear ' + Members.Name + ' your Sacco Portal Password is ' + PortalAuth.Password + '. Your Username is ' + PortalAuth.UserName;
                //SkyMbanking.SendSms(Source::PIN, Members."Mobile Phone No.", Msg, Members."No.", '', FALSE, 205, FALSE);

                SMSDispatcher.SendInstantSms(Source::PIN, Members."Mobile Phone No.", Msg, Members."No.", '', FALSE, 205, FALSE);

                if Members."E-Mail" <> '' then begin
                    Salutation := 'Dear ' + ' ' + Members.Name;
                    Body := 'Your Sacco Portal Password is ' + PortalAuth.Password + '. Your Username is ' + PortalAuth.UserName;
                    //if SAC.SendEmail(Members."E-Mail", '', '', Subject, Salutation, Body) then;
                end;
                //Send Email
                //SendEmailNotification(PortalAuth."Member No.", PortalAuth.password);


                PortalAuth.Password := Sha256Hash(PortalAuth.Password);
                PortalAuth.Modify();

                DataJson.Add('member_no', PortalAuth."Member No.");
                DataJson.Add('member_name', Members."Name");
                DataJson.Add('username', PortalAuth.UserName);
                DataJson.Add('otp', PortalAuth.OTP);

                CommitteeMember.reset;
                CommitteeMember.setrange("Member No.", Members."No.");
                if CommitteeMember.findfirst then
                    DataJson.Add('committee_member', 'Yes')
                else
                    DataJson.Add('committee_member', 'No');
            end;

        end
        else begin

            SetResponseStatus(ResponseJson, 'error', 'Error', 'Member Not Found');
            DenyAccess := true;
        end;


        ResponseJson.Add(Data, DataJson);

    end;


    local procedure GetMemberProfile(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        JsonProfile: JsonObject;
        IdentifierType: Text;
        Identifier: Text;
        Members: Record Members;
        Legacy: Codeunit Legacy;
        JsonMember: JsonObject;
        JsonMemberArray: JsonArray;
        PortalChangeRequest: Record "Portal Change Request";
        PortalUploads: Record "Portal Uploads";
        PortalChats: Record "Portal Chats";
        JsonFile: JsonObject;
        JsonFileArray: JsonArray;
        NextofKin: Record "Next of Kin.";
        JsonNOK: JsonObject;
        JsonNOKArray: JsonArray;
        Nominee: Record Nominee;
    begin
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        if Identifier <> '' then begin
            Members.Reset();
            Members.SetRange("No.", Identifier);
            if Members.FindFirst() then begin
                SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');

                JsonProfile.Add('member_no', Members."No.");
                JsonProfile.Add('member_name', Members.Name);
                JsonProfile.Add('first_name', Members."First Name");
                JsonProfile.Add('surname', Members.Surname);
                JsonProfile.Add('other_names', Members."Middle Name");
                JsonProfile.Add('employer', Members."Employer Name");
                JsonProfile.Add('mobile_no', Members."Mobile Phone No.");
                JsonProfile.Add('email', Members."E-Mail");
                JsonProfile.Add('address', Members.Address);
                JsonProfile.Add('marital_status', Format(Members."Marital Status"));
                JsonProfile.Add('gender', Format(Members.Gender));
                JsonProfile.Add('date_of_birth', Members."Date of Birth");
                JsonProfile.Add('status', UpperCase(format(Members.Status)));
                JsonProfile.Add('registration_date', Members."Registration Date");
                JsonProfile.Add('pin_number', Members."KRA PIN");
                JsonProfile.Add('branch', Members."Global Dimension 2 Code");

                DataJson.Add('profile', JsonProfile);


                //=================================================================


                Clear(JsonMember);
                JsonMember.Add('field_key', 'full_name');
                JsonMember.Add('field_label', 'Full Name');
                JsonMember.Add('value', Members."Name");
                JsonMember.Add('type', 'text');
                JsonMemberArray.Add(JsonMember);
                //=================================================================


                Clear(JsonMember);
                JsonMember.Add('field_key', 'first_name');
                JsonMember.Add('field_label', 'First Name');
                JsonMember.Add('value', Members."First Name");
                JsonMember.Add('type', 'text');
                JsonMemberArray.Add(JsonMember);

                //=================================================================

                Clear(JsonMember);
                JsonMember.Add('field_key', 'middle_name');
                JsonMember.Add('field_label', 'Middle Name');
                JsonMember.Add('value', Members."Middle Name");
                JsonMember.Add('type', 'text');
                JsonMemberArray.Add(JsonMember);
                //=================================================================                 
                Clear(JsonMember);
                JsonMember.Add('field_key', 'sur_name');
                JsonMember.Add('field_label', 'Sur Name');
                JsonMember.Add('value', Members."SurName");
                JsonMember.Add('type', 'text');
                JsonMemberArray.Add(JsonMember);

                //=================================================================

                Clear(JsonMember);
                JsonMember.Add('field_key', 'id_name');
                JsonMember.Add('field_label', 'National ID Number');
                JsonMember.Add('value', Members."ID No.");
                JsonMember.Add('type', 'text');
                JsonMemberArray.Add(JsonMember);


                //=================================================================


                Clear(JsonMember);
                JsonMember.Add('field_key', 'kra_pin');
                JsonMember.Add('field_label', 'KRA PIN No.');
                JsonMember.Add('value', Members."KRA PIN");
                JsonMember.Add('type', 'text');
                JsonMemberArray.Add(JsonMember);


                //=================================================================
                Clear(JsonMember);
                JsonMember.Add('field_key', 'employer');
                JsonMember.Add('field_label', 'Employer');
                JsonMember.Add('value', Members."Employer Name");
                JsonMember.Add('type', 'text');
                JsonMemberArray.Add(JsonMember);

                //=================================================================
                Clear(JsonMember);
                JsonMember.Add('field_key', 'payroll_no');
                JsonMember.Add('field_label', 'Payroll No.');
                JsonMember.Add('value', Members."Payroll/Staff No.");
                JsonMember.Add('type', 'text');
                JsonMemberArray.Add(JsonMember);

                //=================================================================
                Clear(JsonMember);
                JsonMember.Add('field_key', 'postal_address');
                JsonMember.Add('field_label', 'Postal Address');
                JsonMember.Add('value', Members.Address);
                JsonMember.Add('type', 'text');
                JsonMemberArray.Add(JsonMember);

                //=================================================================
                Clear(JsonMember);
                JsonMember.Add('field_key', 'physical_address');
                JsonMember.Add('field_label', 'Physical Address');
                JsonMember.Add('value', Members."Address 2");
                JsonMember.Add('type', 'text');
                JsonMemberArray.Add(JsonMember);

                //=================================================================
                Clear(JsonMember);
                JsonMember.Add('field_key', 'mobile_number');
                JsonMember.Add('field_label', 'Mobile No.');
                JsonMember.Add('value', Members."Mobile Phone No.");
                JsonMember.Add('type', 'text');
                JsonMemberArray.Add(JsonMember);

                //=================================================================
                Clear(JsonMember);
                JsonMember.Add('field_key', 'email');
                JsonMember.Add('field_label', 'E-mail');
                JsonMember.Add('value', Members."E-Mail");
                JsonMember.Add('type', 'text');
                JsonMemberArray.Add(JsonMember);

                //=================================================================
                DataJson.Add('change_request_model', JsonMemberArray);




                Clear(JsonMemberArray);
                PortalChangeRequest.Reset;
                PortalChangeRequest.SetRange("Member No.", Members."No.");
                if PortalChangeRequest.FindFirst then begin
                    repeat

                        Clear(JsonMember);
                        JsonMember.Add('id', PortalChangeRequest."CR ID");
                        JsonMember.Add('date', PortalChangeRequest.Date);
                        JsonMember.Add('field', PortalChangeRequest.Field);
                        JsonMember.Add('old_value', PortalChangeRequest."Current Value");
                        JsonMember.Add('new_value', PortalChangeRequest."New Value");
                        JsonMember.Add('description', PortalChangeRequest.Description);
                        JsonMember.Add('status', Format(PortalChangeRequest.Status));
                        JsonMemberArray.Add(JsonMember);
                    until PortalChangeRequest.Next = 0;

                end;
                DataJson.Add('previous_change_requests', JsonMemberArray);



                Clear(JsonFileArray);

                Clear(JsonFile);
                JsonFile.Add('name', 'national_id');
                JsonFile.Add('label', 'National ID');
                JsonFileArray.Add(JsonFile);

                //=================================================================

                Clear(JsonFile);
                JsonFile.Add('name', 'passport');
                JsonFile.Add('label', 'passport');
                JsonFileArray.Add(JsonFile);

                //=================================================================

                Clear(JsonFile);
                JsonFile.Add('name', 'payslip');
                JsonFile.Add('label', 'Payslip');
                JsonFileArray.Add(JsonFile);

                //=================================================================

                //=================================================================

                Clear(JsonFile);
                JsonFile.Add('name', 'krapin');
                JsonFile.Add('label', 'KRA PIN');
                JsonFileArray.Add(JsonFile);

                //=================================================================

                Clear(JsonFile);
                JsonFile.Add('name', 'mpesa_statement');
                JsonFile.Add('label', 'Mpesa Statement');
                JsonFileArray.Add(JsonFile);

                //=================================================================

                Clear(JsonFile);
                JsonFile.Add('name', 'bank_statement');
                JsonFile.Add('label', 'Bank Statement');
                JsonFileArray.Add(JsonFile);

                //=================================================================

                Clear(JsonFile);
                JsonFile.Add('name', 'national_id');
                JsonFile.Add('label', 'National ID');
                JsonFileArray.Add(JsonFile);

                //=================================================================

                Clear(JsonFile);
                JsonFile.Add('name', 'signature_photo');
                JsonFile.Add('label', 'Signature Photograph');
                JsonFileArray.Add(JsonFile);

                //=================================================================

                DataJson.Add('upload_model', JsonFileArray);


                Clear(JsonFileArray);
                Clear(JsonFile);

                PortalUploads.Reset;
                PortalUploads.SetRange("Member No.", Members."No.");
                if PortalUploads.FindFirst then begin
                    repeat

                        Clear(JsonFile);
                        JsonFile.Add('id', PortalUploads.ID);
                        JsonFile.Add('date', PortalUploads.Date);
                        JsonFile.Add('type', PortalUploads.Type);
                        JsonFile.Add('name', PortalUploads.Name);
                        JsonFile.Add('format', PortalUploads.Format);
                        JsonFile.Add('status', Format(PortalUploads.Status));
                        JsonFileArray.Add(JsonFile);
                    until PortalUploads.Next = 0;

                end;
                DataJson.Add('previous_uploads', JsonFileArray);



                Clear(JsonFileArray);
                Clear(JsonFile);

                PortalChats.Reset;
                PortalChats.SetCurrentKey("Entry No.");
                PortalChats.SetRange("Member No.", Members."No.");
                PortalChats.SetRange(Closed, false);
                if PortalChats.FindFirst then begin
                    repeat

                        Clear(JsonFile);
                        JsonFile.Add('entry_no', PortalChats."Entry No.");
                        JsonFile.Add('date_time', PortalChats.DateTime);
                        JsonFile.Add('member_no', PortalChats."Member No.");
                        JsonFile.Add('name', PortalChats."Member Name");
                        JsonFile.Add('message', PortalChats.ChatMessage);
                        JsonFile.Add('session_id', PortalChats."Session ID");
                        JsonFile.Add('agent', PortalChats.Agent);
                        JsonFile.Add('from', Format(PortalChats.From));
                        JsonFileArray.Add(JsonFile);
                    until PortalChats.Next = 0;

                end;
                DataJson.Add('chats', JsonFileArray);




                Clear(JsonHeader);
                JsonHeader.Add('Name');
                JsonHeader.Add('Mobile No.');
                JsonHeader.Add('ID No.');
                JsonHeader.Add('Relation');
                DataJson.Add('nok_header', JsonHeader);

                NextofKin.Reset;
                NextofKin.SetRange("No.", Members."No.");
                if NextofKin.FindFirst then begin
                    repeat
                        Clear(JsonNOK);
                        JsonNOK.Add('Name', NextofKin.Name);
                        JsonNOK.Add('MobileNo', NextofKin."Mobile Phone No.");
                        JsonNOK.Add('IDNo', NextofKin."ID No.");
                        JsonNOK.Add('Relation', NextofKin.Relationship);
                        JsonNOKArray.Add(JsonNOK);
                    until NextofKin.Next = 0;
                end;
                DataJson.Add('next_of_kin', JsonNOKArray);




                Clear(JsonHeader);
                Clear(JsonNOKArray);

                JsonHeader.Add('Name');
                JsonHeader.Add('Mobile No.');
                JsonHeader.Add('ID No.');
                JsonHeader.Add('Relation');
                JsonHeader.Add('Allocation');
                DataJson.Add('nom_header', JsonHeader);

                Nominee.Reset;
                Nominee.SetRange("No.", Members."No.");
                if Nominee.FindFirst then begin
                    repeat
                        Clear(JsonNOK);
                        JsonNOK.Add('Name', Nominee.Name);
                        JsonNOK.Add('MobileNo', Nominee."Mobile Phone No.");
                        JsonNOK.Add('IDNo', Nominee."ID No.");
                        JsonNOK.Add('Relation', Nominee.Relationship);
                        JsonNOK.Add('Allocation', Nominee."%Allocation");
                        JsonNOKArray.Add(JsonNOK);
                    until Nominee.Next = 0;
                end;
                DataJson.Add('nominee', JsonNOKArray);



            end
            else
                SetResponseStatus(ResponseJson, 'error', 'Error', 'Member does not exist');

            ResponseJson.Add(Data, DataJson);
        end else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Invalid Identifier');
    end;

    // ------------------------------------------------------------------------------------------------

    local procedure GetMemberChat(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        JsonProfile: JsonObject;
        IdentifierType: Text;
        Identifier: Text;
        Members: Record Members;
        Legacy: Codeunit Legacy;
        JsonMember: JsonObject;
        JsonMemberArray: JsonArray;
        PortalChangeRequest: Record "Portal Change Request";
        PortalUploads: Record "Portal Uploads";
        PortalChats: Record "Portal Chats";
        JsonFile: JsonObject;
        JsonFileArray: JsonArray;
        NextofKin: Record "Next of Kin.";
        JsonNOK: JsonObject;
        JsonNOKArray: JsonArray;
        Nominee: Record Nominee;
    begin
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        if Identifier <> '' then begin
            Members.Reset();
            Members.SetRange("No.", Identifier);
            if Members.FindFirst() then begin
                SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');


                Clear(JsonFileArray);
                Clear(JsonFile);

                PortalChats.Reset;
                PortalChats.SetCurrentKey("Entry No.");
                PortalChats.SetRange("Member No.", Members."No.");
                PortalChats.SetRange(Closed, false);
                if PortalChats.FindFirst then begin
                    repeat

                        Clear(JsonFile);
                        JsonFile.Add('entry_no', PortalChats."Entry No.");
                        JsonFile.Add('date_time', PortalChats.DateTime);
                        JsonFile.Add('member_no', PortalChats."Member No.");
                        JsonFile.Add('name', PortalChats."Member Name");
                        JsonFile.Add('message', PortalChats.ChatMessage);
                        JsonFile.Add('session_id', PortalChats."Session ID");
                        JsonFile.Add('agent', PortalChats.Agent);
                        JsonFile.Add('from', Format(PortalChats.From));
                        JsonFileArray.Add(JsonFile);
                    until PortalChats.Next = 0;

                end;
                DataJson.Add('chats', JsonFileArray);



            end
            else
                SetResponseStatus(ResponseJson, 'error', 'Error', 'Member does not exist');

            ResponseJson.Add(Data, DataJson);
        end else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Invalid Identifier');
    end;

    // ------------------------------------------------------------------------------------------------
    local procedure Dashboard(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        TransArray: JsonArray;
        j: integer;
        k: integer;
        AccountObject: JsonObject;
        Legacy: Codeunit Legacy;
        Sky: Codeunit "Sky MBanking";
        Iterator: Integer;
        SavAccount: Record "Savings Accounts";
        MemberAccounts: Record "Savings Accounts";
        SLedger: Record "Savings Ledger Entry";
        CanWithdraw: Text;
        RunBal: Decimal;
    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;



        //Get account details
        SavAccount.Reset();
        SavAccount.SetRange("Member No.", Identifier);
        SavAccount.SetFilter("Product Category", '<>%1&<>%2', SavAccount."Product Category"::"Registration Fee", SavAccount."Product Category"::"Fixed Deposit");
        if SavAccount.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
            Clear(JsonHeader);
            JsonHeader.Add('Account No.');
            JsonHeader.Add('Account Name');
            JsonHeader.Add('Account Type');
            JsonHeader.Add('Account Status');
            JsonHeader.Add('Book Balance');
            JsonHeader.Add('Available Balance');

            repeat

                SavAccount.CalcFields("Balance (LCY)");
                Clear(AccountObject);
                AccountObject.Add('AccountNo', SavAccount."No.");
                if SavAccount."Product Category" = SavAccount."Product Category"::"Junior Savings" then
                    AccountObject.Add('AccountName', SavAccount."Child Name")
                else
                    AccountObject.Add('AccountName', SavAccount."Name");
                AccountObject.Add('AccountType', SavAccount."Product Name");
                AccountObject.Add('AccountStatus', format(SavAccount.Status));
                AccountObject.Add('BookBalance', SavAccount."Balance (LCY)");
                AccountObject.Add('AvailableBalance', SavAccount.GetAvailableBalance());
                AccountsArray.Add(AccountObject);
            until SavAccount.Next() = 0;
        end
        else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Member Accounts not Found');



        DataJson.Add('header', JsonHeader);
        DataJson.Add('accounts', AccountsArray);




        MemberAccounts.RESET;
        MemberAccounts.SETRANGE("Member No.", Identifier);
        MemberAccounts.SETFILTER("Product Category", '%1', MemberAccounts."Product Category"::"Deposit Contribution");
        IF MemberAccounts.FINDFIRST THEN BEGIN
            SLedger.RESET;
            SLedger.SETCURRENTKEY("Posting Date");
            SLedger.SETASCENDING("Posting Date", false);
            SLedger.SETFILTER("Account No.", MemberAccounts."No.");
            SLedger.SETRANGE(Reversed, FALSE);
            IF SLedger.FINDFIRST THEN BEGIN
                j := SLedger.COUNT;
                IF j <= 10 THEN
                    j := 1
                ELSE BEGIN
                    j := SLedger.COUNT - 10;
                    j += 1;
                END;
                k := 0;
                RunBal := 0;

                REPEAT
                    k += 1;

                    IF k = j THEN BEGIN
                        //                                MemberAccounts.SETFILTER("Date Filter",'..%1',CALCDATE('-1D',SLedger."Posting Date"));
                        //                                MemberAccounts.CALCFIELDS("Balance (LCY)");
                        //                                RunBal := MemberAccounts."Balance (LCY)";
                    END;

                    IF k >= j THEN BEGIN
                        RunBal += SLedger."Amount (LCY)" * -1;


                        Clear(AccountObject);
                        AccountObject.Add('id', SLedger."Entry No.");
                        AccountObject.Add('account_no', SLedger."Account No.");
                        AccountObject.Add('account_type', MemberAccounts."Product Name");
                        AccountObject.Add('date', SLedger."Posting Date");
                        AccountObject.Add('description', SLedger.Description);
                        AccountObject.Add('debit', SLedger."Debit Amount (LCY)");
                        AccountObject.Add('credit', SLedger."Credit Amount (LCY)");
                        TransArray.Add(AccountObject);
                    END;
                UNTIL SLedger.NEXT = 0;
            END;

        END;

        DataJson.Add('transactions', TransArray);
        DataJson.Add('deposits', Sky.GetAccountBalance(Legacy.GetDepositAccount(Identifier)));
        DataJson.Add('share_capital', Sky.GetAccountBalance(Legacy.GetShareCapitalAccount(Identifier)));
        DataJson.Add('loans', Legacy.GetTotalLoanOutstandingBalance(Identifier));



        ResponseJson.Add(Data, DataJson);
    end;



    // ------------------------------------------------------------------------------------------------
    local procedure AccountSummary(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        Iterator: Integer;
        SavAccount: Record "Savings Accounts";
        CanWithdraw: Text;
    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;



        //Get account details
        SavAccount.Reset();
        SavAccount.SetRange("Member No.", Identifier);
        SavAccount.SetFilter("Product Category", '<>%1&<>%2', SavAccount."Product Category"::"Registration Fee", SavAccount."Product Category"::"Fixed Deposit");
        if SavAccount.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
            Clear(JsonHeader);
            JsonHeader.Add('Account No.');
            JsonHeader.Add('Account Name');
            JsonHeader.Add('Account Type');
            JsonHeader.Add('Account Status');
            JsonHeader.Add('Book Balance');
            JsonHeader.Add('Available Balance');

            repeat

                SavAccount.CalcFields("Balance (LCY)");
                Clear(AccountObject);
                AccountObject.Add('AccountNo', SavAccount."No.");
                if SavAccount."Product Category" = SavAccount."Product Category"::"Junior Savings" then
                    AccountObject.Add('AccountName', SavAccount."Child Name")
                else
                    AccountObject.Add('AccountName', SavAccount."Name");
                AccountObject.Add('AccountType', SavAccount."Product Name");
                AccountObject.Add('AccountStatus', format(SavAccount.Status));
                AccountObject.Add('BookBalance', SavAccount."Balance (LCY)");
                AccountObject.Add('AvailableBalance', SavAccount.GetAvailableBalance());
                AccountsArray.Add(AccountObject);
            until SavAccount.Next() = 0;
        end
        else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Member Accounts not Found');


        DataJson.Add('header', JsonHeader);
        DataJson.Add('accounts', AccountsArray);


        ResponseJson.Add(Data, DataJson);
    end;



    // ------------------------------------------------------------------------------------------------
    local procedure AccountStatement(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        IdentifierType: Text;
        Identifier: Text;
        StartDate: Date;
        EndDate: Date;
        SavAccount: Record "Savings Accounts";
        vConvertedContent: text;
        varTempBlob: CodeUnit "Temp Blob";
        varBase64Conversion: CodeUnit "Base64 Convert";
        OStream: OutStream;
        RecRef: RecordRef;
        IStream: InStream;

        DirectoryPath: Text;
        FileName: Text;
        SaccoSetup: Record "Sacco Setup";
        Found: Boolean;
        SavingsStatement: Report "Savings Statement";
        PortalSetup: Record "Portal Setup";
        TempBlob: Record CustomTempBlob;
        Base64: Codeunit "Base64 Convert";
        DetailedStatement: Report "Detailed Member Statement";
        Members: Record Members;
        Mno: Code[20];
    begin

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        Mno := SelectJsonToken(RequestJson, '$.member_no').AsValue.AsText;
        StartDate := SelectJsonToken(RequestJson, '$.start_date').AsValue.AsDate;
        EndDate := SelectJsonToken(RequestJson, '$.end_date').AsValue.AsDate;

        if Identifier = 'detailed' then begin

            Members.Reset();
            Members.SetRange("No.", Mno);
            Members.SetRange("Date Filter", StartDate, EndDate);
            if Members.FindFirst() then begin

                SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');


                DetailedStatement.SetTableview(Members);
                //DetailedStatement.SetDateFilter(StartDate, EndDate);
                //SavingsStatement.SaveAsPdf(FileName);



                varTempBlob.CreateOutStream(OStream, TextEncoding::UTF8);


                DetailedStatement.SaveAs('', REPORTFORMAT::Pdf, OStream);
                varTempBlob.CreateInStream(IStream, TextEncoding::UTF8);
                vConvertedContent := varBase64Conversion.ToBase64(IStream);

                DataJson.Add('start_date', StartDate);
                DataJson.Add('end_date', EndDate);
                DataJson.Add('account_no', Members."No.");
                DataJson.Add('base64', vConvertedContent);
            end
            else
                SetResponseStatus(ResponseJson, 'error', 'Error', 'Account does not exist');
        end
        else begin

            SavAccount.Reset();
            SavAccount.SetRange("No.", Identifier);
            SavAccount.SetFilter("Date Filter", '%1..%2', StartDate, EndDate);
            if SavAccount.FindFirst() then begin
                SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');


                SavingsStatement.SetTableview(SavAccount);
                SavingsStatement.SetDateFilter(StartDate, EndDate);
                //SavingsStatement.SaveAsPdf(FileName);



                varTempBlob.CreateOutStream(OStream, TextEncoding::UTF8);


                SavingsStatement.SaveAs('', REPORTFORMAT::Pdf, OStream);
                varTempBlob.CreateInStream(IStream, TextEncoding::UTF8);
                vConvertedContent := varBase64Conversion.ToBase64(IStream);

                DataJson.Add('start_date', StartDate);
                DataJson.Add('end_date', EndDate);
                DataJson.Add('account_no', SavAccount."No.");
                DataJson.Add('base64', vConvertedContent);
            end
            else
                SetResponseStatus(ResponseJson, 'error', 'Error', 'Account does not exist');


        end;
        ResponseJson.Add(Data, DataJson);

    end;


    // ------------------------------------------------------------------------------------------------
    local procedure DividendSlip(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        IdentifierType: Text;
        Identifier: Text;
        StartDate: Date;
        EndDate: Date;
        vConvertedContent: text;
        varTempBlob: CodeUnit "Temp Blob";
        varBase64Conversion: CodeUnit "Base64 Convert";
        OStream: OutStream;
        RecRef: RecordRef;
        IStream: InStream;

        DirectoryPath: Text;
        FileName: Text;
        SaccoSetup: Record "Sacco Setup";
        Found: Boolean;
        PortalSetup: Record "Portal Setup";
        TempBlob: Record CustomTempBlob;
        Base64: Codeunit "Base64 Convert";
        DividendStatement: Report "Dividend Slip";
        Members: Record Members;
        DivProg: Record "Dividends Progression";
        SDate: Date;
        EDate: Date;
        Year: Integer;
    begin

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        Year := SelectJsonToken(RequestJson, '$.year').AsValue.AsInteger();


        SDate := Dmy2date(1, 1, Year - 1);
        EDate := Dmy2date(31, 12, Year);
        DivProg.Reset;
        DivProg.SetRange("Member No", Identifier);
        DivProg.SetFilter("End Date", '%1..%2', SDate, EDate);
        if DivProg.FindFirst then begin
            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');


            DividendStatement.SetTableview(DivProg);

            varTempBlob.CreateOutStream(OStream, TextEncoding::UTF8);


            DividendStatement.SaveAs('', REPORTFORMAT::Pdf, OStream);
            varTempBlob.CreateInStream(IStream, TextEncoding::UTF8);
            vConvertedContent := varBase64Conversion.ToBase64(IStream);

            DataJson.Add('year', Year);
            DataJson.Add('member_no', DivProg."Member No");
            DataJson.Add('base64', vConvertedContent);
        end
        else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Dividend does not exist');

        ResponseJson.Add(Data, DataJson);

    end;

    // ------------------------------------------------------------------------------------------------
    local procedure LoanSummary(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        Iterator: Integer;
        Loans: Record Loans;
        CanWithdraw: Text;
        PSetup: Record "Product Setup";

        ExpectedAmt: Decimal;
        AmtPaid: Decimal;
        DefAmount: Decimal;
        DaysInArrear: Integer;
        ArrearsDate: Date;
        AsAt: Date;
        MDef: Integer;

        SaccoActivities: Codeunit "Sacco Activities";

    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;



        //Get account details
        Loans.Reset();
        Loans.SetRange("Member No.", Identifier);
        Loans.SetFilter("Total Outstanding Balance", '>0');
        if Loans.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
            Clear(JsonHeader);
            JsonHeader.Add('Loan No.');
            JsonHeader.Add('Loan Type');
            JsonHeader.Add('Loan Period');
            JsonHeader.Add('Disbursement Date');
            JsonHeader.Add('Approved Amount');
            JsonHeader.Add('Loan Arrears');
            JsonHeader.Add('Days In Arrears');
            JsonHeader.Add('Total Balance');
            JsonHeader.Add('Completion Date');
            repeat

                Loans.CalcFields("Outstanding Interest", "Outstanding Principal", "Total Outstanding Balance", "Total Arrears", "Loans Category-SACCO");

                if Loans."Loan Product Type Name" = '' then begin
                    if PSetup.Get(Loans."Loan Product Type") then
                        Loans."Loan Product Type Name" := PSetup.Description;
                end;

                ExpectedAmt := 0;
                AmtPaid := 0;
                DefAmount := 0;
                DaysInArrear := 0;
                ArrearsDate := 0D;

                SaccoActivities.GetDefaultedAmount(Loans."Loan No.", Today, ExpectedAmt, AmtPaid, DefAmount, DaysInArrear, ArrearsDate, true, GracePeriod);

                if DefAmount <= 0 then
                    DaysInArrear := 0;

                Clear(AccountObject);
                AccountObject.Add('LoanNo', Loans."Loan No.");
                AccountObject.Add('LoanType', Loans."Loan Product Type Name");
                AccountObject.Add('LoanPeriod', Loans.Installments);
                AccountObject.Add('DisbursementDate', Loans."Disbursement Date");
                AccountObject.Add('ApprovedAmount', Loans."Approved Amount");
                AccountObject.Add('LoanArrears', DefAmount);
                AccountObject.Add('DaysInArrears', DaysInArrear);
                AccountObject.Add('TotalBalance', Loans."Total Outstanding Balance");
                AccountObject.Add('CompletionDate', Loans."Completion Date");
                AccountsArray.Add(AccountObject);

            until Loans.Next() = 0;
        end
        else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Member Loans not Found');



        DataJson.Add('header', JsonHeader);
        DataJson.Add('loans', AccountsArray);


        ResponseJson.Add(Data, DataJson);
    end;

    // ------------------------------------------------------------------------------------------------
    local procedure LoanStatement(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        IdentifierType: Text;
        Identifier: Text;
        StartDate: Date;
        EndDate: Date;
        Loans: Record Loans;
        vConvertedContent: text;
        varTempBlob: CodeUnit "Temp Blob";
        varBase64Conversion: CodeUnit "Base64 Convert";
        OStream: OutStream;
        RecRef: RecordRef;
        IStream: InStream;

        LoanProduct: Record "Product Setup";
        DirectoryPath: Text;
        FileName: Text;
        SaccoSetup: Record "Sacco Setup";
        Found: Boolean;
        LoanStatementReport: Report "Portal Loan Statement";
        Members: Record Members;
        PortalSetup: Record "Portal Setup";
        TempBlob: Record CustomTempBlob;
    begin

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        StartDate := SelectJsonToken(RequestJson, '$.start_date').AsValue.AsDate;
        EndDate := SelectJsonToken(RequestJson, '$.end_date').AsValue.AsDate;


        Loans.Reset();
        Loans.SetRange("Loan No.", Identifier);
        Loans.SetFilter("Date Filter", '%1..%2', StartDate, EndDate);
        if Loans.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');

            LoanStatementReport.SetTableview(Loans);
            LoanStatementReport.SetDateFilter(StartDate, EndDate, Loans."Loan No.");
            //LoanStatementReport.SaveAsPdf(FileName);



            varTempBlob.CreateOutStream(OStream, TextEncoding::UTF8);


            LoanStatementReport.SaveAs('', REPORTFORMAT::Pdf, OStream);
            varTempBlob.CreateInStream(IStream, TextEncoding::UTF8);
            vConvertedContent := varBase64Conversion.ToBase64(IStream);


            DataJson.Add('start_date', StartDate);
            DataJson.Add('end_date', EndDate);
            DataJson.Add('loan_no', Loans."Loan No.");
            DataJson.Add('base64', vConvertedContent);
        end
        else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Loan does not exist');

        ResponseJson.Add(Data, DataJson);

    end;


    // ------------------------------------------------------------------------------------------------
    local procedure LoanGuarantorsReport(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        IdentifierType: Text;
        Identifier: Text;
        StartDate: Date;
        EndDate: Date;
        vConvertedContent: text;
        varTempBlob: CodeUnit "Temp Blob";
        varBase64Conversion: CodeUnit "Base64 Convert";
        OStream: OutStream;
        RecRef: RecordRef;
        IStream: InStream;
        LoanProduct: Record "Product Setup";
        DirectoryPath: Text;
        FileName: Text;
        SaccoSetup: Record "Sacco Setup";
        Found: Boolean;
        LoanStatementReport: Report "Loan Guarantors Reports";
        Members: Record Members;
        PortalSetup: Record "Portal Setup";
        TempBlob: Record CustomTempBlob;
    begin

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;


        Members.Reset();
        Members.SetRange("No.", Identifier);
        if Members.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');

            LoanStatementReport.SetTableview(Members);
            //LoanStatementReport.SaveAsPdf(FileName);



            varTempBlob.CreateOutStream(OStream, TextEncoding::UTF8);


            LoanStatementReport.SaveAs('', REPORTFORMAT::Pdf, OStream);
            varTempBlob.CreateInStream(IStream, TextEncoding::UTF8);
            vConvertedContent := varBase64Conversion.ToBase64(IStream);

            DataJson.Add('member_no', Members."No.");
            DataJson.Add('base64', vConvertedContent);
        end
        else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Guarantors do not exist');

        ResponseJson.Add(Data, DataJson);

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



    // ------------------------------------------------------------------------------------------------
    local procedure ValidateGuarantor(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        Iterator: Integer;
        Loans: Record Loans;
        CanWithdraw: Text;
        LoanSecurity: Record "Loan Security";
        Name: Text;
        MobileNo: Code[20];
        MemberNo: Code[20];
        MAcc: Record "Savings Accounts";
        DepAmt: Decimal;
        GuaranteedInApplication: Decimal;
        Committed: Decimal;
        FreeShares: Decimal;
        GAmt: Decimal;
        Members: Record Members;
        success: boolean;
        Remark: Text;
    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        GAmt := SelectJsonToken(RequestJson, '$.amuount_guaranteed').AsValue.AsDecimal();

        MobileNo := '';
        MemberNo := '';

        Name := SearchLoanGuarantor(Identifier, MobileNo, MemberNo);
        clear(AccountObject);
        success := true;
        if Name <> '' then begin

            FreeShares := 0;
            MAcc.Reset;
            MAcc.SetRange("Member No.", MemberNo);
            MAcc.SetRange("Product Category", MAcc."Product Category"::"Deposit Contribution");
            if MAcc.FindFirst then begin
                LoanSecurity.CalculateAvailableShares(MAcc, DepAmt, GuaranteedInApplication, Committed, FreeShares);

                Members.get(MemberNo);
                if Members."Member Status" <> Members."Member Status"::Active then begin
                    success := false;
                    SetResponseStatus(ResponseJson, 'error', 'Error', Members.name + ' is Not Qualified to Gurarantee this Loan');
                    Remark := 'Member Not Active';
                end;

                if GAmt > FreeShares then begin
                    success := false;
                    Remark := 'Member Does not have enough Free Shares';
                    SetResponseStatus(ResponseJson, 'error', 'Error', Members.name + ' is Not Qualified to Gurarantee this Loan');
                end;

                if Success then
                    SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
            end;

            AccountObject.Add('guarantor_mobile_no', MobileNo);
            AccountObject.Add('guarantor_name', Name);
            AccountObject.Add('remark', Remark);
        end
        else begin

            SetResponseStatus(ResponseJson, 'error', 'Error', 'Member Not Found');
        end;


        DataJson := AccountObject;

        ResponseJson.Add(Data, DataJson);
    end;



    // ------------------------------------------------------------------------------------------------
    local procedure GuarantorAction(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        GAccountsArray: JsonArray;
        GAccountObject: JsonObject;
        Iterator: Integer;
        Loans: Record Loans;
        CanWithdraw: Text;
        LoanSecurity: Record "Loan Security";
        Name: Text;
        MobileNo: Code[20];
        LoanID: COde[20];
        GuarantorAction: Text;
        PortalGuarantors: Record "Portal Guarantors";
        PortalLoan: Record "Portal Loans";
        Members: Record Members;
        MemberNo: Code[20];
        AmtGuaranteed: Decimal;
    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        LoanID := SelectJsonToken(RequestJson, '$.loan_id').AsValue.AsText;
        GuarantorAction := SelectJsonToken(RequestJson, '$.guarantor_action').AsValue.AsText();
        AmtGuaranteed := SelectJsonToken(RequestJson, '$.amount_to_guarantee').AsValue.AsDecimal();


        clear(AccountObject);
        if PortalLoan.get(LoanID) then begin


            MobileNo := '';

            clear(AccountObject);

            PortalGuarantors.Reset();
            PortalGuarantors.SetRange("Loan Entry No.", PortalLoan."Application No.");
            PortalGuarantors.SetRange("Guarantor Member No.", Identifier);
            if PortalGuarantors.FindFirst() then begin
                SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');

                if GuarantorAction = 'Yes' then
                    PortalGuarantors."Guarantor Accepted" := PortalGuarantors."Guarantor Accepted"::Yes;
                if GuarantorAction = 'No' then
                    PortalGuarantors."Guarantor Accepted" := PortalGuarantors."Guarantor Accepted"::No;

                PortalGuarantors."Amount Guaranteed" := AmtGuaranteed;
                PortalGuarantors.Modify();
            end;



            PortalGuarantors.Reset();
            PortalGuarantors.SetRange("Loan Entry No.", PortalLoan."Application No.");
            PortalGuarantors.SetRange(PortalGuarantors."Guarantor Accepted", PortalGuarantors."Guarantor Accepted"::Yes);
            if PortalGuarantors.FindFirst() then begin
                if PortalGuarantors.Count >= PortalLoan."Expected Guarantors" then begin
                    PortalGuarantors.CalcSums("Amount Guaranteed");
                    if PortalGuarantors."Amount Guaranteed" >= PortalLoan."Requested Amount" then begin
                        PortalLoan.Status := PortalLoan.status::Pending;
                        PortalLoan.Modify();
                    end;
                end;
            end;


            //Get account details
            PortalGuarantors.Reset();
            PortalGuarantors.SetRange("Loan Status", PortalGuarantors."Loan Status"::"Pending Guarantors");
            PortalGuarantors.SetRange("Guarantor Member No.", Identifier);
            PortalGuarantors.SetRange("Guarantor Accepted", PortalGuarantors."Guarantor Accepted"::Pending);
            if PortalGuarantors.FindFirst() then begin

                Clear(JsonHeader);
                JsonHeader.Add('Application No.');
                JsonHeader.Add('Loanee');
                JsonHeader.Add('Loan Type');
                JsonHeader.Add('Loan Amount');
                JsonHeader.Add('Amount To Guarantee');
                JsonHeader.Add('Application Date');
                JsonHeader.Add('Loan Period');

                repeat
                    PortalLoan.get(PortalGuarantors."Loan Entry No.");

                    Clear(AccountObject);
                    AccountObject.Add('ApplicationNo', PortalLoan."Application No.");
                    AccountObject.Add('Loanee', PortalLoan."Account Name");
                    AccountObject.Add('LoanType', PortalLoan."Loan Name");
                    AccountObject.Add('LoanAmount', PortalLoan."Amount");
                    AccountObject.Add('AmountToGuarantee', PortalGuarantors."Amount Guaranteed");
                    AccountObject.Add('ApplicationDate', PortalLoan."Date");
                    AccountObject.Add('LoanPeriod', PortalLoan."Loan Period");
                    AccountsArray.Add(AccountObject);
                until PortalGuarantors.Next() = 0;
            end;





        end
        else begin
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Loan Application Not Found');
        end;

        DataJson.Add('header', JsonHeader);
        DataJson.Add('loans', AccountsArray);
        ResponseJson.Add(Data, DataJson);
    end;




    // ------------------------------------------------------------------------------------------------
    local procedure ApproverAction(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        GAccountsArray: JsonArray;
        GAccountObject: JsonObject;
        Iterator: Integer;
        Loans: Record Loans;
        CanWithdraw: Text;
        LoanSecurity: Record "Loan Security";
        Name: Text;
        MobileNo: Code[20];
        LoanID: COde[20];
        ApproverAction: Text;
        ApprovalEntry: Record "Committee Approval Entry";
        Members: Record Members;
        MemberNo: Code[20];
        ApproverCode: Code[200];
        CommitteeMembers: Record "Board Committee Members";
        Comment: Text;
    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        LoanID := SelectJsonToken(RequestJson, '$.loan_id').AsValue.AsText;
        ApproverAction := SelectJsonToken(RequestJson, '$.approver_action').AsValue.AsText();
        Comment := SelectJsonToken(RequestJson, '$.comment').AsValue.AsText();


        ApproverCode := '';
        CommitteeMembers.reset;
        CommitteeMembers.setrange("Member No.", Identifier);
        if CommitteeMembers.findfirst then begin
            repeat
                ApproverCode += CommitteeMembers.Committee + '|';
            until CommitteeMembers.Next = 0;
            ApproverCode += 'D365BC';
        end;
        Members.get(Identifier);


        clear(AccountObject);
        if Loans.get(LoanID) then begin


            MobileNo := '';

            clear(AccountObject);


            if ApproverAction = 'Approve' then begin

                ApprovalEntry.Reset();
                ApprovalEntry.SetRange("Document No.", Loans."Loan No.");
                ApprovalEntry.Setfilter("Approver ID", ApproverCode);
                ApprovalEntry.SetRange(status, ApprovalEntry.status::Open);
                if ApprovalEntry.FindFirst() then begin
                    SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
                    ApprovalEntry.Status := ApprovalEntry.Status::Approved;
                    ApprovalEntry.Comment := Comment;
                    ApprovalEntry."Date Approved" := TOday;
                    ApprovalEntry."Approved By" := Members."No.";
                    ApprovalEntry."Approver Details" := Members."Name";
                    ApprovalEntry.Modify();

                    ApprovalEntry.Reset();
                    ApprovalEntry.SetCurrentKey("Approval Sequence");
                    ApprovalEntry.SetRange("Document No.", Loans."Loan No.");
                    ApprovalEntry.SetRange(status, ApprovalEntry.status::Created);
                    if ApprovalEntry.FindFirst() then begin
                        ApprovalEntry.Status := ApprovalEntry.Status::Open;
                        ApprovalEntry.Modify();
                    end
                    else begin
                        Loans.Status := Loans.Status::Approved;
                        Loans.Modify();
                    end;
                end;

            end;



            if ApproverAction = 'Reject' then begin

                ApprovalEntry.Reset();
                ApprovalEntry.SetRange("Document No.", Loans."Loan No.");
                ApprovalEntry.Setfilter("Approver ID", ApproverCode);
                ApprovalEntry.SetRange(status, ApprovalEntry.status::Open);
                if ApprovalEntry.FindFirst() then begin
                    SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');

                    ApprovalEntry.Status := ApprovalEntry.Status::Rejected;
                    ApprovalEntry.Comment := Comment;
                    ApprovalEntry.Modify();

                    ApprovalEntry.Reset();
                    ApprovalEntry.SetCurrentKey("Approval Sequence");
                    ApprovalEntry.SetRange("Document No.", Loans."Loan No.");
                    if ApprovalEntry.FindFirst() then begin
                        repeat
                            ApprovalEntry."Rejected By" := Members."No.";
                            ApprovalEntry.Status := ApprovalEntry.Status::Rejected;
                            ApprovalEntry."Date Rejected" := TOday;
                            ApprovalEntry."Reject Details" := Members."Name";
                            ApprovalEntry.Modify();

                        until ApprovalEntry.Next = 0;

                        Loans.Status := Loans.Status::Approved;
                        Loans.Modify();
                    end;
                end;

            end;




            ApprovalEntry.Reset();
            ApprovalEntry.SetRange("Status", ApprovalEntry."Status"::Open);
            ApprovalEntry.Setfilter("Approver ID", ApproverCode);
            if ApprovalEntry.FindFirst() then begin

                Clear(JsonHeader);
                JsonHeader.Add('Loan No.');
                JsonHeader.Add('Loanee');
                JsonHeader.Add('Loan Type');
                JsonHeader.Add('Loan Amount');
                JsonHeader.Add('Application Date');
                JsonHeader.Add('Loan Period');

                repeat
                    Loans.get(ApprovalEntry."Document No.");

                    if Loans."Loan Product Type Name" = '' then begin
                        if PSetup.Get(Loans."Loan Product Type") then
                            Loans."Loan Product Type Name" := PSetup.Description;
                    end;
                    Clear(AccountObject);
                    AccountObject.Add('ApplicationNo', Loans."LOan No.");
                    AccountObject.Add('Loanee', Loans."Member Name");
                    AccountObject.Add('LoanType', Loans."Loan Product Type Name");
                    AccountObject.Add('LoanAmount', Loans."Approved Amount");
                    AccountObject.Add('ApplicationDate', Loans."Application Date");
                    AccountObject.Add('LoanPeriod', Loans."Installments");
                    AccountsArray.Add(AccountObject);
                until ApprovalEntry.Next() = 0;
            end;







        end
        else begin
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Loan Application Not Found');
        end;

        DataJson.Add('header', JsonHeader);
        DataJson.Add('loans', AccountsArray);
        ResponseJson.Add(Data, DataJson);
    end;



    // ------------------------------------------------------------------------------------------------
    local procedure AddGuarantor(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        GAccountsArray: JsonArray;
        GAccountObject: JsonObject;
        Iterator: Integer;
        Loans: Record Loans;
        CanWithdraw: Text;
        LoanSecurity: Record "Loan Security";
        Name: Text;
        MobileNo: Code[20];
        LoanID: COde[20];
        AmtGuaranteed: Decimal;
        PortalGuarantors: Record "Portal Guarantors";
        PortalLoan: Record "Portal Loans";
        Members: Record Members;
        MemberNo: Code[20];
    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        LoanID := SelectJsonToken(RequestJson, '$.loan_id').AsValue.AsText;
        AmtGuaranteed := SelectJsonToken(RequestJson, '$.amount_guaranteed').AsValue.AsDecimal();


        clear(AccountObject);
        if PortalLoan.get(LoanID) then begin


            MobileNo := '';

            Name := SearchLoanGuarantor(Identifier, MobileNo, MemberNo);
            clear(AccountObject);

            if Name <> '' then begin
                PortalGuarantors.Reset();
                PortalGuarantors.SetRange("Loan Entry No.", PortalLoan."Application No.");
                PortalGuarantors.SetRange("Guarantor Mobile No.", MobileNo);
                if PortalGuarantors.FindFirst() then begin
                    PortalGuarantors."Amount Guaranteed" := AmtGuaranteed;
                    PortalGuarantors."Guarantor Accepted" := PortalGuarantors."Guarantor Accepted"::Pending;
                    PortalGuarantors.Modify();
                end
                else begin

                    MemberNo := SearchMemberByPhoneNo(MobileNo);

                    if Members.Get(MemberNo) then begin

                        PortalGuarantors.Init;
                        PortalGuarantors."Loan Entry No." := PortalLoan."Application No.";
                        PortalGuarantors."Guarantor Mobile No." := Members."Mobile Phone No.";
                        PortalGuarantors.Validate("Guarantor Member No.", Members."No.");
                        PortalGuarantors."Loan Product" := PortalLoan."Loan Product Type";
                        PortalGuarantors."Loan Product Name" := PortalLoan."Loan Name";
                        PortalGuarantors."Guarantor Name" := Members.Name;
                        PortalGuarantors."Amount Guaranteed" := AmtGuaranteed;
                        //PortalGuarantors."Date Created":=CURRENTDATETIME;
                        PortalGuarantors.Insert;
                    end;
                end;


                SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
                //AccountObject.Add('guarantor_mobile_no', MobileNo);
                //AccountObject.Add('guarantor_name', Name);


                MemberNo := PortalLoan."Member No.";

                //Get account details
                PortalLoan.Reset();
                PortalLoan.Setfilter("Status", '%1|%2', PortalLoan."Status"::Pending, PortalLoan."Status"::"Pending Guarantors");
                PortalLoan.SetRange("Member No.", MemberNo);
                if PortalLoan.FindFirst() then begin

                    SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
                    Clear(JsonHeader);
                    JsonHeader.Add('Application No.');
                    JsonHeader.Add('Loan Type');
                    JsonHeader.Add('Loan Amount');
                    JsonHeader.Add('Application Date');
                    JsonHeader.Add('Loan Period');
                    JsonHeader.Add('Status');

                    repeat

                        Clear(AccountObject);
                        Clear(GAccountsArray);
                        AccountObject.Add('ApplicationNo', PortalLoan."Application No.");
                        AccountObject.Add('LoanType', PortalLoan."Loan Name");
                        AccountObject.Add('LoanAmount', PortalLoan."Amount");
                        AccountObject.Add('ApplicationDate', PortalLoan."Date");
                        AccountObject.Add('LoanPeriod', PortalLoan."Loan Period");
                        AccountObject.Add('LoanStatus', format(PortalLoan.Status));

                        PortalGuarantors.Reset();
                        PortalGuarantors.SetRange("Loan Entry No.", PortalLoan."Application No.");
                        if PortalGuarantors.FindFirst() then begin
                            repeat

                                Clear(GAccountObject);
                                GAccountObject.Add('GuarantorMobile', PortalGuarantors."Guarantor Mobile No.");
                                GAccountObject.Add('GuarantorName', PortalGuarantors."Guarantor Name");
                                GAccountObject.Add('AmountGuaranteed', PortalGuarantors."Amount Guaranteed");
                                GAccountObject.Add('GuarantorResponse', Format(PortalGuarantors."Guarantor Accepted"));

                                GAccountsArray.Add(GAccountObject);

                            until PortalGuarantors.Next() = 0;
                        end;

                        AccountObject.Add('Guarantors', GAccountsArray);

                        AccountsArray.Add(AccountObject);
                    until PortalLoan.Next() = 0;
                end
                else
                    SetResponseStatus(ResponseJson, 'error', 'Error', 'Loans Pending not Found');



            end
            else begin

                SetResponseStatus(ResponseJson, 'error', 'Error', 'Member Not Found');
            end;

        end
        else begin
            SetResponseStatus(ResponseJson, 'error', 'Error', 'LOan Application Not Found');
        end;

        DataJson.Add('header', JsonHeader);
        DataJson.Add('loans', AccountsArray);
        ResponseJson.Add(Data, DataJson);
    end;



    // ------------------------------------------------------------------------------------------------
    local procedure RemoveGuarantor(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        GAccountsArray: JsonArray;
        GAccountObject: JsonObject;
        Iterator: Integer;
        Loans: Record Loans;
        CanWithdraw: Text;
        LoanSecurity: Record "Loan Security";
        Name: Text;
        MobileNo: Code[20];
        LoanID: COde[20];
        AmtGuaranteed: Decimal;
        PortalGuarantors: Record "Portal Guarantors";
        PortalLoan: Record "Portal Loans";
        Members: Record Members;
        MemberNo: Code[20];
    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        LoanID := SelectJsonToken(RequestJson, '$.loan_id').AsValue.AsText;
        AmtGuaranteed := SelectJsonToken(RequestJson, '$.amount_guaranteed').AsValue.AsDecimal();


        clear(AccountObject);
        if PortalLoan.get(LoanID) then begin


            MobileNo := '';

            Name := SearchLoanGuarantor(Identifier, MobileNo, MemberNo);
            clear(AccountObject);

            if Name <> '' then begin
                PortalGuarantors.Reset();
                PortalGuarantors.SetRange("Loan Entry No.", PortalLoan."Application No.");
                PortalGuarantors.SetRange("Guarantor Mobile No.", MobileNo);
                if PortalGuarantors.FindFirst() then begin
                    PortalGuarantors.Delete();
                end;


                SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
                //AccountObject.Add('guarantor_mobile_no', MobileNo);
                //AccountObject.Add('guarantor_name', Name);


                MemberNo := PortalLoan."Member No.";

                //Get account details
                PortalLoan.Reset();
                PortalLoan.Setfilter("Status", '%1|%2', PortalLoan."Status"::Pending, PortalLoan."Status"::"Pending Guarantors");
                PortalLoan.SetRange("Member No.", MemberNo);
                if PortalLoan.FindFirst() then begin

                    SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
                    Clear(JsonHeader);
                    JsonHeader.Add('Application No.');
                    JsonHeader.Add('Loan Type');
                    JsonHeader.Add('Loan Amount');
                    JsonHeader.Add('Application Date');
                    JsonHeader.Add('Loan Period');
                    JsonHeader.Add('Status');

                    repeat

                        Clear(AccountObject);
                        Clear(GAccountsArray);
                        AccountObject.Add('ApplicationNo', PortalLoan."Application No.");
                        AccountObject.Add('LoanType', PortalLoan."Loan Name");
                        AccountObject.Add('LoanAmount', PortalLoan."Amount");
                        AccountObject.Add('ApplicationDate', PortalLoan."Date");
                        AccountObject.Add('LoanPeriod', PortalLoan."Loan Period");
                        AccountObject.Add('LoanStatus', format(PortalLoan.Status));

                        PortalGuarantors.Reset();
                        PortalGuarantors.SetRange("Loan Entry No.", PortalLoan."Application No.");
                        if PortalGuarantors.FindFirst() then begin
                            repeat

                                Clear(GAccountObject);
                                GAccountObject.Add('GuarantorMobile', PortalGuarantors."Guarantor Mobile No.");
                                GAccountObject.Add('GuarantorName', PortalGuarantors."Guarantor Name");
                                GAccountObject.Add('AmountGuaranteed', PortalGuarantors."Amount Guaranteed");
                                GAccountObject.Add('GuarantorResponse', Format(PortalGuarantors."Guarantor Accepted"));

                                GAccountsArray.Add(GAccountObject);

                            until PortalGuarantors.Next() = 0;
                        end;

                        AccountObject.Add('Guarantors', GAccountsArray);

                        AccountsArray.Add(AccountObject);
                    until PortalLoan.Next() = 0;
                end
                else
                    SetResponseStatus(ResponseJson, 'error', 'Error', 'Loans Pending not Found');



            end
            else begin

                SetResponseStatus(ResponseJson, 'error', 'Error', 'Member Not Found');
            end;

        end
        else begin
            SetResponseStatus(ResponseJson, 'error', 'Error', 'LOan Application Not Found');
        end;

        DataJson.Add('header', JsonHeader);
        DataJson.Add('loans', AccountsArray);
        ResponseJson.Add(Data, DataJson);
    end;

    // ------------------------------------------------------------------------------------------------
    local procedure LoansGuaranteed(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        Iterator: Integer;
        Loans: Record Loans;
        CanWithdraw: Text;
        LoanSecurity: Record "Loan Security";
    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;



        //Get account details
        LoanSecurity.Reset();
        LoanSecurity.SetRange("Guarantor Type", LoanSecurity."Guarantor Type"::Guarantor);
        LoanSecurity.SetRange("Member No", Identifier);
        LoanSecurity.SetFilter("Outstanding Principal", '>0');
        LoanSecurity.SetRange(Substituted, false);
        if LoanSecurity.FindFirst() then begin

            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
            Clear(JsonHeader);
            JsonHeader.Add('Loan No.');
            JsonHeader.Add('Loanee');
            JsonHeader.Add('Loan Type');
            JsonHeader.Add('Approved Amount');
            JsonHeader.Add('Disbursement Date');
            JsonHeader.Add('Loan Period');
            JsonHeader.Add('Completion Date');
            JsonHeader.Add('Loan Status');
            JsonHeader.Add('Loan Arrears');
            JsonHeader.Add('Loan Balance');

            repeat

                Loans.Get(LoanSecurity."Loan No.");

                Loans.CalcFields("Outstanding Interest", "Outstanding Principal", "Total Outstanding Balance", "Total Arrears", "Loans Category-SACCO");

                if Loans."Loan Product Type Name" = '' then begin
                    if PSetup.Get(Loans."Loan Product Type") then
                        Loans."Loan Product Type Name" := PSetup.Description;
                end;

                Clear(AccountObject);
                AccountObject.Add('LoanNo', Loans."Loan No.");
                AccountObject.Add('Loanee', Loans."Member Name");
                AccountObject.Add('LoanType', Loans."Loan Product Type Name");
                AccountObject.Add('ApprovedAmount', Loans."Approved Amount");
                AccountObject.Add('DisbursementDate', Loans."Disbursement Date");
                AccountObject.Add('LoanPeriod', Loans.Installments);
                AccountObject.Add('CompletionDate', Loans."Completion Date");
                AccountObject.Add('AmountGuaranteed', LoanSecurity."Amount Guaranteed");
                AccountObject.Add('CurrentCommittment', LoanSecurity."Current Committed");
                AccountObject.Add('LoanStatus', format(Loans."Loans Category-SACCO"));
                AccountObject.Add('LoanArrears', Loans."Total Arrears");
                AccountObject.Add('LoanBalance', Loans."Outstanding Principal");
                AccountsArray.Add(AccountObject);
            until LoanSecurity.Next() = 0;
        end
        else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Loans Guaranteed not Found');



        DataJson.Add('header', JsonHeader);
        DataJson.Add('loans', AccountsArray);


        ResponseJson.Add(Data, DataJson);
    end;

    // ------------------------------------------------------------------------------------------------
    local procedure LoanGuarantors(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        Iterator: Integer;
        Loans: Record Loans;
        CanWithdraw: Text;
        LoanSecurity: Record "Loan Security";
        Members: Record Members;
    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;



        //Get account details
        LoanSecurity.Reset();
        LoanSecurity.SetRange("Loan No.", Identifier);
        LoanSecurity.SetRange("Guarantor Type", LoanSecurity."Guarantor Type"::Guarantor);
        LoanSecurity.SetFilter("Outstanding Principal", '>0');
        LoanSecurity.SetRange(Substituted, false);
        if LoanSecurity.FindFirst() then begin

            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
            Clear(JsonHeader);
            JsonHeader.Add('Guarantor No.');
            JsonHeader.Add('Guarantor Name');
            JsonHeader.Add('Amount Guaranteed');
            JsonHeader.Add('Current Committment');

            repeat



                Loans.CalcFields("Outstanding Interest", "Outstanding Principal", "Total Outstanding Balance", "Total Arrears", "Loans Category-SACCO");

                Clear(AccountObject);
                AccountObject.Add('GuarantorNo', LoanSecurity."Member No");
                AccountObject.Add('GuarantorName', LoanSecurity.Name);
                AccountObject.Add('AmountGuaranteed', LoanSecurity."Amount Guaranteed");
                AccountObject.Add('CurrentCommittment', LoanSecurity."Current Committed");
                AccountsArray.Add(AccountObject);
            until LoanSecurity.Next() = 0;
        end
        else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Loan Guarantors not Found');



        DataJson.Add('header', JsonHeader);
        DataJson.Add('loans', AccountsArray);


        ResponseJson.Add(Data, DataJson);
    end;

    // ------------------------------------------------------------------------------------------------
    local procedure LoanCollateral(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        Iterator: Integer;
        Loans: Record Loans;
        CanWithdraw: Text;
        LoanSecurity: Record "Loan Security";
    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;



        //Get account details
        LoanSecurity.Reset();
        LoanSecurity.SetRange("Guarantor Type", LoanSecurity."Guarantor Type"::Collateral);
        LoanSecurity.SetRange("Account No.", Identifier);
        LoanSecurity.SetFilter("Outstanding Principal", '>0');
        LoanSecurity.SetRange(Substituted, false);
        if LoanSecurity.FindFirst() then begin

            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
            Clear(JsonHeader);
            JsonHeader.Add('Collateral No.');
            JsonHeader.Add('Description');
            JsonHeader.Add('Loan No.');
            JsonHeader.Add('Loanee');
            JsonHeader.Add('Loan Type');
            JsonHeader.Add('Approved Amount');
            JsonHeader.Add('Disbursement Date');
            JsonHeader.Add('Loan Period');
            JsonHeader.Add('Completion Date');
            JsonHeader.Add('Loan Status');
            JsonHeader.Add('Loan Arrears');
            JsonHeader.Add('Loan Balance');
            JsonHeader.Add('Amount Guaranteed');
            JsonHeader.Add('Amount Committed');

            repeat

                Loans.Get(LoanSecurity."Loan No.");

                Loans.CalcFields("Outstanding Interest", "Outstanding Principal", "Total Outstanding Balance", "Total Arrears", "Loans Category-SACCO");

                if Loans."Loan Product Type Name" = '' then begin
                    if PSetup.Get(Loans."Loan Product Type") then
                        Loans."Loan Product Type Name" := PSetup.Description;
                end;
                Clear(AccountObject);
                AccountObject.Add('CollateralNo', Loans."Loan No.");
                AccountObject.Add('Description', Loans."Loan No.");
                AccountObject.Add('LoanNo', Loans."Loan No.");
                AccountObject.Add('Loanee', Loans."Member Name");
                AccountObject.Add('LoanType', Loans."Loan Product Type Name");
                AccountObject.Add('ApprovedAmount', Loans."Approved Amount");
                AccountObject.Add('DisbursementDate', Loans."Disbursement Date");
                AccountObject.Add('LoanPeriod', Loans.Installments);
                AccountObject.Add('CompletionDate', Loans."Completion Date");
                AccountObject.Add('LoanStatus', format(Loans."Loans Category-SACCO"));
                AccountObject.Add('LoanArrears', Loans."Total Arrears");
                AccountObject.Add('LoanBalance', Loans."Outstanding Principal");
                AccountObject.Add('AmountGuaranteed', LoanSecurity."Amount Guaranteed");
                AccountObject.Add('AmountCommitted', LoanSecurity."Current Committed");
                AccountsArray.Add(AccountObject);
            until LoanSecurity.Next() = 0;
        end
        else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Loans Collateral not Found');



        DataJson.Add('header', JsonHeader);
        DataJson.Add('loans', AccountsArray);


        ResponseJson.Add(Data, DataJson);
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
        LRec.SetFilter("Loan Product Type", '<>%1&<>%2&<>%3', 'MCASH', 'INST', 'INST4');
        if LRec.Find('-') then begin
            repeat

                LRec.CalcFields("Outstanding Principal");
                LProduct.Get(LRec."Loan Product Type");

                LSecurity.Reset();
                LSecurity.SetRange("Loan No.", LRec."Loan No.");
                LSecurity.SetFilter("Member No", LRec."Member No.");
                if LSecurity.FindFirst() then
                    CommittedDep += LRec."Outstanding Principal"
                else begin

                    if LProduct."Deposit Multiplier" > 0 then
                        CommittedDep += ROUND(LRec."Outstanding Principal" / LProduct."Deposit Multiplier", 0.01, '>')
                end;

            until LRec.Next = 0;
        end;

        MaxCredit := Bal - CommittedDep;


        if LoanProduct."Deposit Multiplier" > 0 then
            MaxCredit := MaxCredit * LoanProduct."Deposit Multiplier";




        if MaxCredit < 0 then
            MaxCredit := 0;
    end;

    // ------------------------------------------------------------------------------------------------
    local procedure LoanProducts(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        Iterator: Integer;
        PSetup: Record "Product Setup";
        MainSector: Record "Sasra Main Sector";
        SubOneSector: Record "Sasra Sectorial Level 1";
        SubTwoSector: Record "Sasra Sectorial Level 2";

        CollateralArray: JsonArray;
        CollateralObject: JsonObject;
        MainArray: JsonArray;
        MainObject: JsonObject;
        SubOneArray: JsonArray;
        SubOneObject: JsonObject;
        SubTwoArray: JsonArray;
        SubTwoObject: JsonObject;
        ProductDocuments: Record "Product Loan Documents";
        GeneralDocuments: Record "General Loan Documents";
        LoanDocumentArray: JsonArray;
        LoanDocumentObject: JsonObject;
        Collateral: Record "Loan Collateral Register";
        Loans: Record Loans;
        LoanSecurity: Record "Loan Security";
        AmtCommitted: Decimal;
        CollValue: Decimal;
    begin
        Iterator := 0;



        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        //Get account details
        PSetup.Reset();
        PSetup.SetRange("Available on Mobile", false);
        PSetup.SetRange("Available on Portal", true);
        PSetup.SetRange("Product Class", PSetup."Product Class"::Credit);
        if PSetup.FindFirst() then begin

            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');

            repeat


                Clear(AccountObject);
                AccountObject.Add('ProductID', PSetup."Product ID");
                AccountObject.Add('ProductName', PSetup.Description);
                AccountObject.Add('InterestRate', PSetup."Interest Rate (Max.)");
                AccountObject.Add('LoanPeriodMonths', PSetup."Default Installments");

                if PSetup."Minimum Guarantors" > 0 then
                    AccountObject.Add('RequiresGuarantors', true)
                else
                    AccountObject.Add('RequiresGuarantors', false);
                AccountObject.Add('MinimumGuarantors', PSetup."Minimum Guarantors");
                AccountObject.Add('MaximumGuarantors', PSetup."Maximum Guarantors");
                AccountObject.Add('MaximumCredit', GetMaximumCredit(PSetup, Identifier));

                Clear(LoanDocumentArray);
                if PSetup."Mandatory Documents" = PSetup."Mandatory Documents"::General then Begin
                    GeneralDocuments.Reset();
                    GeneralDocuments.SetFilter(Description, '<>%1', '');
                    if GeneralDocuments.FindFirst() then begin
                        repeat
                            Clear(LoanDocumentObject);
                            LoanDocumentObject.Add('code', GeneralDocuments.Code);
                            LoanDocumentObject.Add('description', GeneralDocuments.description);
                            LoanDocumentArray.Add(LoanDocumentObject);
                        until GeneralDocuments.Next() = 0;
                    end;
                End;
                if PSetup."Mandatory Documents" = PSetup."Mandatory Documents"::Specific then Begin

                    ProductDocuments.Reset();
                    ProductDocuments.SetRange(Product, PSetup."Product ID");
                    ProductDocuments.SetFilter(Description, '<>%1', '');
                    if ProductDocuments.FindFirst() then begin
                        repeat
                            Clear(LoanDocumentObject);
                            LoanDocumentObject.Add('code', ProductDocuments.Code);
                            LoanDocumentObject.Add('description', ProductDocuments.description);
                            LoanDocumentArray.Add(LoanDocumentObject);
                        until ProductDocuments.Next() = 0;
                    end;
                End;

                AccountObject.Add('LoanDocuments', LoanDocumentArray);



                AccountsArray.Add(AccountObject);
            until PSetup.Next() = 0;

            MainSector.Reset();
            if MainSector.FindFirst() then begin
                repeat
                    Clear(MainObject);
                    MainObject.Add('main_id', MainSector."Main Sector Code");
                    MainObject.Add('main_description', MainSector."Main Sector description");

                    Clear(SubOneArray);
                    SubOneSector.Reset();
                    SubOneSector.SetRange("Main Sector Code", MainSector."Main Sector Code");
                    if SubOneSector.FindFirst() then begin
                        repeat
                            Clear(SubOneObject);
                            SubOneObject.Add('sub_one_id', SubOneSector."Sub-Sector Level 1 Code");
                            SubOneObject.Add('sub_one_description', SubOneSector."Sub-Sector Level 1 Description");

                            Clear(SubTwoArray);
                            SubTwoSector.Reset();
                            SubTwoSector.SetRange("Main Sector", MainSector."Main Sector Code");
                            SubTwoSector.SetRange("Sub-Sector Level 1 Code", SubOneSector."Sub-Sector Level 1 Code");
                            if SubTwoSector.FindFirst() then begin
                                repeat
                                    Clear(SubTwoObject);
                                    SubTwoObject.Add('sub_two_id', SubTwoSector."Sub-Sector Level 2 Code");
                                    SubTwoObject.Add('sub_two_description', SubTwoSector."Sub-Sector Level 2 Description");
                                    SubTwoArray.Add(SubTwoObject);
                                until SubTwoSector.Next() = 0;
                            end;
                            SubOneObject.Add('SubTwoSector', SubTwoArray);
                            SubOneArray.Add(SubOneObject);
                        until SubOneSector.Next() = 0;
                    end;
                    MainObject.Add('SubOneSector', SubOneArray);
                    MainArray.Add(MainObject);

                until MainSector.Next() = 0;
            end;

            Collateral.Reset();
            Collateral.SetRange("Account No.", Identifier);
            Collateral.SetRange("Inward/Outward", Collateral."Inward/Outward"::"In-Store");
            Collateral.SetRange(Status, Collateral.Status::Approved);
            if Collateral.FindFirst() then begin
                repeat
                    AmtCommitted := 0;
                    LoanSecurity.Reset();
                    LoanSecurity.SetRange("Collateral Reg. No.", Collateral."No.");
                    if LoanSecurity.FindFirst() then begin
                        LoanSecurity.CalcSums("Current Committed");
                        AmtCommitted := LoanSecurity."Current Committed";
                    end;
                    CollValue := Collateral."Charged Value" - AmtCommitted;
                    clear(CollateralObject);
                    CollateralObject.Add('CollateralNo', Collateral."No.");
                    CollateralObject.Add('Description', Collateral."Collateral Description");
                    CollateralObject.Add('AmountAvailable', CollValue);
                    CollateralArray.Add(CollateralObject);
                until Collateral.Next() = 0;
            end;

        end
        else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Loans Products not Found');


        DataJson.Add('loan_products', AccountsArray);
        DataJson.Add('loan_sectorial', MainArray);
        DataJson.Add('available_collaterals', CollateralArray);



        ResponseJson.Add(Data, DataJson);
    end;

    // ------------------------------------------------------------------------------------------------
    local procedure SubmitLoanCalculator(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        Iterator: Integer;
        Loans: Record Loans;
        CanWithdraw: Text;
        LoanSecurity: Record "Loan Security";
        MemberNo: Code[20];
        LoanProduct: Code[20];
        LoanAmount: Decimal;
        LoanTerm: Integer;
        StartDate: Date;
        Members: REcord Members;
        SActivity: Codeunit "Sacco Activities";
        LSchedule: Report "Loan Repayment Schedule";


        vConvertedContent: text;
        varTempBlob: CodeUnit "Temp Blob";
        varBase64Conversion: CodeUnit "Base64 Convert";
        OStream: OutStream;
        RecRef: RecordRef;
        IStream: InStream;
    begin
        Iterator := 0;

        MemberNo := SelectJsonToken(RequestJson, '$.member_no').AsValue.AsText;
        LoanProduct := SelectJsonToken(RequestJson, '$.loan_product').AsValue.AsText;
        LoanTerm := SelectJsonToken(RequestJson, '$.loan_period').AsValue.AsInteger();
        LoanAmount := SelectJsonToken(RequestJson, '$.loan_amount').AsValue.AsDecimal();
        StartDate := SelectJsonToken(RequestJson, '$.start_date').AsValue.AsDate();


        SetResponseStatus(ResponseJson, 'error', 'Error', 'Loan Calculator Not Available');

        Members.Get(MemberNo);
        if Loans.get(MemberNo) then begin

            Loans."Loan Calculator" := true;
            Loans."Member No." := MemberNo;
            Loans."Member Name" := Members.name;
            Loans."Loan Product Type" := LoanProduct;
            Loans.validate("Loan Product Type");
            Loans.validate("Requested Amount", LoanAmount);
            Loans.validate("Disbursement Date", startDate);
            Loans.Modify();
        end
        else begin

            Loans.Init();
            Loans."Loan Calculator" := true;
            Loans."Loan No." := MemberNo;
            Loans."Member No." := MemberNo;
            Loans."Member Name" := Members.name;
            Loans."Loan Product Type" := LoanProduct;
            Loans.validate("Loan Product Type");
            Loans.validate("Requested Amount", LoanAmount);
            Loans.validate("Disbursement Date", startDate);
            Loans.Insert();
        end;

        Loans.reset;
        Loans.setrange("Loan No.", MemberNo);
        Loans.setrange("Loan Calculator", true);
        if Loans.findfirst then begin

            SActivity.GenerateRepaymentSchedule(Loans);


            LSchedule.SetTableview(Loans);

            varTempBlob.CreateOutStream(OStream, TextEncoding::UTF8);


            LSchedule.SaveAs('', REPORTFORMAT::Pdf, OStream);
            varTempBlob.CreateInStream(IStream, TextEncoding::UTF8);
            vConvertedContent := varBase64Conversion.ToBase64(IStream);


            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
        end;


        DataJson.Add('loan_product', LoanProduct);
        DataJson.Add('start_date', StartDate);
        DataJson.Add('loan_period', LoanTerm);
        DataJson.Add('loan_amount', LoanAmount);
        DataJson.Add('base64', vConvertedContent);



        ResponseJson.Add(Data, DataJson);
    end;


    // ------------------------------------------------------------------------------------------------
    local procedure SubmitChangeRequest(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        Iterator: Integer;
        Loans: Record Loans;
        CanWithdraw: Text;
        PortalChangeRequest: Record "Portal Change Request";
        MemberNo: Code[20];
        LoanProduct: Code[20];
        LoanAmount: Decimal;
        LoanTerm: Integer;
        StartDate: Date;
        Members: REcord Members;
        SActivity: Codeunit "Sacco Activities";
        LSchedule: Report "Loan Repayment Schedule";


        vConvertedContent: text;
        varTempBlob: CodeUnit "Temp Blob";
        varBase64Conversion: CodeUnit "Base64 Convert";
        OStream: OutStream;
        RecRef: RecordRef;
        IStream: InStream;
        member_no: text;
        field_to_update: text;
        new_value: text;
        current_value: text;
        Description: Text;
    begin
        Iterator := 0;


        member_no := SelectJsonToken(RequestJson, '$.member_no').AsValue.AsText;
        field_to_update := SelectJsonToken(RequestJson, '$.field_to_update').AsValue.AsText;
        new_value := SelectJsonToken(RequestJson, '$.new_value').AsValue.AsText();
        current_value := SelectJsonToken(RequestJson, '$.current_value').AsValue.AsText();
        Description := SelectJsonToken(RequestJson, '$.description').AsValue.AsText();


        SetResponseStatus(ResponseJson, 'error', 'Error', 'Change Request Failed');


        Members.Get(member_no);

        PortalChangeRequest.Init;
        PortalChangeRequest.Date := Today;
        PortalChangeRequest.Time := Time;
        PortalChangeRequest."Member No." := Members."No.";
        PortalChangeRequest.Name := Members.Name;
        PortalChangeRequest.Field := field_to_update;
        PortalChangeRequest."Current Value" := current_value;
        PortalChangeRequest."New Value" := new_value;
        PortalChangeRequest.Status := PortalChangeRequest.Status::Pending;
        PortalChangeRequest.Description := Description;
        PortalChangeRequest.Insert(true);


        SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');

        ResponseJson := GetMemberProfile(RequestJson);

    end;



    // ------------------------------------------------------------------------------------------------
    local procedure SubmitFileUpload(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        TempBlob: record CustomTempBlob;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        Iterator: Integer;
        Loans: Record Loans;
        CanWithdraw: Text;
        PortalUploads: Record "Portal Uploads";
        MemberNo: Code[20];
        LoanProduct: Code[20];
        LoanAmount: Decimal;
        LoanTerm: Integer;
        StartDate: Date;
        Members: REcord Members;
        SActivity: Codeunit "Sacco Activities";
        LSchedule: Report "Loan Repayment Schedule";


        vConvertedContent: text;
        varTempBlob: CodeUnit "Temp Blob";
        varBase64Conversion: CodeUnit "Base64 Convert";
        OStream: OutStream;
        RecRef: RecordRef;
        IStream: InStream;
        member_no: text;
        document_type: text;
        name: text;
        format: text;
        file_url: Text;
    begin
        Iterator := 0;


        member_no := SelectJsonToken(RequestJson, '$.member_no').AsValue.AsText;
        document_type := SelectJsonToken(RequestJson, '$.document_type').AsValue.AsText;
        name := SelectJsonToken(RequestJson, '$.name').AsValue.AsText();
        format := SelectJsonToken(RequestJson, '$.format').AsValue.AsText();
        file_url := SelectJsonToken(RequestJson, '$.file_b64').AsValue.AsText();


        SetResponseStatus(ResponseJson, 'error', 'Error', 'File Upload Failed');


        Members.Get(member_no);
        PortalUploads.Init;
        PortalUploads.GUID := CreateGuid();
        PortalUploads.Date := Today;
        PortalUploads.Time := Time;
        PortalUploads."Member No." := Members."No.";
        PortalUploads."Member Name" := Members.Name;
        PortalUploads.Type := document_type;
        PortalUploads.Name := name;
        PortalUploads.Path := file_url;
        PortalUploads.Format := format;
        PortalUploads.Status := PortalUploads.Status::Pending;
        PortalUploads.Insert(true);


        SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');

        ResponseJson := GetMemberProfile(RequestJson);
    end;



    // ------------------------------------------------------------------------------------------------
    local procedure SubmitChat(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        TempBlob: record CustomTempBlob;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        Iterator: Integer;
        Loans: Record Loans;
        CanWithdraw: Text;
        PortalChats: Record "Portal Chats";
        MemberNo: Code[20];
        LoanProduct: Code[20];
        LoanAmount: Decimal;
        LoanTerm: Integer;
        StartDate: Date;
        Members: REcord Members;
        SActivity: Codeunit "Sacco Activities";
        LSchedule: Report "Loan Repayment Schedule";


        vConvertedContent: text;
        varTempBlob: CodeUnit "Temp Blob";
        varBase64Conversion: CodeUnit "Base64 Convert";
        OStream: OutStream;
        RecRef: RecordRef;
        IStream: InStream;
        member_no: text;
        document_type: text;
        session_id: text;
        format: text;
        chat_message: Text;
    begin
        Iterator := 0;


        member_no := SelectJsonToken(RequestJson, '$.member_no').AsValue.AsText;
        chat_message := SelectJsonToken(RequestJson, '$.chat_message').AsValue.AsText;
        session_id := SelectJsonToken(RequestJson, '$.session_id').AsValue.AsText;


        SetResponseStatus(ResponseJson, 'error', 'Error', 'Message not Sent');


        Members.Get(member_no);
        PortalChats.Init;
        PortalChats.GUID := CreateGuid();
        PortalChats.DateTime := CurrentDateTime;
        PortalChats."Member No." := Members."No.";
        PortalChats."Member Name" := Members.Name;
        PortalChats.From := PortalChats.From::Member;
        PortalChats.ChatMessage := chat_message;
        PortalChats."Session ID" := session_id;
        PortalChats.Insert(true);

        SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');

        ResponseJson := GetMemberChat(RequestJson);
    end;


    // ------------------------------------------------------------------------------------------------
    local procedure ChangePassword(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        TempBlob: record CustomTempBlob;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        Iterator: Integer;
        Loans: Record Loans;
        CanWithdraw: Text;
        PortalUploads: Record "Portal Uploads";
        MemberNo: Code[20];
        LoanProduct: Code[20];
        LoanAmount: Decimal;
        LoanTerm: Integer;
        StartDate: Date;
        Members: REcord Members;
        SActivity: Codeunit "Sacco Activities";
        LSchedule: Report "Loan Repayment Schedule";


        vConvertedContent: text;
        varTempBlob: CodeUnit "Temp Blob";
        varBase64Conversion: CodeUnit "Base64 Convert";
        OStream: OutStream;
        RecRef: RecordRef;
        IStream: InStream;
        member_no: text;
        document_type: text;
        name: text;
        currPass: text;
        newPass: Text;
        PortalAuth: Record "Portal Auth";
    begin
        Iterator := 0;


        member_no := SelectJsonToken(RequestJson, '$.member_no').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText();
        newPass := SelectJsonToken(RequestJson, '$.new_password').AsValue.AsText();
        currPass := SelectJsonToken(RequestJson, '$.curr_password').AsValue.AsText();


        SetResponseStatus(ResponseJson, 'error', 'Error', 'Change Password Failed');


        Members.Get(member_no);
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, Identifier);
        PortalAuth.SetRange("Member No.", member_no);
        if PortalAuth.FindFirst() then begin
            if PortalAuth.Password = Sha256Hash(currPass) then begin
                PortalAuth."Force PIN" := false;
                PortalAuth.Password := Sha256Hash(newPass);
                PortalAuth.Modify();
                SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
            end
            else begin

                SetResponseStatus(ResponseJson, 'error', 'Error', 'Password Mismatch');
            end;
        end;


        Clear(DataJson);


        ResponseJson.Add(Data, DataJson);
    end;

    // ------------------------------------------------------------------------------------------------
    local procedure ApplyLoan(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        PortalGuarantors: Record "Portal Guarantors";
        DataJson: JsonObject;
        blobURL: Text;
        blobName: Text;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        Iterator: Integer;
        Loans: Record Loans;
        CanWithdraw: Text;
        LoanSecurity: Record "Loan Security";
        MemberNo: Code[20];
        LoanProduct: Code[20];
        LoanAmount: Decimal;
        LoanTerm: Integer;
        StartDate: Date;
        Members: REcord Members;
        SActivity: Codeunit "Sacco Activities";
        LSchedule: Report "Loan Repayment Schedule";


        vConvertedContent: text;
        varTempBlob: CodeUnit "Temp Blob";
        varBase64Conversion: CodeUnit "Base64 Convert";
        OStream: OutStream;
        RecRef: RecordRef;
        IStream: InStream;
        Purpose: Text;
        PortalLoans: Record "Portal Loans";
        SavAcc: Record "Savings Accounts";
        PSetup: Record "Product Setup";
        Legacy: Codeunit Legacy;
        JsonGuarantorsToken: JsonToken;
        JsonGuarantorArrays: JsonArray;
        JsonTokenLine: JsonToken;
        JsonGuarantor: JsonObject;
        MainSector: Text;
        SubSector1: Text;
        SubSector2: Text;
        JsonDocumentsToken: JsonToken;
        JsonDocumentArrays: JsonArray;
        JsonDocument: JsonObject;
        PortalDocs: Record "Portal Uploads";
        LoaneeNo: Code[20];
    begin
        Iterator := 0;

        MemberNo := SelectJsonToken(RequestJson, '$.member_no').AsValue.AsText;
        LoanProduct := SelectJsonToken(RequestJson, '$.loan_product').AsValue.AsText;
        LoanTerm := SelectJsonToken(RequestJson, '$.loan_period').AsValue.AsInteger();
        LoanAmount := SelectJsonToken(RequestJson, '$.loan_amount').AsValue.AsDecimal();
        StartDate := SelectJsonToken(RequestJson, '$.start_date').AsValue.AsDate();
        MainSector := SelectJsonToken(RequestJson, '$.main_sector').AsValue.AsText;
        SubSector1 := SelectJsonToken(RequestJson, '$.sub_sector_1').AsValue.AsText;
        SubSector2 := SelectJsonToken(RequestJson, '$.sub_sector_2').AsValue.AsText;

        LoaneeNo := MemberNo;

        SetResponseStatus(ResponseJson, 'error', 'Error', 'Loan Application Failed');




        PortalLoans.Reset;
        PortalLoans.SetRange("Member No.", MemberNo);
        PortalLoans.SetFilter(Status, '<>%1&<>%2', PortalLoans.Status::Failed, PortalLoans.Status::Successful);
        PortalLoans.SetRange("Loan Product Type", LoanProduct);
        if PortalLoans.FindFirst then begin
            SetResponseStatus(ResponseJson, 'error', 'Error', 'You have an existing loan application that is being processed');
        end
        else begin

            Loans.Reset;
            Loans.SetRange("Member No.", MemberNo);
            Loans.SetRange("Loan Product Type", LoanProduct);
            Loans.SetFilter("Total Outstanding Balance", '>0');
            if Loans.FindFirst then begin
                Loans.CalcFields("Total Outstanding Balance");
                SetResponseStatus(ResponseJson, 'error', 'Error', 'You have an active ' + Loans."Loan Product Type Name" + ' of KES ' + Format(Loans."Total Outstanding Balance"));
            end
            else begin



                PSetup.Get(LoanProduct);
                Members.get(MemberNo);
                //SavAcc.CalcFields("Mobile Phone No.");

                PortalLoans.Init;
                PortalLoans."Application No." := '';
                PortalLoans."Account No" := Legacy.GetOrdinaryAccount(MemberNo);
                PortalLoans."Account Name" := Members.Name;
                PortalLoans."Member No." := Members."No.";
                PortalLoans.Date := CurrentDatetime;
                PortalLoans."Requested Amount" := LoanAmount;
                PortalLoans.Status := PortalLoans.Status::Pending;
                PortalLoans."Loan Product Type" := PSetup."Product ID";
                PortalLoans."Loan Name" := PSetup."USSD Product Name";
                if PortalLoans."Loan Name" = '' then
                    PortalLoans."Loan Name" := PSetup."Description";
                PortalLoans.Amount := LoanAmount;
                if LoanTerm = 0 then
                    LoanTerm := PSetup."Default Installments";
                PortalLoans."Date Entered" := Today;
                PortalLoans."Time Entered" := Time;
                PortalLoans."Telephone No" := SavAcc."Mobile Phone No.";
                PortalLoans."Loan Period" := LoanTerm;
                PortalLoans."Loan Purpose" := Purpose;
                PortalLoans.Branch := Members."Global Dimension 2 Code";


                if PSetup."Minimum Guarantors" > 0 then
                    PortalLoans."Needs Guarantors" := true;
                if PortalLoans."Needs Guarantors" then begin
                    PortalLoans.Status := PortalLoans.Status::"Pending Guarantors";
                    PortalLoans."Expected Guarantors" := PSetup."Minimum Guarantors";
                end;

                PortalLoans.Insert(true);



                RequestJson.Get('guarantors', JsonGuarantorsToken);
                JsonGuarantorArrays := JsonGuarantorsToken.AsArray();

                foreach JsonTokenLine in JsonGuarantorArrays do begin
                    JsonGuarantor := JsonTokenLine.AsObject();

                    MemberNo := SearchMemberByPhoneNo(SelectJsonToken(JsonGuarantor, '$.Guarantor_Collateral_No').AsValue.AsText);

                    if (Members.Get(MemberNo)) and (MemberNo <> '') then begin
                        PortalGuarantors.Reset();
                        PortalGuarantors.SetRange("Loan Entry No.", PortalLoans."Application No.");
                        PortalGuarantors.SetRange("Guarantor Mobile No.", Members."Mobile Phone No.");
                        if not PortalGuarantors.FindFirst() then begin
                            PortalGuarantors.Init;
                            PortalGuarantors."Loan Entry No." := PortalLoans."Application No.";
                            PortalGuarantors."Guarantor Mobile No." := Members."Mobile Phone No.";
                            PortalGuarantors.Validate("Guarantor Member No.", Members."No.");
                            PortalGuarantors."Loan Product" := PortalLoans."Loan Product Type";
                            PortalGuarantors."Loan Product Name" := PortalLoans."Loan Name";
                            PortalGuarantors."Guarantor Name" := Members.Name;
                            PortalGuarantors."Amount Guaranteed" := SelectJsonToken(JsonGuarantor, '$.Amount_Secured').AsValue.AsDecimal();
                            //PortalGuarantors."Date Created":=CURRENTDATETIME;
                            PortalGuarantors.Insert;
                        end;
                    end
                    else begin


                        blobName := SelectJsonToken(JsonGuarantor, '$.BlobName').AsValue.AsTExt();
                        blobURL := SelectJsonToken(JsonGuarantor, '$.BlobUrl').AsValue.AsTExt();

                        if (blobName <> '') and (blobURL <> '') then begin

                            PortalGuarantors.Reset();
                            PortalGuarantors.SetRange("Loan Entry No.", PortalLoans."Application No.");
                            PortalGuarantors.SetRange("Guarantor Mobile No.", blobName);
                            if not PortalGuarantors.FindFirst() then begin
                                PortalGuarantors.Init;
                                PortalGuarantors."Loan Entry No." := PortalLoans."Application No.";
                                PortalGuarantors."Guarantor Mobile No." := blobName;
                                PortalGuarantors."Guarantor Member No." := blobName;
                                PortalGuarantors."Blob Name" := blobName;
                                PortalGuarantors."Blob Url" := blobUrl;
                                PortalGuarantors."Loan Product" := PortalLoans."Loan Product Type";
                                PortalGuarantors."Loan Product Name" := PortalLoans."Loan Name";
                                PortalGuarantors."Guarantor Name" := SelectJsonToken(JsonGuarantor, '$.Guarantor_Collateral_Name').AsValue.AsTExt();
                                PortalGuarantors."Amount Guaranteed" := SelectJsonToken(JsonGuarantor, '$.Amount_Secured').AsValue.AsDecimal();
                                PortalGuarantors.Collateral := true;
                                //PortalGuarantors."Date Created":=CURRENTDATETIME;
                                PortalGuarantors.Insert;
                            end;
                        end;
                    end;
                end;



                RequestJson.Get('documents', JsonDocumentsToken);
                JsonDocumentArrays := JsonDocumentsToken.AsArray();

                foreach JsonTokenLine in JsonDocumentArrays do begin
                    JsonDocument := JsonTokenLine.AsObject();

                    blobName := SelectJsonToken(JsonGuarantor, '$.BlobName').AsValue.AsTExt();
                    blobURL := SelectJsonToken(JsonGuarantor, '$.BlobUrl').AsValue.AsTExt();

                    Members.Get(LoaneeNo);
                    PortalDocs.Init;
                    PortalDocs.GUID := CreateGuid();
                    PortalDocs.Date := Today;
                    PortalDocs.Time := Time;
                    PortalDocs."Member No." := Members."No.";
                    PortalDocs."Member Name" := Members.Name;
                    PortalDocs.Type := SelectJsonToken(JsonDocument, '$.Type').AsValue.AsText;
                    PortalDocs.Name := SelectJsonToken(JsonDocument, '$.Name').AsValue.AsText;
                    PortalDocs.Path := blobURL;
                    PortalDocs.Status := PortalDocs.Status::Pending;
                    PortalDocs."Blob Name" := blobName;
                    PortalDocs."Blob Url" := blobUrl;
                    PortalDocs."Loan Application No." := PortalLoans."Application No.";
                    PortalDocs.Insert(true);

                end;












                SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');

                ResponseJson.Add(Data, RequestJson);
                exit;

            end;
        end;


        ResponseJson.Add(Data, RequestJson);
    end;

    // ------------------------------------------------------------------------------------------------
    local procedure LoansToGuarantee(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        Iterator: Integer;
        CanWithdraw: Text;
        PortalGuarantors: Record "Portal Guarantors";
        PortalLoan: Record "Portal Loans";
    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;


        //Get account details
        PortalGuarantors.Reset();
        PortalGuarantors.SetRange("Loan Status", PortalGuarantors."Loan Status"::"Pending Guarantors");
        PortalGuarantors.SetRange("Guarantor Member No.", Identifier);
        PortalGuarantors.SetRange("Guarantor Accepted", PortalGuarantors."Guarantor Accepted"::Pending);
        if PortalGuarantors.FindFirst() then begin

            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
            Clear(JsonHeader);
            JsonHeader.Add('Application No.');
            JsonHeader.Add('Loanee');
            JsonHeader.Add('Loan Type');
            JsonHeader.Add('Loan Amount');
            JsonHeader.Add('Amount To Guarantee');
            JsonHeader.Add('Application Date');
            JsonHeader.Add('Loan Period');

            repeat
                PortalLoan.get(PortalGuarantors."Loan Entry No.");

                Clear(AccountObject);
                AccountObject.Add('ApplicationNo', PortalLoan."Application No.");
                AccountObject.Add('Loanee', PortalLoan."Account Name");
                AccountObject.Add('LoanType', PortalLoan."Loan Name");
                AccountObject.Add('LoanAmount', PortalLoan."Amount");
                AccountObject.Add('AmountToGuarantee', PortalGuarantors."Amount Guaranteed");
                AccountObject.Add('ApplicationDate', PortalLoan."Date");
                AccountObject.Add('LoanPeriod', PortalLoan."Loan Period");
                AccountsArray.Add(AccountObject);
            until PortalGuarantors.Next() = 0;
        end
        else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Loans to Guarantee not Found');



        DataJson.Add('header', JsonHeader);
        DataJson.Add('loans', AccountsArray);


        ResponseJson.Add(Data, DataJson);
    end;



    // ------------------------------------------------------------------------------------------------
    local procedure LoansToApprove(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        Iterator: Integer;
        CanWithdraw: Text;
        ApprovalEntry: Record "Committee Approval Entry";
        Loans: Record "Loans";
        ApproverCode: Code[200];
        CommitteeMembers: Record "Board Committee Members";
    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        ApproverCode := '';
        CommitteeMembers.reset;
        CommitteeMembers.setrange("Member No.", Identifier);
        if CommitteeMembers.findfirst then begin
            repeat
                ApproverCode += CommitteeMembers.Committee + '|';
            until CommitteeMembers.Next = 0;
            ApproverCode += 'D365BC';
        end;

        //Error(ApproverCode);

        //Get account details
        if ApproverCode <> '' then begin

            ApprovalEntry.Reset();
            ApprovalEntry.SetRange("Status", ApprovalEntry."Status"::Open);
            ApprovalEntry.Setfilter("Approver ID", ApproverCode);
            if ApprovalEntry.FindFirst() then begin

                SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
                Clear(JsonHeader);
                JsonHeader.Add('Loan No.');
                JsonHeader.Add('Loanee');
                JsonHeader.Add('Loan Type');
                JsonHeader.Add('Loan Amount');
                JsonHeader.Add('Application Date');
                JsonHeader.Add('Loan Period');

                repeat
                    Loans.get(ApprovalEntry."Document No.");
                    if Loans.Status = Loans.Status::"Pending Committee" then begin

                        if Loans."Loan Product Type Name" = '' then begin
                            if PSetup.Get(Loans."Loan Product Type") then
                                Loans."Loan Product Type Name" := PSetup.Description;
                        end;
                        Clear(AccountObject);
                        AccountObject.Add('LoanNo', Loans."Loan No.");
                        AccountObject.Add('Loanee', Loans."Member Name");
                        AccountObject.Add('LoanType', Loans."Loan Product Type Name");
                        AccountObject.Add('LoanAmount', Loans."Approved Amount");
                        AccountObject.Add('ApplicationDate', Loans."Application Date");
                        AccountObject.Add('LoanPeriod', Loans."Installments");
                        AccountsArray.Add(AccountObject);
                    end;
                until ApprovalEntry.Next() = 0;
            end
            else
                SetResponseStatus(ResponseJson, 'error', 'Error', 'Loans to Approve not Found');


        end;

        DataJson.Add('header', JsonHeader);
        DataJson.Add('loans', AccountsArray);


        ResponseJson.Add(Data, DataJson);
    end;



    // ------------------------------------------------------------------------------------------------
    local procedure LoansInApplication(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        GAccountsArray: JsonArray;
        GAccountObject: JsonObject;
        Iterator: Integer;
        CanWithdraw: Text;
        PortalGuarantors: Record "Portal Guarantors";
        PortalLoan: Record "Portal Loans";
        Amt: Text;
    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;



        //Get account details
        PortalLoan.Reset();
        PortalLoan.Setfilter("Status", '%1|%2', PortalLoan."Status"::Pending, PortalLoan."Status"::"Pending Guarantors");
        PortalLoan.SetRange("Member No.", Identifier);
        if PortalLoan.FindFirst() then begin

            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
            Clear(JsonHeader);
            JsonHeader.Add('Application No.');
            JsonHeader.Add('Loan Type');
            JsonHeader.Add('Loan Amount');
            JsonHeader.Add('Application Date');
            JsonHeader.Add('Loan Period');
            JsonHeader.Add('Status');

            repeat

                Clear(AccountObject);
                Clear(GAccountsArray);
                AccountObject.Add('ApplicationNo', PortalLoan."Application No.");
                AccountObject.Add('LoanType', PortalLoan."Loan Name");
                AccountObject.Add('LoanAmount', PortalLoan."Amount");
                AccountObject.Add('ApplicationDate', PortalLoan."Date");
                AccountObject.Add('LoanPeriod', PortalLoan."Loan Period");
                AccountObject.Add('LoanStatus', format(PortalLoan.Status));

                PortalGuarantors.Reset();
                PortalGuarantors.SetRange("Loan Entry No.", PortalLoan."Application No.");
                if PortalGuarantors.FindFirst() then begin
                    repeat

                        Clear(GAccountObject);
                        GAccountObject.Add('GuarantorMobile', PortalGuarantors."Guarantor Mobile No.");
                        GAccountObject.Add('GuarantorName', PortalGuarantors."Guarantor Name");
                        GAccountObject.Add('AmountGuaranteed', PortalGuarantors."Amount Guaranteed");
                        GAccountObject.Add('GuarantorResponse', Format(PortalGuarantors."Guarantor Accepted"));

                        GAccountsArray.Add(GAccountObject);

                    until PortalGuarantors.Next() = 0;
                end;

                AccountObject.Add('Guarantors', GAccountsArray);

                AccountsArray.Add(AccountObject);
            until PortalLoan.Next() = 0;
        end
        else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Loans Pending not Found');



        DataJson.Add('header', JsonHeader);
        DataJson.Add('loans', AccountsArray);


        ResponseJson.Add(Data, DataJson);
    end;


    // ------------------------------------------------------------------------------------------------
    local procedure GetSavingsLoansRepaymentAccounts(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        Iterator: Integer;
        SavAccount: Record "Savings Accounts";
        CanWithdraw: Text;
        Legacy: Codeunit Legacy;
        PSetup: Record "Product Setup";
        Loans: Record Loans;
    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        SetResponseStatus(ResponseJson, 'error', 'Error', 'Member Accounts not Found');


        Clear(JsonHeader);
        JsonHeader.Add('Account No.');
        JsonHeader.Add('Account Name');
        JsonHeader.Add('Account Type');
        JsonHeader.Add('Account Status');
        JsonHeader.Add('Book Balance');
        JsonHeader.Add('Available Balance');


        //Get account details
        SavAccount.Reset();
        SavAccount.SetRange("Member No.", Identifier);
        SavAccount.SetFilter("Product Category", '%1', SavAccount."Product Category"::"Ordinary Savings");
        if SavAccount.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
            repeat

                SavAccount.CalcFields("Balance (LCY)");
                Clear(AccountObject);
                AccountObject.Add('AccountNo', SavAccount."No.");
                if SavAccount."Product Category" = SavAccount."Product Category"::"Junior Savings" then
                    AccountObject.Add('AccountName', SavAccount."Child Name")
                else
                    AccountObject.Add('AccountName', SavAccount."Name");
                AccountObject.Add('AccountType', SavAccount."Product Name");
                AccountObject.Add('AccountStatus', format(SavAccount.Status));
                AccountObject.Add('BookBalance', SavAccount."Balance (LCY)");
                AccountObject.Add('AvailableBalance', SavAccount.GetAvailableBalance());
                AccountsArray.Add(AccountObject);
            until SavAccount.Next() = 0;
        end;

        DataJson.Add('source_header', JsonHeader);
        DataJson.Add('source_accounts', AccountsArray);




        PSetup.Reset();
        PSetup.SetRange("Product Class", PSetup."Product Class"::Savings);
        PSetup.SetFilter("Savings Type", '<>%1', PSetup."Savings Type"::Term);
        if PSetup.FindFirst() then begin
            Clear(JsonHeader);
            Clear(AccountsArray);
            JsonHeader.Add('Account No.');
            JsonHeader.Add('Account Name');
            JsonHeader.Add('Account Class');
            JsonHeader.Add('Account Type');
            JsonHeader.Add('Account Status');
            JsonHeader.Add('Account Balance');
            repeat

                //Get account details
                SavAccount.Reset();
                SavAccount.SetRange("Member No.", Identifier);
                SavAccount.SetRange("Product Type", PSetup."Product ID");
                SavAccount.SetFilter("Product Category", '<>%1&<>%2&<>%3',
                SavAccount."Product Category"::"Registration Fee", SavAccount."Product Category"::"Fixed Deposit", SavAccount."Product Category"::"Dividend Account");
                if SavAccount.FindFirst() then begin
                    SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
                    repeat

                        SavAccount.CalcFields("Balance (LCY)");
                        Clear(AccountObject);
                        AccountObject.Add('AccountNo', SavAccount."No.");
                        if SavAccount."Product Category" = SavAccount."Product Category"::"Junior Savings" then
                            AccountObject.Add('AccountName', SavAccount."Child Name")
                        else
                            AccountObject.Add('AccountName', SavAccount."Name");
                        AccountObject.Add('AccountClass', Format(PSetup."Product Class"));
                        AccountObject.Add('AccountType', SavAccount."Product Name");
                        AccountObject.Add('AccountStatus', format(SavAccount.Status));
                        AccountObject.Add('AccountBalance', SavAccount."Balance (LCY)");
                        AccountsArray.Add(AccountObject);
                    until SavAccount.Next() = 0;
                end;

            until PSetup.Next() = 0;
            DataJson.Add('destination_header', JsonHeader);
        end;





        //Get account details
        Loans.Reset();
        Loans.SetRange("Member No.", Identifier);
        Loans.SetFilter("Total Outstanding Balance", '>0');
        if Loans.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
            Clear(JsonHeader);
            repeat

                Loans.CalcFields("Total Outstanding Balance", "Loans Category-SACCO");
                Clear(AccountObject);
                AccountObject.Add('AccountNo', Loans."Loan No.");
                AccountObject.Add('AccountName', Loans."Member Name");
                AccountObject.Add('AccountClass', 'Credit');
                AccountObject.Add('AccountType', Loans."Loan Product Type name");
                AccountObject.Add('AccountStatus', format(Loans."Loans Category-SACCO"));
                AccountObject.Add('AccountBalance', Loans."Total Outstanding Balance");
                AccountsArray.Add(AccountObject);

            until Loans.Next() = 0;
        end;

        DataJson.Add('destination_accounts', AccountsArray);





        ResponseJson.Add(Data, DataJson);
    end;


    // ------------------------------------------------------------------------------------------------
    local procedure SubmitAccountTransfer(RequestJson: JsonObject) ResponseJson: JsonObject
    var

        JsonTransactionsToken: JsonToken;
        JsonTransactionArrays: JsonArray;
        JsonTokenLine: JsonToken;
        JsonTransaction: JsonObject;

        DataJson: JsonObject;
        AccountType: Text;
        IdentifierType: Text;
        Identifier: Text;
        AccountsArray: JsonArray;
        AccountObject: JsonObject;
        Iterator: Integer;
        SavAccount: Record "Savings Accounts";
        CanWithdraw: Text;
        Legacy: Codeunit Legacy;
        PSetup: Record "Product Setup";
        Loans: Record Loans;
        AccountTransfer: Record "Account Transfers";
        SourceAccounts: Record "Source Account Transfer";
        DestinationAccounts: Record "Destination Account Transfers";


        HeaderNo: Code[20];
        source: Code[20];
        class: Text;
        amount: Decimal;
        destination: Code[20];
        Members: Record Members;
        j: Integer;


    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        SetResponseStatus(ResponseJson, 'error', 'Error', 'Member Accounts not Found');






        if Members.Get(Identifier) then begin

            RequestJson.Get('transactions', JsonTransactionsToken);
            JsonTransactionArrays := JsonTransactionsToken.AsArray();

            j := 0;
            HeaderNo := '';
            foreach JsonTokenLine in JsonTransactionArrays do begin
                JsonTransaction := JsonTokenLine.AsObject();

                source := SelectJsonToken(JsonTransaction, '$.source_account').AsValue.AsText;
                // class := SelectJsonToken(JsonTransaction, '$.class').AsValue.AsText;
                amount := SelectJsonToken(JsonTransaction, '$.amount').AsValue.AsDecimal();
                destination := SelectJsonToken(JsonTransaction, '$.destination_account').AsValue.AsText;

                if SavAccount.get(destination) then
                    class := 'Savings';


                if Loans.get(destination) then
                    class := 'Loan';


                if (source <> '') and (SavAccount.Get(source)) then
                    if class <> '' then
                        if amount > 0 then
                            if (destination <> '') and ((SavAccount.Get(destination) or Loans.Get(destination))) then
                                j += 1;


                if j = 1 then begin
                    AccountTransfer.Init();
                    AccountTransfer."Portal Transfer" := true;
                    AccountTransfer.No := '';
                    AccountTransfer.Status := AccountTransfer.Status::Approved;
                    AccountTransfer.Remarks := 'Portal Transfer';
                    AccountTransfer.Insert(true);
                    HeaderNo := AccountTransfer.No;
                    j += 1;
                end;

                SourceAccounts.Init();
                SourceAccounts."No." := HeaderNo;
                SourceAccounts."Member No." := Members."No.";
                SourceAccounts."Source Account Type" := SourceAccounts."Source Account Type"::Savings;
                SourceAccounts.Validate("Source Account No.", source);
                SourceAccounts.Validate("Source Amount", amount);
                SourceAccounts.Insert();


                DestinationAccounts.Init();
                DestinationAccounts."No." := HeaderNo;
                DestinationAccounts."Member No." := Members."No.";
                if class = 'Loan' then begin
                    DestinationAccounts."Destination Account Type" := DestinationAccounts."Destination Account Type"::Credit;
                    //DestinationAccounts.Validate("Destination Account No.", Members."No.");
                    DestinationAccounts.Validate("Destination Loan No.", destination);
                end
                else begin
                    DestinationAccounts."Destination Account Type" := DestinationAccounts."Destination Account Type"::Savings;
                    DestinationAccounts.Validate("Destination Account No.", destination);
                end;
                DestinationAccounts.Validate("Destination Amount", amount);
                DestinationAccounts.Insert();
            end;
        end;

        AccountTransfer.Reset();
        AccountTransfer.SetRange(No, HeaderNo);
        AccountTransfer.SetFilter("Total Credits", '>0');
        AccountTransfer.SetFilter("Total Debits", '>0');
        if AccountTransfer.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
            PostPortalTransfers(AccountTransfer);
        end
        else begin
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Transaction Not Completed');
        end;

        ResponseJson := GetSavingsLoansRepaymentAccounts(RequestJson);

        //ResponseJson.Add(Data, DataJson);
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
        Channel: Enum "Transaction Channel";
    begin

        if Transfers.Posted then
            Error(Text0004);

        //BankingUser.Get(UserId);

        SActivities.GetGeneralJournalTemplate(Jtemplate, JBatch);

        Transfers.CalcFields("Total Credits", "Total Debits");

        Transfers.TestField(Remarks);

        if Transfers."Total Debits" <> Transfers."Total Credits" then
            Error('Debits must be equal to credits, please cheque your schedule');

        if Transfers."Total Debits" > 0 then begin

            SActivities.JournalInit(Jtemplate, JBatch);


            Source.Reset;
            Source.SetRange(Source."No.", Transfers.No);
            if Source.Find('-') then begin
                repeat
                    SActivities.JournalInsert(
                        Jtemplate,
                        JBatch,
                        Transfers.No,
                        Transfers."Transaction Date",
                        Source."Source Account Type",
                        Source."Source Account No.",
                        CopyStr(Transfers.Remarks, 1, 50),
                        Balaccttype::"G/L Account",
                        '',
                        (Source."Source Amount"),
                        Source."External Document No.",
                        Source."Source Loan No.",
                        Source."Source Transaction Type",
                        Transfers."Global Dimension 1 Code",
                        Transfers."Global Dimension 2 Code",
                        true
                        );
                until Source.Next = 0;
            end;

            Destination.Reset;
            Destination.SetRange(Destination."No.", Transfers.No);
            if Destination.Find('-') then begin
                repeat

                    if Destination."Destination Account Type" = Destination."Destination Account Type"::Savings then begin

                        SActivities.JournalInsert(
                            Jtemplate,
                            JBatch,
                            Transfers.No,
                            Transfers."Transaction Date",
                            Destination."Destination Account Type",
                            Destination."Destination Account No.",
                            CopyStr(Transfers.Remarks, 1, 50),
                            Balaccttype::"G/L Account",
                            '',
                            -(Destination."Destination Amount"),
                            Destination."External Document No.",
                            Destination."Destination Loan No.",
                            Destination."Destination Transaction Type",
                            Transfers."Global Dimension 1 Code",
                            Transfers."Global Dimension 2 Code",
                            true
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

                            SActivities.JournalInsert(
                                Jtemplate,
                                JBatch,
                                Transfers.No,
                                Transfers."Transaction Date",
                                Destination."Destination Account Type",
                                Destination."Destination Account No.",
                                CopyStr(Transfers.Remarks, 1, 50),
                                Balaccttype::"G/L Account",
                                '',
                                -(PenAmt),
                                Destination."External Document No.",
                                Destination."Destination Loan No.",
                                Destination."Destination Transaction Type"::"Penalty Paid",
                                Transfers."Global Dimension 1 Code",
                                Transfers."Global Dimension 2 Code",
                                true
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

                                SActivities.JournalInsert(
                                    Jtemplate,
                                    JBatch,
                                    Transfers.No,
                                    Transfers."Transaction Date",
                                    Destination."Destination Account Type",
                                    Destination."Destination Account No.",
                                    CopyStr(Transfers.Remarks, 1, 50),
                                    Balaccttype::"G/L Account",
                                    '',
                                    -(IntAmt),
                                    Destination."External Document No.",
                                    Destination."Destination Loan No.",
                                    Destination."Destination Transaction Type"::"Interest Paid",
                                    Transfers."Global Dimension 1 Code",
                                    Transfers."Global Dimension 2 Code",
                                    true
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

                                    SActivities.JournalInsert(
                                        Jtemplate,
                                        JBatch,
                                        Transfers.No,
                                        Transfers."Transaction Date",
                                        Destination."Destination Account Type",
                                        Destination."Destination Account No.",
                                        CopyStr(Transfers.Remarks, 1, 50),
                                        Balaccttype::"G/L Account",
                                        '',
                                        -(PriAmt),
                                        Destination."External Document No.",
                                        Destination."Destination Loan No.",
                                        Destination."Destination Transaction Type"::"Principal Repayment",
                                        Transfers."Global Dimension 1 Code",
                                        Transfers."Global Dimension 2 Code",
                                        true
                                        );

                                    DedAmt -= PriAmt;

                                end;


                            end;



                            if DedAmt > 0 then begin


                                SActivities.JournalInsert(
                                    Jtemplate,
                                    JBatch,
                                    Transfers.No,
                                    Transfers."Transaction Date",
                                    Destination."Destination Account Type"::Savings,
                                    Legacy.GetDepositAccount(Destination."Member No."),
                                    CopyStr(Transfers.Remarks, 1, 50),
                                    Balaccttype::"G/L Account",
                                    '',
                                    -(DedAmt),
                                    Destination."External Document No.",
                                    Destination."Destination Loan No.",
                                    Destination."Destination Transaction Type",
                                    Transfers."Global Dimension 1 Code",
                                    Transfers."Global Dimension 2 Code",
                                    true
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



    procedure SearchMemberByPhoneNo(MobileNumber: Code[20]) Code: Text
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
        p1: Integer;

    begin

        MobileNumber := DelChr(MobileNumber, '=', ' |-');

        Len := StrLen(MobileNumber);
        p1 := Len - 9 + 1;

        if p1 > 0 then begin

            Criteria := CopyStr(MobileNumber, p1, 9);

            Members.Reset;
            Members.SetFilter("Mobile Phone No.", '*' + Criteria);
            if Members.FindFirst then begin
                Exit(Members."No.");
            end;
        end;
        exit('');
    end;


    // ------------------------------------------------------------------------------------------------
    local procedure PESAOUTRequest(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;

        OriginatorID: Text;
        ProductID: Text;
        PesaType: Text;
        TransactionAction: Text;
        Command: Text;
        TransactionInitiatorIdentifierType: Text;
        TransactionInitiatorIdentifier: Text;
        TransactionInitiatorAccount: Text;
        TransactionInitiatorName: Text;
        TransactionInitiatorReference: Text;
        TransactionSourceIdentifierType: Text;
        TransactionSourceIdentifier: Text;
        TransactionSourceAccount: Text;
        TransactionSourceName: Text;
        TransactionSenderIdentifierType: Text;
        TransactionSenderIdentifier: Text;
        TransactionSenderAccount: Text;
        TransactionSenderName: Text;
        TransactionReceiverIdentifierType: Text;
        TransactionReceiverIdentifier: Text;
        TransactionReceiverAccount: Text;
        TransactionReceiverName: Text;
        TransactionBeneficiaryIdentifierType: Text;
        TransactionBeneficiaryIdentifier: Text;
        TransactionBeneficiaryAccount: Text;
        TransactionBeneficiaryName: Text;
        Amount: Decimal;
        Category: Text;
        TransactionDescription: Text;
        SourceReference: Text;
        RequestApplication: Text;
        SourceApplication: Text;
        TransactionDateTime: Text;
        //AZIZMob: Codeunit MobileBanking_New;
        Response: Text;
    begin
        OriginatorID := SelectJsonToken(RequestJson, '$.originator_id').AsValue.AsText;
        ProductID := SelectJsonToken(RequestJson, '$.product_id').AsValue.AsText;
        PesaType := SelectJsonToken(RequestJson, '$.pesa_type').AsValue.AsText;
        TransactionAction := SelectJsonToken(RequestJson, '$.action').AsValue.AsText;
        Command := SelectJsonToken(RequestJson, '$.command').AsValue.AsText;

        TransactionInitiatorIdentifierType := SelectJsonToken(RequestJson, '$.transaction_initiator_details.identifier_type').AsValue.AsText;
        TransactionInitiatorIdentifier := SelectJsonToken(RequestJson, '$.transaction_initiator_details.identifier').AsValue.AsText;
        TransactionInitiatorAccount := SelectJsonToken(RequestJson, '$.transaction_initiator_details.account').AsValue.AsText;
        TransactionInitiatorName := SelectJsonToken(RequestJson, '$.transaction_initiator_details.name').AsValue.AsText;
        TransactionInitiatorReference := SelectJsonToken(RequestJson, '$.transaction_initiator_details.reference').AsValue.AsText;

        TransactionSourceIdentifierType := SelectJsonToken(RequestJson, '$.transaction_source_details.identifier_type').AsValue.AsText;
        TransactionSourceIdentifier := SelectJsonToken(RequestJson, '$.transaction_source_details.identifier').AsValue.AsText;
        TransactionSourceAccount := SelectJsonToken(RequestJson, '$.transaction_source_details.account').AsValue.AsText;
        TransactionSourceName := SelectJsonToken(RequestJson, '$.transaction_source_details.name').AsValue.AsText;

        TransactionSenderIdentifierType := SelectJsonToken(RequestJson, '$.transaction_sender_details.identifier_type').AsValue.AsText;
        TransactionSenderIdentifier := SelectJsonToken(RequestJson, '$.transaction_sender_details.identifier').AsValue.AsText;
        TransactionSenderAccount := SelectJsonToken(RequestJson, '$.transaction_sender_details.account').AsValue.AsText;
        TransactionSenderName := SelectJsonToken(RequestJson, '$.transaction_sender_details.name').AsValue.AsText;

        TransactionReceiverIdentifierType := SelectJsonToken(RequestJson, '$.transaction_receiver_details.identifier_type').AsValue.AsText;
        TransactionReceiverIdentifier := SelectJsonToken(RequestJson, '$.transaction_receiver_details.identifier').AsValue.AsText;
        TransactionReceiverAccount := SelectJsonToken(RequestJson, '$.transaction_receiver_details.account').AsValue.AsText;
        TransactionReceiverName := SelectJsonToken(RequestJson, '$.transaction_receiver_details.name').AsValue.AsText;

        TransactionBeneficiaryIdentifierType := SelectJsonToken(RequestJson, '$.transaction_beneficiary_details.identifier_type').AsValue.AsText;
        TransactionBeneficiaryIdentifier := SelectJsonToken(RequestJson, '$.transaction_beneficiary_details.identifier').AsValue.AsText;
        TransactionBeneficiaryAccount := SelectJsonToken(RequestJson, '$.transaction_beneficiary_details.account').AsValue.AsText;
        TransactionBeneficiaryName := SelectJsonToken(RequestJson, '$.transaction_beneficiary_details.name').AsValue.AsText;

        Amount := SelectJsonToken(RequestJson, '$.amount').AsValue.AsDecimal;
        Category := SelectJsonToken(RequestJson, '$.category').AsValue.AsText;
        TransactionDescription := SelectJsonToken(RequestJson, '$.transaction_description').AsValue.AsText;
        SourceReference := SelectJsonToken(RequestJson, '$.source_reference').AsValue.AsText;
        RequestApplication := SelectJsonToken(RequestJson, '$.request_application').AsValue.AsText;
        SourceApplication := SelectJsonToken(RequestJson, '$.source_application').AsValue.AsText;
        TransactionDateTime := SelectJsonToken(RequestJson, '$.transaction_date_time').AsValue.AsText;


        //AZIZResponse := Mob.MsaccoWithdrawalRequest(OriginatorID, TransactionSourceAccount, OriginatorID, Amount, Category);
        if Response <> 'Success' then
            SetResponseStatus(ResponseJson, 'FAIL', 'Fail', Response) else
            if Response = 'Success' then
                SetResponseStatus(ResponseJson, 'success', 'SUCCESS', 'Request processed successfully');

        DataJson.Add('transaction_reference', OriginatorID);
        DataJson.Add('transaction_status_description', Response);
        DataJson.Add('transaction_date_time', CurrentDateTime);

        ResponseJson.Add(Data, DataJson);
    end;

    // ------------------------------------------------------------------------------------------------
    local procedure PESAOUTConfirmation(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        OriginatorID: Text;
        TransactionStatus: Text;
        TransactionStatusDescription: Text;
        BeneficiaryIdentifierType: Text;
        BeneficiaryIdentifier: Text;
        BeneficiaryName: Text;
        BeneficiaryReference: Text;
        TransactionDateTime: Text;
        MPESATRANS: Record "Sky Transactions.";
        BufferTable: Record "ATM Transactions";
    //AZIZMob: Codeunit MobileBanking_New;
    begin
        OriginatorID := SelectJsonToken(RequestJson, '$.originator_id').AsValue.AsText;
        TransactionStatus := SelectJsonToken(RequestJson, '$.transaction_status').AsValue.AsText;
        TransactionStatusDescription := SelectJsonToken(RequestJson, '$.transaction_status_description').AsValue.AsText;

        BeneficiaryIdentifierType := SelectJsonToken(RequestJson, '$.transaction_beneficiary_details.identifier_type').AsValue.AsText;
        BeneficiaryIdentifier := SelectJsonToken(RequestJson, '$.transaction_beneficiary_details.identifier').AsValue.AsText;
        BeneficiaryName := SelectJsonToken(RequestJson, '$.transaction_beneficiary_details.name').AsValue.AsText;

        BeneficiaryReference := SelectJsonToken(RequestJson, '$.beneficiary_reference').AsValue.AsText;
        TransactionDateTime := SelectJsonToken(RequestJson, '$.transaction_date_time').AsValue.AsText;

        if TransactionStatus = 'CONFIRMED' then begin

            BufferTable.Reset();
            BufferTable.SetRange("Reference No", OriginatorID);
            BufferTable.SetRange(Posted, false);
            if BufferTable.FindFirst() then begin

                /*
                MPESATRANS.Init;
                MPESATRANS."Document No." := OriginatorID;
                MPESATRANS.Trace := BeneficiaryReference;
                MPESATRANS.Description := TransactionStatusDescription;
                MPESATRANS."Telephone No" := BeneficiaryIdentifier;
                MPESATRANS."Account No." := BufferTable."Account No";
                MPESATRANS.Amount := BufferTable.Amount;
                MPESATRANS."Transaction Type" := 'Withdrawal';
                MPESATRANS."Document Date" := Today;
                MPESATRANS."Transaction Date Time" := Format(CurrentDateTime);
                MPESATRANS.Posted := false;
                MPESATRANS."Transaction Reference" := OriginatorID;
                MPESATRANS."Transaction Category" := BufferTable."Transaction Description";
                MPESATRANS.Insert;

                if BufferTable."Transaction Description" = 'MPESA_WITHDRAWAL' then
                    Mob.PostMPESAWithdrawals(OriginatorID) else
                    Mob.PostUtilityPayments(OriginatorID);

                */
                SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');

                DataJson.Add('transaction_status', 'SUCCESS');
                DataJson.Add('transaction_status_description', 'Result processed successfully');
                DataJson.Add('transaction_date_time', CurrentDateTime);

            end else
                SetResponseStatus(ResponseJson, 'success', 'Success', 'Invalid originator ID');
            ResponseJson.Add(Data, DataJson);
        end;
        if TransactionStatus = 'REVERSE_CONFIRMED' then begin
            BufferTable.Reset();
            BufferTable.SetRange("Reference No", OriginatorID);
            if BufferTable.FindFirst() then begin
                BufferTable.Reversed := true;
                // Using this to confirm why its always marking reversed true
                BufferTable."Reversed Posted" := true;
                BufferTable."Transaction Description" := (BufferTable."Transaction Description" + '_Reversed');
                if BufferTable.Modify() then begin
                    SetResponseStatus(ResponseJson, 'success', 'Success', 'Transaction reversed successfully');
                    DataJson.Add('transaction_status', 'SUCCESS');
                    DataJson.Add('transaction_status_description', 'Transaction reversed successfully');
                    DataJson.Add('transaction_date_time', CurrentDateTime);
                end;
            end;
            ResponseJson.Add(Data, DataJson);
        end;
        /*if (TransactionStatus <> 'REVERSE_CONFIRMED') or (TransactionStatus <> 'CONFIRMED') then begin
            SetResponseStatus(ResponseJson, 'error', 'Error', 'An error occurred');
        end;*/

    end;

    // ------------------------------------------------------------------------------------------------
    local procedure InternalFundsTransfer(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        OriginatorID: Text;
        IdentifierType: Text;
        Identifier: Text;
        SourceAccount: Text;
        DestinationAccount: Text;
        Amount: Decimal;
        SourceReference: Text;
        RequestApplication: Text;
        SourceApplication: Text;
        TransactionDescription: Text;
        TransactionDateTime: Text;
        SavAccount: Record "Savings Accounts";
        MPESATRANS: Record "Sky Transactions.";
        //AZIZMob: Codeunit MobileBanking_New;
        Members: Record Members;
    begin
        OriginatorID := SelectJsonToken(RequestJson, '$.originator_id').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        SourceAccount := SelectJsonToken(RequestJson, '$.source_account').AsValue.AsText;
        DestinationAccount := SelectJsonToken(RequestJson, '$.destination_account').AsValue.AsText;
        Amount := SelectJsonToken(RequestJson, '$.amount').AsValue.AsDecimal;
        SourceReference := SelectJsonToken(RequestJson, '$.source_reference').AsValue.AsText;
        RequestApplication := SelectJsonToken(RequestJson, '$.request_application').AsValue.AsText;
        SourceApplication := SelectJsonToken(RequestJson, '$.source_application').AsValue.AsText;
        TransactionDescription := SelectJsonToken(RequestJson, '$.transaction_description').AsValue.AsText;
        TransactionDateTime := SelectJsonToken(RequestJson, '$.transaction_date_time').AsValue.AsText;

        if Members.Get(Identifier) then begin
            //verify account
            SavAccount.Reset();
            SavAccount.SetRange("Member No.", Identifier);
            SavAccount.SetRange("No.", SourceAccount);
            if SavAccount.FindFirst() then begin

                if SavAccount.get(SourceAccount) then begin
                    //get account balance
                    if SavAccount.GetAvailableBalance() > Amount then begin
                        // if SavAccount.get(DestinationAccount) then begin

                        /*
                        MPESATRANS.Init;
                        MPESATRANS."Document No." := SourceReference;
                        MPESATRANS.Description := 'Mobile Funds Transfer -' + SourceReference;
                        MPESATRANS."Account No." := DestinationAccount;
                        MPESATRANS.Amount := Amount;
                        MPESATRANS."Transaction Type" := 'Funds Transfer';
                        MPESATRANS."Document Date" := Today;
                        MPESATRANS."Transaction Date Time" := Format(CurrentDateTime);
                        MPESATRANS."Key Word" := '';
                        MPESATRANS.Posted := false;
                        MPESATRANS."Telephone No" := Identifier;
                        MPESATRANS."Source Account" := SourceAccount;
                        MPESATRANS.Insert;

                        Mob.PostMsaccoFundsTransfer(DestinationAccount, SourceAccount, Amount, SourceReference);
                        */
                        SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');

                        DataJson.Add('transaction_reference', SourceReference);
                        DataJson.Add('transaction_status', 'SUCCESS');
                        DataJson.Add('transaction_status_description', 'Transfer posted successfully');

                        ResponseJson.Add(Data, DataJson);
                        //end else
                        //SetResponseStatus(ResponseJson, 'error', 'Error', 'Destination Account does not exist');
                    end else
                        SetResponseStatus(ResponseJson, 'error', 'Error', 'Insufficient balance');
                end else
                    SetResponseStatus(ResponseJson, 'error', 'Error', 'Source Account does not exist');
            end else
                SetResponseStatus(ResponseJson, 'error', 'Error', 'Source account does not match identifier');

        end else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Member does not exist');
    end;

    // ------------------------------------------------------------------------------------------------
    local procedure PESAINConfirmation(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        OriginatorID: Text;
        PesaType: Text;
        TransactionAction: Text;
        Command: Text;
        Sensitivity: Text;
        Charge: Decimal;
        IdentifierType: Text;
        Identifier: Text;
        TransactionInitiatorIdentifierType: Text;
        TransactionInitiatorIdentifier: Text;
        TransactionInitiatorAccount: Text;
        TransactionInitiatorName: Text;
        TransactionInitiatorReference: Text;
        TransactionSourceIdentifierType: Text;
        TransactionSourceIdentifier: Text;
        TransactionSourceAccount: Text;
        TransactionSourceName: Text;
        TransactionSourceReference: Text;
        TransactionSenderIdentifierType: Text;
        TransactionSenderIdentifier: Text;
        TransactionSenderAccount: Text;
        TransactionSenderName: Text;
        TransactionSenderReference: Text;
        TransactionReceiverIdentifierType: Text;
        TransactionReceiverIdentifier: Text;
        TransactionReceiverAccount: Text;
        TransactionReceiverName: Text;
        TransactionBeneficiaryIdentifierType: Text;
        TransactionBeneficiaryIdentifier: Text;
        TransactionBeneficiaryAccount: Text;
        TransactionBeneficiaryName: Text;
        TransactionReceiverReference: Text;
        Amount: Decimal;
        TransactionDescription: Text;
        SourceReference: Text;
        RequestApplication: Text;
        SourceApplication: Text;
        TransactionDateTime: Text;
        MPESATRANS: Record "Sky Transactions.";
        //AZIZMob: Codeunit MobileBanking_New;
        Member: Record Members;
    begin
        OriginatorID := SelectJsonToken(RequestJson, '$.originator_id').AsValue.AsText;
        PesaType := SelectJsonToken(RequestJson, '$.pesa_type').AsValue.AsText;
        TransactionAction := SelectJsonToken(RequestJson, '$.action').AsValue.AsText;
        Command := SelectJsonToken(RequestJson, '$.command').AsValue.AsText;
        Sensitivity := SelectJsonToken(RequestJson, '$.sensitivity').AsValue.AsText;
        Charge := SelectJsonToken(RequestJson, '$.charge').AsValue.AsDecimal;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        TransactionInitiatorIdentifierType := SelectJsonToken(RequestJson, '$.transaction_initiator_details.identifier_type').AsValue.AsText;
        TransactionInitiatorIdentifier := SelectJsonToken(RequestJson, '$.transaction_initiator_details.identifier').AsValue.AsText;
        TransactionInitiatorAccount := SelectJsonToken(RequestJson, '$.transaction_initiator_details.account').AsValue.AsText;
        TransactionInitiatorName := SelectJsonToken(RequestJson, '$.transaction_initiator_details.name').AsValue.AsText;
        TransactionInitiatorReference := SelectJsonToken(RequestJson, '$.transaction_initiator_details.reference').AsValue.AsText;

        TransactionSourceIdentifierType := SelectJsonToken(RequestJson, '$.transaction_source_details.identifier_type').AsValue.AsText;
        TransactionSourceIdentifier := SelectJsonToken(RequestJson, '$.transaction_source_details.identifier').AsValue.AsText;
        TransactionSourceAccount := SelectJsonToken(RequestJson, '$.transaction_source_details.account').AsValue.AsText;
        TransactionSourceName := SelectJsonToken(RequestJson, '$.transaction_source_details.name').AsValue.AsText;
        TransactionSourceReference := SelectJsonToken(RequestJson, '$.transaction_source_details.reference').AsValue.AsText;

        TransactionSenderIdentifierType := SelectJsonToken(RequestJson, '$.transaction_sender_details.identifier_type').AsValue.AsText;
        TransactionSenderIdentifier := SelectJsonToken(RequestJson, '$.transaction_sender_details.identifier').AsValue.AsText;
        TransactionSenderAccount := SelectJsonToken(RequestJson, '$.transaction_sender_details.account').AsValue.AsText;
        TransactionSenderName := SelectJsonToken(RequestJson, '$.transaction_sender_details.name').AsValue.AsText;
        TransactionSenderReference := SelectJsonToken(RequestJson, '$.transaction_sender_details.reference').AsValue.AsText;

        TransactionReceiverIdentifierType := SelectJsonToken(RequestJson, '$.transaction_receiver_details.identifier_type').AsValue.AsText;
        TransactionReceiverIdentifier := SelectJsonToken(RequestJson, '$.transaction_receiver_details.identifier').AsValue.AsText;
        TransactionReceiverAccount := SelectJsonToken(RequestJson, '$.transaction_receiver_details.account').AsValue.AsText;
        TransactionReceiverName := SelectJsonToken(RequestJson, '$.transaction_receiver_details.name').AsValue.AsText;
        TransactionReceiverReference := SelectJsonToken(RequestJson, '$.transaction_receiver_details.reference').AsValue.AsText;

        TransactionBeneficiaryIdentifierType := SelectJsonToken(RequestJson, '$.transaction_beneficiary_details.identifier_type').AsValue.AsText;
        TransactionBeneficiaryIdentifier := SelectJsonToken(RequestJson, '$.transaction_beneficiary_details.identifier').AsValue.AsText;
        TransactionBeneficiaryAccount := SelectJsonToken(RequestJson, '$.transaction_beneficiary_details.account').AsValue.AsText;
        TransactionBeneficiaryName := SelectJsonToken(RequestJson, '$.transaction_beneficiary_details.name').AsValue.AsText;

        Amount := SelectJsonToken(RequestJson, '$.amount').AsValue.AsDecimal;
        TransactionDescription := SelectJsonToken(RequestJson, '$.transaction_description').AsValue.AsText;
        SourceReference := SelectJsonToken(RequestJson, '$.source_reference').AsValue.AsText;
        RequestApplication := SelectJsonToken(RequestJson, '$.request_application').AsValue.AsText;
        SourceApplication := SelectJsonToken(RequestJson, '$.source_application').AsValue.AsText;
        TransactionDateTime := SelectJsonToken(RequestJson, '$.transaction_date_time').AsValue.AsText;


        /*
        //if Member.Get(Identifier) then begin
        MPESATRANS.INIT;
        MPESATRANS."Document No." := SourceReference;
        MPESATRANS.Description := TransactionDescription;
        MPESATRANS."Account No." := TransactionReceiverAccount;
        MPESATRANS.Amount := Amount;
        MPESATRANS."Transaction Type" := 'Deposit';
        MPESATRANS."Document Date" := Today;
        MPESATRANS."Transaction Date Time" := Format(TransactionDateTime);
        MPESATRANS."Transaction Time" := Time;
        MPESATRANS.Posted := FALSE;
        MPESATRANS."Telephone No" := Member."Mobile Phone No.";
        MPESATRANS."Transaction Reference" := OriginatorID;
        MPESATRANS.Insert();

        Mob.PostDeposits(SourceReference);
        */

        SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');

        DataJson.Add('transaction_reference', OriginatorID);
        DataJson.Add('transaction_status', 'SUCCESS');
        DataJson.Add('transaction_status_description', 'Transaction processed successfully');
        DataJson.Add('transaction_date_time', TransactionDateTime);
        /*end else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Member does not exist');*/

        ResponseJson.Add(Data, DataJson);
    end;

    // ------------------------------------------------------------------------------------------------
    local procedure GetLoanTypes(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        IdentifierType: Text;
        Identifier: Text;
        LoanTypesArray: JsonArray;
        LoanTypeObject: JsonObject;
        Iterator: Integer;
        ProdFactory: Record "Product Setup";
    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;


        ProdFactory.Reset();
        ProdFactory.SetRange("Available on Mobile", true);
        if ProdFactory.FindFirst() then begin
            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
            repeat
                LoanTypeObject.Add('loan_type_id', ProdFactory."Product ID");
                LoanTypeObject.Add('loan_type_name', ProdFactory."Description");
                LoanTypeObject.Add('loan_type_min_amount', ProdFactory."Minimum Loan Amount");
                LoanTypeObject.Add('loan_type_max_amount', ProdFactory."Maximum Loan Amount");

                LoanTypesArray.Add(LoanTypeObject);
                Clear(LoanTypeObject);
            until ProdFactory.Next() = 0;
            DataJson.Add('loan_types', LoanTypesArray);
        end else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'No product exists');

        ResponseJson.Add(Data, DataJson);
    end;

    // ------------------------------------------------------------------------------------------------
    local procedure CheckLoanLimit(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        OriginatorID: Text;
        IdentifierType: Text;
        Identifier: Text;
        LoanTypeID: Text;
        Loans: Record Loans;
        ProdFactory: Record "Product Setup";
        Members: Record Members;
        EligibleAmt: Decimal;
        Customer: Record Customer;

    begin
        OriginatorID := SelectJsonToken(RequestJson, '$.originator_id').AsValue.AsText;
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        LoanTypeID := SelectJsonToken(RequestJson, '$.loan_type_id').AsValue.AsText;

        if Members.get(Identifier) then begin
            //Get product
            if ProdFactory.Get(LoanTypeID) then begin
                EligibleAmt := ProdFactory."Maximum Loan Amount";

                if Customer.get(Members."Employer Code") then begin
                    //if Customer."Mobile Withdrawal Limit" > 0 then
                    //  EligibleAmt := Customer."Mobile Withdrawal Limit";
                end;

                //check defaulted loan
                Loans.Reset();
                Loans.SetRange("Member No.", Identifier);
                Loans.SetRange("Loan Product Type", LoanTypeID);
                Loans.SetFilter("Loans Category-SACCO", '%1|%2|%3', Loans."Loans Category-SACCO"::Substandard, Loans."Loans Category-SACCO"::Doubtful, Loans."Loans Category-SACCO"::Loss);
                Loans.SetFilter("Total Outstanding Balance", '>%1', 0);
                if Loans.FindFirst() then EligibleAmt := 0;

                //Check for existing Mobile Loan
                Loans.Reset();
                Loans.SetRange("Member No.", Identifier);
                Loans.SetRange("Loan Product Type", LoanTypeID);
                Loans.SetFilter("Total Outstanding Balance", '>%1', 0);
                if Loans.FindFirst() then EligibleAmt := 0;

                SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');

                DataJson.Add('loan_type_id', LoanTypeID);
                DataJson.Add('loan_name', ProdFactory."Description");
                DataJson.Add('eligible_amount', EligibleAmt);

            end else
                SetResponseStatus(ResponseJson, 'error', 'Error', 'Product is not valid');
        end else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Member does not exist');

        ResponseJson.Add(Data, DataJson);
    end;


    // ------------------------------------------------------------------------------------------------
    local procedure GetOutstandingLoans(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        IdentifierType: Text;
        Identifier: Text;
        LoansArray: JsonArray;
        LoanObject: JsonObject;
        Iterator: Integer;
        Loans: Record Loans;
        Members: Record Members;

    begin
        Iterator := 0;

        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;

        if Members.get(Identifier) then begin
            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
            Loans.Reset();
            Loans.SetRange("Member No.", Identifier);
            Loans.SetFilter("Total Outstanding Balance", '>%1', 0);
            if Loans.FindFirst() then begin

                repeat

                    if Loans."Loan Product Type Name" = '' then begin
                        if PSetup.Get(Loans."Loan Product Type") then
                            Loans."Loan Product Type Name" := PSetup.Description;
                    end;

                    Loans.CalcFields("Loans Category-SACCO", "Total Outstanding Balance");
                    LoanObject.Add('loan_serial_number', Loans."Loan No.");
                    LoanObject.Add('loan_type_id', Loans."Loan Product Type");
                    LoanObject.Add('loan_type_name', Loans."Loan Product Type Name");
                    LoanObject.Add('loan_amount', Loans."Approved Amount");
                    LoanObject.Add('loan_balance', Loans."Total Outstanding Balance");
                    LoanObject.Add('installment_amount', loans.Repayment);
                    LoanObject.Add('loan_defaulted_amount', Loans."Total Arrears");
                    LoanObject.Add('loan_issued_date', Loans."Disbursement Date");
                    LoanObject.Add('loan_end_date', Loans."Completion Date");
                    LoanObject.Add('loan_performance', Format(Loans."Loans Category-SACCO"));
                    LoanObject.Add('loan_performance_description', StrSubstNo('Loan is %1', Format(Loans."Loans Category-SACCO")));

                    LoansArray.Add(LoanObject);
                    Clear(LoanObject);
                    Iterator := Iterator + 1;
                until Loans.Next() = 0;
            end;

            DataJson.Add('loans', LoansArray);

        end else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Member does not exist');

        ResponseJson.Add(Data, DataJson);
    end;

    // ------------------------------------------------------------------------------------------------
    local procedure GetTransCharge(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        IdentifierType: Text;
        Identifier: Text;
        TransactionType: Text;
        TransactionAmount: Decimal;
        TransType: Record "Transaction Charges";
        TransCharge: Record "Transaction Charges";
        ChargeAmount: Decimal;
        //AZIZTariffDetails: Record "Tiered Charges Lines";
        ProductID: code[30];
        ExciseDutyAmt: Decimal;
        GenSet: Record "Sacco Setup";
        ExcisableAmt: Decimal;
    begin
        IdentifierType := SelectJsonToken(RequestJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestJson, '$.identifier').AsValue.AsText;
        TransactionType := SelectJsonToken(RequestJson, '$.transaction_type').AsValue.AsText;
        TransactionAmount := SelectJsonToken(RequestJson, '$.transaction_amount').AsValue.AsDecimal;
        //ProductID := SelectJsonToken(RequestJson, '$.product_id').AsValue.AsCode;

        GenSet.Get;
        /*
        TransType.Reset();
        TransType.SetRange(TransType."Mobile Transaction Type", TransactionType);
        if TransType.FindFirst() then
            TransCharge.Reset;
        TransCharge.SetRange(TransCharge."Transaction Type", TransType.Code);
        if TransCharge.Find('-') then begin
            repeat

                ChargeAmount := 0;
                ExcisableAmt := 0;
                if TransCharge."Charge Type" = TransCharge."Charge Type"::"% of Amount" = true then
                    ChargeAmount := (TransactionAmount * TransCharge."Percentage of Amount") * 0.01
                else
                    ChargeAmount := TransCharge."Charge Amount";

                if TransCharge."Charge Type" = TransCharge."Charge Type"::Staggered then begin

                    TransCharge.TestField(TransCharge."Staggered Charge Code");

                    TariffDetails.Reset;
                    TariffDetails.SetRange(TariffDetails.Code, TransCharge."Staggered Charge Code");
                    if TariffDetails.Find('-') then begin
                        repeat
                            if (TransactionAmount >= TariffDetails."Lower Limit") and (TransactionAmount <= TariffDetails."Upper Limit") then begin
                                if TariffDetails."Use Percentage" = true then begin
                                    ChargeAmount := TransactionAmount * TariffDetails.Percentage * 0.01;
                                end else begin
                                    ChargeAmount := TariffDetails."Charge Amount" + TariffDetails."Vendor Charge Amount";
                                    ExcisableAmt := TariffDetails."Vendor Charge Amount";
                                end;
                            end;
                        until TariffDetails.Next = 0;
                    end;
                end;
                if (TransCharge."Recover Excise Duty" = true) then
                    ExciseDutyAmt := Round((ChargeAmount - ExcisableAmt) * GenSet."Excise Duty (%)" * 0.01, 0.0001, '=');
                ChargeAmount := ChargeAmount + ExciseDutyAmt;
            until TransCharge.Next() = 0;
            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');

        end else
            SetResponseStatus(ResponseJson, 'error', 'Error', 'Transaction Type not set up');
        DataJson.Add('total_charge_amount', ChargeAmount);
        */

        //SetResponseStatus(ResponseJson, 'error', 'Error', 'An error occurred');

        ResponseJson.Add(Data, DataJson);
    end;


    // ------------------------------------------------------------------------------------------------
    local procedure VirtualMemberRegistration(RequestJson: JsonObject) ResponseJson: JsonObject
    var
        DataJson: JsonObject;
        OriginatorID: Text;
        MobileNumber: Text;
        Name: Text;
        NationalIDNumber: Text;
        EmailAddress: Text;
        ReferrerMobileNumber: Text;
    begin
        OriginatorID := SelectJsonToken(RequestJson, '$.originator_id').AsValue.AsText;
        MobileNumber := SelectJsonToken(RequestJson, '$.mobile_number').AsValue.AsText;
        Name := SelectJsonToken(RequestJson, '$.name').AsValue.AsText;
        NationalIDNumber := SelectJsonToken(RequestJson, '$.national_id_number').AsValue.AsText;
        EmailAddress := SelectJsonToken(RequestJson, '$.email_address').AsValue.AsText;
        ReferrerMobileNumber := SelectJsonToken(RequestJson, '$.referrer_mobile_number').AsValue.AsText;


        if true then begin
            SetResponseStatus(ResponseJson, 'success', 'Success', 'Request processed successfully');
        end
        else begin
            SetResponseStatus(ResponseJson, 'error', 'Error', 'An error occurred');
        end;
        ResponseJson.Add(Data, DataJson);
    end;

    // ################################################################################################
    // RESPONSE GENERATION PROCEDURE
    // ################################################################################################
    local procedure WrapResponse(RequestJson: JsonObject; ResponseJson: JsonObject) Wrapped: Text;
    var
        ResponseInnerJson: JsonObject;
        WrappedJson: JsonObject;
        PayloadJson: JsonObject;

        RequestAction: Text;
        RequestId: Text;
        ResponsePayload: Text;
        ResponseHash: Text;
        UserName: Text;
        SessionId: Text;
        Timestamp: Text;
    begin
        RequestId := SelectJsonToken(RequestJson, '$.request.id').AsValue.AsText;
        RequestAction := SelectJsonToken(RequestJson, '$.request.action').AsValue.AsText;
        UserName := SelectJsonToken(RequestJson, '$.request.user').AsValue.AsText;
        SessionId := SelectJsonToken(RequestJson, '$.request.session_id').AsValue.AsText;
        Timestamp := SelectJsonToken(RequestJson, '$.request.timestamp').AsValue.AsText;



        ResponseJson.Remove(Status);

        PayloadJson.WriteTo(ResponsePayload);
        ResponseHash := Sha256Hash(ResponsePayload);

        ResponseInnerJson.Add('id', RequestId);
        ResponseInnerJson.Add('action', RequestAction);
        ResponseInnerJson.Add('status', ResponseStatus);
        ResponseInnerJson.Add('status_message', ResponseMessage);
        ResponseInnerJson.Add('hash', ResponseHash);
        ResponseInnerJson.Add('timestamp', CurrentDateTime);
        ResponseInnerJson.Add('payload', ResponseJson);

        WrappedJson.Add('response', ResponseInnerJson);
        WrappedJson.WriteTo(Wrapped);
    end;

    // SUPPORTING PROCEDURES
    // ------------------------------------------------------------------------------------------------

    local procedure SetResponseStatus(var ResponseJson: JsonObject; TheStatus: Text; TheTitle: Text; TheMessage: Text)
    begin
        ResponseStatus := TheStatus;
        ResponseTitle := TheTitle;
        ResponseMessage := TheMessage;

        //ResponseJson.Add(Status, TheStatus);
        //ResponseJson.Add(Title, TheTitle);
        //ResponseJson.Add(Message, TheMessage);
    end;


    local procedure ValidateUserSession(RequestJson: JsonObject; RequestDataJson: JsonObject; var RequestLogin: Boolean) Response: Boolean
    var
        UserName: Text;
        SessionId: Text;
        Employee: Record Employee;
        PortalAuth: Record "Portal Auth";
        IdentifierType: Text;
        Identifier: Text;
        Savings: Record "Savings Accounts";
    begin
        UserName := SelectJsonToken(RequestJson, '$.request.user').AsValue.AsText;
        SessionId := SelectJsonToken(RequestJson, '$.request.session_id').AsValue.AsText;

        IdentifierType := SelectJsonToken(RequestDataJson, '$.identifier_type').AsValue.AsText;
        Identifier := SelectJsonToken(RequestDataJson, '$.identifier').AsValue.AsText;
        RequestLogin := false;
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", SessionId);
        if PortalAuth.FindFirst() then begin
            Response := true;

            if IdentifierType = 'MEMBER_NO' then begin
                if PortalAuth."Member No." <> Identifier then
                    Response := false;

            end;
            if IdentifierType = 'ACCOUNT_NO' then begin
                if Identifier <> 'detailed' then begin
                    Savings.Get(Identifier);
                    if PortalAuth."Member No." <> Savings."Member No." then
                        Response := false;
                end;
            end;

            /*
            if PortalAuth."Session Expiry" = 0DT then begin
                PortalAuth."Last Active" := CurrentDateTime;
                PortalAuth."Session Expiry" := PortalAuth."Last Active" + 300000;
                PortalAuth.Modify();
            end;

            if PortalAuth."Session Expiry" < CurrentDateTime then begin
                RequestLogin := true;
                Response := false;
            end
            else begin
                PortalAuth."Last Active" := CurrentDateTime;
                PortalAuth."Session Expiry" := PortalAuth."Last Active" + 300000;
                PortalAuth.Modify();
            end
            */
        end
        else
            Response := false;
    end;


    local procedure GetJsonToken(JsonObject: JsonObject; TokenKey: text) JsonToken: JsonToken;
    begin
        if not JsonObject.Get(TokenKey, JsonToken) then
            Error('Could not find a token with key %1', TokenKey);
    end;

    local procedure SelectJsonToken(JsonObject: JsonObject; Path: text) JsonToken: JsonToken;
    begin
        if not JsonObject.SelectToken(Path, JsonToken) then
            Error('Could not find a token with path %1', Path);
    end;

    local procedure ValidateRequestHash(RequestJson: JsonObject)
    var
        PayLoadJson: JsonObject;
        PayLoad: Text;
        HashFromPayload: Text;
        HashedPayload: Text;
    begin
        exit;
        HashFromPayload := SelectJsonToken(RequestJson, '$.request.hash').AsValue.AsText;
        PayLoadJson := SelectJsonToken(RequestJson, '$.request.payload').AsObject;
        PayLoadJson.WriteTo(PayLoad);
        HashedPayload := Sha256Hash(PayLoad);

        if HashedPayload <> HashFromPayload then
            Error('Payload hash mismatch');
    end;

    local procedure Sha256Hash(ClearText: Text): Text
    var
        CryptographyManagement: codeunit "Cryptography Management";
        HashAlgorithmType: option MD5,SHA1,SHA256,SHA384,SHA512;
    begin
        exit(Text.LowerCase(CryptographyManagement.GenerateHash(ClearText, HashAlgorithmType::SHA256)));
    end;

    //OnlineRegistration
    procedure MemberRegistrationLead(Request: Text) Response: Text
    var
        //--LocalJsonTextWriter: dotnet JsonTextWriter;
        Status: Code[50];
        // Payload: dotnet String;
        ResponseTitle: Text;
        ResponseMessage: Text;
        Indent: Boolean;
        PortalAuth: Record "Portal Auth";
        "Action": Code[50];
        Members: Record Customer;
        MemberImages: Record "Member Images";
        SkyMbanking: Codeunit "Sky Mbanking";
        PicBase64: Text;
        Found: Boolean;
        Criteria: Code[20];
        Len: Integer;
        PortalRegInit: Record "Portal Registration Attempt";
        SActivity: Codeunit "Sacco Activities";
        Subject: Label 'OTP';
        Salutation: Text;
        Body: Text;
        Email: Text;
        PhoneNo: Text;
        FName: Text;
        SName: Text;
        ONames: Text;

        JObject: JsonObject;
        JsObject_1: JsonObject;
        JsObject_2: JsonObject;
        JsObject_3: JsonObject;
        JsObject_4: JsonObject;
        JsObject_5: JsonObject;
        JsObject_6: JsonObject;
        JsonResult: JsonObject;
        RequestJson: JsonObject;
        OutputJson: JsonObject;
        RequestDataJson: JsonObject;
        RequestAction: Text;
        SessionId: Text;
        SessionValid: Boolean;
        Source: Enum "SMS Source Enum";


    begin
        if not RequestJson.ReadFrom(Request) then
            Error('Invalid Json Input');

        Email := SelectJsonToken(RequestJson, '$.Email').AsValue.AsText;
        PhoneNo := SelectJsonToken(RequestJson, '$.PhoneNo').AsValue.AsText;
        FName := SelectJsonToken(RequestJson, '$.FirstName').AsValue.AsText;
        SName := SelectJsonToken(RequestJson, '$.Surname').AsValue.AsText;
        ONames := SelectJsonToken(RequestJson, '$.OtherNames').AsValue.AsText;



        Status := 'FAILED';
        ResponseTitle := 'REGISTRATION LEAD';
        ResponseMessage := 'Portal Registration Failed';
        /*-------------------------------------------------------------------------------------*/

        Members.reset;
        Members.setrange("E-mail", Email);
        if Members.findfirst then begin

            Status := 'FAILED';
            ResponseTitle := 'OTP Notification Failed';
            ResponseMessage := 'Email Already Exists';
        end
        else begin



            PortalRegInit.Reset;
            PortalRegInit.SetRange("E-mail", Email);
            if PortalRegInit.FindFirst then begin

                PortalRegInit.Date := today;
                PortalRegInit."Phone No." := PhoneNo;
                PortalRegInit."First Name" := FName;
                PortalRegInit."Surname" := SName;
                PortalRegInit."Other Names" := FName;
                PortalRegInit.OTP := SkyMbanking.RandomPIN;
                PortalRegInit."OTP Expiry Time" := CurrentDateTime + 60000;
                PortalRegInit.Modify();
                Found := true;
            end
            else begin

                PortalRegInit.init;
                PortalRegInit."E-mail" := Email;
                PortalRegInit."Phone No." := PhoneNo;
                PortalRegInit."First Name" := FName;
                PortalRegInit."Surname" := SName;
                PortalRegInit."Other Names" := FName;
                PortalRegInit.OTP := SkyMbanking.RandomPIN;
                PortalRegInit.Date := today;
                PortalRegInit."OTP Expiry Time" := CurrentDateTime + (60000 * 5);

                PortalRegInit.insert;

            end;


            Salutation := 'Greetings,<br>';


            Body := 'Welcome to ' + CompanyName + ', Your OTP for Member Registration is ' + PortalRegInit.OTP;

            if (SActivity.SendEmail(Email, '', '', Subject, Salutation, Body)) or (SMSDispatcher.SendInstantSms(Source::PIN, PhoneNo, Body, Email, '', FALSE, 205, FALSE)) then begin

                Status := 'SUCCESS';
                ResponseTitle := 'OTP Notification Successful';
                ResponseMessage := 'OTP Notification Successful' + Body;
            end
            else begin

                Status := 'FAILED';
                ResponseTitle := 'OTP Notification Failed: ' + Email;
                ResponseMessage := 'OTP Notification Failed: ' + Email;
            end;


        end;


        /*----------------------------------------------------------------------------------*/


        Action := 'OTP_NOTIFICATION';

        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', Action);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);


    end;

    //OnlineRegistration
    procedure VerifyOTPForRegistrationLead(Request: Text) Response: Text
    var
        PortalReg: Record "Member Registration";
        JsonDocs: JsonObject;
        JsonNOK: JsonObject;
        JsonNOKArray: JsonArray;
        JsonDocsArray: JsonArray;
        JsonResult: JsonObject;

        ApplicationDocs: Record "Attachment Documents";

        MemberDataJS: JsonObject;
        Nok: Record "New Next of Kin.";
        //--LocalJsonTextWriter: dotnet JsonTextWriter;
        //LocalStringBuilder: dotnet StringBuilder;
        //LocalStringWriter: dotnet StringWriter;
        Status: Code[50];
        // Payload: dotnet String;
        ResponseTitle: Text;
        ResponseMessage: Text;
        Indent: Boolean;
        PortalAuth: Record "Portal Auth";
        "Action": Code[50];
        Members: Record Customer;
        MemberImages: Record "Member Images";
        PicBase64: Text;
        Found: Boolean;
        Criteria: Code[20];
        Len: Integer;
        PortalRegInit: Record "Portal Registration Attempt";
        SActivity: Codeunit "Sacco Activities";
        Subject: Label 'OTP';
        Salutation: Text;
        Body: Text;
        Email: Text;
        OTP: Text;
        FName: Text;
        SName: Text;
        ONames: Text;

        JObject: JsonObject;
        JsObject_1: JsonObject;
        JsObject_2: JsonObject;
        JsObject_3: JsonObject;
        JsObject_4: JsonObject;
        JsObject_5: JsonObject;
        JsObject_6: JsonObject;
        RequestJson: JsonObject;
        OutputJson: JsonObject;
        RequestDataJson: JsonObject;
        RequestAction: Text;
        SessionId: Text;
        SessionValid: Boolean;

    begin
        if not RequestJson.ReadFrom(Request) then
            Error('Invalid Json Input');

        Email := SelectJsonToken(RequestJson, '$.Email').AsValue.AsText;
        OTP := SelectJsonToken(RequestJson, '$.OTP').AsValue.AsText;



        Status := 'FAILED';
        ResponseTitle := 'Change Request Failed';
        ResponseMessage := 'Request to Fetch Change Request Model has Failed';
        /*-------------------------------------------------------------------------------------*/




        PortalRegInit.Reset;
        PortalRegInit.SetRange("E-mail", Email);
        PortalRegInit.setrange(OTP, OTP);
        if PortalRegInit.FindFirst then begin
            if CurrentDateTime > PortalRegInit."OTP Expiry Time" then begin


                Status := 'FAILED';
                ResponseTitle := 'OTP has Expired';
                ResponseMessage := 'OTP has Expired';
            end
            else begin


                Status := 'SUCCESS';
                ResponseTitle := 'OTP Verification Successful';
                ResponseMessage := 'OTP Verification Successful';

                PortalReg.reset;
                PortalReg.setrange("E-mail", Email);
                if not PortalReg.findfirst then begin

                    MemberDataJS.add('first_name', PortalRegInit."First Name");
                    MemberDataJS.add('surname', PortalRegInit.Surname);
                    MemberDataJS.add('other_names', PortalRegInit.surname);
                    MemberDataJS.add('mobile_phone_number', PortalRegInit."Phone No.");
                    MemberDataJS.add('email', PortalRegInit."E-Mail");
                end
                else begin


                    Status := 'APPLICATION_EXISTS';
                    MemberDataJS.add('first_name', PortalReg."First Name");
                    MemberDataJS.add('surname', PortalReg.Surname);
                    MemberDataJS.add('other_names', PortalReg."Middle Name");
                    MemberDataJS.add('id_type', PortalReg."ID Type");
                    MemberDataJS.add('id_number', PortalReg."ID No.");
                    MemberDataJS.add('email', PortalReg."E-Mail");
                    MemberDataJS.add('passport_expiry_date', PortalReg."Expiry Date");
                    MemberDataJS.add('date_of_birth', PortalReg."Date of Birth");
                    MemberDataJS.add('gender', PortalReg.Gender);
                    MemberDataJS.add('marital_status', PortalReg."Marital Status");
                    MemberDataJS.add('post_code', PortalReg."Post Code");
                    MemberDataJS.add('po_box', PortalReg.address);
                    MemberDataJS.add('physical_address', PortalReg."Address 2");
                    MemberDataJS.add('nearest_landmark', PortalReg."Nearest Land Mark");
                    MemberDataJS.add('country_code', PortalReg."Country/Region Code");
                    //MemberDataJS.add('country_name', PortalReg."Country Name");
                    MemberDataJS.add('mobile_phone_number', PortalReg."Mobile Phone No.");
                    MemberDataJS.add('personal_email', PortalReg."E-Mail");
                    MemberDataJS.add('employer_name', PortalReg."Employer Name");
                    MemberDataJS.add('employment_status', PortalReg."Self employed");
                    MemberDataJS.add('terms_of_employment', PortalReg."Terms of Employment");
                    MemberDataJS.add('recruited_by_type', PortalReg."recruited By type");
                    MemberDataJS.add('recruited_by_reference', PortalReg."Recruited By");
                    MemberDataJS.add('bank_code', PortalReg."Bank Code");
                    MemberDataJS.add('bank_name', PortalReg."Bank Name");
                    MemberDataJS.add('bank_branch_code', PortalReg."Branch Code");
                    MemberDataJS.add('bank_branch_name', PortalReg."Branch Name");
                    MemberDataJS.add('bank_account_no', PortalReg."Bank Account No.");
                    MemberDataJS.add('bank_account_name', PortalReg."Bank Name");
                    MemberDataJS.add('swift_code', PortalReg."Swift Code");
                    // MemberDataJS.add('security_question_1', PortalReg."Question 1");
                    // MemberDataJS.add('security_question_2', PortalReg."Question 2");
                    // MemberDataJS.add('answer_1', PortalReg."Answer 1");
                    // MemberDataJS.add('answer_2', PortalReg."Answer 2");
                    MemberDataJS.add('application_no', PortalReg."No.");
                    MemberDataJS.add('customer_type', Format(PortalReg."Account Category"));


                    Nok.Reset;
                    Nok.SetRange("No.", PortalReg."No.");
                    if Nok.FindFirst() then begin
                        repeat

                            Clear(JsonNOK);
                            JsonNOK.Add('number', Nok."No.");
                            JsonNOK.Add('name', Nok.Name);
                            JsonNOK.Add('mobile_number', Nok."Mobile Phone No.");
                            JsonNOK.Add('id_pp_number', Nok."ID No.");
                            JsonNOK.Add('relation', Nok.Relationship);
                            JsonNOK.Add('allocation', Nok."%Allocation");
                            JsonNOKArray.Add(JsonNOK);

                        until nok.next = 0;
                    end;
                    MemberDataJS.Add('NextOfKin', JsonNOKArray);



                end;



                ApplicationDocs.Reset;
                ApplicationDocs.SetRange("Application Type", PortalRegInit."Member Type");
                ApplicationDocs.SetRange(Active, ApplicationDocs.Active::Yes);
                if ApplicationDocs.FindFirst() then begin
                    repeat

                        Clear(JsonDocs);
                        JsonDocs.Add('code', ApplicationDocs."document id");
                        JsonDocs.Add('description', ApplicationDocs."document Decsription");
                        JsonDocsArray.Add(JsonDocs);

                    until ApplicationDocs.next = 0;
                end;
            end;

        end
        else begin

            Status := 'FAILED';
            ResponseTitle := 'OTP Verification Failed';
            ResponseMessage := 'OTP Verification Failed';
        end;


        /*----------------------------------------------------------------------------------*/


        Action := 'OTP_VERIFICATION';

        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);
        JsObject_1.Add('application_data', MemberDataJS);
        JsObject_1.Add('application_documents', JsonDocsArray);

        JsObject_2.Add('action', Action);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);


    end;


    //OnlineRegistration
    procedure SubmitPersonalData(Request: Text) Response: Text;
    var
        Kin_id_number: Text;
        Kin_allocation: TExt;
        NewApplication: Boolean;
        ApplicationNo: Code[20];

        fileID: Text;
        fieldName: Text;
        fileName: Text;
        fileUrl: Text;
        blobName: Text;

        PortalReg: Record "Member Registration";
        KinName: Text;
        KinRelationship: Text;
        KinContactInfo: Text;
        RequestJson: JsonObject;
        JsonNOKToken: JsonToken;
        JsonNOKArrays: JsonArray;
        JsonTokenLine: JsonToken;
        JsonNOK: JsonObject;
        Status: Code[50];
        ResponseTitle: Text;
        ResponseMessage: Text;
        Members: Record Customer;
        JsonResult: JsonObject;
        JsObject_1: JsonObject;
        JsObject_2: JsonObject;

        PlcInterest: Boolean;
        PlcInterestTxt: Text;

        Terms: Boolean;
        TermsTxt: Text;

        JsonDocumentToken: JsonToken;
        JsonDocumentArrays: JsonArray;
        JsonDocument: JsonObject;

        NextofKin: Record "New Next of Kin.";
        Nominee: Record Nominee;
        FName: Text;
        SName: Text;
        ONames: Text;
        Email: Text;
        PhoneNo: Text;
        NationalID: Text;
        IDType: Text;
        IDNumber: Text;
        PassportExpiryDate: Date;
        DateOfBirth: Date;
        Gender: Text;
        MaritalStatus: Text;
        PostCode: Text;
        POBox: Text;
        PhysicalAddress: Text;
        NearestLandMark: Text;
        CountryCode: Text;
        CountryName: Text;
        MobilePhoneNumber: Text;
        PersonalEmail: Text;
        EmployerName: Text;
        EmploymentStatus: Text;
        PortalUploads: Record "Portal Application Documents";
        TermsOfEmployment: Text;
        RecruitedByType: Text;
        RecruitedByName: Text;
        RecruitedByID: Text;
        RecruitedByPhone: Text;
        BankCode: Text;
        BankName: Text;
        BankBranchCode: Text;
        BankBranchName: Text;
        BankAccountNo: Text;
        BankAccountName: Text;
        SwiftCode: Text;
        Found: Boolean;
        AboutUs: Text;
    begin
        if not RequestJson.ReadFrom(Request) then
            Error('Invalid JSON Input');

        //Error('TEST 2');
        // Extract Personal Data from JSON
        FName := SelectJsonToken(RequestJson, '$.FirstName').AsValue.AsText;
        SName := SelectJsonToken(RequestJson, '$.Surname').AsValue.AsText;
        ONames := SelectJsonToken(RequestJson, '$.OtherNames').AsValue.AsText;
        Email := SelectJsonToken(RequestJson, '$.Email').AsValue.AsText;
        PhoneNo := SelectJsonToken(RequestJson, '$.PhoneNo').AsValue.AsText;

        // Additional fields
        IDType := SelectJsonToken(RequestJson, '$.IDType').AsValue.AsText;

        // Error('TEST 5');
        IDNumber := SelectJsonToken(RequestJson, '$.IDNumber').AsValue.AsText;
        if SelectJsonToken(RequestJson, '$.PassportExpiryDate').AsValue.AsText <> '' then
            Evaluate(PassportExpiryDate, SelectJsonToken(RequestJson, '$.PassportExpiryDate').AsValue.AsText);
        if SelectJsonToken(RequestJson, '$.DateOfBirth').AsValue.AsText() <> '' then
            Evaluate(DateOfBirth, SelectJsonToken(RequestJson, '$.DateOfBirth').AsValue.AsText());
        //Error('TEST 3');

        Gender := SelectJsonToken(RequestJson, '$.Gender').AsValue.AsText;
        MaritalStatus := SelectJsonToken(RequestJson, '$.MaritalStatus').AsValue.AsText;
        PostCode := SelectJsonToken(RequestJson, '$.PostCode').AsValue.AsText;
        POBox := SelectJsonToken(RequestJson, '$.POBox').AsValue.AsText;
        PhysicalAddress := SelectJsonToken(RequestJson, '$.PhysicalAddress').AsValue.AsText;
        NearestLandMark := SelectJsonToken(RequestJson, '$.NearestLandMark').AsValue.AsText;
        CountryCode := SelectJsonToken(RequestJson, '$.CountryCode').AsValue.AsText;
        CountryName := SelectJsonToken(RequestJson, '$.CountryName').AsValue.AsText;


        AboutUs := SelectJsonToken(RequestJson, '$.AboutUs').AsValue.AsText;
        MobilePhoneNumber := SelectJsonToken(RequestJson, '$.MobilePhoneNumber').AsValue.AsText;
        PersonalEmail := SelectJsonToken(RequestJson, '$.Email').AsValue.AsText;
        EmployerName := SelectJsonToken(RequestJson, '$.EmployerName').AsValue.AsText;
        EmploymentStatus := SelectJsonToken(RequestJson, '$.EmploymentStatus').AsValue.AsText;
        TermsOfEmployment := SelectJsonToken(RequestJson, '$.TermsOfEmployment').AsValue.AsText;
        RecruitedByID := SelectJsonToken(RequestJson, '$.RecruitedByID').AsValue.AsText;
        RecruitedByPhone := SelectJsonToken(RequestJson, '$.RecruitedByPhone').AsValue.AsText;
        RecruitedByName := SelectJsonToken(RequestJson, '$.RecruitedByName').AsValue.AsText;
        BankCode := SelectJsonToken(RequestJson, '$.BankCode').AsValue.AsText;
        BankName := SelectJsonToken(RequestJson, '$.BankName').AsValue.AsText;
        BankBranchCode := SelectJsonToken(RequestJson, '$.BankBranchCode').AsValue.AsText;
        BankBranchName := SelectJsonToken(RequestJson, '$.BankBranchName').AsValue.AsText;
        BankAccountNo := SelectJsonToken(RequestJson, '$.BankAccountNo').AsValue.AsText;
        BankAccountName := SelectJsonToken(RequestJson, '$.BankAccountName').AsValue.AsText;
        SwiftCode := SelectJsonToken(RequestJson, '$.SwiftCode').AsValue.AsText;
        PlcInterestTxt := SelectJsonToken(RequestJson, '$.PlcInterest').AsValue.AsText;

        TermsTxt := SelectJsonToken(RequestJson, '$.Terms').AsValue.AsText;

        if PlcInterestTxt <> '' then begin
            EVALUATE(PlcInterest, PlcInterestTxt);
        end;
        if TermsTxt <> '' then begin
            EVALUATE(Terms, TermsTxt);
        end;

        NewApplication := true;

        if PersonalEmail = '' then
            error('Email MUST have a value');

        PortalReg.Reset();
        PortalReg.setrange("E-Mail", PersonalEmail);
        //PortalReg.setrange("No.", ApplicationNo);
        if PortalReg.FindFirst then begin
            NewApplication := false;

        end;

        if NewApplication then
            PortalReg.init;

        Found := true;
        PortalReg."First Name" := FName;
        PortalReg.Surname := SName;
        PortalReg."Middle Name" := ONames;
        PortalReg.Validate(Surname);
        PortalReg."Hide Application" := false;
        PortalReg.status := PortalReg.status::Open;
        PortalReg.validate("First Name");
        PortalReg."Interested in PLC" := PlcInterest;
        PortalReg."Terms Accepted" := Terms;
        PortalReg."ID Type" := PortalReg."ID tYPE"::"National ID";
        if IDType = 'Passport' THEN
            PortalReg."ID Type" := PortalReg."ID tYPE"::Passport;

        PortalReg."ID No." := IDNumber;
        PortalReg."Expiry Date" := PassportExpiryDate;
        PortalReg."Date of Birth" := DateOfBirth;
        if Gender = 'Male' then
            PortalReg.Gender := PortalReg.Gender::Male;
        if Gender = 'Female' then
            PortalReg.Gender := PortalReg.Gender::Female;

        if MaritalStatus = 'Married' then
            PortalReg."Marital Status" := PortalReg."Marital Status"::Married;
        if MaritalStatus = 'Divorced' then
            PortalReg."Marital Status" := PortalReg."Marital Status"::Divorced;
        if MaritalStatus = 'Others' then
            PortalReg."Marital Status" := PortalReg."Marital Status"::Others;
        if MaritalStatus = 'Single' then
            PortalReg."Marital Status" := PortalReg."Marital Status"::Single;
        if MaritalStatus = 'Widowed' then
            PortalReg."Marital Status" := PortalReg."Marital Status"::Widowed;

        PortalReg."Post Code" := PostCode;
        PortalReg.address := POBox;
        PortalReg."Address 2" := PhysicalAddress;
        PortalReg."Nearest Land Mark" := NearestLandMark;
        PortalReg."Country/Region Code" := CountryCode;
        //PortalReg."Country Name" := CountryName;
        PortalReg."Mobile Phone No." := MobilePhoneNumber;
        PortalReg."E-Mail" := PersonalEmail;
        PortalReg."Employer Name" := EmployerName;
        // if EmploymentStatus = 'Employed' then
        //     PortalReg."Employment Status" := PortalReg."Employment Status"::Employed;
        // if EmploymentStatus = 'Self-Employed' then
        //     PortalReg."Employment Status" := PortalReg."Employment Status"::"Self-Employed";
        // if EmploymentStatus = 'Student' then
        //     PortalReg."Employment Status" := PortalReg."Employment Status"::Student;
        // if EmploymentStatus = 'Retired' then
        //     PortalReg."Employment Status" := PortalReg."Employment Status"::Retired;

        if TermsOfEmployment = 'Permanent' then
            PortalReg."Terms of Employment" := PortalReg."Terms of Employment"::Permanent;
        if TermsOfEmployment = 'Casual' then
            PortalReg."Terms of Employment" := PortalReg."Terms of Employment"::Casual;
        if TermsOfEmployment = 'Contract' then
            PortalReg."Terms of Employment" := PortalReg."Terms of Employment"::Contract;

        if RecruitedByType = 'Website' then
            PortalReg."recruited By type" := PortalReg."recruited By type"::Website;
        if RecruitedByType = 'Member' then
            PortalReg."recruited By type" := PortalReg."recruited By type"::Member;

        //PortalReg."About Us" := AboutUs;
        //PortalReg."Recruited By ID" := RecruitedById;
        PortalReg."Recruited By Name" := RecruitedByName;
        //PortalReg."Recruited By Phone" := RecruitedByPhone;
        PortalReg."Bank Code" := BankCode;
        PortalReg."Bank Name" := BankName;
        PortalReg."Branch Code" := BankBranchCode;
        PortalReg."Branch Name" := BankBranchName;
        PortalReg."Bank Account No." := BankAccountNo;
        PortalReg."Bank Name" := BankAccountName;
        PortalReg."Swift Code" := SwiftCode;
        PortalReg."Account Category" := PortalReg."Account Category"::Individual;

        if NewApplication then
            PortalReg.insert(True)
        else
            PortalReg.Modify();

        ApplicationNo := PortalReg."No.";

        //Munya
        if not PortalReg.insert() then
            PortalReg.Modify();

        //Munya
        commit;
        JsonNOKToken := SelectJsonToken(RequestJson, '$.NextOfKin');

        //RequestJson.Get('NextOfKin', JsonNOKToken);
        JsonNOKArrays := JsonNOKToken.AsArray();



        JsonDocumentToken := SelectJsonToken(RequestJson, '$.DocumentUploads');
        //RequestJson.Get('NextOfKin', JsonDocumentToken);
        JsonDocumentArrays := JsonDocumentToken.AsArray();



        //Clear Next of Kin
        NextOfKin.Reset();
        NextOfKin.SetRange("No.", ApplicationNo);
        if NextOfKin.findfirst then
            NextOfKin.deleteall;

        //Clear Nominee
        Nominee.Reset();
        Nominee.SetRange("No.", ApplicationNo);
        if Nominee.findfirst then
            Nominee.deleteall;

        //Clear Uploaded Documents-
        PortalUploads.reset;
        PortalUploads.setrange("No.", ApplicationNo);
        if PortalUploads.findfirst then
            PortalUploads.deleteall;

        foreach JsonTokenLine in JsonNOKArrays do begin
            JsonNOK := JsonTokenLine.AsObject();

            KinName := SelectJsonToken(JsonNOK, '$.name').AsValue.AsTExt();
            KinRelationship := SelectJsonToken(JsonNOK, '$.relationship').AsValue.AsTExt();
            KinContactInfo := SelectJsonToken(JsonNOK, '$.contact_info').AsValue.AsTExt();

            kin_id_number := SelectJsonToken(JsonNOK, '$.id_number').AsValue.AsTExt();
            Kin_allocation := SelectJsonToken(JsonNOK, '$.allocation').AsValue.AsTExt();

            //Insert Next of Kin Details
            NextOfKin.init;
            NextOfKin."No." := ApplicationNo;
            NextOfKin.Name := KinName;
            NextOfKin."ID NO." := kin_id_number;
            NextOfKin."MObile Phone No." := KinContactInfo;
            //NextOfKin.Email := NOKEmail;
            NextOfKin.Relationship := KinRelationship;
            if Kin_allocation <> '' then
                if Evaluate(NextOfKin."%Allocation", Kin_allocation) then;

            NextOfKin.insert(True);


            //Insert Nominee Details
            Nominee.init;
            Nominee."No." := ApplicationNo;
            Nominee.Name := KinName;
            Nominee."ID NO." := kin_id_number;
            Nominee."MObile Phone No." := KinContactInfo;
            //Nominee.Email := NOKEmail;
            Nominee.Relationship := KinRelationship;
            if Kin_allocation <> '' then
                if Evaluate(Nominee."%Allocation", Kin_allocation) then;

            Nominee.insert(True);

            if not Nominee.insert() then
                Nominee.Modify;
            //Munya

        end;



        foreach JsonTokenLine in JsonDocumentArrays do begin
            JsonDocument := JsonTokenLine.AsObject();

            fileID := SelectJsonToken(JsonDocument, '$.fileID').AsValue.AsTExt();
            fieldName := SelectJsonToken(JsonDocument, '$.fieldName').AsValue.AsTExt();
            fileName := SelectJsonToken(JsonDocument, '$.fileName').AsValue.AsTExt();

            fileUrl := SelectJsonToken(JsonDocument, '$.fileUrl').AsValue.AsTExt();
            blobName := SelectJsonToken(JsonDocument, '$.blobName').AsValue.AsTExt();


            PortalUploads.Init;
            PortalUploads.GUID := CreateGuid();
            PortalUploads."No." := ApplicationNo;
            PortalUploads."Document ID" := fieldName;
            PortalUploads."Document Description" := fileName;
            PortalUploads.Date := Today;
            PortalUploads.Time := Time;
            PortalUploads."Member Name" := Members.Name;
            PortalUploads.Type := fileID;
            PortalUploads."Blob Url" := fileUrl;
            PortalUploads."blob Name" := blobName;
            PortalUploads.Status := PortalUploads.Status::Pending;
            PortalUploads.Insert(true);
            //Munya

        end;
        Status := 'SUCCESS';
        ResponseTitle := 'Data Submission Successful';
        ResponseMessage := 'Personal Data Submission Successful';

        // Prepare the JSON response
        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', 'DATA_SUBMISSION');
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);
        JsonResult.WriteTo(Response);
    end;

    procedure SubmitBase64Data(Request: Text) Response: Text;
    var
        Status: Code[50];
        ResponseTitle: Text;
        ResponseMessage: Text;
        MemberImages: Record "Member Images";
        PicBase64: Text;
        FileType: Text;
        JsonResult: JsonObject;
        JsObject_1: JsonObject;
        JsObject_2: JsonObject;
        RequestJson: JsonObject;
        Email: Text;
        PortalReg: Record "Member Registration";
        PortalUploads: Record "Portal Application Documents";
        PortalInit: Record "Portal Registration Attempt";
        DocOutStream: OutStream;
        Base64Convert: Codeunit "Base64 Convert";
        CustomTempBlob: Record CustomTempBlob;

        Ext: text;
    begin
        if not RequestJson.ReadFrom(Request) then
            Error('Invalid JSON Input');

        // Extract File Data from JSON
        FileType := SelectJsonToken(RequestJson, '$.FileType').AsValue.AsText;
        PicBase64 := SelectJsonToken(RequestJson, '$.FileContent').AsValue.AsText;
        Email := SelectJsonToken(RequestJson, '$.Email').AsValue.AsText;
        Ext := SelectJsonToken(RequestJson, '$.Ext').AsValue.AsText;


        PortalReg.reset;
        PortalReg.setrange("E-mail", Email);
        if PortalReg.findfirst then begin

            if FileType = 'Document' then begin

                PortalUploads.Init;
                PortalUploads.GUID := Createguid;
                PortalUploads."No." := PortalReg."No.";
                //PortalUploads."Document ID" := format(DocumentID);
                PortalUploads."Document Description" := FileType;


                PortalUploads.Extension := Ext;

                PortalUploads.calcfields(Document);
                //Create empty OutStream for our logo blob
                PortalUploads.Document.CreateOutStream(DocOutStream);

                //Directly convert the incoming base64 string into the OutStream
                Base64Convert.FromBase64(PicBase64, DocOutStream);
                PortalUploads.Insert(true);

            end
            else if FileType = 'Picture' then begin

                PortalReg.calcfields(Picture);
                //Create empty OutStream for our logo blob
                PortalReg.Picture.CreateOutStream(DocOutStream);

                //Directly convert the incoming base64 string into the OutStream
                Base64Convert.FromBase64(PicBase64, DocOutStream);
                PortalReg.modify;
            end
            else if FileType = 'Signature' then begin

                PortalReg.calcfields(Signature);
                //Create empty OutStream for our logo blob
                PortalReg.Signature.CreateOutStream(DocOutStream);

                //Directly convert the incoming base64 string into the OutStream
                Base64Convert.FromBase64(PicBase64, DocOutStream);
                PortalReg.modify;
            end;

        end;

        Status := 'SUCCESS';
        ResponseTitle := 'File Submission Successful';
        ResponseMessage := 'Document Submitted Successfully';

        // Prepare the JSON response
        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', 'FILE_SUBMISSION');
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);
        JsonResult.WriteTo(Response);
    end;








}
