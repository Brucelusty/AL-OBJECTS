
Page 50099 "Member List"
{
    ApplicationArea = Basic;
    CardPageID = "Member Card";
    DelayedInsert = false;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    PageType = List;
    SourceTable = Members;
    SourceTableView = where(Type = const(Member));
    UsageCategory = Lists;
    DataCaptionFields = "Member No.", Name, "ID No.";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(No; Rec."No.")
                {
                    ApplicationArea = All;
                    Importance = Additional;
                    LookupPageId = "Member Listing";
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                    AssistEdit = true;
                    Editable = false;
                    Importance = Promoted;
                    ShowMandatory = true;
                }
                field(DepositContributionBalance; DepositContributionBalance)
            {
                ApplicationArea = All;
                Caption = 'Deposit Contribution';
                Editable = false;
                ToolTip = 'Shows the total balance across this member''s Deposit Contribution savings accounts.';
                DecimalPlaces = 0 : 2;
            }
                field(RegistrationDate; Rec."Registration Date")
                {
                    ApplicationArea = Basic;
                }
                // field(Member)
                field(GlobalDimension2Code; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = Basic;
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
                field(OldMemberNo; Rec."Old Member No.")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Payroll/Staff No."; Rec."Payroll/Staff No.")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }

                field("Member Class"; Rec."Member Class")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Member Status"; Rec."Member Status")
                {
                    ApplicationArea = Basic;
                }
                field("Employer Code"; Rec."Employer Code")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(IDNo; Rec."ID No.")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
                }
                field("From Another Sacco"; Rec."From Another Sacco")
                {
                    ApplicationArea = Basic;
                }
                field(DateofBirth; Rec."Date of Birth")
                {
                    ApplicationArea = Basic;
                    ShowMandatory = true;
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
                field(CapturedBy; Rec."Captured By")
                {
                    ApplicationArea = Basic;
                }
                field(TestNo; Rec."Test No")
                {
                    ApplicationArea = Basic;
                }
                field(RelationshipOfficer; Rec."Relationship Officer")
                {
                    ApplicationArea = Basic;
                }
                field(RelationshipOfficerName; Rec."Relationship Officer Name")
                {
                    ApplicationArea = Basic;
                }
                field(MemberStatus; Rec."Member Status")
                {
                    ApplicationArea = Basic;
                }
            }
        }
    }

    actions
    {
    }
     trigger OnAfterGetRecord()
    begin
        DepositContributionBalance := GetDepositContributionBalance(Rec."No.");
    end;

    var
        DepositContributionBalance: Decimal;

    local procedure GetDepositContributionBalance(MemberNo: Code[20]): Decimal
    var
        SavingsAccount: Record "Savings Accounts";
        TotalBalance: Decimal;
    begin
        SavingsAccount.SetRange("Member No.", MemberNo);
        SavingsAccount.SetRange("Product Category", SavingsAccount."Product Category"::"Deposit Contribution");
        if SavingsAccount.FindSet() then
            repeat
                SavingsAccount.CalcFields("Balance (LCY)");
                TotalBalance += SavingsAccount."Balance (LCY)";
            until SavingsAccount.Next() = 0;

        exit(TotalBalance);
    end;



}

