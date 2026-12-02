report 50319 "Sectoral Classification"
{
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/Sectoral Classification.rdl';

    dataset
    {
        dataitem("Sectoral Classification."; "Sasra Sectorial Level 2")
        {
            column(ReportForNavId_1; 1)
            {
            }
            column(MainSector; "Sectoral Classification."."Main Sector")
            {
            }
            column(SubLevel1; "Sectoral Classification."."Sub-Sector Level 1 Code")
            {
            }
            column(SubLevel2; "Sectoral Classification."."Sub-Sector Level 2 Code")
            {
            }
            column(MainDescription; "Sectoral Classification."."Main Sector Description")
            {
            }
            column(SubLevel1Description; "Sectoral Classification."."Sub-Sector Level 1 Description")
            {
            }
            column(SubLevel2Description; "Sectoral Classification."."Sub-Sector Level 2 Description")
            {
            }
            column(Bal; Bal)
            {
            }
            column(StartDate; StartDate)
            {
            }
            column(EndDate; EndDate)
            {
            }
            column(year; year)
            {
            }
            column(CompanyInfoName; CompanyInfo.Name)
            {
            }
            column(Logo; CompanyInfo.Picture)
            {
            }
            column(CountNo; CountNo)
            {
            }

            trigger OnAfterGetRecord()
            begin

                Bal := 0;

                Loansx.Reset;
                Loansx.SetRange("Sub-Sector Level 2 code", "Sectoral Classification."."Sub-Sector Level 2 code");
                Loansx.SetRange(Loansx."Disbursement Date", StartDate, EndDate);
                Loansx.SetRange(Loansx.Posted, true);

                if Loansx.Find('-') then begin
                    repeat
                        Bal := Bal + Loansx."Approved Amount";
                        CountNo := CountNo + 1;
                    until Loansx.Next = 0;
                end else
                    CurrReport.Skip;
            end;

            trigger OnPreDataItem()
            begin

                if StartDate = 0D then Error('Kindly Specify The Start Date');
                if EndDate = 0D then Error('Kindly Specify The End Date');
                CompanyInfo.Get();
                CompanyInfo.CalcFields(Picture);
                CountNo := 0;
                year := Date2DMY(StartDate, 3);
            end;
        }
    }

    requestpage
    {

        layout
        {
            area(content)
            {
                field(StartDate; StartDate)
                {
                    Caption = 'Start Date';
                    ApplicationArea = All;
                }
                field(EndDate; EndDate)
                {
                    Caption = 'End Date';
                    ApplicationArea = All;
                }
            }
        }

        actions
        {
        }
    }

    labels
    {
    }

    var
        Loansx: Record Loans;
        Bal: Decimal;
        StartDate: Date;
        EndDate: Date;
        Dfilter: Text;
        CompanyInfo: Record "Company Information";
        year: Integer;
        CountNo: Integer;
}

