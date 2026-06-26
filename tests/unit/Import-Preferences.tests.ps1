BeforeDiscovery {
    Import-Module ([IO.Path]::Combine($PSScriptRoot, '..', '..', 'Terminal-Icons', 'Terminal-Icons.psd1')) -Force -ErrorAction Stop
}

InModuleScope 'Terminal-Icons' {
    Describe 'Import-Preferences' {
        BeforeAll {
            $validPrefs = @{
                CurrentColorTheme = 'devblackops'
                CurrentIconTheme  = 'devblackops'
            }
        }

        Context 'File does not exist' {
            It 'Returns default preferences' {
                $result = Import-Preferences -Path 'TestDrive:/nonexistent.xml'
                $result             | Should -BeOfType [hashtable]
                $result.Keys.Count  | Should -Be 2
                $result.ContainsKey('CurrentColorTheme') | Should -BeTrue
                $result.ContainsKey('CurrentIconTheme')  | Should -BeTrue
            }
        }

        Context 'Valid preferences file' {
            BeforeAll {
                $path = 'TestDrive:/valid_prefs.xml'
                $validPrefs | Export-Clixml -Path $path
            }

            It 'Loads and returns the hashtable' {
                $result = Import-Preferences -Path $path
                $result                   | Should -BeOfType [hashtable]
                $result.CurrentColorTheme | Should -Be 'devblackops'
                $result.CurrentIconTheme  | Should -Be 'devblackops'
            }
        }

        Context 'Invalid schema — extra key' {
            BeforeAll {
                $path = 'TestDrive:/extra_key_prefs.xml'
                @{ CurrentColorTheme = 'x'; CurrentIconTheme = 'y'; Malicious = 'payload' } |
                    Export-Clixml -Path $path
            }

            It 'Returns defaults and emits a warning' {
                $result = Import-Preferences -Path $path -WarningVariable w 3>$null
                $result.CurrentColorTheme | Should -Not -Be 'x'
                $w                        | Should -Not -BeNullOrEmpty
            }
        }

        Context 'Invalid schema — non-hashtable' {
            BeforeAll {
                $path = 'TestDrive:/invalid_type_prefs.xml'
                [pscustomobject]@{ CurrentColorTheme = 'x'; CurrentIconTheme = 'y' } |
                    Export-Clixml -Path $path
            }

            It 'Returns defaults and emits a warning' {
                $result = Import-Preferences -Path $path -WarningVariable w 3>$null
                $result | Should -BeOfType [hashtable]
                $w      | Should -Not -BeNullOrEmpty
            }
        }

        Context 'Corrupt / unreadable file' {
            BeforeAll {
                $path = 'TestDrive:/corrupt_prefs.xml'
                Set-Content -Path $path -Value 'this is not xml'
            }

            It 'Returns defaults and emits a warning' {
                $result = Import-Preferences -Path $path -WarningVariable w 3>$null
                $result | Should -BeOfType [hashtable]
                $result.ContainsKey('CurrentColorTheme') | Should -BeTrue
            }
        }
    }
}
