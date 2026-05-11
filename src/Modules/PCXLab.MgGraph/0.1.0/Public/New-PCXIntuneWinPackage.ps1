function New-PCXIntuneWinPackage {

    [CmdletBinding()]
    param(

        [Parameter(Mandatory)]
        [string]$SourceFolder,

        [Parameter(Mandatory)]
        [string]$SetupFile,

        [Parameter(Mandatory)]
        [string]$OutputFolder,

        [Parameter(Mandatory)]
        [string]$IntuneWinToolPath
    )

    begin {

        Write-PCXLog -Message "========================================="
        Write-PCXLog -Message "Starting New-PCXIntuneWinPackage"
        Write-PCXLog -Message "========================================="

    }

    process {

        try {

            # ==========================================================
            # BUILD EXPECTED OUTPUT PATH
            # ==========================================================

            $SetupFileName = Split-Path $SetupFile -Leaf
            $BaseName = [System.IO.Path]::GetFileNameWithoutExtension($SetupFileName)

            $ExpectedPackagePath = Join-Path -Path $OutputFolder -ChildPath "$BaseName.intunewin"

            Write-PCXLog -Message "Expected package path: $ExpectedPackagePath"

            # ==========================================================
            # CHECK IF ALREADY EXISTS (IDEMPOTENCY FIX)
            # ==========================================================

            if (Test-Path $ExpectedPackagePath) {

                $FileInfo = Get-Item $ExpectedPackagePath

                Write-PCXLog -Message "IntuneWin package already exists. Skipping creation." -Level WARNING

                return [PSCustomObject]@{
                    Path    = $ExpectedPackagePath
                    Name    = $FileInfo.Name
                    Size    = $FileInfo.Length
                    Created = $FileInfo.CreationTime
                    Status  = "AlreadyExists"
                }
            }

            # ==========================================================
            # CREATE NEW PACKAGE
            # ==========================================================

            Write-PCXLog -Message "Creating new IntuneWin package..."

            $Tool = Join-Path $IntuneWinToolPath "IntuneWinAppUtil.exe"

            if (-not (Test-Path $Tool)) {
                throw "IntuneWinAppUtil.exe not found at: $Tool"
            }

            if (-not (Test-Path $OutputFolder)) {
                New-Item -ItemType Directory -Path $OutputFolder -Force | Out-Null
            }

            $null = & $Tool `
                -c $SourceFolder `
                -s $SetupFile `
                -o $OutputFolder `
                2>&1

            if (-not (Test-Path $ExpectedPackagePath)) {
                throw "Package creation failed: $ExpectedPackagePath not found"
            }

            $FileInfo = Get-Item $ExpectedPackagePath

            Write-PCXLog -Message "Package created successfully"

            return [PSCustomObject]@{
                Path    = $ExpectedPackagePath
                Name    = $FileInfo.Name
                Size    = $FileInfo.Length
                Created = $FileInfo.CreationTime
                Status  = "Created"
            }

        }
        catch {

            Write-PCXLog -Message "IntuneWin package creation failed" -Level ERROR
            Write-PCXLog -Message $_ -Level ERROR

            throw

        }

        finally {

            Write-PCXLog -Message "New-PCXIntuneWinPackage completed"

        }
    }
}