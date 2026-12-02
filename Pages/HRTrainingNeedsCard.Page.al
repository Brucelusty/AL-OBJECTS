Page 50693 "HR Training Needs Card"
{
    DeleteAllowed = false;
    PageType = Card;
    PromotedActionCategories = 'New,Process,Reports,Approvals,Training Need,Approval Request';
    SourceTable = "HR Training Needs";

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';
                Editable = FieldEditable;

                field("Code"; Rec.Code)
                {
                    ApplicationArea = Basic;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = Basic;
                    NotBlank = true;
                    ShowMandatory = true;
                }
                field(TrainingCategory; Rec."Training Category")
                {
                    ApplicationArea = Basic;
                }
                field(TrainingType; Rec."Training Type")
                {
                    ApplicationArea = Basic;
                }
                field(TotalCosts; Rec."Total Costs")
                {
                    ApplicationArea = Basic;
                    Enabled = false;
                }
                field(NeedSource; Rec."Need Source")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                }

                field(GlobalDimension1Code; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = Basic;
                }
                field(ResponsibilityCenter; Rec."Responsibility Center")
                {
                    ApplicationArea = Basic;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = Basic;
                    Editable = true;
                }
                field(GlobalDimension2Code; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = Basic;
                }

                field(StartDate; Rec."Start Date")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                }
                field(EndDate; Rec."End Date")
                {
                    ApplicationArea = Basic;
                }
                field(ReAssessmentDate; Rec."Re-Assessment Date")
                {
                    ApplicationArea = Basic;
                }

                field(Location; Rec.Location)
                {
                    ApplicationArea = Basic;
                }
                field(Provider; Rec.Provider)
                {
                    ApplicationArea = Basic;
                }
                field(ProviderName; Rec."Provider Name")
                {
                    ApplicationArea = Basic;
                }
                field(OtherProvider; Rec."Other Provider")
                {
                    ApplicationArea = Basic;
                }

            }
            group(Bonding)
            {
                Caption = 'Bonding';
                Editable = FieldEditable;
                field(BondageRequired; Rec."Bondage Required?")
                {
                    ApplicationArea = Basic;
                }
                field(BondageStartDate; Rec."Bondage Start Date")
                {
                    ApplicationArea = Basic;
                }
                field(BondageDuration; Rec."Bondage Duration")
                {
                    ApplicationArea = Basic;
                }
                field(BondageReleaseDate; Rec."Bondage Release Date")
                {
                    ApplicationArea = Basic;
                }
                field(AllowEarlyExitwithConditionsIfitsaBondedTraining; Rec."Allow Early Exit if Bonded?")
                {
                    ApplicationArea = Basic;
                    Caption = 'Allow Early Exit with Conditions? If its a Bonded Training';
                }
            }
        }
        area(factboxes)
        {
            systempart(Control26; Outlook)
            {
            }
            systempart(Control25; Notes)
            {
            }
        }
    }

    actions
    {
        area(processing)
        {
            group(ActionGroup23)
            {
                Caption = '&Functions';
                action(TrainingCosts)
                {
                    ApplicationArea = Basic;
                    Caption = 'Training Costs';
                    Image = TaskList;
                    Promoted = true;
                    PromotedCategory = Category5;
                    RunObject = Page "HR Training Cost";
                    RunPageLink = "Training ID" = field(Code);
                }
                action(TrainingBondingConditions)
                {
                    ApplicationArea = Basic;
                    Caption = 'Training Bonding Conditions';
                    Image = BOM;
                    Promoted = true;
                    PromotedCategory = Category5;
                    RunObject = Page "HR Training Bonding Cond. List";
                    RunPageLink = "Training Bonding Code" = field(Code);
                }
                action(SendApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Send A&pproval Request';
                    Enabled = not OpenApprovalEntriesExist;
                    Image = SendApprovalRequest;
                    Promoted = true;
                    PromotedCategory = Category6;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                    begin
                        //TESTFIELD("No of Posts");
                        /*TESTFIELD("Document No.");
                        TESTFIELD(Description);
                        TESTFIELD("Interest Due Date");*/
                        VarVariant := Rec;
                        //if CustomApprovals.CheckApprovalsWorkflowEnabled(VarVariant) then
                        //CustomApprovals.OnSendDocForApproval(VarVariant);

                    end;
                }
                action(CancelApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Cancel Approval Re&quest';
                    Enabled = OpenApprovalEntriesExist;
                    Image = Cancel;
                    Promoted = true;
                    PromotedCategory = Category6;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                    begin
                        VarVariant := Rec;
                        //CustomApprovals.OnCancelDocApprovalRequest(VarVariant);
                    end;
                }
                action(Approvals)
                {
                    ApplicationArea = Basic;
                    Caption = 'Approvals';
                    Image = Approvals;
                    Promoted = true;
                    PromotedCategory = Category6;

                    trigger OnAction()
                    var
                        //ApprovalEntries: Page "Approval Entries";
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                    begin

                        // approvalsMgmt.OpenApprovalEntriesPage(RecordId);
                    end;
                }
            }
            group(Functions)
            {
                Caption = 'Functions';
                action(Close)
                {
                    ApplicationArea = Basic;
                    Image = Close;
                    Promoted = true;
                    PromotedCategory = Category4;

                    trigger OnAction()
                    begin
                        if Confirm(Txt001, true) = false then exit;
                        Rec.Closed := true;
                    end;
                }
                action("Re-Open")
                {
                    ApplicationArea = Basic;
                    Image = OpenJournal;
                    Promoted = true;
                    PromotedCategory = Category4;

                    trigger OnAction()
                    begin
                        if Confirm(Txt002, true) = false then exit;
                        Rec.Closed := false;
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

    trigger OnInit()
    begin
        UpdateControls;
    end;

    trigger OnOpenPage()
    begin
        UpdateControls;
    end;

    var
        HRTrainingBondingCond: Record "HR Training Bonding Conditions";
        FieldEditable: Boolean;
        Txt001: label 'Do you want to close this training need?';
        Txt002: label 'Do you want to reopen this training need?';
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
        HRCodeunit: Codeunit "HR Codeunit.";
        OpenApprovalEntriesExistForCurrUser: Boolean;
        VarVariant: Variant;
        //CustomApprovals: Codeunit UnknownCodeunit39004245;
        OpenApprovalEntriesExist: Boolean;

    local procedure UpdateControls()
    begin
        if Rec.Closed = true then begin
            FieldEditable := false;
        end else begin
            FieldEditable := true;
        end;
    end;
}

