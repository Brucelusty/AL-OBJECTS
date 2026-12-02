
Page 50545 "Portal Registration Card"
{
    DeleteAllowed = false;
    PageType = Card;
    //InsertAllowed = false;
    SourceTable = "Member Registration";
    PromotedActionCategories = 'New,Process,Report,Account Signatories & NOK,Picture & Signature,Default Accounts,Approval Requests,Create,Other Options';

    layout
    {
        area(content)
        {

            group(General)
            {
                Caption = 'General';

                Editable = ApplicationDetailsEdit;
                field(No; Rec."No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                    Importance = Promoted;
                }
                field(FirstName; Rec."First Name")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;

                    trigger OnValidate()
                    begin
                        UpdateName;
                    end;
                }
                field(MiddleName; Rec."Middle Name")
                {
                    ApplicationArea = Basic;

                    trigger OnValidate()
                    begin
                        UpdateName;
                    end;
                }
                field(Surname; Rec.Surname)
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;

                    trigger OnValidate()
                    begin
                        UpdateName;
                    end;
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                    AssistEdit = true;
                    Importance = Promoted;
                    ShowMandatory = true;
                }
                field(SalutationCode; Rec."Salutation Code")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies the salutation code that will be used when you interact with the contact. The salutation code is only used in Word documents. To see a list of the salutation codes already defined, click the field.';
                }
                field("From Another Sacco"; Rec."From Another Sacco")
                {
                    ApplicationArea = Basic;
                }
                field(ApplicationDate; Rec."Application Date")
                {
                    ApplicationArea = Basic;
                    Caption = 'Application Date';
                    Editable = false;
                }


                field("ID Type"; Rec."ID Type")
                {
                    ApplicationArea = Basic;

                    trigger OnValidate()
                    begin
                        UpdateFields();
                    end;
                }
                field(IDNo; Rec."ID No.")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                    Enabled = IDBool;

                }
                field(Passport; Rec.Passport)
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                    Enabled = PassBool;

                }
                // field("Expiry Date"; "Expiry Date")
                // {
                //     caption = 'Alien / Passport Expiry Date';
                //     ApplicationArea = Basic;
                //     ShowMandatory = false;
                //     Visible = false;
                // }
                field(DateofBirth; Rec."Date of Birth")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                    trigger OnValidate()
                    begin
                        MemberAge := 0;
                        if Rec."Date of Birth" <> 0D then
                            MemberAge := Date2DMY(Today, 3) - Date2DMY(Rec."Date of Birth", 3);
                    end;
                }
                field(Age; MemberAge)
                {
                    Editable = false;
                    ApplicationArea = Basic;
                }
                field(KRAPIN; Rec."KRA PIN")
                {
                    ApplicationArea = Basic;

                }
                field(Gender; Rec.Gender)
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                }
                field(MaritalStatus; Rec."Marital Status")
                {
                    ApplicationArea = Basic;
                }
                field("Self Employed"; Rec."Self Employed")
                {
                    ApplicationArea = Basic;
                    trigger Onvalidate()
                    begin
                        UpdateFields();
                    end;
                }
                field("Industry Type"; Rec."Industry Type")
                {
                    ApplicationArea = Basic;
                    Caption = 'Industry';
                    Enabled = EmpSectorBool;
                }

                // field("Employement Sector"; "Employement Sector")
                // {

                //     ApplicationArea = Basic;
                //     Editable = EmpSectorBool;
                //     visible = false;
                // }

                field(EmployerCode; Rec."Employer Code")
                {
                    ApplicationArea = Basic;
                    Editable = SelfEmpBool;

                    trigger OnValidate()
                    begin
                        /*
                        //VALIDATE("Self Employed");
                        Customer.GET("Employer Code");
                        IF ((Customer."Self Employed"=TRUE) OR (Status<>Status::Open))THEN
                          Empstatus:=FALSE ELSE Empstatus:=TRUE;
                          "Payroll/Staff No.":='';
                        "Terms of Employment":="Terms of Employment"::" ";
                        "Appointment Date":=0D;
                        */

                    end;
                }
                field(EmployerName; Rec."Employer Name")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                /*
                field("Employment Section"; "Employment Section")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                    Editable = SelfEmpBool;
                }*/
                field(TermsofEmployment; Rec."Terms of Employment")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                    Editable = SelfEmpBool;
                }
                field(PayrollStaffNo; Rec."Payroll/Staff No.")
                {
                    ApplicationArea = Basic;
                    Editable = SelfEmpBool;

                    trigger OnValidate()
                    begin
                        if Rec."Payroll/Staff No." <> '' then
                            Rec.TESTFIELD("Employer Code");
                    end;
                }
                field(MemberCategory; Rec."Member Category")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                }
                field("Member Class"; Rec."Member Class")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;

                }
                field(CapturedBy; Rec."Captured By")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }


            }
            group(Communication)
            {
                Caption = 'Communication';

                Editable = ApplicationDetailsEdit;
                group(Address)
                {
                    Caption = 'Address';
                    field(PostCode; Rec."Post Code")
                    {
                        ApplicationArea = Basic, Suite;
                        Importance = Promoted;
                        ToolTip = 'Specifies the postal code.';
                    }
                    field("P.O. Box"; Rec.Address)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'P.O. Box';
                        ToolTip = 'Specifies the contact''s address.';
                    }
                    field("Physical Address"; Rec."Address 2")
                    {
                        ApplicationArea = Basic, Suite;
                        ShowMandatory = true;
                        Caption = 'Physical Address';
                        ToolTip = 'Specifies additional address information.';
                    }
                    field(City; Rec.City)
                    {
                        ApplicationArea = Basic, Suite;
                        ToolTip = 'Specifies the city where the contact is located.';
                    }
                    field(CountryRegionCode; Rec."Country/Region Code")
                    {
                        ApplicationArea = Basic, Suite;
                        ToolTip = 'Specifies the country/region of the address.';
                    }
                    field("Phone Code"; Rec."Phone Code")
                    {
                        ApplicationArea = Basic, Suite;

                    }
                    field(County; Rec.County)
                    {
                        ApplicationArea = Basic, Suite;

                    }
                }
                group(ContactDetails)
                {
                    Caption = 'Contact';
                    field(MobilePhoneNo; Rec."Mobile Phone No.")
                    {
                        ApplicationArea = Basic, Suite;
                        Style = Strong;
                        StyleExpr = true;
                        ShowMandatory = true;
                        ToolTip = 'Specifies the contact''s mobile telephone number.';
                    }
                    field(AlternativePhoneNo; Rec."Alternative Phone No.")
                    {
                        ApplicationArea = Basic, Suite;
                        ToolTip = 'Specifies the contact''s phone number.';
                    }
                    field(EMail; Rec."E-Mail")
                    {
                        ApplicationArea = Basic, Suite;
                        ExtendedDatatype = EMail;
                        Importance = Promoted;
                        ShowMandatory = true;

                        ToolTip = 'Specifies the email address of the contact.';
                    }
                }
            }
            group("Micro Credit")
            {
                visible = false;
                Editable = ApplicationDetailsEdit;
                field(GroupNo; Rec."Group No.")
                {
                    ApplicationArea = Basic;
                    LookupPageId = "Group List";
                }
            }
            group("Other Information")
            {

                Editable = ApplicationDetailsEdit;
                field(GlobalDimension2Code; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                    ShowMandatory = true;
                }
                field(RelationshipOfficer; Rec."Relationship Officer")
                {
                    ApplicationArea = Basic;
                    visible = false;
                }
                field(RelationshipOfficerName; Rec."Relationship Officer Name")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
                field(BranchManager; Rec."Branch Manager")
                {
                    ApplicationArea = Basic;
                    visible = false;
                }
                field(BranchManagerName; Rec."Branch Manager Name")
                {
                    ApplicationArea = Basic;
                    visible = false;
                }
                field(RecruitedbyType; Rec."Recruited by Type")
                {
                    ApplicationArea = Basic;
                    trigger Onvalidate()
                    begin
                        if Rec."Recruited by Type" = Rec."Recruited by Type"::"Walk In" then
                            WalkinBool := false
                        else
                            WalkinBool := true;
                    end;
                }
                field(RecruitedBy; Rec."Recruited By")
                {
                    ApplicationArea = Basic;
                    Caption = 'Recruited By';

                    Editable = WalkinBool;
                    trigger OnDrillDown()
                    var
                        Member: Record Members;
                    begin
                        if Rec."Recruited by Type" in [Rec."Recruited by Type"::"Board Member", Rec."Recruited by Type"::Member, Rec."Recruited by Type"::Staff] then begin
                            Member.Reset();
                            Member.SetRange("Member Category", Member."Member Category"::Member);
                            if Rec."Recruited by Type" = Rec."Recruited by Type"::"Board Member" then
                                Member.SetRange("Member Category", Member."Member Category"::"Board Members");
                            if Rec."Recruited by Type" = Rec."Recruited by Type"::Staff then
                                Member.SetRange("Member Category", Member."Member Category"::"Staff Members");
                            if Member.FindFirst() then
                                Page.Run(Page::"Member List", Member);
                        end;
                    end;
                }
                field(RecruitedByName; Rec."Recruited By Name")
                {
                    ApplicationArea = Basic;
                    Editable = true;
                }
            }
            group("Bank Details")
            {

                Editable = ApplicationDetailsEdit;

                field(BankCode; Rec."Bank Code")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                }
                field(BankName; Rec."Bank Name")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                }
                field(BranchCode; Rec."Branch Code")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                }
                field(BranchName; Rec."Branch Name")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                }
                field(BankAccountNo; Rec."Bank Account No.")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                }
                field("Swift Code"; Rec."Swift Code")
                {
                    ApplicationArea = Basic;


                }
                field("Previous Sacco No."; Rec."Previous Sacco No.")
                {
                    ApplicationArea = Basic;
                    Visible = false;
                }
            }
        }
    }


    actions
    {
        area(navigation)
        {
            group(All)
            {
                action("Attachment")
                {
                    ApplicationArea = Basic;
                    Image = Link;
                    Promoted = true;
                    PromotedCategory = Category7;
                    PromotedIsBig = true;

                    trigger OnAction()
                    var
                        DMSint: Record "DMS Endpoints";
                    begin

                        DMSint.RESET;
                        DMSint.SETRANGE(DMSint."Link Type", DMSint."Link Type"::MemberApp);
                        IF DMSint.FIND('-') THEN BEGIN
                            HYPERLINK(DMSint."Path" + Rec."No.");
                        END;
                    end;
                }
                action("Documents")
                {
                    ApplicationArea = Basic;
                    Image = AdjustEntries;
                    Promoted = true;
                    PromotedIsBig = true;
                    RunObject = Page "Portal Application Documents";
                    RunPageLink = "No." = field("No.");
                }
                action("Next of Kin")
                {
                    ApplicationArea = Basic;
                    Image = Picture;
                    //Image = NewLotProperties;
                    Promoted = true;
                    PromotedIsBig = true;
                    PromotedCategory = Category4;
                    RunObject = Page "Next of Kin App.";
                    RunPageLink = "No." = field("No.");
                }
                action("Nominee")
                {
                    ApplicationArea = Basic;
                    Image = NewLotProperties;
                    Promoted = true;
                    PromotedIsBig = true;
                    PromotedCategory = category4;
                    RunObject = Page "Nominee Application";
                    RunPageLink = "No." = field("No.");
                }
                action("Account Signatories")
                {
                    ApplicationArea = Basic;
                    //Image = NewSparkle;
                    Promoted = true;
                    Visible = false;
                    PromotedIsBig = true;
                    PromotedCategory = category4;
                    RunObject = Page "Account Signatories App.";
                    RunPageLink = Code = field("No.");
                }
                action("Property Codes")
                {
                    ApplicationArea = Basic;
                    Image = Properties;
                    Promoted = true;
                    PromotedIsBig = true;
                    PromotedCategory = category10;
                    RunObject = Page "Property Codes App";
                    RunPageLink = "Member No." = field("No.");
                }
                action("MemberClass")
                {
                    ApplicationArea = Basic;
                    Image = Properties;
                    Promoted = true;
                    PromotedIsBig = true;
                    PromotedCategory = category10;
                    RunObject = Page "Member Class Codes List";
                    RunPageLink = "Member No." = field("No.");
                }
                action("Create Member")
                {
                    ApplicationArea = Basic;
                    Image = Process;
                    Promoted = true;
                    PromotedCategory = Category8;

                    trigger OnAction()
                    var
                        Text002: label 'Are you sure you want to convert this application to membership?';
                    begin

                        Rec.TestField(Status, Rec.Status::Approved);

                        if Confirm('Are you sure you want to Create this Member?') then begin
                            MemberActivities.CreateMember(Rec);
                        end;
                    end;
                }
                action("Picture & Signature")
                {
                    ApplicationArea = Basic;
                    Image = Picture;
                    Promoted = true;
                    PromotedCategory = Category5;
                    PromotedIsBig = true;
                    RunObject = Page "Picture & Signature App.";
                    RunPageLink = "No." = field("No.");
                }
                action("Default Accounts")
                {
                    ApplicationArea = Basic;
                    Image = AdjustEntries;
                    Promoted = true;
                    PromotedIsBig = true;
                    PromotedCategory = Category6;
                    RunObject = Page "Default Savings Products";
                    RunPageLink = Code = field("No.");
                }
                action("Reset Default Products")
                {
                    ApplicationArea = Basic;

                    trigger OnAction()
                    begin
                        if Confirm('Are you sure you want to Reset Default Products?') then begin
                            Rec.DefaultAccounts;
                            Message('Done');
                        end;
                    end;
                }
            }
        }
        area(processing)
        {
            group(RequestApproval)
            {
                Caption = 'Request Approval';
                action(SendApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Send A&pproval Request';
                    Image = SendApprovalRequest;
                    Promoted = true;
                    PromotedCategory = Category7;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        NextofKinError: label 'You must specify next of Kin for this application.';
                        NextofKIN: Record "Service Item";
                        ProductFactory: Record "Service Item";
                        SavingsAccountRegistration: Record "Service Item";
                        DocumentType: Enum "Custom Document Type";
                    begin

                        CheckControls;


                        VarVariant := Rec;
                        CalwideApprovals.CreateCustomTracker(VarVariant, Rec."No.", 0, Documenttype::"Member Application", '', Rec."Global Dimension 2 Code", 0);
                    end;
                }
                action(CancelApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Cancel Approval Re&quest';
                    Image = Cancel;
                    Promoted = true;
                    PromotedCategory = Category7;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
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
                    PromotedCategory = Category7;

                    trigger OnAction()
                    var
                        ApprovalEntries: Page "Approval Entries";
                        approvalsMgmt: Codeunit "Approvals Mgmt.";
                        RecRef: RecordRef;
                        DocType: Option Quote,"Order",Invoice,"Credit Memo","Blanket Order","Return Order"," ","Member Application";
                    begin
                        VarVariant := Rec;
                        RecRef.GetTable(VarVariant);
                        DocType := Doctype::"Member Application";


                        ApprovalTracker.Reset;
                        ApprovalTracker.SetRange("Table ID", RecRef.Number);
                        ApprovalTracker.SetRange("Document No.", Rec."No.");
                        ApprovalTracker.SetRange("Document Type", DocType);
                        if ApprovalTracker.FindFirst then
                            approvalsMgmt.OpenApprovalEntriesPage(ApprovalTracker.RecordId);
                    end;
                }
                action(Comment)
                {
                    ApplicationArea = Basic;
                    Caption = 'Comments';
                    Image = ViewComments;
                    Promoted = true;
                    PromotedCategory = Category7;
                    ToolTip = 'View or add comments for the record.';
                    Visible = OpenApprovalEntriesExistForCurrUser;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                        RecRef: RecordRef;
                        DocType: Option Quote,"Order",Invoice,"Credit Memo","Blanket Order","Return Order"," ","Member Application";
                    begin
                        VarVariant := Rec;
                        RecRef.GetTable(VarVariant);
                        DocType := Doctype::"Member Application";


                        ApprovalTracker.Reset;
                        ApprovalTracker.SetRange("Table ID", RecRef.Number);
                        ApprovalTracker.SetRange("Document No.", Rec."No.");
                        ApprovalTracker.SetRange("Document Type", DocType);
                        if ApprovalTracker.FindFirst then
                            ApprovalsMgmt.GetApprovalComment(ApprovalTracker.RecordId);
                    end;
                }
                action("Reopen Document")
                {
                    ApplicationArea = Basic;
                    Promoted = true;
                    PromotedCategory = Category7;

                    trigger OnAction()
                    begin

                        if not Confirm('Are you sure you want to re-open document?') then exit;
                        Rec.Status := Rec.Status::Open;
                        Rec.Modify;
                    end;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin

        UpdateFields;

        if Rec."Account Category" = Rec."account category"::Individual then
            JointBool := true
        else
            JointBool := false;
    end;

    trigger OnModifyRecord(): Boolean
    begin

        if Rec."Account Category" = Rec."account category"::Individual then
            JointBool := true
        else
            JointBool := false;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Type := Rec.Type::Member;
        Rec."Account Category" := Rec."Account Category"::Individual;
    end;

    trigger OnOpenPage()
    begin
        UpdateFields;

        if Rec."Account Category" = Rec."account category"::Individual then
            JointBool := true
        else
            JointBool := false;
    end;

    trigger OnAfterGetCurrRecord()
    begin

        UpdateFields;
    end;

    local procedure UpdateFields()
    var
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
    begin
        if Rec.Status = Rec.Status::Open then begin
            ApplicationDetailsEdit := true;
        end
        else begin
            ApplicationDetailsEdit := false;
        end;

        if Rec."Recruited by Type" = Rec."Recruited by Type"::"Walk In" then
            WalkinBool := false
        else
            WalkinBool := true;

        MemberAge := 0;
        if Rec."Date of Birth" <> 0D then
            MemberAge := Date2DMY(Today, 3) - Date2DMY(Rec."Date of Birth", 3);


        if Rec."Self Employed" then
            SelfEmpBool := false
        else
            SelfEmpBool := true;

        EmpSectorBool := false;
        if Rec."Self Employed" then EmpSectorBool := true;


        IDBool := false;
        PassBool := false;

        if Rec."ID Type" = Rec."ID Type"::"National ID" then
            IDBool := true;
        if Rec."ID Type" = Rec."ID Type"::Passport then PassBool := true;

        OpenApprovalEntriesExistForCurrUser := ApprovalsMgmt.HasOpenApprovalEntriesForCurrentUser(Rec.RecordId);
    end;



    var
        VarVariant: Variant;
        ApplicationDetailsEdit: Boolean;
        UserSetup: Record "User Setup";
        CalwideApprovals: Codeunit "Calwide Approvals";
        GenSetup: Record "Sacco Setup";
        ApprovalTracker: Record "Approval Tracker";
        DocumentType: Option Quote,"Order",Invoice,"Credit Memo","Blanket Order","Return Order"," ","Member Application";
        MemberActivities: Codeunit "Member Activities";
        NextofKin: Record "Next of Kin.";
        NOK: Record "Next of Kin.";
        Nominee: Record Nominee;
        DefaultSavingsProducts: Record "Default Savings Products.";
        JointBool: Boolean;
        PassBool: Boolean;
        IDBool: Boolean;
        EmpSectorBool: Boolean;
        SelfEmpBool: Boolean;
        OpenApprovalEntriesExistForCurrUser: Boolean;

    local procedure UpdateName()
    begin
        Rec.Name := '';

        if (Rec."First Name" <> '') then
            Rec.Name += Rec."First Name";

        if (Rec."Middle Name" <> '') then
            Rec.Name += ' ' + Rec."Middle Name";

        if (Rec.Surname <> '') then
            Rec.Name += ' ' + Rec.Surname;
    end;


    procedure CheckControls()
    var
        Allocation: Decimal;
    begin
        Rec.TestField(Status, Rec.Status::Open);
        //TESTFIELD("First Name");
        Rec.TESTFIELD(Surname);

        if Rec."Account Category" = Rec."Account Category"::Individual then begin

            Rec.TESTFIELD("First Name");
            Rec.TESTFIELD(Surname);
            if Rec."ID Type" = Rec."ID Type"::"National ID" then Rec.TestField("ID No.");
            if Rec."ID Type" = Rec."ID Type"::Passport then Rec.TestField(Passport);
            Rec.TestField("Date of Birth");


            if not Rec."Self Employed" then begin


                //TestField("Employer Code");
                //TestField("Payroll/Staff No.");
                //TestField("Employment Section");
            end;

            if Rec.Gender = Rec.Gender::"  " then
                Error('Gender MUST have a value');

        end;

        //TestField("Post Code");
        Rec.TestField("Address 2");

        Rec.TestField("Mobile Phone No.");
        Rec.TESTFIELD("E-Mail");
        Rec.TestField("Captured By");
        Rec.TestField("Application Date");

        UserSetup.Get(UserId);

        if Rec."Global Dimension 2 Code" <> UserSetup."Global Dimension 2 Code" then begin
            UserSetup.TestField("Global Dimension 2 Code");
            Rec."Global Dimension 2 Code" := UserSetup."Global Dimension 2 Code";
            Rec.Modify;
        end;

        GenSetup.Get;

        Rec.CalcFields(Picture, Signature);
        if GenSetup."Member Picture Mandatory" = GenSetup."member picture mandatory"::"Picture & Signature" then begin
            if (not Rec.Picture.Hasvalue) or (not Rec.Signature.Hasvalue) then
                Error('This Application Does Not Contain a Picture or Signature.');
        end;
        if GenSetup."Member Picture Mandatory" = GenSetup."member picture mandatory"::Picture then begin
            if (not Rec.Picture.Hasvalue) then
                Error('This Application Does Not Contain a Picture');
        end;
        if GenSetup."Member Picture Mandatory" = GenSetup."member picture mandatory"::Signature then begin
            if (not Rec.Signature.Hasvalue) then
                Error('This Application Does Not Contain a Signature.');
        end;


        NextofKin.Reset;
        NextofKin.SetRange("No.", Rec."No.");
        NextofKin.SetFilter(Name, '<>%1', '');
        if not NextofKin.FindFirst then begin
            if GenSetup."Next of Kin Mandatory" = GenSetup."next of kin mandatory"::Yes then
                Error('Next Of Kin not Captured');
        end;
        NextofKin.Reset;
        NextofKin.SetRange("No.", Rec."No.");
        NextofKin.SetFilter(Name, '<>%1', '');
        if NextofKin.FindFirst then begin
            IF NextofKin."Date of Birth" = 0D then Error('Next Of Kin Date of Birth must have a value');
        end;

        Nominee.Reset;
        Nominee.SetRange("No.", Rec."No.");
        Nominee.SetFilter(Name, '<>%1', '');
        if not Nominee.FindFirst then begin
            if GenSetup."Nominee Mandatory" = GenSetup."Nominee mandatory"::Yes then
                Error('Nominee not Captured');
        end;


        if GenSetup."Kin % Allocation Mandatory" = GenSetup."kin % allocation mandatory"::Yes then begin
            Allocation := 0;
            NOK.Reset;
            NOK.SetRange("No.", Rec."No.");
            NOK.SetFilter(Name, '<>%1', '');
            if NOK.FindFirst then begin
                NOK.CalcSums("%Allocation");
                Allocation := NOK."%Allocation";
            end;


            if Allocation <> 100 then
                Error('Next of Kin Allocation Must Sum Up to 100');
        end;
        if GenSetup."Kin % Allocation Mandatory" = GenSetup."kin % allocation mandatory"::Yes then begin
            Allocation := 0;
            Nominee.Reset;
            Nominee.SetRange("No.", Rec."No.");
            Nominee.SetFilter(Name, '<>%1', '');
            if Nominee.FindFirst then begin
                Nominee.CalcSums("%Allocation");
                Allocation := Nominee."%Allocation";
            end;


            if Allocation <> 100 then
                Error('Nominee Allocation Must Sum Up to 100');
        end;

        if Rec."Group No." <> '' then begin
            DefaultSavingsProducts.Reset;
            DefaultSavingsProducts.SetRange(Code, Rec."No.");
            DefaultSavingsProducts.SetRange("Product Category", DefaultSavingsProducts."product category"::"Micro Member Deposit");
            if not DefaultSavingsProducts.FindFirst then
                Error('Kindly Add Micro Member Deposits Product if creating a Micro Member');
        end;
    end;

    var
        MemberAge: Integer;
        WalkinBool: Boolean;
}

