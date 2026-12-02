
Table 50079 "Member Exit Notice"
{
    DrillDownPageID = "Member Exit Notice";
    LookupPageID = "Member Exit Notice";

    fields
    {
        field(1; "No."; Code[20])
        {
            DataClassification = ToBeClassified;
            Editable = false;

            trigger OnValidate()
            begin
                Error('Invalid Operation');
            end;
        }
        field(2; "Member No."; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = Members;

            trigger OnValidate()
            begin
                Name := '';

                if Members.Get("Member No.") then begin
                    Name := Members.Name;
                    CheckBalances();
                end;
            end;
        }
        field(3; "Reason for withdrawal"; Text[250])
        {
            DataClassification = ToBeClassified;
        }
        field(4; "Withdrawa Noticel Date"; Date)
        {
            DataClassification = ToBeClassified;

            trigger OnValidate()
            begin
                if "Withdrawa Noticel Date" < Today then
                    Message(ErrMsg);

                SaccoSetup.Get;
                SaccoSetup.TestField(SaccoSetup."Member Exit Notice Period");
                "Maturity Date" := CalcDate(Format(SaccoSetup."Member Exit Notice Period"), "Withdrawa Noticel Date");
            end;
        }
        field(5; "Maturity Date"; Date)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(6; "Entered By"; Code[50])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(7; "Date Entered"; Date)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(8; "Time Entered"; Time)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(9; Status; Option)
        {
            DataClassification = ToBeClassified;
            OptionCaption = 'Open,Pending,Approved,Rejected';
            OptionMembers = Open,Pending,Approved,Rejected;

            trigger OnValidate()
            var
                Members: Record Members;
            begin
                if Status = Status::Approved then begin
                    Members.Reset();
                    Members.SetRange("No.", "Member No.");
                    if Members.FindFirst() then Members."Member Status" := Members."Member Status"::"Withdrawal Application";
                end;

            end;
        }
        field(10; "No. Series"; Code[10])
        {
            DataClassification = ToBeClassified;
        }
        field(11; Name; Text[50])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(12; "Global Dimension 1 Code"; Code[20])
        {
            CaptionClass = '1,1,1';
            Caption = 'Global Dimension 1 Code';
            DataClassification = ToBeClassified;
            Editable = false;
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(1));
        }
        field(13; "Global Dimension 2 Code"; Code[20])
        {
            CaptionClass = '1,1,2';
            Caption = 'Global Dimension 2 Code';
            DataClassification = ToBeClassified;
            Editable = false;
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(2));
        }
        field(14; "Letter of Withdrawal"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(15; "Guarantor Substituted"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(16; "Loans Offset"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(50011; "Closure Type"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = " ","Withdrawal - Normal","Withdrawal - Death","Withdrawal - Normal (Instant)";
            trigger OnValidate()
            begin
                GetBeneficiaries();

            end;
        }
        field(50012; "Member Exit Stage"; Option)
        {
            DataClassification = ToBeClassified;
            OptionCaption = 'Administrator,Marketing,Credit,Finance';
            OptionMembers = "Administrator","Marketing","Credit","Finance";
        }
        field(50013; "Exit No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(50014; "Customer Feedback"; TExt[500])
        {
            DataClassification = ToBeClassified;
        }
        field(50015; "Interest to Rejoin"; Option)
        {
            OptionMembers = " ",Yes;
        }
        field(50016; "Date to Rejoin"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(50017; "Withdrawal Type"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = "Member Closure","Account Closure";

            trigger onValidate()
            var
                TCharges: Record "Transaction Charges";
            begin
                if "Withdrawal Type" = "Withdrawal Type"::"Account Closure" then begin
                    TCharges.Reset();
                    ;
                    TCharges.SetRange(Type, TCharges.Type::"Account Closure");
                    if TCharges.FindFirst() then "Transaction Type" := TCharges.code;
                end;
            end;
        }
        field(50018; "Account To Close"; code[50])
        {
            DataClassification = ToBeClassified;
            TableRelation = "Savings Accounts"."No." where("Member No." = field("Member No."));
            trigger OnValidate()
            var
                MA: Codeunit "Member Activities";
            begin
                "Account Balance" := MA.GetAccountBalance("Account To Close");
            end;
        }
        field(50019; "Account Balance"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;

        }
        field(50020; "Transaction Type"; code[20])
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50021; "Transfer Account"; code[50])
        {
            DataClassification = ToBeClassified;
            TableRelation = "Savings Accounts"."No." where("Member No." = field("Member No."));

            trigger onvalidate()
            begin
                if "Account To Close" = "Transfer Account" then Error('Transfer Account must not be similar to the Account To Close');

            end;
        }
    }

    keys
    {
        key(Key1; "No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "No.", "Closure Type", "Withdrawa Noticel Date", Name)
        {
        }
    }

    trigger OnInsert()
    begin


        if "No." = '' then begin
            SalesSetup.Get;
            SalesSetup.TestField("Member Exit Notice Nos");
            NoSeriesMgt.InitSeries(SalesSetup."Member Exit Notice Nos", xRec."No. Series", 0D, "No.", "No. Series");
        end;


        "Date Entered" := Today;
        "Entered By" := UserId;
        "Time Entered" := Time;

        UserSetup.Get(UserId);
        UserSetup.TestField("Global Dimension 1 Code");
        UserSetup.TestField("Global Dimension 2 Code");

        "Global Dimension 2 Code" := UserSetup."Global Dimension 2 Code";
    end;

    var
        Members: Record Members;
        Txt00001: label 'You cannot delete approved record';
        ErrMsg: label 'You cannot base Withdrawa Noticel Date in the past';
        SaccoSetup: Record "Sacco Setup";
        SalesSetup: Record "Sales & Receivables Setup";
        NoSeriesMgt: Codeunit NoSeriesManagement;
        UserSetup: Record "User Setup";

    local procedure GetBeneficiaries()
    var
        ben: Record "Member Exit Beneficiary";
        Nok: Record "Next of Kin.";
    begin


        ben.Reset();
        ben.SetRange("Exit No.", "No.");
        if ben.FindFirst() then begin
            ben.DeleteAll();
        end;


        if "Closure Type" = "Closure Type"::"Withdrawal - Death" then begin

            Nok.Reset();
            Nok.SetRange("No.", "Member No.");
            //Nok.SetRange(Beneficiary, true);
            if Nok.FindFirst() then begin
                repeat

                    ben.Init();
                    ben."Exit No." := "No.";
                    ben."Principal Member No." := "Member No.";
                    ben."Principal Member Name" := Name;
                    ben."Beneficiary Name" := Nok.Name;
                    ben.Relation := Nok.Relationship;
                    ben.Insert();

                until Nok.Next() = 0;
            end;

        end;
    end;

    procedure CheckBalances()
    var
        Loans: Record Loans;
        LoanBal: Decimal;
        DepoAcc: Record "Savings Accounts";
        DepoBal: Decimal;

    begin
        Loans.reset;
        Loans.SetRange("Member No.", "Member No.");
        Loans.SetFilter("Total Outstanding Balance", '>0');
        if Loans.Find('-') then
            repeat
                Loans.CalcFields("Outstanding Principal", "Outstanding Interest");
                LoanBal += Loans."Outstanding Principal" + Loans."Outstanding Interest";

            until Loans.next = 0;
        DepoAcc.Reset();
        DepoAcc.SetRange("Member No.", "Member No.");
        DepoAcc.SetRange("Product Category", DepoAcc."Product Category"::"Deposit Contribution");
        if DepoAcc.Find('-') then
            repeat
                DepoAcc.CalcFields(Balance, "Balance (LCY)");
                DepoBal += DepoAcc."Balance (LCY)";
            until DepoAcc.Next = 0;

        if DepoBal < LoanBal then
            Error('Please note that the member has a loan balance of %1, against a non withdrawable deposits balance of %2', Format(LoanBal), Format(DepoBal))
        else
            Message('Please note that the member has a loan balance of %1, against a non withdrawable deposits balance of %2', Format(LoanBal), Format(DepoBal));

    end;


}

