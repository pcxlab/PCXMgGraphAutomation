function Deploy-PCXIntuneApp {

    [CmdletBinding()]
    param(
        [string]$SourceFolder,
        [string]$SetupFile,
        [string]$OutputFolder,
        [string]$IntuneWinToolPath,
        [string]$DisplayName,
        [string]$Description,
        [string]$Publisher,
        [string]$MailNickname,
        [string]$MSIPath
    )

    begin {
        Write-PCXLog "STARTING DEPLOYMENT PIPELINE"
    }

    process {
        try {

            # FIX 1: Ensure Graph session ALWAYS exists
            if (-not (Get-MgContext)) {
                Write-PCXLog "No Graph session detected. Connecting..." "WARNING"
                Connect-PCXIntune
            }

            # FIX 2: Create group safely
            $group = New-PCXMgGroup `
                -DisplayName $MailNickname `
                -MailNickname $MailNickname

            # FIX 3: Create IntuneWin package
            $packageObj = New-PCXIntuneWinPackage `
                -ToolPath $IntuneWinToolPath `
                -SourceFolder $SourceFolder `
                -SetupFile $SetupFile `
                -OutputFolder $OutputFolder

            # 🔥 FIX CRITICAL: extract string path
            $intuneWinPath = if ($packageObj -is [string]) {
                $packageObj
            } else {
                $packageObj.Path
            }

            Write-PCXLog "Package resolved: $intuneWinPath"

            # FIX 4: MSI product code
            $productCode = Get-PCXMSIProductCode -Path $MSIPath

            # FIX 5: Publish
            Publish-PCXIntuneWin32App `
                -IntuneWinFile $intuneWinPath `
                -DisplayName $DisplayName `
                -Description $Description `
                -Publisher $Publisher `
                -ProductCode $productCode

            Write-PCXLog "Deployment completed successfully"

        }
        catch {
            Write-PCXLog "Pipeline failed: $_" "ERROR"
            throw
        }
    }
}