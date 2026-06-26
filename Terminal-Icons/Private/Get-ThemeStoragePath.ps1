function Get-ThemeStoragePath {
    [OutputType([string])]
    [CmdletBinding()]
    param()

    # $IsLinux / $IsMacOS are automatic variables only in PS6+; on PS5.1 they are undefined ($null = falsy)
    if ($script:IsPS7 -and ($IsLinux -or $IsMacOS)) {
        $rawPath = $env:XDG_CONFIG_HOME
        if ([string]::IsNullOrWhiteSpace($rawPath)) {
            $basePath = [IO.Path]::Combine($HOME, '.config')
        } elseif (-not [IO.Path]::IsPathRooted($rawPath)) {
            Write-Warning "XDG_CONFIG_HOME '$rawPath' is not an absolute path; falling back to ~/.config"
            $basePath = [IO.Path]::Combine($HOME, '.config')
        } else {
            $basePath = [IO.Path]::GetFullPath($rawPath)
        }
    } else {
        $basePath = $env:APPDATA
        if ([string]::IsNullOrWhiteSpace($basePath)) {
            $basePath = [Environment]::GetFolderPath('ApplicationData')
        }
    }

    if ([string]::IsNullOrWhiteSpace($basePath)) {
        throw 'Unable to determine a valid theme storage path.'
    }

    $storagePath = [IO.Path]::GetFullPath([IO.Path]::Combine($basePath, 'powershell', 'Community', 'Terminal-Icons'))
    if (-not (Test-Path -LiteralPath $storagePath)) {
        New-Item -Path $storagePath -ItemType Directory -Force | Out-Null
    }
    $storagePath
}
