Table 50228 "Portal Loans"
{

    fields
    {
        field(1; "Application No."; Code[20])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(2; "Account No"; Text[30])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(3; Date; DateTime)
        {
            DataClassification = ToBeClassified;
        }
        field(4; "Requested Amount"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(5; Posted; Boolean)
        {
            DataClassification = ToBeClassified;
            Editable = true;
        }
        field(6; Status; Option)
        {
            DataClassification = ToBeClassified;
            Editable = true;
            OptionMembers = Open,GuarantorUpload,DocumentUpload,"Pending Guarantor Action",Pending,Appraisal,Successful,Failed,Approved,"Pending Guarantors","Pending Appraisal";
        }
        field(7; "Date Posted"; DateTime)
        {
            DataClassification = ToBeClassified;
        }
        field(8; Remarks; Text[200])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(9; DocumentNo; Text[30])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(10; "Latest Salary Amount"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(11; "STO Amount"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(12; "Net Salary"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(13; "Total loans"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(14; "Approved Amount"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(15; "Commision Amount"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(16; "Loan Product Type"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(17; Amount; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(18; "Session ID"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(19; "Date Entered"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(20; "Time Entered"; Time)
        {
            DataClassification = ToBeClassified;
        }
        field(21; "Telephone No"; Text[20])
        {
            DataClassification = ToBeClassified;
        }
        field(22; Message; Text[250])
        {
            DataClassification = ToBeClassified;
        }
        field(23; "Member No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(24; "Entry Code"; Text[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50050; Deactivated; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50051; "Deactivated By"; Code[50])
        {
            DataClassification = ToBeClassified;
        }
        field(50052; "Date Deactivated"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(50053; "Micro Loan Category"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50054; "Needs Guarantors"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50055; "Micro Loan"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50056; Blocked; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50057; "Salary Loan"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50058; "Account Name"; Text[200])
        {
            DataClassification = ToBeClassified;
        }
        field(50059; "Loan Name"; Text[200])
        {
            DataClassification = ToBeClassified;
        }
        field(50060; "Expected Guarantors"; Integer)
        {
            DataClassification = ToBeClassified;
        }
        field(50061; Password; Text[200])
        {
            DataClassification = ToBeClassified;
        }
        field(50062; "Loan Period"; Integer)
        {
            DataClassification = ToBeClassified;
        }
        field(50063; "Loan Purpose"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50064; Source; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50065; "Loan No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50066; Branch; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50067; Category; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50068; "No. Series"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50069; "Fully Guaranteed"; Boolean)
        {
            DataClassification = ToBeClassified;
            Editable = true;
        }
        field(50070; "Date Of Appointment"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(50071; "Designation"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50072; "Terms Of Appointment"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50073; "Employer"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50074; "Basic Salary"; Decimal)
        {
            DataClassification = ToBeClassified;
        }

        field(50075; "Allowances"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50076; "Deductions"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50077; "PAYE"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50078; "Step Completed"; Integer)
        {
            DataClassification = ToBeClassified;
        }
        field(50079; "Loan Witness"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50080; "Loan Witness Approved"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50081; "Loan Witness Date Approved"; Date)
        {
            DataClassification = ToBeClassified;
        }

        // Personal Information Fields
        field(50082; "Full Name"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50083; "ID/Passport No."; Text[50])
        {
            DataClassification = ToBeClassified;
        }
        field(50084; "KRA PIN"; Text[50])
        {
            DataClassification = ToBeClassified;
        }
        field(50085; "Membership Number"; Text[50])
        {
            DataClassification = ToBeClassified;
        }
        field(50086; "Payroll Number"; Text[50])
        {
            DataClassification = ToBeClassified;
        }

        // Contact Information Fields
        field(50087; "Physical Address"; Text[200])
        {
            DataClassification = ToBeClassified;
        }
        field(50088; "County"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50089; "Sub County"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50090; "Location"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50091; "PO Box"; Text[50])
        {
            DataClassification = ToBeClassified;
        }
        field(50092; "Postal Code"; Text[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50093; "Email Address"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50094; "Private Telephone"; Text[20])
        {
            DataClassification = ToBeClassified;
        }

        // Loan Details Fields
        field(50095; "Repayment Period"; Integer)
        {
            DataClassification = ToBeClassified;
        }
        field(50096; "Deposit Amount Figures"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50097; "Deposit Amount Words"; Text[250])
        {
            DataClassification = ToBeClassified;
        }

        // Employment Information Fields (Employer already exists)
        field(50098; "Employer Physical Address"; Text[200])
        {
            DataClassification = ToBeClassified;
        }
        field(50099; "Employer Office Telephone"; Text[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50100; "Department"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50101; "Employment Status"; Text[100])
        {
            DataClassification = ToBeClassified;
        }

        // Business Information Fields
        field(50102; "Business Name"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50103; "Business Nature"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50104; "Expected Monthly Income"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(50105; "Business Physical Address"; Text[200])
        {
            DataClassification = ToBeClassified;
        }
        field(50106; "Business Postal Address"; Text[200])
        {
            DataClassification = ToBeClassified;
        }
        field(50107; "Business Telephone"; Text[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50108; "Business Capital"; Decimal)
        {
            DataClassification = ToBeClassified;
        }

        // Alternative Contact Fields
        field(50109; "Alt Contact Name"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50110; "Alt Contact Telephone"; Text[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50111; "Alt Contact Email"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50112; "Alt Contact Relationship"; Text[100])
        {
            DataClassification = ToBeClassified;
        }

        // Payment Information Fields
        field(50113; "Payment Mode"; Text[50])
        {
            DataClassification = ToBeClassified;
        }
        field(50114; "M-Pesa Telephone"; Text[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50115; "Bank Account Name"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50116; "Bank Account Number"; Text[50])
        {
            DataClassification = ToBeClassified;
        }
        field(50117; "Bank Name"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50118; "Bank Branch"; Text[100])
        {
            DataClassification = ToBeClassified;
        }

        // Employer Verification Fields
        field(50119; "Employer Verification Status"; Text[20])
        {
            DataClassification = ToBeClassified;
            Caption = 'Employer Verification Status';
        }
        field(50120; "Employer Comments"; Text[250])
        {
            DataClassification = ToBeClassified;
            Caption = 'Employer Comments';
        }
        field(50121; "Employer Signature"; Blob)
        {
            DataClassification = ToBeClassified;
            Caption = 'Employer Digital Signature';
        }
        field(50122; "Employer Verification Date"; Date)
        {
            DataClassification = ToBeClassified;
            Caption = 'Employer Verification Date';
        }
        field(50123; "Verified By"; Text[100])
        {
            DataClassification = ToBeClassified;
            Caption = 'Verified By (Employer Name)';
        }
        field(50124; "Authorized Deduction Amount"; Decimal)
        {
            DataClassification = ToBeClassified;
            Caption = 'Authorized Monthly Deduction Amount';
        }
        field(50125; "Employer Verification URL"; Text[2000])
        {
            DataClassification = ToBeClassified;
            Caption = 'Employer Verification URL';
        }
    }

    keys
    {
        key(Key1; "Application No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }

    trigger OnDelete()
    begin
        //   ERROR('Deletion not allowed');
    end;

    trigger OnInsert()
    begin

        if "Application No." = '' then begin
            NSetup.Get;
            NSetup.TestField("Portal Loan Nos");
            NoSeriesMgt.InitSeries(NSetup."Portal Loan Nos", xRec."No. Series", 0D, "Application No.", "No. Series");
        end;
    end;

    var
        NoSeriesMgt: Codeunit NoSeriesManagement;
        NSetup: Record "Sales & Receivables Setup";
        Loans: Record Loans;
}

