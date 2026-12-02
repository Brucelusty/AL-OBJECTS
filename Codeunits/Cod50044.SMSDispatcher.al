namespace CentralDB.CentralDB;
using System;

codeunit 50044 SMSDispatcher
{

    SingleInstance = false;
    Subtype = Normal;

    trigger OnRun()
    var
        SkySMS: record "Sky SMS Messages";
        AllowedCompanyName: Text[50];
        saccosetup: Record "Sacco Setup";
    begin
        AllowedCompanyName := 'MASTERWAYS SACCO';
        saccosetup.Get();
        if not saccosetup."Activate SMS" then exit;
        if COMPANYNAME <> AllowedCompanyName then begin
            //Error('This codeunit can only be executed in the company: %1.', AllowedCompanyName);
            exit;
        end;
        SkySMS.Reset();
        SkySMS.SetRange(Posted, false);
        SkySMS.SetRange(Status, SkySMS.Status::Pending);
        if SkySMS.FindSet() then
            repeat
                SendSMS(SkySMS.transaction_id);
            until SkySMS.next = 0;


    end;

    procedure Resendsms()
    var
        SkySMS: record "Sky SMS Messages";
        AllowedCompanyName: Text[50];
        saccosetup: Record "Sacco Setup";
    begin
        AllowedCompanyName := 'MASTERWAYS SACCO';
        saccosetup.Get();
        if not saccosetup."Activate SMS" then exit;
        if COMPANYNAME <> AllowedCompanyName then begin
            //Error('This codeunit can only be executed in the company: %1.', AllowedCompanyName);
            exit;
        end;
        SkySMS.Reset();
        SkySMS.SetRange(Posted, false);
        SkySMS.SetRange(Status, SkySMS.Status::Pending);
        SkySMS.SetRange("SMS Date", Today);
        if SkySMS.FindSet() then
            repeat
                SendSMS(SkySMS.transaction_id);
            until SkySMS.next = 0;


    end;

    procedure SendSMS(transID: Integer)
    var
        SMSMessageRec: Record "Sky SMS Messages";
        HttpClient: HttpClient;
        HttpResponseMessage: HttpResponseMessage;
        HttpRequestMessage: HttpRequestMessage;
        ResponseText: Text;
        URL: Text;
        PassKey: Text;
        ClientID: Text;
        Sender: Text;
        ServiceID: Text;
        PhoneNumber: Text;
        Message: Text;
        ResponseParts: List of [Text];
        Status: Text;
        j: integer;
        SaccoSetup: Record "Sacco Setup";
        JsonObject: JsonObject;
        JsonText: Text;
        Content: HttpContent;
        contentHeaders: HttpHeaders;
        IsSuccessful: Boolean;
        ApiKey: Label '4708eb61e38d1c48cbe9210792c91a5d';
    begin


        if COMPANYNAME <> 'MASTERWAYS SACCO' then begin
            //Error('This codeunit can only be executed in the company: %1.', AllowedCompanyName);
            exit;
        end;

        // FIX: transID 0 used to remove the filter and send EVERY unposted message
        if transID = 0 then
            exit;

        SaccoSetup.get;
        //
        ClientID := SaccoSetup."SMS ClientID"; // Replace with your actual Client ID
        PassKey := ApiKey; // Replace with your actual Pass Key
        Sender := SaccoSetup."SMS Sender"; // Replace with your actual sender name
        ServiceID := SaccoSetup."SMS ServiceID"; // Service ID for sending 

        // Filter unsent messages
        SMSMessageRec.Reset();
        if transID <> 0 then
            SMSMessageRec.SetRange(transaction_id, transID);
        SMSMessageRec.SetRange(Posted, false);
        if SMSMessageRec.FindSet() then begin
            j := 0;
            repeat
                j += 1;

                // FIX: reset request objects for every message (reusing them breaks the 2nd send)
                Clear(JsonObject);
                Clear(JsonText);
                Clear(Content);
                Clear(HttpRequestMessage);
                Clear(HttpResponseMessage);
                Clear(ResponseText);

                PhoneNumber := NormalizePhone(SMSMessageRec.receiver); // FIX: was SMSMessageRec.receiver (unformatted)
                Message := SMSMessageRec.msg;

                // FIX: don't call the API with a bad number - mark it and move on
                if PhoneNumber = '' then begin
                    SMSMessageRec.Posted := false;
                    SMSMessageRec.Response := CopyStr('Invalid phone number: ' + SMSMessageRec.receiver, 1, MaxStrLen(SMSMessageRec.Response));
                    SMSMessageRec.Status := SMSMessageRec.Status::Failed;
                end else begin

                    // Build the JSON object for the request body
                    JsonObject.Add('apikey', PassKey);
                    JsonObject.Add('partnerID', ServiceID);
                    JsonObject.Add('message', Message);
                    JsonObject.Add('shortcode', Sender);
                    JsonObject.Add('mobile', PhoneNumber);

                    // Write the JSON object to a text variable
                    JsonObject.WriteTo(JsonText);

                    // Create a new StringContent from the JSON text
                    Content.WriteFrom(JsonText);

                    Content.GetHeaders(contentHeaders); // Pass HttpHeaders object
                    contentHeaders.Clear();
                    contentHeaders.Add('Content-Type', 'application/json'); // Set Content-Type

                    // Set the HTTP request method to POST
                    HttpRequestMessage.Method := 'POST';

                    // Set the request URI
                    HttpRequestMessage.SetRequestUri('https://quicksms.advantasms.com/api/services/sendsms/');

                    // Add the request content (JSON body)
                    HttpRequestMessage.Content := Content;


                    IsSuccessful := HttpClient.Send(HttpRequestMessage, HttpResponseMessage);

                    // FIX: connection failure - log it instead of crashing
                    if not IsSuccessful then begin
                        SMSMessageRec.Posted := false;
                        SMSMessageRec.Response := CopyStr('Connection error: ' + GetLastErrorText(), 1, MaxStrLen(SMSMessageRec.Response));
                        SMSMessageRec.Status := SMSMessageRec.Status::Failed;
                    end else begin
                        HttpResponseMessage.Content.ReadAs(ResponseText);

                        // Check for 200 OK
                        if HttpResponseMessage.HttpStatusCode = 200 then begin
                            // FIX: Advanta returns JSON, not "phone|Success"
                            if IsAdvantaSuccess(ResponseText) then begin
                                SMSMessageRec.Posted := true;
                                SMSMessageRec.Response := CopyStr(ResponseText, 1, MaxStrLen(SMSMessageRec.Response));
                                SMSMessageRec.Status := SMSMessageRec.Status::"Sent";
                            end else begin
                                SMSMessageRec.Posted := false;
                                SMSMessageRec.Response := CopyStr(ResponseText + ' (Failed)', 1, MaxStrLen(SMSMessageRec.Response));
                                SMSMessageRec.Status := SMSMessageRec.Status::Failed;
                            end;
                        end
                        else begin
                            // FIX: was Error() for 422/400 etc. - that stopped the whole job and hid the reason.
                            // Now the provider's reason is saved on the record and the loop continues.
                            // else if HttpResponseMessage.HttpStatusCode = 422 then begin
                            //     HttpResponseMessage.Content.ReadAs(ResponseText);
                            //     Error('Error 422: Unprocessable Entity. Details: %1', ResponseText);
                            // end else
                            //     Error('Failed to send POST request. Status code: %1', HttpResponseMessage.HttpStatusCode);
                            SMSMessageRec.Posted := false;
                            SMSMessageRec.Response := CopyStr(StrSubstNo('HTTP %1: %2', HttpResponseMessage.HttpStatusCode, ResponseText), 1, MaxStrLen(SMSMessageRec.Response));
                            SMSMessageRec.Status := SMSMessageRec.Status::Failed;
                        end;
                    end;

                    // FIX: old parsing kept for reference - it expected "phone|Success",
                    // which Advanta doesn't return, so real sends were marked Failed.
                    // // Parse the response
                    // if SplitResponse(ResponseText, ResponseParts) then begin
                    //     if ResponseParts.Count() = 2 then begin
                    //         Status := ResponseParts.Get(2);
                    //
                    //         if Status = 'Success' then begin
                    //             SMSMessageRec.Posted := true;
                    //             SMSMessageRec.Response := ResponseText;
                    //             SMSMessageRec.Status := SMSMessageRec.Status::"Sent";
                    //         end else begin
                    //             SMSMessageRec.Posted := false;
                    //             SMSMessageRec.Response := ResponseText + ' (Failed)';
                    //             SMSMessageRec.Status := SMSMessageRec.Status::Failed;
                    //         end;
                    //     end;
                    // end else begin
                    //     SMSMessageRec.Response := 'Invalid Response: ' + ResponseText;
                    // end;
                end;

                SMSMessageRec.Modify();
                Commit();
                ;
            // j += 1;   // FIX: j was incremented twice per loop

            until (SMSMessageRec.Next() = 0) or (j > 20);
        end;
    end;

    local procedure URLEncode(Value: Text): Text
    var
    //httpUtility: DotNet HttpUtility;
    begin
        // exit(httpUtility.Urlencode(Value));
    end;

    local procedure SplitResponse(ResponseText: Text; var ResponseParts: List of [Text]): Boolean
    begin
        Clear(ResponseParts);
        // Split the response into phone number and status
        ResponseParts.Add(ExtractSubstring(ResponseText, 1, '|'));
        ResponseParts.Add(ExtractSubstring(ResponseText, 2, '|'));
        exit(ResponseParts.Count() = 2);
    end;

    local procedure ExtractSubstring(SourceText: Text; Index: Integer; Delimiter: Char): Text
    var
        SubText: Text;
        CurrentPos: Integer;
        StartPos: Integer;
        DelimiterCount: Integer;
    begin
        CurrentPos := 1;
        StartPos := 1;
        DelimiterCount := 0;
        SubText := '';

        while CurrentPos <= StrLen(SourceText) do begin
            if SourceText[CurrentPos] = Delimiter then begin
                DelimiterCount += 1;
                if DelimiterCount = Index - 1 then
                    StartPos := CurrentPos + 1;
                if DelimiterCount = Index then begin
                    SubText := CopyStr(SourceText, StartPos, CurrentPos - StartPos);
                    break;
                end;
            end;
            CurrentPos += 1;
        end;

        if SubText = '' then
            SubText := CopyStr(SourceText, StartPos, StrLen(SourceText) - StartPos + 1);

        exit(SubText);
    end;

    // FIX: new - reads Advanta's JSON reply:
    // {"responses":[{"response-code":200,"response-description":"Success",...}]}
    local procedure IsAdvantaSuccess(ResponseText: Text): Boolean
    var
        Root: JsonObject;
        Item: JsonObject;
        Responses: JsonArray;
        Tok: JsonToken;
        CodeText: Text;
    begin
        if not Root.ReadFrom(ResponseText) then
            exit(false);
        if not Root.Get('responses', Tok) then
            exit(false);
        if not Tok.IsArray() then
            exit(false);

        Responses := Tok.AsArray();
        if Responses.Count() = 0 then
            exit(false);

        Responses.Get(0, Tok);
        if not Tok.IsObject() then
            exit(false);
        Item := Tok.AsObject();

        // Advanta has used both spellings
        if not Item.Get('response-code', Tok) then
            if not Item.Get('respose-code', Tok) then
                exit(false);

        Tok.WriteTo(CodeText);
        CodeText := DelChr(CodeText, '=', '"');
        exit(CodeText = '200');
    end;

    // FIX: new - formats numbers to 2547XXXXXXXX / 2541XXXXXXXX for ALL messages,
    // including ones PostNotifications inserts directly. Returns '' if invalid.
    local procedure NormalizePhone(Phone: Text): Text
    begin
        Phone := DelChr(Phone, '=', ' -()');

        if CopyStr(Phone, 1, 1) = '+' then
            Phone := CopyStr(Phone, 2);

        if (StrLen(Phone) = 10) and (CopyStr(Phone, 1, 1) = '0') then
            Phone := '254' + CopyStr(Phone, 2);

        if StrLen(Phone) = 9 then
            if Phone[1] in ['7', '1'] then
                Phone := '254' + Phone;

        if (StrLen(Phone) = 12) and (CopyStr(Phone, 1, 3) = '254') then
            exit(Phone);

        exit('');
    end;

    procedure SendInstantSMS(Source: Enum "SMS Source Enum"; Telephone: Text[200]; Textsms: Text;
                                  Reference: Text[30];
                                  AccNo: Text[30];
                                  Chargeable: Boolean;
                                  Priority: Integer;
                                  ChargeMember: Boolean) Sent: Boolean
    var
        SMSMessageRec: Record "Sky SMS Messages";
        HttpClient: HttpClient;
        HttpResponseMessage: HttpResponseMessage;
        ResponseText: Text;
        URL: Text;
        PassKey: Text;
        ClientID: Text;
        Sender: Text;
        ServiceID: Text;
        Message: Text;
        ResponseParts: List of [Text];
        Status: Text;
        j: integer;
        SaccoSetup: Record "Sacco Setup";
        JsonObject: JsonObject;
        JsonText: Text;
        Content: HttpContent;
        contentHeaders: HttpHeaders;
        IsSuccessful: Boolean;
        HttpRequestMessage: HttpRequestMessage;
        ApiKey: Label '4708eb61e38d1c48cbe9210792c91a5d';
    begin
        sent := false;
        SaccoSetup.get;

        ClientID := SaccoSetup."SMS ClientID"; // Replace with your actual Client ID
        PassKey := ApiKey; // Replace with your actual Pass Key
        Sender := SaccoSetup."SMS Sender"; // Replace with your actual sender name
        ServiceID := SaccoSetup."SMS ServiceID"; // Service ID for sending 



        if not saccosetup."Activate SMS" then exit;
        if COMPANYNAME <> 'MASTERWAYS SACCO' then begin
            //Error('This codeunit can only be executed in the company: %1.', AllowedCompanyName);
            exit;
        end;


        if StrLen(Telephone) = 13 then begin
            Telephone := CopyStr(Telephone, 2, 12);
        end;

        if StrLen(Telephone) = 10 then begin
            if CopyStr(Telephone, 1, 1) = '0' then
                Telephone := '254' + CopyStr(Telephone, 2, 9);
        end;

        if StrLen(Telephone) = 9 then begin
            if CopyStr(Telephone, 1, 1) = '7' then
                Telephone := '254' + Telephone
        end;


        if StrLen(Telephone) = 12 then begin
            SMSMessageRec.Init;
            SMSMessageRec.originator_id := CreateGuid;
            SMSMessageRec.msg_id := 0;
            //SMSMessageRec.msg_product_id := GeneralLedgerSetup."SMS Sender ID";
            SMSMessageRec.msg_provider_code := '0';
            SMSMessageRec.msg_charge := '';
            SMSMessageRec.msg_status_code := 10;
            SMSMessageRec.msg_status_description := 'New MSG';
            SMSMessageRec.msg_status_date := CurrentDatetime;
            //SMSMessageRec.sender := GeneralLedgerSetup."SMS Sender Name";
            SMSMessageRec.receiver := Telephone;
            SMSMessageRec.msg := Textsms;
            SMSMessageRec.msg_type := 'MT';
            SMSMessageRec.msg_source_reference := '';
            SMSMessageRec.msg_destination_reference := '';
            SMSMessageRec.msg_xml_data := '<OTHER_DETAILS/>';
            SMSMessageRec.msg_category := Format(Source);
            SMSMessageRec.msg_priority := Priority;
            SMSMessageRec.msg_send_count := 0;


            SMSMessageRec.msg_send_integrity_hash := '';
            //SMSMessageRec.msg_response_date:=CURRENTDATETIME;
            //SMSMessageRec.msg_response_xml_data:='';
            //SMSMessageRec.msg_response_integrity_hash:='';
            SMSMessageRec.transaction_date := CurrentDatetime;
            SMSMessageRec.date_created := CurrentDatetime;
            SMSMessageRec."SMS Date" := Today;
            if Chargeable then
                SMSMessageRec."Account To Charge" := AccNo;

            SMSMessageRec.transaction_id := 0;
            SMSMessageRec.server_id := 0;
            SMSMessageRec.msg_charge_applied := '';
            SMSMessageRec.msg_format := 'TEXT';
            SMSMessageRec.msg_command := 'BulkSMS';
            SMSMessageRec.msg_sensitivity := 'NORMAL';
            SMSMessageRec.msg_response_description := '';
            SMSMessageRec.msg_result_description := '';
            SMSMessageRec.msg_result_xml_data := '';
            SMSMessageRec.msg_result_date := CurrentDatetime;
            SMSMessageRec.msg_result_integrity_hash := '';
            SMSMessageRec.msg_result_submit_count := 0;
            SMSMessageRec.msg_result_submit_status := 'PENDING';
            SMSMessageRec.msg_result_submit_description := '';
            SMSMessageRec.msg_result_submit_date := CurrentDatetime;
            SMSMessageRec.sender_type := 'SENDER_ID';
            SMSMessageRec.receiver_type := 'MSISDN';

            if Source = Source::PIN then begin
                SMSMessageRec.msg_general_flag := 'NOT_MASKED';
            end;
            SMSMessageRec."Charge Member" := ChargeMember;
            if SMSMessageRec.Insert() then SendSMS(SMSMessageRec.transaction_id);


            sent := true;
            //SMSMessageRec.Posted := true;

            // Message := SMSMessageRec.msg;


            // // Build the JSON object for the request body
            // JsonObject.Add('apikey', PassKey);
            // JsonObject.Add('partnerID', ServiceID);
            // JsonObject.Add('message', Message);
            // JsonObject.Add('shortcode', Sender);
            // JsonObject.Add('mobile', Telephone);

            // // Write the JSON object to a text variable
            // JsonObject.WriteTo(JsonText);

            // // Create a new StringContent from the JSON text
            // Content.WriteFrom(JsonText);

            // Content.GetHeaders(contentHeaders); // Pass HttpHeaders object
            // contentHeaders.Clear();
            // contentHeaders.Add('Content-Type', 'application/json'); // Set Content-Type

            // // Set the HTTP request method to POST
            // HttpRequestMessage.Method := 'POST';

            // // Set the request URI
            // HttpRequestMessage.SetRequestUri('https://quicksms.advantasms.com/api/services/sendsms/');

            // // Add the request content (JSON body)
            // HttpRequestMessage.Content := Content;


            // IsSuccessful := HttpClient.Send(HttpRequestMessage, HttpResponseMessage);




            // // Parse the response
            // if SplitResponse(ResponseText, ResponseParts) then begin
            //     if ResponseParts.Count() = 2 then begin
            //         Status := ResponseParts.Get(2);

            //         if Status = 'Success' then begin
            //             SMSMessageRec.Posted := true;
            //             SMSMessageRec.Response := ResponseText;
            //             if SMSMessageRec.Insert() then;
            //         end else begin
            //             SMSMessageRec.Posted := false;
            //             SMSMessageRec.Response := ResponseText + ' (Failed)';
            //             if SMSMessageRec.Insert() then;
            //         end;
            //     end;
            // end else begin
            //     SMSMessageRec.Response := 'Invalid Response: ' + ResponseText;


            //end;
        end;
    end;

}