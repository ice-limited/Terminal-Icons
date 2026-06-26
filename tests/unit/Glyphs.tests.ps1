InModuleScope 'Terminal-Icons' {
    Describe 'Glyph integrity' {
        BeforeAll {
            $modulePath = [IO.Path]::Combine($PSScriptRoot, '..', '..', 'Terminal-Icons', 'Terminal-Icons.psd1')
            Import-Module $modulePath -Force -ErrorAction Stop

            $glyphsPath   = [IO.Path]::Combine($PSScriptRoot, '..', '..', 'Terminal-Icons', 'Data', 'glyphs.ps1')
            $glyphsData   = . $glyphsPath
            $themeDir     = [IO.Path]::Combine($PSScriptRoot, '..', '..', 'Terminal-Icons', 'Data', 'iconThemes')
        }

        It 'glyphs.ps1 contains more than 100 entries' {
            $glyphsData.Count | Should -BeGreaterThan 100
        }

        It 'All glyph values are single non-empty characters' {
            $bad = $glyphsData.GetEnumerator() | Where-Object { $_.Value.Length -ne 1 }
            $bad | Should -BeNullOrEmpty
        }

        It 'No glyph names use the deprecated nf-mdi- prefix (Nerd Font v2)' {
            $v2 = $glyphsData.Keys | Where-Object { $_ -like 'nf-mdi-*' }
            $v2 | Should -BeNullOrEmpty
        }

        It 'Every glyph referenced by icon themes exists in glyphs.ps1' {
            $missing = @()
            Get-ChildItem $themeDir -Filter '*.psd1' | ForEach-Object {
                $content = Get-Content $_.FullName -Raw
                [regex]::Matches($content, "=\s*'(nf-[^']+)'") |
                    ForEach-Object { $_.Groups[1].Value } |
                    Sort-Object -Unique |
                    Where-Object { -not $glyphsData.ContainsKey($_) } |
                    ForEach-Object { $missing += "$($_.Name):$_" }
            }
            $missing | Should -BeNullOrEmpty
        }

        It 'Get-TerminalIconsGlyphs returns the same count as glyphs.ps1' {
            $exported = @(Get-TerminalIconsGlyphs)
            $exported.Count | Should -Be $glyphsData.Count
        }
    }
}
