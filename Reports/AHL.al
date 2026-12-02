report 50329 "PR AHL"
{
    Caption = 'Housing Levy';
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/PR AHL.rdlc';

    dataset
    {
        dataitem("PR Salary Card"; Employee)
        {
            RequestFilterFields = "Period Filter", "No.";
            column(i; i)
            {
            }
            column(USERID; USERID)
            {
            }
            column(TODAY; TODAY)
            {
            }
            column(PeriodName; PeriodName)
            {
            }

            column(CompanyInfo_Picture; CompanyInfo.Picture)
            {
            }
            column(CompanyInfo_name; CompanyInfo.Name)
            { }
            column(COMPANYNAME; COMPANYNAME)
            {
            }
            column(PeriodName_Control1102756011; PeriodName)
            {
            }
            column(TotalAmount; TotalAmount)
            {
            }

            column(IDNumber; IDNumber)
            {
            }
            column(Employeecode; "PR Salary Card"."No.")
            {
            }
            column(EmployeeName; EmployeeName)
            {
            }
            column(PR_Salary_Card__PR_Salary_Card___Employee_Code_; "PR Salary Card"."No.")
            {
            }
            column(NssfAmount_2; NssfAmount / 2)
            {
            }
            column(NssfAmount_2_Control1102756008; NssfAmount / 2)
            {
            }
            column(compnssf; NssfNo)
            {
            }
            column(TotNssfAmount_2; TotNssfAmount / 2)
            {
            }
            column(totTotalAmount; totTotalAmount)
            {
            }
            column(TotNssfAmount_2_Control1102756015; TotNssfAmount / 2)
            {
            }
            column(NATIONAL_SOCIAL_SECURITY_FUNDCaption; NATIONAL_SOCIAL_SECURITY_FUNDCaptionLbl)
            {
            }
            column(User_Name_Caption; User_Name_CaptionLbl)
            {
            }
            column(Print_Date_Caption; Print_Date_CaptionLbl)
            {
            }
            column(Period_Caption; Period_CaptionLbl)
            {
            }
            column(Page_No_Caption; Page_No_CaptionLbl)
            {
            }
            column(PERIOD_Caption_Control1102755031; PERIOD_Caption_Control1102755031Lbl)
            {
            }
            column(EMPLOYER_NO_Caption; EMPLOYER_NO_CaptionLbl)
            {
            }
            column(EMPLOYER_NAME_Caption; EMPLOYER_NAME_CaptionLbl)
            {
            }
            column(Payroll_No_Caption; Payroll_No_CaptionLbl)
            {
            }
            column(NSSF_No_Caption; NSSF_No_CaptionLbl)
            {
            }
            column(ID_Number_Caption; ID_Number_CaptionLbl)
            {
            }
            column(Total_AmountCaption; Total_AmountCaptionLbl)
            {
            }
            column(Employee_AmountCaption; Employee_AmountCaptionLbl)
            {
            }
            column(Employer_AmountCaption; Employer_AmountCaptionLbl)
            {
            }
            column(Payroll_No_Caption_Control1102755000; Payroll_No_Caption_Control1102755000Lbl)
            {
            }
            column(Employee_NameCaption; Employee_NameCaptionLbl)
            {
            }
            column(Total_Amounts_Caption; Total_Amounts_CaptionLbl)
            {
            }
            column(prepared; Preparedby)
            {
            }
            column(checked; Checkedby)
            {
            }
            column(verified; Verifiedby)
            {
            }
            column(approved; Approvedby)
            {
            }
            column(hrnssfno; hrnssfno)
            {
            }
            column(T1Employeedud; T1Employeedud)
            {
            }
            column(T1Employercontr; T1Employercontr)
            {
            }
            column(T2Employeedud; T2Employeedud)
            {
            }
            column(T2Employercontr; T2Employercontr)
            {
            }
            column(Volume_Amount; "Volume Amount")
            {

            }

            trigger OnAfterGetRecord()
            begin


                objEmp.RESET;
                objEmp.SETRANGE(objEmp."No.", "No.");
                objEmp.SETRANGE(objEmp.Status, objEmp.Status::Active);
                IF objEmp.FIND('-') THEN;
                EmployeeName := objEmp."First Name" + ' ' + objEmp."Middle Name" + ' ' + objEmp."Last Name";

                IDNumber := objEmp."Personal ID No.";

                //Volume Amount****************************************************************************
                PeriodTrans.RESET;
                PeriodTrans.SETRANGE(PeriodTrans."Employee Code", "No.");
                PeriodTrans.SETRANGE(PeriodTrans."Payroll Period", SelectedPeriod);
                PeriodTrans.SETFILTER(PeriodTrans."Transaction Code", '%1', 'D013');
                PeriodTrans.SetRange("Entry Type", PeriodTrans."Entry Type"::Employee);
                PeriodTrans.SETCURRENTKEY(PeriodTrans."Employee Code", PeriodTrans."Period Month", PeriodTrans."Period Year",
                PeriodTrans."Group Order", PeriodTrans."Sub Group Order");

                IF PeriodTrans.FINDfirst THEN BEGIN

                    "Volume Amount" := PeriodTrans.Amount;
                END;

                "TotVolume Amount" := "TotVolume Amount" + "Volume Amount";




                //Total Amount=NssfAmount+Volume Amount**************************************************
                TotalAmount := "Volume Amount";


                //Summation Total Amount=****************************************************************
                totTotalAmount := totTotalAmount + TotalAmount;
                objEmp.RESET;
                objEmp.SETRANGE(objEmp."No.", "No.");
                IF objEmp.FIND('-') THEN BEGIN
                    IF objEmp.Status <> objEmp.Status::Active THEN BEGIN
                        CurrReport.SKIP;
                    END;
                END;
                IF TotalAmount <= 0 THEN
                    CurrReport.SKIP;

                i := i + 1;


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
        PeriodFilter := "PR Salary Card".GETFILTER("Period Filter");
        IF PeriodFilter = '' THEN ERROR('You must specify the period filter');

        SelectedPeriod := "PR Salary Card".GETRANGEMIN("Period Filter");
        objPeriod.RESET;
        IF objPeriod.GET(SelectedPeriod) THEN PeriodName := objPeriod."Period Name";


        IF CompanyInfo.GET() THEN
            CompanyInfo.CALCFIELDS(CompanyInfo.Picture);



    end;

    var
        PeriodTrans: Record "Payroll Period Transactions";
        NssfAmount: Decimal;
        NssfAmount3: Decimal;
        TotNssfAmount: Decimal;
        objEmp: Record Employee;
        EmployeeName: Text[30];
        NssfNo: Text[30];
        IDNumber: Text[30];
        SelectedPeriod: Date;
        PeriodName: Text[30];
        PeriodFilter: Text[30];
        "Volume Amount": Decimal;
        "TotVolume Amount": Decimal;
        TotalAmount: Decimal;
        totTotalAmount: Decimal;
        CompanyInfo: Record "Company Information";
        objPeriod: Record "Payroll Periods";
        //ExcelBuf: Record "370" temporary;
        PrinttoExcel: Boolean;
        Text000: Label 'Period: %1';
        Text001: Label 'NSSF';
        Text002: Label 'NSSF';
        Text003: Label 'Names';
        Text004: Label 'Amount';
        Text005: Label 'Company Name';
        Text006: Label 'Report No.';
        Text007: Label 'Report Name';
        Text008: Label 'User ID';
        Text009: Label 'Date';
        Text010: Label 'G/L Filter';
        Text011: Label 'Period Filter';
        Text012: Label 'ID Number';
        Text013: Label 'NSSF No.';
        Text014: Label 'Total Amount';
        EmployerNSSFNo: Integer;
        GenJnlLine: Record "Gen. Journal Line";
        LineNo: Integer;
        DocumentNo: Code[100];
        NATIONAL_SOCIAL_SECURITY_FUNDCaptionLbl: Label 'NATIONAL SOCIAL SECURITY FUND';
        User_Name_CaptionLbl: Label 'User Name:';
        Print_Date_CaptionLbl: Label 'Print Date:';
        Period_CaptionLbl: Label 'Period:';
        Page_No_CaptionLbl: Label 'Page No:';
        PERIOD_Caption_Control1102755031Lbl: Label 'PERIOD:';
        EMPLOYER_NO_CaptionLbl: Label 'EMPLOYER NO:';
        EMPLOYER_NAME_CaptionLbl: Label 'EMPLOYER NAME:';
        Payroll_No_CaptionLbl: Label 'Payroll No:';
        NSSF_No_CaptionLbl: Label 'NSSF No:';
        ID_Number_CaptionLbl: Label 'ID Number:';
        Total_AmountCaptionLbl: Label 'Total Amount';
        Employee_AmountCaptionLbl: Label 'Employee Amount';
        Employer_AmountCaptionLbl: Label 'Employer Amount';
        Employee_NameCaptionLbl: Label 'Employee Name:';
        Payroll_No_Caption_Control1102755000Lbl: Label 'Payroll No:';
        Total_Amounts_CaptionLbl: Label 'Total Amounts:';
        PinNo: Text[30];
        i: Integer;
        Preparedby: Label 'Prepared By: ..............................................Date:...................................................';
        Checkedby: Label 'Checked By :...............................................Date:...................................................';
        Verifiedby: Label 'Verified  By:................................................Date:..................................................';
        Approvedby: Label 'Approved By:..............................................Date:..................................................';
        hrnssfno: Code[20];
        T1Employeedud: Decimal;
        T1Employercontr: Decimal;
        T2Employeedud: Decimal;
        T2Employercontr: Decimal;
}

