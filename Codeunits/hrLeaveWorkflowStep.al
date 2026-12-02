codeunit 50151 "HR Leave Workflow Setup"
{
    var
        WFSetup: Codeunit "Workflow Setup";
        HRLeaveAppMgt: Codeunit "HR Leave Approval Mgt";
        LeaveCategoryTxt: Label 'HR_LEAVE';
        LeaveCategoryDescTxt: Label 'HR Leave Application Workflow';
        LeaveWFCodeTxt: Label 'HR_LEAVE_WF';
        LeaveWFDescTxt: Label 'HR Leave Application Approval Workflow';
        LeaveConditionTxt: Label '<?xml version="1.0" encoding="utf-8" standalone="yes"?><ReportParameters><DataItems><DataItem name="HR Leave Application.">%1</DataItem></DataItems></ReportParameters>', Locked = true;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Setup", 'OnAddWorkflowCategoriesToLibrary', '', true, true)]
    local procedure OnAddWorkflowCategoriesToLibrary()
    begin
        WFSetup.InsertWorkflowCategory(LeaveCategoryTxt, LeaveCategoryDescTxt);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Setup", 'OnInsertWorkflowTemplates', '', true, true)]
    local procedure OnInsertWorkflowTemplates()
    var
        Workflow: Record Workflow;
    begin
        WFSetup.InsertWorkflowTemplate(Workflow, LeaveWFCodeTxt, LeaveWFDescTxt, LeaveCategoryTxt);
        InsertLeaveWorkflowDetails(Workflow);
        WFSetup.MarkWorkflowAsTemplate(Workflow);
    end;

    local procedure InsertLeaveWorkflowDetails(var Workflow: Record Workflow)
    var
        WFStepArgument: Record "Workflow Step Argument";
        WFResponseHandling: Codeunit "Workflow Response Handling";
        HRLeaveApp: Record "HR Leave Application.";
    begin
        WFStepArgument.Init();
        WFStepArgument.Type := WFStepArgument.Type::Response;
        WFStepArgument."Approver Type" := WFStepArgument."Approver Type"::Approver;
        WFStepArgument."Approver Limit Type" := WFStepArgument."Approver Limit Type"::"Approver Chain";
        WFStepArgument."Show Confirmation Message" := true;

        HRLeaveApp.Init();

        WFSetup.InsertRecApprovalWorkflowSteps(
            Workflow,
            StrSubstNo(LeaveConditionTxt, WFSetup.Encode(HRLeaveApp.GetView())),
            HRLeaveAppMgt.RunWFOnSendLeaveForApprovalCode(),
            WFResponseHandling.CreateApprovalRequestsCode(),
            WFResponseHandling.SendApprovalRequestForApprovalCode(),
            HRLeaveAppMgt.RunWFOnCancelLeaveApprovalCode(),
            WFStepArgument,
            true,
            true
        );
    end;
}