Page 50686 "HR Asset Transfer Card"
{
    DeleteAllowed = false;
    PageType = Card;
    PromotedActionCategories = 'Manage,Proces,Report,Transfer';
    SourceTable = "HR Asset Transfer Header";
    SourceTableView = where(Transfered = const(false));

    layout
    {
        area(content)
        {
            group(General)
            {
                field(No; Rec."No.")
                {
                    ApplicationArea = Basic;
                }
                field(DocumentDate; Rec."Document Date")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(Raisedby; Rec."Raised by")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(CurrentHolder; Rec."Current Holder")
                {
                    ApplicationArea = Basic;
                }
                field(CurrentHolderName; Rec."Current Holder Name")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(AssettoTransfer; Rec."Asset to Transfer")
                {
                    ApplicationArea = Basic;
                }
                field(AssetDescription; Rec."Asset Description")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(SerialNo; Rec."Serial No.")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(NewHolder; Rec."New Holder")
                {
                    ApplicationArea = Basic;
                }
                field(NewHolderName; Rec."New Holder Name")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(Transfered; Rec.Transfered)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(DateTransfered; Rec."Date Transfered")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(TransferedBy; Rec."Transfered By")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(TimeTransferred; Rec."Time Transferred")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
            }
        }
        area(factboxes)
        {
            systempart(Control16; Links)
            {
                Visible = true;
            }
        }
    }

    actions
    {
        area(processing)
        {
            action(Transfer)
            {
                ApplicationArea = Basic;
                Image = TransferToLines;
                Promoted = true;
                PromotedCategory = Category4;

                trigger OnAction()
                begin
                    //TESTFIELD(Status,Status::Approved);

                    if Confirm(Txt001, false) = true then begin

                        EmployeeAssets.Reset;
                        EmployeeAssets.SetRange(EmployeeAssets."Employee No.", Rec."Current Holder");
                        EmployeeAssets.SetRange(EmployeeAssets."Misc. Article Code", Rec."Asset to Transfer");
                        if EmployeeAssets.Find('-') then begin
                            EmployeeAssets."In Use" := false;
                            EmployeeAssets."To Date" := Today;
                            EmployeeAssets.Modify;

                            EmployeeAssets.Reset;
                            EmployeeAssets.Init;
                            EmployeeAssets."Employee No." := Rec."New Holder";
                            EmployeeAssets."Misc. Article Code" := Rec."Asset to Transfer";
                            EmployeeAssets.Description := Rec."Asset Description";
                            EmployeeAssets."Serial No." := Rec."Serial No.";
                            EmployeeAssets."From Date" := Today;
                            EmployeeAssets."In Use" := true;
                            EmployeeAssets.Insert(true);

                            Rec.Transfered := true;
                            Rec."Transfered By" := UserId;
                            Rec."Date Transfered" := Today;
                            Rec."Time Transferred" := Time;

                            Message(Txt002, Rec."Asset to Transfer", Rec."New Holder");
                        end;


                    end;
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Updatecontrol;
    end;

    trigger OnAfterGetRecord()
    begin
        Updatecontrol;
    end;

    trigger OnInit()
    begin
        Edit := true;
        Line := true;
    end;

    var
        //RecHeader: Record UnknownRecord39003971;
        //ApprovalEntries: Page "Approval Entries";
        Edit: Boolean;
        Line: Boolean;
        EmployeeAssets: Record "Misc. Article Information";
        Txt001: label 'Do you want to effect the transfer';
        Txt002: label 'Asset %1 Successfully Transferred to Employee %2';


    procedure Updatecontrol()
    begin
        /*
        IF Status=Status::Open THEN BEGIN
        Edit:=TRUE;
        Line:=TRUE;
        END ELSE IF Status=Status::"Pending Approval" THEN BEGIN
        Edit:=FALSE;
        Line:=FALSE;
        END ELSE IF Status=Status::Approved THEN BEGIN
        Edit:=FALSE;
        Line:=FALSE;
        END
         */

    end;
}

