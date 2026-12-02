Table 50231 CustomTempBlob
{
    Caption = 'TempBlob';

    fields
    {
        field(1; "Primary Key"; Integer)
        {
            Caption = 'Primary Key';
        }
        field(2; Blob; Blob)
        {
            Caption = 'Blob';
        }
    }

    keys
    {
        key(Key1; "Primary Key")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }


    procedure ReadAsText(LineSeperator: Text; Encoding: TextEncoding) Content: Text
    var
        InStream: InStream;
        ContentLine: Text;
    begin
        Blob.CreateInstream(InStream, Encoding);

        InStream.ReadText(Content);
        while not InStream.eos do begin
            InStream.ReadText(ContentLine);
            Content += LineSeperator + ContentLine;
        end;
    end;


    procedure ToBase64String(): Text
    var
        IStream: InStream;
        //Convert: dotnet Convert;
        //MemoryStream: dotnet MemoryStream;
        Base64String: Text;
    begin
        /*
        if not Blob.Hasvalue then
            exit('');
        Blob.CreateInstream(IStream);
        MemoryStream := MemoryStream.MemoryStream;
        CopyStream(MemoryStream, IStream);
        Base64String := Convert.ToBase64String(MemoryStream.ToArray);
        MemoryStream.Close;
        exit(Base64String);
        */
    end;

    procedure TempBlobImportFromStream(var TargetTempBlob: Codeunit "Temp Blob"; SourceInStream: InStream)
    var
        OutStream: OutStream;
    begin
        TargetTempBlob.CreateOutStream(OutStream);
        CopyStream(OutStream, SourceInStream);
    end;
}

