function New-PCXMgGroup {

    [CmdletBinding()]
    param (

        [string]$DisplayName,
        [string]$MailNickname
    )

    begin {

        Write-PCXLog -Message "Starting New-PCXMgGroup"
    }

    process {

        try {

            # ==========================================================
            # STRICT SESSION CHECK (NO AUTO CONNECT)
            # ==========================================================

            if (-not (Get-MgContext)) {
                throw "No Graph session detected. Run Connect-PCXIntune manually first."
            }

            Write-PCXLog -Message "Graph session validated"

            # ==========================================================
            # CHECK EXISTING GROUP
            # ==========================================================

            $existing = Get-MgGroup -Filter "displayName eq '$DisplayName'" -ErrorAction SilentlyContinue

            if ($existing) {

                Write-PCXLog -Message "Group already exists" -Level WARNING

                return $existing
            }

            # ==========================================================
            # CREATE GROUP
            # ==========================================================

            $group = New-MgGroup `
                -DisplayName $DisplayName `
                -MailEnabled:$false `
                -MailNickname $MailNickname `
                -SecurityEnabled:$true

            if (-not $group) {
                throw "Group creation failed"
            }

            Write-PCXLog -Message "Group created successfully"

            return $group

        }
        catch {

            Write-PCXLog -Message $_ -Level ERROR
            throw

        }
        finally {

            Write-PCXLog -Message "New-PCXMgGroup completed"
        }
    }
}