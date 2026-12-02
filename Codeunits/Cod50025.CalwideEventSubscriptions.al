codeunit 50025 "Calwide Event Subscriptions"
{




    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Page Management", 'OnBeforeGetConditionalCardPageID', '', false, false)]
    local procedure OnBeforeGetConditionalCardPageID(RecRef: RecordRef; var CardPageID: Integer; var IsHandled: Boolean);
    var
        MemberReg: Record "Member registration";
    begin

        case RecRef.Number of
            DATABASE::"Member Registration":
                Begin

                    RecRef.SetTable(MemberReg);
                    case MemberReg."Type" of
                        MemberReg."Type"::Member:
                            begin

                                CardPageID := Page::"Member Registration Card";
                                IsHandled := true;

                                if MemberReg."Account Category" = MemberReg."Account Category"::Joint then begin
                                    CardPageID := Page::"Joint Account Reg. Card";
                                    IsHandled := true;
                                end;
                            end;
                        MemberReg."Type"::group:
                            begin
                                if MemberReg."Group Section" = MemberReg."Group Section"::"Other Groups" then begin

                                    if MemberReg."Account Category" = MemberReg."Account Category"::Business then begin
                                        CardPageID := Page::"Business Registration Card";
                                        IsHandled := true;
                                    end
                                    else begin

                                        CardPageID := Page::"Group Registration Card";
                                        IsHandled := true;
                                    end;
                                end;
                                if MemberReg."Group Section" = MemberReg."Group Section"::"Micro Group" then begin
                                    CardPageID := Page::"Group Reg. Card - Micro";
                                    IsHandled := true;
                                end;
                            end;
                    end;
                end;
        end;
    End;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnApproveApprovalRequest', '', false, false)]
    local procedure OnApproveApprovalRequest(var ApprovalEntry: Record "Approval Entry")
    begin
        ApprovalEntry."Approved By" := UserId;
        ApprovalEntry.Modify();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnRejectApprovalRequest', '', false, false)]
    local procedure OnRejectApprovalRequest(var ApprovalEntry: Record "Approval Entry")
    begin
        ApprovalEntry."Rejected By" := UserId;
        ApprovalEntry.Modify();
    end;



    [EventSubscriber(ObjectType::Table, Database::"Approval Entry", 'OnBeforeMarkAllWhereUserisApproverOrSender', '', false, false)]

    local procedure OnBeforeMarkAllWhereUserisApproverOrSender(var ApprovalEntry: Record "Approval Entry"; var IsHandled: Boolean)
    var
        CustomApprover: TextBuilder;
        WUserGroup: Record "Workflow User Group";
        WUserGroupMember: Record "Workflow User Group Member";
        FilterText: Text;
    begin


        CustomApprover.Append(UserId);
        WUserGroupMember.Reset();
        WUserGroupMember.SetRange("User Name", UserId);
        if WUserGroupMember.FindSet() then
            repeat
                CustomApprover.Append('|' + WUserGroupMember."Workflow User Group Code");
            until WUserGroupMember.Next() = 0;



        ApprovalEntry.FilterGroup := -1; // Used to support the cross-column search
        FilterText := CustomApprover.ToText();
        ApprovalEntry.SetFilter("Approver ID", FilterText);
        ApprovalEntry.SetFilter("Sender ID", FilterText);
        if ApprovalEntry.FindSet() then
            repeat
                ApprovalEntry.Mark(true);
            until ApprovalEntry.Next() = 0;

        ApprovalEntry.MarkedOnly(true);
        ApprovalEntry.FilterGroup(0);
        IsHandled := true;
    end;


    [EventSubscriber(ObjectType::Table, Database::"Purchase Header", 'OnBeforeGetNoSeriesCode', '', false, false)]

    local procedure OnBeforeGetNoSeriesCode(PurchSetup: Record "Purchases & Payables Setup"; var NoSeriesCode: Code[20]; var IsHandled: Boolean; var PurchaseHeader: Record "Purchase Header")
    var
        Sales: Record "Sales & Receivables Setup";
    begin

        NoSeriesCode := '';
        Sales.get();
        case PurchaseHeader."Document Type" of
            PurchaseHeader."Document Type"::"Purchase Requisition":
                NoSeriesCode := Sales."Purchase Requisition Nos";
        end;
        if NoSeriesCode <> '' then
            IsHandled := true;
    end;




    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnBeforeCheckUserAsApprovalAdministrator', '', false, false)]
    local procedure OnBeforeCheckUserAsApprovalAdministrator(ApprovalEntry: Record "Approval Entry"; var IsHandled: Boolean)
    var
        UserGroupMember: Record "Workflow User Group Member";

    begin


        IsHandled := false;

        UserGroupMember.RESET;
        UserGroupMember.SETRANGE("Workflow User Group Code", ApprovalEntry."Approver ID");
        UserGroupMember.SETRANGE("User Name", USERID);
        IF UserGroupMember.FINDFIRST THEN BEGIN
            IsHandled := true;
        END;
    end;



    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnAfterRejectSelectedApprovalRequest', '', false, false)]
    local procedure OnAfterRejectSelectedApprovalRequest(var ApprovalEntry: Record "Approval Entry")
    var
        CalwideAppMgt: Codeunit "Calwide Approval Management";
    begin
        CalwideAppMgt.RejectApprovalRequest(ApprovalEntry);

    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnBeforeApproveSelectedApprovalRequest', '', false, false)]
    local procedure OnBeforeApproveSelectedApprovalRequest(var ApprovalEntry: Record "Approval Entry"; var IsHandled: Boolean)
    var
        CalwideAppMgt: Codeunit "Calwide Approval Management";
    begin
        CalwideAppMgt.ApproveApprovalRequest(ApprovalEntry);

        IsHandled := true;
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line", 'OnBeforeCode', '', false, false)]

    local procedure OnBeforeCode(var GenJnlLine: Record "Gen. Journal Line"; CheckLine: Boolean; var IsPosted: Boolean; var GLReg: Record "G/L Register")
    var
        AccountingPeriod: Record "Accounting Period";
    begin
        AccountingPeriod.Reset();
        AccountingPeriod.SetRange("Starting Date", CalcDate('-CM', GenJnlLine."Posting Date"), CalcDate('CM', GenJnlLine."Posting Date"));
        if AccountingPeriod.FindFirst() then begin
            if AccountingPeriod."Close Posting Period" then begin
                Error('Posting Period %1 Closed By %2', AccountingPeriod.Name, AccountingPeriod."Posting Period Closed By");
            end;
        end;

        if GenJnlLine."Posting Date" > Today then
            Error('Future Dates are not acceptable when posting transactions: %1', GenJnlLine."Posting Date");


    end;


}
