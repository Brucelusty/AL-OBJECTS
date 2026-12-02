
TableExtension 50001 tableextension52188426 extends "FA Depreciation Book"
{
    fields
    {
        field(50050; "Customized Depr. Amount"; Decimal)
        {
            DataClassification = ToBeClassified;
        }
        field(52188429; "Last Transaction Date"; Date)
        {
            AutoFormatType = 1;
            CalcFormula = Max("FA Ledger Entry"."Posting Date" WHERE("FA No." = FIELD("FA No."),
                                                              "Depreciation Book Code" = FIELD("Depreciation Book Code"),
                                                              "FA Posting Category" = CONST(" "),
                                                              "FA Posting Date" = FIELD("FA Posting Date Filter")));
            Caption = 'Acquisition Cost';
            Editable = false;
            FieldClass = FlowField;
        }


    }



    trigger OnInsert()
    var
        myInt: Integer;
    begin
        "Depreciation Starting Date" := CalcDate('1Y-CY', today)
    end;
}

