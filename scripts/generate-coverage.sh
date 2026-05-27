#!/usr/bin/env bash
set -euo pipefail

RESULTS_DIR="${1:-artifacts/TestResults}"
REPORT_DIR="${2:-artifacts/coverage-report}"

dotnet test ReportGeneratorDemo.sln \
  --configuration Release \
  --collect:"XPlat Code Coverage" \
  --results-directory "$RESULTS_DIR"

dotnet tool run reportgenerator \
  "-reports:${RESULTS_DIR}/**/coverage.cobertura.xml" \
  "-targetdir:${REPORT_DIR}" \
  "-reporttypes:Html;MarkdownSummaryGithub;TextSummary" \
  "-assemblyfilters:+CalculatorLibrary;-CalculatorLibrary.Tests"

echo "HTML report: ${REPORT_DIR}/index.html"
