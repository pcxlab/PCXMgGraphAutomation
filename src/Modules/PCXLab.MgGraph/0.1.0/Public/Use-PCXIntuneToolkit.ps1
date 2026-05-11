function Use-PCXIntuneToolkit {

    [CmdletBinding()]
    param(

        [switch]$EnableTranscript,
        [string]$IntuneWinToolPath = "C:\Tools\Microsoft-Win32-Content-Prep-Tool"
    )

    begin {

        Write-Host "======================================" -ForegroundColor Cyan
        Write-Host "PCX INTUNE TOOLKIT - INITIALIZING" -ForegroundColor Cyan
        Write-Host "======================================" -ForegroundColor Cyan

    }

    process {

        try {

            # ==========================================================
            # 1. ENSURE LOGGING IS INITIALIZED
            # ==========================================================

            if (-not $Global:PCXLogFile) {
                Initialize-PCXLogging
            }

            Write-PCXLog -Message "Toolkit initialization started"

            # ==========================================================
            # 2. OPTIONAL TRANSCRIPT
            # ==========================================================

            if ($EnableTranscript) {
                Start-PCXTranscript -Enable
            }

            # ==========================================================
            # 3. CHECK MICROSOFT GRAPH CONNECTION
            # ==========================================================

            $Context = Get-MgContext

            if (-not $Context) {

                Write-PCXLog -Message "No Graph session detected. Connecting..." -Level WARNING

                Connect-PCXIntune

            }
            else {

                Write-PCXLog -Message "Graph session already active"

            }

            # ==========================================================
            # 4. VERIFY MODULES
            # ==========================================================

            $Modules = @(
                "Microsoft.Graph",
                "IntuneWin32App"
            )

            foreach ($Module in $Modules) {

                if (-not (Get-Module -ListAvailable -Name $Module)) {

                    Write-PCXLog -Message "Installing missing module: $Module" -Level WARNING

                    Install-Module $Module -Scope CurrentUser -Force -AllowClobber

                }

                Import-Module $Module -Force

                Write-PCXLog -Message "Module ready: $Module"

            }

            # ==========================================================
            # 5. VERIFY INTUNE TOOL
            # ==========================================================

            $Tool = Join-Path $IntuneWinToolPath "IntuneWinAppUtil.exe"

            if (-not (Test-Path $Tool)) {

                Write-PCXLog -Message "IntuneWin tool missing: $Tool" -Level ERROR
                throw "IntuneWinAppUtil.exe is required but not found."

            }

            Write-PCXLog -Message "IntuneWin tool verified"

            # ==========================================================
            # FINAL STATUS
            # ==========================================================

            Write-PCXLog -Message "PCX Toolkit is fully ready"

        }
        catch {

            Write-PCXLog -Message "Toolkit initialization failed" -Level ERROR
            Write-PCXLog -Message $_ -Level ERROR

        }

    }

    end {

        Write-PCXLog -Message "Use-PCXIntuneToolkit completed"

    }

}