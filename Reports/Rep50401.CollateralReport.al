report 50401 "Collateral Report"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Collateral Report';

    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Collateral Report.rdlc';

    dataset
    {
        dataitem(CollateralRegister; "Loan Collateral Register")
        {
            RequestFilterFields = "No.", "Account No.", "Collateral Type", Status;

            column(CollateralNo; "No.") { }
            column(CollateralType; "Collateral Type") { }
            column(VehicleRegNo; "Vehicle Reg. No.") { }
            column(CollateralValue; "Collateral Value") { }
            column(RegisteredOwner; "Registered Owner") { }
            column(MemberNo; "Account No.") { }
            column(MemberName; MemberName) { }
            column(MemberClass; MemberClass) { }
            column(MemberPhoneNo; MemberPhoneNo) { }
            column(MemberSavings; MemberSavings) { }
            column(CollateralReleaseDate; CollateralReleaseDate) { }

            dataitem(LoanSecurity; "Loan Security")
            {
                DataItemLink = "Collateral Reg. No." = field("No.");
                DataItemTableView = where("Guarantor Type" = const(Collateral));

                dataitem(LoanDetails; Loans)
                {
                    DataItemLink = "Loan No." = field("Loan No.");
                    DataItemLinkReference = LoanSecurity;
                    DataItemTableView = where(Posted = const(true));

                    column(LoanNo; "Loan No.") { }
                    column(LoanType; "Loan Product Type") { }
                    column(RepaymentPeriod; Installments) { }
                    column(LoanBalance; LoanBalance) { }
                    column(ApprovedAmount; "Approved Amount") { }
                    column(DaysInArrears; DaysInArrears) { }
                    column(ArrearsAmount; ArrearsAmount) { }

                    trigger OnAfterGetRecord()
                    begin
                        CalcFields("Outstanding Principal", "Outstanding Interest");
                        LoanBalance := "Outstanding Principal" + "Outstanding Interest";

                        DaysInArrears := 0;
                        ArrearsAmount := 0;
                        LoanCategorization.Reset();
                        LoanCategorization.SetRange("Loan No.", "Loan No.");
                        if LoanCategorization.FindFirst() then begin
                            DaysInArrears := LoanCategorization."Days in Arrears";
                            ArrearsAmount := LoanCategorization."Total Arrears";
                        end;
                    end;
                }
            }

            trigger OnAfterGetRecord()
            begin
                MemberName := '';
                MemberClass := '';
                MemberPhoneNo := '';
                MemberSavings := 0;
                CollateralReleaseDate := 0D;

                if Member.Get("Account No.") then begin
                    MemberName := Member.Name;
                    MemberClass := Member."Member Class";
                    MemberPhoneNo := Member."Mobile Phone No.";
                    CalculateMemberSavings(Member."No.");
                end;

                CollateralCollection.Reset();
                CollateralCollection.SetRange("Collateral No.", "No.");
                CollateralCollection.SetRange(Status, CollateralCollection.Status::Returned);
                if CollateralCollection.FindSet() then
                    repeat
                        if CollateralCollection."Date Collected" > CollateralReleaseDate then
                            CollateralReleaseDate := CollateralCollection."Date Collected";
                    until CollateralCollection.Next() = 0;
            end;
        }
    }

    var
        Member: Record Members;
        SavingsAccount: Record "Savings Accounts";
        LoanCategorization: Record "SACCO Categorization";
        CollateralCollection: Record "Collateral Collection";
        MemberName: Text[100];
        MemberClass: Code[20];
        MemberPhoneNo: Text[30];
        MemberSavings: Decimal;
        LoanBalance: Decimal;
        DaysInArrears: Integer;
        ArrearsAmount: Decimal;
        CollateralReleaseDate: Date;

    local procedure CalculateMemberSavings(MemberNo: Code[20])
    begin
        SavingsAccount.Reset();
        SavingsAccount.SetRange("Member No.", MemberNo);
        if SavingsAccount.FindSet() then
            repeat
                SavingsAccount.CalcFields("Balance (LCY)");
                MemberSavings += SavingsAccount."Balance (LCY)";
            until SavingsAccount.Next() = 0;
    end;
}
