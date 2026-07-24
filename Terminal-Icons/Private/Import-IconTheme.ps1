function Import-IconTheme {
    [OutputType([hashtable])]
    [cmdletbinding()]
    param()

    $hash = @{}
    $themeDir = Join-Path $script:moduleRoot 'Data/iconThemes'
    (Get-ChildItem -Path $themeDir -Filter '*.psd1').ForEach({
        $hash.Add($_.Basename, (Import-PowerShellDataFile $_.FullName))
    })
    $hash
}
