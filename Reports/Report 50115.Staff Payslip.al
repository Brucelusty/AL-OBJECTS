
Report 50115 "Staff Payslip"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Staff Payslip.rdlc';

    dataset
    {
        dataitem(Employee; Employee)
        {
            RequestFilterFields = "No.", "Period Filter";
            column(ReportForNavId_1; 1)
            {
            }
            column(CompanyPic; CompanyInfo.Picture)
            {
            }
            column(Department_Employee; Employee.Department)
            {
            }
            column(PIN_Employee; Employee.PIN)
            {
            }
            column(NSSFNo_Employee; Employee."NSSF No.")
            {
            }
            column(NHIFNo_Employee; Employee."NHIF No.")
            {
            }
            column(JobTitle; Employee."Job Title")
            {
            }
            column(EmployeeType; Employee."Employee Type")
            {
            }
            column(EmployeeName; EmployeeName)
            {
            }
            column(PeriodName; PeriodName)
            {
            }
            column(periodYear; periodYear)
            {
            }
            column(Employee_Category; "Employee Category")
            {
            }
            column(Personal_ID_No_; "Personal ID No.")
            {
            }
            column(Bank_Name; "Bank Name")
            {
            }
            column(CompanyName; CompanyInfo.Name)
            {
            }
            column(No_Employee; Employee."No.")
            {
            }
            column(FirstName_Employee; Employee."First Name")
            {
            }
            column(MiddleName_Employee; Employee."Middle Name")
            {
            }
            column(LastName_Employee; Employee."Last Name")
            {
            }
            column(Department; Employee.Department)
            {
            }
            column(bank; Employee."Bank Name")
            {
            }
            column(FOSA; Employee."Global Dimension 1 Code")
            {
            }
            column(BOSA; Employee."Global Dimension 2 Code")
            {
            }
            column(IDNo; Employee."Personal ID No.")
            {
            }
            dataitem(PeriodTrans; "Payroll Period Transactions")
            {
                DataItemLink = "Employee Code" = field("No.");
                DataItemTableView = sorting("Payslip Sort Order") order(ascending) where("Entry Type" = const(Employee));
                column(ReportForNavId_6; 6)
                {
                }
                column(SubGroup_PeriodTrans; PeriodTrans."Sub Group")
                {
                }
                column(TransactionCode_PeriodTrans; PeriodTrans."Transaction Code")
                {
                }
                column(Grouping_PeriodTrans; PeriodTrans.Grouping)
                {
                }
                column(TransactionName_PeriodTrans; PeriodTrans."Transaction Name")
                {
                }
                column(Amount_PeriodTrans; PeriodTrans.Amount)
                {
                }
                column(Balance_PeriodTrans; PeriodTrans.Balance)
                {
                }


                trigger OnPreDataItem()
                begin
                    RestrictAccess();
                    PeriodTrans.SetRange("Payroll Period", Period);

                end;
            }

            trigger OnAfterGetRecord()
            begin
                EmployeeName := Employee."First Name" + ' ' + Employee."Middle Name" + ' ' + Employee."Last Name";

                RestrictAccess();
            end;

            trigger OnPreDataItem()
            begin

                CompanyInfo.Get;
                CompanyInfo.CalcFields(Picture);


                if CustomFilter = false then begin
                    PayrollPeriods.reset();
                    PayrollPeriods.SetRange(Closed, false);
                    if PayrollPeriods.FindFirst() then
                        Period := PayrollPeriods."Date Opened";
                end else
                    Period := Employee.GetRangemax("Period Filter");


                PayrollPeriods.Get(Period);
                PeriodName := PayrollPeriods."Period Name";
                periodYear := PayrollPeriods."Period Year";




            end;
        }
    }

    requestpage
    {

        layout
        {
            area(content)
            {
                field(CustomFilter; CustomFilter)
                {
                    ApplicationArea = Basic;
                }

            }
        }

        actions
        {
        }
    }

    labels
    {
    }

    trigger OnInitReport()
    begin
        //RestrictAccess
    end;

    var
        Period: Date;
        CompanyInfo: Record "Company Information";
        PeriodName: Text;
        periodYear: Integer;
        PayrollPeriods: Record "Payroll Periods";
        EmployeeName: Text;
        SetUp: Record "User Setup";
        CustomFilter: Boolean;



    procedure RestrictAccess()
    var
        SaccoPermissions: Record "User Setup";
        PayrollPeriod: Record "Payroll Periods";
    begin
        SaccoPermissions.Reset;
        SaccoPermissions.SetRange("User ID", UserId);
        SaccoPermissions.SetRange(Payroll, true);
        if not SaccoPermissions.FindFirst then begin

            SaccoPermissions.Get(UserId);
            if SaccoPermissions."Staff No" <> "Employee"."No." then
                Error('You do not have the following permission: "Payroll"');
        end;


        //check if period is closed to allow viewing

        // PayrollPeriod.Reset();
        // PayrollPeriod.SetRange(Closed, true);
        // if not PayrollPeriod.FindFirst() then Error('Cannot view Payslip for an open Payroll period');


    end;
}

