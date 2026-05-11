function New-PCXMgUsersFromCSV {

    [CmdletBinding()]
    param (

        [Parameter(Mandatory = $true)]
        [string]$Path,

        [switch]$ExportReport,

        [string]$ReportPath

    )

    begin {

        Write-PCXLog `
            -Message "========================================="

        Write-PCXLog `
            -Message "Starting New-PCXMgUsersFromCSV"

        Write-PCXLog `
            -Message "========================================="

        # ==========================================================
        # INITIALIZE RESULTS ARRAY
        # ==========================================================

        $Results = @()

        # ==========================================================
        # VALIDATE REPORT PARAMETERS
        # ==========================================================

        if ($ExportReport -and [string]::IsNullOrWhiteSpace($ReportPath)) {

            throw "ReportPath is required when using -ExportReport."

        }

        # ==========================================================
        # REMOVE EXISTING REPORT (OPTIONAL CLEAN START)
        # ==========================================================

        if ($ExportReport -and (Test-Path -Path $ReportPath)) {

            Remove-Item `
                -Path $ReportPath `
                -Force

            Write-PCXLog `
                -Message "Existing report removed: $ReportPath"

        }

    }

    process {

        try {

            # ==========================================================
            # VALIDATE CSV FILE
            # ==========================================================

            if (-not (Test-Path -Path $Path)) {

                throw "CSV file not found: $Path"

            }

            Write-PCXLog `
                -Message "CSV file validated"

            # ==========================================================
            # IMPORT CSV
            # ==========================================================

            $Employees = Import-Csv `
                -Path $Path

            Write-PCXLog `
                -Message "Imported $($Employees.Count) users from CSV"

            # ==========================================================
            # PROCESS USERS
            # ==========================================================

            foreach ($Employee in $Employees) {

                Write-PCXLog `
                    -Message "Processing user: $($Employee.Names)"

                # ------------------------------------------------------
                # CREATE USER
                # ------------------------------------------------------

                $Result = New-PCXMgUser `
                    -DisplayName $Employee.Names `
                    -UserPrincipalName $Employee.UserPrincipalName `
                    -MailNickname $Employee.MailNickname

                # ------------------------------------------------------
                # STORE IN MEMORY
                # ------------------------------------------------------

                $Results += $Result

                # ------------------------------------------------------
                # EXPORT IMMEDIATELY TO CSV
                # ------------------------------------------------------

                if ($ExportReport) {

                    $Result | Export-Csv `
                        -Path $ReportPath `
                        -NoTypeInformation `
                        -Append

                }

                # ------------------------------------------------------
                # LOG STATUS
                # ------------------------------------------------------

                Write-PCXLog `
                    -Message "User processed: $($Employee.Names) | Status: $($Result.Status)"

            }

            # ==========================================================
            # RETURN COMPLETE REPORT
            # ==========================================================

            return $Results

        }
        catch {

            Write-PCXLog `
                -Message "New-PCXMgUsersFromCSV failed" `
                -Level ERROR

            Write-PCXLog `
                -Message $_.Exception.Message `
                -Level ERROR

            throw

        }
        finally {

            Write-PCXLog `
                -Message "CSV processing completed"

        }

    }

    end {

        Write-PCXLog `
            -Message "========================================="

        Write-PCXLog `
            -Message "New-PCXMgUsersFromCSV completed"

        Write-PCXLog `
            -Message "========================================="

    }

}

<# Usage Example
$Results = New-PCXMgUsersFromCSV `
    -Path "C:\Projects\Mangalore_Udupi_Employees_6.csv" `
    -ExportReport `
    -ReportPath $ReportPath
    #>