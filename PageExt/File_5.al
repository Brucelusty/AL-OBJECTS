
PageExtension 50051 pageextension52188449 extends "Approval Entries"
{
    layout
    {
        modify(RecordIDText)
        {
            Visible = false;
        }
        addafter(Details)
        {
            field("Custom Document Type"; Rec."Custom Document Type")
            {
                ApplicationArea = Basic;
                Caption = 'Document To Approve';
            }
            field(DocumentIDText; DocumentIDText)
            {
                ApplicationArea = Basic;
                Caption = 'Document To Approve';
            }
            field("Tracker ID"; Rec."Tracker ID")
            {
                ApplicationArea = Basic;
            }
            field("Document Table ID"; Rec."Document Table ID")
            {
                ApplicationArea = Basic;
            }
        }
    }

    var
        DocumentIDText: Text;


}

