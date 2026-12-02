// report 50396 "Loan Top Up Eligibility"
// {
//     ApplicationArea = All;
//     Caption = 'Loan Top Up Eligibility Report';
//     UsageCategory = ReportsAndAnalysis;
//     DefaultLayout = RDLC;
//     RDLCLayout = './Layouts/Loan Top Up Eligibility.rdlc';
//     // ProcessingOnly: true;

//     dataset
//     {
//         dataitem(Loans; Loans)
//         {
//             DataItemTableView = sorting("Loan No.") order(ascending) where(Posted = const(true));
//             RequestFilterFields = "Loan No.", "Member No.", "Loan Product Type", "Disbursement Date", "Booking Branch";

//             // Company Information
//             column(Company_Picture; Company.Picture) { }
//             column(Company_Name; Company.Name) { }
//             column(Company_Address; Company.Address) { }
//             column(Company_City; Company.City) { }
//             column(Company_Phone; Company."Phone No.") { }
//             column(Company_Email; Company."E-Mail") { }

//             // Report Metadata / Filters
//             column(ReportTitle; ReportTitleLbl) { }
//             column(PrintedBy; UserId) { }
//             column(PrintedAt; Format(CurrentDateTime, 0, '<Day,2>/<Month,2>/<Year4> <Hours24,2>:<Minutes,2>')) { }
//             column(FilterString; FilterString) { }
//             column(OnlyEligibleFilter; OnlyEligible) { }
//             column(ExcludeMasterpesaFilter; ExcludeMasterpesa) { }

//             // Loan & Member Details
//             column(EntryNo; EntryNo) { }
//             column(Loan_No; "Loan No.") { }
//             column(Member_No; "Member No.") { }
//             column(Member_Name; "Member Name") { }
//             column(Member_Phone; MemberPhone) { }
//             column(Loan_Product_Type; "Loan Product Type") { }
//             column(Loan_Product_Type_Name; "Loan Product Type Name") { }
//             column(Disbursement_Date; Format("Disbursement Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
//             column(Last_Pay_Date; Format("Last Pay Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
//             column(Completion_Date; Format("Completion Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
//             column(Approved_Amount; "Approved Amount") { }
//             column(Outstanding_Principal; "Outstanding Principal") { }
//             column(Outstanding_Interest; "Outstanding Interest") { }
//             column(Total_Outstanding_Balance; "Total Outstanding Balance") { }
//             column(Principal_Repaid; PrincipalRepaid) { }
//             column(Min_Principal_Required; MinPrincipalRequired) { }
//             column(Principal_Repaid_Pct; PrincipalRepaidPct) { }
//             column(Principal_Shortfall; PrincipalShortfall) { }
//             column(Total_Interest_Paid; TotalInterestPaid) { }
//             column(Total_Expected_Interest; TotalExpectedInterest) { }
//             column(Min_Interest_Required; MinInterestRequired) { }
//             column(Interest_Paid_Pct; InterestPaidPct) { }
//             column(Interest_Shortfall; InterestShortfall) { }
//             column(Is_Super_Loan; IsSuperLoan) { }
//             column(Principal_Eligible; PrincipalEligible) { }
//             column(Interest_Eligible; InterestEligible) { }
//             column(Is_Eligible; IsEligible) { }
//             column(Eligibility_Status; EligibilityStatus) { }
//             column(Ineligibility_Reason; IneligibilityReason) { }

//             trigger OnPreDataItem()
//             begin
//                 EntryNo := 0;
//                 FilterString := Loans.GetFilters();
//             end;

//             trigger OnAfterGetRecord()
//             begin
//                 // 1. Exclude Masterpesa / Mobile Loan products if enabled
//                 if ExcludeMasterpesa then
//                     if IsMasterpesaMobileLoan(Loans) then
//                         CurrReport.Skip();

//                 // 2. Must be an active loan with outstanding balance and approved amount
//                 Loans.CalcFields("Total Outstanding Balance", "Outstanding Principal", "Outstanding Interest", "Interest Paid", "Last Pay Date");

//                 if ("Total Outstanding Balance" <= 0) or ("Approved Amount" <= 0) then
//                     CurrReport.Skip();

//                 // 3. Evaluate eligibility
//                 EvaluateLoanEligibility(Loans);

//                 // 4. Filter for eligible only if option selected
//                 if OnlyEligible and (not IsEligible) then
//                     CurrReport.Skip();

//                 // 5. Fetch member contact details
//                 MemberPhone := '';
//                 if MemberRec.Get("Member No.") then begin
//                     MemberPhone := MemberRec."Mobile Phone No.";
//                     if MemberPhone = '' then
//                         MemberPhone := MemberRec."Phone No.";
//                 end;

//                 EntryNo += 1;
//             end;
//         }
//     }

//     requestpage
//     {
//         SaveValues = true;

//         layout
//         {
//             area(content)
//             {
//                 group(Options)
//                 {
//                     Caption = 'Options';
//                     field(OnlyEligibleField; OnlyEligible)
//                     {
//                         ApplicationArea = All;
//                         Caption = 'Show Eligible Loans Only';
//                         ToolTip = 'Specifies whether to only display loans that currently qualify for top-up.';
//                     }
//                     field(ExcludeMasterpesaField; ExcludeMasterpesa)
//                     {
//                         ApplicationArea = All;
//                         Caption = 'Exclude Masterpesa / Mobile Loans';
//                         ToolTip = 'Specifies whether to exclude Masterpesa mobile loan products from the report.';
//                     }
//                 }
//             }
//         }

//         trigger OnInit()
//         begin
//             OnlyEligible := true;
//             ExcludeMasterpesa := true;
//         end;
//     }

//     labels
//     {
//     }

//     trigger OnPreReport()
//     begin
//         Company.Get();
//         Company.CalcFields(Picture);
//     end;

//     var
//         Company: Record "Company Information";
//         MemberRec: Record Members;
//         LoanRepaymentSchedule: Record "Loan Repayment Schedule";
//         LoanTopUpRec: Record "Loan Top Up";
//         ReportTitleLbl: Label 'LOAN TOP UP ELIGIBILITY REPORT';
//         FilterString: Text;
//         MemberPhone: Text[50];
//         EntryNo: Integer;
//         OnlyEligible: Boolean;
//         ExcludeMasterpesa: Boolean;

//         // Eligibility variables
//         PrincipalRepaid: Decimal;
//         MinPrincipalRequired: Decimal;
//         PrincipalRepaidPct: Decimal;
//         PrincipalShortfall: Decimal;
//         TotalInterestPaid: Decimal;
//         TotalExpectedInterest: Decimal;
//         MinInterestRequired: Decimal;
//         InterestPaidPct: Decimal;
//         InterestShortfall: Decimal;
//         IsSuperLoan: Boolean;
//         PrincipalEligible: Boolean;
//         InterestEligible: Boolean;
//         IsEligible: Boolean;
//         EligibilityStatus: Text[30];
//         IneligibilityReason: Text[250];

//     local procedure IsMasterpesaMobileLoan(var LoanRec: Record Loans): Boolean
//     var
//         ProdSetup: Record "Product Setup";
//         ProdIdUpper: Code[20];
//         ProdDescUpper: Text;
//         LoanTypeNameUpper: Text;
//     begin
//         // Check 1: Direct Mobile Loan flag on the loan
//         if LoanRec."Mobile Loan" then
//             exit(true);

//         // Check 2: Product Setup configuration
//         if ProdSetup.Get(LoanRec."Loan Product Type") then begin
//             if ProdSetup."Available on Mobile" then
//                 exit(true);

//             ProdIdUpper := UpperCase(ProdSetup."Product ID");
//             if ProdIdUpper in ['MOBILE'] then
//                 exit(true);

//             ProdDescUpper := UpperCase(ProdSetup.Description);
//             if 
//                (StrPos(ProdDescUpper, 'MOBILE') > 0)
//             then
//                 exit(true);
//         end;

//         // Check 3: Loan Product Type Name on Loan record
//         LoanTypeNameUpper := UpperCase(LoanRec."Loan Product Type Name");
//         if 
//            (StrPos(LoanTypeNameUpper, 'MOBILE') > 0)
//         then
//             exit(true);

//         exit(false);
//     end;

//     local procedure EvaluateLoanEligibility(var LoanRec: Record Loans)
//     begin
//         ClearEligibilityVariables();

//         PrincipalRepaid := LoanRec."Approved Amount" - LoanRec."Outstanding Principal";
//         TotalInterestPaid := LoanRec."Interest Paid" + LoanRec."Prev. Interest Paid";

       

//         if IsSuperLoan then begin
//             // Super Timiza / Super Jijenge criteria:
//             // 1. At least 1/3 principal repaid
//             MinPrincipalRequired := LoanRec."Approved Amount" / 3;
//             if PrincipalRepaid < MinPrincipalRequired then begin
//                 PrincipalShortfall := MinPrincipalRequired - PrincipalRepaid;
//                 PrincipalEligible := false;
//             end else begin
//                 PrincipalShortfall := 0;
//                 PrincipalEligible := true;
//             end;

//             // 2. Full 12-month interest must be paid
//             TotalExpectedInterest := LoanTopUpRec.GetTwelveMonthInterestDue(LoanRec."Loan No.");
//             MinInterestRequired := TotalExpectedInterest;
//             if TotalInterestPaid < MinInterestRequired then begin
//                 InterestShortfall := MinInterestRequired - TotalInterestPaid;
//                 InterestEligible := false;
//             end else begin
//                 InterestShortfall := 0;
//                 InterestEligible := true;
//             end;
//         end else begin
//             // Standard Loan criteria:
//             // 1. At least 50% principal repaid (Outstanding Principal <= Approved Amount / 2)
//             MinPrincipalRequired := LoanRec."Approved Amount" / 2;
//             if LoanRec."Outstanding Principal" > MinPrincipalRequired then begin
//                 PrincipalShortfall := MinPrincipalRequired - PrincipalRepaid;
//                 PrincipalEligible := false;
//             end else begin
//                 PrincipalShortfall := 0;
//                 PrincipalEligible := true;
//             end;

//             // 2. At least 50% interest repaid
//             TotalExpectedInterest := 0;
//             LoanRepaymentSchedule.Reset();
//             LoanRepaymentSchedule.SetRange("Loan No.", LoanRec."Loan No.");
//             if LoanRepaymentSchedule.FindSet() then begin
//                 LoanRepaymentSchedule.CalcSums("Monthly Interest");
//                 TotalExpectedInterest := LoanRepaymentSchedule."Monthly Interest";
//             end;

//             MinInterestRequired := TotalExpectedInterest / 2;
//             if TotalInterestPaid < MinInterestRequired then begin
//                 InterestShortfall := MinInterestRequired - TotalInterestPaid;
//                 InterestEligible := false;
//             end else begin
//                 InterestShortfall := 0;
//                 InterestEligible := true;
//             end;
//         end;

//         if LoanRec."Approved Amount" > 0 then
//             PrincipalRepaidPct := Round((PrincipalRepaid / LoanRec."Approved Amount") * 100, 0.01);

//         if TotalExpectedInterest > 0 then
//             InterestPaidPct := Round((TotalInterestPaid / TotalExpectedInterest) * 100, 0.01);

//         IsEligible := PrincipalEligible and InterestEligible;

//         if IsEligible then
//             EligibilityStatus := 'Eligible'
//         else begin
//             EligibilityStatus := 'Not Eligible';
//             IneligibilityReason := '';
//             if not PrincipalEligible then
//                 IneligibilityReason := StrSubstNo('Principal Shortfall: %1', Format(PrincipalShortfall, 0, '<Precision,2:2><Standard Format,0>'));
//             if not InterestEligible then begin
//                 if IneligibilityReason <> '' then
//                     IneligibilityReason += '; ';
//                 IneligibilityReason += StrSubstNo('Interest Shortfall: %1', Format(InterestShortfall, 0, '<Precision,2:2><Standard Format,0>'));
//             end;
//         end;
//     end;

//     local procedure ClearEligibilityVariables()
//     begin
//         PrincipalRepaid := 0;
//         MinPrincipalRequired := 0;
//         PrincipalRepaidPct := 0;
//         PrincipalShortfall := 0;
//         TotalInterestPaid := 0;
//         TotalExpectedInterest := 0;
//         MinInterestRequired := 0;
//         InterestPaidPct := 0;
//         InterestShortfall := 0;
//         IsSuperLoan := false;
//         PrincipalEligible := false;
//         InterestEligible := false;
//         IsEligible := false;
//         EligibilityStatus := '';
//         IneligibilityReason := '';
//     end;
// }
