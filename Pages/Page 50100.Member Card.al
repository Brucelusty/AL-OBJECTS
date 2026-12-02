
Page 50100 "Member Card"
{
    DelayedInsert = false;
    DeleteAllowed = false;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    PageType = Card;
    SourceTable = Members;
    SourceTableView = where(Type = const(Member));
    PromotedActionCategories = 'New,Process,Report,Picture & Signature,Account Signatories & NOK, Member Accounts & Loans, Monthly Contribution,Others,Portal,Unblock Accounts,Property Codes & Member Class';

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';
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
                    ShowMandatory = true;

                    trigger OnValidate()
                    begin
                        UpdateName;
                    end;
                }
                field(Surname; Rec.Surname)
                {
                    ApplicationArea = Basic;

                    trigger OnValidate()
                    begin
                        UpdateName;
                    end;
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                    AssistEdit = true;
                    Editable = false;
                    Importance = Promoted;
                    ShowMandatory = true;
                }
                field("Available Guarantorship"; AvailableGuarantorship)
                {
                    ApplicationArea = All;
                    AssistEdit = true;
                    Editable = false;
                    Importance = Promoted;
                    ShowMandatory = true;
                }
                field("Block Guarantorship"; Rec."Block Guarantorship")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Block Mobile Loan"; Rec."Block Mobile Loan")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }

                field(SalutationCode; Rec."Salutation Code")
                {
                    ApplicationArea = Basic, Suite;
                    ToolTip = 'Specifies the salutation code that will be used when you interact with the contact. The salutation code is only used in Word documents. To see a list of the salutation codes already defined, click the field.';
                }
                field(OldMemberNo; Rec."Old Member No.")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("From Another Sacco"; Rec."From Another Sacco")
                {
                    ApplicationArea = Basic;
                }
                field(IDNo; Rec."ID No.")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                }
                field(Age; MemberAge)
                {
                    Editable = false;
                    ApplicationArea = Basic;
                }
                field(FileLocation; FileLocation)
                {
                    ApplicationArea = Basic;
                }
                field(FileLocationUser; FileLocationUser)
                {
                }
                field(Passport; Rec.Passport)
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                }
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
                    ShowMandatory = true;
                }
                field(EmployerCode; Rec."Employer Code")
                {
                    ApplicationArea = Basic;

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
                field(TermsofEmployment; Rec."Terms of Employment")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                }
                field("Employment Section"; Rec."Employment Section")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                }
                field(PayrollStaffNo; Rec."Payroll/Staff No.")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;

                    trigger OnValidate()
                    begin
                        //TESTFIELD("Employer Code");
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
                field(Blocked; Rec.Blocked)
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(CapturedBy; Rec."Captured By")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(MemberStatus; Rec."Member Status")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Industry Type"; Rec."Industry Type")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
            }
            group(Communication)
            {
                Caption = 'Communication';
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
                }
                group(ContactDetails)
                {
                    Caption = 'Contact';
                    field(PhoneNo; Rec."Phone No.")
                    {
                        ApplicationArea = Basic, Suite;
                        ToolTip = 'Specifies the contact''s phone number.';
                    }
                    field(MobilePhoneNo; Rec."Mobile Phone No.")
                    {
                        ApplicationArea = Basic, Suite;
                        ToolTip = 'Specifies the contact''s mobile telephone number.';
                    }
                    field(EMail; Rec."E-Mail")
                    {
                        ApplicationArea = Basic, Suite;
                        ExtendedDatatype = EMail;
                        Importance = Promoted;
                        ToolTip = 'Specifies the email address of the contact.';
                    }
                }
            }

            group("Other Information")
            {

                field(GlobalDimension2Code; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                    ShowMandatory = true;
                }
                field(RelationshipOfficer; Rec."Relationship Officer")
                {
                    ApplicationArea = Basic;
                }
                field(RelationshipOfficerName; Rec."Relationship Officer Name")
                {
                    ApplicationArea = Basic;
                }
                field(BranchManager; Rec."Branch Manager")
                {
                    ApplicationArea = Basic;
                }
                field(BranchManagerName; Rec."Branch Manager Name")
                {
                    ApplicationArea = Basic;
                }
                field(RecruitedbyType; Rec."Recruited by Type")
                {
                }
                field(RecruitedBy; Rec."Recruited By")
                {
                    ApplicationArea = Basic;
                    Caption = 'Recruited By';
                }

                field(RecruitedByName; Rec."Recruited By Name")
                {
                    ApplicationArea = Basic;
                }
            }
            group("Bank Details")
            {
                field(BankCode; Rec."Bank Code")
                {
                    ApplicationArea = Basic;
                }
                field(BankName; Rec."Bank Name")
                {
                    ApplicationArea = Basic;
                }
                field(BranchCode; Rec."Branch Code")
                {
                    ApplicationArea = Basic;
                }
                field(BranchName; Rec."Branch Name")
                {
                    ApplicationArea = Basic;
                }
                field(BankAccountNo; Rec."Bank Account No.")
                {
                    ApplicationArea = Basic;
                }
                field("Swift Code"; Rec."Swift Code")
                {
                    ApplicationArea = Basic;
                }
            }

            part("Member Change Log"; "Member Change Log")
            {
                SubPageLink = "Member No." = field("No.");
            }

        }
        area(factboxes)
        {
            part(Control9; "Loans Summary")
            {
                SubPageLink = "Member No." = field("No.");
            }
            part(control10; "Savings Summary")
            {
                SubPageLink = "Member No." = field("No.");
            }
            part(Control59; "Info Base")
            {
                SubPageLink = "Member No." = field("No.");
            }
            part(Control58; "Member Details FactBox")
            {
                SubPageLink = "Member No." = field("No.");
            }
            /*
            part(Control56; "Member Statistics FactBox")
            {
                SubPageLink = "No." = field("No.");
            }
            part(Control57; "Loans Statistics FactBox")
            {
                SubPageLink = "Member No." = field("No.");
            }
            */
        }
    }

    actions
    {
        area(navigation)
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
            action("Member Accounts")
            {
                ApplicationArea = Basic;
                Image = Account;
                Promoted = true;
                PromotedCategory = category6;
                PromotedIsBig = true;
                RunObject = Page "Member Accounts List";
                RunPageLink = "Member No." = field("No.");
            }
            action("Member Loans")
            {
                ApplicationArea = Basic;
                Promoted = true;
                Image = EntryStatistics;
                PromotedCategory = Category6;
                PromotedIsBig = true;
                RunObject = Page "Loans Statistics";
                RunPageLink = "Member No." = field("No.");
            }
            action("Next of Kin")
            {
                ApplicationArea = Basic;
                Image = NewLotProperties;
                Promoted = true;
                PromotedCategory = Category5;
                PromotedIsBig = true;
                RunObject = Page "Next of Kin";
                RunPageLink = "No." = field("No.");
            }
            action("Nominee")
            {
                ApplicationArea = Basic;
                Image = NewLotProperties;
                Promoted = true;
                PromotedCategory = Category5;
                PromotedIsBig = true;
                RunObject = Page Nominee;
                RunPageLink = "No." = field("No.");
            }
            action("Account Signatories")
            {
                ApplicationArea = Basic;
                Image = NewSparkle;
                Promoted = true;
                Visible = false;
                PromotedCategory = Category5;
                PromotedIsBig = true;
                RunObject = Page "Account Signatories";
                RunPageLink = Code = field("No.");
            }
            action("Property Codes")
            {
                ApplicationArea = Basic;
                Image = Properties;
                Promoted = true;
                PromotedCategory = Category11;
                PromotedIsBig = true;
                RunObject = Page "Property Codes";
                RunPageLink = "Member No." = field("No.");
            }
            action(MemberClass)
            {
                ApplicationArea = Basic;
                Image = Properties;
                Promoted = true;
                PromotedCategory = Category11;
                PromotedIsBig = true;
                RunObject = Page "Member Class Codes List";
                RunPageLink = "Member No." = field("No.");
            }
            action("Info Base")
            {
                ApplicationArea = Basic;
                Image = Info;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                RunObject = Page "Information Base";
                RunPageLink = "Member No." = field("No.");
            }

            action("Dividend Instruction")
            {
                ApplicationArea = Basic;
                Image = Info;
                Promoted = true;
                PromotedCategory = Category8;
                PromotedIsBig = true;
                RunObject = Page "Dividend Instruction";
                RunPageLink = "Member No." = field("No.");
            }

            action("Reset File Location")
            {
                ApplicationArea = Basic;
                Image = Absence;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Category8;

                trigger OnAction()
                var
                    Log: record "File Movement Log";
                    UserSetup: Record "User Setup";
                begin

                    UserSetup.Reset();
                    UserSetup.SetRange("Reset File Movement", true);
                    UserSetup.SetRange("User ID", UserId);
                    if not UserSetup.FindFirst() then
                        Error('You do not have the right to reset file movement');


                    UserSetup.Reset();
                    UserSetup.SetRange("File Movement Admin", true);
                    if UserSetup.FindFirst() then begin
                        UserSetup.TestField("File Movement Group");


                        Log.Reset();
                        Log.SetFilter("Member No.", Rec."No.");
                        if Log.findlast() then begin
                            Log."Date Returned" := today;
                            Log.Modify();

                            Log.Init();
                            Log."Line No." := 0;
                            Log."Member No." := Rec."No.";
                            Log."Member Name" := Rec.Name;
                            Log."Source Location" := '';
                            Log."Source Name" := '';
                            Log."Source User" := '';
                            Log."Current Location" := UserSetup."File Movement Group";
                            Log."Current Name" := UserSetup."File Movement Group";
                            Log."Current User" := UserSetup."User ID";
                            Log."Movement Date" := Today;
                            Log."File Movement Reference" := Rec."No.";
                            Log."Entry Type" := Log."Entry Type"::" ";
                            Log."Date Returned" := Today;

                            Log.Insert();
                            Message('File Returned to Registry');

                        end
                        else begin

                            Log.Init();
                            Log."Line No." := 0;
                            Log."Member No." := Rec."No.";
                            Log."Member Name" := Rec.Name;
                            Log."Source Location" := '';
                            Log."Source Name" := '';
                            Log."Source User" := '';
                            Log."Current Location" := UserSetup."File Movement Group";
                            Log."Current Name" := UserSetup."File Movement Group";
                            Log."Current User" := UserSetup."User ID";
                            Log."Movement Date" := Today;
                            Log."File Movement Reference" := Rec."No.";
                            Log."Entry Type" := Log."Entry Type"::" ";
                            Log."Date Returned" := Today;

                            Log.Insert();
                            Message('File Added to Registry');
                        end;
                    end
                    else begin
                        Error('File Admin Not Set Up');
                    end;
                end;
            }
            action("Portal Uploads")
            {
                ApplicationArea = Basic;
                Image = Info;
                Promoted = true;
                PromotedCategory = Category9;
                PromotedIsBig = true;
                RunObject = Page "Portal Uploads";
                RunPageLink = "Member No." = field("No.");

            }
            action("Monthly Contibutions")
            {
                ApplicationArea = Basic;
                Image = NewToDo;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Category7;
                RunObject = Page "Monthly Contributions";
                RunPageLink = "Member No." = field("No.");
            }
            action("Exempt SMS")
            {
                ApplicationArea = Basic;
                Image = Absence;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Category7;
                RunObject = Page "Members SMS List";
                RunPageLink = "Member No" = field("No.");

            }


        }
        area(reporting)
        {

            action("Loan Balance Request")
            {
                ApplicationArea = Basic;
                Image = FinChargeMemo;
                Promoted = true;
                PromotedCategory = Process;
                visible = false;
                trigger OnAction()
                var
                    Loans: Record Loans;
                begin
                    Loans.Reset();
                    Loans.SetRange("Member No.", Rec."No.");
                    if Loans.FindFirst() then
                        Report.Run(Report::"Loan Balances Request", true, false, Loans);
                end;
            }
            action("Print Membership Card")
            {
                ApplicationArea = Basic;
                Image = Customer;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    Members.Reset;
                    Members.SetRange("No.", Rec."No.");
                    if Members.FindFirst then
                        Report.Run(50101, true, false, Members);
                end;
            }

            action("OLD Member Statement")
            {
                ApplicationArea = Basic;
                Image = StyleSheet;
                Promoted = true;
                visible = false;
                PromotedCategory = "Report";
                PromotedIsBig = true;


                trigger OnAction()
                begin
                    Members.Reset;
                    Members.SetRange("No.", Rec."No.");
                    if Members.FindFirst then
                        Report.Run(Report::"Old Detailed Member Statement", true, false, Members);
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
                begin
                    Members.Reset;
                    Members.SetRange("No.", Rec."No.");
                    if Members.FindFirst then
                        Report.Run(Report::"Detailed Member Statement", true, false, Members);
                end;
            }
            action("Board P9")
            {
                ApplicationArea = Basic;
                Image = StyleSheet;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    Members.Reset;
                    Members.SetRange("No.", Rec."No.");
                    if Members.FindFirst then
                        Report.Run(Report::"P9 Report - Board", true, false, Members);
                end;
            }

            action("E-mail Member Statement")
            {
                ApplicationArea = Basic;
                Image = Email;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    Members.Reset;
                    Members.SetRange("No.", Rec."No.");
                    if Members.FindFirst then
                        Report.Run(Report::"E-Mail Member Statement", true, false, Members);
                end;
            }
            action("Loan Guarantors")
            {
                ApplicationArea = Basic;
                Image = "Report";
                Promoted = true;
                PromotedCategory = "Report";

                trigger OnAction()
                begin
                    Members.Reset;
                    Members.SetRange("No.", Rec."No.");
                    if Members.Find('-') then
                        Report.Run(50044, true, false, Members);
                end;
            }
            action("Loans Guaranteed")
            {
                ApplicationArea = Basic;
                Image = "Report";
                Promoted = true;
                PromotedCategory = "Report";

                trigger OnAction()
                begin
                    Members.Reset;
                    Members.SetRange("No.", Rec."No.");
                    if Members.Find('-') then
                        Report.Run(50045, true, false, Members);
                end;
            }

            //Staff Pay Slip
            /*
                         action("Loan Balance Report")
                        {
                            ApplicationArea = Basic;
                            Image = "Report";
                            Promoted = true;
                            PromotedCategory = "Report";

                            trigger OnAction()
                            begin
                                Members.Reset;
                                Members.SetRange("No.", "No.");
                                if Members.Find('-') then
                                    Report.Run(50045, true, false, Members);
                            end;
                        }*/


            action("Unblock Accounts")
            {
                ApplicationArea = Basic;
                Promoted = true;
                Visible = false;
                PromotedCategory = category9;

                trigger OnAction()
                begin
                    if Confirm('Are you sure you want to unblock all accounts') then begin
                        MemberAccounts.Reset;
                        MemberAccounts.SetRange("Member No.", Rec."No.");
                        if MemberAccounts.FindFirst then begin
                            MemberAccounts.ModifyAll(Blocked, MemberAccounts.Blocked::" ");
                            MemberAccounts.ModifyAll(Status, MemberAccounts.Status::Active);
                            Rec."Member Status" := Rec."Member Status"::Active;
                            Rec.Modify;
                            Message('Updated');
                        end;
                    end;
                end;
            }
            action("Create Portal Users")
            {
                ApplicationArea = Basic;
                Promoted = true;
                PromotedCategory = category9;

                trigger OnAction()
                var
                    CalwidePortal: Codeunit "Calwide Portal";
                begin
                    if Confirm('Are you sure you want to create this portal user') then begin
                        CalwidePortal.CreatePortalUser(Rec."No.");
                    end;

                end;
            }
            action("Get Profile")
            {
                ApplicationArea = Basic;
                Promoted = true;
                PromotedCategory = category9;

                trigger OnAction()
                var
                    CalwidePortal: Codeunit "Calwide Portal";
                begin
                    if Confirm('Are you sure you want to get user profile') then begin
                        message(CalwidePortal.GetMemberProfile(Rec."No.", ''));
                    end;

                end;
            }
            action("Picture & Signature")
            {
                ApplicationArea = Basic;
                Image = Picture;
                Promoted = true;
                PromotedCategory = category4;

                trigger OnAction()
                var
                    ImageData: Record "Member Images";
                begin
                    ImageData.Reset;
                    ImageData.SetRange(ImageData."Member No.", Rec."No.");
                    if ImageData.Find('-') then begin
                        Page.Run(50164, ImageData);
                    end;
                end;
            }

            action("Update staff Nos")
            {
                ApplicationArea = Basic;
                Image = Picture;
                Promoted = true;
                Visible = false;
                PromotedCategory = category4;

                trigger OnAction()
                var
                    Emp: Record Customer;
                    Cust: Record Members;
                begin
                    Cust.Reset();
                    Cust.SetRange("Registration Date", DMY2Date(01, 12, 2022), Today);
                    if Cust.FindFirst() then begin
                        repeat
                            if Emp.Get(Cust."Employer Code") then begin
                                if Cust."Registration Date" >= DMY2Date(01, 12, 2022) then begin
                                    if Cust."Employer Code" <> '001' then
                                        if Cust."Employer Code" <> '002' then
                                            if not Emp."Employer Based Staff Nos" then begin
                                                if Cust."Payroll/Staff No." <> Cust."No." then begin
                                                    Cust."Payroll/Staff No." := Cust."No.";
                                                    Cust.Modify();
                                                    commit;
                                                end
                                            end;
                                end;
                            end;
                        until Cust.Next() = 0;
                        message('UPdates');
                    end;
                end;
            }
        }
    }

    trigger OnOpenPage()
    var

    begin
        Updatefields();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Logs: Record "File Movement Log";
        MemberActivities: Codeunit "Member Activities";
        Savings: Record "Savings Accounts";
        Legacy: Codeunit Legacy;
        Setup: Record "Sacco Setup";
    begin

        Updatefields();
        Setup.Get();

        AvailableGuarantorship := (MemberActivities.GetAccountBalance(Legacy.GetDepositAccount(Rec."No.")) * Setup."Guarantors Multiplier") - MemberActivities.GetMemberCommittedDeposits(Legacy.GetDepositAccount(Rec."No."), true);

        if UserSetup.Get(UserId) then begin
            if (Rec."Member Category" = Rec."Member Category"::"Staff Members") or (Rec."Member Category" = Rec."Member Category"::"Board Members") then begin
                if Rec."Payroll/Staff No." <> UserSetup."Staff No" then begin
                    if UserSetup."View Staff Accounts" = false then
                        Error('You Are Not SetUp to View Other Staff''s Accounts');
                end;
            end;
        end else
            Error('You Are Not SetUp As a User under User Setup');

        if UserSetup.Get(UserId) then begin
            if Rec."Member Category" = Rec."member category"::"Board Members" then begin
                if UserSetup."View Board Accounts" = false then
                    Error('You Are Not SetUp to View Board Members Accounts');
            end;
        end else
            Error('You Are Not SetUp to View Board Members Accounts');


        Logs.Reset();
        Logs.SetFilter("Member No.", Rec."No.");
        if Logs.findlast() then begin
            FileLocation := Logs."Current Location";
            FileLocationUser := Logs."Current User";


        end;



    end;

    var
        Members: Record Members;
        MemberAccounts: Record "Savings Accounts";
        UserSetup: Record "User Setup";
        FileLocation: Code[50];
        FileLocationUser: Code[50];
        AvailableGuarantorship: Decimal;
        MemberAge: Integer;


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

    local procedure Updatefields()
    begin
        MemberAge := 0;
        if Rec."Date of Birth" <> 0D then
            MemberAge := Date2DMY(Today, 3) - Date2DMY(Rec."Date of Birth", 3);
    end;




}

