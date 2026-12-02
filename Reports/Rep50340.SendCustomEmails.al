report 50340 SendCustomEmails
{
    ApplicationArea = All;
    Caption = 'SendCustomEmails';
    UsageCategory = ReportsAndAnalysis;
    ProcessingOnly = true;
    dataset
    {
        dataitem(Members; Members)
        {
            DataItemTableView = sorting("No.");
            RequestFilterFields = "No.", "Member Status", "Member Category";

            column(ReportForNavId_1; 1)
            {
            }
            column(UserId; UserId)
            {
            }
            trigger OnAfterGetRecord()
            var
                ResultMessage: Text;
                EncryptedBase64: Text;
                TempBlob: Codeunit "Temp Blob";
                OutStr: OutStream;
                RecRef: RecordRef;
                SourceFileName: Text;
            begin
                MemberNo := Members."No.";
                RecipientEmail := Members."E-Mail";

                if EmailSubject = '' then
                    Error('Email Subject is required');

                if EmailBody = '' then
                    Error('Email Body is required');

                TempBlob.CreateOutStream(OutStr);

                RecRef.GetTable(Members);
                Report.SaveAs(Report::"Share Capital Certificate", '', ReportFormat::Pdf, OutStr, RecRef);

                SourceFileName := Members."No." + '.pdf';

                ExecuteRequest(ResultMessage, EncryptedBase64, TempBlob, SourceFileName);

                if ResultMessage <> '' then
                    Message('The result is %1', ResultMessage);
            end;
        }
    }
    requestpage
    {
        layout
        {

            area(Content)
            {
                group(Options)
                {
                    field(EmailSubject; EmailSubject)
                    {
                        ApplicationArea = All;
                        Caption = 'Email Subject';
                    }

                    field(EmailBody; EmailBody)
                    {
                        ApplicationArea = All;
                        Caption = 'Email Body';
                        MultiLine = true;
                    }

                    field(SourceFilePath; SourceFilePath)
                    {
                        ApplicationArea = All;
                        Caption = 'PDF File Path or URL';
                        ToolTip = 'Enter local file path (OnPrem) or HTTP/HTTPS URL to PDF file';
                    }

                }
            }
        }
        actions { }
    }
    var
        MemberNo: Code[20];
        SourceFilePath: Text;
        RecipientEmail: Text;
        EmailSubject: Text;
        EmailBody: Text;
        EndpointUrl: Text;


    local procedure ExecuteRequest(var ResultMessage: Text; var EncryptedBase64: Text; SourceTempBlob: Codeunit "Temp Blob"; SourceFileName: Text): Boolean
    var
        Member: Record Members;
        HttpClient: HttpClient;
        HttpResponseMessage: HttpResponseMessage;
        HttpContent: HttpContent;
        HttpHeaders: HttpHeaders;
        RequestBody: JsonObject;
        ResponseBody: JsonObject;
        ResponseContent: Text;
        RequestContent: Text;
        Email: Codeunit Email;
        EmailMessageCU: Codeunit "Email Message";
        Recipients: List of [Text];
        FileName: Text;
        InStr: InStream;
        Base64Content: Text;
        Base64Convert: Codeunit "Base64 Convert";
    begin
        ResultMessage := '';
        EncryptedBase64 := '';

        if EndpointUrl = '' then
            EndpointUrl := 'https://pdf-encrypt.calwide.app/api/v1/encrypt-base64';

        if RecipientEmail = '' then
            if MemberNo <> '' then
                if Member.Get(MemberNo) then
                    RecipientEmail := Member."E-Mail";

        if RecipientEmail = '' then begin
            ResultMessage := 'Recipient email is required.';
            exit(false);
        end;

        if MemberNo = '' then begin
            Member.Reset();
            Member.SetRange("E-Mail", RecipientEmail);
            if Member.FindFirst() then
                MemberNo := Member."No.";
        end;

        if (MemberNo <> '') and (not Member.Get(MemberNo)) then begin
            ResultMessage := StrSubstNo('Member %1 was not found.', MemberNo);
            exit(false);
        end;

        if EmailSubject = '' then
            EmailSubject := 'Encrypted document';

        if EmailBody = '' then
            EmailBody := 'Please find attached your encrypted PDF document. Password is your member id.';

        // Read Temp Blob and encode to base64
        SourceTempBlob.CreateInStream(InStr);
        Base64Content := Base64Convert.ToBase64(InStr);

        if Base64Content = '' then begin
            ResultMessage := 'Failed to read source document or file is empty.';
            exit(false);
        end;

        // Build request body
        RequestBody.Add('password', Member."ID No.");
        RequestBody.Add('base64_content', Base64Content);
        RequestBody.Add('input_type', 'base64');
        RequestBody.Add('output_type', 'base64');

        if SourceFileName <> '' then
            RequestBody.Add('base64_filename', SourceFileName);

        RequestBody.WriteTo(RequestContent);

        HttpContent.WriteFrom(RequestContent);
        HttpContent.GetHeaders(HttpHeaders);
        HttpHeaders.Remove('Content-Type');
        HttpHeaders.Add('Content-Type', 'application/json; charset=utf-8');

        if not HttpClient.Post(EndpointUrl, HttpContent, HttpResponseMessage) then begin
            ResultMessage := 'Unable to call encryption API endpoint.';
            exit(false);
        end;

        HttpResponseMessage.Content.ReadAs(ResponseContent);

        if not HttpResponseMessage.IsSuccessStatusCode() then begin
            ResultMessage := StrSubstNo(
                'Encryption API failed with status %1: %2',
                HttpResponseMessage.HttpStatusCode(),
                ResponseContent);
            exit(false);
        end;

        if not ResponseBody.ReadFrom(ResponseContent) then begin
            ResultMessage := 'Invalid JSON response from encryption API.';
            exit(false);
        end;

        EncryptedBase64 := GetEncryptedPayload(ResponseBody);
        if EncryptedBase64 = '' then begin
            ResultMessage := 'Encryption API response did not return encrypted content.';
            exit(false);
        end;

        Clear(Recipients);
        if SourceFileName = '' then
            FileName := CopyStr(MemberNo + '_encrypted.pdf', 1, 250)
        else
            FileName := CopyStr(MemberNo + '_' + SourceFileName, 1, 250);

        Recipients.Add(RecipientEmail);
        EmailMessageCU.Create(Recipients, EmailSubject, EmailBody, true);
        EmailMessageCU.AddAttachment(FileName, 'application/pdf', EncryptedBase64);

        if not Email.Send(EmailMessageCU) then begin
            ResultMessage := 'Encryption succeeded but email send failed.';
            exit(false);
        end;

        ResultMessage := 'Document encrypted and emailed successfully.';
        exit(true);
    end;

    local procedure TempBlobToBase64(TempBlob: Codeunit "Temp Blob"): Text
    var
        InStr: InStream;
        Base64Convert: Codeunit "Base64 Convert";
    begin
        TempBlob.CreateInStream(InStr);
        exit(Base64Convert.ToBase64(InStr));
    end;


    local procedure ExtractFileNameFromPath(FullPath: Text): Text
    var
        SlashPos: Integer;
        BackslashPos: Integer;
        StartPos: Integer;
    begin
        StartPos := 1;

        // Find last backslash (Windows path)
        BackslashPos := StrLen(FullPath);
        while BackslashPos > 0 do begin
            if FullPath[BackslashPos] = '\' then begin
                StartPos := BackslashPos + 1;
                break;
            end;
            BackslashPos -= 1;
        end;

        // If no backslash found, check for forward slash (Unix/URL path)
        if StartPos = 1 then begin
            SlashPos := StrLen(FullPath);
            while SlashPos > 0 do begin
                if FullPath[SlashPos] = '/' then begin
                    StartPos := SlashPos + 1;
                    break;
                end;
                SlashPos -= 1;
            end;
        end;

        if StartPos > StrLen(FullPath) then
            exit('document.pdf');

        exit(CopyStr(FullPath, StartPos, StrLen(FullPath) - StartPos + 1));
    end;

    local procedure GetEncryptedPayload(ResponseBody: JsonObject) EncryptedContent: Text
    var
        JsonToken: JsonToken;
    begin
        if ResponseBody.Get('encrypted_base64', JsonToken) then
            if not JsonToken.AsValue().IsNull() then
                exit(JsonToken.AsValue().AsText());

        if ResponseBody.Get('encrypted_data', JsonToken) then
            if not JsonToken.AsValue().IsNull() then
                exit(JsonToken.AsValue().AsText());

        if ResponseBody.Get('data', JsonToken) then begin
            if JsonToken.IsObject() then begin
                if JsonToken.AsObject().Get('encrypted_base64', JsonToken) then
                    exit(JsonToken.AsValue().AsText());
                if JsonToken.AsObject().Get('encrypted_data', JsonToken) then
                    exit(JsonToken.AsValue().AsText());
            end;
        end;

        exit('');
    end;
}

