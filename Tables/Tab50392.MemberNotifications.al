table 50392 "Member Notifications"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            DataClassification = ToBeClassified;
            AutoIncrement = true;
        }
        field(2; "Member No."; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = Members."No.";
        }
        field(3; "Notification Type"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = "Transaction Alert","Account Update","System Notification","Marketing","Security Alert","General";
        }
        field(4; "Notification Title"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(5; "Notification Message"; Text[250])
        {
            DataClassification = ToBeClassified;
        }
        field(6; "Created Date"; DateTime)
        {
            DataClassification = ToBeClassified;
        }
        field(7; "Created By"; Code[50])
        {
            DataClassification = ToBeClassified;
        }
        field(8; "Read Status"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = Unread,Read;
        }
        field(9; "Read Date"; DateTime)
        {
            DataClassification = ToBeClassified;
        }
        field(10; "Related Document No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(11; "Related Amount"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(12; "Expiry Date"; DateTime)
        {
            DataClassification = ToBeClassified;
        }
        field(13; "Content"; Text[2048])
        {
            DataClassification = ToBeClassified;
        }
        field(14; "Category"; Option)
        {
            Caption = 'Category';
            OptionMembers = "General","Account","Loan","Transaction","System","Important";
        }

        field(15; "Link URL"; Text[250])
        {
            DataClassification = ToBeClassified;
        }
        field(16; "Title"; Text[100])
        {
            Caption = 'Title';
        }
        field(17; "Link Text"; Text[50])
        {
            Caption = 'Link Text';
        }
        field(18; "Is Read"; Boolean)
        {
            Caption = 'Is Read';
            InitValue = false;
        }
    }

    keys
    {
        key(Key1; "Entry No.")
        {
            Clustered = true;
        }
        key(Key2; "Member No.", "Created Date")
        {
        }
    }

    trigger OnInsert()
    begin
        "Created Date" := CurrentDateTime;
        "Created By" := UserId;
        "Read Status" := "Read Status"::Unread;
    end;

    procedure FormatRelativeDate() RelativeDate: Text
    var
        DateDiff: Integer;
        TimeDiff: Integer;
    begin
        DateDiff := Today - DT2Date("Created Date");
        TimeDiff := Time - DT2Time("Created Date");

        if DateDiff = 0 then begin
            if TimeDiff < 3600000 then begin // Less than an hour (in milliseconds)
                exit(Format(TimeDiff div 60000) + ' minutes ago');
            end else begin
                exit(Format(TimeDiff div 3600000) + ' hours ago');
            end;
        end else if DateDiff = 1 then begin
            exit('Yesterday');
        end else if DateDiff < 7 then begin
            exit(Format(DateDiff) + ' days ago');
        end else begin
            exit(Format("Created Date", 0, '<Month Text,3> <Day>, <Year4>'));
        end;
    end;

    var
        myInt: Integer;
}