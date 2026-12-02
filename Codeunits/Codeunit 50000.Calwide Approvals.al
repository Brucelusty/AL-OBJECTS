codeunit 50000 "Calwide Approvals"
{



    [IntegrationEvent(false, false)]
    procedure OnSendDocForApproval(var Variant: Variant)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnCancelDocForApproval(var Variant: Variant)
    begin
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Calwide Approvals", 'OnSendDocForApproval', '', false, false)]
    local procedure RunWorkflowOnSendApprovalRequest(var Variant: Variant)
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Variant);
        case RecRef.Number of
            Database::"Approval Tracker":
                WorkFlowManagement.HandleEvent(RunWorkflowonSendCustomDocForApprovalCode, Variant);
        end;
    end;



    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Calwide Approvals", 'OnCancelDocForApproval', '', false, false)]
    local procedure RunWorkflowOnCancelApprovalRequest(var Variant: Variant)
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Variant);
        case RecRef.Number of
            Database::"Approval Tracker":
                WorkFlowManagement.HandleEvent(RunWorkflowonCancelCustomDocForApprovalCode, Variant);
        end;
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Event Handling", 'OnAddWorkflowEventsToLibrary', '', false, false)]
    local procedure AddWorkFlowEventsToLibrary()
    var
        WorkFlowEventHandling: Codeunit "Workflow Event Handling";
    begin
        WorkFlowEventHandling.AddEventToLibrary(
            RunWorkflowonSendCustomDocForApprovalCode, Database::"Approval Tracker", OnSendCustomDocApproval, 0, false);
        WorkFlowEventHandling.AddEventToLibrary(
            RunWorkflowonCancelCustomDocForApprovalCode, Database::"Approval Tracker", OnCancelCustomDocApproval, 0, false);

    end;



    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Event Handling", 'OnAddWorkflowEventPredecessorsToLibrary', '', false, false)]
    local procedure AddWorkFlowEventPredecessorsToLibrary(EventFunctionName: Code[128])
    var
        WorkFlowEventHandling: Codeunit "Workflow Event Handling";
    begin
        case EventFunctionName of
            RunWorkflowonCancelCustomDocForApprovalCode:
                WorkFlowEventHandling.AddEventPredecessor(RunWorkflowonCancelCustomDocForApprovalCode, RunWorkflowonSendCustomDocForApprovalCode);
            WorkFlowEventHandling.RunWorkflowOnApproveApprovalRequestCode:
                WorkFlowEventHandling.AddEventPredecessor(WorkFlowEventHandling.RunWorkflowOnApproveApprovalRequestCode, RunWorkflowonSendCustomDocForApprovalCode);
        end;
    end;





    procedure CheckWorkflowEnabled(var variant: variant): Boolean
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(variant);
        case RecRef.Number of
            Database::"Approval Tracker":
                exit(CheckIfApprovalWorkflowCodeIsEnabled(variant, RunWorkflowonSendCustomDocForApprovalCode));
        end;
    end;

    procedure CheckIfApprovalWorkflowCodeIsEnabled(var Variant: Variant; Workflowtext: Text): Boolean
    var
        TheWorkflowIsNotEnabled: Label 'This record is not supported by the related aproval workflow';
    begin
        if not WorkFlowManagement.CanExecuteWorkflow(Variant, Workflowtext) then
            Error(TheWorkflowIsNotEnabled);
        exit(true);
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnPopulateApprovalEntryArgument', '', false, false)]
    local procedure PopulateApprovalEntryArgument(var ApprovalEntryArgument: Record "Approval Entry"; var RecRef: RecordRef; WorkflowStepInstance: Record "Workflow Step Instance")
    var
        ApprovalTracker: record "Approval Tracker";
    begin
        case RecRef.Number of
            Database::"Approval Tracker":
                begin
                    //RecRef.SetTable(ApprovalTracker);
                    //ApprovalEntryArgument."Document No." := ApprovalTracker."Tracker ID";
                    RecRef.SETTABLE(ApprovalTracker);
                    ApprovalEntryArgument."Document No." := ApprovalTracker."Document No.";
                    ApprovalEntryArgument."Tracker ID" := ApprovalTracker."Tracker ID";
                    ApprovalEntryArgument."Document Table ID" := ApprovalTracker."Table ID";
                    ApprovalEntryArgument."Document Rec ID to Approve" := ApprovalTracker."Record ID to Approve";
                    ApprovalEntryArgument."Document Type" := ApprovalTracker."Document Type";
                    ApprovalEntryArgument.Amount := ApprovalTracker."Document Amount";
                    ApprovalEntryArgument."Amount (LCY)" := ApprovalTracker."Document Amount";
                    ApprovalEntryArgument.Name := ApprovalTracker.Name;
                    ApprovalEntryArgument.Name2 := ApprovalTracker.Name2;
                    //ERROR('TEST: ' + ApprovalTracker."Document No.");
                end;
        end;
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Page Management", 'OnBeforeGetConditionalListPageID', '', false, false)]
    local procedure OnBeforeGetConditionalListPageID(RecRef: RecordRef; var PageID: Integer; var IsHandled: Boolean);
    begin

        PageID := 0;
        IsHandled := false;
        case RecRef.Number of
            DATABASE::"Approval Tracker":
                begin
                    PageID := GetApprovalTrackerDocumentPageID(RecRef);
                    if PageID <> 0 then
                        IsHandled := true;

                end;

        end;
    end;

    local procedure GetApprovalTrackerDocumentPageID(RecordRef: RecordRef) PageID: Integer
    var
        PageMan: Codeunit "Page Management";
    begin

        RecordRef.SETTABLE(ApprovalTracker);
        RecordRef.GET(ApprovalTracker."Record ID to Approve");
        PageID := 0;
        CASE ApprovalTracker."Document Type" OF
            ApprovalTracker."Document Type"::"Member Application":
                BEGIN
                    IF MemberApplication.GET(ApprovalTracker."Document No.") THEN BEGIN

                        IF MemberApplication.Type = MemberApplication.Type::Group THEN
                            PageID := (PAGE::"Group Registration Card");
                    END;
                END;
        END;

        // Choose default card only if record exists
        IF PageID = 0 THEN
            PageID := PageMan.GetDefaultCardPageID(ApprovalTracker."Table ID");


        IF PageID = 0 THEN
            PageID := PageMan.GetDefaultLookupPageID(ApprovalTracker."Table ID");

        //MESSAGE('PageID %1  ',PageID);




    end;



    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnOpenDocument', '', false, false)]
    //procedure ReOpen(Var Variant: Variant)
    procedure OnOpenDocument(RecRef: RecordRef; var Handled: Boolean)
    var
        ApprovalTracker: record "Approval Tracker";
    begin
        case RecRef.Number of
            Database::"Approval Tracker":
                begin
                    RecRef.SetTable(ApprovalTracker);
                    ApprovalTracker.Validate(Status, ApprovalTracker.Status::Open);
                    ApprovalTracker.Modify();
                    Handled := true;

                    UpdateTrackerDocument(ApprovalTracker, Status::Open);
                end;
        end
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnReleaseDocument', '', false, false)]
    //procedure ReOpen(Var Variant: Variant)
    procedure OnReleaseDocument(RecRef: RecordRef; var Handled: Boolean)
    var
        ApprovalTracker: record "Approval Tracker";
    begin
        case RecRef.Number of
            Database::"Approval Tracker":
                begin
                    RecRef.SetTable(ApprovalTracker);
                    ApprovalTracker.Validate(Status, ApprovalTracker.Status::Approved);
                    ApprovalTracker.Modify();
                    Handled := true;

                    UpdateTrackerDocument(ApprovalTracker, Status::Approved);
                end;
        end
    end;



    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnSetStatusToPendingApproval', '', false, false)]
    //procedure ReOpen(Var Variant: Variant)
    procedure OnSetStatusToPendingApproval(RecRef: RecordRef; var Variant: Variant; var isHandled: Boolean)
    var
        ApprovalTracker: record "Approval Tracker";
    begin
        case RecRef.Number of
            Database::"Approval Tracker":
                begin
                    RecRef.SetTable(ApprovalTracker);
                    ApprovalTracker.Validate(Status, ApprovalTracker.Status::"Pending");
                    ApprovalTracker.Modify();
                    isHandled := true;

                    UpdateTrackerDocument(ApprovalTracker, Status::Pending);
                end;
        end
    end;



    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnRejectApprovalRequest', '', false, false)]
    //procedure ReOpen(Var Variant: Variant)
    procedure OnRejectApprovalRequest(var ApprovalEntry: Record "Approval Entry")
    var
        ApprovalTracker: record "Approval Tracker";
    begin
        if ApprovalTracker.Get(ApprovalEntry."Tracker ID") then begin

            ApprovalTracker.Validate(Status, ApprovalTracker.Status::Rejected);
            ApprovalTracker.Modify();

            UpdateTrackerDocument(ApprovalTracker, Status::Rejected);
        end
    end;





    procedure CreateTracker(var Variant: Variant; DocumentNo: Code[20]; DocumentAmount: Decimal; DocumentType: Enum "Custom Document Type"; Dim1: Code[10];
                                                                                                                   Dim2: Code[10];
                                                                                                                   LoanSource: Option BOSA,FOSA,MICRO)
    var
        TrackerID: Code[20];
    begin
        RecRef.GetTable(Variant);

        TrackerID := 'X';

        ApprovalTracker.Reset;
        ApprovalTracker.SetRange("Table ID", RecRef.Number);
        ApprovalTracker.SetRange("Document No.", DocumentNo);
        if ApprovalTracker.FindFirst then begin

            if ApprovalTracker.Status = ApprovalTracker.Status::"Pending" then begin

                ApprovalTracker.Status := ApprovalTracker.Status::Open;
                ApprovalTracker.Modify;
                TrackerVariant := ApprovalTracker;
                //if CheckWorkflowEnabled(TrackerVariant) then
                //  OnCancelDocForApproval(TrackerVariant);

            end;
            if ApprovalTracker.Status = ApprovalTracker.Status::Approved then begin
                ApprovalTracker.Status := ApprovalTracker.Status::Open;
                ApprovalTracker.Modify;
            end;
            if ApprovalTracker.Status = ApprovalTracker.Status::Rejected then begin
                ApprovalTracker.Status := ApprovalTracker.Status::Open;
                ApprovalTracker.Modify;
            end;
        end;


        ApprovalTracker.Reset;
        ApprovalTracker.SetRange("Table ID", RecRef.Number);
        ApprovalTracker.SetRange("Document No.", DocumentNo);
        if ApprovalTracker.FindFirst then begin

            Message('DocumentType-Old: %1', DocumentType);
            if ApprovalTracker.Status = ApprovalTracker.Status::Open then begin

                ApprovalTracker."Document Type" := DocumentType;
                ApprovalTracker."Sender ID" := UserId;
                ApprovalTracker."Record ID to Approve" := RecRef.RecordId;
                ApprovalTracker."Document Amount" := DocumentAmount;
                ApprovalTracker."Loan Source" := LoanSource;
                ApprovalTracker."Global Dimension 1 Code" := Dim1;
                ApprovalTracker."Global Dimension 2 Code" := Dim2;
                ApprovalTracker."Responsibility Center" := GetResponsibilityCenter(ApprovalTracker);
                if ApprovalTracker.Name = '' then
                    ApprovalTracker.Name := UpdateTrackerName(ApprovalTracker);

                ApprovalTracker.Modify;

            end;
            if ApprovalTracker.Status = ApprovalTracker.Status::"Pending" then begin
                Error('Document Already Sent For Approval');
            end;
            if ApprovalTracker.Status = ApprovalTracker.Status::Approved then begin
                Error('Document Already Approved');
            end;
            if ApprovalTracker.Status = ApprovalTracker.Status::Rejected then begin
                Error('Document Already Rejected');
            end;

            TrackerID := ApprovalTracker."Tracker ID";

        end
        else begin

            //Message('DocumentType-New: %1', DocumentType);
            ApprovalTracker.Init;
            ApprovalTracker."Tracker ID" := '';
            ApprovalTracker."Table ID" := RecRef.Number;
            ApprovalTracker."Document Type" := DocumentType;
            ApprovalTracker."Document No." := DocumentNo;
            ApprovalTracker."Sender ID" := UserId;
            ApprovalTracker."Loan Source" := LoanSource;
            ApprovalTracker."Record ID to Approve" := RecRef.RecordId;
            ApprovalTracker."Document Amount" := DocumentAmount;
            ApprovalTracker."Global Dimension 1 Code" := Dim1;
            ApprovalTracker."Global Dimension 2 Code" := Dim2;
            ApprovalTracker."Responsibility Center" := GetResponsibilityCenter(ApprovalTracker);
            ApprovalTracker.Status := ApprovalTracker.Status::Open;
            ApprovalTracker.Name := UpdateTrackerName(ApprovalTracker);

            ApprovalTracker.Insert(true);

            TrackerID := ApprovalTracker."Tracker ID";
        end;



        if ApprovalTracker.Get(TrackerID) then begin
            TrackerVariant := ApprovalTracker;

            //Message('DocType: %1', ApprovalTracker."Document Type");
            CalwideApprMgt.SendTrackerApprovalRequest(ApprovalTracker);


            //if CheckWorkflowEnabled(TrackerVariant) then
            //  OnSendDocForApproval(TrackerVariant);
        end;
    end;



    procedure CreateCustomTracker(var Variant: Variant; DocumentNo: Code[20]; DocumentAmount: Decimal; DocumentType: Enum "Custom Document Type"; Dim1: Code[10];
                                                                                                                   Dim2: Code[10];
                                                                                                                   LoanSource: Option BOSA,FOSA,MICRO)
    var
        TrackerID: Code[20];
    begin
        RecRef.GetTable(Variant);

        TrackerID := 'X';

        ApprovalTracker.Reset;
        ApprovalTracker.SetRange("Table ID", RecRef.Number);
        ApprovalTracker.SetRange("Document No.", DocumentNo);
        if ApprovalTracker.FindFirst then begin

            if ApprovalTracker.Status = ApprovalTracker.Status::"Pending" then begin

                ApprovalTracker.Status := ApprovalTracker.Status::Open;
                ApprovalTracker.Modify;
                TrackerVariant := ApprovalTracker;

                //if CheckWorkflowEnabled(TrackerVariant) then
                //  OnCancelDocForApproval(TrackerVariant);

            end;
            if ApprovalTracker.Status = ApprovalTracker.Status::Approved then begin
                ApprovalTracker.Status := ApprovalTracker.Status::Open;
                ApprovalTracker.Modify;
            end;
            if ApprovalTracker.Status = ApprovalTracker.Status::Rejected then begin
                ApprovalTracker.Status := ApprovalTracker.Status::Open;
                ApprovalTracker.Modify;
            end;
        end;

        ApprovalTracker.Reset;
        ApprovalTracker.SetRange("Document No.", DocumentNo);
        if ApprovalTracker.FindFirst then begin
            ApprovalTracker.Delete();
        end;


        ApprovalTracker.Reset;
        ApprovalTracker.SetRange("Table ID", RecRef.Number);
        ApprovalTracker.SetRange("Document No.", DocumentNo);
        if ApprovalTracker.FindFirst then begin
            if ApprovalTracker.Status = ApprovalTracker.Status::Open then begin

                ApprovalTracker."Document Type" := ApprovalTracker."Document Type"::" ";
                ApprovalTracker."Custom Document Type" := DocumentType;
                ApprovalTracker."Sender ID" := UserId;
                ApprovalTracker."Record ID to Approve" := RecRef.RecordId;
                ApprovalTracker."Document Amount" := DocumentAmount;
                ApprovalTracker."Loan Source" := LoanSource;
                ApprovalTracker."Global Dimension 1 Code" := Dim1;
                ApprovalTracker."Global Dimension 2 Code" := Dim2;
                ApprovalTracker."Responsibility Center" := GetResponsibilityCenter(ApprovalTracker);
                if ApprovalTracker.Name = '' then
                    ApprovalTracker.Name := UpdateTrackerName(ApprovalTracker);

                ApprovalTracker.Modify;
                //Message('Rsp: %1', ApprovalTracker."Responsibility Center");

            end;
            if ApprovalTracker.Status = ApprovalTracker.Status::"Pending" then begin
                Error('Document Already Sent For Approval');
            end;
            if ApprovalTracker.Status = ApprovalTracker.Status::Approved then begin
                Error('Document Already Approved');
            end;
            if ApprovalTracker.Status = ApprovalTracker.Status::Rejected then begin
                Error('Document Already Rejected');
            end;

            TrackerID := ApprovalTracker."Tracker ID";

        end
        else begin

            ApprovalTracker.Init;
            ApprovalTracker."Tracker ID" := '';
            ApprovalTracker."Table ID" := RecRef.Number;
            ApprovalTracker."Document Type" := ApprovalTracker."Document Type"::" ";
            ApprovalTracker."Custom Document Type" := DocumentType;
            ApprovalTracker."Document No." := DocumentNo;
            ApprovalTracker."Sender ID" := UserId;
            ApprovalTracker."Loan Source" := LoanSource;
            ApprovalTracker."Record ID to Approve" := RecRef.RecordId;
            ApprovalTracker."Document Amount" := DocumentAmount;
            ApprovalTracker."Global Dimension 1 Code" := Dim1;
            ApprovalTracker."Global Dimension 2 Code" := Dim2;
            ApprovalTracker."Responsibility Center" := GetResponsibilityCenter(ApprovalTracker);
            ApprovalTracker.Status := ApprovalTracker.Status::Open;
            ApprovalTracker.Name := UpdateTrackerName(ApprovalTracker);

            //Message('Rsp2: %1', ApprovalTracker."Responsibility Center");
            ApprovalTracker.Insert(true);

            TrackerID := ApprovalTracker."Tracker ID";
        end;



        if ApprovalTracker.Get(TrackerID) then begin
            TrackerVariant := ApprovalTracker;

            CalwideApprMgt.SendCustomTrackerApprovalRequest(ApprovalTracker);

            //if CheckWorkflowEnabled(TrackerVariant) then
            //  OnSendDocForApproval(TrackerVariant);
        end;
    end;

    procedure CancelTracker(var Variant: Variant; DocumentNo: Code[20])
    var
        TrackerID: Code[20];
    begin
        RecRef.GetTable(Variant);

        TrackerID := 'X';
        ApprovalTracker.Reset;
        ApprovalTracker.SetRange("Table ID", RecRef.Number);
        ApprovalTracker.SetRange("Document No.", DocumentNo);
        if ApprovalTracker.FindFirst then begin

            if ApprovalTracker.Status = ApprovalTracker.Status::Open then begin

                CalwideApprMgt.CancelTrackerApprovalRequest(ApprovalTracker, true, true);

                TrackerVariant := ApprovalTracker;
                // if CheckWorkflowEnabled(TrackerVariant) then
                //   OnCancelDocForApproval(TrackerVariant);
            end;
            if ApprovalTracker.Status = ApprovalTracker.Status::"Pending" then begin

                //ApprovalTracker.Status := ApprovalTracker.Status::Open;
                //ApprovalTracker.Modify;

                //if ApprovalTracker."Document Type" = ApprovalTracker."Document Type"::" " then
                //  CalwideApprMgt.CancelTrackerApprovalRequest(ApprovalTracker, true, true)
                //else
                CalwideApprMgt.CancelCustomTrackerApprovalRequest(ApprovalTracker, true, true);

                TrackerVariant := ApprovalTracker;
                //if CheckWorkflowEnabled(TrackerVariant) then
                //  OnCancelDocForApproval(TrackerVariant);

            end;
            if ApprovalTracker.Status = ApprovalTracker.Status::Approved then begin
                Error('Document Already Approved');
            end;
            if ApprovalTracker.Status = ApprovalTracker.Status::Rejected then begin
                Error('Document Already Rejected');
            end;

            TrackerID := ApprovalTracker."Tracker ID";

        end
        else begin
            Error('Tracker not Found');
        end;
    end;





    procedure UpdateTrackerDocument(ApprovalTracker: Record "Approval Tracker"; Status: Enum "Approval Status Enum")
    var
        MemberActivities: Codeunit "Member Activities";
        Employee: Record Employee;

    begin


        case ApprovalTracker."Table ID" of

            /*
                        Database::"Purchase Header":
                            begin
                                PurchHeader.Get(ApprovalTracker."Document No.");

                                if Status = Status::Open then
                                    PurchHeader.Validate("Status", PurchHeader."Status"::Open);
                                if Status = Status::Pending then
                                    PurchHeader.Validate("Status", PurchHeader."Status"::"Pending Approval");
                                if Status = Status::Approved then
                                    PurchHeader.Validate("Status", PurchHeader."Status"::Released);
                                if Status = Status::Rejected then
                                    PurchHeader.Validate("Status", PurchHeader."Status"::Open);

                                PurchHeader.Modify;


                            end;
                            */


            Database::"HR Leave Planner Header":
                begin
                    HRLeavePlanner.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        HRLeavePlanner.Validate("Status", HRLeavePlanner."Status"::Open);
                    if Status = Status::Pending then
                        HRLeavePlanner.Validate("Status", HRLeavePlanner."Status"::Pending);
                    if Status = Status::Approved then
                        HRLeavePlanner.Validate("Status", HRLeavePlanner."Status"::Approved);
                    if Status = Status::Rejected then
                        HRLeavePlanner.Validate("Status", HRLeavePlanner."Status"::Rejected);

                    HRLeavePlanner.Modify;

                end;

            Database::"Agent Applications":
                begin
                    AgentApp.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        AgentApp.Validate("Approval Status", AgentApp."Approval Status"::Open);
                    if Status = Status::Pending then
                        AgentApp.Validate("Approval Status", AgentApp."Approval Status"::Pending);
                    if Status = Status::Approved then
                        AgentApp.Validate("Approval Status", AgentApp."Approval Status"::Approved);
                    if Status = Status::Rejected then
                        AgentApp.Validate("Approval Status", AgentApp."Approval Status"::Rejected);

                    AgentApp.Modify;

                end;

            Database::"Sacco Journal Header":
                begin
                    SaccoJournal.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        SaccoJournal.Validate("Status", SaccoJournal."Status"::Open);
                    if Status = Status::Pending then
                        SaccoJournal.Validate("Status", SaccoJournal."Status"::Pending);
                    if Status = Status::Approved then
                        SaccoJournal.Validate("Status", SaccoJournal."Status"::Approved);
                    if Status = Status::Rejected then
                        SaccoJournal.Validate("Status", SaccoJournal."Status"::Rejected);

                    SaccoJournal.Modify;

                end;
            Database::"IBT Header":
                begin
                    IBTHeader.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        IBTHeader.Validate("Status", IBTHeader."Status"::Open);
                    if Status = Status::Pending then
                        IBTHeader.Validate("Status", IBTHeader."Status"::Pending);
                    if Status = Status::Approved then
                        IBTHeader.Validate("Status", IBTHeader."Status"::Approved);
                    if Status = Status::Rejected then
                        IBTHeader.Validate("Status", IBTHeader."Status"::Rejected);

                    IBTHeader.Modify;

                end;

            Database::"Member Registration":
                begin
                    MemberApplication.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        MemberApplication.Validate("Status", MemberApplication."Status"::Open);
                    if Status = Status::Pending then
                        MemberApplication.Validate("Status", MemberApplication."Status"::Pending);
                    if Status = Status::Approved then
                        MemberApplication.Validate("Status", MemberApplication."Status"::Approved);
                    if Status = Status::Rejected then
                        MemberApplication.Validate("Status", MemberApplication."Status"::Rejected);

                    MemberApplication.Modify;

                    Commit();
                    if MemberApplication.Status = MemberApplication.Status::Approved then
                        MemberActivities.CreateMember(MemberApplication);

                end;


            Database::"Member Accounts Application":
                begin
                    SavingsApp.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        SavingsApp.Validate(Status, SavingsApp.Status::Open);
                    if Status = Status::Pending then
                        SavingsApp.Validate(Status, SavingsApp.Status::Pending);
                    if Status = Status::Approved then
                        SavingsApp.Validate(Status, SavingsApp.Status::Approved);
                    if Status = Status::Rejected then
                        SavingsApp.Validate(Status, SavingsApp.Status::Rejected);

                    SavingsApp.Modify;
                end;


            Database::"Fixed Deposit Accounts":
                begin
                    FDR.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        FDR.Validate("Approval Status", FDR."approval status"::Open);
                    if Status = Status::Pending then
                        FDR.Validate("Approval Status", FDR."approval status"::Pending);
                    if Status = Status::Approved then begin
                        FDR.Validate("Approval Status", FDR."approval status"::Approved);
                        FDR.PlaceFD;
                    end;
                    if Status = Status::Rejected then
                        FDR.Validate("Approval Status", FDR."approval status"::Rejected);


                    FDR.Modify;
                end;


            Database::"Defaulter Loan Recovery":
                begin
                    DefaulterLoanRecovery.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        DefaulterLoanRecovery.Validate(Status, DefaulterLoanRecovery.Status::Open);
                    if Status = Status::Pending then
                        DefaulterLoanRecovery.Validate(Status, DefaulterLoanRecovery.Status::Pending);
                    if Status = Status::Approved then
                        DefaulterLoanRecovery.Validate(Status, DefaulterLoanRecovery.Status::Approved);
                    if Status = Status::Rejected then
                        DefaulterLoanRecovery.Validate(Status, DefaulterLoanRecovery.Status::Rejected);

                    DefaulterLoanRecovery.Modify;
                end;

            Database::Loans:
                begin
                    Loans.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        Loans.Validate(Status, Loans.Status::Open);
                    if Status = Status::Pending then
                        Loans.Validate(Status, Loans.Status::Pending);
                    if Status = Status::Approved then
                        Loans.Validate(Status, Loans.Status::Approved);
                    if Status = Status::Rejected then
                        Loans.Validate(Status, Loans.Status::Rejected);

                    Loans.Modify;
                end;



            Database::"Loan Disbursement Header":
                begin
                    LoansBatch.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        LoansBatch.Validate(Status, LoansBatch.Status::Open);
                    if Status = Status::Pending then
                        LoansBatch.Validate(Status, LoansBatch.Status::Pending);
                    if Status = Status::Approved then
                        LoansBatch.Validate(Status, LoansBatch.Status::Approved);
                    if Status = Status::Rejected then
                        LoansBatch.Validate(Status, LoansBatch.Status::Rejected);

                    LoansBatch.Modify;
                end;


            Database::"Loan Changes":
                begin
                    LoanChanges.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        LoanChanges.Validate(Status, LoanChanges.Status::Open);
                    if Status = Status::Pending then
                        LoanChanges.Validate(Status, LoanChanges.Status::Pending);
                    if Status = Status::Approved then
                        LoanChanges.Validate(Status, LoanChanges.Status::Approved);
                    if Status = Status::Rejected then
                        LoanChanges.Validate(Status, LoanChanges.Status::Rejected);
                    LoanChanges.Modify;
                end;


            Database::"Security Sub.":
                begin
                    SecuritySubstitution.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        SecuritySubstitution.Validate(Status, SecuritySubstitution.Status::Open);
                    if Status = Status::Pending then
                        SecuritySubstitution.Validate(Status, SecuritySubstitution.Status::Pending);
                    if Status = Status::Approved then
                        SecuritySubstitution.Validate(Status, SecuritySubstitution.Status::Approved);
                    if Status = Status::Rejected then
                        SecuritySubstitution.Validate(Status, SecuritySubstitution.Status::Rejected);
                    SecuritySubstitution.Modify;
                end;




            Database::"Member Exit":
                begin

                    MemberExit.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        MemberExit.Validate(Status, MemberExit.Status::Open);
                    if Status = Status::Pending then
                        MemberExit.Validate(Status, MemberExit.Status::Pending);
                    if Status = Status::Approved then
                        MemberExit.Validate(Status, MemberExit.Status::Approved);
                    if Status = Status::Rejected then
                        MemberExit.Validate(Status, MemberExit.Status::Rejected);
                    MemberExit.Modify;
                end;


            Database::"Member Exit Notice":
                begin

                    MemberExitNotice.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        MemberExitNotice.Validate(Status, MemberExitNotice.Status::Open);
                    if Status = Status::Pending then
                        MemberExitNotice.Validate(Status, MemberExitNotice.Status::Pending);
                    if Status = Status::Approved then
                        MemberExitNotice.Validate(Status, MemberExitNotice.Status::Approved);
                    if Status = Status::Rejected then
                        MemberExitNotice.Validate(Status, MemberExitNotice.Status::Rejected);
                    MemberExitNotice.Modify;
                end;


            Database::"Member Changes":
                begin

                    MemberChanges.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        MemberChanges.Validate("Approval Status", MemberChanges."approval status"::Open);
                    if Status = Status::Pending then
                        MemberChanges.Validate("Approval Status", MemberChanges."approval status"::Pending);
                    if Status = Status::Approved then
                        MemberChanges.Validate("Approval Status", MemberChanges."approval status"::Approved);
                    if Status = Status::Rejected then
                        MemberChanges.Validate("Approval Status", MemberChanges."approval status"::Rejected);
                    MemberChanges.Modify;
                end;


            Database::"Standing Order Header":
                begin

                    STO.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        STO.Validate(Status, STO.Status::Open);
                    if Status = Status::Pending then
                        STO.Validate(Status, STO.Status::Pending);
                    if Status = Status::Approved then
                        STO.Validate(Status, STO.Status::Approved);
                    if Status = Status::Rejected then
                        STO.Validate(Status, STO.Status::Rejected);
                    STO.Modify;
                end;

            Database::"Cheque Book Application":
                begin

                    ChequeBookApplication.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        ChequeBookApplication.Validate(Status, ChequeBookApplication.Status::Open);
                    if Status = Status::Pending then
                        ChequeBookApplication.Validate(Status, ChequeBookApplication.Status::"Pending Approval");
                    if Status = Status::Approved then
                        ChequeBookApplication.Validate(Status, ChequeBookApplication.Status::Approved);
                    if Status = Status::Rejected then
                        ChequeBookApplication.Validate(Status, ChequeBookApplication.Status::Rejected);
                    ChequeBookApplication.Modify;
                end;


            Database::"Teller Transaction":
                begin

                    TellerTransaction.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        TellerTransaction.Validate(Status, TellerTransaction.Status::Open);
                    if Status = Status::Pending then
                        TellerTransaction.Validate(Status, TellerTransaction.Status::"Pending Approval");
                    if Status = Status::Approved then
                        TellerTransaction.Validate(Status, TellerTransaction.Status::Approved);
                    if Status = Status::Rejected then
                        TellerTransaction.Validate(Status, TellerTransaction.Status::Rejected);
                    TellerTransaction.Modify;
                end;


            Database::"Micro Credit Transactions":
                begin

                    MicroCreditTransactions.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        MicroCreditTransactions.Validate(Status, MicroCreditTransactions.Status::Open);
                    if Status = Status::Pending then
                        MicroCreditTransactions.Validate(Status, MicroCreditTransactions.Status::Pending);
                    if Status = Status::Approved then
                        MicroCreditTransactions.Validate(Status, MicroCreditTransactions.Status::Approved);
                    if Status = Status::Rejected then
                        MicroCreditTransactions.Validate(Status, MicroCreditTransactions.Status::Rejected);
                    MicroCreditTransactions.Modify;
                end;


            Database::"Account Transfers":
                begin

                    InterAccountTransfers.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        InterAccountTransfers.Validate(Status, InterAccountTransfers.Status::Open);
                    if Status = Status::Pending then
                        InterAccountTransfers.Validate(Status, InterAccountTransfers.Status::"Pending Approval");
                    if Status = Status::Approved then
                        InterAccountTransfers.Validate(Status, InterAccountTransfers.Status::Approved);
                    if Status = Status::Rejected then
                        InterAccountTransfers.Validate(Status, InterAccountTransfers.Status::Rejected);
                    InterAccountTransfers.Modify;
                end;


            Database::"Purchase Header":
                begin
                    PurchaseHeader.Reset();
                    PurchaseHeader.SetRange("No.", ApprovalTracker."Document No.");
                    if PurchaseHeader.FindFirst() then begin


                        if Status = Status::Open then
                            PurchaseHeader.Validate(Status, PurchaseHeader.Status::Open);
                        if Status = Status::Pending then
                            PurchaseHeader.Validate(Status, PurchaseHeader.Status::"Pending Approval");
                        if Status = Status::Approved then
                            PurchaseHeader.Validate(Status, PurchaseHeader.Status::Released);
                        if Status = Status::Rejected then
                            PurchaseHeader.Validate(Status, PurchaseHeader.Status::Open);
                        PurchaseHeader.Modify;

                    end
                    else
                        Error('Document No. Not Found');
                end;

            Database::"Payment Header":
                begin

                    PaymentHeader.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        PaymentHeader.Validate(Status, PaymentHeader.Status::Open);
                    if Status = Status::Pending then
                        PaymentHeader.Validate(Status, PaymentHeader.Status::Pending);
                    if Status = Status::Approved then
                        PaymentHeader.Validate(Status, PaymentHeader.Status::Approved);
                    if Status = Status::Rejected then
                        PaymentHeader.Validate(Status, PaymentHeader.Status::Rejected);
                    PaymentHeader.Modify;
                end;


            Database::"Loan Collateral Register":
                begin

                    LoanCollateralRegister.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        LoanCollateralRegister.Validate(Status, LoanCollateralRegister.Status::Open);
                    if Status = Status::Pending then
                        LoanCollateralRegister.Validate(Status, LoanCollateralRegister.Status::Pending);
                    if Status = Status::Approved then
                        LoanCollateralRegister.Validate(Status, LoanCollateralRegister.Status::Approved);
                    if Status = Status::Rejected then
                        LoanCollateralRegister.Validate(Status, LoanCollateralRegister.Status::Rejected);
                    LoanCollateralRegister.Modify;
                end;




            Database::"Collateral Collection":
                begin

                    CollateralCollection.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        CollateralCollection.Validate(Status, CollateralCollection.Status::Open);
                    if Status = Status::Pending then
                        CollateralCollection.Validate(Status, CollateralCollection.Status::Pending);
                    if Status = Status::Approved then
                        CollateralCollection.Validate(Status, CollateralCollection.Status::Approved);
                    if Status = Status::Rejected then
                        CollateralCollection.Validate(Status, CollateralCollection.Status::Rejected);
                    CollateralCollection.Modify;
                end;



            Database::"Monthly Checkoff Header":
                begin

                    MonthlyCheckoffHeader.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        MonthlyCheckoffHeader.Validate(Status, MonthlyCheckoffHeader.Status::Open);
                    if Status = Status::Pending then
                        MonthlyCheckoffHeader.Validate(Status, MonthlyCheckoffHeader.Status::Pending);
                    if Status = Status::Approved then
                        MonthlyCheckoffHeader.Validate(Status, MonthlyCheckoffHeader.Status::Approved);
                    if Status = Status::Rejected then
                        MonthlyCheckoffHeader.Validate(Status, MonthlyCheckoffHeader.Status::Rejected);
                    MonthlyCheckoffHeader.Modify;
                end;





            Database::"Bankers Cheque Application":
                begin

                    BankersChequeApplication.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        BankersChequeApplication.Validate(Status, BankersChequeApplication.Status::Open);
                    if Status = Status::Pending then
                        BankersChequeApplication.Validate(Status, BankersChequeApplication.Status::"Pending Approval");
                    if Status = Status::Approved then
                        BankersChequeApplication.Validate(Status, BankersChequeApplication.Status::Approved);
                    if Status = Status::Rejected then
                        BankersChequeApplication.Validate(Status, BankersChequeApplication.Status::Rejected);
                    BankersChequeApplication.Modify;
                end;


            Database::"Salary Header":
                begin

                    SalaryHeader.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        SalaryHeader.Validate(Status, SalaryHeader.Status::Open);
                    if Status = Status::Pending then
                        SalaryHeader.Validate(Status, SalaryHeader.Status::Pending);
                    if Status = Status::Approved then
                        SalaryHeader.Validate(Status, SalaryHeader.Status::Approved);
                    if Status = Status::Rejected then
                        SalaryHeader.Validate(Status, SalaryHeader.Status::Rejected);
                    SalaryHeader.Modify;
                end;




            Database::"Overdraft Header":
                begin

                    OverdraftHeader.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        OverdraftHeader.Validate(Status, OverdraftHeader.Status::Open);
                    if Status = Status::Pending then
                        OverdraftHeader.Validate(Status, OverdraftHeader.Status::Pending);
                    if Status = Status::Approved then
                        OverdraftHeader.Validate(Status, OverdraftHeader.Status::Approved);
                    if Status = Status::Rejected then
                        OverdraftHeader.Validate(Status, OverdraftHeader.Status::Rejected);
                    OverdraftHeader.Modify;
                end;



            Database::"Imprest Header":
                begin

                    ImprestHeader.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        ImprestHeader.Validate(Status, ImprestHeader.Status::Open);
                    if Status = Status::Pending then
                        ImprestHeader.Validate(Status, ImprestHeader.Status::Pending);
                    if Status = Status::Approved then
                        ImprestHeader.Validate(Status, ImprestHeader.Status::Approved);
                    if Status = Status::Rejected then
                        ImprestHeader.Validate(Status, ImprestHeader.Status::Rejected);
                    ImprestHeader.Modify;
                end;



            Database::"Imprest Surrender Header":
                begin

                    ImprestSurrenderHeader.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        ImprestSurrenderHeader.Validate(Status, ImprestSurrenderHeader.Status::Open);
                    if Status = Status::Pending then
                        ImprestSurrenderHeader.Validate(Status, ImprestSurrenderHeader.Status::Pending);
                    if Status = Status::Approved then
                        ImprestSurrenderHeader.Validate(Status, ImprestSurrenderHeader.Status::Approved);
                    if Status = Status::Rejected then
                        ImprestSurrenderHeader.Validate(Status, ImprestSurrenderHeader.Status::Rejected);
                    ImprestSurrenderHeader.Modify;
                end;




            Database::"MBanking Applications":
                begin

                    MBankingApplications.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        MBankingApplications.Validate(Status, MBankingApplications.Status::Open);
                    if Status = Status::Pending then
                        MBankingApplications.Validate(Status, MBankingApplications.Status::Pending);
                    if Status = Status::Approved then begin
                        MBankingApplications.Validate(Status, MBankingApplications.Status::Approved);
                        //CreateMBanking();
                    end;
                    if Status = Status::Rejected then
                        MBankingApplications.Validate(Status, MBankingApplications.Status::Rejected);
                    MBankingApplications.Modify;

                end;


            Database::"HR Leave Application.":
                begin

                    HRLeaveApplication.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        HRLeaveApplication.Validate(Status, HRLeaveApplication.Status::New);
                    if Status = Status::Pending then
                        HRLeaveApplication.Validate(Status, HRLeaveApplication.Status::"Pending Approval");
                    if Status = Status::Approved then begin
                        HRLeaveApplication.Validate(Status, HRLeaveApplication.Status::Approved);
                    end;
                    if Status = Status::Rejected then
                        HRLeaveApplication.Validate(Status, HRLeaveApplication.Status::Rejected);
                    HRLeaveApplication.Modify;

                end;

            Database::"HR Overtime Header":
                begin

                    HROvertimeHdr.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        HROvertimeHdr.Validate(Status, HROvertimeHdr.Status::Open);
                    if Status = Status::Pending then
                        HROvertimeHdr.Validate(Status, HROvertimeHdr.Status::Pending);
                    if Status = Status::Approved then
                        HROvertimeHdr.Validate(Status, HROvertimeHdr.Status::Approved);
                    if Status = Status::Rejected then
                        HROvertimeHdr.Validate(Status, HROvertimeHdr.Status::Rejected);
                    HROvertimeHdr.Modify;
                    Commit();
                    //




                    if HROvertimeHdr.Status = HROvertimeHdr.status::Approved then begin
                        Employee.reset;
                        Employee.SetRange("No.", HROvertimeHdr."Staff No.");
                        if Employee.FindFirst() then
                            Report.Run(Report::"Convert Overtime To Payroll", false, false, Employee);
                    end;


                end;
            Database::"PR Salary Advance":
                begin

                    PRSalaryAdv.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        PRSalaryAdv.Validate(Status, PRSalaryAdv.Status::Open);
                    if Status = Status::Pending then
                        PRSalaryAdv.Validate(Status, PRSalaryAdv.Status::Pending);
                    if Status = Status::Approved then
                        PRSalaryAdv.Validate(Status, PRSalaryAdv.Status::Approved);
                    if Status = Status::Rejected then
                        PRSalaryAdv.Validate(Status, PRSalaryAdv.Status::Rejected);
                    PRSalaryAdv.Modify;
                end;


            Database::"BBF Entitlement Header":
                begin


                    BBFHdr.Get(ApprovalTracker."Document No.");

                    if Status = Status::Open then
                        BBFHdr.Validate(Status, BBFHdr.Status::Open);
                    if Status = Status::Pending then
                        BBFHdr.Validate(Status, BBFHdr.Status::Pending);
                    if Status = Status::Approved then
                        BBFHdr.Validate(Status, BBFHdr.Status::Approved);
                    if Status = Status::Rejected then
                        BBFHdr.Validate(Status, BBFHdr.Status::Rejected);
                    BBFHdr.Modify;
                end;





        end;
    end;


    local procedure GetResponsibilityCenter(var ApprovalTracker: Record "Approval Tracker") RespCenter: Text
    begin
        RespCenter := '';

        case ApprovalTracker."Table ID" of
            Database::"Account Transfers":
                begin
                    InterAccountTransfers.Get(ApprovalTracker."Document No.");
                    RespCenter := InterAccountTransfers."Responsibility Center";
                end;
            Database::"IBT Header":
                begin
                    IBTHeader.Get(ApprovalTracker."Document No.");
                    RespCenter := IBTHeader."Responsibility Center";
                    Message(RespCenter);
                end;
            Database::"Sacco Journal Header":
                begin
                    SaccoJournal.Get(ApprovalTracker."Document No.");
                    RespCenter := SaccoJournal."Responsibility Center";
                end;
            Database::"Standing Order Header":
                begin
                    STO.Get(ApprovalTracker."Document No.");
                    RespCenter := STO."Responsibility Center";
                end;
            Database::"HR Overtime Header":
                begin
                    HROvertimeHdr.Get(ApprovalTracker."Document No.");
                    RespCenter := HROvertimeHdr."Responsibility Center";
                end;
            Database::"PR Salary Advance":
                begin
                    PRSalaryAdv.Get(ApprovalTracker."Document No.");
                    RespCenter := PRSalaryAdv."Responsibility Center";
                end;
            Database::"HR Leave Planner Header":
                begin
                    HRLeavePlannerHdr.Get(ApprovalTracker."Document No.");
                    RespCenter := HRLeavePlannerHdr."Responsibility Center";
                end;
            Database::"HR Leave Application.":
                begin
                    HRLeaveApplication.Get(ApprovalTracker."Document No.");
                    RespCenter := HRLeaveApplication."Responsibility Center";
                end;
            Database::"BBF Entitlement Header":
                begin
                    BBFHdr.Get(ApprovalTracker."Document No.");
                    RespCenter := BBFHdr."Responsibility Center";
                end;
        end;


        exit(RespCenter);
    end;

    local procedure UpdateTrackerName(var ApprovalTracker: Record "Approval Tracker"): Text
    begin


        case ApprovalTracker."Table ID" of
            Database::"Member Registration":
                begin
                    MemberApplication.Get(ApprovalTracker."Document No.");
                    ApprovalTracker.Name := SaccoJournal."Document No.";
                end;
            Database::"Sacco Journal Header":
                begin
                    SaccoJournal.Get(ApprovalTracker."Document No.");
                    ApprovalTracker.Name := MemberApplication.Name;
                end;
            Database::"Agent Applications":
                begin

                    AgentApp.Get(ApprovalTracker."Document No.");
                    ApprovalTracker.Name := AgentApp.Name;
                end;

            Database::"IBT Header":
                begin
                    IBTHeader.Get(ApprovalTracker."Document No.");
                    ApprovalTracker.Name := IBTHeader."Paying Account Name";
                end;

            Database::"Member Accounts Application":
                begin
                    SavingsApp.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := SavingsApp.Name;
                end;


            Database::"Fixed Deposit Accounts":
                begin
                    FDR.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := FDR.Name;
                end;


            Database::"Defaulter Loan Recovery":
                begin
                    DefaulterLoanRecovery.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := DefaulterLoanRecovery.Name;
                end;

            Database::Loans:
                begin
                    Loans.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := Loans."Member Name";
                    ApprovalTracker.Name2 := Loans."Loan Product Type Name";
                end;
            Database::"Loan Disbursement Header":
                begin
                    LoansBatch.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := LoansBatch."Posting Remarks";
                end;


            Database::"Loan Changes":
                begin
                    LoanChanges.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := LoanChanges."Member Name"
                end;


            Database::"Security Sub.":
                begin
                    SecuritySubstitution.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := SecuritySubstitution.Name;
                end;




            Database::"Member Exit":
                begin

                    MemberExit.Get(ApprovalTracker."Document No.");


                    ApprovalTracker.Name := MemberExit."Member Name";
                end;


            Database::"Member Exit Notice":
                begin

                    MemberExitNotice.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := MemberExitNotice.Name;
                end;


            Database::"Member Changes":
                begin

                    MemberChanges.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := MemberChanges.Name;
                end;


            Database::"Standing Order Header":
                begin

                    STO.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := STO.Name;
                end;

            Database::"Cheque Book Application":
                begin

                    ChequeBookApplication.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := ChequeBookApplication.Name;
                end;


            Database::"Teller Transaction":
                begin

                    TellerTransaction.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := TellerTransaction."Account Name";
                end;


            Database::"Micro Credit Transactions":
                begin

                    MicroCreditTransactions.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := MicroCreditTransactions."Group Name";
                end;


            Database::"Account Transfers":
                begin

                    InterAccountTransfers.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := InterAccountTransfers."Member No";
                end;

            Database::"Purchase Header":
                begin
                    PurchaseHeader.Reset();
                    PurchaseHeader.SetRange("No.", ApprovalTracker."Document No.");
                    if PurchaseHeader.FindFirst() then begin


                        ApprovalTracker.Name := PurchaseHeader."Buy-from Vendor Name";

                    end;
                end;

            Database::"Payment Header":
                begin

                    PaymentHeader.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := PaymentHeader.Name;
                end;


            Database::"Loan Collateral Register":
                begin

                    LoanCollateralRegister.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := LoanCollateralRegister."Account Name";
                end;




            Database::"Collateral Collection":
                begin

                    CollateralCollection.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := CollateralCollection."Account Name";
                end;



            Database::"Monthly Checkoff Header":
                begin

                    MonthlyCheckoffHeader.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := MonthlyCheckoffHeader."Employer Name";
                end;





            Database::"Bankers Cheque Application":
                begin

                    BankersChequeApplication.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := BankersChequeApplication."No.";
                end;


            Database::"Salary Header":
                begin

                    SalaryHeader.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := SalaryHeader."Account Name";
                end;




            Database::"Overdraft Header":
                begin

                    OverdraftHeader.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := OverdraftHeader."Account Name";
                end;



            Database::"Imprest Header":
                begin

                    ImprestHeader.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := ImprestHeader."No.";
                end;



            Database::"Imprest Surrender Header":
                begin

                    ImprestSurrenderHeader.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := ImprestSurrenderHeader.No;
                end;




            Database::"MBanking Applications":
                begin

                    MBankingApplications.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := MBankingApplications."Customer Name" + ': ' + MBankingApplications."Customer ID No" + ': ' + MBankingApplications."MPESA Mobile No";

                end;



            Database::"HR Leave Application.":
                begin

                    HRLeaveApplication.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := HRLeaveApplication.Names;

                end;
            Database::"HR Overtime Header":
                begin

                    HROvertimeHdr.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := HROvertimeHdr."Staff Name";

                end;
            Database::"PR Salary Advance":
                begin

                    PRSalaryAdv.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := PRSalaryAdv."Staff Name";

                end;

            Database::"HR Leave Planner Header":
                begin
                    HRLeavePlannerHdr.Get(ApprovalTracker."Document No.");
                    ApprovalTracker.Name := HRLeavePlannerHdr."Employee Name";

                end;

            Database::"BBF Entitlement Header":
                begin

                    BBFHdr.Get(ApprovalTracker."Document No.");

                    ApprovalTracker.Name := BBFHdr."Account Name";

                end;


        end;


        exit(ApprovalTracker.Name);
    end;






    var
        WorkFlowManagement: Codeunit "Workflow Management";
        WorkFlowResponseHandling: Codeunit "Workflow Response Handling";

        OnSendCustomDocApproval: Label 'Approval of a Custom Document is requested';
        RunWorkflowonSendCustomDocForApprovalCode: Label 'RUNWORKFLOWONSENDCUSTOMDOCFORAPPROVAL';
        OnCancelCustomDocApproval: Label 'Approval of a Custom Document is canceled';
        RunWorkflowonCancelCustomDocForApprovalCode: Label 'RUNWORKFLOWONCANCELCUSTOMDOCFORAPPROVAL';
        ApprovalTracker: Record "Approval Tracker";
        RecRef: RecordRef;
        TrackerVariant: Variant;


        status: Enum "Approval Status Enum";
        SaccoJournal: Record "Sacco Journal Header";
        AgentApp: Record "Agent Applications";
        IBTHeader: Record "IBT Header";
        MemberApplication: Record "Member Registration";
        Loans: Record Loans;
        LoansBatch: Record "Loan Disbursement Header";

        SavingsApp: Record "Member Accounts Application";
        FDR: Record "Fixed Deposit Accounts";
        DefaulterLoanRecovery: Record "Defaulter Loan Recovery";
        LoanChanges: Record "Loan Changes";
        SecuritySubstitution: Record "Security Sub.";
        MemberExit: Record "Member Exit";
        MemberExitNotice: Record "Member Exit Notice";
        MemberChanges: Record "Member Changes";
        STO: Record "Standing Order Header";
        ChequeBookApplication: Record "Cheque Book Application";
        TellerTransaction: Record "Teller Transaction";
        MicroCreditTransactions: Record "Micro Credit Transactions";
        InterAccountTransfers: Record "Account Transfers";
        PurchaseHeader: Record "Purchase Header";
        PaymentHeader: Record "Payment Header";
        LoanCollateralRegister: Record "Loan Collateral Register";
        CollateralCollection: Record "Collateral Collection";
        MonthlyCheckoffHeader: Record "Monthly Checkoff Header";
        BankersChequeApplication: Record "Bankers Cheque Application";
        SalaryHeader: Record "Salary Header";
        OverdraftHeader: Record "Overdraft Header";
        ImprestHeader: Record "Imprest Header";
        ImprestSurrenderHeader: Record "Imprest Surrender Header";
        MBankingApplications: Record "MBanking Applications";
        HRLeaveApplication: Record "HR Leave Application.";
        HRLeavePlanner: Record "HR Leave Planner Header";
        CalwideApprMgt: Codeunit "Calwide Approval Management";
        PurchHeader: Record "Purchase Header";
        HROvertimeHdr: Record "HR Overtime Header";
        HRLeavePlannerHdr: Record "HR Leave Planner Header";
        PRSalaryAdv: Record "PR Salary Advance";

        BBFHdr: Record "BBF Entitlement Header";
}