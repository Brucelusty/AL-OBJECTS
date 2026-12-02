
Report 50124 "HR Leave Statement"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/HR Leave Statement.rdlc';
    UsageCategory = ReportsandAnalysis;

    dataset
    {
        dataitem(Employee; Employee)
        {
            RequestFilterFields = "No.", "Leave Type Filter";
            CalcFields = CurrYearStart, CurrYearEnd;
            column(ReportForNavId_6075; 6075)
            {
            }
            column(AllocatedDays; "Allocated Days")
            {
            }
            column(TotalTaken; "Total Taken")
            {
            }
            column(ReImbursedDays; "Re-Imbursed Days")
            {
            }
            column(TotalLeaveDays; "Total Leave Days")
            {
            }
            column(EarnedDays; "Earned Days")
            {
            }
            column(LeaveBalance; "Leave Balance")
            {
            }
            column(FORMAT_TODAY_0_4_; Format(Today, 0, 4))
            {
            }
            column(COMPANYNAME; COMPANYNAME)
            {
            }
            column(CurrReport_PAGENO; 0)
            {
            }
            column(UserId; "User ID")
            {
            }
            column(CI_Picture; CI.Picture)
            {
            }
            column(CI_City; CI.City)
            {
            }
            column(CI__Address_2______CI__Post_Code_; CI."Address 2" + ' ' + CI."Post Code")
            {
            }
            column(CI_Address; CI.Address)
            {
            }
            column(HR_Employees__No__; "No.")
            {
            }
            column(HR_Employees__FullName; "First Name" + ' ' + "Middle Name")
            {
            }
            column(HR_Employees__HR_Employees___Leave_Balance_mployee; LeaveBalance)
            {
            }
            column(EmployeeCaption; EmployeeCaptionLbl)
            {
            }
            column(CurrReport_PAGENOCaption; CurrReport_PAGENOCaptionLbl)
            {
            }
            column(Employee_Leave_StatementCaption; Employee_Leave_StatementCaptionLbl)
            {
            }
            column(P_O__BoxCaption; P_O__BoxCaptionLbl)
            {
            }
            column(HR_Employees__No__Caption; FieldCaption("No."))
            {
            }
            column(NameCaption; NameCaptionLbl)
            {
            }
            column(Leave_BalanceCaption; Leave_BalanceCaptionLbl)
            {
            }
            column(Day_s_Caption; Day_s_CaptionLbl)
            {
            }
            column(No; No)
            {
            }
            column(Employee_No; "No.")
            {
            }
            column(Name; "First Name" + ' ' + "Middle Name")
            {
            }
            column(Balance; LeaveBalance)
            {
            }
            dataitem("HR Leave Ledger Entries."; "HR Leave Ledger Entries.")
            {
                DataItemLink = "Staff No." = field("No."), "Leave Type" = field("Leave Type Filter");
                DataItemTableView = sorting("Posting Date", "Leave Entry Type", "Staff No.") where(Reversed = const(false));

                column(ReportForNavId_4961; 4961)
                {
                }
                column(HR_Leave_Ledger_Entries__Leave_Period_; "Leave Calendar Code")
                {
                }
                column(HR_Leave_Ledger_Entries__Leave_Entry_Type_; "Leave Entry Type")
                {
                }
                column(HR_Leave_Ledger_Entries__Leave_Type_; "Leave Type")
                {
                }
                column(HR_Leave_Ledger_Entries__No__of_days_; "No. of days")
                {
                }
                column(HR_Leave_Ledger_Entries__Leave_Posting_Description_; "Leave Posting Description")
                {
                }
                column(HR_Leave_Ledger_Entries__Posting_Date_; "Posting Date")
                {
                }
                column(HR_Leave_Ledger_Entries__Leave_Entry_Type_Caption; FieldCaption("Leave Entry Type"))
                {
                }
                column(HR_Leave_Ledger_Entries__Leave_Type_Caption; FieldCaption("Leave Type"))
                {
                }
                column(HR_Leave_Ledger_Entries__No__of_days_Caption; FieldCaption("No. of days"))
                {
                }
                column(HR_Leave_Ledger_Entries__Leave_Posting_Description_Caption; FieldCaption("Leave Posting Description"))
                {
                }
                column(HR_Leave_Ledger_Entries__Posting_Date_Caption; FieldCaption("Posting Date"))
                {
                }
                column(HR_Leave_Ledger_Entries__Leave_Period_Caption; FieldCaption("Leave Calendar Code"))
                {
                }
                column(HR_Leave_Ledger_Entries_Entry_No_; "Entry No.")
                {
                }
                column(HR_Leave_Ledger_Entries_Staff_No_; "Staff No.")
                {
                }

                trigger OnAfterGetRecord()
                begin
                    No := No + 1;
                    LeaveBalance += "No. of days";
                end;

                trigger OnPreDataItem()
                begin
                    "HR Leave Ledger Entries.".SetRange("Posting Date", Employee.CurrYearStart, Employee.CurrYearEnd);
                    //"HR Leave Ledger Entries".SETFILTER("HR Leave Ledger Entries"."Leave Type",
                    //"HR-Employee".GETFILTER("HR-Employee"."Leave Type Filter"));
                end;
            }

            trigger OnAfterGetRecord()

            begin
                //"HR Employees".VALIDATE("HR Employees"."Allocated Leave Days");
                //LeaveBalance:="Leave Balance";

                HREmp.Reset;
                HREmp.SetRange("No.", "No.");
                HREmp.SetFilter("Leave Type Filter", Employee.GetFilter("Leave Type Filter"));
                HREmp.SetRange("Date Filter", Employee.CurrYearStart, Employee.CurrYearEnd);
                if HREmp.FindFirst then begin
                    HREmp.CalcFields("Reimbursed Leave Days", "Total Leave Taken", "Allocated Leave Days");
                    "Allocated Days" := HREmp."Allocated Leave Days";
                    "Total Taken" := HREmp."Total Leave Taken";
                    "Re-Imbursed Days" := HREmp."Reimbursed Leave Days";
                    "Total Leave Days" := "Allocated Days" + "Re-Imbursed Days";
                    m := Date2dmy(Today, 2);
                    HRLeaveTypes.Get(Employee.GetFilter("Leave Type Filter"));
                    if not HRLeaveTypes."Is Annual Leave" then
                        m := 12;
                    "Earned Days" := "Re-Imbursed Days" + ROUND("Allocated Days" * m / 12, 1, '<');
                    "Leave Balance" := "Earned Days" + "Total Taken";
                    "Days Taken" := "Total Taken";
                end;
            end;

            trigger OnPreDataItem()
            begin

                if Employee.GetFilter("Leave Type Filter") = '' then
                    Error('Leave Type Filtr MUST be captured');
            end;
        }
    }

    requestpage
    {

        layout
        {
        }

        actions
        {
        }
    }

    labels
    {
    }

    trigger OnPreReport()
    begin
        CI.Get();
        CI.CalcFields(CI.Picture);
    end;

    var
        CI: Record "Company Information";
        LeaveBalance: Decimal;
        EmployeeCaptionLbl: label 'Employee';
        CurrReport_PAGENOCaptionLbl: label 'Page';
        Employee_Leave_StatementCaptionLbl: label 'Employee Leave Statement';
        P_O__BoxCaptionLbl: label 'P.O. Box';
        NameCaptionLbl: label 'Name';
        Leave_BalanceCaptionLbl: label 'Leave Balance';
        Day_s_CaptionLbl: label 'Day(s)';
        No: Decimal;
        HREmp: Record Employee;
        "Allocated Days": Integer;
        "Total Taken": Integer;
        "Re-Imbursed Days": Integer;
        "Total Leave Days": Integer;
        m: Integer;
        "Earned Days": Integer;
        "Leave Balance": Integer;
        "Days Taken": Integer;
        HRLeaveTypes: Record "HR Leave Types.";
}

