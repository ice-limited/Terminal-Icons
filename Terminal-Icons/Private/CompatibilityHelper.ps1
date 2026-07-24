# CompatibilityHelper.ps1
<#
.SYNOPSIS
    Helper functions to provide PSStyle‑compatible fallback for PowerShell 5.1.
.DESCRIPTION
    The module `Terminal-Icons` uses `$PSStyle` API on PowerShell 7.2+. This helper
    abstracts the logic so that the same code can run on older PowerShell versions
    (5.1) by falling back to ANSI escape sequences.
#>

function Get-PSStyleCompatible {
    <#
    .SYNOPSIS
        Returns a hashtable with the requested PSStyle member or `$null` if the
        variable is not defined (PowerShell 5.1).
    .PARAMETER Member
        The name of the PSStyle member, e.g. `Reset`,`Bold`,`Foreground`,`Background`.
    .EXAMPLE
        $reset = Get-PSStyleCompatible -Member Reset
    #>
    param(
        [Parameter(Mandatory=$true)][ValidateSet('Reset','Bold','Foreground','Background')]
        [string]$Member
    )
    if (Test-Path variable:PSStyle) {
        return $PSStyle.$Member
    }
    else {
        return $null
    }
}

function Write-PSStyle {
    <#
    .SYNOPSIS
        Writes text using PSStyle when available, otherwise falls back to ANSI.
    .PARAMETER Message
        The string to write.
    .PARAMETER Rgb
        Optional array of three integers (R,G,B) for foreground colour.
    .EXAMPLE
        Write-PSStyle -Message 'Hello' -Rgb 255,100,50
    #>
    param(
        [Parameter(Mandatory=$true)][string]$Message,
        [int[]]$Rgb
    )
    $escape = [char]27
    if (Test-Path variable:PSStyle) {
        if ($Rgb) {
            return $PSStyle.Foreground.FromRgb($Rgb[0], $Rgb[1], $Rgb[2]) + $Message + $PSStyle.Reset
        }
        else {
            return $Message
        }
    }
    else {
        if ($Rgb) {
            $seq = "${escape}[38;2;$($Rgb[0]);$($Rgb[1]);$($Rgb[2])m"
            $reset = "${escape}[0m"
            return "$seq$Message$reset"
        }
        else {
            return $Message
        }
    }
}
