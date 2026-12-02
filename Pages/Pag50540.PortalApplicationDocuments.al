page 50540 "Portal Application Documents"
{
    Caption = 'Portal Application Documents';
    PageType = List;
    SourceTable = "Portal Application Documents";

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Document ID"; Rec."Document ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Document Decsription field.';
                }
                field("Document Description"; Rec."Document Description")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Document Decsription field.';
                }
            }
        }
    }


    actions
    {
        area(processing)
        {
            action("Open File")
            {
                ApplicationArea = Basic;
                Image = ChangeLog;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    file: File;
                    fileMan: Codeunit "File Management";
                begin
                    if Rec."Blob Url" <> '' then
                        Hyperlink(Rec."Blob Url");
                end;
            }




            action("Download")
            {
                Caption = 'Download File';
                ApplicationArea = All;
                Image = ExportFile;
                Promoted = true;
                PromotedIsBig = true;
                Visible = false;

                trigger OnAction()
                var
                    OutS: OutStream;
                    InS: InStream;
                    RecRef: RecordRef;
                    FldRef: FieldRef;
                    TempBlob: Codeunit "Temp Blob";
                    FileManagement: Codeunit "File Management";
                begin


                    Rec.calcfields(Document);
                    //Create empty OutStream for our logo blob
                    Document.CreateInStream(InS);
                    TempBlob.CreateOutStream(OutS);
                    CopyStream(OutS, InS);

                    RecRef.GetTable(Rec);
                    FileManagement.BLOBExport(TempBlob, Format(Rec."Document Description") + '-' + Rec."No." + '.' + Rec.Extension, true);

                end;
            }


        }
    }


}
