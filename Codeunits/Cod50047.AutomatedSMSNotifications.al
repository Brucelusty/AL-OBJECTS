codeunit 50047 "Automated SMS Notifications"
{
    trigger OnRun()
    begin
        RunScheduledNotifications();
    end;

    procedure RunScheduledNotifications()
    var
        Notifications: Codeunit "Send Custom Notifications";
        DefaulterNotifications: Codeunit "Custom Notifications";
        Loan: Record Loans;
    begin
        REPORT.RUN(REPORT::"Loan Reminder SMS", false, false);
        REPORT.RUN(REPORT::"Share Capital balance", false, false);

        Loan.Reset();
        Loan.SetRange(Posted, true);
        Loan.SetFilter("Outstanding Principal", '>0');
        if Loan.FindSet() then
            repeat
                Notifications.CreditDefaulterSMS(Loan."Loan No.");
                DefaulterNotifications.GenerateDefaulterNotices(Loan."Loan No.");
            until Loan.Next() = 0;
    end;
}
