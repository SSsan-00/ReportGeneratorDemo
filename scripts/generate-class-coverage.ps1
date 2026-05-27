param(
    [Parameter(Mandatory = $true)]
    [string]$TestClass,

    [string]$Solution = "ReportGeneratorDemo.sln",
    [string]$Configuration = "Release",
    [string]$ResultsRoot = "artifacts/TestResults",
    [string]$ReportRoot = "artifacts/coverage-evidence",
    [string]$AssemblyFilters = "+CalculatorLibrary;-CalculatorLibrary.Tests",
    [switch]$NoClean,
    [switch]$OpenReport
)

$ErrorActionPreference = "Stop"

$safeName = $TestClass -replace '[\\/:*?"<>|]', '_'
$resultsDir = Join-Path $ResultsRoot $safeName
$reportDir = Join-Path $ReportRoot $safeName

if (-not $NoClean) {
    Remove-Item -Recurse -Force $resultsDir, $reportDir -ErrorAction SilentlyContinue
}

dotnet test $Solution `
    --configuration $Configuration `
    --filter "ClassName=$TestClass" `
    --collect:"XPlat Code Coverage" `
    --results-directory $resultsDir

dotnet tool run reportgenerator `
    "-reports:$resultsDir/**/coverage.cobertura.xml" `
    "-targetdir:$reportDir" `
    "-reporttypes:Html;MarkdownSummaryGithub;TextSummary" `
    "-assemblyfilters:$AssemblyFilters"

$indexPath = Join-Path $reportDir "index.html"
Write-Host "HTML report: $indexPath"
Write-Host "Summary:     $(Join-Path $reportDir 'Summary.txt')"

if ($OpenReport) {
    Start-Process $indexPath
}
