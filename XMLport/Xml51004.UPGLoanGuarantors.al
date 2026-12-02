xmlport 50030 UPG_LoanGuarantors
{
    Caption = 'UPG_LoanGuarantors';
    Format = VariableText;
    schema
    {
        textelement(RootNodeName)
        {
            tableelement(UPG_LoanGuarantors; "UPG_Loan Guarantors")
            {
                fieldelement(LoanNo; UPG_LoanGuarantors."Loan No")
                {
                }
                fieldelement(MemberNo; UPG_LoanGuarantors."Member No")
                {
                }
                fieldelement(Name; UPG_LoanGuarantors."Member Name")
                {
                }
                fieldelement(LoanBalance; UPG_LoanGuarantors."Loan Balance")
                {
                }
                fieldelement(Shares; UPG_LoanGuarantors.Shares)
                {
                }
                fieldelement(Substituted; UPG_LoanGuarantors.Substituted)
                {
                }
                fieldelement(Date; UPG_LoanGuarantors."Date")
                {
                }
                fieldelement(AmontGuaranteed; UPG_LoanGuarantors."Amount Guaranteed")
                {
                }
                fieldelement(StaffPayrollNo; UPG_LoanGuarantors."Payroll No")
                {
                }
                fieldelement(IDNo; UPG_LoanGuarantors."ID No")
                {
                }
                fieldelement(FreeShares; UPG_LoanGuarantors."Free Shares")
                {
                }
                fieldelement(MobilePhoneNo; UPG_LoanGuarantors."Mobile Phone No")
                {
                }
                fieldelement(GuarantorFreeShares; UPG_LoanGuarantors."Guarantor Free Shares")
                {
                }
            }
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group(GroupName)
                {
                }
            }
        }
        actions
        {
            area(processing)
            {
            }
        }
    }
}
