function New-PCXMgGroups {

    [CmdletBinding()]
    param (

        [Parameter(Mandatory)]
        [array]$Groups
    )

    begin {

        Write-PCXLog -Message "========================================="
        Write-PCXLog -Message "Starting New-PCXMgGroups (Bulk Processing)"
        Write-PCXLog -Message "========================================="

        $Created = 0
        $Skipped = 0
        $Failed  = 0

    }

    process {

        foreach ($Group in $Groups) {

            try {

                # ======================================================
                # VALIDATION
                # ======================================================

                if (-not $Group.DisplayName -or -not $Group.MailNickname) {

                    Write-PCXLog -Message "Invalid group object - skipping item" -Level WARNING
                    $Skipped++
                    continue

                }

                Write-PCXLog -Message "Processing group: $($Group.DisplayName)"

                # ======================================================
                # CREATE GROUP USING SINGLE FUNCTION
                # ======================================================

                $Result = New-PCXMgGroup `
                    -DisplayName $Group.DisplayName `
                    -MailNickname $Group.MailNickname

                if ($Result) {

                    Write-PCXLog -Message "Group processed successfully: $($Group.DisplayName)"
                    $Created++

                }
                else {

                    Write-PCXLog -Message "Group skipped or already exists: $($Group.DisplayName)" -Level WARNING
                    $Skipped++

                }

            }
            catch {

                Write-PCXLog -Message "Failed processing group: $($Group.DisplayName)" -Level ERROR
                Write-PCXLog -Message $_ -Level ERROR

                $Failed++

            }

            finally {

                Write-PCXLog -Message "Completed processing: $($Group.DisplayName)"

            }

        }

    }

    end {

        # ==========================================================
        # SUMMARY REPORT
        # ==========================================================

        Write-PCXLog -Message "========================================="
        Write-PCXLog -Message "Bulk Processing Summary"
        Write-PCXLog -Message "========================================="

        Write-PCXLog -Message "Created : $Created"
        Write-PCXLog -Message "Skipped : $Skipped"
        Write-PCXLog -Message "Failed  : $Failed"

        Write-PCXLog -Message "========================================="

    }

}