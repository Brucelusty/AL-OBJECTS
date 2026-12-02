page 50379 "HR-PayrollModule"

{

    Caption = 'Human Resource', Comment = 'Use same translation as ''Profile Description'' (if applicable)';
    PageType = RoleCenter;

    layout
    {
        area(rolecenter)
        {
            part(Control13; "Common Activities")
            {
                ApplicationArea = RelationshipMgmt;
            }
            part(Control1; "Loan Activities")
            {
                ApplicationArea = RelationshipMgmt;
            }
            part(Control12; "Member Activites")
            {
                ApplicationArea = RelationshipMgmt;
            }
            part(Control56; "User Tasks Activities")
            {
                ApplicationArea = RelationshipMgmt;
            }

            part("Emails"; "Email Activities")
            {
                ApplicationArea = Basic, Suite;
            }
            part(ApprovalsActivities; "Approvals Activities")
            {
                ApplicationArea = RelationshipMgmt;
            }
            part(Control45; "Self Service")
            {
                ApplicationArea = RelationshipMgmt;
            }
            /*part(Control16; "Team Member Activities")
            {
                ApplicationArea = RelationshipMgmt;
            }*/
        }
    }

    actions
    {
        area(reporting)
        {

        }

        area(sections)
        {
            group(Action257)
            {
                Caption = 'Registry';

                group(Membership)
                {
                    Caption = 'Membership';

                    action(Action64)
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Member List';
                        Image = "Order";


                        RunObject = Page "Member List";
                        ToolTip = 'List of all SACCO Members';
                    }
                    action(Action655)
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Member List - Joint';
                        Image = "Order";


                        RunObject = Page "Joint Members";
                        ToolTip = 'List of all SACCO Members';
                    }


                    action(Actin1w65)
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Chamaa List';
                        Image = Quote;


                        RunObject = Page "Chamaa List";
                    }
                    action("Group List")
                    {
                        ApplicationArea = Suite, RelationshipMgmt;
                        Caption = 'Micro Group List';
                        Image = Reminder;


                        RunObject = Page "Group List";
                    }
                    action(Business)
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Business Member List';
                        Image = Quote;


                        RunObject = Page "Business Member List";
                    }


                }

                group("File Management")
                {

                    action(Action699)
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'File Movement List - To Issue/Return';
                        //Caption = 'File Movement List - To Issue/Transfer';
                        Image = Quote;
                        RunObject = Page "File Movement - To Issue";
                    }

                    action(Action799)
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'File Movement List - To Receive';
                        Image = Quote;
                        RunObject = Page "File Movement - To Receive";
                    }
                    action(Action899)
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'File Movement List - Processed';
                        Image = Quote;
                        RunObject = Page "File Movement - Processed";
                    }
                    action(Action399)
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'File Movement Report';
                        Image = Quote;
                        RunObject = Report "File Movement Report";
                    }

                }
            }



            group(Action357)
            {
                Caption = 'Credit';

                group(LoanReports)
                {
                    Caption = 'Reports';

                    action("Loan Register")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Loan Register';
                        Image = "Order";


                        RunObject = Report "Loan Register";
                    }

                    action("Loan Repayment Analysis")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Loan Repayment Analysis';
                        Image = "Order";


                        RunObject = Report "Loan Repayment Analysis";
                    }
                    action("Defaulter Aging")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Defaulter Aging';
                        Image = "Order";


                        RunObject = Report "Loans Defaulter Aging - SACCO";
                    }
                    action("Loan Product Summary")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Loan Product Summary';
                        Image = "Order";


                        RunObject = Report "Loan Product Summary";
                    }
                    action("Loan Product Summ. Comparison")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Loan Product Summ. Comparison';
                        Image = "Order";


                        RunObject = Report "Loan Product Summ. Comparison";
                    }
                    action("Loan Portfolio Summary")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Loan Portfolio Summary';
                        Image = "Order";


                        RunObject = Report "Loan Portfolio Summary";
                    }
                    action("Gross Loans Disbursed")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = "Order";


                        RunObject = Report "Gross Loans Disbursed";
                    }
                    action("Graphical Gross Loans Disbursed")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = "Order";


                        RunObject = Report "Gross Loans Disbursed - G";
                    }
                    action("Net Loans Disbursed")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = "Order";


                        RunObject = Report "Net Loans Disbursed";
                    }
                    action("Product Variance Analysis-Annual")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = "Order";
                        RunObject = Report "Gross Loan Portfolio";
                    }
                    action("Summary Loan Ageing")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = "Order";
                        RunObject = Report "Summary Loan Ageing";
                    }
                    action("Debt Collection")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = "Order";
                        RunObject = Report "Debt Collection";
                    }
                    action("Debt Collector Allocation")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = "Order";
                        RunObject = Report "Debt Collector Allocation";
                    }
                    action("Prod Defaulter Aging")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Prod Defaulter Aging';
                        Image = "Order";
                        Visible = false;
                        RunObject = Report "Prod Defaulter Aging -report";
                    }
                    action("Emp Defaulter Aging")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Emp Defaulter Aging';
                        Image = "Order";
                        Visible = false;


                        RunObject = Report "Emp Defaulter Aging -report";
                    }

                }
            }

            group(Action457)
            {
                Caption = 'Savings';

                group(Accounts)
                {
                    Caption = 'Member Accounts';

                    action(MAccounts)
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Accounts List';
                        Image = CustomerContact;


                        RunObject = Page "Member Accounts List";
                    }
                }


            }

            group(AdvancedHR)
            {
                Caption = 'Advanced HR';
                group("Jobs Management")
                {

                    action("HR Jobs")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Jobs List";
                    }
                    action("HR Job Qualifications")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Job Qualifications";
                    }
                    action("HR Job Requirements")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Job Requirements";
                    }
                    action("HR Responsibilities")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Job Responsibilities";
                    }
                }
                group("Employee Recruitment")
                {

                    action("Employee Requisitions")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Employee Requisitions List";
                    }
                    action("Job Applications")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Job Applications List";
                    }
                    action("Shortlisting")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Shortlisting List";
                    }
                    action("Applicants Qualified")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Job Applicants Qualified L";
                    }
                    action("Applicants Unqualified")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Job Applicants Qualified Ca";
                    }

                    action("Successful Job Applicants")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR  App Qualified Applicants";
                    }
                    action("Job Applicants Uploaded")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Job Applicants Uploaded";
                    }
                    action("Employee Requisitions Approved")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Employee Requisitions List";
                    }
                }


                group("Training Management")
                {

                    action("Training Needs")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Training Needs List";
                    }
                    action("Training Applications")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Training Application List";
                    }
                    action("Approved Training Applications")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Training App List -Approved";
                    }
                    action("Training Feedback")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Training Feedback";
                    }
                }

                group("HR Transport Management")
                {
                    action("HR Vehicle List")
                    {
                        ApplicationArea = RelationshipMgmt;
                        RunObject = Page "HR Vehicle List";
                    }
                    action("HR Transport Application List")
                    {
                        ApplicationArea = RelationshipMgmt;
                        RunObject = Page "HR Trasport Application List";
                    }


                }
                group("HR Fuel Requisition")
                {
                    action(FuelRequisition)
                    {
                        ApplicationArea = RelationshipMgmt;
                        RunObject = page "Fuel Requisition List";
                    }


                }


                group("Company Activites")
                {

                    action("Company Activities/Welfare")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Company Activities List";
                    }
                    action("Closed Company Activites")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Company Activities List Clo";
                    }
                }

                group("Medical Schemes Management")
                {

                    action("Medical Schemes")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Medical Schemes List";
                    }
                    action("Medical Scheme Members")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Medical Scheme Members List";
                    }
                    action("Medical Claims")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Medical Claims List";
                    }
                }

                group("Performance Management")
                {

                    action("360 Appraisals List - Appraisee")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR 360 Appraisals List";
                    }
                    action("360 Appraisals List - Supervisor")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR 360 Appraisals List";
                    }
                    action("360 Appraisals List - Evaluation")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR 360 Appraisals List - EV";
                    }
                    action("Approve Appraisals")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Approve Appraisals List";
                    }
                    /*
                    action("BSC Targets")
                    {
                        ApplicationArea = RelationshipMgmt;
                        
                        
                        RunObject = Page "HR BSC List Targets";
                    }
                    action("BSC Targets Supervisor")
                    {
                        ApplicationArea = RelationshipMgmt;
                        
                        
                        RunObject = Page "HR BSC List Targets-Supervisor";
                    }

                    action("BSC Qaurter 1")
                    {
                        ApplicationArea = RelationshipMgmt;
                        
                        
                        RunObject = Page "HR BSC List Qaurter 1";
                    }
                    action("BSC Review")
                    {
                        ApplicationArea = RelationshipMgmt;
                        
                        
                        RunObject = Page "HR BSC List Review";
                    }
                    action("BSC Qaurter 3")
                    {
                        ApplicationArea = RelationshipMgmt;
                        
                        
                        RunObject = Page "HR BSC List Qaurter 3";
                    }
                    action("BSC Targets Approved")
                    {
                        ApplicationArea = RelationshipMgmt;
                        
                        
                        RunObject = Page "HR BSC List Targets-Approved";
                    }
                    action("BSC End Year")
                    {
                        ApplicationArea = RelationshipMgmt;
                        
                        
                        RunObject = Page "HR BSC List End Year";
                    }
                    action("BSC Closed")
                    {
                        ApplicationArea = RelationshipMgmt;
                        
                        
                        RunObject = Page "HR BSC List Closed";
                    }
                    action("Appraissal Appeal")
                    {
                        ApplicationArea = RelationshipMgmt;
                        
                        
                        RunObject = Page "HR Appraissal Appeal";
                    }
                    action("Appraisal Period Setup")
                    {
                        ApplicationArea = RelationshipMgmt;
                        
                        
                        RunObject = Page "HR Appraisal Period Setup";
                    }
                      */
                }

                group("Disciplinary Management")
                {


                    action("Disciplinary Cases")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Disciplinary Cases List";
                    }

                    action("Closed Disciplinary Cases")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Disciplinary Cases ListClsd";
                    }
                    /* action("Disciplinary Actions List")
                     {
                         ApplicationArea = RelationshipMgmt;


                         //RunObject = Page "HR Disciplinary Cases List N";
                     }
                     action("Disciplinary WIthdrawal")
                     {
                         ApplicationArea = RelationshipMgmt;


                         //RunObject = Page hr dis;
                     }
                     action("Disciplinary Appeal")
                     {
                         ApplicationArea = RelationshipMgmt;


                         //RunObject = Page Appeal;
                     }*/
                    action("Employee Grievance")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Employee Grievance List";
                    }
                }


                group("Asset Transfers")
                {

                    action("Asset Transfer")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Asset Transfer List";
                    }
                    action("Effected Asset Transfer")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR EffectedAsset Transfer List";
                    }
                }

                group("Employee Transfers")
                {

                    action("Employee Transfer")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Employee Transfer Card";
                    }
                    action("Effected Employee Transfer")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Employee Transfer List Effe";
                    }
                }

                group("Overtime Management")
                {

                    action("Overtime List")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Overtime List";
                    }
                    action("Overtime List - Converted")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Overtime List - Converted";
                    }
                    action("Convert To Payroll")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Report "Convert Overtime To Payroll";
                    }
                    action("Overtime Rates")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Overtime Rates List";
                    }
                }
                group("Employee Exit")
                {

                    action("Exit Interview List")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "HR Exit Interview list";
                    }
                    action("Closed Exit Interview List")
                    {
                        ApplicationArea = RelationshipMgmt;


                        RunObject = Page "Closed HR Exit Interview list";
                    }
                }


            }


            group(Action13)
            {
                Caption = 'HR & Payroll';

                group(EmployeeManagement)
                {
                    Caption = 'Employee Management';

                    action("Employee List")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Employee List';
                        Image = CustomerContact;


                        RunObject = Page "Employee List";
                    }
                    action("Employee List - Contract")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Employee List - Contract';


                        RunObject = Page "Employee List - Contract";
                    }
                    action("Employee List - Interns")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Employee List - Interns';


                        RunObject = Page "Employee List - Interns";
                    }


                }

                group(HRPayrollSetups)
                {
                    Caption = 'HR & PayrollSetups';

                    action(HRSetups)
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = '***** HR Setups *****';
                        Image = CustomerContact;


                    }
                    action("Human Resources Setup")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Human Resources Setup';


                        RunObject = Page "Human Resources Setup";
                    }
                    action("HR Advanced Setup")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'HR Advanced Setup';


                        RunObject = Page "HR Advanced Setup";
                    }
                    action("HR Setup")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'HR General Setup';


                        RunObject = Page "HR Setup";
                    }
                    action("HR Leave Types")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'HR Leave Types';


                        RunObject = Page "HR Leave Types";
                    }
                    action("HR Leave Jnl. Template List")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'HR Leave Jnl. Template List';


                        RunObject = Page "HR Leave Jnl. Template List";
                    }
                    action("HR Leave Batches")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'HR Leave Batches';


                        RunObject = Page "HR Leave Batches";
                    }
                    action("HR Leave Journal Lines")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'HR Leave Journal Lines';


                        RunObject = Page "HR Leave Journal Lines";
                    }
                    action("HR Leave Calendsr.")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'HR Leave Calendar.';


                        RunObject = Page "HR Leave Calendsr.";
                    }


                    action(PayrollSetups)
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = '***** Payroll Setups *****';
                        Image = CustomerContact;


                    }
                    action("Payroll Posting Group.")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Payroll Posting Group';


                        RunObject = Page "Payroll Posting Group.";
                    }
                    action("Payroll Codes List.")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Payroll Codes List';


                        RunObject = Page "Payroll Codes List.";
                    }
                    action("Payroll Rates.")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Payroll Rates.';


                        RunObject = Page "Payroll Rates.";
                    }
                    action("PAYE Setup.")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'PAYE Setup.';


                        RunObject = Page "PAYE Setup.";
                    }
                    action("SetNHIF Setupup")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'NHIF Setup';


                        RunObject = Page "NHIF Setup";
                    }
                    action("NSSF Setup")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'NSSF Setup';


                        RunObject = Page "NSSF Setup";
                    }

                }

                group(LeaveManagement)
                {
                    Caption = 'Leave Management';

                    action("HR Leave Applications List")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'HR Leave Applications List';
                        Image = CustomerContact;


                        RunObject = Page "HR Leave Applications List";
                    }
                    action("HR Leave App. - Pending")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'HR Leave App. - Pending';


                        RunObject = Page "HR Leave App. - Pending";
                    }
                    action("HR Leave App. - Approved")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'HR Leave App. - Approved';


                        RunObject = Page "HR Leave App. - Approved";
                    }
                    action("HR Leave Statement")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'HR Leave Statement';


                        RunObject = Report "HR Leave Statement";
                    }
                    action("HR Leave Planner")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Leave Planner List';
                        RunObject = Page "HR Leave Planner List";
                    }

                    action("HR Leave Schedule")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'HR Leave Schedule';
                        RunObject = Report "HR Leave Schedule";
                    }

                }

                group(HReports)
                {
                    Caption = 'HR Reports';

                    action("HR Employee List")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'HR Employee List';
                        Image = "Order";
                        RunObject = Report "HR Employee List";
                    }

                    action("HRLeave Application List")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Leave Applications List';
                        Image = "Order";


                        RunObject = Report "HR Leave Application List";
                    }
                    action("HR Leave Summary")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Leave Summary';
                        Image = "Order";


                        RunObject = Report "HR Leave Summary";
                    }
                    action("HR Leave Balances")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'HR Leave Balances';
                        Image = "Order";


                        RunObject = Report "HR Leave Balances";
                    }
                    action("Leave Planner Report")
                    {
                        ApplicationArea = relationshipmgmt;
                        RunObject = report "Leave Planner Report";
                    }
                    action("Timesheet Report")
                    {
                        ApplicationArea = RelationshipMgmt;
                        image = Timesheet;
                        Caption = 'HR Timesheet Report';

                        RunObject = report "Timesheets Report";
                    }

                }

                group(Payroll)
                {
                    Caption = 'Payroll';

                    action("Staff Payroll List.")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Staff Payroll List.';
                        Image = "Order";


                        RunObject = Page "Staff Payroll List.";
                    }
                    action("Payroll Periods.")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Payroll Periods.';
                        Image = "Order";


                        RunObject = Page "Payroll Periods.";
                    }

                    action("Payroll Periods Transaction")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Payroll Period Transaction';
                        Image = "Order";


                        RunObject = page "Payroll Period transactions.";
                    }
                    action("Payroll Journal Trasnfer")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Payroll Journal Trasnfer';
                        Image = "Order";


                        RunObject = Report "Payroll Journal Trasnfer";
                    }



                }

                group(PayrollReports)
                {
                    Caption = 'Payroll Reports';

                    action("Payroll Codes Report")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Payroll Codes Report';
                        Image = "Order";
                        Visible = false;


                        RunObject = Report "Payroll Codes Report";
                    }
                    action("P9 Report")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'P9 Report';
                        Image = "Order";


                        RunObject = Report "P9 Report";
                    }
                    action("Payroll Summary Report")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Payroll Summary Report - Allowance';
                        Image = "Order";
                        Visible = false;


                        RunObject = Report "Payroll Summary Report";
                    }
                    action("Payroll Summary Report Deductions")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Payroll Summary Report - Deductions';
                        Image = "Order";
                        Visible = false;


                        RunObject = Report "Payroll Summary - Ded Report";
                    }
                    action("P9 Report - Board")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'P9 Report - Board';
                        Image = "Order";


                        RunObject = Report "P9 Report - Board";
                    }
                    action("Payroll Net Pay Report")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Caption = 'Payroll Net Pay Report';
                        Image = "Order";


                        RunObject = Report "Payroll Net Pay Report";
                    }
                    action("NITA Report")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = "Order";
                        RunObject = Report "NITA Report";
                    }
                    action(NSSF)
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = "Order";
                        RunObject = Report prNSSF;
                    }
                    action(NHIF)
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = "Order";
                        RunObject = Report prNHIF;
                    }
                    action("A Third Rule")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = "Order";
                        RunObject = Report "A Third Rule";
                    }
                    action("Earnings Listing")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = "Order";
                        RunObject = Report "Earnings Listing -List";
                    }
                    action("Deductions Listing")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = "Order";
                        RunObject = Report "Deductions Listing-List";
                    }
                    action("Paye Schedule")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = "Order";
                        RunObject = Report "prPaye Schedule";
                    }
                    action("Pension Contributions")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = "Order";
                        RunObject = Report "prStaff Pension Contrib";
                    }
                    action("Transactions Listing")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = "Order";
                        RunObject = Report prAllowances_Deductions;
                    }
                    action(P10A)
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = "Order";
                        RunObject = Report P10A;
                    }

                }


            }


            group(Action4)
            {
                Caption = 'Management';

                group(ManReports)
                {
                    Caption = 'Management Reports';

                    action("Account Application Summary")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = Report;


                        RunObject = Report "Account Application Summary";
                    }

                    action("Bank Branch Transactions")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = Report;


                        RunObject = Report "Bank Branch Transactions";
                    }

                    action("Cashier Branch Summary")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = Report;


                        RunObject = Report "Cashier Branch Summary";
                    }

                    action("Credit PAR Report")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = Report;


                        RunObject = Report "Credit PAR Report";
                    }

                    action("Exposure Report")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = Report;


                        RunObject = Report "Exposure Report";
                    }

                    action("Interest Accrual Report")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = Report;


                        RunObject = Report "Interest Accrual Report";
                    }

                    action("Loan Daily Report - Detailed")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = Report;


                        RunObject = Report "Loan Daily Report - Detailed";
                    }

                    action("Loan Daily Transactions")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = Report;


                        RunObject = Report "Loan Daily Transactions";
                    }

                    action("Loan Topup Report")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = Report;


                        RunObject = Report "Loan Topup Report";
                    }

                    action("Loans Repaid Via Payout")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = Report;


                        RunObject = Report "Loans Repaid Via Income";
                    }

                    action("Product Activity Variance")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = Report;


                        RunObject = Report "Product Activity Variance";
                    }

                    action("Top Performers Report")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = Report;


                        RunObject = Report "Top Performers Report";
                    }

                    action("Treasury Daily Report")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = Report;


                        RunObject = Report "Treasury Daily Report";
                    }

                    action("User profiling Report")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = Report;


                        RunObject = Report "User profiling Report";
                    }

                    action("Dashboard")
                    {
                        ApplicationArea = RelationshipMgmt;
                        Image = PayrollStatistics;


                        RunObject = Page "Dashboard.";
                    }


                }
            }

            group(SetupAndExtensions)
            {
                Caption = 'Setup & Extensions';
                Image = Setup;
                ToolTip = 'Overview and change system and application settings, and manage extensions and services';
                Visible = false;
                ObsoleteState = Pending;
                ObsoleteReason = 'The new common entry points to all Settings is introduced in the app bar''s cogwheel menu (aligned with the Office apps).';
                ObsoleteTag = '18.0';
                action("Assisted Setup")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Assisted Setup';
                    Image = QuestionaireSetup;
                    RunObject = Page "Assisted Setup";
                    ToolTip = 'Set up core functionality such as sales tax, sending documents as email, and approval workflow by running through a few pages that guide you through the information.';
                    ObsoleteState = Pending;
                    ObsoleteReason = 'The new common entry points to all Settings is introduced in the app bar''s cogwheel menu (aligned with the Office apps).';
                    ObsoleteTag = '18.0';
                }
                action("Manual Setup")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Manual Setup';
                    RunObject = Page "Manual Setup";
                    ToolTip = 'Define your company policies for business departments and for general activities by filling setup windows manually.';
                    ObsoleteState = Pending;
                    ObsoleteReason = 'The new common entry points to all Settings is introduced in the app bar''s cogwheel menu (aligned with the Office apps).';
                    ObsoleteTag = '18.0';
                }
                action("Service Connections")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Service Connections';
                    Image = ServiceTasks;
                    RunObject = Page "Service Connections";
                    ToolTip = 'Enable and configure external services, such as exchange rate updates, Microsoft Social Engagement, and electronic bank integration.';
                    ObsoleteState = Pending;
                    ObsoleteReason = 'The new common entry points to all Settings is introduced in the app bar''s cogwheel menu (aligned with the Office apps).';
                    ObsoleteTag = '18.0';
                }
                action(Extensions)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Extensions';
                    Image = NonStockItemSetup;
                    RunObject = Page "Extension Management";
                    ToolTip = 'Install Extensions for greater functionality of the system.';
                    ObsoleteState = Pending;
                    ObsoleteReason = 'The new common entry points to all Settings is introduced in the app bar''s cogwheel menu (aligned with the Office apps).';
                    ObsoleteTag = '18.0';
                }
                action(Workflows)
                {
                    ApplicationArea = Suite;
                    Caption = 'Workflows';


                    RunObject = Page Workflows;
                    ToolTip = 'Set up or enable workflows that connect business-process tasks performed by different users. System tasks, such as automatic posting, can be included as steps in workflows, preceded or followed by user tasks. Requesting and granting approval to create new records are typical workflow steps.';
                    ObsoleteState = Pending;
                    ObsoleteReason = 'The new common entry points to all Settings is introduced in the app bar''s cogwheel menu (aligned with the Office apps).';
                    ObsoleteTag = '18.0';
                }
            }

        }

        area(processing)
        {







        }


    }


}
