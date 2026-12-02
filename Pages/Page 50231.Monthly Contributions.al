
/// <summary>
/// Page Monthly Contributions (ID 52188656).
/// </summary>
Page 50231 "Monthly Contributions"
{
    DeleteAllowed = false;
    InsertAllowed = true;
    PageType = List;
    SourceTable = "Savings Accounts";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(No; Rec."No.")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = Basic;
                }
                field(ProductType; Rec."Product Type")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(ProductName; Rec."Product Name")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(ProductCategory; Rec."Product Category")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Old Amount"; Rec."Old Amount")
                {
                    ApplicationArea = Basic;
                }
                field(MonthlyContribution; Rec."Monthly Contribution")
                {
                    ApplicationArea = Basic;
                }
                field("Repay Mode"; Rec."Repay Mode")
                {
                    ApplicationArea = Basic;
                    Editable = true;
                }
                field("Change Balance"; Rec."Change Balance")
                {
                    ApplicationArea = Basic;
                    Editable = true;
                }
                field("Current Balance"; Rec."Current Balance")
                {
                    ApplicationArea = Basic;
                    Editable = true;
                }
                field("Cummulative Contribution"; Rec."Cummulative Contribution")
                {
                    ApplicationArea = Basic;
                }
                field(MonthlyContributionDate; Rec."Monthly Contribution Date")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field(ContributionUpdatedBy; Rec."Contribution Updated By")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Property Code"; Rec."Property Code")
                {
                    ApplicationArea = Basic;

                }
            }
        }
    }

    actions
    {
    }
}

