table 50355 "Cheque Dispatch"
{
    Caption = 'Cheque Dispatch';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "No."; code[20])
        {
            Caption = '';
        }
        field(2; Date; Date)
        {
            Editable = false;
        }
        field(3; "Captured By"; Code[30])
        {
            Editable = false;
        }
        field(4; "Collected By"; Text[100])
        {
        }
        field(5; "Collector ID"; Code[20])
        {
        }
        field(6; "Collector Mobile No."; Code[13])
        {
        }
        field(7; Purpose; Text[50])
        { }
        field(8; "Cheque Number"; code[6])
        {
        }
        field(9; "Payee Name"; Text[100])
        { }
        field(10; "No. Series"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(11; "Remarks"; Text[200])
        {
            DataClassification = ToBeClassified;
        }
        field(12; "Dispatch Method"; Option)
        {
            OptionMembers = " ","Regular Mail","Courier Service","Hand Delivery",Collection,"Banked On Behalf";
        }
        field(13; "Dispatch Date"; Date)
        { }
        field(14; Status; Option)
        {
            OptionMembers = Pending,Processing,Dispatched,Banked,Returned,Cancelled,Completed;
        }
        field(15; "Responsibility Center"; Code[10])
        {
            TableRelation = "Responsibility Center";
        }
        field(16; "Document Type"; Option)
        {
            OptionMembers = "Payment Voucher",Loan;

            trigger OnValidate()
            begin

            end;
        }
        field(17; "Document No."; code[20])
        {
            TableRelation = if ("Document Type" = const("Payment Voucher")) "Payment Header" where(posted = filter(True))
            else if ("Document Type" = const(Loan)) Loans where(posted = filter(True));

            trigger OnValidate()
            var
                LoansRec: Record Loans;
                PHeader: Record "Payment Header";
            begin
                if "Document Type" = "Document Type"::"Payment Voucher" then begin
                    PHeader.Reset();
                    PHeader.SetRange("No.", "Document No.");
                    if PHeader.FindFirst() then begin
                        "Payee Name" := PHeader.Name;
                        "Cheque Number" := PHeader."Cheque No."
                    end;
                end else begin
                    LoansRec.Reset();
                    LoansRec.SetRange("Loan No.", "Document No.");
                    If LoansRec.FindFirst() then begin
                        "Payee Name" := LoansRec."Member Name";
                        "Cheque Number" := LoansRec."Cheque No.";
                    end;

                end;

            end;
        }

    }
    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }
    trigger OnInsert()
    begin

        if "No." = '' then begin
            SalesSetup.Get;
            SalesSetup.TestField("Cheque Dispatch Nos");
            NoSeriesMgt.InitSeries(SalesSetup."Cheque Dispatch Nos", xRec."No. Series", 0D, "No.", "No. Series");
        end;
        "Captured By" := UserId;
        Date := Today;

        if UserSetup.Get(UserId) then
            "Responsibility Center" := UserSetup."Responsibility Center";

    end;

    var

        SalesSetup: Record "Sales & Receivables Setup";
        NoSeriesMgt: Codeunit NoSeriesManagement;
        UserSetup: Record "User Setup";
}
