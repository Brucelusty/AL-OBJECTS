
Page 50253 "RFQ Card"
{
    PageType = Card;
    SourceTable = "RFQ Header";

    layout
    {
        area(content)
        {
            group(General)
            {
                Editable = FieldEditable;
                field(No; Rec."No.")
                {
                    ApplicationArea = Basic;
                }
                field(PostingDescription; Rec."Posting Description")
                {
                    ApplicationArea = Basic;
                }
                field(ExpectedOpeningDate; Rec."Expected Opening Date")
                {
                    ApplicationArea = Basic;
                }
                field("PRF No"; Rec."PRF No")
                {
                    Caption = 'Purchase Requisition No.';
                }
                field(ExpectedClosingDate; Rec."Expected Closing Date")
                {
                    ApplicationArea = Basic;
                }
                field(LocationCode; Rec."Location Code")
                {
                    ApplicationArea = Basic;
                }
                field(ShortcutDimension1Code; Rec."Shortcut Dimension 1 Code")
                {
                    ApplicationArea = Basic;
                }
                field(ShortcutDimension2Code; Rec."Shortcut Dimension 2 Code")
                {
                    ApplicationArea = Basic;
                }
                field(Staus; Rec.Status)
                {
                    ApplicationArea = Basic;
                }
                field(InternalRequisitionNo; Rec."Internal Requisition No.")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field(ResponsibilityCenter; Rec."Responsibility Center")
                {
                    ApplicationArea = Basic;
                }
                field(CurrencyCode; Rec."Currency Code")
                {
                    ApplicationArea = Basic;
                }
                field("Email Sent To Vendors"; Rec."Email Sent To Vendors")
                {
                    ApplicationArea = Basic;
                }
                field("Email Sent To Vendors By"; Rec."Email Sent To Vendors By")
                {
                    ApplicationArea = Basic;
                }
                field("Email Sent To Vendors On"; Rec."Email Sent To Vendors On")
                {
                    ApplicationArea = Basic;
                }
                field(Awarded; Rec.Awarded)
                {
                    ApplicationArea = Basic;
                }
                field("Awarded By"; Rec."Awarded By")
                {
                    ApplicationArea = Basic;
                }
                field("Awarded On"; Rec."Awarded On")
                {
                    ApplicationArea = Basic;
                }
            }
            part(Control1; "RFQ Lines")
            {
                Editable = FieldEditable;
                SubPageLink = "Document No." = field("No.");
                ApplicationArea = Basic, Suite;
            }
        }
    }

    actions
    {
        area(processing)
        {
            group(ActionGroup27)
            {
                action("Get Document Lines")
                {
                    ApplicationArea = Basic;
                    Image = GetLines;
                    Promoted = true;
                    PromotedCategory = Process;

                    trigger OnAction()
                    begin
                        Rec.TestField(Status, Rec.Status::Open);

                        CurrPage.Update(true);
                        InsertRFQLines;
                    end;
                }

                action("Assign Vendor(s)")
                {
                    ApplicationArea = Basic;
                    Image = Vendor;
                    Promoted = true;
                    PromotedCategory = Process;

                    trigger OnAction()
                    var
                        Vends: Record "RFQ Vendors";
                    begin

                        Vends.Reset;
                        Vends.SetRange(Vends."Document Type", Rec."Document Type");
                        Vends.SetRange(Vends."Requisition Document No.", Rec."No.");

                        Page.Run(Page::"RFQ Vendors", Vends);
                    end;
                }

                action("&Email Vendors")
                {
                    ApplicationArea = Basic;
                    Image = SendMail;
                    Promoted = true;
                    PromotedCategory = Process;

                    trigger OnAction()
                    var
                        RFQVend: Record "RFQ Vendors";
                        Vend: Record Vendor;
                        SaccoActivities: Codeunit "Sacco Activities";
                        EmailsSent: Label 'Email(s) sent successfully!';
                        EmailInvalid: Label 'The email %1 for vendor %2 is invalid, and hence not sent!';
                    begin

                        Rec.TestField("Email Sent To Vendors", false);

                        RFQVend.Reset;
                        RFQVend.SetRange(RFQVend."Document Type", Rec."Document Type");
                        RFQVend.SetRange(RFQVend."Requisition Document No.", Rec."No.");
                        if RFQVend.FindSet() then
                            repeat

                                RFQVend.TestField("Vendor Email");
                                if SaccoActivities.ValidEmailAddress(RFQVend."Vendor Email") then begin

                                    SendEmailToVendor(RFQVend);

                                end else
                                    Message(StrSubstNo(EmailInvalid, RFQVend."Vendor Email", Vend.Name));


                            until RFQVend.Next() = 0;

                        Rec."Email Sent To Vendors" := true;
                        Rec."Email Sent To Vendors By" := UserId;
                        Rec."Email Sent To Vendors On" := CurrentDateTime;
                        Rec.Modify();

                        Message(EmailsSent);

                    end;
                }

                action("Print/Preview")
                {
                    ApplicationArea = Basic;
                    Image = Print;
                    Promoted = true;
                    PromotedCategory = "Report";

                    trigger OnAction()
                    begin

                        PQH.SetRecfilter;
                        PQH.SetFilter(PQH."Document Type", '%1', Rec."Document Type");
                        PQH.SetFilter("No.", Rec."No.");
                        repvend.SetTableview(PQH);
                        repvend.Run;
                    end;
                }
                action("Create Vendor Quotes")
                {
                    ApplicationArea = Basic;
                    Image = VendorPayment;
                    Promoted = true;
                    PromotedCategory = Process;
                    Visible = false;

                    trigger OnAction()
                    var
                        RFQLines: Record "RFQ Line";
                        PurchaseHeader: Record "Purchase Header";
                        PurchaseLines: Record "Purchase Line";
                        Vends: Record "RFQ Vendors";
                    begin
                        Vends.SetRange(Vends."Requisition Document No.", Rec."No.");
                        if Vends.FindSet then
                            repeat
                                //create header
                                PurchaseHeader.Init;
                                PurchaseHeader."Document Type" := PurchaseHeader."document type"::Quote;
                                PurchaseHeader.DocApprovalType := PurchaseHeader.Docapprovaltype::Quote;
                                PurchaseHeader."No." := '';
                                PurchaseHeader."Responsibility Center" := Rec."Responsibility Center";
                                PurchaseHeader."Shortcut Dimension 1 Code" := Rec."Shortcut Dimension 1 Code";
                                PurchaseHeader."Shortcut Dimension 2 Code" := Rec."Shortcut Dimension 2 Code";
                                PurchaseHeader.Insert(true);
                                PurchaseHeader.Validate("Buy-from Vendor No.", Vends."Account No.");
                                PurchaseHeader."Responsibility Center" := Rec."Responsibility Center";
                                PurchaseHeader."Shortcut Dimension 1 Code" := Rec."Shortcut Dimension 1 Code";
                                PurchaseHeader."Shortcut Dimension 2 Code" := Rec."Shortcut Dimension 2 Code";
                                //  PurchaseHeader.validate("RFQ No.","No.");
                                PurchaseHeader.Modify;
                                PurchaseHeader.Insert(true);

                                //create lines

                                RFQLines.SetRange(RFQLines."Document No.", Rec."No.");
                                if RFQLines.FindSet then
                                    repeat
                                        PurchaseLines.Init;
                                        PurchaseLines.TransferFields(RFQLines);
                                        PurchaseLines."Document Type" := PurchaseLines."document type"::Quote;
                                        PurchaseLines."Document No." := Rec."No.";
                                        PurchaseLines.Insert;
                                    /*
                                      ReqLines.VALIDATE(ReqLines."No.");
                                      ReqLines.VALIDATE(ReqLines.Quantity);
                                      ReqLines.VALIDATE(ReqLines."Direct Unit Cost");
                                      ReqLines.MODIFY;
                                    */
                                    until RFQLines.Next = 0;
                            until Vends.Next = 0;

                    end;
                }
            }
            group(Status)
            {
                Caption = 'Status';
                action(Cancel)
                {
                    ApplicationArea = Basic;
                    Image = Cancel;
                    Promoted = true;
                    PromotedCategory = Category4;

                    trigger OnAction()
                    begin

                        //check if the quotation for request number has already been used
                        /*
                        PurchHeader.RESET;
                        PurchHeader.SETRANGE(PurchHeader."Document Type",PurchHeader."Document Type"::Quote);
                        PurchHeader.SETRANGE(PurchHeader."Request for Quote No.","No.");
                        IF PurchHeader.FINDFIRST THEN
                          BEGIN
                            ERROR('The Quotation for request is already tied to a Quotation. Cannot be Reopened');
                          END;
                        */
                        if Confirm('Cancel Document?', false) = false then begin exit end;
                        Rec.Status := Rec.Status::Cancelled;
                        Rec.Modify;

                    end;
                }
                action(Stop)
                {
                    ApplicationArea = Basic;
                    Image = Stop;
                    Promoted = true;
                    PromotedCategory = Category4;

                    trigger OnAction()
                    begin

                        //check if the quotation for request number has already been used
                        /*
                        PurchHeader.RESET;
                        PurchHeader.SETRANGE(PurchHeader."Document Type",PurchHeader."Document Type"::Quote);
                        PurchHeader.SETRANGE(PurchHeader."Request for Quote No.","No.");
                        IF PurchHeader.FINDFIRST THEN
                          BEGIN
                            ERROR('The Quotation for request is already tied to a Quotation. Cannot be Reopened');
                          END;
                        */
                        if Confirm('Close Document?', false) = false then begin exit end;
                        Rec.Status := Rec.Status::Closed;
                        Rec.Modify;

                    end;
                }
                action(Close)
                {
                    ApplicationArea = Basic;
                    Image = Close;
                    Promoted = true;
                    PromotedCategory = Category4;

                    trigger OnAction()
                    begin

                        //check if the quotation for request number has already been used
                        /*
                        PurchHeader.RESET;
                        PurchHeader.SETRANGE(PurchHeader."Document Type",PurchHeader."Document Type"::Quote);
                        PurchHeader.SETRANGE(PurchHeader."Request for Quote No.","No.");
                        IF PurchHeader.FINDFIRST THEN
                          BEGIN
                            ERROR('The Quotation for request is already tied to a Quotation. Cannot be Reopened');
                          END;
                        */
                        if Confirm('Close Document?', false) = false then begin exit end;
                        Rec.Status := Rec.Status::Closed;
                        Rec.Modify;

                    end;
                }
                action(Release)
                {
                    ApplicationArea = Basic;
                    Image = ReleaseDoc;
                    Promoted = true;
                    PromotedCategory = Category4;

                    trigger OnAction()
                    var

                        RFQVendor: Record "RFQ Vendors";
                        RfqVendReq: Label 'Please specify the RFQ Vendor.';
                    begin

                        if Confirm('Release document?', false) = false then begin exit end;
                        //check if the document has any lines
                        Lines.Reset;
                        Lines.SetRange(Lines."Document Type", Rec."Document Type");
                        Lines.SetRange(Lines."Document No.", Rec."No.");
                        if Lines.FindFirst then begin
                            repeat
                                Lines.TestField(Lines.Quantity);
                            //Lines.TESTFIELD(Lines."Direct Unit Cost");
                            //Lines.TESTFIELD("No.");
                            until Lines.Next = 0;
                        end
                        else begin
                            Error('Document has no lines');
                        end;

                        RFQVendor.Reset();
                        RFQVendor.SetRange("Requisition Document No.", Rec."No.");
                        if not RFQVendor.FindFirst() then
                            Error(RfqVendReq);

                        Rec.Status := Rec.Status::Released;
                        Rec."Released By" := UserId;
                        Rec."Release Date" := Today;
                        Rec.Modify;

                    end;
                }
                action(Reopen)
                {
                    ApplicationArea = Basic;
                    Image = ReOpen;
                    Promoted = true;
                    PromotedCategory = Category4;

                    trigger OnAction()
                    begin
                        /*
                        //check if the quotation for request number has already been used
                        PurchHeader.RESET;
                        PurchHeader.SETRANGE(PurchHeader."Document Type",PurchHeader."Document Type"::Quote);
                        //PurchHeader.SETRANGE(purchheader."request for quote no","No.");
                        IF PurchHeader.FINDFIRST THEN
                          BEGIN
                            ERROR('The Quotation for request is already tied to a Quotation. Cannot be Reopened');
                          END;
                        */
                        if Confirm('Reopen Document?', false) = false then begin exit end;
                        Rec.Status := Rec.Status::Open;
                        Rec.Modify;

                    end;
                }
            }
        }
    }



    var
        Lines: Record "RFQ Line";
        PQH: Record "RFQ Header";
        FieldEditable: Boolean;
        repvend: Report "RFQ Report";

    trigger OnOpenPage()
    begin
        UpdateControls();
    end;

    procedure InsertRFQLines()
    begin
        /*
        CollectionList.LOOKUPMODE(TRUE);
        IF CollectionList.RUNMODAL = ACTION::LookupOK THEN BEGIN
          CollectionList.SetSelection(Collection);
          Counter := Collection.COUNT;
          IF Counter > 0 THEN BEGIN
            IF Collection.FINDSET THEN
              REPEAT
                Lines.INIT;
                Lines.TRANSFERFIELDS(Collection);
                Lines."Document Type":="Document Type";
                Lines."Document No.":="No.";
                Lines."Line No.":=0;
                Lines."PRF No":=Collection."Document No.";
                Lines."PRF Line No.":=Collection."Line No.";
                Lines.INSERT(TRUE);
                //Collection.Copied:=TRUE;
                //Collection.MODIFY;
             UNTIL Collection.NEXT = 0;
          END;
        END;
        */

    end;

    local procedure UpdateControls()
    begin
        if (Rec.Status = Rec.Status::Released) then begin
            FieldEditable := false;
        end else begin
            FieldEditable := true;
        end;
    end;

    local procedure SendEmailToVendor(RFQVendor: Record "RFQ Vendors")
    var
        RFQLn: Record "RFQ Line";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
        RecRef: RecordRef;
        EmailMsg: Codeunit "Email Message";
        Email: Codeunit Email;
        FileName: Text;
        BodyMsg: Text;
        AccountStatementTxt: Label 'RFQ';
        SalutationTxt: Label 'Greetings %1,';
        BodyTxt: Label 'Please find attached the quotation to be filled in.';
        RegardsTxt: Label 'Kind Regards,';
        DisclaimerTxt: Label 'This is a system generated email. Please do not respond to this email.';
    begin
        RFQLn.Reset();
        RFQLn.SetRange("Document No.", Rec."No.");

        if not RFQLn.FindFirst() then
            Error('No RFQ lines found for document %1.', Rec."No.");

        FileName := RFQVendor."Account No." + '-rfq.xlsx';

        TempBlob.CreateOutStream(OutStr);

        RecRef.GetTable(RFQLn);
        Report.SaveAs(Report::"Request for Quotation Detail", '', ReportFormat::Excel, OutStr, RecRef);

        TempBlob.CreateInStream(InStr);

        BodyMsg := StrSubstNo(SalutationTxt, RFQVendor."Vendor Name");
        BodyMsg += '<br><br>';
        BodyMsg += BodyTxt;
        BodyMsg += '<br><br>';
        BodyMsg += RegardsTxt;
        BodyMsg += '<br>';
        BodyMsg += CompanyName;
        BodyMsg += '<br><br>';
        BodyMsg += '<hr>';
        BodyMsg += DisclaimerTxt;

        EmailMsg.Create(RFQVendor."Vendor Email", AccountStatementTxt, BodyMsg, true);
        EmailMsg.AddAttachment(FileName, 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', InStr);
        Email.Send(EmailMsg);
    end;
}

