function Import-ColorTheme {
    [OutputType([hashtable])]
    [cmdletbinding()]
    param()

    $hash = @{}
    $themeDir = Join-Path $script:moduleRoot 'Data/colorThemes'
    (Get-ChildItem -Path $themeDir -Filter '*.psd1').ForEach({
        $colorData = Import-PowerShellDataFile $_.FullName
        if ($colorData -and $colorData.Name) {
            $hash[$colorData.Name] = $colorData
            $hash[$colorData.Name].Types.Directories[''] = $script:colorReset
            $hash[$colorData.Name].Types.Files['']       = $script:colorReset
        }
    })
    $hash
}
