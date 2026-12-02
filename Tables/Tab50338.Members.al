/// <summary>
/// Table Members (ID 52188763).
/// Old Registered members
/// </summary>
table 50338 Members
{
    Caption = 'Members';
    DataClassification = ToBeClassified;
    DrillDownPageId = "Member Listing";
    LookupPageId = "Member Listing";
    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
        }
        field(2; Name; Text[100])
        {
            Caption = 'Name';
            trigger OnValidate()
            var
                Loans: Record Loans;
                Account: Record "Member Accounts";
            begin
                Loans.Reset();
                Loans.SetRange("Member No.", "No.");
                if Loans.FindFirst() then begin
                    Loans.ModifyAll("Member Name", Name);
                end;

                Account.Reset();
                Account.SetRange("Member No.", "No.");
                if Account.FindFirst() then begin
                    Account.ModifyAll("Name", Name);
                end;
            end;
        }


        field(4; Address; Text[50])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(5; "Address 2"; Text[50])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(6; City; Text[30])
        {
            DataClassification = ToBeClassified;
            Editable = false;
            TableRelation = if ("Country/Region Code" = const('')) "Post Code".City
            else
            if ("Country/Region Code" = filter(<> '')) "Post Code".City where("Country/Region Code" = field("Country/Region Code"));
            //This property is currently not supported
            //TestTableRelation = false;
            ValidateTableRelation = false;

            trigger OnValidate()
            begin
                PostCode.ValidateCity("Phone No.", "Post Code", County, "KRA PIN", (CurrFieldNo <> 0) and GuiAllowed);
            end;
        }
        field(7; "Phone No."; Text[30])
        {
            DataClassification = ToBeClassified;
            Editable = false;
            ExtendedDatatype = PhoneNo;
        }
        field(8; "Country/Region Code"; Code[20])
        {
            Editable = false;
            TableRelation = "Country/Region";

            trigger OnValidate()
            begin
                PostCode.ValidateCountryCode("Phone No.", "Post Code", County, "KRA PIN");
            end;
        }
        field(9; "Post Code"; Code[20])
        {
            Editable = false;
            TableRelation = if ("Country/Region Code" = const('')) "Post Code"
            else
            if ("Country/Region Code" = filter(<> '')) "Post Code" where("Country/Region Code" = field("Country/Region Code"));
            //This property is currently not supported
            //TestTableRelation = false;
            ValidateTableRelation = false;

            trigger OnValidate()
            begin
                PostCode.ValidatePostCode("Phone No.", "Post Code", County, "KRA PIN", (CurrFieldNo <> 0) and GuiAllowed);
            end;
        }
        field(10; County; Text[30])
        {
            Editable = false;
        }

        field(11; "E-Mail"; Text[80])
        {
            DataClassification = ToBeClassified;
            Editable = false;
            ExtendedDatatype = EMail;

            trigger OnValidate()
            var
                MailManagement: Codeunit "Mail Management";
            begin
                MailManagement.ValidateEmailAddressField("E-Mail");
            end;
        }

        field(107; "No. Series"; Code[20])
        {
            Caption = 'No. Series';
            Editable = false;
            TableRelation = "No. Series";
        }
        field(29; "Date Filter"; Date)
        {
            FieldClass = FlowFilter;
        }
        field(51; "Cannot Guarantee"; Boolean)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }

        field(16; "Global Dimension 1 Code"; Code[20])
        {
            CaptionClass = '1,1,1';
            Caption = 'Global Dimension 1 Code';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(1),
                                                          Blocked = const(false));

            trigger OnValidate()
            begin
            end;
        }
        field(17; "Global Dimension 2 Code"; Code[20])
        {
            CaptionClass = '1,1,2';
            Caption = 'Global Dimension 2 Code';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(2),
                                                          Blocked = const(false));

            trigger OnValidate()
            begin
            end;
        }

        field(5061; "Mobile Phone No."; Text[30])
        {
            Caption = 'Mobile Phone No.';
            ExtendedDatatype = PhoneNo;

            /*
            trigger OnValidate()
            var
                Char: DotNet Char;
                i: Integer;
            begin
                for i := 1 to StrLen("Mobile Phone No.") do
                    if Char.IsLetter("Mobile Phone No."[i]) then
                        FieldError("Mobile Phone No.", PhoneNoCannotContainLettersErr);
            end;
            */
        }
        field(50100; Type; Option)
        {
            Caption = 'Type';
            OptionCaption = ' ,Group,Member';
            OptionMembers = " ",Group,Member;
        }
        field(50101; Nationality; Code[10])
        {
            DataClassification = ToBeClassified;
        }
        field(50104; "Member Status"; Enum "Member Status Enum")
        {
            DataClassification = ToBeClassified;
        }
        field(50105; "Employer Code"; Code[10])
        {
            DataClassification = ToBeClassified;
            TableRelation = Customer where("Account Type" = const(Employer));
        }
        field(50106; "Date of Birth"; Date)
        {
            DataClassification = ToBeClassified;

            trigger OnValidate()
            var
                DateofBirthError: label 'This date cannot be greater than today.';
            begin
                if "Date of Birth" <> 0D then
                    if "Date of Birth" > Today then
                        Error('Invalid Date of Birth. Future Date Detected');
            end;
        }
        field(50107; "Terms of Employment"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = " ",Permanent,Contract,Casual;
        }
        field(50108; "Payroll/Staff No."; Code[50])
        {
            DataClassification = ToBeClassified;
        }
        field(50109; "ID No."; Code[30])
        {
            DataClassification = ToBeClassified;
        }

        field(50111; "Marital Status"; Option)
        {
            DataClassification = ToBeClassified;
            OptionCaption = ' ,Single,Married,Divorced,Widowed,Others';
            OptionMembers = " ",Single,Married,Divorced,Widowed,Others;
        }
        field(50112; "ID Type"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = "National ID","Alien ID","Military ID",Passport;
        }
        field(50113; Gender; Option)
        {
            DataClassification = ToBeClassified;
            OptionCaption = '  ,Male,Female';
            OptionMembers = "  ",Male,Female;
        }
        field(50114; "First Name"; Text[50])
        {
            DataClassification = ToBeClassified;
        }
        field(50115; "Middle Name"; Text[50])
        {
            DataClassification = ToBeClassified;
        }
        field(50116; Surname; Text[50])
        {
            DataClassification = ToBeClassified;
        }
        field(50117; "Member Category"; Option)
        {
            DataClassification = ToBeClassified;
            OptionCaption = 'Member,Staff Member,Board Member,Delegates,Non-Member';
            OptionMembers = Member,"Staff Members","Board Members",Delegates,"Non-Member";
        }
        field(50118; "Test No"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50119; "Group Account"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50120; "Bank Code"; Code[10])
        {
            DataClassification = ToBeClassified;
        }
        field(50121; "Bank Name"; Text[30])
        {
            DataClassification = ToBeClassified;
        }
        field(50122; "Branch Code"; Code[10])
        {
            DataClassification = ToBeClassified;
        }
        field(50123; "Branch Name"; Text[30])
        {
            DataClassification = ToBeClassified;
        }
        field(50124; "Bank Account No."; Code[30])
        {
            DataClassification = ToBeClassified;
        }
        field(50125; "KRA PIN"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50126; "Recruited by Type"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = "Walk In",Marketer,Staff,"Board Member",Member,Website;

            trigger OnValidate()
            begin
                "Recruited By" := '';
                "Recruited By Name" := '';
            end;
        }
        field(50127; "Relationship Officer"; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = Employee;

            trigger OnValidate()
            var
                Employee: Record Employee;
            begin
                "Relationship Officer Name" := '';
                if Employee.Get("Relationship Officer") then begin
                    "Relationship Officer Name" := Employee."First Name" + ' ' + Employee."Last Name";
                end;
            end;
        }
        field(50128; "Employer Name"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50129; "Old Member No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50030; "Restricted Member"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50031; "Recruited By"; Code[100])
        {
            Caption = 'Recruited By';
            DataClassification = ToBeClassified;
        }
        field(50033; "Company No."; Code[20])
        {
            Caption = 'Company No.';
            DataClassification = ToBeClassified;
            TableRelation = Contact where(Type = const(Company));

            trigger OnValidate()
            var
                Opp: Record Opportunity;
                OppEntry: Record "Opportunity Entry";
                Task: Record "To-do";
                InteractLogEntry: Record "Interaction Log Entry";
                SegLine: Record "Segment Line";
                SalesHeader: Record "Sales Header";
                Cont: Record Contact;
                ContBusRel: Record "Contact Business Relation";
            begin
            end;
        }
        field(50034; "Company Name"; Text[50])
        {
            Caption = 'Company Name';
            DataClassification = ToBeClassified;
            TableRelation = Contact where(Type = const(Company));
            ValidateTableRelation = false;
        }
        field(50035; "Salutation Code"; Code[10])
        {
            Caption = 'Salutation Code';
            DataClassification = ToBeClassified;
            TableRelation = Salutation;
        }
        field(50036; "Registration Date"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(50037; "Captured By"; Code[50])
        {
            DataClassification = ToBeClassified;
        }
        field(50038; "Recruited By Name"; Text[300])
        {
            DataClassification = ToBeClassified;
        }
        field(50039; "Special Account"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50041; "Other Type Of Business"; Text[30])
        {
            DataClassification = ToBeClassified;
        }
        field(50042; "Business Reg. No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50043; "Incorporation No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50044; "Date of Bus. Incorporation"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(50045; "Business/Group Location"; Text[30])
        {
            DataClassification = ToBeClassified;
        }
        field(50046; "Plot/Bldg/Street/Road"; Text[30])
        {
            DataClassification = ToBeClassified;
        }
        field(50047; "Group Type"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = " ",Single,Joint,Corporate,"Group",Parish,"Church & Church Development",Others;
        }
        field(50048; "Other Group Type"; Text[30])
        {
            DataClassification = ToBeClassified;
        }
        field(50049; "Date of Bus. Reg."; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(50050; "Group Category"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = " ",Incorporated,"Non-Incorporated";
        }
        field(50051; "Type of Business"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = "Limited Company","Investment Company",Other;
        }
        field(50052; "Group No."; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = Members."No." where(Type = const(Group),
                                                 "Group Category" = const("Non-Incorporated"));
        }
        field(50053; "Physically Challenged"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50054; "Gross Dividends"; Decimal)
        {
            CalcFormula = sum("Dividends Progression"."Gross Dividends" where("Member No" = field("No.")));
            FieldClass = FlowField;
        }
        field(50055; "Cheques Bounced"; Integer)
        {
            CalcFormula = count("Teller Transaction" where("Member No." = field("No."),
                                                            "Cheque Status" = const(Bounced),
                                                            Posted = const(true)));
            FieldClass = FlowField;
        }
        field(50056; "Account Category"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = Individual,Joint,Chamaa,Business,MicroGroup;
        }
        field(50057; "Relationship Officer Name"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50058; "Branch Manager"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50059; "Branch Manager Name"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50060; "Group Section"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = " ","Micro Group","Other Groups";
        }
        field(50061; "Last Deposit Date BF"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(50062; "Mobile Loan Defaulter"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50063; IsAgencyActivated; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50064; AgencyPin; Code[10])
        {
            DataClassification = ToBeClassified;
        }

        field(50002; "Document Limit"; Integer)
        {
            DataClassification = ToBeClassified;
        }
        field(50004; "Internal Staff Employer"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50005; "Member No."; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = Customer."No.";
        }

        field(39; Blocked; Option)
        {
            OptionMembers = " ",Debit,Credit,All;
        }
        field(50006; Status; Option)
        {
            DataClassification = ToBeClassified;
            OptionCaption = 'New,Pending Approval,Approved';
            OptionMembers = New,"Pending Approval",Approved;
        }
        field(50007; "Dont Charge Transactions"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50008; "Loan Qualification"; Option)
        {
            DataClassification = ToBeClassified;
            OptionCaption = 'Basic Pay,Gross Pay,Standing Order,Net Pay';
            OptionMembers = "Basic Pay","Gross Pay","Standing Order","Net Pay";
        }
        field(50010; "Self Employed"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50013; "Stop Interest Due"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50014; "Swift Code"; Code[20])
        {
            DataClassification = ToBeClassified;
        }

        field(50015; "From Another Sacco"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50016; "Member Class"; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = "Member Class";
        }
        field(50017; "How Did You Know About Us"; Enum "How Did You Know About Us Enum")
        {
            DataClassification = ToBeClassified;
        }

        field(50066; "Employment Section"; Text[50])
        {
            DataClassification = ToBeClassified;
            TableRelation = "Employment Sections";
        }


        field(50067; Passport; Code[20])
        {
            DataClassification = ToBeClassified;
        }

        field(50069; "Industry Type"; Text[100])
        {
            // OptionMembers = " ",Agriculture,Manufacturing,"Building/Construction","Mining/Quarrying","Energy/water",Trade,"Tourism/Restaurant/Hotels","Transport/Communications","Real Estate",Finance,Government,Other;
        }

        field(50070; "Meeting Day"; Text[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50071; "Meeting Location"; Text[30])
        {
            DataClassification = ToBeClassified;
        }

        field(50072; "Signing Instruction narration"; Text[50])
        {
            DataClassification = ToBeClassified;
            TableRelation = Mandate;
        }

        field(50073; "Previous Sacco No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50074; "Pensioner"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50075; "Commission Paid"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50076; "Rejoined"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50077; "Date Rejoined"; Date)
        {
            DataClassification = ToBeClassified;
        }



        field(50087; "Signing Instructions"; Option)
        {
            OptionMembers = Single,"All must Sign","Either Must Sign";
        }
        field(50088; "Employer Based Staff Nos"; Boolean)
        {
        }
        field(50089; "EmailAddress 1"; Text[500])
        {
            DataClassification = ToBeClassified;
        }
        field(50090; "EmailAddress 2"; Text[500])
        {
            DataClassification = ToBeClassified;
        }
        field(50091; "Phone Number"; Code[30])
        {
            DataClassification = ToBeClassified;
        }
        field(50093; "Phone Number 2"; Text[30])
        {
            DataClassification = ToBeClassified;
        }
        field(50094; "Contact Name 2"; Text[50])
        {
            DataClassification = ToBeClassified;
        }
        field(50095; EmailAddress; Text[500])
        {
            DataClassification = ToBeClassified;
        }
        field(50097; "Block Mobile Loan"; Boolean)
        {
            DataClassification = ToBeClassified;
        }

        field(50098; "Block Guarantorship"; Boolean)
        {
            DataClassification = ToBeClassified;
        }

        field(50099; "Rewarded"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50200; "Lease Start Date"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(50201; "Lease End Date"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(50202; "Annual Lease Increment"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50203; "Checkoff Exempt"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50170; "Portal Application"; Boolean)
        {
            DataClassification = ToBeClassified;
        }

        field(50178; Subcounty; Text[30])
        {
            TableRelation = Subcounty;
            trigger OnValidate()
            var
                SubcountyRec: Record Subcounty;
            begin
                if SubcountyRec.Get(Rec.Subcounty) then
                    County := SubcountyRec.CountyCode;

            end;
        }
        field(50179; Location; Text[30])
        {

        }
        field(50180; Occupation; Text[30])
        {
            TableRelation = Locations;
        }
        field(50181; CurrentStation; Text[30])
        {
            TableRelation = "Unit Stations";
        }
        field(50182; Designation; Text[30])
        {
            TableRelation = "Unit Designation";

        }
        field(50183; NatureOfBusiness; Text[50])
        {

        }
        field(50184; BusinessLocation; Text[30])
        {

        }
        field(50185; Checkoff; Boolean)
        {

        }
        field(50186; "Direct Payment/Deposts"; Boolean)
        {

        }
        field(50187; "First date of contribution"; Date)
        {

        }
        field(50188; "Mobile Banking Services"; Boolean)
        {

        }
        field(50189; RecruiterPhoneNo; text[15])
        {

        }
        field(50190; RecruiterIDNo; text[15])
        {
        }
        field(50191; "Spouse Full Name"; Text[100])
        {
            Caption = 'Spouse Full Name';
            trigger OnValidate()
            begin
                "Spouse Full Name" := UpperCase("Spouse Full Name");
            end;
        }

        field(50192; "Spouse ID or PP No"; Text[20])
        {
            Caption = 'Spouse ID or Passport No.';
        }

        field(50193; "Spouse Phone No"; Code[15])
        {
            Caption = 'Spouse Phone Number';
        }
        field(50194; "Spouse Email"; Text[80])
        {
            Caption = 'Spouse Email';
        }

        field(50195; "Spouse Address"; Text[100])
        {
            Caption = 'Spouse Address';
        }
        field(50196; "Employer Payroll No"; Code[10])
        {
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                Members.Reset;
                // Members.SetRange("Employer Payroll No", Rec."Employer Payroll No");
                Members.SetRange("Employer Code", Rec."Employer Code");
                if Members.FindFirst then begin
                    Message('Employer payroll No Already linked to Member No. %1 - %2 Employer-%3', Members."No.", Members.Name, Members."Payroll/Staff No.");
                end;

            end;
        }
        field(50199; "Portal Application Stage"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = "Member Details","Next of Kin Details","Document Upload",Completed;
        }
        field(50214; "Recruited By Phone"; Text[100])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50212; "Terms Acceptance Date"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(50213; "Mpesa Receipt No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }


        field(50204; id_document; MediaSet)
        {
            DataClassification = ToBeClassified;

        }
        field(50205; kra_pin_document; MediaSet)
        {
            DataClassification = ToBeClassified;

        }
        field(50206; bank_evidence_document; MediaSet)
        {
            DataClassification = ToBeClassified;

        }
        field(50208; OTP; Code[20]) { }
        field(50209; "OTP Expiry Time"; DateTime) { }
        field(50210; PicturePortal; MediaSet) { }
        field(50211; SignaturePortal; Mediaset) { }
        field(51217; Department; Integer)
        {
            Caption = 'Department';
            DataClassification = ToBeClassified;
        }
        field(500102; "Bank Account Name"; Text[100])
        {
            DataClassification = ToBeClassified;
        }

    }
    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }

    var
        SalesSetup: Record "Sales & Receivables Setup";
        CommentLine: Record "Comment Line";
        MemberAccounts: Record Vendor;
        SalesOrderLine: Record "Sales Line";
        CustBankAcc: Record "Customer Bank Account";
        ShipToAddr: Record "Ship-to Address";
        PostCode: Record "Post Code";
        GenBusPostingGrp: Record "Gen. Business Posting Group";
        ShippingAgentService: Record "Shipping Agent Services";
        //ItemCrossReference: Record "Item Cross Reference";
        RMSetup: Record "Marketing Setup";
        //SalesPrice: Record "Sales Price";
        //SalesLineDisc: Record "Sales Line Discount";
        SalesPrepmtPct: Record "Sales Prepayment %";
        ServContract: Record "Service Contract Header";
        ServiceItem: Record "Service Item";
        PaymentToleranceMgt: Codeunit "Payment Tolerance Management";
        NoSeriesMgt: Codeunit NoSeriesManagement;
        MoveEntries: Codeunit MoveEntries;
        UpdateContFromCust: Codeunit "CustCont-Update";
        DimMgt: Codeunit DimensionManagement;
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
        InsertFromContact: Boolean;
        InsertFromTemplate: Boolean;
        LookupRequested: Boolean;
        Members: Record Members;
        AppAccountSignatories: Record "Account Signatories.";
        AccountSignatories: Record "Account Signatories.";



    procedure CheckBlockedCust(Cust2: Record Members)
    var
        Source: Option Journal,Document;
    begin

        if (Cust2.Blocked = Cust2.Blocked::All) then
            Error('Member %1, is Blocked with Type All', Cust2."No." + '-' + Cust2.Name);
    end;

}
