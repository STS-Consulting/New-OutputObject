function Get-OverwriteDecision {
<#

    .SYNOPSIS
    Display dialog to user with question about overwrite file/folder.

    .DESCRIPTION
    PowerShell function intended to display dialog to user with a question about overwrite existing file/folder.

    Result/decission is returned as an exit code.

    Exit codes

    - 0 - keep existing
    - 1 - overwrite
    - 2 - cancel was selected

    The function doesn't test if the object

    .PARAMETER Path
    A path - as a string - to an item for what path decision need to be taken.

    .PARAMETER ItemType
    Type of object to overwrite. Used only to display.

    .EXAMPLE

    PS :\> Get-OverwriteDecision -Path C:\Windows\Temp\test.txt  -ItemType file

    Overwrite file
    The file C:\Windows\Temp\test.txt already exist
    [Y] Yes  [N] No  [C] Cancel  [?] Help (default is "Y"): y
    0

    Taking decission from user about overwrite file.

    Returned code means that user took decision to overwrite file.

    .OUTPUTS
    Exit code as an integer number. See description section to find the exit codes descriptions.

    .LINK
    https://github.com/it-praktyk/New-OutputObject

    .LINK
    https://www.linkedin.com/in/sciesinskiwojciech

    .NOTES
    AUTHOR: Wojciech Sciesinski, wojciech[at]sciesinski[dot]net
    KEYWORDS: PowerShell, Dialog

    CURRENT VERSION
    - 0.1.2 - 2017-07-23

    HISTORY OF VERSIONS
    https://github.com/it-praktyk/New-OutputObject/CHANGELOG.md


#>

    param (
        [Parameter(Mandatory = $true)]
        [String]$Path,
        [Parameter(Mandatory = $false)]
        [ValidateSet('File', 'Folder')]
        [String]$ItemType = 'File'
    )

    #Dialog for decision to overwrite
    [String]$Title = "Overwrite {0}" -f $ItemType.ToLower()

    [String]$MessageText = "The {0} {1} already exist" -f $ItemType.ToLower(), $Path

    $yes = New-Object System.Management.Automation.Host.ChoiceDescription "&Yes", `
                      "The folder already exists. Overwrite the existing folder."

    $no = New-Object System.Management.Automation.Host.ChoiceDescription "&No", `
                     "Retain the existing folder."

    $cancel = New-Object System.Management.Automation.Host.ChoiceDescription "&Cancel", `
                         "Cancel."

    $options = [System.Management.Automation.Host.ChoiceDescription[]]($yes, $no, $cancel)

    $Answer = $host.ui.PromptForChoice($Title, $MessageText, $Options, 0)

    Return $Answer

}

# SIG # Begin signature block
# MIIF6QYJKoZIhvcNAQcCoIIF2jCCBdYCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCB1nNBzl4m5s3VG
# 2TBAtCSkyDhIiHHZTwtDlHklJzq42qCCA0IwggM+MIICJqADAgECAhB7BpXex9vi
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
# hvcNAQkEMSIEIAIJLC+OSvRlxsnlN0NREAVl0zCd/mW54Xfr0jEoLEJ4MA0GCSqG
# SIb3DQEBAQUABIIBANruCrb2EVsF6lGwA6A4DEvJOc3bTpLt+sk50JFsvDMCS8Ie
# 0GmjNs9m38kt7acHizeC44PsYTFj1mP0WRaNlC3ZU0H8/RqcMdI9cDJraE2SOC/a
# NIbCj90zH0Yw/XdolOmRMO1iw0hhHgDQ5bozwSpPboWSe853CDC0QdZSzBzOxajK
# E4rf0jEX86qxlXwlQXUxODzWo2dj+haFNzGMdqK575AvRQhvvDq8Mh9N1OvxnPYT
# Hm/hidSMFWrfMqYzds/Ly3d4UZclqoeCMgGhxnJWdRabUKVxxSLEGXfGJi93jsrD
# 94lVK1Mj/WOVpYgolalAEv15BwkeWYg/K4etkDo=
# SIG # End signature block
