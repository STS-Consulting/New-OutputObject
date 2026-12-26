<#

    .SYNOPSIS
    Pester tests for function Test-CharsInPath

    .LINK
    https://github.com/it-praktyk/New-OutputObject

    .LINK
    https://www.linkedin.com/in/sciesinskiwojciech

    .NOTES
    AUTHOR: Wojciech Sciesinski, wojciech[at]sciesinski[dot]net
    KEYWORDS: PowerShell, FileSystem, Pester

    CURRENT VERSION
    - 0.7.0 - 2017-10-16

    HISTORY OF VERSIONS
    https://github.com/it-praktyk/New-OutputObject/CHANGELOG.md

#>



BeforeAll {
    $sut = 'Test-CharsInPath.ps1'
    $here = $PSScriptRoot
    [String]$PrivateFolderPath = Join-Path -Path $here -ChildPath '..\Private'
    [String]$SutPath = Join-Path -Path $PrivateFolderPath -ChildPath $sut
    . $SutPath
}

[Bool]$VerboseFunctionOutput = $false

Describe 'Test-CharsInPath' {

    Context 'Input is a file or a directory PSObject' {

        $TestFile = New-Item -Path 'TestDrive:' -Name 'TestFile1.txt' -ItemType File

        $TestDir = New-Item -Path 'TestDrive:' -Name 'TestDir1' -ItemType Container

        It 'Input is a directory, SkipCheckCharsInFolderPart' {

            Test-CharsInPath -path $TestDir -SkipCheckCharsInFolderPart | Should -Be 1

        }

        It 'Input is a file, SkipCheckCharsInFileNamePart' {

            Test-CharsInPath -path $TestFile -SkipCheckCharsInFileNamePart | Should -Be 1

        }

    }

    Context 'Input is a string' {


        BeforeAll {
            if ( ($PSVersionTable.ContainsKey('PSEdition')) -and ($PSVersionTable.PSEdition -eq 'Core') -and $ISLinux) {

                #[char]58 = NULL

                [String]$CorrectPathString = '/Temp/Add-GroupsMember.ps1'

                [String]$InCorrectPathString = "/home/user/sett$([char]0)ings/Temp/Add-ADGroupMember.ps1"

                [String]$InCorrectFileNameString = "/home/user/Temp/Add-ADGrou$([char]0)Member.ps1"

                [String]$IncorrectFullPathString = "/usr/sha$([char]0)re/somewhere/Add-ADGroup$([char]0)Member.ps1"

                [String]$IncorrectDirectoryOnly = "/usr/share/loc$([char]0)al/"

                [String]$CorrectDirectoryOnly = '/etc/sysconfig/'

                [String]$IncorrectFileNameOnly = "Test-File-201606$([char]0)08-1315.txt"

                [String]$CorrectFileNameOnly = 'Test-File-20160608-1315.txt'

            } elseif ( ($PSVersionTable.ContainsKey('PSEdition')) -and ($PSVersionTable.PSEdition -eq 'Core') -and $IsMacOS) {

                #[char]58 = ':'

                [String]$CorrectPathString = '/Temp/Add-GroupsMember.ps1'

                [String]$InCorrectPathString = "/home/user/sett$([char]58)ings/Temp/Add-ADGroupMember.ps1"

                [String]$InCorrectFileNameString = "/home/user/Temp/Add-ADGrou$([char]58)Member.ps1"

                [String]$IncorrectFullPathString = "/usr/sha$([char]58)re/somewhere/Add-ADGroup$([char]58)Member.ps1"

                [String]$IncorrectDirectoryOnly = "/usr/share/loc$([char]58)al/"

                [String]$CorrectDirectoryOnly = '/etc/sysconfig/'

                [String]$IncorrectFileNameOnly = "Test-File-201606$([char]58)08-1315.txt"

                [String]$CorrectFileNameOnly = 'Test-File-20160608-1315.txt'

            } elseif ( ($PSVersionTable.ContainsKey('PSEdition')) -and ($PSVersionTable.PSEdition -eq 'Core') -and $IsWindows ) {

                #The differences between 'normal' PowerShell (based on PSEdition: Desktop, PSVersion 5.1.15063.483) and
                #PowerShell Core (based on PSEdition: Core, PSVersion: 6.0.0-beta) are
                #chars UTF8 34, 60, 62 for [System.IO.Path]::GetInvalidPathChars()

                [String]$CorrectPathString = 'C:\Windows\Temp\Add-GroupsMember.ps1'

                [String]$InCorrectPathString = 'C:\Win>dows\Te%mp\Add-ADGroupMember.ps1'

                [String]$InCorrectFileNameString = 'C:\Windows\Temp\Add-ADGrou|p<Member.ps1'

                [String]$IncorrectFullPathString = 'C:\Win>dows\Temp\Add-ADGrou|p<Member.ps1'

                [String]$IncorrectDirectoryOnly = 'C:\AppData\Loc|al\'

                [String]$CorrectDirectoryOnly = 'C:\AppData\Local\'

                [String]$IncorrectFileNameOnly = 'Test-File-201606*08-1315.txt'

                [String]$CorrectFileNameOnly = 'Test-File-20160608-1315.txt'

            }
            #Windows
            else {

                [String]$CorrectPathString = 'C:\Windows\Temp\Add-GroupsMember.ps1'

                [String]$InCorrectPathString = 'C:\Win>dows\Te%mp\Add-ADGroupMember.ps1'

                [String]$InCorrectFileNameString = 'C:\Windows\Temp\Add-ADGrou|p<Member.ps1'

                [String]$IncorrectFullPathString = 'C:\Win>dows\Temp\Add-ADGrou|p<Member.ps1'

                [String]$IncorrectDirectoryOnly = 'C:\AppData\Loc>al\'

                [String]$CorrectDirectoryOnly = 'C:\AppData\Local\'

                [String]$IncorrectFileNameOnly = 'Test-File-201606*08-1315.txt'

                [String]$CorrectFileNameOnly = 'Test-File-20160608-1315.txt'

            }
        }



        It 'Input is string, CorrectPathString' {

            Test-CharsInPath -Path $CorrectPathString -Verbose:$VerboseFunctionOutput | Should -Be 0


        }

        It 'Input is string, SkipCheckCharsInFolderPart, CorrectPathString' {

            Test-CharsInPath -Path $CorrectPathString -SkipCheckCharsInFolderPart -Verbose:$VerboseFunctionOutput | Should -Be 0

        }

        It 'Input is string, SkipCheckCharsInFileNamePart, CorrectPathString' {

            Test-CharsInPath -Path $CorrectPathString -SkipCheckCharsInFileNamePart -Verbose:$VerboseFunctionOutput | Should -Be 0

        }

        It 'Input is string, SkipCheckCharsInFolderPart, IncorrectDirectoryOnly' {

            Test-CharsInPath -Path $IncorrectDirectoryOnly -SkipCheckCharsInFolderPart -Verbose:$VerboseFunctionOutput | Should -Be 1

        }

        It 'Input is string, IncorrectDirectoryOnly' {

            Test-CharsInPath -Path $IncorrectDirectoryOnly -Verbose:$VerboseFunctionOutput | Should -Be 2

        }

        It 'Input is string, CorrectDirectoryOnly only' {

            Test-CharsInPath -Path $CorrectDirectoryOnly -Verbose:$VerboseFunctionOutput | Should -Be 0

        }

        It 'Input is string, SkipCheckCharsInFileNamePart, InCorrectFileNameString' {

            Test-CharsInPath -Path $InCorrectFileNameString -SkipCheckCharsInFileNamePart -Verbose:$VerboseFunctionOutput | Should -Be 0

        }

        It 'Input is string, InCorrectFileNameString' {

            Test-CharsInPath -Path $InCorrectFileNameString -Verbose:$VerboseFunctionOutput | Should -Be 3

        }

        It 'Input is string, SkipCheckCharsInFileNamePart, IncorrectFileNameOnly' {

            Test-CharsInPath -Path $IncorrectFileNameOnly -SkipCheckCharsInFileNamePart -Verbose:$VerboseFunctionOutput | Should -Be 1

        }

        It 'Input is string, IncorrectFileNameOnly only' {

            Test-CharsInPath -Path $IncorrectFileNameOnly -Verbose:$VerboseFunctionOutput | Should -Be 3

        }

        It 'Input is string, SkipCheckCharsInFileNamePart, CorrectFileNameOnly' {

            Test-CharsInPath -Path $CorrectFileNameOnly -SkipCheckCharsInFileNamePart -Verbose:$VerboseFunctionOutput | Should -Be 1

        }

        It 'Input is string, CorrectFileNameOnly only' {

            Test-CharsInPath -Path $CorrectFileNameOnly -Verbose:$VerboseFunctionOutput | Should -Be 0

        }

        It 'Input is string, SkipCheckCharsInFolderPart and SkipCheckCharsInFileNamePart, InCorrectPathString' {

            Test-CharsInPath -Path $CorrectPathString -SkipCheckCharsInFileNamePart -SkipCheckCharsInFolderPart -Verbose:$VerboseFunctionOutput | Should -Be 1

        }

    }

    Context 'Input is other than string or System.IO.X' {

        It 'Input is Int32' {

            [Int]$PathToTest = 23

            { Test-CharsInPath -Path $PathToTest -Verbose:$VerboseFunctionOutput } | Should -Throw

        }

        It 'Input is System.Diagnostics.Process' {

            $PathToTest = Get-Process | Select-Object -First 1

            { Test-CharsInPath -Path $PathToTest -Verbose:$VerboseFunctionOutput } | Should -Throw

        }

    }

}

# SIG # Begin signature block
# MIIF6QYJKoZIhvcNAQcCoIIF2jCCBdYCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCA5OGyJDRFSmBvk
# shq3a4cGJv6MjJshAk7EsXVrzOkIwKCCA0IwggM+MIICJqADAgECAhB7BpXex9vi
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
# aW8hs8b7RGPgeLKyqBlxFRYWO7bAJECUgLZXNugdH/rdIdozx5UAt7tSNiIxggH9
# MIIB+QIBATBLMDcxNTAzBgNVBAMMLEF1dGhlbnRpY29kZSBDb2RlU2lnbmluZ0Nl
# cnQgMjAyNi4xMi4wNy4yMDEzAhB7BpXex9vivk+gom1vcxcRMA0GCWCGSAFlAwQC
# AQUAoIGEMBgGCisGAQQBgjcCAQwxCjAIoAKAAKECgAAwGQYJKoZIhvcNAQkDMQwG
# CisGAQQBgjcCAQQwHAYKKwYBBAGCNwIBCzEOMAwGCisGAQQBgjcCARUwLwYJKoZI
# hvcNAQkEMSIEIN1flsZIXRc6vU8p7CL+hWgJwiEYlTiq0Xk6r8NE/YApMA0GCSqG
# SIb3DQEBAQUABIIBAJOzPVD1rHVasN698YpQH3prlhYqpJORq81igamrdjXc23mr
# Dofh4uRkEkaIBjfjz362hNn2XnofchFFiB0ctITN9yl4NeeseYQJUK+p0oz+PwIC
# qRlzbgMRyCN+H76FXJwQ5M1NJSxyklBZX3TZhQIsgKKSeAUjMWKQfYQRoVzN7jHQ
# fA425iNgF6YQ6hisUkKajFil4lJtuDAsQx65cjCXPtNsAecVwaR/2MN/TG5er1El
# XiEQWSppHw00s+nrJ9QS4n8wvOR53tkyWhptxs2+HW/sAkNE/gOTz26lQzv3g8sv
# Q+f3+anZxniIzCSX70zfYI1gW73PmFVQvhxaS6I=
# SIG # End signature block
