codeunit 50150 "HR Leave Approval Mgt"
{
    var
        WFMgt: Codeunit "Workflow Management";
        WFEventHandling: Codeunit "Workflow Event Handling";
        NoWorkFlowEnabledErr: Label 'No approval Workflow for Leave Applications is enabled';
        LeaveSendForApprovalDescTxt: Label 'Approval of a leave application is sent';
        LeaveApprovalReqCancelledDescTxt: Label 'Approval request for a leave application is cancelled';

    [IntegrationEvent(false, false)]
    procedure OnSendLeaveForApproval(var HRLeaveApp: Record "HR Leave Application.")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnCancelLeaveApprovalRequest(var HRLeaveApp: Record "HR Leave Application.")
    begin
    end;

    procedure RunWFOnSendLeaveForApprovalCode(): Code[128]
    begin
        exit('RUNWORKFLOWONSENDLEAVEFORAPPROVAL');
    end;

    procedure RunWFOnCancelLeaveApprovalCode(): Code[128]
    begin
        exit('RUNWORKFLOWONCANCELLEAVEFORAPPROVAL');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"HR Leave Approval Mgt", 'OnSendLeaveForApproval', '', true, true)]
    procedure SubRunWFOnSendLeaveForApproval(var HRLeaveApp: Record "HR Leave Application.")
    begin
        WFMgt.HandleEvent(RunWFOnSendLeaveForApprovalCode(), HRLeaveApp);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"HR Leave Approval Mgt", 'OnCancelLeaveApprovalRequest', '', true, true)]
    procedure SubRunWFOnCancelLeaveApproval(var HRLeaveApp: Record "HR Leave Application.")
    begin
        WFMgt.HandleEvent(RunWFOnCancelLeaveApprovalCode(), HRLeaveApp);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Event Handling", 'OnAddWorkflowEventsToLibrary', '', true, true)]
    local procedure OnAddWorkflowEventsToLibrary()
    begin
        WFEventHandling.AddEventToLibrary(RunWFOnSendLeaveForApprovalCode(), Database::"HR Leave Application.", LeaveSendForApprovalDescTxt, 0, false);
        WFEventHandling.AddEventToLibrary(RunWFOnCancelLeaveApprovalCode(), Database::"HR Leave Application.", LeaveApprovalReqCancelledDescTxt, 0, false);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnPopulateApprovalEntryArgument', '', false, false)]
    procedure OnPopulateApprovalEntryArgument(var RecRef: RecordRef; var ApprovalEntryArgument: Record "Approval Entry"; WorkflowStepInstance: Record "Workflow Step Instance")
    var
        HRLeaveApp: Record "HR Leave Application.";
    begin
        if RecRef.Number = Database::"HR Leave Application." then begin
            RecRef.SetTable(HRLeaveApp);
            ApprovalEntryArgument."Document No." := HRLeaveApp."Application Code";
            ApprovalEntryArgument."Table ID" := Database::"HR Leave Application.";
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnSetStatusToPendingApproval', '', false, false)]
    procedure SubOnSetStatusToPendingApproval(RecRef: RecordRef; var Variant: Variant; var IsHandled: Boolean)
    var
        HRLeaveApp: Record "HR Leave Application.";
    begin
        if RecRef.Number = Database::"HR Leave Application." then begin
            RecRef.SetTable(HRLeaveApp);
            HRLeaveApp.Validate(Status, HRLeaveApp.Status::"Pending Approval");
            HRLeaveApp.Modify(true);
            Variant := HRLeaveApp;
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnRejectApprovalRequest', '', false, false)]
    procedure SubOnRejectApprovalRequest(var ApprovalEntry: Record "Approval Entry")
    var
        HRLeaveApp: Record "HR Leave Application.";
        RecRef: RecordRef;
    begin
        RecRef.Get(ApprovalEntry."Record ID to Approve");
        if RecRef.Number = Database::"HR Leave Application." then begin
            RecRef.SetTable(HRLeaveApp);
            HRLeaveApp.Validate(Status, HRLeaveApp.Status::Rejected);
            HRLeaveApp.Modify(true);
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnOpenDocument', '', true, true)]
    local procedure OnOpenDocument(RecRef: RecordRef; var Handled: Boolean)
    var
        HRLeaveApp: Record "HR Leave Application.";
    begin
        if RecRef.Number = Database::"HR Leave Application." then begin
            RecRef.SetTable(HRLeaveApp);
            HRLeaveApp.Validate(Status, HRLeaveApp.Status::New);
            HRLeaveApp.Modify(true);
            Handled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnReleaseDocument', '', true, true)]
    local procedure SubOnReleaseDocument(RecRef: RecordRef; var Handled: Boolean)
    var
        HRLeaveApp: Record "HR Leave Application.";
    begin
        if RecRef.Number = Database::"HR Leave Application." then begin
            RecRef.SetTable(HRLeaveApp);
            HRLeaveApp.Validate(Status, HRLeaveApp.Status::Approved);
            HRLeaveApp.Modify(true);
            Handled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnApproveApprovalRequest', '', false, false)]
    procedure SubOnApproveApprovalRequest(var ApprovalEntry: Record "Approval Entry")
    var
        HRLeaveApp: Record "HR Leave Application.";
        RecRef: RecordRef;
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
    begin
        RecRef.Get(ApprovalEntry."Record ID to Approve");
        if RecRef.Number = Database::"HR Leave Application." then begin
            if not ApprovalsMgmt.HasOpenOrPendingApprovalEntries(ApprovalEntry."Record ID to Approve") then begin
                RecRef.SetTable(HRLeaveApp);
                HRLeaveApp.Validate(Status, HRLeaveApp.Status::Approved);
                HRLeaveApp.Modify(true); // This invokes the Status validate trigger which posts leave ledger entries automatically
            end;
        end;
    end;

    procedure CheckLeaveApprovalPossible(var HRLeaveApp: Record "HR Leave Application."): Boolean
    begin
        if not WFMgt.CanExecuteWorkflow(HRLeaveApp, RunWFOnSendLeaveForApprovalCode()) then
            Error(NoWorkFlowEnabledErr);
        exit(true);
    end;
}