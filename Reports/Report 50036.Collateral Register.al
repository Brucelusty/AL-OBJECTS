
Report 50036 "Collateral Register"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Collateral Register.rdlc';
    UsageCategory = ReportsandAnalysis;

    dataset
    {
        dataitem("Loan Collateral Register"; "Loan Collateral Register")
        {
            RequestFilterFields = "Inward/Outward";
            column(ReportForNavId_1; 1)
            {
            }
            column(No; "Loan Collateral Register"."No.")
            {
            }
            column(AccountNo; "Loan Collateral Register"."Account No.")
            {
            }
            column(AccountName; "Loan Collateral Register"."Account Name")
            {
            }
            column(CollateralType; "Loan Collateral Register"."Collateral Type")
            {
            }
            column(Collateral; "Loan Collateral Register".Collateral)
            {
            }
            column(CollateralName; "Loan Collateral Register"."Collateral Name")
            {
            }
            column(CollateralDesc; "Collateral Description")
            {
            }
            column(CollateralMultiplier; "Loan Collateral Register"."Collateral Multiplier")
            {
            }
            column(CollateralValue; "Loan Collateral Register"."Collateral Value")
            {
            }
            column(CollateralLimit; "Loan Collateral Register"."Collateral Limit")
            {
            }
            column(Status; "Loan Collateral Register".Status)
            {
            }
            column(Inward_Outward; "Loan Collateral Register"."Inward/Outward")
            {
            }
            column(LastValuationDate; "Loan Collateral Register"."Last Valuation Date")
            {
            }
            column(ForcedSaleValue; "Loan Collateral Register"."Forced Sale Value")
            {
            }
            column(CollateralPerfected; "Loan Collateral Register"."Collateral Perfected")
            {
            }
            column(NextValuationDate; "Loan Collateral Register"."Next Valuation Date")
            {
            }
            column(Remarks; "Loan Collateral Register".Remarks)
            {
            }
            column(CollateralDetails; "Loan Collateral Register"."Collateral Details")
            {
            }
            column(RegisteredOwner; "Loan Collateral Register"."Registered Owner")
            {
            }
            column(ReOpenedBy; "Loan Collateral Register"."Re-Opened By")
            {
            }
            column(DateReOpened; "Loan Collateral Register"."Date Re-Opened")
            {
            }
            column(InsuranceExpiryDate; "Loan Collateral Register"."Insurance Expiry Date")
            {
            }
            column(ValuationType; "Loan Collateral Register"."Valuation Type")
            {
            }
            column(LegallyCleared; "Loan Collateral Register"."Legally Cleared")
            {
            }
            column(Branch; "Loan Collateral Register"."Global Dimension 2 Code")
            {
            }
            column(ChargedValue; "Loan Collateral Register"."Charged Value")
            {
            }
            column(CollectionStatus; "Loan Collateral Register"."Collection Status")
            {
            }
            column(CollectorIDNo; "Loan Collateral Register"."Collector ID No")
            {
            }
            column(CollectorName; "Loan Collateral Register"."Collector Name")
            {
            }
            column(CollectorPhoneNo; "Loan Collateral Register"."Collector Phone No.")
            {
            }
            column(DateCollected; "Loan Collateral Register"."Date Collected")
            {
            }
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
}

