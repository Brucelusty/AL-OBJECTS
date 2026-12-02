Report 50358 "Upload Pictures"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Members; Members)
        {
            RequestFilterFields = "No.";
            column(ReportForNavId_1; 1)
            {
            }

            trigger OnAfterGetRecord()
            var
                PicFileName: Text;
            begin
                CurrentRecordNo += 1;


                PicName := 'P-' + Members."No.";
                SigName := 'S-' + Members."No.";

                if not MemberImages.Get(Members."No.") then begin
                    MemberImages.Init;
                    MemberImages."Member No." := Members."No.";
                    MemberImages.Insert;
                end;


                /* if MemberImages.Get(Members."No.") then begin

                    FilePath := 'C:\PHOTOS\MSL IMAGES\Picture\';
                    PicFileName := StrSubstNo('%1%2.jpeg', FilePath, PicName);

                    if FILE.Exists(PicFileName) then begin
                        InputFile.Open(PicFileName);
                        InputFile.CreateInstream(InStream1);
                        MemberImages.Picture.CreateOutstream(OutStream1);
                        CopyStream(OutStream1, InStream1);
                        MemberImages.Modify;

                        InputFile.Close;
                    end;


                    FilePath := 'C:\PHOTOS\MSL IMAGES\Signature\';
                    PicFileName := StrSubstNo('%1%2.jpeg', FilePath, SigName);


                    if FILE.Exists(PicFileName) then begin
                        InputFile.Open(PicFileName);
                        InputFile.CreateInstream(InStream1);
                        MemberImages.Signature.CreateOutstream(OutStream1);
                        CopyStream(OutStream1, InStream1);
                        MemberImages.Modify;

                        InputFile.Close;
                    end;

                end; */




                dWindow.Update(2, CurrentRecordNo);
                dWindow.Update(3, NoOfRecords);
                dWindow.Update(1, ROUND(CurrentRecordNo / NoOfRecords * 10000, 1));
            end;

            trigger OnPostDataItem()
            begin

                dWindow.Close;
                Message('Completed');
            end;

            trigger OnPreDataItem()
            begin
                dWindow.Open('Uploading Images:        @1@@@@@@@@@\'
                                            + 'Counter   #2#########\'
                                            + 'Total     #3#########\'
                                            + 'Press Esc to abort');

                NoOfRecords := Members.Count;
            end;
        }
    }

    requestpage
    {

        layout
        {
        }

        actions
        {
        }
    }

    labels
    {
    }

    var
        PicName: Text;
        SigName: Text;
        MemberImages: Record "Member Images";
        ServerPath: Text;
        TempBlob: Record CustomTempBlob temporary;
        FilePath: Text[1024];
        Imge: Codeunit "File Management";
        PicTable: Record CustomTempBlob;
        InStream1: InStream;
        InputFile: File;
        OutStream1: OutStream;
        FilePath2: Text[1024];
        CurrentRecordNo: Integer;
        NoOfRecords: Integer;
        dWindow: Dialog;
}

