table 50381 "Witness Details"
{
    fields
    {
        field(1; "Application No."; Code[20])
        {
        }
        field(2; "Witness Name"; Code[50])
        {
            NotBlank = true;
        }
        field(6; "ID No."; Code[10])
        {
            NotBlank = true;
        }
        field(7; Date; Date)
        {
        }
        field(8; Signature; Boolean)
        {
        }
        field(9; Status; Option)
        {
            OptionCaption = ' ,Active,Removed';
            OptionMembers = " ",Active,Removed;
        }
        field(10; PhoneNo; text[13])
        {
            Caption = 'Phone Number';

        }
        field(11; OTP; text[13])
        {
            Caption = 'OTP';

        }
        field(12; "OTP Expiry Time"; DateTime)
        {
            Caption = 'OTP Expiry Time';
        }
        field(13; "Signature Specimen"; MediaSet)
        {
            Caption = 'Signature Specimen';
        }
        field(14; "Verification Status"; Option)
        {
            Caption = 'Verification Status';
            OptionMembers = Pending,Accepted,Rejected;
        }

        field(15; "Verification Date"; Date)
        {
            Caption = 'Verification Date';
        }

        field(16; "Verification Time"; Time)
        {
            Caption = 'Verification Time';
        }
        field(17; Email; Text[100])
        {
            Caption = 'Email';
        }
        field(18; "Verification URL"; Text[2000])
        {
            Caption = 'Verification URL';
        }
    }

    keys
    {
        key(Key1; "Application No.", "Witness Name", "ID No.")
        {
        }
    }

    fieldgroups
    {
    }
}

