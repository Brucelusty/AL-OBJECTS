Report 50246 "Fixed Assets Register"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Fixed Assets Register.rdlc';

    dataset
    {
        dataitem("Fixed Asset"; "Fixed Asset")
        {
            RequestFilterFields = "No.";
            column(ReportForNavId_1; 1)
            {
            }
            dataitem("FA Depreciation Book"; "FA Depreciation Book")
            {
                DataItemLink = "FA No." = field("No.");

                column(No_FixedAsset; "Fixed Asset"."No.")
                {
                }
                column(Depreciation; Depreciation)
                {
                }
                column(SerialNo_FixedAsset; "Fixed Asset"."Serial No.")
                {
                }
                column(Description_FixedAsset; "Fixed Asset".Description)
                {
                }
                column(AssetType; "Fixed Asset"."Asset Type")
                {
                }
                column(FA_Subclass_Code; "Fixed Asset"."FA Subclass Code")
                {
                }
                column(FA_Class_Code; "Fixed Asset"."FA Class Code")
                {
                }

                column(Active_Life_Time; round("No. of Depreciation Years", 1, '>'))
                {
                }

                column(No__of_Depreciation_Years; "No. of Depreciation Years")
                {
                }

                column(Acquisition_Date; "Acquisition Date")
                {
                }

                column(Acquisition_Cost; "Acquisition Cost")
                {
                }

                column(Disposal_Date; "Disposal Date")
                {
                }

                column(Proceeds_on_Disposal; "Proceeds on Disposal")
                {
                }
                column(Last_Transaction_Date; "Last Transaction Date")
                {
                }

                column(Book_Value; "Book Value")
                {
                }
                column(LastDateModified_FixedAsset; "Fixed Asset"."Last Date Modified")
                {
                }
                column(DepartSection_FixedAsset; "Fixed Asset"."Depart. / Section")
                {
                }
                column(Custodian_FixedAsset; "Fixed Asset".Custodian)
                {
                }
                column(YearOfPurchase_FixedAsset; "Fixed Asset"."Year Of Purchase")
                {
                }
                column(FAPostingGroup_FixedAsset; "Fixed Asset"."FA Posting Group")
                {
                }
                column(ReportForNavId_10; 10)
                {
                }
                column(DepreciationStartingDate_FADepreciationBook; "FA Depreciation Book"."Depreciation Starting Date")
                {
                }
                column(DepreciationMethod_FADepreciationBook; "FA Depreciation Book"."Depreciation Method")
                {
                }
                column(DecliningBalance_FADepreciationBook; "FA Depreciation Book"."Declining-Balance %")
                {
                }
                column(StraightLine_FADepreciationBook; "FA Depreciation Book"."Straight-Line %")
                {
                }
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

