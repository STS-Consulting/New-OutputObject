<#

    .SYNOPSIS
    The PowerShell module New-OutputObject function

    .LINK
    https://github.com/it-praktyk/New-OutputObject

    .LINK
    https://www.linkedin.com/in/sciesinskiwojciech

    .NOTES
    AUTHOR: Wojciech Sciesinski, wojciech[at]sciesinski[dot]net
    KEYWORDS: PowerShell, FileSystem, File, Folder

    CURRENT VERSION
    - 0.3.0 - 2017-10-16

    HISTORY OF VERSIONS
    https://github.com/it-praktyk/New-OutputObject/CHANGELOG.md

#>

Set-StrictMode -Version Latest

#Get public and private function definition files

$PublicFunctions = @(
    'New-OutputFile.ps1'
    'New-OutputFolder.ps1'
    'New-OutputObject.ps1'
)

$PrivateFunctions = @(
    'Get-OverwriteDecision.ps1'
    'Test-CharsInPath.ps1'
)

$PublicValues = $PublicFunctions | ForEach-Object { Join-Path -Path $PSScriptRoot -ChildPath (Join-Path -Path 'Public' -ChildPath $PSItem ) }
$PrivateValues = $PrivateFunctions | ForEach-Object { Join-Path -Path $PSScriptRoot -ChildPath (Join-Path -Path 'Private' -ChildPath $PSItem ) }

#Dot source the files
foreach ($import in @($PublicValues + $PrivateValues)) {
    try {
        Write-Verbose "Import file: $import"
        . $import
    } catch {
        Write-Error -Message "Failed to import file $import : $PSItem"
    }
}

# SIG # Begin signature block
# MIIF6QYJKoZIhvcNAQcCoIIF2jCCBdYCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCBVkwqdv9lw8/mE
# YUou+DUtcF+UjyrXzjKNYWs5FvkmMqCCA0IwggM+MIICJqADAgECAhB7BpXex9vi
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
# hvcNAQkEMSIEIO/jZDo8kPIio64eFry2RvdFqrd6WELkkAG09T+hGUa2MA0GCSqG
# SIb3DQEBAQUABIIBAOTvikhXC8L6WR07sBq67q9I/DMGIpoSmHiXazBPtEWAvf6r
# rtz090mFrjYm2VBS9X9AYvx8dTqB3033l+9tvKF0JZz/Re8XaSf3e4ODBS3aqnv2
# exVSl90hhLjDlSeoELiVQpEvMLbjmqXws2OFiGaDUPPYQGRAE9YRLdwgDLHNUt6T
# JKzi8apnBy3FS8rilm42gGG311/qPqty8PoSCTY8sOV3sXAhoWsp4swS5xssGt04
# jPcmCd8ioI11zEqjACkWSCsblPk2kuo1zoD1XJZOENXVdCoAWOw5WbsohbJKdGNL
# EL3PTVv6bpS/lR7uqUl9mhTSQvHtNq23wlrLF7g=
# SIG # End signature block
