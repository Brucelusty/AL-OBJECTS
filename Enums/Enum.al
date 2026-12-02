enum 50000 "Marital Status Enum"
{
    Extensible = true;

    value(0; "")
    {
    }
    value(1; Single)
    {
    }
    value(2; Married)
    {
    }
    value(3; Divorced)
    {
    }
    value(4; Widowed)
    {
    }
}
enum 50028 "Employment Type Enum"
{
    value(1; "Employed") { }
    value(2; "Self-Employed") { }
    value(3; "Student") { }
    value(4; "Retired") { }
}
enum 50001 "Member Status Enum"
{
    Extensible = true;
    value(0; " ")
    {
    }
    value(1; Active)
    {
    }
    value(2; Dormant)
    {
    }
    value(3; "Withdrawal Application")
    {
    }
    value(4; Withdrawn)
    {
    }
    value(5; Deceased)
    {
    }
    value(6; "Closed")
    {

    }
    value(7; "Inactive")
    {

    }
}
enum 50002 "New Member Type Enum"
{
    Extensible = true;

    value(0; Person)
    {
    }
    value(1; Joint)
    {
    }
    value(2; Group)
    {
    }
    value(3; Institution)
    {
    }
}
enum 50003 "Next Of Kin Relationship Enum"
{
    Extensible = true;

    value(0; "")
    {
    }
    value(1; Father)
    {
    }
    value(2; Mother)
    {

    }
    value(3; Brother)
    {

    }
    value(4; Sister)
    {
    }
    value(5; Uncle)
    {
    }
    value(6; Aunt)
    {
    }
    value(7; Cousin)
    {
    }
    value(8; "Grand Father")
    {
    }
    value(9; "Grand Mother")
    {
    }
    value(10; Relative)
    {
    }
    value(11; Other)
    {
    }
}
enum 50004 "Credit Status Enum"
{
    value(0; "") { }
    value(1; Active) { }
    value(2; Defaulter) { }
    value(3; "Cleared") { }

}
enum 50005 "Recruited By Type"
{
    value(0; "") { }
    value(1; Walkins) { }
    value(2; Member) { }
    value(3; Staff) { }
    value(4; Marketer) { }
}
//' ',Active,Retired,Resigned,Dismissed,Suspended 
enum 50006 "Job Status Enum"
{
    Extensible = true;

    value(0; "") { }
    value(1; Active) { }
    value(2; Retired) { }
    value(3; Resigned) { }
    value(4; Dismissed) { }
    value(5; Suspended) { }
}
enum 50007 "Member Category Enum"
{
    Extensible = true;
    value(0; Member) { }
    value(1; Staff) { }
    value(2; Board) { }
}
enum 50008 "Approval Status Enum"
{
    value(0; Open) { }
    value(1; Pending) { }
    value(2; Approved) { }
    value(3; Rejected) { }
}
enum 50009 "Product Category Enum"
{
    Extensible = true;

    value(0; " ") { }
    value(1; "Registration Fee") { }
    value(2; "Share Capital") { }
    value(3; "Deposit Contribution") { }
    value(4; "Benevolent Fund") { }
    value(5; "Fixed Deposit") { }
    value(6; "Dividend Account") { }
    value(7; "Junior Savings") { }
    value(8; "Holiday Savings") { }
    value(9; "Micro Member Deposit") { }
    value(10; "Micro Group Deposit") { }
    value(11; "Ordinary Savings") { }

}
enum 50010 "Account Status Enum"
{
    Extensible = true;

    value(0; Active) { }
    value(1; Dormant) { }

    value(2; Closed) { }
    value(3; Frozen) { }
    value(4; Deceased) { }
    value(5; Inactive) { }
}
enum 50020 "HR Lookup Values Enum"
{
    Extensible = true;

    value(0; "") { }
    value(1; Religion) { }
    value(2; Language) { }
    value(3; "Contract Type") { }
    value(4; "Qualification Type") { }
    value(5; Grade) { }
    value(6; Tribe) { }
    value(7; "Training Cost Item") { }
    value(8; Institution) { }
    value(9; "Appraisal Type") { }
    value(10; "Appraisal Period") { }
    value(11; Urgency) { }
    value(12; Succession) { }
    value(13; Security) { }
    value(14; "Disciplinary Case Rating") { }
    value(15; "Disciplinary Case") { }
    value(16; "Disciplinary Action") { }
    value(17; "Next of Kin") { }
    value(18; Country) { }
    value(19; "Checklist Item") { }
    value(20; "Appraisal Sub Category") { }
    value(21; "Appraisal Group Item") { }
    value(22; "Transport Type") { }
    value(23; "Grievance Cause") { }
    value(24; "Grievance Outcome") { }
    value(25; "Appraiser Recom") { }
    value(26; "Job Group") { }
    value(27; "Ethnic Origin") { }
    value(28; "Interview Areas") { }
    value(29; Competency) { }
    value(30; "Appraisal Pillar") { }
    value(31; "Appraisal Core Values") { }
    value(32; "Performance Rating Scale") { }

}
enumextension 50001 GenJournalLineAccountType extends "Gen. Journal Account Type"
{
    value(50000; Savings)
    {
    }
    value(50001; Credit)
    {
    }
}
enumextension 50002 GenJournalLineSourceType extends "Gen. Journal Source Type"
{
    value(50000; Savings)
    {
    }
    value(50001; Credit)
    {
    }
}
enum 50013 "Transaction Type Enum"
{
    Extensible = true;


    value(50000; " ") { }
    value(50001; "Loan Disbursement") { }
    value(50002; "Principal Repayment") { }
    value(50003; "Interest Due") { }
    value(50004; "Interest Paid") { }
    value(50005; "Appraisal Due") { }
    value(50006; "Appraisal Paid") { }
    value(50007; "Penalty Due") { }
    value(50008; "Penalty Paid") { }
    value(50009; "Partial Disbursement") { }
    value(50010; "Insurance Due") { }
    value(50011; "Insurance Paid") { }

}
enum 50014 "SMS Source Enum"
{
    Extensible = true;
    value(50001; "New Member") { }
    value(50002; "New Account") { }
    value(50003; "Loan Approval") { }
    value(50004; "Deposit Confirmation") { }
    value(50005; "Cash Withdrawal Confirm") { }
    value(50006; "Loan Application") { }
    value(50007; "Loan Appraisal") { }
    value(50008; "Loan Guarantors") { }
    value(50009; "Loan Rejected") { }
    value(50010; "Loan Posted") { }
    value(50011; "Loan defaulted") { }
    value(50012; "Salary Processing") { }
    value(50013; "Teller Cash Deposit") { }
    value(50014; "Teller Cash Withdrawal") { }
    value(50015; "Teller Cheque Deposit") { }
    value(50016; "Fixed Deposit Maturity") { }
    value(50017; "InterAccount Transfer") { }
    value(50018; "Account Status") { }
    value(50019; "Status Order") { }
    value(50020; "EFT Effected") { }
    value(50021; "ATM Application Failed") { }
    value(50022; "ATM Collection") { }
    value(50023; MBanking) { }
    value(50024; "Member Changes") { }
    value(50025; "Cashier Below Limit") { }
    value(50026; "Cashier Above Limit") { }
    value(50027; "Chq Book") { }
    value(50028; "Bankers Cheque") { }
    value(50029; "Teller Cheque Transfer") { }
    value(50030; "Defaulter Loan Issued") { }
    value(50031; Bonus) { }
    value(50032; Bulk) { }
    value(50033; "Standing Order") { }
    value(50034; "Loan Bill Due") { }
    value(50035; "POS Deposit") { }
    value(50036; "Mini Bonus") { }
    value(50037; "Leave Application") { }
    value(50038; "Loan Witness") { }
    value(50039; PV) { }
    value(50040; PIN) { }
    value(50041; "Loan Reminder") { }
    value(50042; "Account Dormancy") { }
    value(50043; "Sky Agency") { }
    value(50044; "Spotcash Agency") { }
    value(50045; Dividends) { }
    value(50046; AGM) { }
    value(50047; Birthday) { }
    value(50048; "Loan Payment") { }
    value(50049; "Loan Clearance") { }
    value(50050; "Loan Top-Up Eligible") { }
    value(50051; "Collateral Discharge") { }
}
enumextension 50006 "Workflow Approval Limit Type" extends "Workflow Approval Limit Type"
{

    value(50002; "Tiered Limits") { }
}
enumextension 50003 "Approval Document Type Ext" extends "Approval Document Type"
{
    value(50000; "Tracker") { }
    value(50001; "Member Application") { }
    value(50002; "Loan Application") { }
    value(50003; "Savings Application") { }
    value(50004; FDR) { }
    value(50005; "Def. Recovery") { }
    value(50006; "Loan Changes") { }
    value(50007; "Guarantor Sub.") { }
    value(50008; "Member Exit") { }
    value(50009; "Member Exit Notice") { }
    value(50010; "Member Changes") { }
    value(50011; STO) { }
    value(50012; "Cheque Book App") { }
    value(50013; "Account Transfer") { }
    value(50014; "Teller Transaction") { }
    value(50015; "Micro Transaction") { }
    value(50016; PV) { }
    value(50017; "Petty Cash") { }
    value(50018; "Collateral Register") { }
    value(50019; "Collateral Return") { }
    value(50020; "CheckOff") { }
    value(50022; Overdraft) { }
    value(50023; Imprest) { }
    value(50024; "Imprest Surrender") { }
    value(50025; Teller) { }
    value(50026; "Mbanking Application") { }
    value(50027; Leave) { }
    value(50028; "Loan Batch") { }
    value(50029; "HR Jobs") { }
    value(50030; "HR Job Requisition") { }
    value(50031; "Purchase Requisition") { }
    value(50050; "Bankers Cheque Application") { }

}
enumextension 50004 "Workflow Appr Limit Type Ext" extends "Workflow Approver Limit Type"
{
    value(50001; "Self Approver") { }
}
enumextension 50005 "Purchase Document Ext" extends "Purchase Document Type"
{
    value(50001; "Purchase Requisition") { }
    value(50002; "Fuel Requisition") { }
}
Enum 50017 "Creditor Type Enum"
{
    value(50001; " ") { }
    value(50002; "Supplier") { }
    value(50003; "FOSA") { }
}
Enum 50018 "Repay Mode Enum"
{
    Caption = 'Loan Repayment Points';

    value(50001; " ") { }
    value(50002; "Salary") { }
    value(50003; "Milk") { }
    value(50004; "Tea") { }
    value(50005; "Staff Salary") { }
    value(50006; "Business") { Caption = 'Date Based'; }
    value(50007; "Check Off") { }
    value(50008; "Dividends") { }
    value(50009; "Internal Standing Order") { }
    value(50010; "External Standing Order") { }
    value(50011; "Pension") { }
    value(50012; "Bonus") { }
    value(50013; "Mini-Bonus") { }
    value(50014; Allowance) { }
    value(50015; Cash) { }
    value(50016; Property) { }
    Value(50017; "Personal Funds") { }
    value(50018; "Direct Debits") { }
    Value(50019; "M-Pesa") { }
    Value(50020; "Bank STO") { }

}
Enum 50019 "How Did You Know About Us Enum"
{
    value(50001; " ") { }
    value(50002; "Newspapaer") { }
    value(50003; "Radio") { }
    value(50004; "Television") { }
    value(50005; "Advert") { }
    value(50006; "Website") { }
    value(50007; "Facebook") { }
    value(50008; "Tweeter") { }
    value(50009; "Another member") { }
    value(50010; "Sales Representative") { }
    value(50011; "Staff") { }
    value(50012; "Others") { }
}
Enum 50021 "Beneficiary Enum"
{
    value(50001; " ") { }
    value(50002; "Member") { }
    value(50003; "Spouse") { }
    value(50004; "Children") { }
    value(50005; "Other Beneficiary") { }
}
Enum 50023 "Employer Type"
{
    value(50001; " ") { }
    value(50003; Checkoff) { }
    value(50005; Salary) { }
    value(50008; "Staff Advance") { }
    value(50009; Imprest) { }
}
Enum 50024 "BBF Claim Type"
{
    value(50001; " ") { }
    value(50003; Death) { }
    value(50005; "Medical Claim") { }
}
Enum 50025 "Transaction Channel"
{
    value(50001; " ") { }
    value(50003; Mobile) { }
    value(50005; ATM) { }
    value(50007; USSD) { }
    value(50009; Teller) { }
    value(50010; "Account Transfer") { }
    value(50011; "Portal") { }
}
Enum 50026 "Commission Type"
{
    value(50001; "Walk In") { }
    value(50002; Marketer) { }
    value(50003; Staff) { }
    value(50004; "Board Member") { }
    value(50005; Member) { }
    value(50010; Website) { }


}
Enum 50027 "Product Sub. Type"
{
    value(50001; "Purchase of Land") { }
    value(50002; "House Purchase") { }
    value(50003; "Construction Loan") { }
    value(50004; "Commercial Housing") { }
    value(50005; "Incremental Housing") { }
}
