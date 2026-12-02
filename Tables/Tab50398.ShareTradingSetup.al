table 50398 "Share Trading Setup"
{
    Caption = 'Share Trading Setup';

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }

        field(2; "Par Value per Share"; Decimal)
        {
            Caption = 'Par Value per Share';
            DecimalPlaces = 2 : 2;

            trigger OnValidate()
            begin
                if "Par Value per Share" <= 0 then
                    Error('Par Value per Share must be greater than zero');
            end;
        }

        field(3; "Minimum Shareholding"; Decimal)
        {
            Caption = 'Minimum Shareholding';
            DecimalPlaces = 0 : 0;
        }

        field(4; "Maximum Shareholding"; Decimal)
        {
            Caption = 'Maximum Shareholding';
            DecimalPlaces = 0 : 0;

            trigger OnValidate()
            begin
                if ("Maximum Shareholding" > 0) and ("Maximum Shareholding" < "Minimum Shareholding") then
                    Error('Maximum Shareholding cannot be less than Minimum Shareholding');
            end;
        }

        field(5; "Order Nos."; Code[20])
        {
            Caption = 'Order Nos.';
            TableRelation = "No. Series";
        }

        field(6; "Match Nos."; Code[20])
        {
            Caption = 'Match Nos.';
            TableRelation = "No. Series";
        }

        field(7; "Allow Partial Matching"; Boolean)
        {
            Caption = 'Allow Partial Matching';
        }

        field(8; "Auto Match Orders"; Boolean)
        {
            Caption = 'Auto Match Orders';
        }

        field(9; "Matching Price Method"; Enum "Share Matching Price Method")
        {
            Caption = 'Matching Price Method';
        }

        field(10; "Trading Start Time"; Time)
        {
            Caption = 'Trading Start Time';
        }

        field(11; "Trading End Time"; Time)
        {
            Caption = 'Trading End Time';
        }

        field(12; "Trading Days"; Text[50])
        {
            Caption = 'Trading Days';
        }

        field(13; "Enable Share Trading"; Boolean)
        {
            Caption = 'Enable Share Trading';
        }

        field(14; "Broker Commission %"; Decimal)
        {
            Caption = 'Broker Commission % (Legacy)';
            DecimalPlaces = 2 : 5;
            //ToolTip = 'Legacy field - Use Buyer Commission % and Seller Commission % for separate rates';
            ObsoleteState = Pending;
            ObsoleteReason = 'Replaced by separate Buyer Commission % and Seller Commission % fields for better control';
        }

        field(15; "Transaction Fee"; Decimal)
        {
            Caption = 'Transaction Fee (Legacy)';
            DecimalPlaces = 2 : 2;
            //ToolTip = 'Legacy field - Use Buyer Transaction Fee and Seller Transaction Fee for separate rates';
            ObsoleteState = Pending;
            ObsoleteReason = 'Replaced by separate Buyer Transaction Fee and Seller Transaction Fee fields for better control';
        }

        field(16; "Capital Account"; Code[20])
        {
            Caption = 'Capital Account';
            TableRelation = "G/L Account" where("Account Type" = const(Posting));
        }

        field(17; "Commission Account"; Code[20])
        {
            Caption = 'Commission Account';
            TableRelation = "G/L Account" where("Account Type" = const(Posting));
        }

        field(18; "Transaction Fee Account"; Code[20])
        {
            Caption = 'Transaction Fee Account';
            TableRelation = "G/L Account" where("Account Type" = const(Posting));
        }

        field(19; "Share Transfer Jnl. Template"; Code[10])
        {
            Caption = 'Share Transfer Journal Template';
            TableRelation = "Gen. Journal Template";
        }

        field(20; "Share Transfer Jnl. Batch"; Code[10])
        {
            Caption = 'Share Transfer Journal Batch';
            TableRelation = "Gen. Journal Batch".Name where("Journal Template Name" = field("Share Transfer Jnl. Template"));
        }

        field(21; "Require Approval"; Boolean)
        {
            Caption = 'Require Approval';
        }

        field(22; "Email Notifications"; Boolean)
        {
            Caption = 'Email Notifications';
        }

        field(23; "SMS Notifications"; Boolean)
        {
            Caption = 'SMS Notifications';
        }

        field(24; "Enable Negotiation"; Boolean)
        {
            Caption = 'Enable Negotiation';
            //ToolTip = 'Allow buyers to make counter-offers on seller prices';
        }

        field(25; "Seller Approval Required"; Boolean)
        {
            Caption = 'Seller Approval Required';
            //ToolTip = 'All trades require explicit seller approval';
        }

        field(26; "Negotiation Timeout Days"; Integer)
        {
            Caption = 'Negotiation Timeout Days';
            //ToolTip = 'Number of days sellers have to respond to negotiation offers';
            MinValue = 1;
            MaxValue = 30;
        }

        field(27; "Enable Trading"; Boolean)
        {
            Caption = 'Enable Trading';
            //ToolTip = 'Enable/Disable share trading functionality';
        }

        field(28; "Minimum Share Balance"; Decimal)
        {
            Caption = 'Minimum Share Balance';
            //ToolTip = 'Minimum share balance required to be maintained by members';
            DecimalPlaces = 2 : 2;
        }

        field(29; "Daily Trading Limit"; Decimal)
        {
            Caption = 'Daily Trading Limit';
            //ToolTip = 'Maximum trading value allowed per day per member';
            DecimalPlaces = 2 : 2;
        }

        field(30; "Monthly Trading Limit"; Decimal)
        {
            Caption = 'Monthly Trading Limit';
            //ToolTip = 'Maximum trading value allowed per month per member';
            DecimalPlaces = 2 : 2;
        }

        field(31; "Buy Order Nos."; Code[20])
        {
            Caption = 'Buy Order Nos.';
            //ToolTip = 'Number series for buy orders';
            TableRelation = "No. Series";
        }

        field(32; "Sell Order Nos."; Code[20])
        {
            Caption = 'Sell Order Nos.';
            //ToolTip = 'Number series for sell orders';
            TableRelation = "No. Series";
        }

        // Buyer-specific fees
        field(33; "Buyer Commission %"; Decimal)
        {
            Caption = 'Buyer Commission %';
            //ToolTip = 'Commission percentage charged to buyers';
            DecimalPlaces = 2 : 5;
            MinValue = 0;
            MaxValue = 100;
        }

        field(34; "Buyer Transaction Fee"; Decimal)
        {
            Caption = 'Buyer Transaction Fee';
            //ToolTip = 'Fixed transaction fee charged to buyers';
            DecimalPlaces = 2 : 2;
            MinValue = 0;
        }

        field(35; "Buyer Commission Account"; Code[20])
        {
            Caption = 'Buyer Commission Account';
            //ToolTip = 'G/L Account for buyer commission postings';
            TableRelation = "G/L Account" where("Account Type" = const(Posting));
        }

        field(36; "Buyer Fee Account"; Code[20])
        {
            Caption = 'Buyer Fee Account';
            //ToolTip = 'G/L Account for buyer transaction fee postings';
            TableRelation = "G/L Account" where("Account Type" = const(Posting));
        }

        // Seller-specific fees
        field(37; "Seller Commission %"; Decimal)
        {
            Caption = 'Seller Commission %';
            //ToolTip = 'Commission percentage charged to sellers';
            DecimalPlaces = 2 : 5;
            MinValue = 0;
            MaxValue = 100;
        }

        field(38; "Seller Transaction Fee"; Decimal)
        {
            Caption = 'Seller Transaction Fee';
            //ToolTip = 'Fixed transaction fee charged to sellers';
            DecimalPlaces = 2 : 2;
            MinValue = 0;
        }

        field(39; "Seller Commission Account"; Code[20])
        {
            Caption = 'Seller Commission Account';
            //ToolTip = 'G/L Account for seller commission postings';
            TableRelation = "G/L Account" where("Account Type" = const(Posting));
        }

        field(40; "Seller Fee Account"; Code[20])
        {
            Caption = 'Seller Fee Account';
            //ToolTip = 'G/L Account for seller transaction fee postings';
            TableRelation = "G/L Account" where("Account Type" = const(Posting));
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        "Primary Key" := '';
        "Allow Partial Matching" := false; // Changed for exact matching model
        "Auto Match Orders" := false;
        "Matching Price Method" := "Matching Price Method"::"Average Price";
        "Trading Start Time" := 080000T; // 8:00 AM
        "Trading End Time" := 170000T;   // 5:00 PM
        "Trading Days" := 'Monday-Friday';
        "Enable Share Trading" := true;
        "Email Notifications" := true;
        "SMS Notifications" := false;
        "Require Approval" := true; // Changed for negotiation model
        "Enable Negotiation" := true;
        "Seller Approval Required" := true;
        "Negotiation Timeout Days" := 7;
    end;

    procedure CheckTradingHours()
    begin
        if not "Enable Share Trading" then
            Error('Share trading is currently disabled');

        if (Time < "Trading Start Time") or (Time > "Trading End Time") then
            Error('Trading is only allowed between %1 and %2', "Trading Start Time", "Trading End Time");
    end;

    procedure ValidateShareholding(MemberNo: Code[20]; NewShareBalance: Decimal)
    var
        Members: Record Members;
    begin
        if NewShareBalance < "Minimum Shareholding" then
            Error('Member %1 shareholding (%2) would be below minimum required (%3)',
                  MemberNo, NewShareBalance, "Minimum Shareholding");

        if ("Maximum Shareholding" > 0) and (NewShareBalance > "Maximum Shareholding") then
            Error('Member %1 shareholding (%2) would exceed maximum allowed (%3)',
                  MemberNo, NewShareBalance, "Maximum Shareholding");
    end;

    procedure ValidateNegotiationOffer(BuyOrderPrice: Decimal; SellOrderPrice: Decimal): Boolean
    begin
        if not "Enable Negotiation" then
            Error('Share price negotiation is not enabled');

        if not "Seller Approval Required" then
            Error('Seller approval is required for negotiations');

        // Allow any reasonable negotiation attempt
        if BuyOrderPrice <= 0 then
            Error('Buy offer price must be greater than zero');

        // Return true if this is a valid negotiation scenario
        exit(BuyOrderPrice <> SellOrderPrice);
    end;

    procedure GetNegotiationTimeoutDate(): Date
    begin
        exit(Today + "Negotiation Timeout Days");
    end;
}
