function New-PCXMgUsers {

    [CmdletBinding()]
    param (

        [Parameter(Mandatory = $true)]
        [array]$Users,

        [switch]$ExportReport,

        [string]$ReportPath

    )

    begin {

        Write-PCXLog `
            -Message "========================================="

        Write-PCXLog `
            -Message "Starting New-PCXMgUsers"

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
        # REMOVE EXISTING REPORT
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
            # VALIDATE INPUT
            # ==========================================================

            if (-not $Users) {

                throw "No users were provided."

            }

            Write-PCXLog `
                -Message "Total users received: $($Users.Count)"

            # ==========================================================
            # PROCESS USERS
            # ==========================================================

            foreach ($User in $Users) {

                try {

                    Write-PCXLog `
                        -Message "Processing user: $($User.DisplayName)"

                    # --------------------------------------------------
                    # CREATE USER
                    # --------------------------------------------------

                    $Result = New-PCXMgUser `
                        -DisplayName $User.DisplayName `
                        -UserPrincipalName $User.UserPrincipalName `
                        -MailNickname $User.MailNickname `
                        -ExportReport:$ExportReport `
                        -ReportPath $ReportPath

                    # --------------------------------------------------
                    # STORE RESULT
                    # --------------------------------------------------

                    $Results += $Result

                    # --------------------------------------------------
                    # LOG RESULT STATUS
                    # --------------------------------------------------

                    Write-PCXLog `
                        -Message "User processed: $($User.DisplayName) | Status: $($Result.Status)"

                }
                catch {

                    Write-PCXLog `
                        -Message "Failed processing user: $($User.DisplayName)" `
                        -Level ERROR

                    Write-PCXLog `
                        -Message $_.Exception.Message `
                        -Level ERROR

                    $FailureResult = [PSCustomObject]@{
                        DisplayName       = $User.DisplayName
                        UserPrincipalName = $User.UserPrincipalName
                        MailNickname      = $User.MailNickname
                        Status            = 'Failed'
                        UserId            = $null
                        ErrorMessage      = $_.Exception.Message
                        Timestamp         = Get-Date
                    }

                    $Results += $FailureResult

                    # ----------------------------------------------
                    # EXPORT FAILURE RESULT
                    # ----------------------------------------------

                    if ($ExportReport) {

                        $FailureResult | Export-Csv `
                            -Path $ReportPath `
                            -NoTypeInformation `
                            -Append

                    }

                }

            }

        }
        catch {

            Write-PCXLog `
                -Message "New-PCXMgUsers failed" `
                -Level ERROR

            Write-PCXLog `
                -Message $_.Exception.Message `
                -Level ERROR

            throw

        }
        finally {

            Write-PCXLog `
                -Message "Processing completed"

        }

    }

    end {

        Write-PCXLog `
            -Message "Total users processed: $($Results.Count)"

        Write-PCXLog `
            -Message "========================================="

        Write-PCXLog `
            -Message "New-PCXMgUsers completed"

        Write-PCXLog `
            -Message "========================================="

        return $Results

    }

}

<# Usage Example

$Users = @(

    [PSCustomObject]@{
        DisplayName       = "Pavana S"
        UserPrincipalName = "pavana.s@IntuneOn.onmicrosoft.com"
        MailNickname      = "pavanas"
    },

    [PSCustomObject]@{
        DisplayName       = "Harshith P"
        UserPrincipalName = "harshith.p@IntuneOn.onmicrosoft.com"
        MailNickname      = "harshithp"
    },

    [PSCustomObject]@{
        DisplayName       = "Agastya P"
        UserPrincipalName = "agastya.p@IntuneOn.onmicrosoft.com"
        MailNickname      = "agastyap"
    }

)

$Results = New-PCXMgUsers `
    -Users $Users `
    -ExportReport `
    -ReportPath "C:\Reports\UserCreationReport.csv"

#> 