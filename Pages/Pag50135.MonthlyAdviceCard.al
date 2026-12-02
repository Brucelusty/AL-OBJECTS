page 50135 "Monthly Advice Card"
{
    Caption = 'Monthly Advice Card';
    PageType = Card;
    SourceTable = "Monthly Advice Header";
    DeleteAllowed = false;
    PromotedActionCategories = 'New,Process,Report,Generate';

    layout
    {
        area(content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the No. field.';
                }
                field("Employer Code"; Rec."Employer Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Employer Code field.';
                }
                field("Employer Name"; Rec."Employer Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Employer Name field.';
                }
                field("PRD Code"; Rec."PRD Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Employer Name field.';
                }
                field("Member Class"; Rec."Member Class")
                {
                    ApplicationArea = all;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Description field.';
                }
                field("Advice Type"; Rec."Advice Type")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the value of the Employer Name field.';
                }
                field("Loan Source"; Rec."Loan Source")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the value of the Employer Name field.';
                }
                field("Repay Mode"; Rec."Repay Mode")
                {
                    ApplicationArea = All;
                }
                field("Start Date"; Rec."Start Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Start Date field.';
                }
                field("End Date"; Rec."End Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the End Date field.';
                }
                field("Entered By"; Rec."Entered By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Entered By field.';
                }
                field("Date Entered"; Rec."Date Entered")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Date Entered field.';
                }
                field("Time Entered"; Rec."Time Entered")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Time Entered field.';
                }
                field(Posted; Rec.Posted)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Posted field.';
                }
            }

            part(Control6; "Monthly Advice Buffer")
            {
                SubPageLink = "Advice Header No." = field("No.");
            }
        }
    }


    actions
    {
        area(processing)
        {
            action("Generate Advice Old")
            {
                ApplicationArea = Basic;
                Image = GetLines;
                Promoted = true;
                Visible = false;
                PromotedCategory = category4;

                trigger OnAction()
                var
                    LineNo: Integer;
                    LastPayrollNo: code[20];
                begin
                    MonthlyAdvice.Reset;
                    MonthlyAdvice.SetRange("No.", Rec."No.");
                    if MonthlyAdvice.FindFirst then
                        Report.Run(Report::"Generate Monthly Advice_", true, false, MonthlyAdvice);

                    AdviceBuffer.Reset;
                    AdviceBuffer.SetRange("Advice Header No.", Rec."No.");
                    AdviceBuffer.SetCurrentKey("Payroll No");
                    AdviceBuffer.SetAscending("Payroll No", true);
                    if AdviceBuffer.FindFirst then begin
                        LineNo := 0;
                        LastPayrollNo := '';
                        repeat
                            if LastPayrollNo <> AdviceBuffer."Payroll No" then begin
                                LineNo += 1;
                            end;
                            AdviceBuffer."Line No." := LineNo;
                            AdviceBuffer.Modify();
                            LastPayrollNo := AdviceBuffer."Payroll No";


                        until AdviceBuffer.next = 0;
                    end;


                end;
            }

            action("Generate Advice")
            {
                ApplicationArea = Basic;
                Image = GeneralLedger;
                Promoted = true;
                PromotedCategory = category4;

                trigger OnAction()
                var
                    LineNo: Integer;
                    LastPayrollNo: code[20];
                begin
                    MonthlyAdvice.Reset;
                    MonthlyAdvice.SetRange("No.", Rec."No.");
                    if MonthlyAdvice.FindFirst then
                        Report.Run(Report::"Generate Monthly Advice New", true, false, MonthlyAdvice);

                    AdviceBuffer.Reset;
                    AdviceBuffer.SetRange("Advice Header No.", Rec."No.");
                    AdviceBuffer.SetCurrentKey("Payroll No");
                    AdviceBuffer.SetAscending("Payroll No", true);
                    if AdviceBuffer.FindFirst then begin
                        LineNo := 0;
                        LastPayrollNo := '';
                        repeat
                            if LastPayrollNo <> AdviceBuffer."Payroll No" then begin
                                LineNo += 1;
                            end;
                            AdviceBuffer."Line No." := LineNo;
                            AdviceBuffer.Modify();
                            LastPayrollNo := AdviceBuffer."Payroll No";


                        until AdviceBuffer.next = 0;
                    end;


                end;
            }

            action("New Loans Advice - Standard")
            {
                ApplicationArea = Basic;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;
                Visible = false;

                trigger OnAction()
                begin
                    MonthlyAdviceLine.Reset;
                    MonthlyAdviceLine.SetRange("Advice Header No.", Rec."No.");
                    if MonthlyAdviceLine.FindFirst then
                        Report.Run(Report::"New Loans Advice - Std", true, false, MonthlyAdviceLine);

                end;
            }

            action("New Savings Advice - Standard")
            {
                ApplicationArea = Basic;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;
                Visible = false;

                trigger OnAction()
                begin
                    MonthlyAdviceLine.Reset;
                    MonthlyAdviceLine.SetRange("Advice Header No.", Rec."No.");
                    if MonthlyAdviceLine.FindFirst then
                        Report.Run(Report::"New Savings Advice - Std", true, false, MonthlyAdviceLine);

                end;
            }

            action("Adjustments Loans Advice - Standard")
            {
                ApplicationArea = Basic;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;
                Visible = false;

                trigger OnAction()
                begin
                    MonthlyAdviceLine.Reset;
                    MonthlyAdviceLine.SetRange("Advice Header No.", Rec."No.");
                    if MonthlyAdviceLine.FindFirst then
                        Report.Run(Report::"Stoppage Loans Advice - Std", true, false, MonthlyAdviceLine);

                end;
            }

            action("Adjustments Savings Advice - Standard")
            {
                ApplicationArea = Basic;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;
                Visible = false;

                trigger OnAction()
                begin
                    MonthlyAdviceLine.Reset;
                    MonthlyAdviceLine.SetRange("Advice Header No.", Rec."No.");
                    if MonthlyAdviceLine.FindFirst then
                        Report.Run(Report::"Adjust. Savings Advice - Std", true, false, MonthlyAdviceLine);

                end;
            }

            action("External Advice Report")
            {
                ApplicationArea = Basic;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;
                Visible = false;

                trigger OnAction()
                begin
                    MonthlyAdviceLine.Reset;
                    MonthlyAdviceLine.SetRange("Advice Header No.", Rec."No.");
                    if MonthlyAdviceLine.FindFirst then
                        Report.Run(Report::"External Advice Report", true, false, MonthlyAdviceLine);

                end;
            }
            action("Checkoff Advice Report")
            {
                ApplicationArea = Basic;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;
                Visible = false;

                trigger OnAction()
                var
                    ChkAdvice: record "Monthly Advice Header";
                begin
                    ChkAdvice.Reset;
                    ChkAdvice.SetRange("No.", Rec."No.");
                    if ChkAdvice.FindFirst then
                        Report.Run(report::"Checkoff Advice - Property", true, false, ChkAdvice);
                end;
            }
            action("Checkoff Report")
            {
                ApplicationArea = Basic;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;
                RunObject = Page "Masterways Checkoff Advice2";

                trigger OnAction()
                var
                    ChkAdvice: record "Monthly Advice Header";
                begin
                    // ChkAdvice.Reset;
                    // ChkAdvice.SetRange("No.", "No.");
                    // if ChkAdvice.FindFirst then
                    //     Report.Run(report::"Checkoff Advice Mclass", true, false, ChkAdvice);
                end;
            }
            action("Mark as Processed")
            {
                ApplicationArea = Basic;
                Promoted = true;
                PromotedCategory = "Report";
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    if Confirm('Are you sure you want to Mark this as Processed?') then begin


                        MonthlyAdviceLine.Reset;
                        MonthlyAdviceLine.SetRange("Advice Header No.", Rec."No.");
                        if MonthlyAdviceLine.FindFirst then begin
                            repeat
                                MonthlyAdviceLine."Advice Date" := Rec."End Date";
                                MonthlyAdviceLine.Modify();
                            until MonthlyAdviceLine.Next() = 0;
                            Rec.Posted := true;
                            Rec.Modify();
                            Message('Processed');
                        end;

                    end;
                end;
            }
            action(Email)
            {
                ApplicationArea = All;
                Caption = 'Send Email';
                Image = Email;
                Visible = false;
                ToolTip = 'Send an email to this customer.';

                trigger OnAction()
                var
                    MonthlyAdviceLine: Record "Monthly Checkoff Lines";
                    TempBlob: Codeunit "Temp Blob";
                    OutStr: OutStream;
                    InStr: InStream;
                    RecRef: RecordRef;
                    EmailMessage: Codeunit "Email Message";
                    Email: Codeunit Email;
                    EmailScenario: Enum "Email Scenario";
                    AttachmentName: Text;
                    BodyTxt: Text;
                    SubjectTxt: Text;
                begin
                    MonthlyAdviceLine.Reset();
                    MonthlyAdviceLine.SetRange("Checkoff Header", Rec."No.");

                    if not MonthlyAdviceLine.FindFirst() then
                        Error('No monthly advice lines found for document %1.', Rec."No.");

                    TempBlob.CreateOutStream(OutStr);

                    RecRef.GetTable(MonthlyAdviceLine);
                    Report.SaveAs(Report::"External Advice Report", '', ReportFormat::Pdf, OutStr, RecRef);

                    TempBlob.CreateInStream(InStr);

                    AttachmentName := Rec."No." + '.pdf';
                    SubjectTxt := 'Monthly Advice ' + Rec."No.";
                    BodyTxt := 'Please find attached the advice report.';

                    EmailMessage.Create(Rec."Employer Email", SubjectTxt, BodyTxt, true);
                    EmailMessage.AddAttachment(AttachmentName, 'application/pdf', InStr);

                    Email.Send(EmailMessage, EmailScenario::Default);
                end;
            }
        }


    }

    var
        MonthlyAdvice: Record "Monthly Advice Header";
        MonthlyAdviceLine: Record "Monthly Advice";
        AdviceBuffer: record "Monthly Advice";

}
