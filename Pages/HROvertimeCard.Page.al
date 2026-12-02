Page 50780 "HR Overtime Card"
{
    PageType = Card;
    PromotedActionCategories = 'Manage,Process,Report,Approval';
    SourceTable = "HR Overtime Header";

    layout
    {
        area(content)
        {
            group(General)
            {
                field(ApplicationCode; Rec."Application Code")
                {
                    ApplicationArea = Basic;
                }
                field(ApplicationDate; Rec."Application Date")
                {
                    ApplicationArea = Basic;
                }
                field(StaffNo; Rec."Staff No.")
                {
                    ApplicationArea = Basic;
                }
                field(StaffName; Rec."Staff Name")
                {
                    ApplicationArea = Basic;
                }
                field(GlobalDimension1Code; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = Basic;
                }
                field(GlobalDimension2Code; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = Basic;
                }
                field("Start Date"; Rec."Start Date")
                {
                    ApplicationArea = Basic;
                    visible = false;
                }
                field("End Date"; Rec."End Date")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field(WeekendHours; Rec."WeekDay Hours")
                {
                    ApplicationArea = Basic;
                }
                field(HolidayHours; Rec."Sunday/Holiday Hours")
                {
                    ApplicationArea = Basic;
                }

                field(TotalOvertimeHours; Rec."Total Overtime Hours")
                {
                    ApplicationArea = Basic;
                }
                field("Basic Pay"; Rec."Basic Pay")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("OverTime Amount"; Rec."OverTime Amount")
                {
                    ApplicationArea = Basic;
                }
                field(ConvertTo; Rec."Convert To?")
                {
                    ApplicationArea = Basic;
                }
                field(Converted; Rec.Converted)
                {
                    ApplicationArea = Basic;
                }
                field(PostedtoPayroll; Rec."Posted to Payroll")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field("Responsibility Center"; Rec."Responsibility Center")
                {
                    ApplicationArea = Basic;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }


            }
            group(Lines)
            {
                part("HR Overtime Lines"; "HR Overtime Lines")
                {
                    ApplicationArea = Basic, Suite;
                    SubPageLink = "Application Code" = field("Application Code");
                }
            }
        }
    }


    actions
    {
        area(Processing)
        {

            action(CalculateOverTime)
            {
                ApplicationArea = Basic;
                Caption = 'Calculate Overtime';
                Image = Overdue;
                Promoted = true;
                PromotedCategory = Process;
                trigger OnAction()

                begin
                    if Confirm('Calculate the overtime ? ', false) then begin
                        Rec.HasValidLines();
                        Rec."OverTime Amount" := Rec.CalculateOverTime();
                        Rec.Modify();
                        Commit();
                        Message('Overtime Amount has been updated!');
                    end;
                end;
            }

            group(RequestApproval)
            {
                Caption = 'Request Approval';
                action(SendApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Send A&pproval Request';
                    Image = SendApprovalRequest;
                    Promoted = true;
                    PromotedCategory = Category4;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        DocumentType: Enum "Custom Document Type";
                        VarVariant: Variant;
                    begin
                        Rec.HasValidLines;
                        Rec."OverTime Amount" := Rec.CalculateOverTime();
                        //Modify();
                        Commit();

                        Rec.TestField("OverTime Amount");

                        VarVariant := Rec;
                        CalwideApprovals.CreateCustomTracker(VarVariant, Rec."Application Code", 0, DocumentType::"HR OverTime", Rec."Global Dimension 1 Code", Rec."Global Dimension 2 Code", 0);
                    end;
                }

                action(CancelApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Cancel Approval Re&quest';
                    Image = Cancel;
                    Promoted = true;
                    PromotedCategory = Category4;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        VarVariant: Variant;
                    begin
                        Rec.TestField(Status, Rec.Status::Pending);

                        VarVariant := Rec;
                        CalwideApprovals.CancelTracker(VarVariant, Rec."Application Code");
                    end;
                }
                action(Approvals)
                {
                    ApplicationArea = Basic;
                    Caption = 'Approvals';
                    Image = Approvals;
                    Promoted = true;
                    PromotedCategory = Category4;

                    trigger OnAction()
                    var
                        ApprovalEntries: Page "Approval Entries";
                        approvalsMgmt: Codeunit "Approvals Mgmt.";
                        RecRef: RecordRef;
                        DocType: Enum "Custom Document Type";
                        ApprovalTracker: Record "Approval Tracker";
                    begin
                        approvalsMgmt.OpenApprovalEntriesPage(Rec.RecordId);

                        ApprovalTracker.Reset;
                        ApprovalTracker.SetRange("Table ID", RecRef.Number);
                        ApprovalTracker.SetRange("Document No.", Rec."Application Code");
                        ApprovalTracker.SetRange("Document Type", DocType::"HR OverTime");
                        if ApprovalTracker.FindFirst then
                            approvalsMgmt.OpenApprovalEntriesPage(ApprovalTracker.RecordId);
                    end;
                }
                action("Reopen Document")
                {
                    ApplicationArea = Basic;
                    Promoted = true;
                    PromotedCategory = Category4;

                    trigger OnAction()
                    begin
                        Rec.TestField(status, Rec.status::Approved);
                        if not Confirm('Are you sure you want to re-open document?') then exit;
                        Rec.Status := Rec.Status::Open;
                        Rec.Modify;
                    end;
                }
            }

        }



        area(creation)
        {
            /* action(Convert)
            {
                ApplicationArea = Basic;
                Image = ProjectExpense;
                Promoted = true;
                PromotedCategory = Category4;

                trigger OnAction()
                begin
                    //TESTFIELD(Status,Status::Approved);

                    if Confirm('Do you want to convert this Overtime?', true) = false then exit;

                    if Converted = true then
                        Message(Txt001);

                    if "Convert To?" = "convert to?"::" " then
                        Message(Txt002);

                    if "Convert To?" = "convert to?"::"Convert to Leave" then begin

                        Message(Txt003);
                        Converted := true;
                    end;


                    if "Convert To?" = "convert to?"::"Convert to Pay" then begin

                        Message(Txt004);
                        Converted := true;
                    end;
                end;
            } */
            action("Overtime Report")
            {
                ApplicationArea = Basic;
                Image = PrintReport;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    Overtime.Reset;
                    Overtime.SetRange(Overtime."Application Code", Rec."Application Code");
                    if Overtime.Find('-') then
                        Report.Run(Report::"HR Overtime Report", true, true, Overtime);
                end;
            }
        }
    }


    trigger OnOpenPage()
    var
        HRSetup: Record "HR Setup.";
        UserSetup: Record "User Setup";
        isHr: Boolean;
        isApprover: Boolean;
        ApprovalEntry: Record "Approval Entry";
        WUGroup: Record "Workflow User Group Member";
    begin

        isApprover := false;
        ApprovalEntry.Reset();
        ApprovalEntry.SetRange("Document No.", Rec."Application Code");
        ApprovalEntry.SetRange(Status, ApprovalEntry.Status::Open);
        if ApprovalEntry.FindSet() then
            repeat
                isApprover := (ApprovalEntry."Approver ID" = UserId);
                if not isApprover then begin
                    WUGroup.Reset();
                    WUGroup.SetRange("User Name", UserId);
                    WUGroup.SetRange("Workflow User Group Code", ApprovalEntry."Approver ID");
                    isApprover := WUGroup.FindFirst();
                end;
            until (ApprovalEntry.Next() = 0) or (isApprover = true);


        UserSetup.Reset();
        UserSetup.SetRange("User ID", UserId);
        UserSetup.SetRange("Is HR", true);
        isHr := not UserSetup.IsEmpty;


        if (not isHr) and (not isApprover) then begin

            Rec.FilterGroup(50);
            Rec.SetFilter("Created By", UserId);
            Rec.FilterGroup(0);
        end;

        CurrPage.Editable := true;
        if Rec.Status <> Rec.Status::Open then
            CurrPage.Editable := false;
        UpdatePageControl();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Employee: Record Employee;
    begin
        UpdatePageControl();
        //trigger OnValidate()
    end;

    procedure UpdatePageControl()
    begin
        CurrPage.Editable := false;
        if Rec.Status = Rec.Status::Open then
            CurrPage.Editable := true;
    end;


    var
        HRSetup: Record "HR Setup.";
        Txt001: label 'This overtime has already been converted';
        Txt002: label 'Kindly select what you want to convert to';
        Txt003: label 'Overtime succesfully converted to Leave';
        Txt004: label 'Overtime succesfully converted to Pay';
        Overtime: Record "HR Overtime Header";
        CalwideApprovals: Codeunit "Calwide Approvals";
}
