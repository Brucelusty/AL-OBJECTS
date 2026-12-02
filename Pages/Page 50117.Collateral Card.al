
Page 50117 "Collateral Card"
{
    DeleteAllowed = false;
    PageType = Card;
    SourceTable = "Loan Collateral Register";
    PromotedActionCategories = 'New,Process,Report,Approval Requests';

    layout
    {
        area(content)
        {
            group(General)
            {
                Editable = PEditable;
                field(No; Rec."No.")
                {
                    ApplicationArea = Basic;
                }
                field(AccountNo; Rec."Account No.")
                {
                    ApplicationArea = Basic;

                    LookupPageID = "Member Listing";
                }
                field(AccountName; Rec."Account Name")
                {
                    ApplicationArea = Basic;
                }
                field(CollateralType; Rec."Collateral Type")
                {
                    ApplicationArea = Basic;

                    trigger OnValidate()
                    begin
                        UpdateActions;
                    end;
                }
                field(Collateral; Rec.Collateral)
                {
                    Caption = 'Collateral Classification';
                    ApplicationArea = Basic;
                }
                field(CollateralName; Rec."Collateral Name")
                {
                    Caption = 'Classification Type';
                    ApplicationArea = Basic;
                    trigger OnValidate()
                    begin
                        UpdateDescription;
                    end;
                }
                /*field(VehicleClass; "Vehicle Class")
                {
                    ApplicationArea = Basic;
                }
                field("Vehicle Reg. No.";"Vehicle Reg. No.")
                {
                    ApplicationArea = Basic;
                }
                field("Plot Location";"Plot Location")
                {
                    ApplicationArea = Basic;
                }
                field("Plot No.";"Plot No.")
                {
                    ApplicationArea = Basic;
                }*/
                field("Serial No."; Rec."Serial No.")
                {
                    ApplicationArea = Basic;
                    Enabled = Rec."Collateral Type" = Rec."Collateral Type"::Inventory;
                    ShowMandatory = Rec."Collateral Type" = Rec."Collateral Type"::Inventory;
                }
                field("Year of Purchase"; Rec."Year of Purchase")
                {
                    ApplicationArea = Basic;
                    Enabled = Rec."Collateral Type" = Rec."Collateral Type"::Inventory;
                    ShowMandatory = Rec."Collateral Type" = Rec."Collateral Type"::Inventory;
                }

                field(CollateralDescription; Rec."Collateral Description")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Chasis No."; Rec."Chasis No.")
                {
                    ApplicationArea = Basic;
                    Editable = secVehicle;
                }
                field(GlobalDimension2Code; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = Basic;
                }
                field(CollateralMultiplier; Rec."Collateral Multiplier")
                {
                    ApplicationArea = Basic;
                }
                field(CollateralValue; Rec."Collateral Value")
                {
                    ApplicationArea = Basic;
                }
                field(CollateralLimit; Rec."Collateral Limit")
                {
                    ApplicationArea = Basic;
                }
                field(ChargedValue; Rec."Charged Value")
                {
                    ApplicationArea = Basic;
                }
                field(CollateralDetails; Rec."Collateral Details")
                {
                    ApplicationArea = Basic;
                }
                field(ValuationType; Rec."Valuation Type")
                {
                    ApplicationArea = Basic;
                }
                field(RegisteredOwner; Rec."Registered Owner")
                {
                    ApplicationArea = Basic;
                }
                field(InwardOutward; Rec."Inward/Outward")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(LastValuationDate; Rec."Last Valuation Date")
                {
                    ApplicationArea = Basic;
                }
                field(ForcedSaleValue; Rec."Forced Sale Value")
                {
                    ApplicationArea = Basic;
                }
                field(CollateralPerfected; Rec."Collateral Perfected")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field(Remarks; Rec.Remarks)
                {
                    ApplicationArea = Basic;
                }
                field(NextValuationDate; Rec."Next Valuation Date")
                {
                    ApplicationArea = Basic;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                    Visible = true;
                }
                field(InsuranceExpiryDate; Rec."Insurance Expiry Date")
                {
                    ApplicationArea = Basic;
                }
                field(ReOpenedBy; Rec."Re-Opened By")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(DateReOpened; Rec."Date Re-Opened")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(LegallyCleared; Rec."Legally Cleared")
                {
                    ApplicationArea = Basic;
                }
            }

            group("Vehicle Details")
            {
                Visible = secVehicle;
                field("Vehicle Class"; Rec."Vehicle Class")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;

                    trigger OnValidate()
                    begin
                        UpdateDescription;
                    end;
                }
                field("Vehicle Reg. No."; Rec."Vehicle Reg. No.")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                    trigger OnValidate()
                    begin
                        UpdateDescription;
                    end;
                }
            }
            group("Land Details")
            {
                Visible = secLand;
                field("Plot Location"; Rec."Plot Location")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                    trigger OnValidate()
                    begin
                        UpdateDescription;
                    end;
                }
                field("Plot Reference No."; Rec."Plot No.")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                    trigger OnValidate()
                    begin
                        UpdateDescription;
                    end;
                }
            }
        }
    }

    actions
    {
        area(processing)
        {


            action("Revised Member Statement")
            {
                ApplicationArea = Basic;
                Image = Customer;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;

                trigger OnAction()
                var
                    Members: Record Members;
                begin
                    Members.Reset;
                    Members.SetRange("No.", Rec."Account No.");
                    if Members.FindFirst then
                        Report.Run(50188, true, false, Members);
                end;
            }
            action("Member Statement")
            {
                ApplicationArea = Basic;
                Image = StyleSheet;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;

                trigger OnAction()
                var
                    Members: Record Members;
                begin
                    Members.Reset;
                    Members.SetRange("No.", Rec."Account No.");
                    if Members.FindFirst then
                        Report.Run(50018, true, false, Members);
                end;
            }
            group(RequestApproval)
            {
                Caption = 'Request Approval';
                action(SendApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Send A&pproval Request';
                    //Caption = 'Approve Document';
                    Image = SendApprovalRequest;
                    Promoted = true;
                    PromotedCategory = category4;
                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        NextofKinError: label 'You must specify next of Kin for this application.';
                        DocumentType: Enum "Custom Document Type";
                        VarVariant: Variant;
                        CalwideApprovals: Codeunit "Calwide Approvals";
                    begin

                        CheckControls;

                        //if Confirm('Are you sure you want to Approve this Document?') then begin
                        //  Status := Status::Approved;
                        // "Inward/Outward" := "Inward/Outward"::"In-Store";
                        // Modify();
                        // Message('Approved');

                        //end;
                        VarVariant := Rec;
                        CalwideApprovals.CreateCustomTracker(VarVariant, Rec."No.", 0, Documenttype::"Collateral Register", Rec."Global Dimension 1 Code", Rec."Global Dimension 2 Code", 0);
                    end;
                }
                action(CancelApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Cancel Approval Re&quest';
                    Image = Cancel;
                    Promoted = true;
                    PromotedCategory = category4;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        CalwideApprovals: Codeunit "Calwide Approvals";
                        VarVariant: Variant;
                    begin
                        Rec.TestField(Status, Rec.Status::Pending);

                        VarVariant := Rec;
                        CalwideApprovals.CancelTracker(VarVariant, Rec."No.");
                    end;
                }
                action(Approvals)
                {
                    ApplicationArea = Basic;
                    Caption = 'Approvals';
                    Image = Approvals;
                    Promoted = true;
                    PromotedCategory = category4;

                    trigger OnAction()
                    var
                        ApprovalEntries: Page "Approval Entries";
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        RecRef: RecordRef;
                        DocumentType: Option Quote,"Order",Invoice,"Credit Memo","Blanket Order","Return Order"," ","Member Application","Loan Application","Savings Application",FDR,"Def. Recovery","Loan Changes","Guarantor Sub.","Member Exit","Member Exit Notice","Member Changes",STO,"Cheque Book App","Account Transfer","Teller Transaction","Micro Transaction",PV,"Petty Cash","Collateral Register";
                        VarVariant: Variant;
                        ApprovalTracker: Record "Approval Tracker";
                    begin
                        VarVariant := Rec;
                        RecRef.GetTable(VarVariant);
                        DocumentType := Documenttype::"Collateral Register";


                        ApprovalTracker.Reset;
                        ApprovalTracker.SetRange("Table ID", RecRef.Number);
                        ApprovalTracker.SetRange("Document No.", Rec."No.");
                        ApprovalTracker.SetRange("Document Type", DocumentType);
                        if ApprovalTracker.FindFirst then
                            approvalsMgmt.OpenApprovalEntriesPage(ApprovalTracker.RecordId);
                    end;
                }
                action("Reopen Document")
                {
                    ApplicationArea = Basic;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        CalwideApprovals: Codeunit "Calwide Approvals";
                        VarVariant: Variant;
                    begin

                        if Rec.Status = Rec.Status::Pending then begin
                            VarVariant := Rec;
                            CalwideApprovals.CancelTracker(VarVariant, Rec."No.");
                        end
                        else begin

                            if not Confirm('Are you sure you want to re-open this document?') then
                                exit;

                            Rec.Status := Rec.Status::Open;
                            Rec.Modify;
                        end;
                    end;
                }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        UpdateControls;
    end;

    trigger OnAfterGetRecord()
    begin
        UpdateControls;
    end;

    trigger OnOpenPage()
    begin
        UpdateControls;
    end;

    var
        PEditable: Boolean;
        secLand: Boolean;
        secVehicle: Boolean;

    local procedure UpdateControls()
    begin

        if Rec.Status = Rec.Status::Open then
            PEditable := true
        else
            PEditable := false;
    end;




    local procedure UpdateActions()
    begin


        secVehicle := false;
        secLand := false;


        if Rec."Collateral Type" = Rec."Collateral Type"::"Motor Vehicle" then
            secVehicle := true;

        if Rec."Collateral Type" = Rec."Collateral Type"::"Title Deed" then
            secLand := true;
    end;




    local procedure UpdateDescription()
    begin
        Rec."Collateral Description" := '';

        //if ("Vehicle Class" <> '') then
        //  "Collateral Description" += "Vehicle Class";

        if (Rec."Vehicle Reg. No." <> '') then
            Rec."Collateral Description" := ' ' + Rec."Vehicle Reg. No.";

        //if ("Plot Location" <> '') then
        //  "Collateral Description" += ' ' + "Plot Location";

        if (Rec."Plot No." <> '') then
            Rec."Collateral Description" := ' ' + Rec."Plot No.";
    end;


    procedure CheckControls()
    begin

        Rec.TestField(Status, Rec.Status::Open);
        if not Rec."Legally Cleared" then
            if not Confirm('Kindly NOTE that "Legally Cleared" needs to be Confirmed. Do you want to proceed?') then
                Error('Aborted');

        if Rec."Valuation Type" = Rec."valuation type"::" " then
            Error('Valuation Type MUST have a value');

        Rec.TestField("Last Valuation Date");
        Rec.TestField("Account No.");
        Rec.TestField(Collateral);
        Rec.TestField("Collateral Limit");
        Rec.TestField("Collateral Multiplier");
        //TESTFIELD("Collateral Perfected");
        Rec.TestField("Collateral Type");
        Rec.TestField("Collateral Value");
        Rec.TestField("Forced Sale Value");
        Rec.TestField("Registered Owner");
    end;
}

