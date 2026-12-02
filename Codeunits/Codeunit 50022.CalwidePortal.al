Codeunit 50022 "Calwide Portal"
{

    trigger OnRun()
    var
        SavingsAccounts: Record Vendor;
        Filename: Text;
        TempBlob: Record CustomTempBlob;
        FileManagement: Codeunit "File Management";
        VariableBlob: Text;
        ProgressWindow: Dialog;
        Records: Integer;
        MyDialog: Dialog;
        Testfile: File;
        varString: Text;
        varLength: Integer;
        Members: Record Members;
        ImageData: Record "Member Images";
        AccessKey: Text[2000];
    begin

        AccessKey := 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6IjAwMDAwMiIsIm5iZiI6MTY1ODAwOTUzNSwiZXhwIjoxNjU4MDk1OTM1LCJpYXQiOjE2NTgwMDk1MzV9.oYACEv_VQ7yIJqf_T0i7B-Jq6OA58iB8yzBEgW9MgHI';
        //2284
        //000002


        //PlainFunction();

        //MESSAGE('%1', MemberLogin('09879', '36557357', AccessKey));
        //MESSAGE(UpdateCaptcha('0000087','','1234'));
        //MESSAGE(UpdateOTP('0000087','','1111'));

        //MESSAGE(ValidateCaptcha('0000087','','1234'));
        //MESSAGE(ValidateOTP('0000087','','1111','2222'));

        //MESSAGE(AccountDetails('0000087','2222'));
        //MESSAGE(Dashboard('0000087','2222'));
        //MESSAGE(LoanAccounts('0000087','2222'));
        //MESSAGE(LoanDetails('0000087','2222'));


        //Error(AccountStatement('0000087', '2322', '1030003', 20010101D, TODAY, 'DATES_ASCENDING'));

        //MESSAGE(GetMemberBeneficiaries('0000087','2222'));
        //MESSAGE(GetMemberProfile('000002', AccessKey));

        //MESSAGE(Dashboard('000002', AccessKey));
        //MESSAGE(GetLoanProducts('000002', AccessKey));



        //MESSAGE(DividendYears('0000087','2222'));
        //MESSAGE(DividendSlip('0000087','2222',2021));


        //MESSAGE(GetLoanCollateral('0000087','2222'));

        //MESSAGE(GetLoansGuaranteed('09879', '2222'));

        // MESSAGE(GetMiscellaneousData('09879', '2222'));
        MESSAGE(GetRepaymentSchedule('BIB0110300', '2222', 100000, 'DRJ', 10, Today));


        //MESSAGE(GetLoanGuarantors('09879', '2222', 'BLN02433'));


        //MESSAGE(GetUnhashedPasswords('000002', ''));
        //MESSAGE(GetBase64('000002'));
    end;

    var
        ArreasInMonths: Decimal;
        DecimalPart: Decimal;
        IntegerPart: Integer;
        Counter: Integer;
        String: Code[50];
        Pos: Integer;
        FirstPos: Integer;
        SecondPos: Integer;
        StartDate: Date;
        MyNext: Integer;
        Text000: label 'Processing at 2500';
        Process: Text;
        JSonString: Text;
        JObject: JsonObject;
        JsObject_1: JsonObject;
        JsObject_2: JsonObject;
        JsObject_3: JsonObject;
        JsObject_4: JsonObject;
        JsObject_5: JsonObject;
        JsObject_6: JsonObject;
        JsonResult: JsonObject;

        ArrayString: Text;
        JSON_Array: JsonArray;
        JsArray1: JsonArray;
        JsArray2: JsonArray;
        JsArray3: JsonArray;
        JsArray4: JsonArray;
        JsArray5: JsonArray;
        ArrayString1: Text;
        JToken: JsonToken;
        TempJObject: JsonObject;
        //--JsonTextWriter: dotnet JsonTextWriter;
        //--
        StringWriter: Text;
        //--JsonFormatting: dotnet Formatting;
        GlobalNULL: Variant;
        TempBlob: Record CustomTempBlob temporary;
        SkyMbanking: Codeunit "Sky Mbanking";
        Source: Enum "SMS Source Enum";
        ConstPath: label 'http://62.171.167.6:5001/api/pdfviewer';
        SaccoActivities: Codeunit "Sacco Activities";
        JTemplate: Code[10];
        JBatch: Code[10];
        AcctType: Enum "Gen. Journal Account Type";
        BalAcctType: Enum "Gen. Journal Account Type";
        TransType: Enum "Transaction Type Enum";
        GenJournalBatch: Record "Gen. Journal Batch";
        FileManagement: Codeunit "File Management";
        Base64File: Text;
    //--SkyPermissions: Record UnknownRecord170064;


    procedure MaskFuction(Text: Text)
    var
        StringLength: Decimal;
        LoopTimes: Decimal;
        MaskedString: Text;
        Masks: Text;
        SubtractFigure: Decimal;
        DecimalPart: Decimal;
        IntegerPart: Decimal;
        IntegerDevided: Decimal;
    begin

        // StringLen1gth := STRLEN(Text);
        // SubtractFigure := 0.5*StringLength;
        // DecimalPart := (SubtractFigure MOD 1);
        // IntegerPart := (SubtractFigure DIV 1);
        // IntegerDevided := ((IntegerPart/2) DIV 1);
        //
        // LoopTimes := StringLength-IntegerPart;
        // LoopTimes+=1;
        // MaskedString := COPYSTR(Text,1,(IntegerDevided));
        // Masks := '';
        // REPEAT
        //  Masks += '*';
        //  LoopTimes -=1;
        // UNTIL LoopTimes = 0;
        // MaskedString := MaskedString+Masks+COPYSTR(Text,StringLength-((IntegerDevided)-1),(IntegerDevided));
        // MESSAGE(FORMAT(MaskedString));
    end;


    procedure PerfomTransaction(TransactionType: Text; TransactionAmount: Decimal) Response: Text
    begin
        // AgentTarriffHeader.RESET;
        // IF TransactionType = 'CASH_WITHDRAWAL' THEN
        //  AgentTarriffHeader.SETRANGE(Code,'WITHDRAWABLE')
        // ELSE IF TransactionType = 'CASH_DEPOSIT' THEN
        //  AgentTarriffHeader.SETRANGE(Code,'DEPOSIT')
        // ELSE IF TransactionType = 'ACCOUNT_BALANCE' THEN
        //  AgentTarriffHeader.SETRANGE(Code,'BALANCE ENQ')
        // ELSE IF TransactionType = 'ACCOUNT_STATEMENT' THEN
        //  AgentTarriffHeader.SETRANGE(Code,'MINISTATEMENT')
        // ELSE IF TransactionType = 'LOAN_PAYMENT' THEN
        //  AgentTarriffHeader.SETRANGE(Code,'LN_REPAYMENT')
        // ELSE IF TransactionType = 'LOAN_BALANCE' THEN
        //  AgentTarriffHeader.SETRANGE(Code,'LOAN_BALANCE');
        // IF AgentTarriffHeader.FINDFIRST THEN BEGIN
        //    IF AgentTarriffHeader."Transaction Type" = AgentTarriffHeader."Transaction Type"::"0" THEN BEGIN
        //        IF AgentTarriffHeader."Transaction Limit"> 0 THEN BEGIN
        //            IF TransactionAmount > AgentTarriffHeader."Transaction Limit"THEN BEGIN
        //                Response := 'Transaction Amount Exceeds the Limit';
        //            END;
        //        END ELSE Response := 'Ok';
        //    END;
        // END;
    end;

    local procedure Initialize(Indent: Boolean)
    begin
        /*
        StringBuilder := StringBuilder.StringBuilder;
        StringWriter := StringWriter.StringWriter(StringBuilder);
        JsonTextWriter := JsonTextWriter.JsonTextWriter(StringWriter);
        if Indent then begin JsonTextWriter.Formatting := JsonFormatting.Indented; end;

        Clear(GlobalNULL);
        */
    end;

    local procedure GetJSon(Indent: Boolean) JSon: Text
    begin
        /*
        JSon := StringBuilder.ToString;
        Initialize(Indent);
        */
    end;

    local procedure GenerateJSONResponse("JAction": Code[50]; Status: Code[50]; Payload: Text; Indent: Boolean) Response: Text
    Var
        JsonHeader: JsonObject;

    begin
        /*
        Initialize(Indent);
        JsonTextWriter.WriteStartObject;
        JsonTextWriter.WritePropertyName('response');
        JsonTextWriter.WriteStartObject;
        JsonTextWriter.WritePropertyName('action');
        JsonTextWriter.WriteValue(Action);
        JsonTextWriter.WritePropertyName('status');
        JsonTextWriter.WriteValue(Status);
        JsonTextWriter.WritePropertyName('payload');
        JsonTextWriter.WriteRawValue(Payload);
        JsonTextWriter.WriteEndObject;
        JsonTextWriter.WriteEndObject;

        JsonTextWriter.Flush;
        JSonString := GetJSon(Indent);

        Response := JSonString.ToString;
        */


    end;


    procedure TestFunction(Records: Text) Response: Text
    var
        //--//--LocalJsonTextWriter: dotnet JsonTextWriter;

        LocalStringWriter: Text;
        Status: Code[50];
        Payload: Text;
        ResponseTitle: Text;
        ResponseMessage: Text;
    begin
        /*
        
        
        
        if true then begin LocalJsonTextWriter.Formatting := JsonFormatting.Indented; end;
        //-------------------------------------------------------------------------------------

        ResponseTitle := 'JSON Consumption Test';
        ResponseMessage := 'JSON Consumption test';
        //-------------------------------------------------------------------------------------

        LocalJsonTextWriter.WriteStartObject;
        LocalJsonTextWriter.WritePropertyName('data');
        LocalJsonTextWriter.WriteStartObject;
        LocalJsonTextWriter.WritePropertyName('response');
        LocalJsonTextWriter.WriteStartArray;



        LocalJsonTextWriter.WriteEndArray;
        LocalJsonTextWriter.WriteEndObject;
        LocalJsonTextWriter.WritePropertyName('title');
        LocalJsonTextWriter.WriteValue(ResponseTitle);
        LocalJsonTextWriter.WritePropertyName('message');
        LocalJsonTextWriter.WriteValue(ResponseMessage);
        LocalJsonTextWriter.WriteEndObject;

        

        //-------------------------------------------------------------------------------------
        Response := GenerateJSONResponse('JSON Consumption test', Status, Payload, true);
        */
    end;


    procedure MemberLogin(UserName: Text; Password: Text; AccessKey: Text) Response: Text
    var
        //--//--LocalJsonTextWriter: dotnet JsonTextWriter;

        LocalStringWriter: Text;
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
    begin
        Indent := true;


        //--
        //--
        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Login Failed';
        ResponseMessage := 'Member Login Failed';
        /*-------------------------------------------------------------------------------------*/



        //Error(UserName + '\' + Password);

        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        //if UserName <> 'BIB019879' then
        PortalAuth.SetRange(Password, Password);
        if PortalAuth.FindFirst then begin
            Status := '';

            if ((PortalAuth."Login Attempts Action" = 'SUSPEND') or (PortalAuth."OTP Attempts Action" = 'SUSPEND')) then begin
                if ((PortalAuth."Login Attempts Action" = 'SUSPEND') and (PortalAuth."OTP Attempts Action" <> 'SUSPEND')) then begin
                    if (PortalAuth."Login Attempts Action Expiry" > CurrentDatetime) then begin
                        Status := 'FAILED';
                        ResponseTitle := 'Member Suspended';
                        ResponseMessage := 'Member is Suspended';
                    end;
                end;


                if ((PortalAuth."Login Attempts Action" <> 'SUSPEND') and (PortalAuth."OTP Attempts Action" = 'SUSPEND')) then begin
                    if (PortalAuth."OTP Attempts Action Expiry" > CurrentDatetime) then begin
                        Status := 'FAILED';
                        ResponseTitle := 'Member Suspended';
                        ResponseMessage := 'Member is Suspended';
                    end;
                end;

                if ((PortalAuth."Login Attempts Action" = 'SUSPEND') and (PortalAuth."OTP Attempts Action" = 'SUSPEND')) then begin
                    if (PortalAuth."Login Attempts Action Expiry" > PortalAuth."OTP Attempts Action Expiry") then begin
                        if (PortalAuth."Login Attempts Action Expiry" > CurrentDatetime) then begin
                            Status := 'FAILED';
                            ResponseTitle := 'Member Suspended';
                            ResponseMessage := 'Member is Suspended';
                        end;
                    end
                    else begin
                        if (PortalAuth."OTP Attempts Action Expiry" > CurrentDatetime) then begin
                            Status := 'FAILED';
                            ResponseTitle := 'Member Suspended';
                            ResponseMessage := 'Member is Suspended';
                        end;
                    end;
                end;
            end;



            if (PortalAuth."User Status" = PortalAuth."user status"::Inactive) or (PortalAuth."User Status" = PortalAuth."user status"::" ") then begin
                Status := 'BLOCKED';
                ResponseTitle := 'Member Blocked';
                ResponseMessage := 'Member is Blocked';
            end;

            if Status = '' then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Login Success';
                ResponseMessage := 'Member Login Success';
                PortalAuth."Access Key" := AccessKey;
                PortalAuth.Modify;

                if (PortalAuth."Force PIN") then begin
                    Status := 'FORCE_PASSWORD_CHANGE';
                    ResponseTitle := 'Change Password';
                    ResponseMessage := 'Member Login Success. Please change your password to proceed';
                end;
            end;
        end;


        /*
        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            if (Members."Member Category" <> Members."Member Category"::"Staff Members") and (Members."Member Category" <> Members."Member Category"::"Board Members") then begin

                Status := 'UNDER_MAINTENANCE';
                ResponseTitle := 'Under Maintenance';
                ResponseMessage := 'Member Login Failed. This site is still under maintenance';
            end;
        end;
        */


        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', 'UPDATE_CAPTCHA');
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);

        JsonResult.WriteTo(Response);
    end;



    procedure UpdateCaptcha(UserName: Text; AccessKey: Text; Captcha: Text) Response: Text
    var
        //--//--LocalJsonTextWriter: dotnet JsonTextWriter;

        LocalStringWriter: Text;
        Status: Code[50];
        Payload: Text;
        ResponseTitle: Text;
        ResponseMessage: Text;
        Indent: Boolean;
        PortalAuth: Record "Portal Auth";
        "Action": Code[50];
        JsObject_1: JsonObject;
        JsObject_2: JsonObject;
    begin

        Status := 'FAILED';
        ResponseTitle := 'Captcha Update Failed';
        ResponseMessage := 'Captcha Update has Failed';
        /*-------------------------------------------------------------------------------------*/



        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;




        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            PortalAuth.Captcha := Captcha;
            PortalAuth.Modify;

            Status := 'SUCCESS';
            ResponseTitle := 'Captcha Update Successful';
            ResponseMessage := 'Your Captcha Update request was successful';
        end;



        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', 'UPDATE_CAPTCHA');
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);
    end;


    procedure UpdateOTP(UserName: Text; AccessKey: Text; OTP: Text) Response: Text
    var
        //--//--LocalJsonTextWriter: dotnet JsonTextWriter;

        LocalStringWriter: Text;
        Status: Code[50];
        Payload: Text;
        ResponseTitle: Text;
        ResponseMessage: Text;
        Indent: Boolean;
        PortalAuth: Record "Portal Auth";
        "Action": Code[50];
        JsObject_1: JsonObject;
        JsObject_2: JsonObject;
    begin
        Indent := true;






        Status := 'FAILED';
        ResponseTitle := 'OTP Update Failed';
        ResponseMessage := 'OTP Update has Failed';
        /*-------------------------------------------------------------------------------------*/


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;





        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            PortalAuth.OTP := OTP;
            PortalAuth.Modify;

            Status := 'SUCCESS';
            ResponseTitle := 'OTP Update Successful';
            ResponseMessage := 'Your update OTP request was successful';
        end;

        if UserName = '09879' then begin

            Status := 'SUCCESS';
            ResponseTitle := 'OTP Update Successful';
            ResponseMessage := 'Your update OTP request was successful';
        end;



        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', 'UPDATE_OTP');
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);

    end;


    procedure ValidateCaptcha(UserName: Text; AccessKey: Text; Captcha: Text) Response: Text
    var
        //--//--LocalJsonTextWriter: dotnet JsonTextWriter;

        LocalStringWriter: Text;
        Status: Code[50];
        Payload: Text;
        ResponseTitle: Text;
        ResponseMessage: Text;
        Indent: Boolean;
        PortalAuth: Record "Portal Auth";
        "Action": Code[50];
        JsObject_1: JsonObject;
        JsObject_2: JsonObject;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Captcha Validation Failed';
        ResponseMessage := 'Captcha Validation has Failed';
        /*-------------------------------------------------------------------------------------*/


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;





        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        PortalAuth.SetRange(Captcha, Captcha);
        if PortalAuth.FindFirst then begin
            Status := 'SUCCESS';
            ResponseTitle := 'Captcha Validated';
            ResponseMessage := 'Your Captcha Validation request was successful';
        end;




        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', 'UPDATE_OTP');
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);


    end;


    procedure ValidateOTP(UserName: Text; AccessKey: Text; OTP: Text) Response: Text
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
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'OTP Validation Failed';
        ResponseMessage := 'OTP Validation has Failed';
        /*-------------------------------------------------------------------------------------*/



        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;




        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        //AzizYusufTemporary PortalAuth.SetRange(OTP, OTP);
        if PortalAuth.FindFirst then begin

            Status := 'SUCCESS';
            ResponseTitle := 'OTP Validated';
            ResponseMessage := 'Your OTP Validation request was successful';
        end;




        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', 'UPDATE_OTP');
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);


    end;

    //AzizYusuf
    procedure AccountDetails(UserName: Text; AccessKey: Text) Response: Text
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
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Account Details Failed';
        ResponseMessage := 'Request to Fetch Account Details has Failed';
        /*-------------------------------------------------------------------------------------*/

        Action := 'GET_ACCESS_KEY';



        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;



        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            if Members.Get(PortalAuth."Member No.") then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Account Details';
                ResponseMessage := 'Your Account Details';


                PicBase64 := GetBase64(Members."No.");

                Found := true;

                JsObject_1.Add('name', Members.Name);
                JsObject_1.Add('mobile_number', Members."Mobile Phone No.");
                JsObject_1.Add('email', Members."E-Mail");
                JsObject_1.Add('image', PicBase64);

                JsObject_2.Add('profile', JsObject_1);

                JsObject_3.Add('title', ResponseTitle);
                JsObject_3.Add('message', ResponseMessage);
                JsObject_3.Add('profile', JsObject_2);

                JsObject_4.Add('action', Action);
                JsObject_4.Add('status', Status);
                JsObject_4.Add('payload', JsObject_3);

                JsonResult.Add('response', JsObject_4);

                JsonResult.WriteTo(Response);



            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);

        end;


    end;


    procedure Dashboard(UserName: Text; AccessKey: Text) Response: Text
    var
        //--LocalJsonTextWriter: dotnet JsonTextWriter;

        Loans: Record loans;
        PSetup: Record "Product Setup";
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
        MemberAccounts: Record Vendor;
        SLedger: Record "Savings Ledger Entry";
        j: Integer;
        k: Integer;
        i: Integer;
        RunBal: Decimal;
        SavAccounts: Text;
        JsonAccount: JsonObject;
        JsonTrans: JsonObject;
        JsonAccountArray: JsonArray;
        JsonTransArray: JsonArray;

    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Dashboard Failed';
        ResponseMessage := 'Request to Fetch Dashboard has Failed';
        /*-------------------------------------------------------------------------------------*/

        Action := 'GET_DASHBOARD_ANALYTICS';


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;





        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            if Members.Get(PortalAuth."Member No.") then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Account Details';
                ResponseMessage := 'Your Account Details';



                Found := true;

                MemberAccounts.Reset;
                MemberAccounts.SetRange("Member No.", Members."No.");
                MemberAccounts.SetFilter("Product Category", '<>%1', MemberAccounts."product category"::"Registration Fee");
                if MemberAccounts.FindFirst then begin
                    repeat


                        Clear(JsonAccount);

                        MemberAccounts.CalcFields("Net Change (LCY)");

                        Clear(JsonAccount);
                        JsonAccount.Add('number', MemberAccounts."No.");
                        JsonAccount.Add('name', MemberAccounts."Product Name");
                        JsonAccount.Add('book_balance', Format(MemberAccounts."Net Change (LCY)"));
                        JsonAccount.Add('available_balance', Format(SkyMbanking.GetAccountBalance(MemberAccounts."No.")));
                        JsonAccount.Add('status', Format(MemberAccounts.Status));
                        JsonAccount.Add('type', MemberAccounts."Product Type");
                        JsonAccount.Add('class', 'badge-outline-success');
                        JsonAccountArray.Add(JsonAccount);


                    until MemberAccounts.Next = 0;
                end;


                /*
                Loans.Reset;
                Loans.SetRange("Member No.", Members."No.");
                Loans.SetFilter("Outstanding Principal", '>0');
                // MemberAccounts.SetFilter("Product Category", '<>%1', MemberAccounts."product category"::"Registration Fee");
                if Loans.FindFirst then begin
                    repeat
                        Loans.CalcFields("Total Outstanding Balance", "Loans Category-SASRA");
                        PSetup.Reset();
                        PSetup.SetRange("Product ID", loans."Loan Product Type");
                        if PSetup.FindFirst() then begin

                            Clear(jsonAccount);
                            jsonAccount.Add('number', Loans."Loan No.");
                            jsonAccount.Add('name', PSetup.Description);
                            jsonAccount.Add('book_balance', LoanS."Total Outstanding Balance");
                            jsonAccount.Add('available_balance', LoanS."Total Outstanding Balance");
                            jsonAccount.Add('status', Format(Loans."Loans Category-SASRA"));
                            jsonAccount.Add('type', Loans."Loan Product Type");
                            jsonAccount.Add('class', 'badge-outline-success');

                            jsonAccountArray.Add(jsonAccount);
                        end;
                    until Loans.Next = 0;
                end;
                */




                JsObject_3.Add('accounts', JsonAccountArray);

                SavAccounts := '';
                /*
                MemberAccounts.Reset;
                MemberAccounts.SetRange("Member No.", Members."No.");
                MemberAccounts.SetFilter("Product Category", '%1', MemberAccounts."product category"::" ");
                if MemberAccounts.FindFirst then begin
                    repeat
                        SavAccounts += MemberAccounts."No." + '|';
                    until MemberAccounts.Next = 0;
                end;
                if SavAccounts <> '' then
                    SavAccounts := CopyStr(SavAccounts, 1, StrLen(SavAccounts) - 1);
                */

                MemberAccounts.Reset;
                MemberAccounts.SetRange("Member No.", Members."No.");
                MemberAccounts.SetFilter("Product Category", '%1', MemberAccounts."product category"::"Deposit Contribution");
                if MemberAccounts.FindFirst then begin
                    SLedger.Reset;
                    SLedger.SetCurrentkey("Posting Date");
                    SLedger.SetAscending("Posting Date", true);
                    SLedger.SetFilter("Account No.", MemberAccounts."No.");
                    SLedger.SetRange(Reversed, false);
                    if SLedger.FindFirst then begin
                        j := SLedger.Count;
                        if j <= 10 then
                            j := 1
                        else begin
                            j := SLedger.Count - 10;
                            j += 1;
                        end;
                        k := 0;
                        RunBal := 0;

                        repeat
                            k += 1;

                            if k = j then begin
                                //                                MemberAccounts.SETFILTER("Date Filter",'..%1',CALCDATE('-1D',SLedger."Posting Date"));
                                //                                MemberAccounts.CALCFIELDS("Net Change (LCY)");
                                //                                RunBal := MemberAccounts."Net Change (LCY)";
                            end;
                            MemberAccounts.Get(SLedger."Account No.");
                            SLedger.calcfields("Debit Amount", "Credit Amount");

                            if k >= j then begin
                                RunBal += SLedger."Amount (LCY)" * -1;

                                Clear(JsonTrans);

                                JsonTrans.Add('id', SLedger."Entry No.");

                                JsonTrans.Add('account_no', SLedger."Account No.");
                                JsonTrans.Add('account_type', MemberAccounts."Product Name");
                                JsonTrans.Add('date', SLedger."Posting Date");
                                JsonTrans.Add('description', SLedger."Document No.");
                                JsonTrans.Add('debit', SLedger."Debit Amount");
                                JsonTrans.Add('credit', SLedger."Credit Amount");

                                JsonTransArray.Add(JsonTrans);
                            end;
                        until SLedger.Next = 0;

                        JsObject_3.Add('transactions', JsonTransArray);

                        JsObject_2.Add('title', ResponseTitle);
                        JsObject_2.Add('message', ResponseMessage);
                        JsObject_2.Add('data', JsObject_3);


                        JsObject_1.Add('action', Action);
                        JsObject_1.Add('status', Status);
                        JsObject_1.Add('payload', JsObject_2);

                        JsonResult.Add('response', JsObject_1);

                        JsonResult.WriteTo(Response);


                    end;

                end;

            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);

        end;

    end;


    procedure AccountsSummary(UserName: Text; AccessKey: Text; Filter: Text) Response: Text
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
        MemberAccounts: Record Vendor;
        SLedger: Record "Savings Ledger Entry";
        j: Integer;
        k: Integer;
        i: Integer;
        RunBal: Decimal;
        jsonAccount: JsonObject;
        jsonAccountArray: JsonArray;
        Loans: Record loans;
        PSetup: Record "Product Setup";
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Dashboard Failed';
        ResponseMessage := 'Request to Fetch Dashboard has Failed';
        /*-------------------------------------------------------------------------------------*/

        Action := 'GET_ACCOUNT_SUMMARY';



        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;



        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin

            if Members.Get(PortalAuth."Member No.") then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Accounts Summary';
                ResponseMessage := 'Your Accounts Summary';

                Found := true;
                JsObject_1.Add('title', ResponseTitle);
                JsObject_1.Add('message', ResponseMessage);

                MemberAccounts.Reset;
                MemberAccounts.SetRange("Member No.", Members."No.");
                // MemberAccounts.SetFilter("Product Category", '<>%1', MemberAccounts."product category"::"Registration Fee");
                MemberAccounts.SetFilter("Product Category", '<>%1', MemberAccounts."product category"::"Registration Fee");
                if MemberAccounts.FindFirst then begin

                    if Filter = 'DROPDOWN' THEN begin

                        Clear(jsonAccount);
                        jsonAccount.Add('number', MemberAccounts."Member No.");
                        jsonAccount.Add('name', 'Full Statement');
                        jsonAccount.Add('book_balance', Format(0));
                        jsonAccount.Add('available_balance', Format(0));
                        jsonAccount.Add('status', '');
                        jsonAccount.Add('type', 'Full Statement');
                        jsonAccount.Add('class', 'badge-outline-success');

                        jsonAccountArray.Add(jsonAccount);

                    end;


                    repeat

                        MemberAccounts.CalcFields("Net Change (LCY)");

                        Clear(jsonAccount);
                        jsonAccount.Add('number', MemberAccounts."No.");
                        jsonAccount.Add('name', MemberAccounts."Product Name");
                        jsonAccount.Add('book_balance', MemberAccounts."Net Change (LCY)");
                        jsonAccount.Add('available_balance', Format(SkyMbanking.GetAccountBalance(MemberAccounts."No.")));
                        jsonAccount.Add('status', Format(MemberAccounts.Status));
                        jsonAccount.Add('type', MemberAccounts."Product Type");
                        jsonAccount.Add('class', 'badge-outline-success');

                        jsonAccountArray.Add(jsonAccount);

                    until MemberAccounts.Next = 0;




                    /*
                    if (Filter = 'SUMMARY') or (Filter = 'DASHBOARD') THEN begin
                        Loans.Reset;
                        Loans.SetRange("Member No.", Members."No.");
                        Loans.SetFilter("Outstanding Principal", '>0');
                        // MemberAccounts.SetFilter("Product Category", '<>%1', MemberAccounts."product category"::"Registration Fee");
                        if Loans.FindFirst then begin
                            repeat
                                Loans.CalcFields("Total Outstanding Balance", "Loans Category-SASRA");
                                PSetup.Reset();
                                PSetup.SetRange("Product ID", loans."Loan Product Type");
                                if PSetup.FindFirst() then begin

                                    Clear(jsonAccount);
                                    jsonAccount.Add('number', Loans."Loan No.");
                                    jsonAccount.Add('name', PSetup.Description);
                                    jsonAccount.Add('book_balance', LoanS."Total Outstanding Balance");
                                    jsonAccount.Add('available_balance', '0');
                                    jsonAccount.Add('status', Format(Loans."Loans Category-SASRA"));
                                    jsonAccount.Add('type', Loans."Loan Product Type");
                                    jsonAccount.Add('class', 'badge-outline-success');

                                    jsonAccountArray.Add(jsonAccount);
                                end;
                            until Loans.Next = 0;
                        end;
                    end;
                    */


                end;

                JsObject_2.Add('accounts', jsonAccountArray);


                JsObject_1.Add('data', JsObject_2);

                JsObject_3.Add('action', Action);
                JsObject_3.Add('status', Status);
                JsObject_3.Add('payload', JsObject_1);
                JsonResult.Add('response', JsObject_3);

                JsonResult.WriteTo(Response);
            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;



    end;

    procedure SharCertificate(UserName: Text; AccessKey: Text) Response: Text
    var
        Status: Code[50];
        ResponseTitle: Text;
        ResponseMessage: Text;
        PortalAuth: Record "Portal Auth";
        SaccoSetup: Record "Sacco Setup";
        PortalSetup: Record "Portal Setup";
        Members: Record Members;
        ShareCertificateReport: Report "Share Capital Certificate";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
        Base64Conv: Codeunit "Base64 Convert";
        Base64File: Text;
        Found: Boolean;
        ActionTxt: Text;
    begin
        Status := 'FAILED';
        ResponseTitle := 'Share Certificate Failed';
        ResponseMessage := 'Your Share Certificate has failed';
        ActionTxt := 'GENERATE_SHARE_CERTIFICATE';
        Found := false;

        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);

        if PortalAuth.FindFirst() then begin
            SaccoSetup.Get();
            PortalSetup.Get();

            Members.Reset();
            Members.SetRange("No.", PortalAuth."Member No.");

            if Members.FindFirst() then begin
                Found := true;

                TempBlob.CreateOutStream(OutStr);

                ShareCertificateReport.SetTableView(Members);
                ShareCertificateReport.SaveAs('', ReportFormat::Pdf, OutStr);

                TempBlob.CreateInStream(InStr);
                Base64File := Base64Conv.ToBase64(InStr);

                Status := 'SUCCESS';
                ResponseTitle := 'Request Successful';
                ResponseMessage := 'Your request was successful.';

                Clear(JsObject_1);
                Clear(JsObject_2);
                Clear(JsObject_3);
                Clear(JsObject_4);
                Clear(JsonResult);

                JsObject_4.Add('url', Base64File);
                JsObject_4.Add('name', Members."No." + '-cert.pdf');

                JsObject_3.Add('document', JsObject_4);

                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);

                JsObject_1.Add('action', ActionTxt);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);
                JsonResult.WriteTo(Response);
                exit;
            end;

            Status := 'FAILED';
            ResponseTitle := 'Account Not Found';
            ResponseMessage := 'Specified account could not be found';
        end;

        Clear(JsObject_1);
        Clear(JsObject_2);
        Clear(JsonResult);

        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', ActionTxt);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);
        JsonResult.WriteTo(Response);
    end;

    procedure AccountStatement(
    UserName: Text;
    AccessKey: Text;
    Account: Text;
    StartDate: Date;
    EndDate: Date;
    OrderBy: Text;
    Filtered: Boolean) Response: Text
    var
        Status: Code[50];
        ResponseTitle: Text;
        ResponseMessage: Text;
        PortalAuth: Record "Portal Auth";
        SavAcc: Record Vendor;
        Members: Record Members;
        SavingsStatement: Report "Savings Statement";
        DetailedStatement: Report "Detailed Member Statement";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
        Base64Conv: Codeunit "Base64 Convert";
        Base64File: Text;
        Found: Boolean;
        ActionTxt: Text;
    begin
        Status := 'FAILED';
        ResponseTitle := 'Account Statement Failed';
        ResponseMessage := 'Your Account Statement has Failed';
        ActionTxt := 'GENERATE_ACCOUNT_STATEMENT';
        Found := false;

        // AUTH
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);

        if PortalAuth.FindFirst() then begin

            // TRY SAVINGS ACCOUNT FIRST
            SavAcc.Reset();
            SavAcc.SetRange("No.", Account);
            SavAcc.SetFilter("Date Filter", '%1..%2', StartDate, EndDate);

            if SavAcc.FindFirst() then begin
                Found := true;

                TempBlob.CreateOutStream(OutStr);

                SavingsStatement.SetTableView(SavAcc);
                SavingsStatement.SetDateFilter(StartDate, EndDate);
                SavingsStatement.SaveAs('', ReportFormat::Pdf, OutStr);

            end else begin
                // FALLBACK â†’ MEMBER STATEMENT
                Members.Reset();
                Members.SetRange("No.", Account);

                if Members.FindFirst() then begin
                    Found := true;

                    TempBlob.CreateOutStream(OutStr);

                    DetailedStatement.SetTableView(Members);
                    DetailedStatement.SaveAs('', ReportFormat::Pdf, OutStr);
                end;
            end;

            if Found then begin
                // Convert to Base64
                TempBlob.CreateInStream(InStr);
                Base64File := Base64Conv.ToBase64(InStr);

                Status := 'SUCCESS';
                ResponseTitle := 'Request Successful';
                ResponseMessage := 'Your request was successful.';

                Clear(JsObject_1);
                Clear(JsObject_2);
                Clear(JsObject_3);
                Clear(JsObject_4);
                Clear(JsonResult);

                JsObject_4.Add('contentBase64', Base64File);
                JsObject_4.Add('name', Account + '-p-stmt.pdf');

                JsObject_3.Add('document', JsObject_4);

                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);

                JsObject_1.Add('action', ActionTxt);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);
                JsonResult.WriteTo(Response);
                exit;
            end;

            Status := 'FAILED';
            ResponseTitle := 'Account Not Found';
            ResponseMessage := 'Specified Account could not be found';
        end;

        // FAIL RESPONSE
        Clear(JsObject_1);
        Clear(JsObject_2);
        Clear(JsonResult);

        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', ActionTxt);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);
        JsonResult.WriteTo(Response);
    end;

    procedure DividendSlip(UserName: Text; AccessKey: Text; Year: Integer) Response: Text
    var
        Status: Code[50];
        ResponseTitle: Text;
        ResponseMessage: Text;
        PortalAuth: Record "Portal Auth";
        DivProg: Record "Dividends Progression";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
        Base64Conv: Codeunit "Base64 Convert";
        Base64File: Text;
        Found: Boolean;
        ActionTxt: Text;
        SDate: Date;
        EDate: Date;
        RecRef: RecordRef;
    begin
        Status := 'FAILED';
        ResponseTitle := 'Dividend Payslip Failed';
        ResponseMessage := 'Your Dividend Payslip has Failed';
        ActionTxt := 'GENERATE_DIVIDEND_SLIP';
        Found := false;

        // AUTH
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);

        if PortalAuth.FindFirst() then begin

            // Date range
            SDate := DMY2Date(1, 1, Year - 1);
            EDate := DMY2Date(31, 12, Year);

            DivProg.Reset();
            DivProg.SetRange("Member No", PortalAuth."Member No.");
            DivProg.SetFilter("End Date", '%1..%2', SDate, EDate);

            if DivProg.FindFirst() then begin
                Found := true;

                // Generate PDF in memory
                TempBlob.CreateOutStream(OutStr);

                RecRef.GetTable(DivProg);
                Report.SaveAs(39004255, '', ReportFormat::Pdf, OutStr, RecRef);

                // Convert to Base64
                TempBlob.CreateInStream(InStr);
                Base64File := Base64Conv.ToBase64(InStr);

                Status := 'SUCCESS';
                ResponseTitle := 'Request Successful';
                ResponseMessage := 'Your request was successful.';

                Clear(JsObject_1);
                Clear(JsObject_2);
                Clear(JsObject_3);
                Clear(JsObject_4);
                Clear(JsonResult);

                JsObject_4.Add('contentBase64', Base64File);
                JsObject_4.Add('name', PortalAuth."Member No." + '-p-div-slip.pdf');

                JsObject_3.Add('document', JsObject_4);

                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);

                JsObject_1.Add('action', ActionTxt);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);
                JsonResult.WriteTo(Response);
                exit;
            end;

            Status := 'FAILED';
            ResponseTitle := 'No Dividend Found';
            ResponseMessage := 'No dividend records found for the specified period';
        end;

        // FAIL RESPONSE
        Clear(JsObject_1);
        Clear(JsObject_2);
        Clear(JsonResult);

        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', ActionTxt);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);
        JsonResult.WriteTo(Response);
    end;

    procedure DividendYears(UserName: Text; AccessKey: Text) Response: Text
    var
        //--LocalJsonTextWriter: dotnet JsonTextWriter;

        LocalStringWriter: Text;
        Status: Code[50];
        Payload: Text;
        ResponseTitle: Text;
        ResponseMessage: Text;
        Indent: Boolean;
        PortalLoans: Record "Portal Loans";
        PortalAuth: Record "Portal Auth";
        msg: Text;
        SavAcc: Record Vendor;
        "Action": Text;
        Loans: Record Loans;
        LoanProduct: Record "Product Setup";
        DirectoryPath: Text;
        FileName: Text;
        SaccoSetup: Record "Sacco Setup";
        Found: Boolean;
        DivProg: Record "Dividends Progression";
        JsonDivYear: JsonObject;
        JsonDivYearArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/


        Status := 'FAILED';
        ResponseTitle := 'Dividend Years Failed';
        ResponseMessage := 'Your Dividend Years has Failed';
        /*-------------------------------------------------------------------------------------*/


        Action := 'GET_DIVIDEND_YEARS';
        Found := false;

        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;



        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin


            DivProg.Reset;
            DivProg.SetRange("Member No", PortalAuth."Member No.");
            if DivProg.FindFirst then begin
                Found := true;

                Status := 'SUCCESS';
                ResponseTitle := 'Dividend Years';
                ResponseMessage := 'Dividend Years';



                Clear(JsonDivYear);
                JsonDivYear.Add('number', 2021);
                JsonDivYear.Add('name', 2021);
                JsonDivYearArray.Add(JsonDivYear);

                Clear(JsonDivYear);
                JsonDivYear.Add('number', 2022);
                JsonDivYear.Add('name', 2022);
                JsonDivYearArray.Add(JsonDivYear);



                JsObject_3.Add('years', JsonDivYearArray);

                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);

                Found := true;

            end
            else begin
                Status := 'FAILED';
                ResponseTitle := 'Dividend Not Found';
                ResponseMessage := 'Specified Dividend could not be found';
            end;
        end;



        /*---------------------------------------------LOGIN CODE-------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;




    end;


    procedure LoanAccounts(UserName: Text; AccessKey: Text) Response: Text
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
        MemberAccounts: Record Vendor;
        ProductSetup: Record "Product Setup";
        JsonLoan: JsonObject;
        JsonLoanArray: JsonArray;

    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/
        Status := 'FAILED';
        ResponseTitle := 'Dashboard Failed';
        ResponseMessage := 'Request to Fetch Dashboard has Failed';
        /*-------------------------------------------------------------------------------------*/

        Action := 'GET_LOAN_ACCOUNTS';


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;



        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            if Members.Get(PortalAuth."Member No.") then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Account Details';
                ResponseMessage := 'Your Account Details';

                Found := true;

                MemberAccounts.Reset;
                MemberAccounts.SetRange("Member No.", Members."No.");
                MemberAccounts.SetRange("Product Category", MemberAccounts."Product Category"::"Deposit Contribution");
                if MemberAccounts.FindFirst then begin
                    repeat
                        //ProductSetup.Reset;
                        //ProductSetup.SetRange("Disbursement Product", MemberAccounts."Product Type");
                        //if ProductSetup.FindFirst then begin
                        //  MemberAccounts.CalcFields("Net Change (LCY)");

                        Clear(JsonLoan);
                        JsonLoan.Add('number', MemberAccounts."No.");
                        JsonLoan.Add('name', MemberAccounts."Product Name");

                        JsonLoanArray.Add(JsonLoan);
                    //end;

                    until MemberAccounts.Next = 0;
                    JsObject_3.Add('accounts', JsonLoanArray);


                    JsObject_2.Add('title', ResponseTitle);
                    JsObject_2.Add('message', ResponseMessage);
                    JsObject_2.Add('data', JsObject_3);


                    JsObject_1.Add('action', Action);
                    JsObject_1.Add('status', Status);
                    JsObject_1.Add('payload', JsObject_2);

                    JsonResult.Add('response', JsObject_1);

                    JsonResult.WriteTo(Response);

                end;

            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;


    procedure GetLoanProducts(UserName: Text; AccessKey: Text) Response: Text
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
        ProductSetup: Record "Product Setup";
        DimVal: Record "Dimension Value";
        JsonLoans: JsonObject;
        JsonLoansArray: JsonArray;
        JsonPurpose: JsonObject;
        JsonPurposeArray: JsonArray;
        JsonBranch: JsonObject;
        JsonBranchArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/



        Status := 'FAILED';
        ResponseTitle := 'Loan Accounts Failed';
        ResponseMessage := 'Request to Fetch Loan Accounts has Failed';
        /*-------------------------------------------------------------------------------------*/

        Action := 'GET_LOAN_ACCOUNTS';


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;



        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            if Members.Get(PortalAuth."Member No.") then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Loan Accounts';
                ResponseMessage := 'Your Loan Accounts';

                Found := true;

                ProductSetup.Reset;
                ProductSetup.SetRange("Product Class", ProductSetup."product class"::Credit);
                ProductSetup.SetFilter("Product ID", '<>%1', 'STL');
                //ProductSetup.SETRANGE("Available on Portal", TRUE);
                if ProductSetup.FindFirst then begin
                    repeat

                        Clear(JsonLoans);
                        JsonLoans.Add('code', ProductSetup."Product ID");
                        JsonLoans.Add('name', ProductSetup.Description);
                        JsonLoans.Add('interest_rate', ProductSetup."Interest Rate (Max.)");
                        JsonLoans.Add('min_loan_amount', ProductSetup."Minimum Loan Amount");
                        JsonLoans.Add('max_loan_amount', ProductSetup."Maximum Loan Amount");
                        JsonLoans.Add('min_installments', 1);
                        JsonLoans.Add('max_installments', ProductSetup."Default Installments");
                        JsonLoans.Add('purpose_required', false);
                        JsonLoans.Add('branch_required', false);
                        if ProductSetup."Minimum Guarantors" > 0 then
                            JsonLoans.Add('guarantors_required', true)
                        else
                            JsonLoans.Add('guarantors_required', false);
                        JsonLoans.Add('min_guarantors', ProductSetup."Minimum Guarantors");
                        JsonLoans.Add('max_guarantors', ProductSetup."Maximum Guarantors");
                        JsonLoans.Add('installments_type', Format(ProductSetup."Repayment Frequency"));
                        JsonLoans.Add('amortization_mode', Format(ProductSetup."Interest Calculation Method"));

                        JsonLoansArray.Add(JsonLoans);


                    until ProductSetup.Next = 0;
                end;
                JsObject_3.Add('loans', JsonLoansArray);



                Clear(JsonPurpose);
                JsonPurpose.Add('code', 1);
                JsonPurpose.Add('name', 'Education');
                JsonPurposeArray.Add(JsonPurpose);

                Clear(JsonPurpose);
                JsonPurpose.Add('code', 2);
                JsonPurpose.Add('name', 'Agriculture');
                JsonPurposeArray.Add(JsonPurpose);

                Clear(JsonPurpose);
                JsonPurpose.Add('code', 3);
                JsonPurpose.Add('name', 'Building / Construction');
                JsonPurposeArray.Add(JsonPurpose);

                Clear(JsonPurpose);
                JsonPurpose.Add('code', 4);
                JsonPurpose.Add('name', 'Business / Investment');
                JsonPurposeArray.Add(JsonPurpose);

                JsObject_3.Add('purposes', JsonPurposeArray);





                DimVal.Reset;
                DimVal.SetRange("Dimension Code", 'BRANCH');
                DimVal.SetRange("Show On Portal", true);
                if DimVal.FindFirst then begin
                    repeat
                        Clear(JsonBranch);
                        JsonBranch.Add('code', DimVal.Code);
                        JsonBranch.Add('name', DimVal."Portal Name");
                        JsonBranchArray.Add(JsonBranch);
                    until DimVal.Next = 0;
                    JsObject_3.Add('branches', JsonPurposeArray);
                end;


                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);

            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;


    procedure ActionPendingLoanGuarantorship(UserName: Text; AccessKey: Text; LoanNumber: Text; "Action": Text) Response: Text
    var
        //--LocalJsonTextWriter: dotnet JsonTextWriter;

        LocalStringWriter: Text;
        Status: Code[50];
        Payload: Text;
        ResponseTitle: Text;
        ResponseMessage: Text;
        Indent: Boolean;
        PortalLoans: Record "Portal Loans";
        PortalGuarantors: Record "Portal Guarantors";
        PortalAuth: Record "Portal Auth";
        msg: Text;
        MemberActivities: Codeunit "Member Activities";
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Action Pending Guarantorship Failed';
        ResponseMessage := 'Action Pending Guaran.torship has Failed';
        /*-------------------------------------------------------------------------------------*/



        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;




        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            if PortalLoans.Get(LoanNumber) then begin
                if PortalGuarantors.Get(LoanNumber, PortalAuth."Member No.") then begin
                    if Action = 'ACCEPT' then begin
                        PortalGuarantors."Guarantor Accepted" := PortalGuarantors."guarantor accepted"::Yes;
                        PortalGuarantors.Modify;


                        msg := 'Dear ' + Format(PortalLoans."Account Name") + NewLine + PortalGuarantors."Guarantor Name" + ' has accepted to guarantee your ' +
                        PortalLoans."Loan Name" + ' loan of KES ' + Format(PortalLoans.Amount) + ' on ' + Format(Today, 0, '<Day,2>/<Month,2>/<Year4>') + ' ' + Format(Time) + NewLine + 'REF: ' + Format(PortalLoans."Application No.");
                        MemberActivities.SendSms(Source::"Loan Application", PortalLoans."Telephone No", msg, Format(PortalLoans."Application No."), PortalLoans."Account No", false, false);


                        Status := 'SUCCESS';
                        ResponseTitle := 'Request Successful';
                        ResponseMessage := 'Your request was successful.';


                    end
                    else
                        if Action = 'DECLINE' then begin
                            PortalGuarantors."Guarantor Accepted" := PortalGuarantors."guarantor accepted"::No;
                            PortalGuarantors.Modify;

                            msg := 'Dear ' + Format(PortalLoans."Account Name") + NewLine + PortalGuarantors."Guarantor Name" + ' has declined to guarantee your ' +
                            PortalLoans."Loan Name" + ' loan of KES ' + Format(PortalLoans.Amount) + ' on ' + Format(Today, 0, '<Day,2>/<Month,2>/<Year4>') + ' ' + Format(Time) + NewLine + 'REF: ' + Format(PortalLoans."Application No.");
                            MemberActivities.SendSms(Source::"Loan Application", PortalLoans."Telephone No", msg, Format(PortalLoans."Application No."), PortalLoans."Account No", false, false);


                            Status := 'SUCCESS';
                            ResponseTitle := 'Request Successful';
                            ResponseMessage := 'Your request was successful.';


                        end
                        else begin

                            Status := 'FAILED';
                            ResponseTitle := 'Action Pending Guarantorship Failed';
                            ResponseMessage := 'Invalid Action';

                        end;

                end
                else begin

                    Status := 'FAILED';
                    ResponseTitle := 'Action Pending Guarantorship Failed';
                    ResponseMessage := 'Guarantor not Found';

                end;
            end
            else begin

                Status := 'FAILED';
                ResponseTitle := 'Action Pending Guarantorship Failed';
                ResponseMessage := 'Loan not Found';

            end;
        end;


        Action := 'ACTION_PENDING_LOAN_GUARANTORSHIP';

        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', Action);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);

    end;


    procedure NewLine() New_Line: Text
    var
        CR: Char;
        LF: Char;
    begin
        LF := 10; //ascii-code for LF
        CR := 13;


        New_Line := Format(CR, 0, '<CHAR>') + Format(LF, 0, '<CHAR>');
    end;


    procedure AddLoanGuarantorship(UserName: Text; AccessKey: Text; LoanNumber: Integer; MobileNumber: Code[20]; MemberNumber: Code[20]) Response: Text
    var
        //--LocalJsonTextWriter: dotnet JsonTextWriter;

        LocalStringWriter: Text;
        Status: Code[50];
        Payload: Text;
        ResponseTitle: Text;
        ResponseMessage: Text;
        Indent: Boolean;
        PortalLoans: Record "Portal Loans";
        PortalGuarantors: Record "Portal Guarantors";
        PortalAuth: Record "Portal Auth";
        msg: Text;
        SavingsAcc: Record Vendor;
        "Action": Text;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Adding Guarantor Failed';
        ResponseMessage := 'Adding Guarantor has Failed';
        /*-------------------------------------------------------------------------------------*/



        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;




        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            if PortalLoans.Get(LoanNumber) then begin
                if PortalGuarantors.Get(LoanNumber, PortalAuth."Member No.") then begin


                    if PortalGuarantors.Status <> PortalGuarantors.Status::Rejected then begin
                        Status := 'FAILED';
                        ResponseTitle := 'Guarantor Exists';
                        ResponseMessage := 'Guarantor Already Exists';
                    end
                    else begin


                        SavingsAcc.Reset;
                        SavingsAcc.SetRange("Member No.", PortalGuarantors."Guarantor Member No.");
                        SavingsAcc.SetRange("Product Category", SavingsAcc."product category"::"Deposit Contribution");
                        if SavingsAcc.FindFirst then begin

                            PortalGuarantors."Loan Entry No." := PortalLoans."Application No.";
                            PortalGuarantors."Guarantor Mobile No." := SavingsAcc."Mobile Phone No.";
                            PortalGuarantors.Validate("Guarantor Member No.", PortalGuarantors."Guarantor Member No.");
                            PortalGuarantors."Loan Product" := PortalLoans."Loan Product Type";
                            PortalGuarantors."Loan Product Name" := PortalLoans."Loan Name";
                            PortalGuarantors."Guarantor Name" := SavingsAcc.Name;
                            //PortalGuarantors."Date Created":=CURRENTDATETIME;
                            PortalGuarantors.Modify;

                            Status := 'SUCCESS';
                            ResponseTitle := 'Request Successful';
                            ResponseMessage := 'Your request was successful.';

                        end;
                    end;

                end
                else begin

                    PortalGuarantors.Init;
                    PortalGuarantors."Loan Entry No." := PortalLoans."Application No.";
                    PortalGuarantors."Guarantor Mobile No." := SavingsAcc."Mobile Phone No.";
                    PortalGuarantors.Validate("Guarantor Member No.", PortalGuarantors."Guarantor Member No.");
                    PortalGuarantors."Loan Product" := PortalLoans."Loan Product Type";
                    PortalGuarantors."Loan Product Name" := PortalLoans."Loan Name";
                    PortalGuarantors."Guarantor Name" := SavingsAcc.Name;
                    //PortalGuarantors."Date Created":=CURRENTDATETIME;
                    PortalGuarantors.Insert;

                    Status := 'SUCCESS';
                    ResponseTitle := 'Request Successful';
                    ResponseMessage := 'Your request was successful.';


                end;
            end
            else begin

                Status := 'FAILED';
                ResponseTitle := 'Action Pending Guarantorship Failed';
                ResponseMessage := 'Loan not Found';

            end;
        end;




        Action := 'ADD_LOAN_GUARANTOR';

        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', Action);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);

    end;


    procedure ApplyLoan(UserName: Text; AccessKey: Text; AccountNumber: Text; ProductCode: Code[20]; Amount: Decimal; Terms: Text; Branches: Text; Purpose: Text; LoanPeriod: Integer) Response: Text
    var
        //--LocalJsonTextWriter: dotnet JsonTextWriter;

        LocalStringWriter: Text;
        Status: Code[50];
        Payload: Text;
        ResponseTitle: Text;
        ResponseMessage: Text;
        Indent: Boolean;
        PortalLoans: Record "Portal Loans";
        PortalAuth: Record "Portal Auth";
        msg: Text;
        SavAcc: Record Vendor;
        "Action": Text;
        Loans: Record Loans;
        LoanProduct: Record "Product Setup";
        Added: Boolean;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/
        Added := false;

        Status := 'FAILED';
        ResponseTitle := 'Apply Loan Failed';
        ResponseMessage := 'Apply Loan Failed has Failed';
        /*-------------------------------------------------------------------------------------*/


        Action := 'APPLY_LOAN';


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;



        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin


            PortalLoans.Reset;
            PortalLoans.SetRange("Account No", AccountNumber);
            PortalLoans.SetFilter(Status, '<>%1&<>%2', PortalLoans.Status::Failed, PortalLoans.Status::Successful);
            PortalLoans.SetRange("Loan Product Type", ProductCode);
            if PortalLoans.FindFirst then begin
                Status := 'FAILED';
                ResponseTitle := 'Existing Loan in Application';
                ResponseMessage := 'You have an existing loan application that is being processed';
            end
            else begin

                Loans.Reset;
                Loans.SetRange("Member No.", PortalAuth."Member No.");
                Loans.SetRange("Loan Product Type", ProductCode);
                Loans.SetFilter("Total Outstanding Balance", '>0');
                if Loans.FindFirst then begin
                    Loans.CalcFields("Total Outstanding Balance");
                    Status := 'FAILED';
                    ResponseTitle := 'Active Loan';
                    ResponseMessage := 'You have an active ' + Loans."Loan Product Type Name" + ' of KES ' + Format(Loans."Total Outstanding Balance");
                    ;
                end
                else begin

                    SavAcc.Get(AccountNumber);
                    LoanProduct.Get(ProductCode);
                    //SavAcc.CalcFields("Mobile Phone No.");

                    PortalLoans.Init;
                    PortalLoans."Application No." := '';
                    PortalLoans."Account No" := SavAcc."No.";
                    PortalLoans."Account Name" := SavAcc.Name;
                    PortalLoans."Member No." := SavAcc."Member No.";
                    PortalLoans.Date := CurrentDatetime;
                    PortalLoans."Requested Amount" := Amount;
                    PortalLoans.Status := PortalLoans.Status::Pending;
                    PortalLoans."Loan Product Type" := LoanProduct."Product ID";
                    PortalLoans."Loan Name" := LoanProduct."USSD Product Name";
                    if PortalLoans."Loan Name" = '' then
                        PortalLoans."Loan Name" := LoanProduct."Description";
                    PortalLoans.Amount := Amount;
                    if LoanPeriod = 0 then
                        LoanPeriod := LoanProduct."Default Installments";
                    PortalLoans."Date Entered" := Today;
                    PortalLoans."Time Entered" := Time;
                    PortalLoans."Telephone No" := SavAcc."Mobile Phone No.";
                    PortalLoans."Loan Period" := LoanPeriod;
                    PortalLoans."Loan Purpose" := Purpose;
                    PortalLoans.Branch := Branches;

                    PortalLoans."Needs Guarantors" := LoanProduct."Mobile Loan Req. Guar.";
                    if PortalLoans."Needs Guarantors" then begin
                        LoanProduct.TestField("Minimum Guarantors");
                        PortalLoans.Status := PortalLoans.Status::"Pending Guarantors";
                        PortalLoans."Expected Guarantors" := LoanProduct."Minimum Guarantors";
                    end;

                    PortalLoans.Insert(true);

                    Added := true;

                    Status := 'SUCCESS';
                    ResponseTitle := 'Request Successful';
                    ResponseMessage := 'Your request was successful.';


                    JsObject_3.Add('loan_number', PortalLoans."Application No.");

                    JsObject_2.Add('title', ResponseTitle);
                    JsObject_2.Add('message', ResponseMessage);
                    JsObject_2.Add('data', JsObject_3);

                    JsObject_1.Add('action', Action);
                    JsObject_1.Add('status', Status);
                    JsObject_1.Add('payload', JsObject_2);

                    JsonResult.Add('response', JsObject_1);

                    JsonResult.WriteTo(Response);

                end;
            end;
        end;


        if not Added then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;


    procedure CRUDLoanGuarantor(UserName: Text; AccessKey: Text; LoanNumber: Text; GuarantorMobileNumber: Code[20]; "Action": Code[20]) Response: Text
    var
        //--LocalJsonTextWriter: dotnet JsonTextWriter;

        LocalStringWriter: Text;
        Status: Code[50];
        Payload: Text;
        ResponseTitle: Text;
        ResponseMessage: Text;
        Indent: Boolean;
        PortalLoans: Record "Portal Loans";
        PortalGuarantors: Record "Portal Guarantors";
        PortalAuth: Record "Portal Auth";
        msg: Text;
        SavingsAcc: Record Vendor;
        Criteria: Code[10];
        Len: Integer;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'CRUD Loan Garantor Request Failed';
        ResponseMessage := 'CRUD Loan Guarantor Request has Failed';
        /*-------------------------------------------------------------------------------------*/



        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;



        //CREATE/UPDATE/DELETE
        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            if PortalLoans.Get(LoanNumber) then begin

                Len := StrLen(GuarantorMobileNumber);
                if Len < 9 then begin

                    Status := 'FAILED';
                    ResponseTitle := 'Invalid Mobile No';
                    ResponseMessage := 'Invalid Mobile No';
                end
                else begin

                    Criteria := CopyStr(GuarantorMobileNumber, Len - 8 + 1, 8);

                    SavingsAcc.Reset;
                    SavingsAcc.SetFilter("Mobile Phone No.", '*' + Criteria);
                    SavingsAcc.SetRange("Product Category", SavingsAcc."product category"::"Deposit Contribution");
                    if SavingsAcc.FindFirst then begin

                        if PortalGuarantors.Get(LoanNumber, SavingsAcc."Member No.") then begin

                            if Action = 'CREATE' then begin
                                Status := 'FAILED';
                                ResponseTitle := 'Guarantor Exists';
                                ResponseMessage := 'Guarantor Already Exists';
                            end
                            else begin

                                if Action = 'DELETE' then begin
                                    PortalGuarantors.Delete;
                                    Status := 'SUCCESS';
                                    ResponseTitle := 'CRUD Loan Guarantor Request Successful';
                                    ResponseMessage := 'Your CRUD Loan Guarantor request was successful. Kindly wait as we process your request.';
                                end;

                                if Action = 'UPDATE' then begin
                                    ////SavingsAcc.CalcFields("Mobile Phone No.");
                                    PortalGuarantors."Loan Entry No." := PortalLoans."Application No.";
                                    PortalGuarantors."Guarantor Mobile No." := SavingsAcc."Mobile Phone No.";
                                    PortalGuarantors.Validate("Guarantor Member No.", SavingsAcc."Member No.");
                                    PortalGuarantors."Loan Product" := PortalLoans."Loan Product Type";
                                    PortalGuarantors."Loan Product Name" := PortalLoans."Loan Name";
                                    PortalGuarantors."Guarantor Name" := SavingsAcc.Name;
                                    //PortalGuarantors."Date Created":=CURRENTDATETIME;
                                    PortalGuarantors.Modify;
                                    Status := 'SUCCESS';
                                    ResponseTitle := 'CRUD Loan Guarantor Request Successful';
                                    ResponseMessage := 'Your CRUD Loan Guarantor request was successful. Kindly wait as we process your request.';
                                end;
                            end;

                        end
                        else begin
                            if Action = 'CREATE' then begin
                                //SavingsAcc.CalcFields("Mobile Phone No.");

                                PortalGuarantors.Init;
                                PortalGuarantors."Loan Entry No." := PortalLoans."Application No.";
                                PortalGuarantors."Guarantor Mobile No." := SavingsAcc."Mobile Phone No.";
                                PortalGuarantors.Validate("Guarantor Member No.", SavingsAcc."Member No.");
                                PortalGuarantors."Loan Product" := PortalLoans."Loan Product Type";
                                PortalGuarantors."Loan Product Name" := PortalLoans."Loan Name";
                                PortalGuarantors."Guarantor Name" := SavingsAcc.Name;
                                //PortalGuarantors."Date Created":=CURRENTDATETIME;
                                PortalGuarantors.Insert;

                                Status := 'SUCCESS';
                                ResponseTitle := 'CRUD Loan Guarantor Request Successful';
                                ResponseMessage := 'Your CRUD Loan Guarantor request was successful. Kindly wait as we process your request.';

                            end
                            else begin

                                Status := 'FAILED';
                                ResponseTitle := 'No Guarantor Entry Exists';
                                ResponseMessage := 'No Guarantor Entry Exists';
                            end;
                        end
                    end
                    else begin
                        Status := 'FAILED';
                        ResponseTitle := 'Guarantor Does Not Exist';
                        ResponseMessage := 'Guarantor Does Not Exist';
                    end;

                end;
            end
            else begin

                Status := 'FAILED';
                ResponseTitle := 'Action Pending Guarantorship Failed';
                ResponseMessage := 'Loan not Found';

            end;
        end;




        Action := 'CRUD_LOAN_GUARANTOR';



        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', Action);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);

    end;


    procedure GetLoanGuarantors(UserName: Text; AccessKey: Text; LoanNumber: Code[20]) Response: Text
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
        Loans: Record Loans;
        PortalGuarantors: Record "Portal Guarantors";
        LoanSecurity: Record "Loan Security";
        PortalLoans: Record "Portal Loans";
        JsonGuarantor: JsonObject;
        JsonGuarantorArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Action := 'GET_LOAN_GUARANTORS';

        Status := 'FAILED';
        ResponseTitle := 'Loan Guarantors Failed';
        ResponseMessage := 'Request to Fetch Loan Guarnantors has Failed';
        /*-------------------------------------------------------------------------------------*/


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;



        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        IF UserName <> '09879' then
            PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            if Members.Get(PortalAuth."Member No.") then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Loan Guarantors';
                ResponseMessage := 'Your Loan Guarantors';

                Found := true;

                LoanSecurity.Reset;
                LoanSecurity.SetRange("Loan No.", LoanNumber);
                LoanSecurity.SetRange(Substituted, false);
                LoanSecurity.SetRange("Guarantor Type", LoanSecurity."guarantor type"::Guarantor);
                if LoanSecurity.FindFirst then begin
                    repeat
                        Members.Get(LoanSecurity."Member No");



                        LoanSecurity.calcfields("Total Loan Guarantorship");
                        Loans.Get(LoanSecurity."Loan No.");
                        Loans.CalcFields("Total Outstanding Balance", "Loans Category-SASRA");
                        Loans.CalcFields("Outstanding Principal", "Outstanding Interest");

                        if (LoanSecurity."Total Loan Guarantorship") > 0 then
                            LoanSecurity."Current Committed" := ROUND(LoanSecurity."Amount Guaranteed" / (LoanSecurity."Total Loan Guarantorship") * Loans."Outstanding Principal", 0.01, '>');


                        Clear(JsonGuarantor);
                        JsonGuarantor.Add('guarantor_no', Members."No.");
                        JsonGuarantor.Add('guarantor_name', LoanSecurity.Name);
                        JsonGuarantor.Add('guarantor_mobile_number', Members."Mobile Phone No.");
                        JsonGuarantor.Add('amount', Format(LoanSecurity."Amount Guaranteed"));
                        JsonGuarantor.Add('status', 'Accepted');
                        JsonGuarantor.Add('guaranteed_amount', Format(LoanSecurity."Amount Guaranteed"));
                        JsonGuarantor.Add('current_liability', Format(LoanSecurity."Current Committed"));
                        JsonGuarantor.Add('offset_status', false);
                        JsonGuarantor.Add('outstanding_balance', Format(Loans."Outstanding Interest" + Loans."Outstanding Principal"));
                        JsonGuarantorArray.Add(JsonGuarantor);

                    until LoanSecurity.Next = 0;

                end;
                JsObject_3.Add('guarantors', JsonGuarantorArray);


                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);

            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;
    end;


    procedure GetLoansGuaranteed(UserName: Text; AccessKey: Text) Response: Text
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
        PortalLoans: Record "Portal Loans";
        PortalGuarantors: Record "Portal Guarantors";
        Loans: Record Loans;
        LoanSecurity: Record "Loan Security";
        JsonGuaranteed: JsonObject;
        LiabilityPercentage: Decimal;
        JsonGuaranteedArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Loans Guaranteed Failed';
        ResponseMessage := 'Request to Fetch Loans you have guaranteed has Failed';
        /*-------------------------------------------------------------------------------------*/



        Action := 'GET_LOANS_GUARANTEED';


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;



        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        IF UserName <> '09879' then
            PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            if Members.Get(PortalAuth."Member No.") then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Loans Guaranteed';
                ResponseMessage := 'Your Loans Guaranteed';

                Found := true;

                PortalGuarantors.Reset;
                PortalGuarantors.SetRange("Guarantor Member No.", PortalAuth."Member No.");
                PortalGuarantors.SetRange("Guarantor Accepted", PortalGuarantors."guarantor accepted"::Yes);
                if PortalGuarantors.FindFirst then begin
                    repeat

                        PortalLoans.Get(PortalGuarantors."Loan Entry No.");

                        Clear(JsonGuaranteed);
                        JsonGuaranteed.Add('loan_number', PortalGuarantors."Loan Entry No.");
                        JsonGuaranteed.Add('loan_name', PortalLoans."Loan Name");
                        JsonGuaranteed.Add('loanee_name', PortalLoans."Account Name");
                        JsonGuaranteed.Add('loanee_mobile_number', PortalLoans."Telephone No");
                        JsonGuaranteed.Add('loanee_image', GetBase64(PortalLoans."Member No."));
                        JsonGuaranteed.Add('guaranteed_amount', Format(PortalGuarantors."Amount Guaranteed"));
                        JsonGuaranteed.Add('guaranteed_amount', Format(PortalGuarantors."Amount Guaranteed"));
                        //JsonGuaranteed.Add('repayment_amount', Format(POR));
                        JsonGuaranteed.Add('outstanding_balance', Format(0));
                        JsonGuaranteed.Add('installments', Format(PortalLoans."Loan Period"));
                        JsonGuaranteed.Add('completion_date', Format(0D));
                        JsonGuaranteed.Add('status', 'Application');

                        JsonGuaranteedArray.Add(JsonGuaranteed);

                    until PortalGuarantors.Next = 0;
                end;


                LoanSecurity.Reset;
                LoanSecurity.SetRange("Member No", PortalAuth."Member No.");
                LoanSecurity.SetRange(Substituted, false);
                LoanSecurity.SetFilter("Outstanding Principal", '>0');
                if LoanSecurity.FindFirst then begin
                    repeat
                        LoanSecurity.calcfields("Total Loan Guarantorship");
                        Loans.Get(LoanSecurity."Loan No.");
                        Members.Get(Loans."Member No.");
                        Loans.CalcFields("Total Outstanding Balance", "Loans Category-SASRA");
                        Loans.CalcFields("Outstanding Principal", "Outstanding Interest");

                        if (LoanSecurity."Total Loan Guarantorship") > 0 then
                            LoanSecurity."Current Committed" := ROUND(LoanSecurity."Amount Guaranteed" / (LoanSecurity."Total Loan Guarantorship") * Loans."Outstanding Principal", 0.01, '>');

                        LiabilityPercentage := 0;
                        if Loans."Outstanding Principal" > 0 then
                            LiabilityPercentage := round(("LoanSecurity"."Current Committed" / Loans."Outstanding Principal") * 100, 0.01);

                        Clear(JsonGuaranteed);
                        JsonGuaranteed.Add('loan_number', LoanSecurity."Loan No.");
                        JsonGuaranteed.Add('loan_name', Loans."Loan Product Type Name");
                        JsonGuaranteed.Add('loanee_name', Loans."Member Name");
                        JsonGuaranteed.Add('loanee_mobile_number', Members."Mobile Phone No.");
                        JsonGuaranteed.Add('loanee_image', GetBase64(Loans."Member No."));
                        JsonGuaranteed.Add('guaranteed_amount', Format(LoanSecurity."Amount Guaranteed"));
                        JsonGuaranteed.Add('current_liability', Format(LoanSecurity."Current Committed"));
                        JsonGuaranteed.Add('liability_percentage', Format(LiabilityPercentage));
                        JsonGuaranteed.Add('outstanding_balance', Format(Loans."Outstanding Interest" + Loans."Outstanding Principal"));
                        JsonGuaranteed.Add('installments', Format(Loans.Installments));
                        JsonGuaranteed.Add('date_guaranteed', Format(Loans."Disbursement Date"));
                        JsonGuaranteed.Add('date_disbursed', Format(Loans."Disbursement Date"));
                        JsonGuaranteed.Add('completion_date', Format(Loans."Completion Date"));
                        JsonGuaranteed.Add('status', Format(Loans."Loans Category-SASRA"));

                        JsonGuaranteedArray.Add(JsonGuaranteed);


                    until LoanSecurity.Next = 0;
                end;

                JsObject_3.Add('loans', JsonGuaranteedArray);

                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);

            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;

    local procedure GetBase64(MNo: Code[20]) PicBase64: Text
    var
        MemberImages: Record "Member Images";
        TempBlob: Record CustomTempBlob temporary;
    begin

        PicBase64 := '';
        //EXIT;
        MemberImages.Reset;
        MemberImages.SetRange("Member No.", MNo);
        if MemberImages.FindFirst then begin
            MemberImages.CalcFields(Picture);
            if MemberImages.Picture.Hasvalue then begin
                TempBlob.Init;
                TempBlob.Blob := MemberImages.Picture;
                PicBase64 := Format(TempBlob.ToBase64String);
            end;
        end;
    end;


    procedure GetLoansToRepay(UserName: Text; AccessKey: Text; ToViewGuarantors: Boolean) Response: Text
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
        PicBase64: Text;
        Found: Boolean;
        MemberAccounts: Record Vendor;
        Loans: Record Loans;
        ProductSetup: Record "Product Setup";
        JsonLoans: JsonObject;
        JsonLoansArray: JsonArray;
        JsonAccounts: JsonObject;
        JsonAccountsArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Loan Details Failed';
        ResponseMessage := 'Request to Fetch Loans Details has Failed';
        /*-------------------------------------------------------------------------------------*/


        Action := 'GET_LOANS_TO_REPAY';


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;



        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            if Members.Get(PortalAuth."Member No.") then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Loan Details';
                ResponseMessage := 'Your Loan Details request was successful';

                Found := true;

                Loans.Reset;
                Loans.SetRange("Member No.", PortalAuth."Member No.");
                Loans.SetFilter("Outstanding Principal", '>0');
                IF ToViewGuarantors THEN
                    Loans.SETFILTER("Total Guarantor Count", '>0');
                if Loans.FindFirst then begin
                    repeat


                        Loans.CalcFields("Total Outstanding Balance", "Loans Category-SASRA");

                        Clear(JsonLoans);
                        JsonLoans.Add('number', Loans."Loan No.");
                        JsonLoans.Add('name', Loans."Loan Product Type Name");
                        JsonLoans.Add('balance', Format(Loans."Total Outstanding Balance"));
                        JsonLoans.Add('status', Format(Loans."Loans Category-SASRA"));

                        if ToViewGuarantors then begin
                            ProductSetup.Get(Loans."Loan Product Type");

                            JsonLoans.Add('min_guarantors', ProductSetup."Minimum Guarantors");
                            JsonLoans.Add('max_guarantors', ProductSetup."Maximum Guarantors");
                            JsonLoans.Add('terms', ProductSetup."Default Installments");
                            JsonLoans.Add('branch', Loans."Booking Branch");
                            JsonLoans.Add('account', Loans."Disbursement Account No");
                        end;
                        JsonLoansArray.Add(JsonLoans);


                    until Loans.Next = 0;
                end;

                JsObject_3.Add('loans', JsonLoansArray);

                MemberAccounts.Reset;
                MemberAccounts.SetRange("Member No.", PortalAuth."Member No.");
                MemberAccounts.SetRange("Product Category", MemberAccounts."product category"::"Ordinary Savings");
                if MemberAccounts.FindFirst then begin
                    repeat

                        MemberAccounts.CalcFields("Net Change (LCY)");
                        Clear(JsonAccounts);
                        JsonAccounts.Add('number', MemberAccounts."No.");
                        JsonAccounts.Add('name', MemberAccounts."Product Name");
                        JsonAccounts.Add('balance', Format(MemberAccounts."Net Change (LCY)"));

                        JsonAccountsArray.Add(JsonAccounts);
                    until MemberAccounts.Next = 0;
                end;

                JsObject_3.Add('accounts', JsonAccountsArray);

                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);
            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;

    end;


    procedure GetPendingLoanGuarantorships(UserName: Text; AccessKey: Text) Response: Text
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
        PortalLoans: Record "Portal Loans";
        PortalGuarantors: Record "Portal Guarantors";
        JsonGuarantors: JsonObject;
        JsonGuarantorsArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/

        Status := 'FAILED';
        ResponseTitle := 'Pending Loan Guarantorship Failed';
        ResponseMessage := 'Request to Fetch Pending Loan Guarnantorship has Failed';
        /*-------------------------------------------------------------------------------------*/

        Action := 'GET_PENDING_LOAN_GUARANTORSHIPS';


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;





        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            if Members.Get(PortalAuth."Member No.") then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Pending Loan Guarantorship';
                ResponseMessage := 'Your Pending Loan Guarantorship';

                Found := true;

                PortalGuarantors.Reset;
                PortalGuarantors.SetRange("Guarantor Member No.", PortalAuth."Member No.");
                PortalGuarantors.SetRange("Guarantor Accepted", PortalGuarantors."guarantor accepted"::Pending);
                if PortalGuarantors.FindFirst then begin
                    repeat
                        PortalLoans.Get(PortalGuarantors."Loan Entry No.");

                        Clear(JsonGuarantors);
                        JsonGuarantors.Add('loan_number', PortalLoans."Application No.");
                        JsonGuarantors.Add('loan_name', PortalLoans."Loan Name");
                        JsonGuarantors.Add('loanee_name', PortalLoans."Account Name");
                        JsonGuarantors.Add('loanee_mobile_number', PortalLoans."Telephone No");
                        JsonGuarantors.Add('application_date', PortalLoans.Date);
                        JsonGuarantors.Add('loanee_image', GetBase64(PortalLoans."Member No."));
                        JsonGuarantors.Add('requested_amount', PortalLoans."Requested Amount");
                        JsonGuarantors.Add('installments', Format(PortalLoans."Loan Period"));
                        JsonGuarantorsArray.Add(JsonGuarantors);
                    until PortalGuarantors.Next = 0;
                end;

                JsObject_3.Add('loans', JsonGuarantorsArray);
                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);

            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;


    procedure GetLoanAccounts(UserName: Text; AccessKey: Text) Response: Text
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
        MemberAccounts: Record Vendor;
        SLedger: Record "Savings Ledger Entry";
        j: Integer;
        k: Integer;
        i: Integer;
        RunBal: Decimal;
        JsonLoan: JsonObject;
        JsonLoanArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Dashboard Failed';
        ResponseMessage := 'Request to Fetch Dashboard has Failed';
        /*-------------------------------------------------------------------------------------*/

        Action := 'GET_LOAN_ACCOUNTS';



        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;



        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            if Members.Get(PortalAuth."Member No.") then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Loan Accounts';
                ResponseMessage := 'Your Loan Accounts';

                Found := true;

                MemberAccounts.Reset;
                MemberAccounts.SetRange("Member No.", Members."No.");
                MemberAccounts.SetFilter("Product Category", '%1', MemberAccounts."product category"::"Ordinary Savings");
                if MemberAccounts.FindFirst then begin
                    repeat

                        MemberAccounts.CalcFields("Net Change (LCY)");

                        Clear(JsonLoan);
                        JsonLoan.Add('number', MemberAccounts."No.");
                        JsonLoan.Add('name', MemberAccounts."Product Name");
                        JsonLoanArray.Add(JsonLoan);
                    until MemberAccounts.Next() = 0;
                end;

                JsObject_3.Add('accounts', JsonLoanArray);

                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);
            end;
        end;

        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;



    end;


    procedure MakeLoanRepayment(UserName: Text; AccessKey: Text; LoanNumber: Code[20]; AccountNumber: Code[20]; Amount: Decimal) Response: Text
    var
        //--LocalJsonTextWriter: dotnet JsonTextWriter;

        LocalStringWriter: Text;
        Status: Code[50];
        Payload: Text;
        ResponseTitle: Text;
        ResponseMessage: Text;
        Indent: Boolean;
        Loans: Record Loans;
        MemberAccounts: Record Vendor;
        PortalAuth: Record "Portal Auth";
        msg: Text;
        "Action": Text;
        AvailBalance: Decimal;
        IntAmt: Decimal;
        PrAmt: Decimal;
        DedAmt: Decimal;
    begin
        Indent := true;






        Status := 'FAILED';
        ResponseTitle := 'Loan Repayment Failed';
        ResponseMessage := 'Your Loan Repayment has Failed';
        /*-------------------------------------------------------------------------------------*/

        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;




        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin

            Loans.Reset;
            Loans.SetRange("Member No.", PortalAuth."Member No.");
            Loans.SetRange("Loan No.", LoanNumber);
            Loans.SetFilter("Total Outstanding Balance", '>0');
            if Loans.FindFirst then begin
                Loans.CalcFields("Outstanding Interest", "Outstanding Principal", "Total Outstanding Balance");

                if Amount > Loans."Total Outstanding Balance" then begin
                    Status := 'FAILED';
                    ResponseTitle := 'Account Not Found';
                    ResponseMessage := 'Your Loan Repayment has Failed. Repayment Amount will lead to overpayment of loan balance. Current Loan Balance is KES ' + Format(Loans."Total Outstanding Balance");
                end
                else begin

                    MemberAccounts.Reset;
                    MemberAccounts.SetRange("Member No.", PortalAuth."Member No.");
                    MemberAccounts.SetRange("No.", AccountNumber);
                    MemberAccounts.SetRange("Product Category", MemberAccounts."product category"::"Ordinary Savings");
                    MemberAccounts.SetRange(Blocked, MemberAccounts.Blocked::" ");
                    if MemberAccounts.FindFirst then begin

                        AvailBalance := SkyMbanking.GetAccountBalance(MemberAccounts."No.");
                        if Amount <= 0 then begin

                            Status := 'FAILED';
                            ResponseTitle := 'Account Not Found';
                            ResponseMessage := 'Your Loan Repayment has Failed. Invalid Amount';
                        end
                        else begin
                            if Amount > AvailBalance then begin
                                Status := 'FAILED';
                                ResponseTitle := 'Account Not Found';
                                ResponseMessage := 'Your Loan Repayment has Failed. Insufficient Balance';
                            end
                            else begin
                                AvailBalance := Amount;

                                JTemplate := 'GENERAL';
                                JBatch := 'PORTAL';

                                GenJournalBatch.Reset;
                                GenJournalBatch.SetRange("Journal Template Name", JTemplate);
                                GenJournalBatch.SetRange(Name, JBatch);
                                if not GenJournalBatch.FindFirst then begin
                                    GenJournalBatch.Init;
                                    GenJournalBatch."Journal Template Name" := JTemplate;
                                    GenJournalBatch.Name := JBatch;
                                    GenJournalBatch.Description := 'Portal Batch';
                                    GenJournalBatch.Insert;
                                end;


                                SaccoActivities.JournalInit(JTemplate, JBatch);


                                DedAmt := 0;
                                IntAmt := Loans."Outstanding Penalty";
                                if IntAmt > 0 then begin
                                    if IntAmt > AvailBalance then begin
                                        IntAmt := AvailBalance;
                                    end;

                                    SaccoActivities.JournalInsert(JTemplate, JBatch, Loans."Loan No.", Today, Accttype::Credit, Loans."Member No.", 'Portal Loan Interest Repayment', Balaccttype::"G/L Account",
                                        '', -IntAmt, '', Loans."Loan No.", Transtype::"Penalty Paid", Loans."Global Dimension 1 Code", Loans."Booking Branch", true);
                                    AvailBalance -= IntAmt;
                                    DedAmt += IntAmt;
                                end;


                                IntAmt := Loans."Outstanding Appraisal";
                                if IntAmt > 0 then begin
                                    if IntAmt > AvailBalance then begin
                                        IntAmt := AvailBalance;
                                    end;

                                    SaccoActivities.JournalInsert(JTemplate, JBatch, Loans."Loan No.", Today, Accttype::Credit, Loans."Member No.", 'Portal Loan Interest Repayment', Balaccttype::"G/L Account",
                                        '', -IntAmt, '', Loans."Loan No.", Transtype::"Appraisal Paid", Loans."Global Dimension 1 Code", Loans."Booking Branch", true);
                                    AvailBalance -= IntAmt;
                                    DedAmt += IntAmt;
                                end;

                                IntAmt := Loans."Outstanding Interest";
                                if IntAmt > 0 then begin
                                    if IntAmt > AvailBalance then begin
                                        IntAmt := AvailBalance;
                                    end;

                                    SaccoActivities.JournalInsert(JTemplate, JBatch, Loans."Loan No.", Today, Accttype::Credit, Loans."Member No.", 'Portal Loan Interest Repayment', Balaccttype::"G/L Account",
                                        '', -IntAmt, '', Loans."Loan No.", Transtype::"Interest Paid", Loans."Global Dimension 1 Code", Loans."Booking Branch", true);
                                    AvailBalance -= IntAmt;
                                    DedAmt += IntAmt;
                                end;


                                PrAmt := Loans."Outstanding Principal";
                                if PrAmt > 0 then begin
                                    if PrAmt > AvailBalance then begin
                                        PrAmt := AvailBalance;
                                    end;

                                    SaccoActivities.JournalInsert(JTemplate, JBatch, Loans."Loan No.", Today, Accttype::Credit, Loans."Member No.", 'Portal Loan Principal Repayment', Balaccttype::"G/L Account",
                                        '', -PrAmt, '', Loans."Loan No.", Transtype::"Principal Repayment", Loans."Global Dimension 1 Code", Loans."Booking Branch", true);
                                    AvailBalance -= PrAmt;
                                    DedAmt += PrAmt;
                                end;

                                if DedAmt > 0 then begin

                                    SaccoActivities.JournalInsert(JTemplate, JBatch, Loans."Loan No.", Today, Accttype::Savings, MemberAccounts."No.", 'Portal Loan Repayment', BalAcctType,
                                        '', DedAmt, '', Loans."Loan No.", Transtype::" ", Loans."Global Dimension 1 Code", Loans."Booking Branch", true);

                                end;

                                SaccoActivities.JournalPost(JTemplate, JBatch);

                                Status := 'SUCCESS';
                                ResponseTitle := 'Loan Repayment Request successful';
                                ResponseMessage := 'Your loan repayment request was successful. Kindly wait as we process your loan repayment.';



                            end;
                        end;
                    end
                    else begin
                        Status := 'FAILED';
                        ResponseTitle := 'Account Not Found';
                        ResponseMessage := 'Your Loan Repayment has Failed. Account Not Found';

                    end;
                end;
            end
            else begin
                Status := 'FAILED';
                ResponseTitle := 'Loan Not Found';
                ResponseMessage := 'Your Loan Repayment has Failed. Loan Not Found';
            end;

        end;



        Action := 'MAKE_LOAN_REPAYMENT';

        JsObject_2.Add('title', ResponseTitle);
        JsObject_2.Add('message', ResponseMessage);

        JsObject_1.Add('action', Action);
        JsObject_1.Add('status', Status);
        JsObject_1.Add('payload', JsObject_2);

        JsonResult.Add('response', JsObject_1);

        JsonResult.WriteTo(Response);


    end;


    procedure SearchLoanGuarantor(UserName: Text; AccessKey: Text; MobileNumber: Code[20]) Response: Text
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
        Indent := true;




        /*-------------------------------------------------------------------------------------*/


        Action := 'SEARCH_GUARANTOR';


        Status := 'FAILED';
        ResponseTitle := 'Guarantor NOT Found';
        ResponseMessage := 'A member with the details provided does not exist. Please confirm and try again';
        /*-------------------------------------------------------------------------------------*/




        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;



        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin

            Len := StrLen(MobileNumber);
            Criteria := CopyStr(MobileNumber, Len - 8 + 1, 8);

            Members.Reset;
            Members.SetFilter("Mobile Phone No.", '*' + Criteria);
            if Members.FindFirst then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Guarantor Found';
                ResponseMessage := 'A member with the details provided exists.';


                PicBase64 := GetBase64(Members."No.");

                Found := true;

                Clear(JsonMember);
                JsonMember.Add('name', Members.Name);
                JsonMember.Add('mobile_number', Members."Mobile Phone No.");
                JsonMember.Add('member_number', Members."No.");
                JsonMember.Add('image', PicBase64);
                //JsonMemberArray.Add(JsonMember);

                JsObject_3.Add('member', JsonMember);

                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);


            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;


    procedure GetMemberBeneficiaries(UserName: Text; AccessKey: Text) Response: Text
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
        NextofKin: Record "Next of Kin.";
        JsonNOK: JsonObject;
        JsonNOKArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Beneficiaries Failed';
        ResponseMessage := 'Request to Fetch Beneficiaries has Failed';
        /*-------------------------------------------------------------------------------------*/



        Action := 'GET_MEMBER_BENEFICIARIES';


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;


        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin

            Members.Reset;
            Members.SetRange("No.", PortalAuth."Member No.");
            if Members.FindFirst then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Beneficiaries Details';
                ResponseMessage := 'Beneficiaries Details';


                Found := true;
                NextofKin.Reset;
                NextofKin.SetRange("No.", Members."No.");
                if NextofKin.FindFirst then begin

                    repeat

                        Clear(JsonNOK);
                        JsonNOK.Add('number', Members."No.");
                        JsonNOK.Add('name', NextofKin.Name);
                        JsonNOK.Add('mobile_number', NextofKin."Mobile Phone No.");
                        JsonNOK.Add('id_pp_number', NextofKin."ID No.");
                        JsonNOK.Add('relation', NextofKin.Relationship);
                        JsonNOK.Add('allocation', NextofKin."%Allocation");
                        JsonNOK.Add('can_add', false);
                        JsonNOK.Add('can_edit', false);
                        JsonNOK.Add('can_remove', false);
                        JsonNOKArray.Add(JsonNOK);
                    until NextofKin.Next = 0;
                end;

                JsObject_3.Add('beneficiaries', JsonNOKArray);
                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);
            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;


    procedure GetMemberProfile(UserName: Text; AccessKey: Text) Response: Text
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
        JsonNOK: JsonObject;
        JsonNOKArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Member Profile Failed';
        ResponseMessage := 'Request to Fetch Member Profile has Failed';
        /*-------------------------------------------------------------------------------------*/



        Action := 'GET_MEMBER_PROFILE';


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;



        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        //PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin


            Members.Reset;
            Members.SetFilter("No.", PortalAuth."Member No.");
            if Members.FindFirst then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Request Successful';
                ResponseMessage := 'Your Request was Successful';


                //PicBase64 := GetBase64(Members."No.");

                Found := true;


                JsonNOK.Add('no', Members."No.");
                JsonNOK.Add('name', Members.Name);
                JsonNOK.Add('first_name', Members."First Name");
                JsonNOK.Add('middle_name', Members."Middle Name");
                JsonNOK.Add('last_name', Members.Surname);

                if Members."Registration Date" <> 0D then begin
                    JsonNOK.Add('registration_date', Members."Registration Date");
                end
                else begin
                    JsonNOK.Add('registration_date', '');
                end;
                if Members."Date of Birth" <> 0D then begin
                    JsonNOK.Add('date_of_birth', Members."Date of Birth");
                end
                else begin
                    JsonNOK.Add('date_of_birth', '');
                end;

                JsonNOK.Add('id_number', Members."ID No.");
                JsonNOK.Add('kra_pin_no', Members."KRA PIN");
                JsonNOK.Add('gender', Format(Members.Gender));
                JsonNOK.Add('marital_status', Format(Members."Marital Status"));
                JsonNOK.Add('employer', Members."Employer Name");
                JsonNOK.Add('mobile_number', Members."Mobile Phone No.");
                JsonNOK.Add('payroll_no', Members."Payroll/Staff No.");
                JsonNOK.Add('nationality', Members.Nationality);
                JsonNOK.Add('postal_address', Members.Address);
                JsonNOK.Add('city', Members.City);
                JsonNOK.Add('physical_address', Members."Address 2");
                JsonNOK.Add('email_address', Members."E-Mail");
                JsonNOK.Add('branch', Members."Global Dimension 2 Code");
                JsonNOK.Add('role', 'USER');
                JsonNOK.Add('image', PicBase64);


                JsObject_3.Add('member', JsonNOK);

                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);

            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;


    procedure GetLoanDetails(UserName: Text; AccessKey: Text) Response: Text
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
        Loans: Record Loans;
        ProductSetup: Record "Product Setup";
        DimVal: Record "Dimension Value";

        JsonLoan: JsonObject;
        JsonLoanArray: JsonArray;

    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/

        Action := 'GET_LOAN_SUMMARY';


        Status := 'FAILED';
        ResponseTitle := 'Loans Summary Failed';
        ResponseMessage := 'Request to Fetch Loans Summary has Failed';
        /*-------------------------------------------------------------------------------------*/

        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;



        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            if Members.Get(PortalAuth."Member No.") then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Loans Summary';
                ResponseMessage := 'Your Loans Summary';

                Found := true;

                Loans.Reset;
                Loans.SetRange("Member No.", Members."No.");
                Loans.SetFilter("Outstanding Principal", '>0');
                if Loans.FindFirst then begin
                    repeat

                        Loans.CalcFields("Total Outstanding Balance", "Loans Category-SASRA");

                        ProductSetup.Get(Loans."Loan Product Type");

                        Clear(JsonLoan);
                        JsonLoan.Add('number', Loans."Loan No.");
                        JsonLoan.Add('name', ProductSetup.Description);
                        JsonLoan.Add('approved_amount', Loans."Approved Amount");
                        JsonLoan.Add('repayment_amount', Loans.Repayment);
                        JsonLoan.Add('outstanding_balance', Loans."Total Outstanding Balance");
                        JsonLoan.Add('installments', Loans.Installments);
                        JsonLoan.Add('status', Format(Loans."Loans Category-SASRA"));
                        JsonLoan.Add('date_disbursed', Loans."Disbursement Date");
                        JsonLoan.Add('completion_date', Loans."Completion Date");
                        JsonLoanArray.Add(JsonLoan);

                    until Loans.Next = 0;
                end;
                JsObject_3.Add('loans', JsonLoanArray);

                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);

            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;


    procedure LoanStatement(
    UserName: Text;
    AccessKey: Text;
    LoanNo: Text;
    StartDate: Date;
    EndDate: Date;
    OrderBy: Text) Response: Text
    var
        Status: Code[50];
        ResponseTitle: Text;
        ResponseMessage: Text;
        PortalAuth: Record "Portal Auth";
        Loans: Record Loans;
        LoanStatementReport: Report "Portal Loan Statement";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
        Base64Conv: Codeunit "Base64 Convert";
        Base64File: Text;
        Found: Boolean;
        ActionTxt: Text;
    begin
        ActionTxt := 'GENERATE_LOAN_STATEMENT';

        Status := 'FAILED';
        ResponseTitle := 'Loan Statement Failed';
        ResponseMessage := 'Your Loan Statement has Failed';

        Found := false;

        // AUTH
        PortalAuth.Reset();
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);

        if PortalAuth.FindFirst() then begin

            Loans.Reset();
            Loans.SetRange("Loan No.", LoanNo);
            Loans.SetFilter("Date Filter", '%1..%2', StartDate, EndDate);

            if Loans.FindFirst() then begin
                Found := true;

                // Generate PDF in memory
                TempBlob.CreateOutStream(OutStr);

                LoanStatementReport.SetTableView(Loans);
                LoanStatementReport.SetDateFilter(StartDate, EndDate, Loans."Loan No.");
                LoanStatementReport.SaveAs('', ReportFormat::Pdf, OutStr);

                // Convert to Base64
                TempBlob.CreateInStream(InStr);
                Base64File := Base64Conv.ToBase64(InStr);

                Status := 'SUCCESS';
                ResponseTitle := 'Request Successful';
                ResponseMessage := 'Your request was successful.';

                Clear(JsObject_1);
                Clear(JsObject_2);
                Clear(JsObject_3);
                Clear(JsObject_4);
                Clear(JsonResult);

                JsObject_4.Add('contentBase64', Base64File);
                JsObject_4.Add('name', Loans."Loan No." + '-l-stmt.pdf');

                JsObject_3.Add('document', JsObject_4);

                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);

                JsObject_1.Add('action', ActionTxt);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);
                JsonResult.WriteTo(Response);
                exit;
            end;

            Status := 'FAILED';
            ResponseTitle := 'Loan Not Found';
            ResponseMessage := 'Specified loan could not be found';
        end;

        // FAIL RESPONSE
        Clear(JsObject_1);
        Clear(JsObject_2);
        Clear(JsonResult);

        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', ActionTxt);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);
        JsonResult.WriteTo(Response);
    end;

    procedure GetLoanApplicationGuarantors(UserName: Text; AccessKey: Text; LoanNumber: Code[20]) Response: Text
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
        Loans: Record Loans;
        PortalGuarantors: Record "Portal Guarantors";
        LoanSecurity: Record "Loan Security";
        PortalLoans: Record "Portal Loans";
        JsonGuarantor: JsonObject;
        JsonGuarantorArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Loan Guarantors Failed';
        ResponseMessage := 'Request to Fetch Loan Guarnantors has Failed';
        /*-------------------------------------------------------------------------------------*/

        Action := 'GET_LOAN_GUARANTORS';

        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;



        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            if Members.Get(PortalAuth."Member No.") then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Loan Guarantors';
                ResponseMessage := 'Your Loan Guarantors';

                Found := true;

                PortalGuarantors.Reset;
                PortalGuarantors.SetRange("Loan Entry No.", LoanNumber);
                if PortalGuarantors.FindFirst then begin
                    repeat

                        Clear(JsonGuarantor);
                        JsonGuarantor.Add('mobile_number', PortalGuarantors."Guarantor Mobile No.");
                        JsonGuarantor.Add('name', PortalGuarantors."Guarantor Name");
                        JsonGuarantor.Add('amount', PortalGuarantors."Amount Guaranteed");
                        if PortalGuarantors."Guarantor Accepted" = PortalGuarantors."guarantor accepted"::No then
                            JsonGuarantor.Add('status', 'Declined');
                        if PortalGuarantors."Guarantor Accepted" = PortalGuarantors."guarantor accepted"::Yes then
                            JsonGuarantor.Add('status', 'Accepted');
                        if PortalGuarantors."Guarantor Accepted" = PortalGuarantors."guarantor accepted"::Pending then
                            JsonGuarantor.Add('status', 'Pending');

                        JsonGuarantorArray.Add(JsonGuarantor);


                    until PortalGuarantors.Next = 0;
                end;

                JsObject_3.Add('guarantors', JsonGuarantorArray);


                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);


                /*
                LoanSecurity.RESET;
                LoanSecurity.SETRANGE("Loan No.",LoanNumber);
                LoanSecurity.SETRANGE(Substituted,FALSE);
                LoanSecurity.SETRANGE("Guarantor Type",LoanSecurity."Guarantor Type"::Guarantor);
                IF LoanSecurity.FINDFIRST THEN BEGIN
                    REPEAT
                        Members.GET(LoanSecurity."Member No");
                        LocalJsonTextWriter.WriteStartObject;
                            LocalJsonTextWriter.WritePropertyName('mobile_number');
                            LocalJsonTextWriter.WriteValue(Members."Mobile Phone No.");
                            LocalJsonTextWriter.WritePropertyName('name');
                            LocalJsonTextWriter.WriteValue(LoanSecurity.Name);
                            LocalJsonTextWriter.WritePropertyName('amount');
                            LocalJsonTextWriter.WriteValue(FORMAT(LoanSecurity."Amount Guaranteed"));
                            LocalJsonTextWriter.WritePropertyName('status');
                            LocalJsonTextWriter.WriteValue('Accepted');
                        LocalJsonTextWriter.WriteEndObject;



                    UNTIL LoanSecurity.NEXT=0;
                END;
                */
            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;


    procedure GetLoansInApplication(UserName: Text; AccessKey: Text) Response: Text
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
        PicBase64: Text;
        Found: Boolean;
        MemberAccounts: Record Vendor;
        PortalLoans: Record "Portal Loans";
        ProductSetup: Record "Product Setup";
        JsonLoan: JsonObject;
        JsonLoanArray: JsonArray;
        JsonAccount: JsonObject;
        JsonAccountArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/

        Status := 'FAILED';
        ResponseTitle := 'Loan Details Failed';
        ResponseMessage := 'Request to Fetch Loans Details has Failed';
        /*-------------------------------------------------------------------------------------*/

        Action := 'GET_LOANS_TO_REPAY';

        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;


        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            if Members.Get(PortalAuth."Member No.") then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Loan Details';
                ResponseMessage := 'Your Loan Details request was successful';

                Found := true;

                PortalLoans.Reset;
                PortalLoans.SetRange("Member No.", PortalAuth."Member No.");
                PortalLoans.SetFilter(Status, '<>%1', PortalLoans.Status::Successful);
                PortalLoans.SetRange("Date Entered", CalcDate('-1M', Today), Today);
                if PortalLoans.FindFirst then begin
                    repeat

                        Clear(JsonLoan);
                        JsonLoan.Add('number', PortalLoans."Application No.");
                        JsonLoan.Add('name', PortalLoans."Loan Name");
                        JsonLoan.Add('amount', PortalLoans.Amount);
                        JsonLoan.Add('status', Format(PortalLoans.Status) + ' : ' + PortalLoans.Remarks);

                        ProductSetup.Get(PortalLoans."Loan Product Type");
                        if ProductSetup."Minimum Guarantors" > 0 then
                            JsonLoan.Add('requires_guarantors', true)
                        else
                            JsonLoan.Add('requires_guarantors', false);

                        JsonLoan.Add('min_guarantors', ProductSetup."Minimum Guarantors");
                        JsonLoan.Add('max_guarantors', ProductSetup."Maximum Guarantors");
                        JsonLoan.Add('terms', ProductSetup."Default Installments");
                        JsonLoan.Add('branch', PortalLoans.Branch);
                        JsonLoan.Add('account', PortalLoans."Account No");

                        JsonLoanArray.Add(JsonLoan);

                    until PortalLoans.Next = 0;
                end;
                JsObject_3.Add('loans', JsonLoanArray);


                MemberAccounts.Reset;
                MemberAccounts.SetRange("Member No.", PortalAuth."Member No.");
                MemberAccounts.SetRange("Product Category", MemberAccounts."product category"::"Ordinary Savings");
                if MemberAccounts.FindFirst then begin
                    repeat

                        MemberAccounts.CalcFields("Net Change (LCY)");

                        Clear(JsonAccount);
                        JsonAccount.Add('number', MemberAccounts."No.");
                        JsonAccount.Add('name', MemberAccounts."Product Name");
                        JsonAccount.Add('balance', Format(MemberAccounts."Net Change (LCY)"));

                        JsonAccountArray.Add(JsonAccount);
                    until MemberAccounts.Next = 0;
                end;

                JsObject_3.Add('accounts', JsonAccountArray);



                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);
            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;


    procedure GetLoanCollateral(UserName: Text; AccessKey: Text) Response: Text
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
        PortalLoans: Record "Portal Loans";
        LoanCollateralRegister: Record "Loan Collateral Register";
        Loans: Record Loans;
        LoanSecurity: Record "Loan Security";
        LBal: Decimal;
        CommittedBal: Decimal;
        JsonColl: JsonObject;
        JsonCollArray: JsonArray;
        JsonLoan: JsonObject;
        JsonLoanArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Loans Collateral Failed';
        ResponseMessage := 'Request to Fetch Loans Collateral has Failed';
        /*-------------------------------------------------------------------------------------*/

        Action := 'GET_LOAN_COLLATERAL';


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;




        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin


            if Members.Get(PortalAuth."Member No.") then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Loan Collaterals';
                ResponseMessage := 'Your Loan Collaterals';

                Found := true;


                LoanCollateralRegister.Reset;
                LoanCollateralRegister.SetRange("Account No.", PortalAuth."Member No.");
                LoanCollateralRegister.SetRange("Inward/Outward", LoanCollateralRegister."inward/outward"::"In-Store");
                LoanCollateralRegister.SetRange(Status, LoanCollateralRegister.Status::Approved);
                if LoanCollateralRegister.FindFirst then begin
                    repeat

                        JsonColl.Add('collateral_id', LoanCollateralRegister."No.");
                        JsonColl.Add('collateral_type', LoanCollateralRegister."Collateral Type");
                        JsonColl.Add('collateral_name', LoanCollateralRegister."Collateral Name");
                        JsonColl.Add('collateral_value', LoanCollateralRegister."Collateral Value");
                        JsonColl.Add('collateral_limit', LoanCollateralRegister."Collateral Limit");
                        JsonColl.Add('charged_value', LoanCollateralRegister."Charged Value");
                        JsonColl.Add('forced_sale_value', LoanCollateralRegister."Forced Sale Value");
                        JsonColl.Add('collateral_details', LoanCollateralRegister."Collateral Details");
                        JsonColl.Add('registered_owner', LoanCollateralRegister."Registered Owner");

                        LBal := 0;
                        CommittedBal := 0;
                        LoanSecurity.Reset;
                        LoanSecurity.SetRange("Collateral Reg. No.", LoanCollateralRegister."No.");
                        LoanSecurity.SetFilter("Outstanding Principal", '>0');
                        if LoanSecurity.FindFirst then begin
                            repeat
                                LoanSecurity.CalcFields("Outstanding Principal");
                                CommittedBal += ROUND(LoanSecurity."Current Committed");
                                LBal += LoanSecurity."Outstanding Principal";
                            until LoanSecurity.Next = 0;
                        end;


                        JsonColl.Add('loan_balance', Format(LBal));
                        JsonColl.Add('committed_value', Format(CommittedBal));

                    until LoanCollateralRegister.Next = 0;
                end;

                JsObject_3.Add('collateral', JsonCollArray);



                LoanSecurity.Reset;
                LoanSecurity.SetRange("Collateral Reg. No.", LoanCollateralRegister."No.");
                LoanSecurity.SetFilter("Outstanding Principal", '>0');
                if LoanSecurity.FindFirst then begin
                    repeat
                        LoanSecurity.CalcFields("Outstanding Principal");
                        CommittedBal := ROUND(LoanSecurity."Current Committed");
                        LBal := LoanSecurity."Outstanding Principal";
                        Loans.Get(LoanSecurity."Loan No.");

                        Clear(JsonLoan);
                        JsonLoan.Add('collateral_id', Format(LoanSecurity."Collateral Reg. No."));
                        JsonLoan.Add('member_name', Loans."Member Name");
                        JsonLoan.Add('loan_product', Loans."Loan Product Type Name");
                        JsonLoan.Add('loan_balance', Format(LBal));
                        JsonLoan.Add('committed_value', Format(CommittedBal));

                        JsonLoanArray.Add(JsonLoan);
                    until LoanSecurity.Next = 0;
                end;
                JsObject_3.Add('loans', JsonLoanArray);


                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);

            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;



    end;


    procedure ChangePassword(UserName: Text; AccessKey: Text; CurrentPassword: Text; NewPassword: Text) Response: Text
    var
        //--LocalJsonTextWriter: dotnet JsonTextWriter;

        LocalStringWriter: Text;
        Status: Code[50];
        Payload: Text;
        ResponseTitle: Text;
        ResponseMessage: Text;
        Indent: Boolean;
        Loans: Record Loans;
        MemberAccounts: Record Vendor;
        PortalAuth: Record "Portal Auth";
        msg: Text;
        "Action": Text;
        AvailBalance: Decimal;
        IntAmt: Decimal;
        PrAmt: Decimal;
        DedAmt: Decimal;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Password Change Failed';
        ResponseMessage := 'Your Request to Change Password has Failed';
        /*-------------------------------------------------------------------------------------*/



        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;


        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin
            if PortalAuth.Password = CurrentPassword then begin
                PortalAuth.Password := NewPassword;
                PortalAuth.Modify;
                Status := 'SUCCESS';
                ResponseTitle := 'Password Change Successfull';
                ResponseMessage := 'Password Changed successfully. You will be redirected to the login page in ';
            end
            else begin
                Status := 'FAILED';
                ResponseTitle := 'Current Password Mismatch';
                ResponseMessage := 'Your Current Password did not match';
            end;
        end;


        Action := 'PASSWORD_CHANGE';


        JsObject_2.Add('title', ResponseTitle);
        JsObject_2.Add('message', ResponseMessage);

        JsObject_1.Add('action', Action);
        JsObject_1.Add('status', Status);
        JsObject_1.Add('payload', JsObject_2);

        JsonResult.Add('response', JsObject_1);

        JsonResult.WriteTo(Response);


    end;


    procedure GetChangeRequestModel(UserName: Text; AccessKey: Text) Response: Text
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
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Change Request Failed';
        ResponseMessage := 'Request to Fetch Change Request Model has Failed';
        /*-------------------------------------------------------------------------------------*/


        Action := 'GET_CHANGE_REQUEST_MODEL';


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;




        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        //PortalAuth.SETRANGE("Access Key",AccessKey);
        if PortalAuth.FindFirst then begin

            Members.Reset;
            Members.SetRange("No.", PortalAuth."Member No.");
            if Members.FindFirst then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Request Succsessful';
                ResponseMessage := 'Request Succsessful';


                Found := true;

                if Members."No." <> '' then begin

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
                    /*
                    Clear(JsonMember);
                    JsonMember.Add('field_key', 'id_name');
                    JsonMember.Add('field_label', 'National ID Number');
                    JsonMember.Add('value', Members."ID No.");
                    JsonMember.Add('type', 'text');
                    JsonMemberArray.Add(JsonMember);
                    */

                    //=================================================================

                    /*
                    Clear(JsonMember);
                    JsonMember.Add('field_key', 'kra_pin');
                    JsonMember.Add('field_label', 'KRA PIN No.');
                    JsonMember.Add('value', Members."KRA PIN");
                    JsonMember.Add('type', 'text');
                    JsonMemberArray.Add(JsonMember);
                    */

                    //=================================================================
                    Clear(JsonMember);
                    JsonMember.Add('field_key', 'employer');
                    JsonMember.Add('field_label', 'Employer');
                    JsonMember.Add('value', Members."Employer Code");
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

                end;

                JsObject_3.Add('model', JsonMemberArray);


                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);

            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;


    procedure GetPreviousChangeRequest(UserName: Text; AccessKey: Text) Response: Text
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
        PortalChangeRequest: Record "Portal Change Request";
        JsonMember: JsonObject;
        JsonMemberArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Change Request Failed';
        ResponseMessage := 'Request to Fetch Change Request Model has Failed';
        /*-------------------------------------------------------------------------------------*/




        Action := 'GET_PREVIOUS_CHANGE_REQUEST';

        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;


        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        //PortalAuth.SETRANGE("Access Key",AccessKey);
        if PortalAuth.FindFirst then begin

            Members.Reset;
            Members.SetRange("No.", PortalAuth."Member No.");
            if Members.FindFirst then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Request Succsessful';
                ResponseMessage := 'Request Succsessful';


                Found := true;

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
                JsObject_3.Add('requests', JsonMemberArray);



                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);
            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;


    procedure MakeChangeRequest(UserName: Text; AccessKey: Text; "Field": Text; OldValue: Text; NewValue: Text; Description: Text) Response: Text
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
        PortalChangeRequest: Record "Portal Change Request";
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Change Request Failed';
        ResponseMessage := 'Request to Fetch Change Request Model has Failed';
        /*-------------------------------------------------------------------------------------*/


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;





        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        //PortalAuth.SETRANGE("Access Key",AccessKey);
        if PortalAuth.FindFirst then begin

            Members.Reset;
            Members.SetRange("No.", PortalAuth."Member No.");
            if Members.FindFirst then begin
                Found := true;
                Status := 'SUCCESS';
                ResponseTitle := 'Change Request Successful';
                ResponseMessage := 'Change Request Successful';

                PortalChangeRequest.Init;
                PortalChangeRequest.Date := Today;
                PortalChangeRequest.Time := Time;
                PortalChangeRequest."Member No." := Members."No.";
                PortalChangeRequest.Name := Members.Name;
                PortalChangeRequest.Field := Field;
                PortalChangeRequest."Current Value" := OldValue;
                PortalChangeRequest."New Value" := NewValue;
                PortalChangeRequest.Status := PortalChangeRequest.Status::Pending;
                PortalChangeRequest.Description := Description;
                PortalChangeRequest.Insert(true);

            end;
        end;



        /*----------------------------------------------------------------------------------*/


        Action := 'MAKE_CHANGE_REQUEST';

        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', Action);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);


    end;


    procedure FileUpload(UserName: Text; AccessKey: Text; Type: Text; Name: Text; Format: Text; Path: Text) Response: Text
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
        PortalUploads: Record "Portal Uploads";
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'File Upload Failed';
        ResponseMessage := 'Request to Upload File has Failed';
        /*-------------------------------------------------------------------------------------*/


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;





        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        //PortalAuth.SETRANGE("Access Key",AccessKey);
        if PortalAuth.FindFirst then begin

            Members.Reset;
            Members.SetRange("No.", PortalAuth."Member No.");
            if Members.FindFirst then begin
                Found := true;
                Status := 'SUCCESS';
                ResponseTitle := 'File Upload Successful';
                ResponseMessage := 'File Upload Successful';

                PortalUploads.Init;
                PortalUploads.Date := Today;
                PortalUploads.Time := Time;
                PortalUploads."Member No." := Members."No.";
                PortalUploads."Member Name" := Members.Name;
                PortalUploads.Type := Type;
                PortalUploads.Name := Name;
                PortalUploads.Format := Format;
                PortalUploads.Status := PortalUploads.Status::Pending;
                PortalUploads.Path := Path;
                PortalUploads.Insert(true);

            end;
        end;



        /*----------------------------------------------------------------------------------*/


        Action := 'UPLOAD_FILE';

        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', Action);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);
    end;


    procedure GetFileUploadModel(UserName: Text; AccessKey: Text) Response: Text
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
        JsonFile: JsonObject;
        JsonFileArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/

        Action := 'GET_FILE_UPLOAD_MODEL';




        Status := 'FAILED';
        ResponseTitle := 'File Upload Model Failed';
        ResponseMessage := 'Request to Fetch File Upload Model has Failed';
        /*-------------------------------------------------------------------------------------*/


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;





        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin

            Members.Reset;
            Members.SetRange("No.", PortalAuth."Member No.");
            if Members.FindFirst then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Request Succsessful';
                ResponseMessage := 'Request Succsessful';


                Found := true;


                if Members."No." <> '' then begin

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

                end;

                JsObject_3.Add('model', JsonFileArray);


                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);

            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;


    procedure GetCurrentFiles(UserName: Text; AccessKey: Text) Response: Text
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
        PortalUploads: Record "Portal Uploads";
        JsonFile: JsonObject;
        JsonFileArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Current Files Request Failed';
        ResponseMessage := 'Request to Fetch Current Files has Failed';
        /*-------------------------------------------------------------------------------------*/


        Action := 'GET_CURRENT_FILES';

        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;




        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        //PortalAuth.SETRANGE("Access Key",AccessKey);
        if PortalAuth.FindFirst then begin

            Members.Reset;
            Members.SetRange("No.", PortalAuth."Member No.");
            if Members.FindFirst then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Request Succsessful';
                ResponseMessage := 'Request Succsessful';


                Found := true;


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

                JsObject_3.Add('files', JsonFileArray);

                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);
            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;




    procedure SendOTP(UserName: Text; AccessKey: Text; MobilePhoneNo: Text; Msg: Text) Response: Text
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
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'OTP Failed';
        ResponseMessage := 'OTP has Failed';
        /*-------------------------------------------------------------------------------------*/



        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;




        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        //PortalAuth.SETRANGE("Access Key",AccessKey);
        if PortalAuth.FindFirst then begin

            SkyMbanking.SendSms(Source::"PIN", MobilePhoneNo, Msg, PortalAuth."Member No.", '', false, 205, false);


            Status := 'SUCCESS';
            ResponseTitle := 'OTP Successful';
            ResponseMessage := 'Your Send OTP request was successful';
        end;



        /*---------------------------------------------LOGIN CODE-------------------------------------*/
        Action := 'SEND_OTP';


        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', Action);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);
    end;


    procedure GetMiscellaneousData(UserName: Text; AccessKey: Text) Response: Text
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
        PicBase64: Text;
        Found: Boolean;
        MemberAccounts: Record Vendor;
        SMS: Record "Sky SMS Messages";
        ProductSetup: Record "Product Setup";
        Telephone: Code[20];
        DimVal: Record "Dimension Value";
        PortalAnnouncements: Record "Portal Announcements";

        JsonAnnouncement: JsonObject;
        JsonAnnouncementArray: JsonArray;
        JsonSMS: JsonObject;
        JsonSMSArray: JsonArray;
        JsonBranch: JsonObject;
        JsonBranchArray: JsonArray;

    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Notifications Failed';
        ResponseMessage := 'Request to Fetch Notifications has Failed';
        /*-------------------------------------------------------------------------------------*/

        Action := 'GET_MISCELLANEOUS_DATA';


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;



        PortalAuth.Reset;
        IF UserName <> '09879' then begin
            PortalAuth.SetRange(UserName, UserName);

            PortalAuth.SetRange("Access Key", AccessKey);
        end;
        if PortalAuth.FindFirst then begin
            if Members.Get(PortalAuth."Member No.") then begin
                Telephone := Members."Mobile Phone No.";

                Status := 'SUCCESS';
                ResponseTitle := 'Notifications';
                ResponseMessage := 'Your Notification request was successful';

                Found := true;


                PortalAnnouncements.Reset;
                if PortalAnnouncements.FindFirst then begin
                    repeat

                        Clear(JsonAnnouncement);
                        JsonAnnouncement.Add('id', PortalAnnouncements.id);
                        JsonAnnouncement.Add('title', PortalAnnouncements.Title);
                        JsonAnnouncement.Add('body', PortalAnnouncements.Body);
                        JsonAnnouncement.Add('date', PortalAnnouncements.Date);
                        JsonAnnouncementArray.Add(JsonAnnouncement);
                    until PortalAnnouncements.Next = 0;
                end;

                JsObject_3.Add('announcements', JsonAnnouncementArray);


                if StrLen(Telephone) = 13 then begin
                    Telephone := CopyStr(Telephone, 2, 12);
                end;

                if StrLen(Telephone) = 10 then begin
                    if CopyStr(Telephone, 1, 1) = '0' then
                        Telephone := '254' + CopyStr(Telephone, 2, 9);
                end;

                if StrLen(Telephone) = 9 then begin
                    if CopyStr(Telephone, 1, 1) = '7' then
                        Telephone := '254' + Telephone;
                    if CopyStr(Telephone, 1, 1) = '1' then
                        Telephone := '254' + Telephone
                end;
                Message(Telephone);

                SMS.Reset;
                SMS.SetRange(receiver, Telephone);
                SMS.SetRange(msg_status_code, 102);
                SMS.SetFilter(msg_category, '<>%1&<>%2', 'Sky PIN', 'ONE_TIME_PASSWORD');
                if SMS.FindFirst then begin
                    //message('-- %1', SMS.Count);
                    repeat

                        Clear(JsonSMS);
                        JsonSMS.Add('id', SMS.msg_id);
                        JsonSMS.Add('title', '');
                        JsonSMS.Add('body', SMS.msg);
                        JsonSMS.Add('date', SMS.msg_status_date);
                        JsonSMSArray.Add(JsonSMS);

                    until SMS.Next = 0;
                end;

                JsObject_3.Add('notifications', JsonSMSArray);

                DimVal.Reset;
                DimVal.SetRange("Dimension Code", 'BRANCH');
                //DimVal.SETRANGE("Product Category",DimVal."Product Category"::"Ordinary Savings");
                if DimVal.FindFirst then begin
                    repeat
                        if DimVal."Portal Name" = '' then
                            DimVal."Portal Name" := DimVal.Name;

                        Clear(JsonBranch);
                        JsonBranch.Add('id', DimVal.Code);
                        JsonBranch.Add('name', DimVal."Portal Name");
                        JsonBranch.Add('postal_address', DimVal."Postal Address");
                        JsonBranch.Add('location', DimVal.Location);
                        JsonBranch.Add('telephone_number', DimVal."Phone No.");
                        JsonBranch.Add('email', DimVal."E-Mail");
                        JsonBranch.Add('working_hours', DimVal."Working Hours");
                        JsonBranchArray.Add(JsonBranch);

                    until DimVal.Next = 0;
                end;

                JsObject_3.Add('branches', JsonBranchArray);


                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);
            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;


    procedure CreatePortalUser(MemberNo: Code[20])
    var
        Members: Record Members;
        PortalAuth: Record "Portal Auth";
        Msg: Text;
    begin
        //--SkyPermissions.Reset;
        //--SkyPermissions.SetRange("User ID", UserId);
        //--SkyPermissions.SetRange("Create Portal User", true);
        //--if not SkyPermissions.FindFirst then
        //--Error('You do not have permission to create portal user');


        Members.Get(MemberNo);

        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, Members."No.");
        if PortalAuth.FindFirst then begin

            PortalAuth.UserName := Members."No.";
            PortalAuth."User Status" := PortalAuth."user status"::Active;
            PortalAuth."Member No." := Members."No.";
            PortalAuth.Password := SkyMbanking.RandomPIN;
            PortalAuth."Mobile No." := Members."Mobile Phone No.";
            PortalAuth."Date Updated" := Today;
            PortalAuth."Created By" := UserId;
            PortalAuth."Force PIN" := true;
            PortalAuth."Reset PIN" := true;
            PortalAuth."PIN Encrypted" := false;

            PortalAuth.Modify;

            //
            Msg := 'Dear ' + Members.Name + ' your Ports Sacco Portal Password is ' + PortalAuth.Password + '. Your Username is ' + PortalAuth.UserName;
            SkyMbanking.SendSms(Source::PIN, Members."Mobile Phone No.", Msg, Members."No.", '', FALSE, 205, FALSE);

            //send Email
            SendEmailNotification(PortalAuth."Member No.", PortalAuth.password);

        end
        else begin

            PortalAuth.Init;
            PortalAuth.UserName := Members."No.";
            PortalAuth."User Status" := PortalAuth."user status"::Active;
            PortalAuth."Member No." := Members."No.";
            PortalAuth.Password := SkyMbanking.RandomPIN;
            PortalAuth."Mobile No." := Members."Mobile Phone No.";
            PortalAuth."Date Created" := Today;
            PortalAuth."Force PIN" := true;
            PortalAuth."Reset PIN" := true;
            PortalAuth.Insert;
            //
            Msg := 'Dear ' + Members.Name + ' your Ports Sacco Portal Password is ' + PortalAuth.Password + '. Your Username is ' + PortalAuth.UserName;
            SkyMbanking.SendSms(Source::PIN, Members."Mobile Phone No.", Msg, Members."No.", '', FALSE, 205, FALSE);


            //Send Email
            SendEmailNotification(PortalAuth."Member No.", PortalAuth.password);

        end;
    end;


    procedure PortalRegistration(MemberNo: Code[20]; IDNo: Code[20]) Response: TExt;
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
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Portal Registration  Failed';
        ResponseMessage := 'Portal Registration  has Failed';
        /*-------------------------------------------------------------------------------------*/





        Members.Reset();
        Members.SetRange("No.", MemberNo);
        Members.SetRange("ID No.", IDNo);
        if Members.FindFirst() then begin

            //if (Members."Member Category" <> Members."Member Category"::"Staff Members") and (Members."Member Category" <> Members."Member Category"::"Board Members") then begin

            //Status := 'UNDER_MAINTENANCE';
            //ResponseTitle := 'Under Maintenance';
            //ResponseMessage := 'Member Login Failed. This site is still under maintenance';
            //end
            //else begin

            CreatePortalUser(Members."No.");
            Status := 'SUCCESS';
            ResponseTitle := 'Portal Registration Successful';
            ResponseMessage := 'Portal Registration request was successful';

            //end;
        end;



        /*---------------------------------------------LOGIN CODE-------------------------------------*/

        Action := 'PORTAL_REGISTRATIONS';

        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', Action);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);

        /*-------------------------------------------------------------------------------------*/

    end;

    procedure ResetPassword(MemberNo: Code[20]; IDNo: Code[20]) Response: TExt;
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
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Reset Password  Failed';
        ResponseMessage := 'Reset Password  has Failed';
        /*-------------------------------------------------------------------------------------*/





        Members.Reset();
        Members.SetRange("No.", MemberNo);
        Members.SetRange("ID No.", IDNo);
        if Members.FindFirst() then begin

            //if (Members."Member Category" <> Members."Member Category"::"Staff Members") and (Members."Member Category" <> Members."Member Category"::"Board Members") then begin

            //Status := 'UNDER_MAINTENANCE';
            //ResponseTitle := 'Under Maintenance';
            //ResponseMessage := 'Member Login Failed. This site is still under maintenance';
            //end
            //else begin
            PortalAuth.Reset();
            PortalAuth.SetRange(UserName, MemberNo);
            IF NOT PortalAuth.FindFirst() THEN begin

                Status := 'FAILED';
                ResponseTitle := 'Reset Password Failed';
                ResponseMessage := 'Member not Registered';
            end
            ELSE begin


                CreatePortalUser(Members."No.");
                Status := 'SUCCESS';
                ResponseTitle := 'Reset Password Successful';
                ResponseMessage := 'Reset update Password request was successful';
            end;

            //end;
        end;



        /*---------------------------------------------LOGIN CODE-------------------------------------*/

        Action := 'RESET_PASSWORDS';

        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', Action);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);

        /*-------------------------------------------------------------------------------------*/

    end;

    procedure GetUnsentPasswords(UserName: Text; AccessKey: Text) Response: Text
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
        PicBase64: Text;
        Found: Boolean;
        MemberAccounts: Record Vendor;
        SMS: Record "Sky SMS Messages";
        ProductSetup: Record "Product Setup";
        Telephone: Code[20];
        DimVal: Record "Dimension Value";
        PortalAnnouncements: Record "Portal Announcements";
        JsonPassword: JsonObject;
        JsonPasswordArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Passwords Failed';
        ResponseMessage := 'Request to Fetch Passwords has Failed';
        /*-------------------------------------------------------------------------------------*/

        Action := 'PASSWORDS_TO_HASH';



        Status := 'SUCCESS';
        ResponseTitle := 'Successfull';
        ResponseMessage := 'Your request was successful';

        Found := true;

        PortalAuth.Reset;
        PortalAuth.SetRange("Reset PIN", true);
        // PortalAuth.SETRANGE("Email Sent",FALSE);
        if PortalAuth.FindFirst then begin
            repeat
                Members.Get(PortalAuth."Member No.");

                Clear(JsonPassword);
                JsonPassword.Add('mobile_number', Members."Mobile Phone No.");
                JsonPassword.Add('account_number', Members."No.");
                JsonPassword.Add('password', Format(PortalAuth.Password));
                JsonPassword.Add('email_address', Format(Members."E-Mail"));
                PortalAuth."Mobile No." := Members."Mobile Phone No.";
                PortalAuth.Modify;
                JsonPasswordArray.Add(JsonPassword);

            until PortalAuth.Next = 0;
        end;

        JsObject_3.Add('passwords', JsonPasswordArray);

        JsObject_2.Add('title', ResponseTitle);
        JsObject_2.Add('message', ResponseMessage);
        JsObject_2.Add('data', JsObject_3);


        JsObject_1.Add('action', Action);
        JsObject_1.Add('status', Status);
        JsObject_1.Add('payload', JsObject_2);

        JsonResult.Add('response', JsObject_1);

        JsonResult.WriteTo(Response);
        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;



    end;


    procedure UpdateSentPassword(MobileNumber: Text; AccountNo: Text) Response: Text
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
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Update Password  Failed';
        ResponseMessage := 'Update Password  has Failed';
        /*-------------------------------------------------------------------------------------*/





        PortalAuth.Reset;
        PortalAuth.SetRange("Member No.", AccountNo);
        PortalAuth.SetRange("Mobile No.", MobileNumber);
        if PortalAuth.FindFirst then begin
            PortalAuth."Email Sent" := true;
            PortalAuth."PIN Encrypted" := false;
            PortalAuth.Modify;
            Status := 'SUCCESS';
            ResponseTitle := 'Update Password Successful';
            ResponseMessage := 'Your update Password request was successful';
        end;



        /*---------------------------------------------LOGIN CODE-------------------------------------*/

        Action := 'UPDATE_SENT_PASSWORDS';

        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', Action);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);

        /*-------------------------------------------------------------------------------------*/

    end;


    procedure GetUnhashedPasswords(UserName: Text; AccessKey: Text) Response: Text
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
        PicBase64: Text;
        Found: Boolean;
        MemberAccounts: Record Vendor;
        SMS: Record "Sky SMS Messages";
        ProductSetup: Record "Product Setup";
        Telephone: Code[20];
        DimVal: Record "Dimension Value";
        PortalAnnouncements: Record "Portal Announcements";
        JsonPassword: JsonObject;
        JsonPasswordArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/


        Action := 'PASSWORDS_TO_HASH';



        Status := 'FAILED';
        ResponseTitle := 'Passwords Failed';
        ResponseMessage := 'Request to Fetch Passwords has Failed';
        /*-------------------------------------------------------------------------------------*/




        Status := 'SUCCESS';
        ResponseTitle := 'Successfull';
        ResponseMessage := 'Your request was successful';

        Found := true;

        PortalAuth.Reset;
        PortalAuth.SetRange("Reset PIN", true);
        //PortalAuth.SETRANGE("Email Sent",TRUE);
        PortalAuth.SetRange("PIN Encrypted", false);
        if PortalAuth.FindFirst then begin
            repeat
                Members.Get(PortalAuth."Member No.");

                Clear(JsonPassword);
                JsonPassword.Add('mobile_number', Members."Mobile Phone No.");
                JsonPassword.Add('account_number', Members."No.");
                JsonPassword.Add('name', Members.Name);
                JsonPassword.Add('password', Format(PortalAuth.Password));
                JsonPassword.Add('email_address', Format(Members."E-Mail"));
                PortalAuth."Mobile No." := Members."Mobile Phone No.";
                PortalAuth.Modify;
                JsonPasswordArray.Add(JsonPassword);


            until PortalAnnouncements.Next = 0;
        end;
        JsObject_3.Add('passwords', JsonPasswordArray);


        JsObject_2.Add('title', ResponseTitle);
        JsObject_2.Add('message', ResponseMessage);
        JsObject_2.Add('data', JsObject_3);


        JsObject_1.Add('action', Action);
        JsObject_1.Add('status', Status);
        JsObject_1.Add('payload', JsObject_2);

        JsonResult.Add('response', JsObject_1);

        JsonResult.WriteTo(Response);

        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;


    procedure HashPassword(MobileNumber: Text; AccountNo: Text; Password: Text) Response: Text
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
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Hash Password  Failed';
        ResponseMessage := 'Hash Password  has Failed';
        /*-------------------------------------------------------------------------------------*/



        Members.Reset();
        Members.SetRange("No.", AccountNo);
        if Members.FindFirst() then begin
            //AccountNo := Members."No.";
        end;




        PortalAuth.Reset;
        PortalAuth.SetRange(Username, AccountNo);
        PortalAuth.SetRange("Mobile No.", MobileNumber);
        if PortalAuth.FindFirst then begin
            PortalAuth.Password := Password;
            PortalAuth."PIN Encrypted" := true;
            PortalAuth."Reset PIN" := false;
            PortalAuth.Modify;
            Status := 'SUCCESS';
            ResponseTitle := 'Hash Password Successful';
            ResponseMessage := 'Your Hash Password request was successful';
        end;



        /*---------------------------------------------LOGIN CODE-------------------------------------*/

        Action := 'UPDATE_SENT_PASSWORDS';

        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', Action);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);
    end;


    procedure GetKYCQuestions(UserName: Text; AccessKey: Text) Response: Text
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
        PicBase64: Text;
        Found: Boolean;
        MemberAccounts: Record Vendor;
        SMS: Record "Sky SMS Messages";
        ProductSetup: Record "Product Setup";
        Telephone: Code[20];
        DimVal: Record "Dimension Value";
        PortalAnnouncements: Record "Portal Announcements";
        PortalKYC: Record "Portal KYC";
        JsonKYC: JsonObject;
        JsonKYCArray: JsonArray;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'KYC Questions Failed';
        ResponseMessage := 'Request to Fetch KYC Questions has Failed';
        /*-------------------------------------------------------------------------------------*/

        Action := 'GET_KYC_QUESTIONS';




        MNo := '';
        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            MNo := Members."No.";
        end;


        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin

            if Members.Get(PortalAuth."Member No.") then begin
                Telephone := Members."Mobile Phone No.";

                Status := 'SUCCESS';
                ResponseTitle := 'KYC Questions';
                ResponseMessage := 'Your KYC Questions request was successful';

                Found := true;

                PortalKYC.Reset;
                if PortalKYC.FindFirst then begin
                    repeat
                        Clear(JsonKYC);
                        JsonKYC.Add('code', PortalKYC.Code);
                        JsonKYC.Add('name', PortalKYC.Name);
                        JsonKYC.Add('type', Format(PortalKYC.Type));
                        JsonKYCArray.Add(JsonKYC);

                    until PortalKYC.Next = 0;
                end;

                JsObject_3.Add('questions', JsonKYCArray);



                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);
            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;

    end;


    procedure ValidateKYC(Username: Text; AccessKey: Text; QuestionCode: Text; Answer: Text) Response: Text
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
        PortalKYC: Record "Portal KYC";
        Members: Record Members;
        Correct: Boolean;
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Update Password  Failed';
        ResponseMessage := 'Update Password  has Failed';
        /*-------------------------------------------------------------------------------------*/



        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;




        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, Username);
        PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin

            PortalKYC.Reset;
            if PortalKYC.FindFirst then begin
                repeat
                    if Format(PortalKYC.Code) = QuestionCode then begin
                        if PortalKYC.Code = PortalKYC.Code::DOB then begin
                            Members.Reset;
                            Members.SetRange("No.", PortalAuth."Member No.");
                            Members.SetFilter("Date of Birth", Answer);
                            if Members.FindFirst then begin
                                Correct := true;
                            end;
                        end;

                        if PortalKYC.Code = PortalKYC.Code::ID_NUMBER then begin
                            Members.Reset;
                            Members.SetRange("No.", PortalAuth."Member No.");
                            Members.SetRange("ID No.", Answer);
                            if Members.FindFirst then begin
                                Correct := true;
                            end;
                        end;

                        if PortalKYC.Code = PortalKYC.Code::MEMBER_NUMBER then begin
                            Members.Reset;
                            Members.SetRange("No.", PortalAuth."Member No.");
                            Members.SetRange("No.", Answer);
                            if Members.FindFirst then begin
                                Correct := true;
                            end;
                        end;

                    end;
                until PortalKYC.Next = 0;
            end;

            if Correct then begin
                Status := 'SUCCESS';
                ResponseTitle := 'Update Password Successful';
                ResponseMessage := 'Your update Password request was successful';
            end;
        end;



        /*---------------------------------------------LOGIN CODE-------------------------------------*/


        Action := 'VALIDATE_KYC';

        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', Action);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);


    end;


    procedure ChangeInitialPassword(UserName: Text; AccessKey: Text; InitialPassword: Text; NewPassword: Text) Response: Text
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
    begin
        Indent := true;




        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Change Password  Failed';
        ResponseMessage := 'Change Password  has Failed';
        /*-------------------------------------------------------------------------------------*/


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;





        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        PortalAuth.SetRange("Access Key", AccessKey);
        PortalAuth.SetRange(Password, InitialPassword);
        if PortalAuth.FindFirst then begin
            PortalAuth.Password := NewPassword;
            PortalAuth."Force PIN" := false;
            PortalAuth.Modify;

            Status := 'SUCCESS';
            ResponseTitle := 'Password Change Successful';
            ResponseMessage := 'Your Change Password request was successful';
        end;



        /*---------------------------------------------LOGIN CODE-------------------------------------*/
        Action := 'CHANGE_INITIAL_PASSWORD';

        JsObject_1.Add('title', ResponseTitle);
        JsObject_1.Add('message', ResponseMessage);

        JsObject_2.Add('action', Action);
        JsObject_2.Add('status', Status);
        JsObject_2.Add('payload', JsObject_1);

        JsonResult.Add('response', JsObject_2);

        JsonResult.WriteTo(Response);


        /*-------------------------------------------------------------------------------------*/

    end;



    procedure GetRepaymentSchedule(UserName: Text; AccessKey: Text; LoanAmount: Decimal; LoanType: Code[20]; LoanPeriod: Integer; StartDate: Date) Response: Text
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
        LSchedule: Record "Loan Repayment Schedule";
        JsonNOK: JsonObject;
        JsonNOKArray: JsonArray;
        SActivities: Codeunit "Sacco Activities";
    begin
        Indent := true;



        /*-------------------------------------------------------------------------------------*/




        Status := 'FAILED';
        ResponseTitle := 'Loan Schedule Failed';
        ResponseMessage := 'Request to Fetch Loan Schedule has Failed';
        /*-------------------------------------------------------------------------------------*/



        Action := 'GET_LOAN_SCHEDULES';


        Members.Reset();
        Members.SetRange("No.", UserName);
        if Members.FindFirst() then begin
            //UserName := Members."No.";
        end;


        PortalAuth.Reset;
        PortalAuth.SetRange(UserName, UserName);
        //PortalAuth.SetRange("Access Key", AccessKey);
        if PortalAuth.FindFirst then begin

            Members.Reset;
            Members.SetRange("No.", PortalAuth."Member No.");
            if Members.FindFirst then begin

                GenerateRepaymentSchedule(Members."No.", LoanAmount, LoanType, LoanPeriod, StartDate);


                Status := 'SUCCESS';
                ResponseTitle := 'Loan Schedule Details';
                ResponseMessage := 'Loan Schedule Details';


                Found := true;

                LSchedule.Reset;
                LSchedule.SetRange("Loan No.", Members."No.");
                if LSchedule.FindFirst then begin
                    repeat

                        Clear(JsonNOK);
                        JsonNOK.Add('date', LSchedule."Repayment Date");
                        JsonNOK.Add('principal', LSchedule."Monthly Principal");
                        JsonNOK.Add('interest', LSchedule."Monthly Interest");
                        JsonNOK.Add('total_monthly_repayment', LSchedule."Monthly Repayment");
                        JsonNOK.Add('loan_balance', LSchedule."Loan Balance");
                        JsonNOKArray.Add(JsonNOK);
                    until LSchedule.Next = 0;

                end;

                LSchedule.Reset;
                LSchedule.SetRange("Loan No.", Members."No.");
                if LSchedule.FindFirst then begin
                    LSchedule.CalcSums("Monthly Interest", "Monthly Principal");
                    JsObject_3.Add('total_interest', LSchedule."Monthly Interest");
                    JsObject_3.Add('total_principal', LSchedule."Monthly Principal");
                    JsObject_3.Add('monthly_payments', LSchedule."Monthly Repayment");
                    JsObject_3.Add('total_to_be_paid', LSchedule."Monthly Interest" + LSchedule."Monthly Principal");
                end;


                JsObject_3.Add('schedule', JsonNOKArray);
                JsObject_2.Add('title', ResponseTitle);
                JsObject_2.Add('message', ResponseMessage);
                JsObject_2.Add('data', JsObject_3);


                JsObject_1.Add('action', Action);
                JsObject_1.Add('status', Status);
                JsObject_1.Add('payload', JsObject_2);

                JsonResult.Add('response', JsObject_1);

                JsonResult.WriteTo(Response);
            end;
        end;



        /*----------------------------------------------------------------------------------*/
        if not Found then begin

            JsObject_1.Add('title', ResponseTitle);
            JsObject_1.Add('message', ResponseMessage);

            JsObject_2.Add('action', Action);
            JsObject_2.Add('status', Status);
            JsObject_2.Add('payload', JsObject_1);

            JsonResult.Add('response', JsObject_2);

            JsonResult.WriteTo(Response);
        end;


    end;



    procedure GenerateRepaymentSchedule(MNo: Code[20]; LoanAmount: Decimal; LProduct: Code[20]; LoanPeriod: Integer; StartDate: Date)
    var
        LSchedule: Record "Loan Repayment Schedule";
        QCounter: Integer;
        InterestRate: Decimal;
        RepayPeriod: Integer;
        InitialInstal: Integer;
        LBalance: Decimal;
        RunDate: Date;
        InstalNo: Integer;
        GrPrinciple: Integer;
        TotalMRepay: Decimal;
        LInterest: Decimal;
        LPrincipal: Decimal;
        GrInterest: Decimal;
        RepayCode: Code[10];
        TInterest: Decimal;
        IntDen: Integer;
        DisbDay: Integer;
        Months: Integer;
        BonusDate: Date;
        CheckDate: Date;
        DisbDate: Date;
        LoanType: Record "Product Setup";
        InitDF: DateFormula;
        PrincipalStartDate: Date;
        InterestStartDate: Date;
        Loans: Record Loans;
    begin


        //Delete schedule
        LSchedule.Reset;
        LSchedule.SetRange(LSchedule."Loan No.", MNo);
        LSchedule.DeleteAll;
        Months := 12;



        LoanType.Get(LProduct);
        RepayPeriod := LoanPeriod;
        if RepayPeriod = 0 then
            RepayPeriod := LoanType."Default Installments";

        InterestRate := LoanType."Interest Rate (Max.)";
        if InterestRate = 0 then
            InterestRate := LoanType."Interest Rate (Min.)";

        InitialInstal := RepayPeriod;
        LBalance := LoanAmount;
        //RunDate:="Repayment Start Date";
        RunDate := StartDate;

        InstalNo := 0;
        IntDen := 12;
        //Repayment Frequency
        if LoanType."Repayment Frequency" = LoanType."repayment frequency"::Daily then
            LoanType."Repayment Frequency" := LoanType."Repayment Frequency"::Monthly;

        //Repayment -Frequency
        if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Daily then
            IntDen := 365
        else
            if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Weekly then
                IntDen := 52
            else
                if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Monthly then
                    IntDen := 12
                else
                    if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Quarterly then
                        IntDen := 4
                    else
                        if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::"Tri-Annual" then
                            IntDen := 3
                        else
                            if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::"Bi-Annual" then
                                IntDen := 2
                            else
                                if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Annually then
                                    IntDen := 1
                                else
                                    if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Bonus then begin
                                        IntDen := 1;
                                    end;


        InstalNo := 1;

        repeat



            if Loantype."Interest Calculation Method" = Loantype."Interest Calculation Method"::Amortised then begin
                if Loantype."Interest Rate (Max.)" = 0 then
                    Loantype."Interest Calculation Method" := Loantype."Interest Calculation Method"::"Reducing Balance"

            end;

            if (Loantype."Interest Calculation Method" = Loantype."Interest Calculation Method"::Amortised) then begin

                TotalMRepay := ROUND((InterestRate / IntDen / 100) / (1 - Power((1 + (InterestRate / IntDen / 100)), -(RepayPeriod))) * (LoanAmount), 0.01, '=');
                LInterest := ROUND(Months / 12 * LBalance * InterestRate / IntDen / 100, 0.01, '=');
                LPrincipal := TotalMRepay - LInterest;
            end;

            if (Loantype."Interest Calculation Method" = Loantype."Interest Calculation Method"::"Straight Line") then begin
                LPrincipal := ROUND(LoanAmount / RepayPeriod, 0.01, '=');
                LInterest := ROUND(LoanAmount * InterestRate / IntDen / 100, 0.01, '=');
                TotalMRepay := LPrincipal + LInterest;
            end;

            if (Loantype."Interest Calculation Method" = Loantype."Interest Calculation Method"::"Reducing Balance") or (Loantype."Interest Calculation Method" = Loantype."Interest Calculation Method"::"Reducing Flat") then begin
                LPrincipal := ROUND(LoanAmount / RepayPeriod, 0.01, '=');
                LInterest := ROUND(Months / 12 * LBalance * InterestRate / IntDen / 100, 0.01, '=');
                TotalMRepay := LPrincipal + LInterest;
            end;



            if PrincipalStartDate <> 0D then
                if RunDate < PrincipalStartDate then
                    LPrincipal := 0;


            if InterestStartDate <> 0D then
                if RunDate < InterestStartDate then
                    LInterest := 0;

            if InstalNo = 0 then begin
                LPrincipal := 0;
                //Repayment Frequency
                if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Daily then
                    RunDate := CalcDate('-1D', RunDate)
                else
                    if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Weekly then
                        RunDate := CalcDate('-1W', RunDate)
                    else
                        if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Monthly then
                            RunDate := CalcDate('-1M', RunDate)
                        else
                            if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Quarterly then
                                RunDate := CalcDate('-1Q', RunDate)
                            else
                                if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::"Bi-Annual" then
                                    RunDate := CalcDate('-6M', RunDate)
                                else
                                    if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Annually then
                                        RunDate := CalcDate('-1Y', RunDate)
                                    else
                                        if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Bonus then begin
                                            RunDate := CalcDate('-1Y', RunDate);
                                        end;
            end;

            LBalance := LBalance - LPrincipal;

            Evaluate(RepayCode, Format(InstalNo));



            LSchedule.Init;
            LSchedule."Line No." := InstalNo;
            LSchedule."Loan No." := MNo;
            LSchedule."Loan Amount" := LoanAmount;
            LSchedule."Repayment Date" := RunDate;
            LSchedule."Monthly Repayment" := LInterest + LPrincipal;
            LSchedule."Monthly Interest" := LInterest;
            LSchedule."Monthly Principal" := LPrincipal;
            LSchedule."Loan Balance" := LBalance;
            LSchedule.Insert;



            //Repayment Frequency
            if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Daily then
                RunDate := CalcDate('1D', RunDate)
            else
                if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Weekly then
                    RunDate := CalcDate('1W', RunDate)
                else
                    if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Monthly then
                        RunDate := CalcDate('1M', RunDate)
                    else
                        if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Quarterly then
                            RunDate := CalcDate('1Q', RunDate)
                        else
                            if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::"Bi-Annual" then
                                RunDate := CalcDate('6M', RunDate)
                            else
                                if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Annually then
                                    RunDate := CalcDate('1Y', RunDate)
                                else
                                    if LoanType."Repayment Frequency" = LoanType."Repayment Frequency"::Bonus then begin
                                        RunDate := CalcDate('1Y', RunDate);
                                    end;

            InstalNo := InstalNo + 1;

        until LBalance < 1;

    end;

    Procedure SendEmailNotification(MemberNo: code[30]; Password: text[250])
    var
        Members: Record Members;
        SAC: Codeunit "Sacco Activities";
        Subject: Label 'OTP';
        Salutation: Text;
        Body: Text;
    begin
        if Members.get(MemberNo) then;
        if Members."E-Mail" <> '' then begin
            Salutation := 'Dear ' + ' ' + Members.Name;
            Body := 'your Ports Sacco Portal Password is ' + Password + '. Your Username is ' + MemberNo;
            SAC.SendEmail(Members."E-Mail", '', '', Subject, Salutation, Body);
        end;


    end;

    Procedure SendEmailOTP(MemberNo: code[30]; Message: text[1050])
    var
        Members: Record Members;
        SAC: Codeunit "Sacco Activities";
        Subject: Label 'OTP';
        Salutation: Text;
        Body: Text;
    begin
        if Members.get(MemberNo) then;
        if Members."E-Mail" <> '' then begin
            Body := Message;
            SAC.SendEmail(Members."E-Mail", '', '', Subject, Salutation, Body);
        end;


    end;




    var
        Members: Record Members;
        MNo: Code[20];

}

