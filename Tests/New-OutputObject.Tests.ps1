<#
    .SYNOPSIS
    Pester tests to validate the New-OutputObject.ps1 function

    .LINK
    https://github.com/it-praktyk/New-OutputObject

    .NOTES
    AUTHOR: Wojciech Sciesinski, wojciech[at]sciesinski[dot]net
    KEYWORDS: PowerShell, Pester, psd1, New-OutputObject, New-OutputObject

    CURRENT VERSION
    - 0.9.13 - 2017-05-01

    HISTORY OF VERSIONS
    https://github.com/it-praktyk/New-OutputObject/CHANGELOG.md

#>

$ModuleName = 'New-OutputObject'

$VerboseInternal = $false

if (-not $TestDrive) { $TestDrive = $Env:TEMP }

#Provided path asume that your module manifest (a file with the psd1 extension) exists in the parent directory for directory where the current test script is stored
$RelativePathToModuleManifest = '{0}{2}..{2}{1}.psd1' -f $PSScriptRoot, $ModuleName, [System.IO.Path]::DirectorySeparatorChar

#Remove module if it's currently loaded
Get-Module -Name $ModuleName -ErrorAction SilentlyContinue | Remove-Module

Import-Module -FullyQualifiedName $RelativePathToModuleManifest -Force -Scope Global

$FunctionName = 'New-OutputObject'

$ObjectTypes = @('File', 'Folder')

foreach ($ObjectType in $ObjectTypes) {

    Describe "Tests for $FunctionName and the ObjectType [$ObjectType]" {

        BeforeEach {
            $LocationAtBegin = Get-Location
            Set-Location $TestDrive

            if ($ObjectType -eq 'File') {
                $ItemTypeLower = 'file'
                $ExpectedObjectType = [System.IO.FileInfo]
                [System.String]$DateTimeFormatToMock = 'yyyyMMdd-HHmmss'

                if ( ($PSVersionTable.ContainsKey('PSEdition')) -and ($PSVersionTable.PSEdition -eq 'Core') -and $ISLinux) {
                    [String]$IncorrectFileNameOnly = "Test-File-201606$([char]0)08-1315.txt"
                    [String]$IncorrectDateTimeFormat = 'yyyy/MM/dd-HH:mm:ss'
                } elseif ( ($PSVersionTable.ContainsKey('PSEdition')) -and ($PSVersionTable.PSEdition -eq 'Core') -and $IsMacOS) {
                    [String]$IncorrectFileNameOnly = "Test-File-201606$([char]58)08-1315.txt"
                    [String]$IncorrectDateTimeFormat = 'yyyyMMdd-HH:mm:ss'
                } else {
                    [String]$IncorrectFileNameOnly = 'Test-File-201606*08-1315.txt'
                    [String]$IncorrectDateTimeFormat = 'yyyyMMdd-HH:mm:ss'
                }

            } else {
                $ItemTypeLower = 'folder'
                $ExpectedObjectType = [System.IO.DirectoryInfo]
                [System.String]$DateTimeObjectToMock = 'yyyyMMdd'

                if ( ($PSVersionTable.ContainsKey('PSEdition')) -and ($PSVersionTable.PSEdition -eq 'Core') -and $ISLinux) {
                    [String]$IncorrectDirectoryOnly = "/usr/share/loc$([char]0)al/"
                    [String]$IncorrectDateTimeFormat = 'yyyy/MM/dd-HH:mm:ss'
                } elseif ( ($PSVersionTable.ContainsKey('PSEdition')) -and ($PSVersionTable.PSEdition -eq 'Core') -and $IsMacOS) {
                    [String]$IncorrectDirectoryOnly = "/usr/share/loc$([char]58)al/"
                    [String]$IncorrectDateTimeFormat = 'yyyy-MM-dd-HH:mm:ss'
                } elseif ( ($PSVersionTable.ContainsKey('PSEdition')) -and ($PSVersionTable.PSEdition -eq 'Core') -and $IsWindows) {
                    #chars UTF8 34, 60,62 for [System.IO.Path]::GetInvalidPathChars()
                    [String]$IncorrectDirectoryOnly = 'C:\AppData\Loc|al\'
                    [String]$IncorrectDateTimeFormat = 'yyyy-MM-dd-HH|mm:ss'
                } else {
                    [String]$IncorrectDirectoryOnly = 'C:\AppData\Loc>al\'
                    [String]$IncorrectDateTimeFormat = 'yyyy-MM-dd-HH>mm:ss'
                }
            }
        }

        $ContextName = 'run without parameters'

        Context "Function $FunctionName - $ContextName" {

            if ($ObjectType -eq 'File') {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108-000002' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108-000002.txt'

                $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal

            } else {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108'

                $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal

            }

            $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType

            It "Function $FunctionName - $ContextName - OutputObjectPath - an object type" {

                $Result.OutputObjectPath | Should -BeOfType $ExpectedObjectType

                $ResultProxyFunction.OutputObjectPath | Should -BeOfType $ExpectedObjectType
            }

            It "Function $FunctionName - $ContextName - OutputObjectPath - Name " {

                $Result.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

                $ResultProxyFunction.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

            }

            It "Function $FunctionName - $ContextName - exit code" {

                $Result.ExitCode | Should -Be 0

                $ResultProxyFunction.ExitCode | Should -Be 0
            }

            It "Function $FunctionName - $ContextName - exit code description" {

                $Result.ExitCodeDescription | Should -Be 'Everything is fine :-)'

                $ResultProxyFunction.ExitCodeDescription | Should -Be 'Everything is fine :-)'
            }

        }

        $ContextName = 'run with OutputObjectNamePrefix'

        Context "Function $FunctionName - $ContextName" {

            if ($ObjectType -eq 'File') {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108-000002' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'AAA-20161108-000002.txt'

                $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal -OutputFileNamePrefix 'AAA'

            } else {
                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'AAA-20161108'

                $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal -OutputFolderNamePrefix 'AAA'

            }

            $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType -OutputObjectNamePrefix 'AAA'

            It "Function $FunctionName - $ContextName - OutputObjectPath - an object type" {

                $Result.OutputObjectPath | Should -BeOfType $ExpectedObjectType

                $ResultProxyFunction.OutputObjectPath | Should -BeOfType $ExpectedObjectType

            }

            It "Function $FunctionName - $ContextName - OutputObjectPath - Name " {

                $Result.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

                $ResultProxyFunction.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

            }


            It "Function $FunctionName - $ContextName - exit code" {

                $Result.ExitCode | Should -Be 0

                $ResultProxyFunction.ExitCode | Should -Be 0
            }

            It "Function $FunctionName - $ContextName - exit code description" {

                $Result.ExitCodeDescription | Should -Be 'Everything is fine :-)'

                $ResultProxyFunction.ExitCodeDescription | Should -Be 'Everything is fine :-)'
            }
        }

        $ContextName = 'run with OutputObjectNameStem'

        Context "Function $FunctionName - $ContextName" {

            if ($ObjectType -eq 'File') {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108-000002' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-BBB-20161108-000002.txt'

                $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal -OutputFileNameStem 'BBB'

            } else {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-BBB-20161108'

                $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal -OutputFolderNameStem 'BBB'

            }

            $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType -OutputObjectNameStem 'BBB'

            It "Function $FunctionName - $ContextName - OutputObjectPath - an object type" {

                $Result.OutputObjectPath | Should -BeOfType $ExpectedObjectType

                $ResultProxyFunction.OutputObjectPath | Should -BeOfType $ExpectedObjectType
            }

            It "Function $FunctionName - $ContextName - OutputObjectPath - Name " {

                $Result.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

                $ResultProxyFunction.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName
            }


            It "Function $FunctionName - $ContextName - exit code" {

                $Result.ExitCode | Should -Be 0

                $ResultProxyFunction.ExitCode | Should -Be 0
            }

            It "Function $FunctionName - $ContextName - exit code description" {

                $Result.ExitCodeDescription | Should -Be 'Everything is fine :-)'

                $ResultProxyFunction.ExitCodeDescription | Should -Be 'Everything is fine :-)'
            }

        }

        $ContextName = 'run with OutputObjectNameSuffix'

        Context "Function $FunctionName - $ContextName" {

            if ($ObjectType -eq 'File') {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108-000002' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108-000002-CCC.txt'

                $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal -OutputFileNameSuffix 'CCC'

            } else {
                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108-CCC'

                $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal -OutputFolderNameSuffix 'CCC'

            }

            $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType -OutputObjectNameSuffix 'CCC'

            It "Function $FunctionName - $ContextName - OutputObjectPath - an object type" {

                $Result.OutputObjectPath | Should -BeOfType $ExpectedObjectType

                $ResultProxyFunction.OutputObjectPath | Should -BeOfType $ExpectedObjectType
            }

            It "Function $FunctionName - $ContextName - OutputObjectPath - Name " {

                $Result.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

                $ResultProxyFunction.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName
            }


            It "Function $FunctionName - $ContextName - exit code" {

                $Result.ExitCode | Should -Be 0

                $ResultProxyFunction.ExitCode | Should -Be 0

            }

            It "Function $FunctionName - $ContextName - exit code description" {

                $Result.ExitCodeDescription | Should -Be 'Everything is fine :-)'

                $ResultProxyFunction.ExitCodeDescription | Should -Be 'Everything is fine :-)'

            }

        }


        $ContextName = 'run with DateTimePartInOutputFileName'

        Context "Function $FunctionName - $ContextName" {

            if ($ObjectType -eq 'File') {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161101-120001' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161101-120001.txt'

                $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal -DateTimePartInOutputFileName (Get-Date -Date '2016-11-01 12:00:01' -Format 'yyyy-MM-dd hh:mm:ss')

            } else {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161101' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161101'

                $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal -DateTimePartInOutputFolderName (Get-Date -Date '2016-11-01 12:00:01' -Format 'yyyy-MM-dd hh:mm:ss')

            }

            $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType -DateTimePartInOutputObjectName (Get-Date -Date '2016-11-01 12:00:01' -Format 'yyyy-MM-dd hh:mm:ss')


            It "Function $FunctionName - $ContextName - OutputObjectPath - an object type" {

                $Result.OutputObjectPath | Should -BeOfType $ExpectedObjectType

                $ResultProxyFunction.OutputObjectPath | Should -BeOfType $ExpectedObjectType

            }

            It "Function $FunctionName - $ContextName - OutputObjectPath - Name " {

                $Result.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

                $ResultProxyFunction.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

            }

            It "Function $FunctionName - $ContextName - exit code" {

                $Result.ExitCode | Should -Be 0

                $ResultProxyFunction.ExitCode | Should -Be 0

            }

            It "Function $FunctionName - $ContextName - exit code description" {

                $Result.ExitCodeDescription | Should -Be 'Everything is fine :-)'

                $ResultProxyFunction.ExitCodeDescription | Should -Be 'Everything is fine :-)'

            }

        }

        $ContextName = 'run with DateTimePartInOutputObjectName, without DateTimePart'

        Context "Function $FunctionName - $ContextName" {

            if ($ObjectType -eq 'File') {

                $ExpectedOutputObjectName = 'Output.txt'

                $params = @{

                    DateTimePartInOutputFileName        = (Get-Date -Date '2016-11-01 12:00:01' -Format 'yyyy-MM-dd hh:mm:ss')

                    IncludeDateTimePartInOutputFileName = $false

                }

                $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal @params

            } else {

                $ExpectedOutputObjectName = 'Output'

                $params = @{

                    DateTimePartInOutputFolderName        = (Get-Date -Date '2016-11-01 12:00:01' -Format 'yyyy-MM-dd hh:mm:ss')

                    IncludeDateTimePartInOutputFolderName = $false

                }

                $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal @params

            }

            $params = @{

                ObjectType                            = $ObjectType

                DateTimePartInOutputObjectName        = (Get-Date -Date '2016-11-01 12:00:01' -Format 'yyyy-MM-dd hh:mm:ss')

                IncludeDateTimePartInOutputObjectName = $false

            }

            $Result = New-OutputObject @params

            It "Function $FunctionName - $ContextName - an object type" {

                $Result.OutputObjectPath | Should -BeOfType $ExpectedObjectType

                $ResultProxyFunction.OutputObjectPath | Should -BeOfType $ExpectedObjectType

            }

            It "Function $FunctionName - $ContextName - OutputObjectPath - Name " {

                $Result.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

                $ResultProxyFunction.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

            }

            It "Function $FunctionName - $ContextName - exit code" {

                $Result.ExitCode | Should -Be 0

                $ResultProxyFunction.ExitCode | Should -Be 0

            }

            It "Function $FunctionName - $ContextName - exit code description" {

                $Result.ExitCodeDescription | Should -Be 'Everything is fine :-)'

                $ResultProxyFunction.ExitCodeDescription | Should -Be 'Everything is fine :-)'

            }

        }

        $ContextName = 'run with OutputFileNameExtension'

        Context "Function $FunctionName - $ContextName" {

            if ($ObjectType -eq 'File') {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108-000002' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108-000002.csv'

                $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal -OutputFileNameExtension '.csv'

            } else {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108'

                $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal

            }

            $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType -OutputFileNameExtension 'csv'

            It "Function $FunctionName - $ContextName - an object type" {

                $Result.OutputObjectPath | Should -BeOfType $ExpectedObjectType

                $ResultProxyFunction.OutputObjectPath | Should -BeOfType $ExpectedObjectType

            }

            It "Function $FunctionName - $ContextName - OutputObjectPath - Name " {

                $Result.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

                $ResultProxyFunction.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

            }

            It "Function $FunctionName - $ContextName - exit code" {

                $Result.ExitCode | Should -Be 0

                $ResultProxyFunction.ExitCode | Should -Be 0

            }

            It "Function $FunctionName - $ContextName - exit code description" {

                $Result.ExitCodeDescription | Should -Be 'Everything is fine :-)'

                $ResultProxyFunction.ExitCodeDescription | Should -Be 'Everything is fine :-)'

            }

        }

        $ContextName = 'run with NamePartsSeparator'

        Context "Function $FunctionName - $ContextName" {

            if ($ObjectType -eq 'File') {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108-000002' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output_20161108-000002.txt'

                $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal -NamePartsSeparator '_'

            } else {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output_20161108'

                $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal -NamePartsSeparator '_'

            }

            $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType -NamePartsSeparator '_'

            It "Function $FunctionName - $ContextName - OutputObjectPath - an object type" {

                $Result.OutputObjectPath | Should -BeOfType $ExpectedObjectType

                $ResultProxyFunction.OutputObjectPath | Should -BeOfType $ExpectedObjectType

            }

            It "Function $FunctionName - $ContextName - OutputObjectPath - Name " {

                $Result.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

                $ResultProxyFunction.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

            }


            It "Function $FunctionName - $ContextName - exit code" {

                $Result.ExitCode | Should -Be 0

                $ResultProxyFunction.ExitCode | Should -Be 0

            }

            It "Function $FunctionName - $ContextName - exit code description" {

                $Result.ExitCodeDescription | Should -Be 'Everything is fine :-)'

                $ResultProxyFunction.ExitCodeDescription | Should -Be 'Everything is fine :-)'

            }

        }

        $ContextName = 'run with all name parts, with DateTimePartInOutputObjectName'

        Context "Function $FunctionName - $ContextName" {

            if ($ObjectType -eq 'File') {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161101-120001' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'AAA-BBB-20161101-120001-CCC.txt'

                $params = @{

                    OutputFileNamePrefix              = 'AAA'

                    OutputFileNameStem                = 'BBB'

                    OutputFileNameSuffix              = 'CCC'

                    DateTimePartValueInOutputFileName = (Get-Date -Date '2016-11-01 12:00:01' -Format 'yyyy-MM-dd hh:mm:ss')

                }

                $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal @params

            } else {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161101' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'AAA-BBB-20161101-CCC'

                $params = @{

                    OutputFolderNamePrefix         = 'AAA'

                    OutputFolderNameStem           = 'BBB'

                    OutputFolderNameSuffix         = 'CCC'

                    DateTimePartInOutputFolderName = (Get-Date -Date '2016-11-01 12:00:01' -Format 'yyyy-MM-dd hh:mm:ss')

                }

                $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal @params

            }

            $params = @{

                ObjectType                     = $ObjectType

                OutputObjectNamePrefix         = 'AAA'

                OutputObjectNameStem           = 'BBB'

                OutputObjectNameSuffix         = 'CCC'

                DateTimePartInOutputObjectName = (Get-Date -Date '2016-11-01 12:00:01' -Format 'yyyy-MM-dd hh:mm:ss')

            }

            $Result = New-OutputObject @params

            It "Function $FunctionName -  $ContextName - OutputObjectPath - an object type" {

                $Result.OutputObjectPath | Should -BeOfType $ExpectedObjectType

                $ResultProxyFunction.OutputObjectPath | Should -BeOfType $ExpectedObjectType

            }

            It "Function $FunctionName -  $ContextName - OutputObjectPath - Name " {

                $Result.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

                $ResultProxyFunction.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

            }

            It "Function $FunctionName -  $ContextName - exit code" {

                $Result.ExitCode | Should -Be 0

                $ResultProxyFunction.ExitCode | Should -Be 0

            }

            It "Function $FunctionName -  $ContextName - exit code description" {

                $Result.ExitCodeDescription | Should -Be 'Everything is fine :-)'

                $ResultProxyFunction.ExitCodeDescription | Should -Be 'Everything is fine :-)'

            }

        }

        $ContextName = 'run with all name parts, without DateTimePart'

        Context "Function $FunctionName - $ContextName" {

            if ($ObjectType -eq 'File') {

                $ExpectedOutputObjectName = 'AAA-BBB-CCC.txt'

                $params = @{

                    OutputFileNamePrefix                = 'AAA'

                    OutputFileNameStem                  = 'BBB'

                    OutputFileNameSuffix                = 'CCC'

                    DateTimePartValueInOutputFileName   = (Get-Date -Date '2016-11-01 12:00:01' -Format 'yyyy-MM-dd hh:mm:ss')

                    IncludeDateTimePartInOutputFileName = $false

                }

                $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal @params

            } else {

                $ExpectedOutputObjectName = 'AAA-BBB-CCC'

                $params = @{

                    OutputFolderNamePrefix                = 'AAA'

                    OutputFolderNameStem                  = 'BBB'

                    OutputFolderNameSuffix                = 'CCC'

                    DateTimePartInOutputFolderName        = (Get-Date -Date '2016-11-01 12:00:01' -Format 'yyyy-MM-dd hh:mm:ss')

                    IncludeDateTimePartInOutputFolderName = $false

                }

                $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal @params

            }

            $params = @{

                ObjectType                            = $ObjectType

                OutputObjectNamePrefix                = 'AAA'

                OutputObjectNameStem                  = 'BBB'

                OutputObjectNameSuffix                = 'CCC'

                DateTimePartInOutputObjectName        = (Get-Date -Date '2016-11-01 12:00:01' -Format 'yyyy-MM-dd hh:mm:ss')

                IncludeDateTimePartInOutputObjectName = $false

            }

            $Result = New-OutputObject @params

            It "Function $FunctionName -  $ContextName - OutputObjectPath - an object type" {

                $Result.OutputObjectPath | Should -BeOfType $ExpectedObjectType

                $ResultProxyFunction.OutputObjectPath | Should -BeOfType $ExpectedObjectType

            }

            It "Function $FunctionName -  $ContextName - OutputObjectPath - Name " {

                $Result.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

                $ResultProxyFunction.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

            }

            It "Function $FunctionName -  $ContextName - exit code" {

                $Result.ExitCode | Should -Be 0

                $ResultProxyFunction.ExitCode | Should -Be 0

            }

            It "Function $FunctionName -  $ContextName - exit code description" {

                $Result.ExitCodeDescription | Should -Be 'Everything is fine :-)'

                $ResultProxyFunction.ExitCodeDescription | Should -Be 'Everything is fine :-)'

            }

        }

        $ContextName = 'run without parameters, non existing destination directory.'

        Context "Function $FunctionName - $ContextName" {

            $ParentPath = "$TestDrive\TestFolder"

            if ($ObjectType -eq 'File') {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108-000002' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108-000002.txt'

                $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal -ParentPath $ParentPath

            } else {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108'

                $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal -ParentPath $ParentPath

            }

            $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType -ParentPath $ParentPath

            It "Function $FunctionName -  $ContextName - OutputObjectPath - an object type" {

                $Result.OutputObjectPath | Should -BeOfType $ExpectedObjectType

                $ResultProxyFunction.OutputObjectPath | Should -BeOfType $ExpectedObjectType

            }

            It "Function $FunctionName -  $ContextName - OutputObjectPath - Name " {

                $Result.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

                $ResultProxyFunction.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

            }

            It "Function $FunctionName -  $ContextName - exit code" {

                $Result.ExitCode | Should -Be 1

                $ResultProxyFunction.ExitCode | Should -Be 1

            }

            It "Function $FunctionName -  $ContextName - exit code description" {

                [System.String]$RequiredMessage = "Provided parent path {0} doesn't exist" -f $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath("$ParentPath")

                $Result.ExitCodeDescription | Should -Be $RequiredMessage

            }

        }

        $ContextName = 'run with existing, non writable destination folder.'

        Context "Function $FunctionName - $ContextName" {

            if ($ObjectType -eq 'File') {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108-000002' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108-000002.txt'

            } else {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108'

            }

            [String]$TestDestinationFolder = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath("$TestDrive\ExistingNotWritable\")

            New-Item -Path $TestDestinationFolder -ItemType Directory | Out-Null

            if ( ($PSVersionTable.ContainsKey('PSEdition')) -and ($PSVersionTable.PSEdition -eq 'Core') -and ($ISLinux - $IsMacOS)) {

                & chmod 0550 $TestDestinationFolder

            }
            #Windows
            else {

                $ChangedACL = $OriginalAcl = Get-Acl -Path $TestDestinationFolder

                $colRights = [System.Security.AccessControl.FileSystemRights]'AppendData,WriteData'

                $InheritanceFlag = [System.Security.AccessControl.InheritanceFlags]::None

                $PropagationFlag = [System.Security.AccessControl.PropagationFlags]::InheritOnly

                $objType = [System.Security.AccessControl.AccessControlType]::Deny

                $objUser = New-Object System.Security.Principal.NTAccount($(whoami))

                $objACE = New-Object System.Security.AccessControl.FileSystemAccessRule ($objUser, $colRights, $InheritanceFlag, $PropagationFlag, $objType)

                $ChangedACL.AddAccessRule($objACE)

                Set-Acl -Path $TestDestinationFolder $ChangedACL

            }

            if ($ObjectType -eq 'File') {

                $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal -ParentPath $TestDestinationFolder

            } else {

                $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal -ParentPath $TestDestinationFolder

            }

            $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType -ParentPath $TestDestinationFolder

            It "Function $FunctionName -  $ContextName - OutputObjectPath - an object type" {

                $Result.OutputObjectPath | Should -BeOfType $ExpectedObjectType

                $ResultProxyFunction.OutputObjectPath | Should -BeOfType $ExpectedObjectType

            }

            It "Function $FunctionName -  $ContextName - OutputObjectPath - Name " {

                $Result.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

                $ResultProxyFunction.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

            }

            It "Function $FunctionName -  $ContextName - exit code" {

                $Result.ExitCode | Should -Be 3

                $ResultProxyFunction.ExitCode | Should -Be 3

            }

            It "Function $FunctionName -  $ContextName - exit code description" {

                [System.String]$RequiredMessage = 'Provided path {0} is not writable' -f $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath("$TestDestinationFolder")

                $Result.ExitCodeDescription | Should -Be $RequiredMessage

                $ResultProxyFunction.ExitCodeDescription | Should -Be $RequiredMessage

            }

            #Restore ACLs to cleanly remove TestDrive
            if ( ($PSVersionTable.ContainsKey('PSEdition')) -and ($PSVersionTable.PSEdition -eq 'Core') -and ($ISLinux - $IsMacOS)) {

                & chmod 0770 $TestDestinationFolder

            }

            else {

                Set-Acl -Path $TestDestinationFolder $OriginalAcl

            }

        }

        $ContextName = 'run with existing, non writable destination folder, break on error'

        Context "Function $FunctionName - $ContextName" {

            [String]$TestDestinationFolder = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath("$TestDrive\ExistingNotWritable\")

            New-Item -Path $TestDestinationFolder -ItemType Container | Out-Null

            if ( ($PSVersionTable.ContainsKey('PSEdition')) -and ($PSVersionTable.PSEdition -eq 'Core') -and ($ISLinux - $IsMacOS)) {

                & chmod 0550 $TestDestinationFolder

            }

            else {

                $ChangedACL = $OriginalAcl = Get-Acl -Path $TestDestinationFolder

                $colRights = [System.Security.AccessControl.FileSystemRights]'AppendData,WriteData'

                $InheritanceFlag = [System.Security.AccessControl.InheritanceFlags]::None

                $PropagationFlag = [System.Security.AccessControl.PropagationFlags]::InheritOnly

                $objType = [System.Security.AccessControl.AccessControlType]::Deny

                $objUser = New-Object System.Security.Principal.NTAccount($(whoami))

                $objACE = New-Object System.Security.AccessControl.FileSystemAccessRule ($objUser, $colRights, $InheritanceFlag, $PropagationFlag, $objType)

                $ChangedACL.AddAccessRule($objACE)

                Set-Acl -Path $TestDestinationFolder $ChangedACL

            }

            if ($ObjectType -eq 'File') {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108-000002' } -ParameterFilter { $Format }

                It "Function $FunctionName -  $ContextName - OutputObjectPath - an object type" {

                    { $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType -ParentPath $TestDestinationFolder -BreakIfError } | Should -Throw

                    { $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal -ParentPath $TestDestinationFolder -BreakIfError } | Should -Throw

                }

            } else {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108' } -ParameterFilter { $Format }

                It "Function $FunctionName -  $ContextName - OutputObjectPath - an object type" {

                    { $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType -ParentPath $TestDestinationFolder -BreakIfError } | Should -Throw

                    { $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal -ParentPath $TestDestinationFolder -BreakIfError } | Should -Throw

                }

            }

            #Restore ACLs to cleanly remove TestDrive
            if ( ($PSVersionTable.ContainsKey('PSEdition')) -and ($PSVersionTable.PSEdition -eq 'Core') -and ($ISLinux - $IsMacOS)) {

                & chmod 0770 $TestDestinationFolder

            }

            else {

                Set-Acl -Path $TestDestinationFolder $OriginalAcl

            }

        }

        [System.String]$ContextName = 'run without parameters, destination {0} exists, decision overwrite' -f $ObjectType

        Context "Function $FunctionName - $ContextName" {

            if ($ObjectType -eq 'File') {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108-000002' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108-000002.txt'

                $OutputTypeToCreate = 'file'

                [System.String]$TestExistingObject = "$TestDrive\Output-20161108-000002.txt"

            } else {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108'

                $OutputTypeToCreate = 'directory'

                [System.String]$TestExistingObject = "$TestDrive\Output-20161108"

            }

            New-Item -Path $TestExistingObject -ItemType $OutputTypeToCreate

            Mock -ModuleName New-OutputObject -CommandName Get-OverwriteDecision -MockWith { return [int]0 }

            if ($ObjectType -eq 'File') {

                $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal

            } else {

                $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal

            }

            $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType

            It "Function $FunctionName - $ContextName - OutputObjectPath - an object type" {

                $Result.OutputObjectPath | Should -BeOfType $ExpectedObjectType

                $ResultProxyFunction.OutputObjectPath | Should -BeOfType $ExpectedObjectType

            }

            It "Function $FunctionName - $ContextName - OutputObjectPath - Name " {

                $Result.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

                $ResultProxyFunction.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

            }

            It "Function $FunctionName - $ContextName - exit code" {

                $Result.ExitCode | Should -Be 4

                $ResultProxyFunction.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

            }

            It "Function $FunctionName - $ContextName - exit code description" {

                [System.String]$RequiredMessage = 'The {0} {1} already exist - can be overwritten' -f $ObjectType, $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath("$TestExistingObject")

                $Result.ExitCodeDescription | Should -Be $RequiredMessage

                $ResultProxyFunction.ExitCodeDescription | Should -Be $RequiredMessage

            }

        }

        [System.String]$ContextName = 'run without parameters, destination {0} exists, decision leave' -f $ObjectType

        Context "Function $FunctionName - $ContextName" {

            if ($ObjectType -eq 'File') {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108-000002' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108-000002.txt'

                $OutputTypeToCreate = 'file'

                [System.String]$TestExistingObject = "$TestDrive\Output-20161108-000002.txt"

            } else {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108'

                $OutputTypeToCreate = 'directory'

                [System.String]$TestExistingObject = "$TestDrive\Output-20161108"


            }


            New-Item -Path $TestExistingObject -ItemType $OutputTypeToCreate

            Mock -ModuleName New-OutputObject -CommandName Get-OverwriteDecision -MockWith { return [int]1 }

            if ($ObjectType -eq 'File') {

                $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal

            } else {

                $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal

            }

            $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType

            It "Function $FunctionName - $ContextName - OutputObjectPath - an object type" {

                $Result.OutputObjectPath | Should -BeOfType $ExpectedObjectType

                $ResultProxyFunction.OutputObjectPath | Should -BeOfType $ExpectedObjectType

            }

            It "Function $FunctionName - $ContextName - OutputObjectPath - Name " {

                $Result.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

                $ResultProxyFunction.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

            }

            It "Function $FunctionName - $ContextName - exit code" {

                $Result.ExitCode | Should -Be 5

                $ResultProxyFunction.ExitCode | Should -Be 5

            }

            It "Function $FunctionName - $ContextName - exit code description" {

                [System.String]$RequiredMessage = "The {0} {1} already exist - can't be overwritten" -f $ItemTypeLower, $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath("$TestExistingObject")

                $Result.ExitCodeDescription | Should -Be $RequiredMessage

                $ResultProxyFunction.ExitCodeDescription | Should -Be $RequiredMessage

            }

        }

        $ContextName = 'run without parameters, destination file exists, decision cancel'

        Context "Function $FunctionName - $ContextName" {

            if ($ObjectType -eq 'File') {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108-000002' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108-000002.txt'

                $OutputTypeToCreate = 'file'

                [System.String]$TestExistingObject = "$TestDrive\Output-20161108-000002.txt"

            } else {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108'

                $OutputTypeToCreate = 'directory'

                [System.String]$TestExistingObject = "$TestDrive\Output-20161108"

            }

            New-Item -Path $TestExistingObject -ItemType $OutputTypeToCreate

            Mock -ModuleName New-OutputObject -CommandName Get-OverwriteDecision -MockWith { return [int]2 }

            if ($ObjectType -eq 'File') {

                It "Function $FunctionName - $ContextName - OutputObjectPath - an object type" {

                    { $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType } | Should -Throw

                    { $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal } | Should -Throw

                }

            } else {

                It "Function $FunctionName - $ContextName - OutputObjectPath - an object type" {

                    { $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType } | Should -Throw

                    { $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal } | Should -Throw


                }
            }

        }

        [System.String]$ContextName = 'run without parameters, destination {0} exists, the Force defined' -f $ObjectType

        Context "Function $FunctionName - $ContextName" {

            if ($ObjectType -eq 'File') {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108-000002' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108-000002.txt'

                $OutputTypeToCreate = 'file'

                [System.String]$TestExistingObject = "$TestDrive\Output-20161108-000002.txt"

            } else {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108'

                $OutputTypeToCreate = 'directory'

                [System.String]$TestExistingObject = "$TestDrive\Output-20161108"


            }


            New-Item -Path $TestExistingObject -ItemType $OutputTypeToCreate

            if ($ObjectType -eq 'File') {

                $ResultProxyFunction = New-OutputFile -Force -Verbose:$VerboseInternal

            } else {

                $ResultProxyFunction = New-OutputFolder -Force -Verbose:$VerboseInternal

            }

            $Result = New-OutputObject -Force -Verbose:$VerboseInternal -ObjectType $ObjectType

            It "Function $FunctionName - $ContextName - OutputObjectPath - an object type" {

                $Result.OutputObjectPath | Should -BeOfType $ExpectedObjectType

                $ResultProxyFunction.OutputObjectPath | Should -BeOfType $ExpectedObjectType

            }

            It "Function $FunctionName - $ContextName - OutputObjectPath - Name " {

                $Result.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

                $ResultProxyFunction.OutputObjectPath.Name | Should -Be $ExpectedOutputObjectName

            }

            It "Function $FunctionName - $ContextName - exit code" {

                $Result.ExitCode | Should -Be 6

                $ResultProxyFunction.ExitCode | Should -Be 6

            }

            It "Function $FunctionName - $ContextName - exit code description" {

                [System.String]$RequiredMessage = 'The {0} {1} already exist - can be overwritten due to used the Force switch' -f $ItemTypeLower, $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath("$TestExistingObject")

                $Result.ExitCodeDescription | Should -Be $RequiredMessage

                $ResultProxyFunction.ExitCodeDescription | Should -Be $RequiredMessage

            }

        }

        $ContextName = 'run with incorrect chars in DateTimePartFormat, BreakIfError'

        Context "Function $FunctionName - $ContextName" {

            if ($ObjectType -eq 'File') {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108-000002' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108-000002.txt'

            } else {

                Mock -ModuleName New-OutputObject -CommandName Get-Date -MockWith { return [System.String]'20161108' } -ParameterFilter { $Format }

                $ExpectedOutputObjectName = 'Output-20161108'

            }

            if ($ObjectType -eq 'File') {

                It "Function $FunctionName - $ContextName" {

                    { $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType -DateTimePartFormat $IncorrectDateTimeFormat -BreakIfError } | Should -Throw

                    { $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal -DateTimePartFormat $IncorrectDateTimeFormat -BreakIfError } | Should -Throw

                }

            } else {

                It "Function $FunctionName - $ContextName" {

                    { $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType -DateTimePartFormat $IncorrectDateTimeFormat -BreakIfError } | Should -Throw

                    { $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal -DateTimePartFormat $IncorrectDateTimeFormat -BreakIfError } | Should -Throw

                }

            }

        }

        $ContextName = 'run with incorrect chars in DateTimePartFormat, not BreakIfError'

        Context "Function $FunctionName - $ContextName" {

            if ($ObjectType -eq 'File') {

                $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType -DateTimePartFormat $IncorrectDateTimeFormat

                $ResultProxyFunction = New-OutputFile -Verbose:$VerboseInternal -DateTimePartFormat $IncorrectDateTimeFormat

            } else {

                $Result = New-OutputObject -Verbose:$VerboseInternal -ObjectType $ObjectType -DateTimePartFormat $IncorrectDateTimeFormat

                $ResultProxyFunction = New-OutputFolder -Verbose:$VerboseInternal -DateTimePartFormat $IncorrectDateTimeFormat

            }

            It "Function $FunctionName - $ContextName - exit code" {

                $Result.ExitCode | Should -Be 2

                $ResultProxyFunction.ExitCode | Should -Be 2

            }

            It "Function $FunctionName - $ContextName - exit code description" {

                [System.String]$RequiredMessage = 'The name not created due to unaccepatable chars'

                $Result.ExitCodeDescription | Should -Be $RequiredMessage

                $ResultProxyFunction.ExitCodeDescription | Should -Be $RequiredMessage

            }


        }

        Set-Location -Path $LocationAtBegin

    }

}

# SIG # Begin signature block
# MIIF6QYJKoZIhvcNAQcCoIIF2jCCBdYCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCAYiyUQXzM8bfBa
# YRpZRLdFpFUro9aPrUXftMzZUe72uqCCA0IwggM+MIICJqADAgECAhB7BpXex9vi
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
# hvcNAQkEMSIEID2VZdEdH4dD5oUNXL03GK+VQeO5Ijd/zhcD6N7woHB9MA0GCSqG
# SIb3DQEBAQUABIIBAOp8xGJ/lTz2LNUhwfkl+6t2J/6w2vk0E46GKYC4cFFd/Q/U
# oqoFeS9ACgyy7D8QLcaojxp0LUkOxVicd+fJFLui+XUetUjp8ppa/fCA0dNzsVPD
# TE3y9empBX1KKuWlRfhocIuG5kHECa0Oi/U7g0n3ICysvjeJbVvCFAlSZe61SiYx
# E1Suvgv/RO0jV0vacgHp+aR7cnpSveIKkg8M/jQR18eb3/mybiv4aQebTA2MTdxJ
# AJA4u18Rfgf6u6OPiHtK+1v50NWElesQDk8NBuvxwOSM21NheuJLBsXT+NJPMxnU
# ssSQIEDASws6JAfZodWSASbFy8B167USYYLy0x8=
# SIG # End signature block
