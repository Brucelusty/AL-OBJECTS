table 50249 Nominee
{
    Caption = 'Nominee';
    DataClassification = ToBeClassified;


    fields
    {
        field(1; "No."; Code[20])
        {
        }
        field(2; "ID No."; Code[20])
        {
            NotBlank = false;
        }
        field(15; "Mobile Phone No."; Text[30])
        {
            Caption = 'Mobile Phone No.';
            ExtendedDatatype = PhoneNo;
        }
        field(17; "E-Mail"; Text[80])
        {
            Caption = 'Email';
            ExtendedDatatype = EMail;

            trigger OnValidate()
            var
                MailManagement: Codeunit "Mail Management";
            begin

                MailManagement.ValidateEmailAddressField("E-Mail");
            end;
        }
        field(50000; Relationship; Text[30])
        {
            DataClassification = ToBeClassified;
            TableRelation = Relationship;
        }
        field(50001; Beneficiary; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50002; "Date of Birth"; Date)
        {
            DataClassification = ToBeClassified;

            trigger OnValidate()
            var
                DateofBirthError: label 'This date cannot be greater than today.';
            begin
                if "Date of Birth" > Today then
                    Error('Invalid Date of Birth. Future Date Detected');
            end;
        }
        field(50003; Email; Text[30])
        {
            DataClassification = ToBeClassified;
        }
        field(50005; "%Allocation"; Decimal)
        {
            DataClassification = ToBeClassified;
            MinValue = 0;

            trigger OnValidate()
            var
                TotalA: Decimal;
                NOK: Record Nominee;
            begin
                TotalA := 0;

                NOK.RESET;
                NOK.SETRANGE(NOK."No.", "No.");
                IF NOK.FIND('-') THEN BEGIN
                    REPEAT
                        TotalA := TotalA + NOK."%Allocation"
                    UNTIL NOK.NEXT = 0;
                END;

                TotalA := TotalA + "%Allocation";
                IF TotalA > 100 THEN
                    ERROR('Total allocation cannot be more than 100%.');


            end;
        }
        field(50006; Type; Option)
        {
            DataClassification = ToBeClassified;
            OptionCaption = 'Next of Kin,Benevolent Beneficiary';
            OptionMembers = "Next of Kin","Benevolent Beneficiary";
        }
        field(50007; Deceased; Boolean)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50008; Spouse; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50015; Name; Text[50])
        {
            DataClassification = ToBeClassified;
        }
        field(50016; "Total Allocation"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = Sum(Nominee."%Allocation" WHERE("No." = FIELD("No.")));

        }
        field(50017; Age; Integer)
        {
        }
        field(18; Witness; Text[30])
        {
        }
        field(19; "Witness Tel No"; Text[30])
        {
        }
        field(20; "Witness Address"; Code[20])
        {
        }
        field(21; "Witness Id No"; Text[15])
        {
        }
        field(22; "Witness Town"; Text[30])
        {
            Enabled = false;
        }
        field(24; Gender; Option)
        {
            OptionCaption = ' ,Male,Female,Unknown';
            OptionMembers = " ",Male,Female,Unknown;
        }
        field(25; TypePortal; Option)
        {
            OptionCaption = ' ,Adult,Minor';
            OptionMembers = " ",Adult,Minor;
        }
        field(26; "Guardian Name"; Text[30])
        {
        }
        field(27; "Guardian Telephone"; Code[14])
        {
        }
        field(28; "Guardian Address"; Text[30])
        {
        }
        field(29; "Guardian Relationship"; Text[30])
        {
            TableRelation = "Relationship Types";
        }
        field(30; "Guardian Email"; Text[30])
        {
        }
        field(31; "Guardian ID"; Code[15])
        {
        }
        field(32; "Guardian KRA PIN"; Code[13])
        {
        }
        field(33; "Guardian alternative Telephone"; Code[14])
        {
        }
        field(34; "Guardian-Email"; Text[30])
        {
        }
        field(35; "Do Not Provide Guardian"; Boolean)
        {

        }
        field(36; "Replace Nominee"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(37; "Vendor No"; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = Vendor."No.";
            Editable = false;
        }

    }


    keys
    {
        key(Key1; "No.", "ID No.", Name)
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }

    trigger OnDelete()
    var
        Contact: Record Contact;
        ContAltAddrDateRange: Record "Contact Alt. Addr. Date Range";
    begin
    end;

    trigger OnInsert()
    var
        Contact: Record Contact;
    begin
    end;

    trigger OnModify()
    var
        Contact: Record Contact;
    begin
    end;

    trigger OnRename()
    var
        Contact: Record Contact;
    begin
    end;

    var
        PostCode: Record "Post Code";
}

