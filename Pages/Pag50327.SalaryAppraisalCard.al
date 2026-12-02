page 50327 "Salary Appraisal Card"
{
    Caption = 'Loan Appraisal Card';
    PageType = Card;
    SourceTable = "Member Salary Appraisal";
    PromotedActionCategories = 'New,Process,Report,Send to Loan Registration,Reopen Document,Loan Top Up,Other Clearances,Loan Security';

    layout
    {
        area(content)
        {
            group(General)
            {
                field("Appraisal No."; Rec."Appraisal No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Appraisal No. field.';
                }
                field("Date"; Rec."Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Date field.';
                }
                field("Appraisal Type"; Rec."Appraisal Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Date field.';
                    trigger OnValidate()
                    var
                        myInt: Integer;
                    begin

                        if Rec."Appraisal Type" = Rec."Appraisal Type"::Business then begin
                            BusinessAppraisal := true;
                            SalaryDetails := false;
                        end
                        else begin
                            BusinessAppraisal := false;
                            SalaryDetails := true;
                        end;

                    end;
                }
                field("Member No."; Rec."Member No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Member No. field.';
                    LookupPageId = "Member Listing";

                    trigger OnValidate()
                    var
                        Members: Record Members;
                    begin
                        if Members.get(Rec."Member No.") then
                            if Members."Date of Birth" <> 0D then
                                MemberAge := Date2DMY(Today, 3) - Date2DMY(Members."Date of Birth", 3);
                    end;
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Member No. field.';
                }
                field(Age; memberAge)
                {
                    ApplicationArea = all;
                    Editable = false;
                }
                field("Member Type"; Rec."Member Type")
                {
                    ApplicationArea = All;
                }
                field("Captured By"; Rec."Captured By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Captured By field.';

                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Status field.';
                }
                field("Loan Product Type"; Rec."Loan Product Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Loan Product Type field.';
                }
                field("Requested Amount"; Rec."Requested Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Requested Amount field.';
                }
                field(Period; Rec.Period)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Period field.';
                }
                field("Appraisal Completed"; Rec."Appraisal Completed")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Appraisal Completed field.';
                }
            }

            group("Loan Details")
            {
            }
            group("Salary Details")
            {
                Visible = SalaryDetails;

                field("Net Salary Multiplier %"; Rec."Net Salary Multiplier %")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Requested Amount field.';
                }

                field("Basic Pay"; Rec."Basic Pay")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Basic Pay field.';
                }
                field("House Allowance"; Rec."House Allowance")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the House Allowance field.';
                }
                field("Commuter Allowance"; Rec."Commuter Allowance")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Commuter Allowance field.';
                }
                field("Other Allowances"; Rec."Other Allowances")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Other Allowances field.';
                }
                field("Gross Pay"; Rec."Gross Pay")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Gross Pay field.';
                }
                field(Pension; Rec.Pension)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Pension field.';
                }
                field(NHIF; Rec.NHIF)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the NHIF field.';
                }
                field(NSSF; Rec.NSSF)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the NSSF field.';
                }
                field(Tax; Rec.Tax)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Tax field.';
                }
                field("BOSA Loans"; Rec."BOSA Loans")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the BOSA Loans field.';
                }
                field("BOSA Savings"; Rec."BOSA Savings")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the BOSA Savings field.';
                }
                field("Other Deductions"; Rec."Other Deductions")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Other Deductions field.';
                }
                field("1/3 of Gross Pay"; Rec."1/3 of Gross Pay")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the 1/3 of Gross Pay field.';
                }
                field("FOSA Loans"; Rec."FOSA Loans")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the FOSA Loans field.';
                }
                field(STO; Rec.STO)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the STO field.';
                }
                field("Net Salary"; Rec."Net Salary")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Net Salary field.';
                }
                field("Percentage of Net Salary"; Rec."Percentage of Net Salary")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Percentage of Net Salary field.';
                }
                field("To Deduct"; Rec."To Deduct")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the To Deduct field.';
                }
                field("Net Salary After Fosa Ded"; Rec."Net Salary After Fosa Ded")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Net Salary After Fosa Ded field.';
                }

                field("BOSA Loan To Run At"; Rec."BOSA Loan To Run At")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Loan To Run At field.';
                }


                field("FOSA Loan To Run At"; Rec."FOSA Loan To Run At")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Loan To Run At field.';
                }
            }
            group("Business Details")
            {
                Visible = BusinessAppraisal;


                field("Business Gross Pay"; Rec."Business Gross Pay")
                {
                    ApplicationArea = All;
                }

                field("Percentage of Gross"; Rec."Percentage of Net Salary")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Percentage of Net Salary field.';
                }
            }
            group(Qualifications)
            {

                field(Qualification; Rec.Qualification)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Qualification field.';
                }

                field("Share Deposits"; Rec."Share Deposits")
                {
                    ApplicationArea = All;
                }
                field(Multiplier; Rec.Multiplier)
                {
                    ApplicationArea = All;
                }
                field("Deposit Multiplier"; Rec."Deposit Multiplier")
                {
                    ApplicationArea = All;
                }
                field("Qualification As Per Deposits"; Rec."Qualification As Per Deposits")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("Qualification as Per Guarantor"; Rec."Qualification as Per Guarantor")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                    Visible = false;
                }
                field("Qualification as Per Income"; Rec."Qualification as Per Income")
                {
                    ApplicationArea = Basic;
                    Editable = false;
                }
                field("BOSA Loan balance"; Rec."BOSA Loan balance")
                {
                    ApplicationArea = All;
                }

                field("Maximum Credit"; Rec."Maximum Credit")
                {
                    ApplicationArea = All;
                }

                field("Recommended Amount"; Rec."Recommended Amount")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the value of the Status field.';
                }
                field("Max. Monthly Deduction"; Rec."Max. Monthly Deduction")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Max. Monthly Deduction field.';
                }

                field("External Clearance"; Rec."External Clearance")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the External Clearance field.';
                }

                field("Deposit Boosting"; Rec."Deposit Boosting")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the External Clearance field.';
                }
                field("Share Capital Boosting"; Rec."Share Capital Boosting")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the External Clearance field.';
                }
                field("External Clearance Charges"; Rec."External Clearance Charges")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the External Clearance Charges field.';
                }
                field("Top Up Loan"; Rec."Top Up Loan")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Top Up Loan field.';
                }
                field("Top Up Commission"; Rec."Top Up Commission")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Top Up Commission field.';
                }
                field("Upfront Interest"; Rec."Upfront Interest")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Upfront Interest field.';
                }
                field(Insurance; Rec.Insurance)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Insurance field.';
                }
                field("Monthly Repayment"; Rec."Monthly Repayment")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Monthly Repayment field.';
                }
                field("Principal Repayment"; Rec."Principal Repayment")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Principal Repayment field.';
                }
                field("Interest Repayment"; Rec."Interest Repayment")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Interest Repayment field.';
                }
                field("Total Loan to Pay"; Rec."Total Loan to Pay")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Total Loan to be paid.';
                }
                field("Total Charges"; Rec."Total Charges")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Total Charges field.';
                }
                field("Net Loan Take Home"; Rec."Net Loan Take Home")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the value of the Status field.';
                }


                field("Product Description"; Rec."Product Description")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the product description field';
                }
                field("Repay Mode"; Rec."Repay Mode")
                {
                    ApplicationArea = all;
                }
                field("Annual Interest %"; Rec."Annual Interest %")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Annual Interest % field.';
                }
            }

            part(Control1102755015; "Business Monthly Income")
            {
                Editable = true;
                ApplicationArea = Basic, Suite;
                Visible = BusinessAppraisal;
                SubPageLink = "Appraisal No." = FIELD("Appraisal No.");

            }
        }
    }

    actions
    {
        area(navigation)
        {
            action("Get Adjusted Approved Amount")
            {
                ApplicationArea = Basic;
                Image = ValidateEmailLoggingSetup;
                Promoted = true;
                PromotedCategory = Category9;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    myInt: Integer;
                begin
                    Rec.TestField("Appraisal Completed", false);
                    Rec.TestField(Status, Rec.Status::Open);

                    if Confirm('Are you sure you want to Get Adjusted Approved Amount for this loan?') then begin
                        GetAdjustedApprovedAmount();
                    end;
                end;
            }
            action("Send To Loan Registration")
            {
                ApplicationArea = Basic;
                Image = SendTo;
                Promoted = true;
                PromotedCategory = category4;

                trigger OnAction()
                var
                    Appraisal: Record "Member Salary Appraisal";
                    NewTopUp: Record "Loan Top Up";
                    NewClearance: Record "Other Committments Clearance";
                    TopUp: Record "Appraisal Top Up";
                    Clearance: Record "Other Committments Clearance";
                    Loan: Record Loans;
                    NewLoan: Record Loans;
                    LoanApp: Record Loans;
                    LoanType: Record "Product Setup";
                    MemberActivities: Codeunit "Member Activities";
                    Msg: Text;
                    SMSSource: Enum "SMS Source Enum";
                    Members: Record Members;

                begin
                    if Confirm('Ready to send the appraisal to a new loan ?', false) then begin
                        Loan.Reset();
                        Loan.SetRange("Salary Appraisal No.", Rec."Appraisal No.");
                        if Loan.FindFirst() then begin
                            if loan.Status <> loan.Status::Open then
                                Error('The appraisal number already exists under loan %1, kindly check it before proceeding.', Loan."Loan No.");
                        end;

                        // //confirm if loan exist of same type
                        LoanApp.Reset;
                        LoanApp.SetRange("Member No.", Rec."Member No.");
                        LoanApp.SetRange(Posted, true);
                        LoanApp.SetRange("Loan Product Type", Rec."Loan Product Type");
                        LoanApp.SetFilter("Outstanding Principal", '>0');
                        if LoanApp.Find('-') then begin
                            repeat
                                if LoanType.Get(Rec."Loan Product Type") then begin
                                    if LoanType."Allow Multiple Running Loans" = false then begin
                                        //check if loan has been topped up
                                        TopUp.Reset();
                                        TopUp.SetRange("Loan Top Up", LoanApp."Loan No.");
                                        if not TopUp.FindFirst() then Error('Member already has an existing Loan %1 of same product which needs bridging', LoanApp."Loan No.");
                                    end;

                                end;
                            until LoanApp.Next = 0;
                        end;

                        Rec.TestField("Appraisal Completed", false);
                        Rec.TestField("Recommended Amount");
                        Rec.TestField(Period);


                        Loan.Reset();
                        Loan.SetRange("Salary Appraisal No.", Rec."Appraisal No.");
                        if Loan.FindFirst() then begin

                            NewLoan.Reset();
                            NewLoan.SetRange("Loan No.", Loan."Loan No.");
                            if NewLoan.FindFirst() then begin

                                NewLoan.validate("Member No.", Rec."Member No.");
                                NewLoan.Validate("Salary Appraisal No.", Rec."Appraisal No.");
                                // if NewLoan.Installments <> Period then
                                //   NewLoan.Validate(Installments, Rec.Period);
                                NewLoan.Validate("Loan Product Type", Rec."Loan Product Type");
                                NewLoan.Installments := Rec.Period;
                                NewLoan."Repay Mode" := Rec."Repay Mode";
                                Newloan."Business Income Amount" := Rec."Business Gross Pay";
                                NewLoan.Modify();
                                Rec."Appraisal Completed" := true;
                                Rec.Modify();
                                CurrPage.Close();
                                if Confirm('A new loan has been registered, the loan no is %1, do you want to open it ?',
                                true, NewLoan."Loan No.")
                                then
                                    Page.Run(Page::"Loan Application Card", NewLoan);
                            end;
                        end
                        else begin

                            Loan.Init();
                            if Loan.Insert(true) then begin

                                NewLoan.Reset();
                                NewLoan.SetRange("Loan No.", Loan."Loan No.");
                                if NewLoan.FindFirst() then begin

                                    NewLoan.validate("Member No.", Rec."Member No.");
                                    NewLoan.Validate("Salary Appraisal No.", Rec."Appraisal No.");
                                    NewLoan.Validate("Loan Product Type", Rec."Loan Product Type");
                                    NewLoan.Installments := Rec.Period;
                                    NewLoan."Repay Mode" := Rec."Repay Mode";
                                    Newloan."Business Income Amount" := Rec."Business Gross Pay";
                                    NewLoan.Modify();
                                    Rec."Appraisal Completed" := true;
                                    Rec.Modify();



                                    TopUp.Reset();
                                    TopUp.SetRange("Loan No.", NewLoan."sALARY Appraisal No.");
                                    TopUp.SetFilter("Loan Top Up", '<>%1', '');
                                    if TopUp.FindFirst() then begin
                                        repeat
                                            NewTopUp.Init();
                                            NewTopUp.Type := NewTopUp.Type::"Top Up";
                                            NewTopUp.Validate("Loan No.", NewLoan."Loan No.");
                                            NewTopUp.Validate("Member No.", Rec."Member No.");
                                            NewTopUp.Validate("Loan Top Up", TopUp."Loan Top Up");
                                            NewTopUp.Insert();

                                        until TopUp.Next() = 0;
                                    end;


                                    CurrPage.Close();
                                    if Confirm('A new loan has been registered, the loan no is %1, do you want to open it ?',
                                    true, NewLoan."Loan No.")
                                    then
                                        Page.Run(Page::"Loan Application Card", NewLoan);
                                end;
                            end;

                        end;

                        //send notifications
                        //getphone no
                        if Members.Get(Rec."Member No.") then begin
                            IF NOT Rec."SMS Sent" THEN BEGIN
                                Msg := 'Dear ' + Members.Name + ', Your ' + Rec."Loan Product Type" + ' of KES ' + FORMAT(Rec."Requested Amount") + 'has been processed awaiting approval.';
                                MemberActivities.SendSms(SMSSource::"Loan Application", Members."Mobile Phone No.", Msg, rec."Appraisal No.", '', true, FALSE);
                            END;

                        end;


                    end;
                end;

            }
            action("Re-Open")
            {
                ApplicationArea = Basic;
                Image = SendTo;
                Promoted = true;
                PromotedCategory = category5;


                trigger OnAction()
                var
                    Appraisal: Record "Member Salary Appraisal";
                    NewTopUp: Record "Loan Top Up";
                    NewClearance: Record "Other Committments Clearance";
                    TopUp: Record "Appraisal Top Up";
                    Clearance: Record "Other Committments Clearance";
                    Loan: Record Loans;
                    NewLoan: Record Loans;
                begin

                    Loan.Reset();
                    Loan.SetRange("Salary Appraisal No.", Rec."Appraisal No.");
                    if Loan.FindFirst() then begin
                        if loan.Status <> loan.Status::Open then
                            Error('The appraisal number already exists under loan %1, kindly Reopen the loan before proceeding.', Loan."Loan No.");
                    end;


                    if Confirm('Are you sure you want to reopen this appraisal??', false) then begin
                        Rec.testfield("Appraisal Completed", true);
                        Rec."Appraisal Completed" := false;
                        Rec.Modify();
                        Message('Re-Opened');
                    end;
                end;

            }
            action("Loan Top Up")
            {
                ApplicationArea = Basic;
                Image = SettleOpenTransactions;
                Promoted = true;
                PromotedCategory = category6;
                RunObject = Page "Appraisal Loan Top Up";
                RunPageLink = "Loan No." = field("Appraisal No."),
                              "Member No." = field("Member No.");
            }

            action("Other Clearances")
            {
                ApplicationArea = Basic;
                Image = ClearFilter;
                Promoted = true;
                PromotedCategory = category7;
                RunObject = Page "Other Commitments Clearance";
                RunPageLink = "Loan Application No." = field("Appraisal No.");
            }
            action("Loan Security")
            {
                ApplicationArea = Basic;
                Image = SettleOpenTransactions;
                Promoted = true;
                Visible = false;
                PromotedCategory = Category7;
                RunObject = Page "Loan Security";
                RunPageLink = "Loan No." = field("Appraisal No.");

            }

        }
        area(reporting)
        {
            action("Loan Appraisal Report")
            {
                ApplicationArea = Basic;
                Image = AnalysisView;

                trigger OnAction()
                var
                    Appraisal: Record "Member Salary Appraisal";
                begin

                    Appraisal.Reset;
                    Appraisal.SetRange("Appraisal No.", Rec."Appraisal No.");
                    if Appraisal.FindFirst then
                        Report.Run(Report::"Loan Salary Appraisal", true, false, Appraisal);
                end;
            }
            action("Loan Schedule Report")
            {
                ApplicationArea = Basic;
                Image = Link;

                trigger OnAction()
                var
                    SaccoActivities: Codeunit "Sacco Activities";
                    Appraisal: Record "Member Salary Appraisal";
                begin

                    SaccoActivities.GenerateAppraisalRepaymentSchedule(Rec);
                    Commit;

                    Appraisal.Reset;
                    Appraisal.SetRange("Appraisal No.", Rec."Appraisal No.");
                    if Appraisal.FindFirst then
                        Report.Run(Report::"Appraisal Repayment Schedule", true, false, Appraisal);
                end;
            }
        }

    }


    trigger OnOpenPage()
    var
        myInt: Integer;
    begin

        if Rec."Appraisal Type" = Rec."Appraisal Type"::Business then begin
            BusinessAppraisal := true;
            SalaryDetails := false;
        end
        else begin
            BusinessAppraisal := false;
            SalaryDetails := true;
        end;

    end;

    trigger OnAfterGetCurrRecord()
    var
        myInt: Integer;
    begin

        if Rec."Appraisal Type" = Rec."Appraisal Type"::Business then begin
            BusinessAppraisal := true;
            SalaryDetails := false;
        end
        else begin
            BusinessAppraisal := false;
            SalaryDetails := true;
        end;


    end;

    var
        BusinessAppraisal: Boolean;
        SalaryDetails: Boolean;
        memberAge: Integer;

    procedure GetAdjustedApprovedAmount()
    var
        PCharges: Record "Loan Product Charges.";
        LProduct: Record "Product Setup";
        LoanAmount1: Decimal;
        PChAmt: Decimal;
        GL: Code[20];
        EDuty: Decimal;
        Members: Record Members;
        Continue: Boolean;
        Value: Decimal;
        otherComm: Record "Other Committments Clearance";
        AppraisalTopUp: Record "Appraisal Top Up";
        Charges: Decimal;
    begin

        if not Rec."Appraisal Completed" then begin
            AppraisalTopUp.Reset();
            AppraisalTopUp.SetRange("Loan No.", Rec."Appraisal No.");
            if AppraisalTopUp.Findset() then begin
                AppraisalTopUp.CalcSums("Total Top Up");
                Rec."Requested Amount" := AppraisalTopUp."Total Top Up";
                Value := 0;
                LoanAmount1 := AppraisalTopUp."Total Top Up";
                value := LoanAmount1;
            end;
        end;
        // LProduct.reset();
        // LProduct.setrange("Product ID", "Loan Product Type");
        // if LProduct.findfirst then begin


        //     PCharges.Reset;
        //     PCharges.SetRange("Product Code", "Loan Product Type");
        //     PCharges.SETRANGE("Charge Method", PCharges."charge method"::"Flat Amount");
        //     if PCharges.Find('-') then
        //         repeat

        //             LoanAmount1 += PCharges."Charge Amount";

        //         until PCharges.next() = 0;

        //     PCharges.Reset;
        //     PCharges.SetRange("Product Code", "Loan Product Type");
        //     PCharges.SETRANGE("Charge Method", PCharges."charge method"::"% of Amount");
        //     if PCharges.Find('-') then
        //         repeat

        //             Charges += LoanAmount1 * (PCharges.Percentage / 100);

        //         until PCharges.next() = 0;

        //     Value += charges;


        Rec."Requested Amount" := Value;
        Rec.Validate("Requested Amount");
    end;

    //end;








}
