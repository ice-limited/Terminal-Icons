# Dot source private then public functions
$private = @(Get-ChildItem -Path ([IO.Path]::Combine($PSScriptRoot, 'Private', '*.ps1')) -Recurse -ErrorAction Stop)
$public  = @(Get-ChildItem -Path ([IO.Path]::Combine($PSScriptRoot, 'Public',  '*.ps1')) -Recurse -ErrorAction Stop)
foreach ($import in @($private + $public)) {
    try {
        . $import.FullName
    } catch {
        throw "Unable to dot source [$($import.FullName)]: $_"
    }
}

$script:IsPS7  = $PSVersionTable.PSVersion.Major -ge 7

# Ensure UTF-8 output on PS5.1 so Nerd Font glyphs render correctly
if (-not $script:IsPS7) {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $OutputEncoding           = [System.Text.Encoding]::UTF8
}

$moduleRoot    = $PSScriptRoot
$glyphs        = . $moduleRoot/Data/glyphs.ps1
$escape        = [char]27
$colorReset    = if ($script:IsPS7) { $PSStyle.Reset } else { "${escape}[0m" }
$defaultTheme  = 'devblackops'
$userThemePath = Get-ThemeStoragePath
$userThemeData = @{
    CurrentIconTheme  = $null
    CurrentColorTheme = $null
    Themes = @{
        Color = @{}
        Icon  = @{}
    }
}

# Import builtin icon/color themes and convert colors to escape sequences
$colorSequences = @{}
$iconThemes     = Import-IconTheme
$colorThemes    = Import-ColorTheme
$colorThemes.GetEnumerator().ForEach({
    $colorSequences[$_.Name] = ConvertTo-ColorSequence -ColorData $_.Value
})

# Load or create default prefs
$prefs = Import-Preferences

# Set current theme
$userThemeData.CurrentIconTheme  = $prefs.CurrentIconTheme
$userThemeData.CurrentColorTheme = $prefs.CurrentColorTheme

# Load user icon and color themes
# We're ignoring the old 'theme.xml' from Terimal-Icons v0.3.1 and earlier
(Get-ChildItem $userThemePath -Filter '*_icon.xml').ForEach({
    try {
        $userIconTheme = Import-CliXml -Path $_.FullName -ErrorAction Stop
        if ($userIconTheme -is [hashtable] -and
            $userIconTheme.ContainsKey('Name') -and $userIconTheme['Name'] -is [string] -and
            $userIconTheme.ContainsKey('Types') -and $userIconTheme['Types'] -is [hashtable]) {
            $userThemeData.Themes.Icon[$userIconTheme.Name] = $userIconTheme
        } else {
            Write-Warning "Skipping invalid icon theme file [$($_.FullName)]"
        }
    } catch {
        Write-Warning "Unable to load icon theme [$($_.FullName)]: $_"
    }
})
(Get-ChildItem $userThemePath -Filter '*_color.xml').ForEach({
    try {
        $userColorTheme = Import-CliXml -Path $_.FullName -ErrorAction Stop
        if ($userColorTheme -is [hashtable] -and
            $userColorTheme.ContainsKey('Name') -and $userColorTheme['Name'] -is [string] -and
            $userColorTheme.ContainsKey('Types') -and $userColorTheme['Types'] -is [hashtable]) {
            $userThemeData.Themes.Color[$userColorTheme.Name] = $userColorTheme
            $colorSequences[$userColorTheme.Name] = ConvertTo-ColorSequence -ColorData $userThemeData.Themes.Color[$userColorTheme.Name]
        } else {
            Write-Warning "Skipping invalid color theme file [$($_.FullName)]"
        }
    } catch {
        Write-Warning "Unable to load color theme [$($_.FullName)]: $_"
    }
})

# Update the builtin themes
$colorThemes.GetEnumerator().ForEach({
    $userThemeData.Themes.Color[$_.Name] = $_.Value
})
$iconThemes.GetEnumerator().ForEach({
    $userThemeData.Themes.Icon[$_.Name] = $_.Value
})

# Save all themes to theme path
$userThemeData.Themes.Color.GetEnumerator().ForEach({
    $colorThemePath = Join-Path $userThemePath "$($_.Name)_color.xml"
    $_.Value | Export-Clixml -Path $colorThemePath -Force
})
$userThemeData.Themes.Icon.GetEnumerator().ForEach({
    $iconThemePath = Join-Path $userThemePath "$($_.Name)_icon.xml"
    $_.Value | Export-Clixml -Path $iconThemePath -Force
})

Save-Preferences -Preferences $prefs

# Export-ModuleMember -Function $public.Basename

Update-FormatData -Prepend ([IO.Path]::Combine($moduleRoot, 'Terminal-Icons.format.ps1xml'))
