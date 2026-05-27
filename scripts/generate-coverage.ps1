param(
    [string]$ResultsDir = "artifacts/TestResults",
    [string]$ReportDir = "artifacts/coverage-report"
)

$ErrorActionPreference = "Stop"

dotnet test ReportGeneratorDemo.sln `
    --configuration Release `
    --collect:"XPlat Code Coverage" `
    --results-directory $ResultsDir

dotnet tool run reportgenerator `
    "-reports:$ResultsDir/**/coverage.cobertura.xml" `
    "-targetdir:$ReportDir" `
    "-reporttypes:Html;MarkdownSummaryGithub;TextSummary" `
    "-assemblyfilters:+CalculatorLibrary;-CalculatorLibrary.Tests"

Write-Host "HTML report: $ReportDir/index.html"
