report 50306 "Loan Register2"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Loan Register2.rdlc';

    dataset
    {
        dataitem(Loans; Loans)
        {
            CalcFields = "Outstanding Principal", "Outstanding Interest", "Interest Paid", "Total Outstanding Balance";
            RequestFilterFields = "Loan No.", "Member No.", "Loan Product Type", "Loans Category-SASRA", "Outstanding Principal", "Date Filter", Posted, "Group Code";
            column(InterestCalculationMethod_Loans; Loans."Interest Calculation Method")
            {
            }
            column(DisbursementDate_Loans; Format(Loans."Disbursement Date"))
            {
            }

            column(Member_Class; "Member Class")
            {
            }

            column(Requested_Amount; "Requested Amount")
            {
            }
            column(ID_No_; "ID No.")
            {
            }
            column(Purpose_of_Loan; "Purpose of Loan")
            { }
            column(Interest_Paid; "Interest Paid")
            { }
            column(Annual_Interest__; "Annual Interest %")
            { }
            column(Loan; "Schedule Repayment")
            {
            }
            column(Schedule_Interest; "Schedule Interest")
            {
            }
            column(Total_Arrears; "Total Arrears")
            {
            }
            column(Principal_Arrears; "Principal Arrears")
            {

            }
            column(Principal_Paid; "Principal Paid")
            { }
            column(LoansCategorySASRA_Loans; Loans."Loans Category-SASRA")
            {
            }
            column(LoanNo_Loans; Loans."Loan No.")
            {
            }
            column(ApplicationDate_Loans; Loans."Application Date")
            {
            }
            column(LoanProductType_Loans; Loans."Loan Product Type")
            {
            }
            column(LoanProductTypeName_Loans; Loans."Loan Product Type Name")
            {
            }
            column(MemberNo_Loans; Loans."Member No.")
            {
            }
            column(CustomerCID; Loans."Form Serial No")
            {
            }
            column(MemberName_Loans; Loans."Member Name")
            {
            }
            column(Installemnt; Loans.Installments)
            {
            }
            column(RequestedAmount; Loans."Requested Amount")
            {
            }
            column(ApprovedAmount; Loans."Approved Amount")
            {
            }
            column(OutBal; Loans."Outstanding Principal")
            {
            }
            column(OutInt; Loans."Outstanding Interest")
            {
            }

            column(Picture; Company.Picture)
            {
            }
            column(Address; Company.Address)
            {
            }
            column(Company_Name; Company.Name)
            {
            }
            column(sno; sno)
            {
            }
            column(BridgeAmt; BridgeAmt)
            {
            }

            column(OutstandingPenalty; Loans."Outstanding Penalty")
            {
            }
            column(StaffNo; Loans."Staff No")
            {
            }
            column(EmployerCode; Loans."Employer Code")
            {
            }
            column(Total_Outstanding_Balance; "Total Outstanding Balance")
            {

            }
            column(Last_Pay_Date; "Last Pay Date")
            { }
            column(Completion_Date; "Completion Date")
            { }
            column(Prev__Interest_Paid; "Prev. Interest Paid")
            { }



            trigger OnAfterGetRecord()
            var
                Cust: Record Members;
            begin
                sno += 1;
                if "Member Class" = '' then begin
                    if Cust.Get(Loans."Member No.") then
                        MClass := Cust."Member No.";
                end;



                if day <> 0 then begin
                    if Loans."Disbursement Date" <> 0D then begin
                        if day <> Date2DMY(Loans."Disbursement Date", 1) then
                            CurrReport.Skip;
                    end
                    else
                        CurrReport.Skip;
                end;


                /*  RSchedule.Reset;
                  RSchedule.SetRange("Loan No.", Loans."Loan No.");
                  RSchedule.SetFilter("Repayment Date", '<>%1', 0D);
                  if RSchedule.FindLast then
                      if Loans."Expected Date of Completion" <> RSchedule."Repayment Date" then begin
                          Loans."Expected Date of Completion" := RSchedule."Repayment Date";
                          Loans.Modify;
                      end;*/

                // if Loans."Appraisal Fee" = 0 then begin
                //     Loans."Appraisal Fee" := Loans.GetAppraisalFee(Loans."Approved Amount");
                //      Loans.Modify;
                // end;

                BridgeAmt := 0;
                TopUp.Reset;
                TopUp.SetRange("Loan No.", Loans."Loan No.");
                TopUp.SetRange("Member No.", Loans."Member No.");
                if TopUp.FindFirst then begin
                    TopUp.CalcSums("Total Top Up");
                    BridgeAmt := TopUp."Total Top Up";
                end;
            end;
        }
    }

    requestpage
    {

        layout
        {
            area(content)
            {
                field("Repayment Day"; day)
                {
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

    trigger OnPreReport()
    begin
        Company.Get;
        Company.CalcFields(Company.Picture);
    end;

    var
        ProductType: Text;
        MemberBiodata: Text;
        Company: Record "Company Information";
        sno: Integer;
        Credit: Record "Credit Accounts";
        ProdFac: Record "Product Setup";
        SavingsAccounts: Record "Savings Accounts";
        RSchedule: Record "Loan Repayment Schedule";
        day: Integer;
        TopUp: Record "Loan Top up";
        BridgeAmt: Decimal;
        LRec: Record Loans;
        MClass: code[20];

}

