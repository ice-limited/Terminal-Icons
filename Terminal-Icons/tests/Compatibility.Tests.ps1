# Compatibility.Tests.ps1
# Pester tests to verify compatibility of Terminal-Icons on PowerShell 5.1 and 7+

Describe 'Terminal-Icons Compatibility' {
    BeforeAll {
        # Import the module from its root directory
        $moduleRoot = Join-Path $PSScriptRoot '..' '..' 'terminal-icons' 'Terminal-Icons'
        Import-Module "$moduleRoot\Terminal-Icons.psm1" -Force
    }

    Context 'ConvertFrom-RGBColor' {
        It 'Returns an ANSI escape sequence when PSStyle is unavailable' {
            # Simulate PowerShell 5.1 by removing PSStyle variable
            if (Test-Path variable:PSStyle) { Remove-Variable PSStyle -Scope Global -ErrorAction SilentlyContinue }
            $result = ConvertFrom-RGBColor -RGB '#FF6432'
            # Expect ANSI sequence pattern (escape character followed by 38;2;R;G;Bm)
            $result -match "^[\e\[38;2;255;100;50m$" | Should -BeTrue
        }

        It 'Uses PSStyle when available' {
            # Ensure a minimal PSStyle exists (simulating PowerShell 7+)
            if (-not (Test-Path variable:PSStyle)) {
                $PSStyle = [pscustomobject]@{
                    Foreground = [pscustomobject]@{ FromRgb = { param($r,$g,$b) "[FG$($r),$($g),$($b)]" } }
                    Reset = '[Reset]'
                }
            }
            $result = ConvertFrom-RGBColor -RGB '#FF6432'
            $result | Should -Be "[FG255,100,50][Reset]"
        }
    }

    Context 'Get-PSStyleCompatible' {
        It 'Returns $null on PowerShell 5.1' {
            if (Test-Path variable:PSStyle) { Remove-Variable PSStyle -Scope Global -ErrorAction SilentlyContinue }
            $value = Get-PSStyleCompatible -Member Reset
            $value | Should -Be $null
        }

        It 'Returns actual member on PowerShell 7+' {
            # Mock a minimal PSStyle for test
            $PSStyle = [pscustomobject]@{ Reset = '[Reset]' }
            $value = Get-PSStyleCompatible -Member Reset
            $value | Should -Be '[Reset]'
        }
    }
}
