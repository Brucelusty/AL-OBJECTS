page 50552 "Loans Defaulter Notices List"
{
    Caption = 'Loans Deaulter Notices List';
    PageType = List;
    SourceTable = "Loans Defaulter Notices";
    Editable = true;


    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Member No"; Rec."Member No")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Member No field.';
                    LookupPageID = "Member Listing";
                }
                field("Loan No"; Rec."Loan No")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Loan No field.';
                }
                field("Loan Product"; Rec."Loan Product")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Loan Product field.';
                }
                field("Loan Product Name"; Rec."Loan Product Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Loan Product Name field.';
                }
                field(Notice; Rec.Notice)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Noticee field.';
                }
                field(Days; Rec.Days)
                {
                    ApplicationArea = All;
                }
                field("Date Sent"; Rec."Date Sent")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Date notice sent field.';
                }
                field(Sent; Rec.Sent)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Sent field.';
                }

            }
        }
    }
    actions
    {

        area(processing)
        {
            group(GenerateEntries)
            {

                action(Generate)
                {
                    ApplicationArea = Basic;
                    Image = GetLines;
                    PromotedCategory = Process;
                    Promoted = true;
                    RunObject = report DefaulterNotices;
                    PromotedIsBig = true;

                }
            }
        }
    }

}

