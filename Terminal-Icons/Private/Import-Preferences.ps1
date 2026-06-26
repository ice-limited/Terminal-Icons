function Import-Preferences {
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '')]
    [OutputType([hashtable])]
    [cmdletbinding()]
    param(
        [parameter(ValueFromPipeline)]
        [string]$Path = (Join-Path (Get-ThemeStoragePath) 'prefs.xml'),

        [string]$DefaultThemeName = $script:defaultTheme
    )

    begin {
        $defaultPrefs = @{
            CurrentColorTheme = $DefaultThemeName
            CurrentIconTheme  = $DefaultThemeName
        }
    }

    process {
        if (Test-Path -LiteralPath $Path) {
            try {
                $loaded = Import-Clixml -Path $Path -ErrorAction Stop

                # Schema validation: only accept a hashtable with the two expected string keys
                $validKeys = @('CurrentColorTheme', 'CurrentIconTheme')
                $isValid = (
                    $loaded -is [hashtable] -and
                    $loaded.Count -le $validKeys.Count -and
                    ($loaded.Keys | Where-Object { $_ -notin $validKeys }).Count -eq 0 -and
                    ($loaded.Values | Where-Object { $_ -isnot [string] }).Count -eq 0
                )

                if ($isValid) {
                    # Ensure both keys exist
                    foreach ($key in $validKeys) {
                        if (-not $loaded.ContainsKey($key)) { $loaded[$key] = $DefaultThemeName }
                    }
                    $loaded
                } else {
                    Write-Warning "Preferences file [$Path] has unexpected structure. Resetting to defaults."
                    $defaultPrefs
                }
            } catch {
                Write-Warning "Unable to parse [$Path]. Setting default preferences."
                $defaultPrefs
            }
        } else {
            $defaultPrefs
        }
    }
}
