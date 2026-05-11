function Get-PCXMSIProductCode {

    [CmdletBinding()]
    param(

        [Parameter(Mandatory)]
        [string]$Path
    )

    begin {

        Write-PCXLog -Message "========================================="
        Write-PCXLog -Message "Starting Get-PCXMSIProductCode"
        Write-PCXLog -Message "========================================="

    }

    process {

        try {

            # ==========================================================
            # VALIDATION
            # ==========================================================

            if (-not (Test-Path $Path)) {

                throw "MSI file not found at path: $Path"

            }

            Write-PCXLog -Message "MSI file validated: $Path"

            # ==========================================================
            # CREATE WINDOWS INSTALLER OBJECT
            # ==========================================================

            $Installer = New-Object -ComObject WindowsInstaller.Installer

            $Database = $Installer.GetType().InvokeMember(
                "OpenDatabase",
                "InvokeMethod",
                $null,
                $Installer,
                @($Path, 0)
            )

            # ==========================================================
            # QUERY PRODUCT CODE
            # ==========================================================

            $Query = "SELECT Value FROM Property WHERE Property = 'ProductCode'"

            $View = $Database.GetType().InvokeMember(
                "OpenView",
                "InvokeMethod",
                $null,
                $Database,
                ($Query)
            )

            $View.GetType().InvokeMember("Execute", "InvokeMethod", $null, $View, $null)

            $Record = $View.GetType().InvokeMember("Fetch", "InvokeMethod", $null, $View, $null)

            if (-not $Record) {

                throw "Unable to read ProductCode from MSI"

            }

            $ProductCode = $Record.GetType().InvokeMember(
                "StringData",
                "GetProperty",
                $null,
                $Record,
                1
            )

            Write-PCXLog -Message "ProductCode extracted successfully"
            #Write-Host "This code from MSI Product code function $ProductCode" -ForegroundColor Cyan
            return $ProductCode

        }
        catch {

            Write-PCXLog -Message "Failed to extract MSI ProductCode" -Level ERROR
            Write-PCXLog -Message $_ -Level ERROR

        }
        finally {

            Write-PCXLog -Message "Get-PCXMSIProductCode completed"

        }

    }

}