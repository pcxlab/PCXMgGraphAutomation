function Publish-PCXIntuneWin32App {

    [CmdletBinding()]
    param(

        [Parameter(Mandatory)]
        [string]$FilePath,

        [Parameter(Mandatory)]
        [string]$DisplayName,

        [Parameter(Mandatory)]
        [string]$Description,

        [Parameter(Mandatory)]
        [string]$Publisher,

        [Parameter(Mandatory = $false)]
        [ValidateSet("system", "user")]
        [string]$InstallExperience = "system",

        [Parameter(Mandatory = $false)]
        [ValidateSet("suppress", "basedOnReturnCode", "force")]
        [string]$RestartBehavior = "suppress",

        [Parameter(Mandatory)]
        [object]$DetectionRule
    )

    begin {

        Write-PCXLog -Message "========================================="
        Write-PCXLog -Message "Starting Publish-PCXIntuneWin32App"
        Write-PCXLog -Message "========================================="

    }

    process {

        try {

            # ==========================================================
            # VALIDATION
            # ==========================================================

            if (-not (Test-Path $FilePath)) {
                throw "IntuneWin file not found: $FilePath"
            }

            Write-PCXLog -Message "IntuneWin file validated"

            # ==========================================================
            # CONNECTIVITY CHECK
            # ==========================================================

            $Context = Get-MgContext

            if (-not $Context) {

                Write-PCXLog -Message "No Graph session detected" -Level WARNING
                throw "Microsoft Graph is not connected. Run Connect-PCXIntune first."

            }

            # ==========================================================
            # PREPARE PARAMETERS
            # ==========================================================

            Write-PCXLog -Message "Preparing Intune Win32 app upload"

            # ==========================================================
            # CREATE INTUNE APP
            # ==========================================================

            $App = Add-IntuneWin32App `
                -FilePath $FilePath `
                -DisplayName $DisplayName `
                -Description $Description `
                -Publisher $Publisher `
                -InstallExperience $InstallExperience `
                -RestartBehavior $RestartBehavior `
                -DetectionRule $DetectionRule

            Write-PCXLog -Message "App uploaded to Intune successfully"

            # ==========================================================
            # RETURN RESULT
            # ==========================================================

            return $App

        }
        catch {

            Write-PCXLog -Message "Failed to publish Intune Win32 app" -Level ERROR
            Write-PCXLog -Message $_ -Level ERROR

        }

        finally {

            Write-PCXLog -Message "Publish-PCXIntuneWin32App completed"

        }

    }

}