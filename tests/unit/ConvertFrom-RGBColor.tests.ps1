BeforeDiscovery {
    Import-Module ([IO.Path]::Combine($PSScriptRoot, '..', '..', 'Terminal-Icons', 'Terminal-Icons.psd1')) -Force -ErrorAction Stop
}

InModuleScope 'Terminal-Icons' {
    Describe 'ConvertFrom-RGBColor' {
        BeforeAll {
            $script:_origIsPS7 = $script:IsPS7
        }

        AfterAll {
            $script:IsPS7 = $script:_origIsPS7
        }

        Context 'PS5.1 — raw ANSI escape sequence' {
            BeforeAll { $script:IsPS7 = $false }

            It 'Returns a string containing the RGB values' {
                $result = ConvertFrom-RGBColor -RGB '#FF8C00'
                $result | Should -Match '255'
                $result | Should -Match '140'
                $result | Should -Match '0'
            }

            It 'Accepts hex without leading #' {
                { ConvertFrom-RGBColor -RGB 'FF8C00' } | Should -Not -Throw
            }

            It 'Produces a string starting with ESC[' {
                $esc    = [char]27
                $result = ConvertFrom-RGBColor -RGB '#FF8C00'
                $result | Should -BeLike "${esc}*"
            }
        }

        Context 'PS7 — $PSStyle foreground' {
            BeforeAll { $script:IsPS7 = $true }

            It 'Returns a non-empty string' {
                $result = ConvertFrom-RGBColor -RGB '#FF8C00'
                $result | Should -Not -BeNullOrEmpty
            }

            It 'Does not throw for any valid hex colour' {
                { ConvertFrom-RGBColor -RGB '#000000' } | Should -Not -Throw
                { ConvertFrom-RGBColor -RGB '#FFFFFF' } | Should -Not -Throw
                { ConvertFrom-RGBColor -RGB '#87CEEB' } | Should -Not -Throw
            }
        }
    }
}
