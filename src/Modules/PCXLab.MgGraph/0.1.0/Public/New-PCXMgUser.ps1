function New-PCXMgUser {

    [CmdletBinding()]
    param (

        [Parameter(Mandatory = $true)]
        [string]$DisplayName,

        [Parameter(Mandatory = $true)]
        [string]$UserPrincipalName,

        [Parameter(Mandatory = $true)]
        [string]$MailNickname,

        [switch]$ExportReport,

        [string]$ReportPath

    )

    begin {

        Write-PCXLog `
            -Message "========================================="

        Write-PCXLog `
            -Message "Starting New-PCXMgUser"

        Write-PCXLog `
            -Message "========================================="

        # ==========================================================
        # VALIDATE REPORT PARAMETERS
        # ==========================================================

        if ($ExportReport -and [string]::IsNullOrWhiteSpace($ReportPath)) {

            throw "ReportPath is required when using -ExportReport."

        }

    }

    process {

        try {

            # ==========================================================
            # VALIDATE GRAPH SESSION
            # ==========================================================

            $Context = Get-MgContext

            if (-not $Context) {

                Write-PCXLog `
                    -Message "No Graph session detected. Connecting..." `
                    -Level WARNING

                Connect-PCXIntune

            }

            Write-PCXLog `
                -Message "Graph session validated"

            # ==========================================================
            # PREPARE PASSWORD PROFILE
            # ==========================================================

            $PasswordProfile = @{
                Password                      = "TempP@ss1234"
                ForceChangePasswordNextSignIn = $true
            }

            Write-PCXLog `
                -Message "Password profile prepared"

            # ==========================================================
            # CHECK EXISTING USER
            # ==========================================================

            $ExistingUser = Get-MgUser `
                -Filter "userPrincipalName eq '$UserPrincipalName'" `
                -ErrorAction SilentlyContinue

            if ($ExistingUser) {

                Write-PCXLog `
                    -Message "User already exists: $UserPrincipalName" `
                    -Level WARNING

                $Result = [PSCustomObject]@{
                    DisplayName       = $DisplayName
                    UserPrincipalName = $UserPrincipalName
                    MailNickname      = $MailNickname
                    Status            = 'AlreadyExists'
                    UserId            = $ExistingUser.Id
                    ErrorMessage      = $null
                    Timestamp         = Get-Date
                }

                if ($ExportReport) {
                    $Result | Export-Csv `
                        -Path $ReportPath `
                        -NoTypeInformation `
                        -Append
                }

                return $Result

            }

            # ==========================================================
            # CREATE USER
            # ==========================================================

            Write-PCXLog `
                -Message "Creating user: $DisplayName"

            $User = New-MgUser `
                -DisplayName $DisplayName `
                -UserPrincipalName $UserPrincipalName `
                -MailNickname $MailNickname `
                -AccountEnabled:$true `
                -PasswordProfile $PasswordProfile

            # ==========================================================
            # VALIDATE CREATION
            # ==========================================================

            if ($User) {

                Write-PCXLog `
                    -Message "User created successfully"

                Write-PCXLog `
                    -Message "User ID: $($User.Id)"

                $Result = [PSCustomObject]@{
                    DisplayName       = $DisplayName
                    UserPrincipalName = $UserPrincipalName
                    MailNickname      = $MailNickname
                    Status            = 'Success'
                    UserId            = $User.Id
                    ErrorMessage      = $null
                    Timestamp         = Get-Date
                }

                if ($ExportReport) {
                    $Result | Export-Csv `
                        -Path $ReportPath `
                        -NoTypeInformation `
                        -Append
                }

                return $Result

            }
            else {

                throw "User creation failed"

            }

        }
        catch {

            Write-PCXLog `
                -Message "New-PCXMgUser failed" `
                -Level ERROR

            Write-PCXLog `
                -Message $_.Exception.Message `
                -Level ERROR

            $Result = [PSCustomObject]@{
                DisplayName       = $DisplayName
                UserPrincipalName = $UserPrincipalName
                MailNickname      = $MailNickname
                Status            = 'Failed'
                UserId            = $null
                ErrorMessage      = $_.Exception.Message
                Timestamp         = Get-Date
            }

            if ($ExportReport -and $ReportPath) {
                $Result | Export-Csv `
                    -Path $ReportPath `
                    -NoTypeInformation `
                    -Append
            }

            return $Result

        }
        finally {

            Write-PCXLog `
                -Message "New-PCXMgUser process block completed"

        }

    }

    end {

        Write-PCXLog `
            -Message "========================================="

        Write-PCXLog `
            -Message "New-PCXMgUser completed"

        Write-PCXLog `
            -Message "========================================="

    }

}

<# 
$Result = New-PCXMgUser `
    -DisplayName "Kiran Shetty" `
    -UserPrincipalName "kiran.shetty@IntuneOn.onmicrosoft.com" `
    -MailNickname "kirans" `
    -ExportReport `
    -ReportPath $ReportPath

$Result | Format-Table -AutoSize
#>