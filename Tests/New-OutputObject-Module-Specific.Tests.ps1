<#

    .SYNOPSIS
    Pester tests to general validation of the New-OutputObject module - e.g. help, PSScriptAnalyzer results, style rules

    .LINK
    https://github.com/it-praktyk/New-OutputObject

    .NOTES
    AUTHOR: Wojciech Sciesinski, wojciech[at]sciesinski[dot]net
    KEYWORDS: PowerShell, Pester, psd1, New-OutputObject

    .LINK
    https://www.linkedin.com/in/sciesinskiwojciech

    CURRENT VERSION
    - 0.9.11 - 2017.10.16

    HISTORY OF VERSIONS
    https://github.com/it-praktyk/New-OutputObject/CHANGELOG.md

#>

$ModuleName = 'New-OutputObject'

$RelativePathToModuleRoot = '{0}{1}..' -f $PSScriptRoot, [System.IO.Path]::DirectorySeparatorChar

$RelativePathToModuleManifest = '{0}{1}{2}.psd1' -f $RelativePathToModuleRoot, [System.IO.Path]::DirectorySeparatorChar, $ModuleName

Describe "General tests for the $ModuleName module" {

    BeforeAll {

        # If BeforeAll fails, Skip everything
        $Global:PSDefaultParameterValues['It:Skip'] = $true

        #Remove module if it's currently loaded
        Get-Module -Name $ModuleName -ErrorAction SilentlyContinue | Remove-Module -Force

        It "$ModuleName should load without error" -Skip:$false {

            { Import-Module -FullyQualifiedName $RelativePathToModuleManifest -Force -Scope Global } | Should -Not -Throw

            Get-Module -Name $ModuleName | Should -Not -Be null

            # Since BeforeAll has passed, set skip to false
            $Global:PSDefaultParameterValues['It:Skip'] = $false

        }

    }

}

#Section mostly based on the blog post http://www.lazywinadmin.com/2016/05/using-pester-to-test-your-comment-based.html
#Author: Fran"ois-Xavier Cat fxcat[at]lazywinadmin[dot]com
#Corrected by Wojciech Sciesinski wojciech[at]sciesinski[dot]net

Describe "Module $ModuleName functions help" -Tags 'Help' {

    $FunctionsList = (Get-Command -Module $ModuleName | Where-Object -FilterScript { $_.CommandType -eq 'Function' } ).Name

    foreach ($Function in $FunctionsList) {

        # Retrieve the Help of the function
        $Help = Get-Help -Name $Function -Full

        #Parsing Notes can be added also
        #$Notes = ($Help.alertSet.alert.text -split '\n')

        # Parse the function using AST
        $AST = [System.Management.Automation.Language.Parser]::ParseInput((Get-Content function:$Function), [ref]$null, [ref]$null)

        Context "$Function - Help" {

            It 'Synopsis' { $help.Synopsis | Should -Not -BeNullOrEmpty }

            It 'Description' { $help.Description | Should -Not -BeNullOrEmpty }

            # Get the parameters declared in the Comment Based Help
            $RiskMitigationParameters = 'Whatif', 'Confirm'
            [String[]]$HelpParameters = $help.parameters.parameter | Where-Object name -NotIn $RiskMitigationParameters

            # Get the parameters declared in the AST PARAM() Block
            [String[]]$ASTParameters = $AST.ParamBlock.Parameters.Name.variablepath.userpath

            It 'Parameter - Compare amount of parameters Help vs AST' {

                $HelpParameters.count -eq $ASTParameters.count | Should -Be $true

            }

            # Parameter Description
            $help.parameters.parameter | ForEach-Object {

                It "Parameter $($_.Name) - Should contains description" {

                    if ($_.description) {
                        $_.description | Should -Not -BeNullOrEmpty
                    }

                }

            }

            # Examples
            It 'Example - Count should be greater than 0' {

                $Help.examples.example.code.count | Should -BeGreaterThan 0

            }

            # Examples - Remarks (small description that comes with the example)
            foreach ($Example in $Help.examples.example) {

                It "Example - Remarks on $($Example.Title)" {

                    if ($null -ne $Example.remarks) {
                        $Example.remarks | Should -Not -BeNullOrEmpty
                    }

                }

            }

        }

    }

}


#Section mostly based on the blog post https://blog.kilasuit.org/2016/03/29/invoking-psscriptanalyzer-in-pester-tests-for-each-rule/
#Author: Ryan Yates ryan[dot]yates[at]kilasuit[dot]org
#Corrected by Wojciech Sciesinski wojciech[at]sciesinski[dot]net

$Here = $PSScriptRoot

$Scripts = Get-ChildItem $(Join-Path -Path $here -ChildPath '..') -Filter '*.ps1' -Recurse | Where-Object { $_.name -notmatch 'Tests.ps1' }

$Modules = Get-ChildItem $(Join-Path -Path $here -ChildPath '..') -Filter '*.psm1' -Recurse

Import-Module -Name PSScriptAnalyzer -ErrorAction Stop

Describe 'PSScriptAnalyzer Compliance' -Tag 'PSScriptAnalyzer' {

    if ($Modules.Count -gt 0) {
        $ModuleTestCases = $Modules | ForEach-Object { @{ Path = $_.FullName; Name = $_.Name } }
        Context 'Modules' {
            It '<Name> should pass PSScriptAnalyzer' -TestCases $ModuleTestCases {
                param($Path, $Name)
                Invoke-ScriptAnalyzer -Path $Path | Should -BeNullOrEmpty
            }
        }
    }

    if ($Scripts.Count -gt 0) {
        $ScriptTestCases = $Scripts | ForEach-Object { @{ Path = $_.FullName; Name = $_.Name } }
        Context 'Scripts' {
            It '<Name> should pass PSScriptAnalyzer' -TestCases $ScriptTestCases {
                param($Path, $Name)
                Invoke-ScriptAnalyzer -Path $Path | Should -BeNullOrEmpty
            }
        }
    }
}


#Style rules based on Pester v. 4.0.2-rc2
Describe 'Style rules' -Tags 'Style' {

    $files = @(
        Get-ChildItem $RelativePathToModuleRoot\* -Include *.ps1, *.psm1
        Get-ChildItem (Join-Path $RelativePathToModuleRoot 'Public') -Include *.ps1, *.psm1 -Recurse
        Get-ChildItem (Join-Path $RelativePathToModuleRoot 'Private') -Include *.ps1, *.psm1 -Recurse
        Get-ChildItem (Join-Path $RelativePathToModuleRoot 'Tests') -Include *.ps1, *.psm1 -Recurse
    )

    It "$ModuleName source files contain no trailing whitespace" {

        $badLines = @(
            foreach ($file in $files) {

                $lines = [System.IO.File]::ReadAllLines($file.FullName)

                $lineCount = $lines.Count

                for ($i = 0; $i -lt $lineCount; $i++) {

                    if ($lines[$i] -match '\s+$') {

                        'File: {0}, Line: {1}' -f $file.FullName, ($i + 1)

                    }

                }

            }

        )

        if ($badLines.Count -gt 0) {

            throw "The following $($badLines.Count) lines contain trailing whitespace: `r`n`r`n$($badLines -join "`r`n")"

        }

    }

    It "$ModuleName source files lines start with a tab character" {

        $badLines = @(

            foreach ($file in $files) {

                $lines = [System.IO.File]::ReadAllLines($file.FullName)

                $lineCount = $lines.Count

                for ($i = 0; $i -lt $lineCount; $i++) {

                    if ($lines[$i] -match '^[  ]*\t|^\t|^\t[  ]*') {

                        'File: {0}, Line: {1}' -f $file.FullName, ($i + 1)

                    }

                }

            }

        )

        if ($badLines.Count -gt 0) {

            throw "The following $($badLines.Count) lines start with a tab character: `r`n`r`n$($badLines -join "`r`n")"

        }

    }

    It "$ModuleName source files all end with a newline" {

        $badFiles = @(

            foreach ($file in $files) {

                $string = [System.IO.File]::ReadAllText($file.FullName)

                if ($string.Length -gt 0 -and $string[-1] -ne "`n") {

                    $file.FullName

                }

            }

        )

        if ($badFiles.Count -gt 0) {

            throw "The following files do not end with a newline: `r`n`r`n$($badFiles -join "`r`n")"

        }

    }

}

# SIG # Begin signature block
# MIIcTQYJKoZIhvcNAQcCoIIcPjCCHDoCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCBC4lsu2Qx4qfGf
# mw9JYjCETh49IF3txvYjmMhbUFcHr6CCFnwwggM+MIICJqADAgECAhB7BpXex9vi
# vk+gom1vcxcRMA0GCSqGSIb3DQEBCwUAMDcxNTAzBgNVBAMMLEF1dGhlbnRpY29k
# ZSBDb2RlU2lnbmluZ0NlcnQgMjAyNi4xMi4wNy4yMDEzMB4XDTI2MTIwODA0MDMw
# MloXDTI3MTIwODA0MjMwMlowNzE1MDMGA1UEAwwsQXV0aGVudGljb2RlIENvZGVT
# aWduaW5nQ2VydCAyMDI2LjEyLjA3LjIwMTMwggEiMA0GCSqGSIb3DQEBAQUAA4IB
# DwAwggEKAoIBAQDsP6povw7nwsiLc8utCgoKD7xxfkqQohNQ9cDzmwvlNSCt/HbA
# QHX0Rs8TOi4NGC32Mv8KuIvympKqz1Isf9VO8I6a9c607DaxGPMrWwqKFNwNPyi8
# uxuPZzkVXxmbiBRZU6nmsSEaDJYPWKFVqBRdlkhbu+a4lkyw+dC/QDtTn+LvPPFX
# dqaip7Oj6bmyt8nrs6wBpjXLGhaMZgvo2guUAg0NBUiXX/Qn2heUEVrcjITNOXY7
# 8pEFRMhh1YCTicblaIaRGucGvR8teKqAi+1+4FctlKbWEBEg9oE1DIaS+Z15ZZuc
# EIzfCyfhOEtSU2GM3NhrJx9kbPhshptwhIv1AgMBAAGjRjBEMA4GA1UdDwEB/wQE
# AwIHgDATBgNVHSUEDDAKBggrBgEFBQcDAzAdBgNVHQ4EFgQUKqAfnNBAWoT6zCKq
# qNDCkhhe6EIwDQYJKoZIhvcNAQELBQADggEBACflBJx9urYyGhLiizBO5dgqSXwv
# SEZoybuOmNJaE15CK58pAiDljN2304NcSWEudPMNvLBmysu95d3gUYHDcmNUVMEk
# OiCUpSYGOTKJ22XOvig1MZo8QA2nHqNdlIY1A3bByb9zYU0B3BlP/VL1jUagy092
# gQ1ZERtmhnbFIxl0ux/JnKzu8H+8pT+zgw0cBtdRLq8mDDzwBL1xIT1Se1eAziCI
# qVnohPXnwPEzFeWiuuCSUnqa2ALMmYuHGwthY6arIKf438KneOU4PrU17VZBmEX8
# aW8hs8b7RGPgeLKyqBlxFRYWO7bAJECUgLZXNugdH/rdIdozx5UAt7tSNiIwggWN
# MIIEdaADAgECAhAOmxiO+dAt5+/bUOIIQBhaMA0GCSqGSIb3DQEBDAUAMGUxCzAJ
# BgNVBAYTAlVTMRUwEwYDVQQKEwxEaWdpQ2VydCBJbmMxGTAXBgNVBAsTEHd3dy5k
# aWdpY2VydC5jb20xJDAiBgNVBAMTG0RpZ2lDZXJ0IEFzc3VyZWQgSUQgUm9vdCBD
# QTAeFw0yMjA4MDEwMDAwMDBaFw0zMTExMDkyMzU5NTlaMGIxCzAJBgNVBAYTAlVT
# MRUwEwYDVQQKEwxEaWdpQ2VydCBJbmMxGTAXBgNVBAsTEHd3dy5kaWdpY2VydC5j
# b20xITAfBgNVBAMTGERpZ2lDZXJ0IFRydXN0ZWQgUm9vdCBHNDCCAiIwDQYJKoZI
# hvcNAQEBBQADggIPADCCAgoCggIBAL/mkHNo3rvkXUo8MCIwaTPswqclLskhPfKK
# 2FnC4SmnPVirdprNrnsbhA3EMB/zG6Q4FutWxpdtHauyefLKEdLkX9YFPFIPUh/G
# nhWlfr6fqVcWWVVyr2iTcMKyunWZanMylNEQRBAu34LzB4TmdDttceItDBvuINXJ
# IB1jKS3O7F5OyJP4IWGbNOsFxl7sWxq868nPzaw0QF+xembud8hIqGZXV59UWI4M
# K7dPpzDZVu7Ke13jrclPXuU15zHL2pNe3I6PgNq2kZhAkHnDeMe2scS1ahg4AxCN
# 2NQ3pC4FfYj1gj4QkXCrVYJBMtfbBHMqbpEBfCFM1LyuGwN1XXhm2ToxRJozQL8I
# 11pJpMLmqaBn3aQnvKFPObURWBf3JFxGj2T3wWmIdph2PVldQnaHiZdpekjw4KIS
# G2aadMreSx7nDmOu5tTvkpI6nj3cAORFJYm2mkQZK37AlLTSYW3rM9nF30sEAMx9
# HJXDj/chsrIRt7t/8tWMcCxBYKqxYxhElRp2Yn72gLD76GSmM9GJB+G9t+ZDpBi4
# pncB4Q+UDCEdslQpJYls5Q5SUUd0viastkF13nqsX40/ybzTQRESW+UQUOsxxcpy
# FiIJ33xMdT9j7CFfxCBRa2+xq4aLT8LWRV+dIPyhHsXAj6KxfgommfXkaS+YHS31
# 2amyHeUbAgMBAAGjggE6MIIBNjAPBgNVHRMBAf8EBTADAQH/MB0GA1UdDgQWBBTs
# 1+OC0nFdZEzfLmc/57qYrhwPTzAfBgNVHSMEGDAWgBRF66Kv9JLLgjEtUYunpyGd
# 823IDzAOBgNVHQ8BAf8EBAMCAYYweQYIKwYBBQUHAQEEbTBrMCQGCCsGAQUFBzAB
# hhhodHRwOi8vb2NzcC5kaWdpY2VydC5jb20wQwYIKwYBBQUHMAKGN2h0dHA6Ly9j
# YWNlcnRzLmRpZ2ljZXJ0LmNvbS9EaWdpQ2VydEFzc3VyZWRJRFJvb3RDQS5jcnQw
# RQYDVR0fBD4wPDA6oDigNoY0aHR0cDovL2NybDMuZGlnaWNlcnQuY29tL0RpZ2lD
# ZXJ0QXNzdXJlZElEUm9vdENBLmNybDARBgNVHSAECjAIMAYGBFUdIAAwDQYJKoZI
# hvcNAQEMBQADggEBAHCgv0NcVec4X6CjdBs9thbX979XB72arKGHLOyFXqkauyL4
# hxppVCLtpIh3bb0aFPQTSnovLbc47/T/gLn4offyct4kvFIDyE7QKt76LVbP+fT3
# rDB6mouyXtTP0UNEm0Mh65ZyoUi0mcudT6cGAxN3J0TU53/oWajwvy8LpunyNDzs
# 9wPHh6jSTEAZNUZqaVSwuKFWjuyk1T3osdz9HNj0d1pcVIxv76FQPfx2CWiEn2/K
# 2yCNNWAcAgPLILCsWKAOQGPFmCLBsln1VWvPJ6tsds5vIy30fnFqI2si/xK4VC0n
# ftg62fC2h5b9W9FcrBjDTZ9ztwGpn1eqXijiuZQwgga0MIIEnKADAgECAhANx6xX
# Bf8hmS5AQyIMOkmGMA0GCSqGSIb3DQEBCwUAMGIxCzAJBgNVBAYTAlVTMRUwEwYD
# VQQKEwxEaWdpQ2VydCBJbmMxGTAXBgNVBAsTEHd3dy5kaWdpY2VydC5jb20xITAf
# BgNVBAMTGERpZ2lDZXJ0IFRydXN0ZWQgUm9vdCBHNDAeFw0yNTA1MDcwMDAwMDBa
# Fw0zODAxMTQyMzU5NTlaMGkxCzAJBgNVBAYTAlVTMRcwFQYDVQQKEw5EaWdpQ2Vy
# dCwgSW5jLjFBMD8GA1UEAxM4RGlnaUNlcnQgVHJ1c3RlZCBHNCBUaW1lU3RhbXBp
# bmcgUlNBNDA5NiBTSEEyNTYgMjAyNSBDQTEwggIiMA0GCSqGSIb3DQEBAQUAA4IC
# DwAwggIKAoICAQC0eDHTCphBcr48RsAcrHXbo0ZodLRRF51NrY0NlLWZloMsVO1D
# ahGPNRcybEKq+RuwOnPhof6pvF4uGjwjqNjfEvUi6wuim5bap+0lgloM2zX4kftn
# 5B1IpYzTqpyFQ/4Bt0mAxAHeHYNnQxqXmRinvuNgxVBdJkf77S2uPoCj7GH8BLux
# BG5AvftBdsOECS1UkxBvMgEdgkFiDNYiOTx4OtiFcMSkqTtF2hfQz3zQSku2Ws3I
# fDReb6e3mmdglTcaarps0wjUjsZvkgFkriK9tUKJm/s80FiocSk1VYLZlDwFt+cV
# FBURJg6zMUjZa/zbCclF83bRVFLeGkuAhHiGPMvSGmhgaTzVyhYn4p0+8y9oHRaQ
# T/aofEnS5xLrfxnGpTXiUOeSLsJygoLPp66bkDX1ZlAeSpQl92QOMeRxykvq6gby
# lsXQskBBBnGy3tW/AMOMCZIVNSaz7BX8VtYGqLt9MmeOreGPRdtBx3yGOP+rx3rK
# WDEJlIqLXvJWnY0v5ydPpOjL6s36czwzsucuoKs7Yk/ehb//Wx+5kMqIMRvUBDx6
# z1ev+7psNOdgJMoiwOrUG2ZdSoQbU2rMkpLiQ6bGRinZbI4OLu9BMIFm1UUl9Vne
# Ps6BaaeEWvjJSjNm2qA+sdFUeEY0qVjPKOWug/G6X5uAiynM7Bu2ayBjUwIDAQAB
# o4IBXTCCAVkwEgYDVR0TAQH/BAgwBgEB/wIBADAdBgNVHQ4EFgQU729TSunkBnx6
# yuKQVvYv1Ensy04wHwYDVR0jBBgwFoAU7NfjgtJxXWRM3y5nP+e6mK4cD08wDgYD
# VR0PAQH/BAQDAgGGMBMGA1UdJQQMMAoGCCsGAQUFBwMIMHcGCCsGAQUFBwEBBGsw
# aTAkBggrBgEFBQcwAYYYaHR0cDovL29jc3AuZGlnaWNlcnQuY29tMEEGCCsGAQUF
# BzAChjVodHRwOi8vY2FjZXJ0cy5kaWdpY2VydC5jb20vRGlnaUNlcnRUcnVzdGVk
# Um9vdEc0LmNydDBDBgNVHR8EPDA6MDigNqA0hjJodHRwOi8vY3JsMy5kaWdpY2Vy
# dC5jb20vRGlnaUNlcnRUcnVzdGVkUm9vdEc0LmNybDAgBgNVHSAEGTAXMAgGBmeB
# DAEEAjALBglghkgBhv1sBwEwDQYJKoZIhvcNAQELBQADggIBABfO+xaAHP4HPRF2
# cTC9vgvItTSmf83Qh8WIGjB/T8ObXAZz8OjuhUxjaaFdleMM0lBryPTQM2qEJPe3
# 6zwbSI/mS83afsl3YTj+IQhQE7jU/kXjjytJgnn0hvrV6hqWGd3rLAUt6vJy9lMD
# PjTLxLgXf9r5nWMQwr8Myb9rEVKChHyfpzee5kH0F8HABBgr0UdqirZ7bowe9Vj2
# AIMD8liyrukZ2iA/wdG2th9y1IsA0QF8dTXqvcnTmpfeQh35k5zOCPmSNq1UH410
# ANVko43+Cdmu4y81hjajV/gxdEkMx1NKU4uHQcKfZxAvBAKqMVuqte69M9J6A47O
# vgRaPs+2ykgcGV00TYr2Lr3ty9qIijanrUR3anzEwlvzZiiyfTPjLbnFRsjsYg39
# OlV8cipDoq7+qNNjqFzeGxcytL5TTLL4ZaoBdqbhOhZ3ZRDUphPvSRmMThi0vw9v
# ODRzW6AxnJll38F0cuJG7uEBYTptMSbhdhGQDpOXgpIUsWTjd6xpR6oaQf/DJbg3
# s6KCLPAlZ66RzIg9sC+NJpud/v4+7RWsWCiKi9EOLLHfMR2ZyJ/+xhCx9yHbxtl5
# TPau1j/1MIDpMPx0LckTetiSuEtQvLsNz3Qbp7wGWqbIiOWCnb5WqxL3/BAPvIXK
# UjPSxyZsq8WhbaM2tszWkPZPubdcMIIG7TCCBNWgAwIBAgIQCE/cM09+RU7bww+P
# +ZIYNTANBgkqhkiG9w0BAQsFADBpMQswCQYDVQQGEwJVUzEXMBUGA1UEChMORGln
# aUNlcnQsIEluYy4xQTA/BgNVBAMTOERpZ2lDZXJ0IFRydXN0ZWQgRzQgVGltZVN0
# YW1waW5nIFJTQTQwOTYgU0hBMjU2IDIwMjUgQ0ExMB4XDTI2MDgwNTAwMDAwMFoX
# DTM3MTEwNDIzNTk1OVowYzELMAkGA1UEBhMCVVMxFzAVBgNVBAoTDkRpZ2lDZXJ0
# LCBJbmMuMTswOQYDVQQDEzJEaWdpQ2VydCBTSEEyNTYgUlNBNDA5NiBUaW1lc3Rh
# bXAgUmVzcG9uZGVyIDIwMjYgMTCCAiIwDQYJKoZIhvcNAQEBBQADggIPADCCAgoC
# ggIBALZ7pvLJ/s1K+NSbTGWz/TjGMPh8CQ6RucZCLv5anHzWJjF/NWJrFIhy24fc
# pKXlgRiky4WAawDfU3YP0BMxt9l3Dm5oCG5Z69AqEN1kgHg2epx+l+lZBcmJCcN0
# ASURML5uFIS80sZsDwO3BSkUxDjLJhBI+qiZP3aixAC/qEGLjsBNlLol9VZ7pfGE
# XiMlneJIC5/YKuizVzNFKZZEeoy/0B8Zm+nzKBgSWG52lCO1w+nCg6XpCtklTJXe
# Ig283hw7TmmsZXR+SMbjbrEOvZ3fP2VxIgeR28Y90ZStd3F9VuA5RVynb/whITPA
# o9b75Zr4Ta6Mj3URm26QZYMn/FnbuTegcoRcFEZ9FOqM5T6MTdtr/n74lIT/ug0e
# eOzmZ6QTFg33otX+bFRsIolvykE1jive4PuESaT8zzVeFWDAMDtozNgLctkGD1Zj
# kEyZtJrLl5ya0m5doH/ScpaZCZVl6pNUOCybMc/kxC6EAmSJY24L0yYKD1Nkddsn
# b/ItVKi/2nXpQNMu1PT5prW83vV8d67WowuUs0HdY4H8AMLGvdL/WHEj3ZnqMqAQ
# QP9u3Ai9t+5eQ02GDwy0ODjdzi0xlp70W+ow63/0++YDEX1M0iwgUHwbrJvfpklk
# ZQvw3+kv3vUPItdwroczk9icflf55W1zOEKAcJVAIXpcMCU9AgMBAAGjggGVMIIB
# kTAMBgNVHRMBAf8EAjAAMB0GA1UdDgQWBBQUyWOKMC7USvtulPPm40B+9ezN4jAf
# BgNVHSMEGDAWgBTvb1NK6eQGfHrK4pBW9i/USezLTjAOBgNVHQ8BAf8EBAMCB4Aw
# FgYDVR0lAQH/BAwwCgYIKwYBBQUHAwgwgZUGCCsGAQUFBwEBBIGIMIGFMCQGCCsG
# AQUFBzABhhhodHRwOi8vb2NzcC5kaWdpY2VydC5jb20wXQYIKwYBBQUHMAKGUWh0
# dHA6Ly9jYWNlcnRzLmRpZ2ljZXJ0LmNvbS9EaWdpQ2VydFRydXN0ZWRHNFRpbWVT
# dGFtcGluZ1JTQTQwOTZTSEEyNTYyMDI1Q0ExLmNydDBfBgNVHR8EWDBWMFSgUqBQ
# hk5odHRwOi8vY3JsMy5kaWdpY2VydC5jb20vRGlnaUNlcnRUcnVzdGVkRzRUaW1l
# U3RhbXBpbmdSU0E0MDk2U0hBMjU2MjAyNUNBMS5jcmwwIAYDVR0gBBkwFzAIBgZn
# gQwBBAIwCwYJYIZIAYb9bAcBMA0GCSqGSIb3DQEBCwUAA4ICAQCNxTphHp1SCt+Z
# rAmAfn0oQLFr0mLywSLaDXQIENoyKqxrFbJblzCVP/pkXmwXOdrOpWygLzlT12os
# 5ipDCy35RBCg2UMeApEtrfGhz45F4Wt4WGdNdIbRWt3YTYJmpR+b7lr4d7Uwn+H6
# 00u4D7RnOGf8Wj4UNgAdZkfHhHv1mx9EVh71SJelcEN/oORSjXzdjfw1iZH9d8Nh
# /thn6hH23d+VsPAr6GAYyzSA02nXD1nYLI7Ijmiv+xLCiYC41DSFYL3GhTiy0Pxp
# awPtGRyaBVGzq+UiTfM8pD7KVyF5aQyWP4KhVGUUTnmm/RlYJoW3TiXA/+t0YcT2
# oRVBm3JETjajHug2AL+v5jhtKVnd3D0rbHXEu27o+Q8p4sEWPMqKDB+qbceb6T/6
# WcwTwXmQ9lOCLLYcsQeSWmvKqzpAec9etE14jOQAzLKWdE3w/TCaKtLRaRT7LCkR
# YVnhA2D73FLje1O5b3HR5eHs0NzU/+xX7NbEdcofy0W3Wdwd1XOqtlpg/JgwtKfZ
# M5dqO94lbUveOiJBI+xZEbGRsMNbXmMREUTgu+Oca7Y73MPWcslIx2VhkSKSXjDb
# D6rgg39H5Mh7QfieAIjWagkJNt68Yfim6cjEzVSiLSeZfdkr5dtFPTW6jATlWJdY
# eeDRGCyatf8R1hSjzSvdN8yWQPT9gzGCBScwggUjAgEBMEswNzE1MDMGA1UEAwws
# QXV0aGVudGljb2RlIENvZGVTaWduaW5nQ2VydCAyMDI2LjEyLjA3LjIwMTMCEHsG
# ld7H2+K+T6CibW9zFxEwDQYJYIZIAWUDBAIBBQCggYQwGAYKKwYBBAGCNwIBDDEK
# MAigAoAAoQKAADAZBgkqhkiG9w0BCQMxDAYKKwYBBAGCNwIBBDAcBgorBgEEAYI3
# AgELMQ4wDAYKKwYBBAGCNwIBFTAvBgkqhkiG9w0BCQQxIgQgRsk49n/WSQZAOdbg
# 6hgv3aumLR1UtH7pAxYXC9/GriUwDQYJKoZIhvcNAQEBBQAEggEApylhqq0NIo8R
# BpRePK0JaiGgcLxaY4khsKYzPAnJOHG5pIt1eNAbNUaMW/ow4H5UMrtxZCakvaFp
# NJG3v5JuEs1ww3M8CLinAxTY6OlbuwkkRYunTGU3ZWHrPBKMHXFPf1MeOmSL7W7T
# NuPjzF74QRkk+QMwiAKg0JsnFk+nli+uTMxx5CdGpozWXdxKKobR/VenfHXUP7/z
# tAb20KrsQkQWoGdUfeV3cPP7IGpPU9phly8A5qfwGXx0rWbUW0MaZHJBHQpebiKY
# Qz43SkVVl8km2tX8MvxzRhTLfYeVKMYl4P5V3GxAGbj7NPbcoHyDc5bG6PTsD5/5
# 7CI8vRgaNaGCAyYwggMiBgkqhkiG9w0BCQYxggMTMIIDDwIBATB9MGkxCzAJBgNV
# BAYTAlVTMRcwFQYDVQQKEw5EaWdpQ2VydCwgSW5jLjFBMD8GA1UEAxM4RGlnaUNl
# cnQgVHJ1c3RlZCBHNCBUaW1lU3RhbXBpbmcgUlNBNDA5NiBTSEEyNTYgMjAyNSBD
# QTECEAhP3DNPfkVO28MPj/mSGDUwDQYJYIZIAWUDBAIBBQCgaTAYBgkqhkiG9w0B
# CQMxCwYJKoZIhvcNAQcBMBwGCSqGSIb3DQEJBTEPFw0yNjEyMjYwMTMwMzdaMC8G
# CSqGSIb3DQEJBDEiBCAOqCkesyYy5qE6wOQ9nlLdW1bPcKhkEYZBuMBZOwW/IjAN
# BgkqhkiG9w0BAQEFAASCAgAatyom6AhhzMngoYH/0eApVmNpXNb76Y4BE3Vpj9Rl
# Utvj/1DvZK859qX61E66+174rgn3dZYvvO4i6LUqCz+zNCvxwgTdVAO8AWhyqei/
# BwFGzMN88tcPrhsPZJNjOD3FhCcxp4FOiWTeH9FYeF3fos67IhEEvcgUzhcQdz7v
# dka3kU9cov4obmU6tbYknAvNJMDDLy41WtGUJShJq8ffWqs62MsQ8UErMceunxIh
# BCFVtNaXD235vH1OINRJ2FOMaMrEqMhimuwkIJ34cR4qoXsmq39eEuLZQnQeP2fK
# Je4pK1sX+jH6HESxba1I27SzNnDQgDVjxzHtzKpjdfp6+fLdn9Rm/Pwgi7MZ9Tnc
# HBVhBItktBXrkUvnWWUloQvEiSeKi8H1ov1U+vTeC9CFYNSGO7cpQEVnqzvMzmta
# G95/nTbvTzRkFJQTEzHV8yMXXSugyP4BVSMcf01heXfaSDjuzi5PAuBDMgduF2UD
# 9HdVYKQEnIggrLuFk+TATdmKZCJtq6+eOXlWbWQzl/C1tUUeeFZx3NlJLeFjNvoC
# dtLvnnMItk5Fk5efm/uNzhu8/C5WfJ1wm9dzAvYHKQBn+7mNG3k7dTbvAHN5cVkq
# ENyjZyPpf9ILTAF0a8v+H/fgHlUntTgXS2fK8bRschdq6T2OEd/X7wD4Hrr30du7
# 5A==
# SIG # End signature block
