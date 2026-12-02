
TableExtension 50019 tableextension52188404 extends Customer
{

    fields
    {

        field(50088; "Employer Based Staff Nos"; Boolean)
        {
        }

        field(50007; "Dont Charge Transactions"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50003; "Advice Method"; Option)
        {
            DataClassification = ToBeClassified;
            OptionCaption = ' ,Changes,Everything';
            OptionMembers = " ",Changes,Everything;
        }
        field(50000; "Account Type"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = " ","Travel Advance",Partner,"Staff Advance",Members,"Training Advance",Employer,"Cashier Excess","Cashier Shortage","MPESA",Shop,Tenant,Imprest;

            trigger OnValidate()
            begin
                //Prevent Changing once entries exist
                //TestNoEntriesExist(FIELDCAPTION("Account Type"));
            end;
        }

        field(50096; "Remove Loan Restriction"; Boolean)
        {
            DataClassification = ToBeClassified;
            trigger OnValidate()
            var
                UserSetup: Record "User setup";
            begin
                UserSetup.Reset();
                UserSetup.SetRange("User ID", UserId);
                UserSetup.SetRange("Credit Setups", true);
                if not UserSetup.findfirst then
                    error('You do not have the permission to update this setup');

            end;
        }

        field(50011; "Cannot Guarantee"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50012; "CRB Employer Industry Type"; Code[1])
        {
            DataClassification = ToBeClassified;
        }

        field(50015; Type; Enum "Employer Type")
        {
            DataClassification = ToBeClassified;
        }
        field(50016; "Checkoff Agreement Date"; Text[10])
        {
            DataClassification = ToBeClassified;
        }
        field(50017; "Repayment Frequency"; DateFormula)
        {
            DataClassification = ToBeClassified;
        }
        field(50018; "Rent Amount"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50019; "Service Charge"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50020; Installments; Integer)
        {
            DataClassification = ToBeClassified;
        }
        field(50021; "Repayment Startdate"; date)
        {
            DataClassification = ToBeClassified;
        }
        field(50022; "Member No"; code[30])
        {
            DataClassification = ToBeClassified;
            TableRelation = Members;
        }
        field(50023; Initials; Text[10])
        {
            DataClassification = ToBeClassified;
        }
        field(50024; "Member Employer Code"; Text[50])
        {
            CalcFormula = lookup(Members."Employer Code" where("No." = field("Member No")));
            FieldClass = FlowField;
            TableRelation = Customer where("Account Type" = const(Employer));
        }


        field(50025; "Guarantor Multiplier"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50026; "Last Interest Date"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(50027; "Stock Advice Amount"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                TestField("Account Type", "Account Type"::Members);
                "Contribution Updated By" := UserId;
                "Monthly Contribution Date" := Today;
                ;
            end;
        }

        field(51206; "Stock Amount On"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;

            trigger OnValidate()
            begin
            end;
        }

        field(51207; "Stock Amount Off"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;

            trigger OnValidate()
            begin
            end;
        }

        field(51208; "Monthly Contribution Date"; Date)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(51209; "Contribution Updated By"; Code[50])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(51210; "Stock Checkoff Installments"; Integer)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(51211; "Stock Approved Amount"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(51212; "Old No."; Code[20])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(51213; "Appraisal Based on Self-Guar"; Boolean)
        {
            DataClassification = ToBeClassified;
        }



    }

    fieldgroups
    {

    }
}

