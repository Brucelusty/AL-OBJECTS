pageextension 50035 ChartOfAccounts extends "Chart of Accounts"
{
    trigger OnOpenPage();
    begin
        Rec.SetRange(Blocked, false);
    end;

}
