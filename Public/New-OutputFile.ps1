function New-OutputFile {
    <#
    .SYNOPSIS
    Function intended for preparing a PowerShell object for output files like reports or logs.

    .DESCRIPTION
    Function intended for preparing a PowerShell custom object what contains e.g. file name for output/create files like reports or log.
    The name is prepared based on prefix, middle name part, suffix, date, etc. with verification if provided path exist and is it writable.

    Returned object contains properties
    - OutputFilePath - to use it please check examples - as a [System.IO.FileInfo]
    - ExitCode
    - ExitCodeDescription

    Exit codes and descriptions
    - 0 = "Everything is fine :-)"
    - 1 = "Provided parent path <PATH> doesn't exist"
    - 2 = "The result name contains unacceptable chars"
    - 3 = "Provided patch <PATH> is not writable"
    - 4 = "The file <PATH>\<FILE_NAME> already exist  - can be overwritten"
    - 5 = "The file <PATH>\<FILE_NAME> already exist  - can't be overwritten"

    .PARAMETER ParentPath
    The folder path what will be used as the parent path for the new created object.
    When non existing path will be provided the error code will be returned.

    By default output files are stored in the current path.

    .PARAMETER OutputFileNamePrefix
    Prefix used for creating output files name

    .PARAMETER OutputFileNameStem
    Part of the name which will be used in midle of output file name

    .PARAMETER OutputFileNameSuffix
    Part of the name which will be used at the end of output file name

    .PARAMETER IncludeDateTimePartInOutputFileName
    Set to TRUE if report file name should contains part based on date and time - format yyyyMMdd-HHmm is used

    .PARAMETER DateTimePartValueInOutputFileName
    Set to date and time which should be used in output file name, by default current date and time is used

    .PARAMETER DateTimePartFormat
    Format string used to format date and time in output file name.

    .PARAMETER OutputFileNameExtension
    Set to extension which need to be used for output file, by default ".txt" is used

    .PARAMETER NamePartsSeparator
    A char used to separate parts in the name, by default "-" is used

    .PARAMETER BreakIfError
    Break function execution if parameters provided for output file creation are not correct or destination file path is not writables

    .PARAMETER Force
    If used the function Doesn't ask for an overwrite decission, assumes that the file can be overwritten

    .EXAMPLE
    (Get-Item env:COMPUTERNAME).Value


    WXDX75

    PS > $FileNeeded = @{
        ParentPath = 'C:\USERS\UserName\';
        OutputFileNamePrefix = 'Messages';
        OutputFileNameStem = (Get-Item env:COMPUTERNAME).Value;
        IncludeDateTimePartInOutputFileName = $true;
        BreakIfError = $true
    }

    PS > $PerServerReportFileMessages = New-OutputFile @FileNeeded

    PS > $PerServerReportFileMessages | Format-List

    OutputFilePath      : C:\users\UserName\Messages-WXDX75-20151021-001205.txt
    ExitCode            : 0
    ExitCodeDescription : Everything is fine :-)

    PS > New-Item -Path $PerServerReportFileMessages.OutputFilePath -ItemType file

    Directory: C:\USERS\UserName

    Mode                LastWriteTime         Length Name
    ----                -------------         ------ ----
    -a----       21/10/2015     00:12              0 Messages-WXDX75-20151021-001205.txt

    The file created on provided parameters.
    Under preparation the file name is created, provided part of names are used, and availability of name (if the file exist now) is checked.

    .EXAMPLE
    $FileNeeded = @{

    ParentPath = 'C:\USERS\UserName\';
        OutputFileNamePrefix = 'Messages';
        OutputFileNameStem = 'COMPUTERNAME';
        IncludeDateTimePartInOutputFileName = $false;
        OutputFileNameExtension = "csv";
        OutputFileNameSuffix = "failed"
    }

    PS > $PerServerReportFileMessages = New-OutputFile @FileNeeded

    PS > $PerServerReportFileMessages.OutputFilePath | Select-Object -Property Name,Extension,Directory | Format-List

    Name      : Messages-COMPUTERNAME-failed.csv
    Extension : .csv
    Directory : C:\USERS\UserName

    PS > ($PerServerReportFileMessages.OutputFilePath).gettype()

    IsPublic IsSerial Name                                     BaseType
    -------- -------- ----                                     --------
    True     True     FileInfo                                 System.IO.FileSystemInfo

    PS > Test-Path ($PerServerReportFileMessages.OutputFilePath)
    False


    The funciton return object what contain the property named OutputFilePath what is the object of type System.IO.FileSystemInfo.

    File is not created.
    Only the object in the memory is prepared.

    .OUTPUTS
    System.Object[]

    .LINK
    https://github.com/it-praktyk/New-OutputObject

    .LINK
    https://www.linkedin.com/in/sciesinskiwojciech

    .NOTES
    AUTHOR: Wojciech Sciesinski, wojciech[at]sciesinski[dot]net
    KEYWORDS: PowerShell, File, FileSystem

    CURRENT VERSION
    - 0.9.8 - 2017-05-06

    HISTORY OF VERSIONS
    https://github.com/it-praktyk/New-OutputObject/CHANGELOG.md

    LICENSE
    Copyright (c) 2016 Wojciech Sciesinski
    This function is licensed under The MIT License (MIT)
    Full license text: https://opensource.org/licenses/MIT
#>

    [cmdletbinding()]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '')]
    [OutputType([System.Object[]])]
    param (
        [parameter(Mandatory = $false)]
        [String]$ParentPath = '.',
        [parameter(Mandatory = $false)]
        [String]$OutputFileNamePrefix = 'Output',
        [parameter(Mandatory = $false)]
        [String]$OutputFileNameStem = $null,
        [parameter(Mandatory = $false)]
        [String]$OutputFileNameSuffix = $null,
        [parameter(Mandatory = $false)]
        [Bool]$IncludeDateTimePartInOutputFileName = $true,
        [parameter(Mandatory = $false)]
        [Nullable[DateTime]]$DateTimePartValueInOutputFileName = $null,
        [Parameter(Mandatory = $false)]
        [String]$DateTimePartFormat = 'yyyyMMdd-HHmmss',
        [parameter(Mandatory = $false)]
        [String]$OutputFileNameExtension = '.txt',
        [parameter(Mandatory = $false)]
        [alias('Separator')]
        [String]$NamePartsSeparator = '-',
        [parameter(Mandatory = $false)]
        [Switch]$BreakIfError,
        [parameter(Mandatory = $false)]
        [Switch]$Force
    )


    $params = @{

        ObjectType                            = 'File'

        ParentPath                            = $ParentPath

        OutputObjectNamePrefix                = $OutputFileNamePrefix

        OutputObjectNameStem                  = $OutputFileNameStem

        OutputObjectNameSuffix                = $OutputFileNameSuffix

        IncludeDateTimePartInOutputObjectName = $IncludeDateTimePartInOutputFileName

        DateTimePartInOutputObjectName        = $DateTimePartValueInOutputFileName

        DateTimePartFormat                    = $DateTimePartFormat

        OutputFileNameExtension               = $OutputFileNameExtension

        NamePartsSeparator                    = $NamePartsSeparator

        BreakIfError                          = $BreakIfError

        Force                                 = $Force

    }

    $Result = New-OutputObject @params

    return $Result
}

# SIG # Begin signature block
# MIIF6QYJKoZIhvcNAQcCoIIF2jCCBdYCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCAlCgFq+hNylKAi
# Q3vWOzhTMQ15pY0PCKgCy3iqpGBdqqCCA0IwggM+MIICJqADAgECAhB7BpXex9vi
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
# hvcNAQkEMSIEIG4kNOHydNCeOkVlHFanxktbouXw/HKaupCyl/XN9VpjMA0GCSqG
# SIb3DQEBAQUABIIBAN8cKMqcWLS3C50aQow+EZPCVoyrfAmKivLgf+P7sGjiiroe
# r4QCSeBZq2TlnEe4hz9tBefO1JSSHRb3Ipeg91I6XTChby8LKFH1m65zqD8rSqUO
# aTENhKrmt9g1Iiv0hQbs5EbvMQlKmBoTkeVJBRu5E04yd757xg1BjzgsBOn+2fOk
# t7RsfeR85JejJTFLVDb93gTs1VuXk4zWz+BD5YyBQcLVwpczuLG7BZa9o8+MTtDv
# wPH39yIVCAe8pD0EtSRjSvJH+xda8Ovz+/NOHiIx6K0QUR95lgt0fZUD1/AVIrIi
# 1esg2BdOnKXkbhwM4zg7gKlEITp7kI2QJj16WZA=
# SIG # End signature block
