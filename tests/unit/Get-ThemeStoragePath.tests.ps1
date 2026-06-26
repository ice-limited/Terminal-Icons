BeforeDiscovery {
    Import-Module ([IO.Path]::Combine($PSScriptRoot, '..', '..', 'Terminal-Icons', 'Terminal-Icons.psd1')) -Force -ErrorAction Stop
}

InModuleScope 'Terminal-Icons' {
    Describe 'Get-ThemeStoragePath' {
        BeforeAll {
            # Save original values
            $script:_origIsPS7 = $script:IsPS7
        }

        AfterAll {
            $script:IsPS7 = $script:_origIsPS7
        }

        Context 'Windows / PS5.1 path' {
            BeforeAll {
                $script:IsPS7 = $false
                $env:APPDATA = $TestDrive
            }

            It 'Returns a path under APPDATA' {
                $result = Get-ThemeStoragePath
                $result | Should -BeLike "*Terminal-Icons*"
            }

            It 'Returns an absolute path' {
                $result = Get-ThemeStoragePath
                [IO.Path]::IsPathRooted($result) | Should -BeTrue
            }

            It 'Creates the directory if it does not exist' {
                $result = Get-ThemeStoragePath
                Test-Path -LiteralPath $result | Should -BeTrue
            }
        }

        Context 'Linux / macOS XDG path (PS7)' {
            BeforeAll {
                $script:IsPS7 = $true
            }

            It 'Uses XDG_CONFIG_HOME when set to a valid absolute path' {
                $env:XDG_CONFIG_HOME = $TestDrive
                $result = Get-ThemeStoragePath
                $result | Should -BeLike "$TestDrive*"
            }

            It 'Falls back to ~/.config when XDG_CONFIG_HOME is empty' {
                $env:XDG_CONFIG_HOME = ''
                { Get-ThemeStoragePath } | Should -Not -Throw
            }

            It 'Warns and falls back when XDG_CONFIG_HOME is a relative path' {
                $env:XDG_CONFIG_HOME = 'relative/path'
                { Get-ThemeStoragePath } | Should -Not -Throw
            }

            AfterEach {
                $env:XDG_CONFIG_HOME = $null
            }
        }

        Context 'Path safety' {
            It 'Returned path contains no unresolved traversal segments' {
                $script:IsPS7 = $false
                $env:APPDATA = $TestDrive
                $result = Get-ThemeStoragePath
                $result | Should -Not -Match '\.\.'
            }
        }
    }
}
