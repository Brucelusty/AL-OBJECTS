table 50341 "BBF Entitlement Header"
{

    fields
    {
        field(1; "No."; Code[20])
        {
            Editable = false;
        }
        field(2; Date; Date)
        {
            Editable = false;
        }
        field(3; "Captured By"; Code[30])
        {
            Editable = false;
        }
        field(4; Amount; Decimal)
        {
            CalcFormula = sum("BBF Entitlement Lines"."BBF Entitlement Claimed" where("Header No" = field("No.")));
            Editable = false;
            FieldClass = FlowField;
        }
        field(5; "Member No"; Code[20])
        {
            TableRelation = Members."No." where(Blocked = filter(''));

            trigger OnValidate()
            var
                BBFLines: Record "BBF Entitlement Lines";
                BBFH: Record "BBF Entitlement Header";
                BAcc: Record "Savings Accounts";
                Vdet: Record "Savings Ledger Entry";
                GLEntries: Record "G/L Entry";
                salCount: Integer;
                MinimumSalary: Decimal;
            begin
                if Members.Get("Member No") then begin
                    "Account Name" := Members.Name;
                end else begin
                    "Account Name" := '';
                end;

                //check existing claims for the same year
                //ORIGINAL CODE
                /*BBFH.Reset();
                BBFH.SetRange("Member No", "Member No");
                if BBFH.Findset() then begin
                    if Date2DMY(BBFH.Date, 3) = Date2DMY(Rec.Date, 3) then begin
                        //CHECK FOR REVERSALS
                        GLEntries.Reset;
                        GLEntries.SetRange("Document No.",BBFH."No.");
                        GLEntries.SetRange(Reversed,false);
                        GLEntries.SetFilter("Posting Date",);
                        if GLEntries.FindFirst() then
                            Error('Benevolent claim has been processed for the current year');
                    end;
                end;*/
                BBFH.Reset();
                BBFH.SetRange("Member No", "Member No");
                BBFH.setrange(Posted, true);
                if BBFH.findlast() then begin
                    //if Date2DMY(BBFH.Date, 3) = Date2DMY(Rec.Date, 3) then begin
                    if Date2DMY(BBFH.Date, 3) = Date2DMY(Today, 3) then begin
                        //CHECK FOR REVERSALS

                        GLEntries.Reset;
                        GLEntries.SetRange("Document No.", BBFH."No.");
                        GLEntries.SetRange(Reversed, false);
                        GLEntries.SetFilter("Posting Date", '%1..%2', CALCDATE('-CY', BBFH.Date), CALCDATE('CY', BBFH.date));
                        if GLEntries.FindFirst() then
                            Error('Benevolent claim has been processed for the current year');
                    end;
                end;

                BBFLines.Reset;
                BBFLines.SetRange("Header No", "No.");
                if BBFLines.Find('-') then
                    BBFLines.DeleteAll;

                // //Check contributions
                // BAcc.Reset();
                // BAcc.SetRange("Member No.", "Member No");
                // BAcc.SetRange("Product Category", BAcc."Product Category"::"Benevolent Fund");
                // if BAcc.FindFirst() then begin
                //     //check the last 3 months contributions
                //     Vdet.Reset;

                //     Vdet.SetRange(Vdet."Account No.", BAcc."No.");
                //     Vdet.SetFilter("Posting Date", '>%1', CalcDate('-90D', Today));
                //     Vdet.SetRange(Reversed, false);
                //     Vdet.Ascending(false);
                //     if Vdet.Find('-') then begin
                //         Message('%1', Vdet.Count);
                //         repeat
                //             salCount += 1;
                //             MinimumSalary += ROUND(Vdet.Amount * -1, 1);  //3 Months salary
                //                                                           //Message('%1\%2', Vdet."Posting Date", Vdet.Amount * -1);
                //         until (Vdet.Next = 0) or (salCount = 3);
                //     end;


                //end;

            end;
        }
        field(6; "Account Name"; Text[50])
        {
        }
        field(7; "Responsibility Center"; Code[30])
        {
            TableRelation = "Responsibility Center";
        }
        field(8; Type; Option)
        {
            OptionCaption = '  ,Principal Member, Beneficiary';
            OptionMembers = "  ","Principal Member",Beneficiary;

            trigger OnValidate()
            var
                BBFRequisationLines: Record "BBF Entitlement Lines";
                BBFLines: Record "BBF Entitlement Lines";
                BBFRequisationHeader: Record "BBF Entitlement Header";
                NOK: Record "Next of Kin.";
                SAcc: Record "Savings Accounts";
            begin
                BBFRequisationLines.Reset;
                BBFRequisationLines.SetRange("Header No", "No.");
                if BBFRequisationLines.Find('-') then
                    BBFRequisationLines.DeleteAll;

                if Type = Type::"Principal Member" then begin
                    // BBFRequisationHeader.Reset;
                    // BBFRequisationHeader.SetRange("Member No", "Member No");
                    // BBFRequisationHeader.SetRange(Type, BBFRequisationHeader.Type::"Principal Member");
                    // if BBFRequisationHeader.Find('-') then error(Err001);

                    begin
                        BBFRequisationLines.Init;
                        BBFRequisationLines."Header No" := "No.";
                        BBFRequisationLines."Member No" := "Member No";
                        BBFRequisationLines.Validate("Member No");
                        BBFRequisationLines."Account No." := "Account Name";
                        BBFRequisationLines."Transaction Type" := BBFRequisationLines."transaction type"::" ";
                        BBFEntitlement.Reset;
                        BBFEntitlement.SetRange(code, 'SELF');
                        if BBFEntitlement.Find('-') then begin
                            BBFRequisationLines."BBF Entitlement Code" := BBFEntitlement.Code;
                            BBFRequisationLines."BBF Entitlement Claimed" := BBFEntitlement.Amount;
                            BBFRequisationLines.Relationship := BBFEntitlement.Description;
                            //BBFRequisationLines."Date of Birth" := //GetMemberDetails

                        end;
                        BBFRequisationLines.Insert();

                    end
                end else
                    if Type = Type::Beneficiary then begin

                        BBFRequisationLines.Reset;
                        BBFRequisationLines.SetRange("Header No", "No.");
                        if BBFRequisationLines.Find('-') then BBFRequisationLines.DeleteAll;

                        NOK.Reset();
                        NOK.SetRange("No.", "Member No");
                        NOK.SetRange(Beneficiary, true);
                        if NOK.FindFirst() then begin
                            repeat
                                BBFLines.Reset();
                                if BBFLines.FindLast() then;

                                BBFRequisationLines.Init;
                                BBFRequisationLines."Header No" := "No.";
                                BBFRequisationLines.Name := NOK.Name;
                                BBFRequisationLines."Entry No." := BBFLines."Entry No." + 1;
                                BBFRequisationLines."Date of Birth" := NOK."Date of Birth";
                                BBFRequisationLines."%Allocation" := NOK."%Allocation";
                                BBFRequisationLines."Requisation No." := "No.";
                                BBFRequisationLines."ID No." := NOK."ID No.";
                                BBFRequisationLines."Account No." := SavingsAccounts."No.";
                                BBFRequisationLines."Next of Kin" := NOK.Relationship;
                                // BBFRequisationLines.Validate("Next of Kin");
                                BBFRequisationLines.Type := BBFRequisationLines.Type::"Benevolent Beneficiary";
                                BBFRequisationLines.Insert(true);
                            until NOK.Next() = 0;
                        end;

                    end;
            end;
        }
        field(9; "No. Series"; Code[20])
        {
        }
        field(10; Status; Option)
        {
            OptionCaption = 'Open,Pending,Approved,Rejected';
            OptionMembers = Open,Pending,Approved,Rejected;
        }
        field(11; Payed; Boolean)
        {
        }
        field(12; Posted; Boolean)
        {
        }
        field(13; "Global Dimension 1 Code"; Code[20])
        {
            CaptionClass = '1,1,1';
            Caption = 'Global Dimension 1 Code';
            Description = 'Stores the reference to the first global dimension in the database';
            NotBlank = false;
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(1),
                                                          "Dimension Value Type" = const(Standard));
        }
        field(14; "Global Dimension 2 Code"; Code[20])
        {
            CaptionClass = '1,2,2';
            Caption = 'Shortcut Dimension 2 Code';
            Description = 'Stores the reference of the second global dimension in the database';
            NotBlank = false;
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(2),
                                                          "Dimension Value Type" = const(Standard));
        }
        field(15; "Payment Release Date"; Date)
        {
        }
        field(16; "Bank Account No."; Code[10])
        {
            DataClassification = ToBeClassified;
            TableRelation = "Bank Account";

            trigger OnValidate()
            var
                BankAcc: Record "Bank Account";
            begin
                BankAcc.Reset;
                BankAcc.SetRange("No.", "Bank Account No.");
                if BankAcc.FindFirst then "Bank Account Name" := BankAcc.Name;
            end;
        }
        field(17; "Bank Account Name"; Text[30])
        {
            DataClassification = ToBeClassified;
        }
        field(18; "Claim Type"; Enum "BBF Claim Type")
        {

        }

        field(19; "Collector Name"; Text[100])
        {
        }
        field(20; "Collector ID"; Code[20])
        {
        }
        field(21; "Collector Mobile No."; Code[13])
        {
        }
        field(22; "Collector Relationship"; Text[30])
        {
            Description = 'LookUp to Relationships Table';
            TableRelation = Relationship;
        }
        field(23; "Last Contribution Date"; Date)
        {
        }
        field(24; "Date of Demise"; Date)
        {
        }
        field(25; "Death Certificate No."; code[50])
        {
            Caption = 'Death Certificate/ Burial Permit No.';

            trigger OnValidate()
            var
                BBFH: Record "BBF Entitlement Header";
            begin
                BBFH.Reset();
                BBFH.SetRange("Death Certificate No.", Rec."Death Certificate No.");
                BBFH.SetRange("No.", '%1', Rec."No.");
                If BBFH.FindFirst() then begin
                    Error('The Cerificate has already been used to process claim No', BBFH."No.");
                end;
            end;
        }
        field(26; "Paying Bank"; code[20])
        {
            TableRelation = "Bank Account";
            trigger OnValidate()
            var
                Bnk: Record "Bank Account";
            begin
                Bnk.Reset();
                Bnk.SetRange("No.", "Paying Bank");
                if Bnk.FindFirst() then "Paying Bank Name" := Bnk.Name;

            end;
        }
        field(27; "Pay Mode"; Option)
        {
            OptionCaption = ' ,Cash,Cheque,EFT,Letter of Credit,Mpesa';
            OptionMembers = " ",Cash,Cheque,EFT,"Letter of Credit",Mpesa;
        }
        field(28; "Cheque No."; Code[6])
        {
            Caption = 'Cheque/EFT No';

            trigger OnValidate()
            begin
                if "Pay Mode" = "Pay Mode"::Cash then begin
                    Error('You CANNOT insert cheque No. If the Pay Mode is Cash');
                end;
            end;
        }
        field(29; "Is Couple"; Boolean)
        {
        }
        field(30; "Date of Discharge"; Date)
        {
        }
        field(31; "Paying Bank Name"; Text[70])
        {
            Editable = false;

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
    }

    trigger OnInsert()
    begin
        if "No." = '' then begin
            SeriesSetup.Get;
            SeriesSetup.TestField(SeriesSetup."BBF Claims");
            NoSeriesMgt.InitSeries(SeriesSetup."BBF Claims", xRec."No. Series", 0D, "No.", "No. Series");
        end;
        if UserSetup.Get(UserId) then
            // "Responsibily Center" := UserSetup."Responsibility Centre";
        "Global Dimension 1 Code" := UserSetup."Global Dimension 1 Code";
        "Global Dimension 2 Code" := UserSetup."Global Dimension 2 Code";
        "Captured By" := UserId;
        Date := Today;



    end;

    var
        SeriesSetup: Record "Sales & Receivables Setup";
        NoSeriesMgt: Codeunit NoSeriesManagement;
        UserSetup: Record "User Setup";
        Members: Record Members;
        Loans: Record Loans;
        BBFRequisationLines: Record "BBF Entitlement Lines";
        EntryNo: Integer;
        SavingsAccounts: Record "Savings Accounts";
        BBFEntitlement: Record "BBF Entitlement";
        DimVal: Record "Dimension Value";
        ProductFactory: Record "Product Setup";
        BBFRequisationHeader: Record "BBF Entitlement Header";
        Err001: label 'Claim has already been raised';
}
