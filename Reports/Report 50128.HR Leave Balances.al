
Report 50128 "HR Leave Balances"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/HR Leave Balances.rdl';
    UsageCategory = ReportsandAnalysis;

    dataset
    {
        dataitem(Employee; Employee)
        {
            RequestFilterFields = "No.", "Leave Type Filter";

            column(ReportForNavId_6075; 6075)
            {
            }
            column(LeaveType; Employee.GetFilter("Leave Type Filter"))
            {
            }
            column(AllocatedDays; "Allocated Days")
            {
            }
            column(Allocated_Days; "Allocated Days")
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

            trigger OnAfterGetRecord()
            var
                LLE: Record "HR Leave Ledger Entries.";
                HRCalender: Record "HR Leave Calendar.";
                CurrPeriod: code[10];
            begin
                //"HR Employees".VALIDATE("HR Employees"."Allocated Leave Days");
                //LeaveBalance:="Leave Balance";
                HRCalender.Reset();
                HRCalender.SetRange("Current Leave Calendar", true);
                if HRCalender.FindFirst() then CurrPeriod := HRCalender."Calendar Code";

                "Allocated Days" := 0;
                "Total Taken" := 0;
                "Re-Imbursed Days" := 0;
                "Total Leave Days" := 0;
                "Earned Days" := 0;
                "Leave Balance" := 0;
                "Days Taken" := 0;


                HREmp.Reset;
                HREmp.SetRange("No.", "No.");
                HREmp.SetFilter("Leave Type Filter", Employee.GetFilter("Leave Type Filter"));
                if HREmp.FindFirst then begin
                    HREmp.CalcFields("Reimbursed Leave Days", "Total Leave Taken", "Allocated Leave Days");

                    LLE.Reset;
                    LLE.setrange("Staff No.", Employee."No.");
                    LLE.setrange("Leave Entry Type", LLE."Leave Entry Type"::Positive);
                    LLE.SetRange(Closed, false);
                    LLE.SetRange("Leave Type", Employee.GetFilter("Leave Type Filter"));
                    LLE.SetRange("Leave Calendar Code", CurrPeriod);
                    if LLE.FindFirst() then "Allocated Days" := LLE."No. of days";

                    "Total Taken" := HREmp."Total Leave Taken";
                    "Re-Imbursed Days" := HREmp."Reimbursed Leave Days";

                    "Total Leave Days" := "Allocated Days" + "Re-Imbursed Days";
                    m := 12;//Date2dmy(Today, 2);
                    HRLeaveTypes.Get(Employee.GetFilter("Leave Type Filter"));
                    if not HRLeaveTypes."Is Annual Leave" then
                        m := 12;
                    "Earned Days" := ROUND("Allocated Days" * m / 12, 1, '<');
                    "Earned Days" += "Re-Imbursed Days";

                    if "Total Taken" < 0 then
                        "Leave Balance" := "Earned Days" + "Total Taken"
                    else
                        "Leave Balance" := "Earned Days" - "Total Taken";


                    "Days Taken" := "Total Taken";
                end;

                if "Allocated Days" <= 0 then
                    CurrReport.Skip;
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

