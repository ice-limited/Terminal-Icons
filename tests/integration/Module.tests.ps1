Describe 'Terminal-Icons module integration' {
    BeforeAll {
        $modulePath = [IO.Path]::Combine($PSScriptRoot, '..', '..', 'Terminal-Icons', 'Terminal-Icons.psd1')
        Import-Module $modulePath -Force -ErrorAction Stop
    }

    AfterAll {
        Remove-Module Terminal-Icons -ErrorAction SilentlyContinue
    }

    Context 'Module loads correctly' {
        It 'Imports without error' {
            Get-Module Terminal-Icons | Should -Not -BeNullOrEmpty
        }

        It 'Exports all expected public functions' {
            $expected = @(
                'Add-TerminalIconsColorTheme'
                'Add-TerminalIconsIconTheme'
                'Format-TerminalIcons'
                'Get-TerminalIconsColorTheme'
                'Get-TerminalIconsGlyphs'
                'Get-TerminalIconsIconTheme'
                'Get-TerminalIconsTheme'
                'Invoke-TerminalIconsThemeMigration'
                'Remove-TerminalIconsTheme'
                'Set-TerminalIconsIcon'
                'Set-TerminalIconsTheme'
                'Show-TerminalIconsTheme'
            )
            $exported = (Get-Module Terminal-Icons).ExportedFunctions.Keys
            foreach ($fn in $expected) {
                $exported | Should -Contain $fn
            }
        }

        It 'Does not export private functions' {
            $exported = (Get-Module Terminal-Icons).ExportedFunctions.Keys
            $exported | Should -Not -Contain 'Get-ThemeStoragePath'
            $exported | Should -Not -Contain 'ConvertFrom-RGBColor'
            $exported | Should -Not -Contain 'Import-Preferences'
            $exported | Should -Not -Contain 'Resolve-Icon'
        }
    }

    Context 'Theme retrieval' {
        It 'Get-TerminalIconsTheme returns a PSCustomObject' {
            $theme = Get-TerminalIconsTheme
            $theme | Should -BeOfType [System.Management.Automation.PSCustomObject]
        }

        It 'Get-TerminalIconsColorTheme returns a hashtable' {
            $result = Get-TerminalIconsColorTheme
            $result | Should -BeOfType [hashtable]
        }

        It 'Get-TerminalIconsIconTheme returns a hashtable' {
            $result = Get-TerminalIconsIconTheme
            $result | Should -BeOfType [hashtable]
        }

        It 'Default devblackops color theme is present' {
            $themes = Get-TerminalIconsColorTheme
            $themes.ContainsKey('devblackops') | Should -BeTrue
        }

        It 'Default devblackops icon theme is present' {
            $themes = Get-TerminalIconsIconTheme
            $themes.ContainsKey('devblackops') | Should -BeTrue
        }
    }

    Context 'Glyphs' {
        It 'Get-TerminalIconsGlyphs returns entries' {
            $glyphs = Get-TerminalIconsGlyphs
            @($glyphs).Count | Should -BeGreaterThan 100
        }
    }

    Context 'File formatting' {
        BeforeAll {
            $testFile   = New-Item -Path "TestDrive:/test.txt"   -ItemType File   -Force
            $testFolder = New-Item -Path "TestDrive:/testfolder" -ItemType Directory -Force
        }

        It 'Format-TerminalIcons returns a non-empty string for a file' {
            $result = $testFile | Format-TerminalIcons
            $result | Should -Not -BeNullOrEmpty
            $result | Should -BeOfType [string]
        }

        It 'Format-TerminalIcons returns a non-empty string for a directory' {
            $result = $testFolder | Format-TerminalIcons
            $result | Should -Not -BeNullOrEmpty
            $result | Should -BeOfType [string]
        }

        It 'Formatted output contains the item name' {
            $result = $testFile | Format-TerminalIcons
            $result | Should -BeLike "*test.txt*"
        }
    }

    Context 'Show-TerminalIconsTheme' {
        It 'Produces output without throwing' {
            { Show-TerminalIconsTheme } | Should -Not -Throw
        }
    }
}
