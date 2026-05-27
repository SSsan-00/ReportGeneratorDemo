# 実行サンプル

## 環境

- 実行日: 2026-05-27
- OS: macOS 26.2 arm64
- .NET SDK: 8.0.421
- .NET Runtime: Microsoft.NETCore.App 8.0.27
- VSTest: 17.11.1
- ReportGenerator: 5.4.18

この作業環境には最初から .NET 8 SDK が入っていなかったため、検証時は `/private/tmp/dotnet8` に .NET 8 SDK を導入し、`DOTNET_ROOT` と `PATH` を一時的に向けて実行しました。

## 実行結果

### 全テスト

```text
dotnet test ReportGeneratorDemo.sln --no-restore

成功!   -失敗:     0、合格:     6、スキップ:     0、合計:     6、期間: 16 ms - CalculatorLibrary.Tests.dll (net8.0)
```

### CalculatorTests のみ

```text
dotnet test ReportGeneratorDemo.sln --no-restore --filter "FullyQualifiedName~CalculatorTests"

成功!   -失敗:     0、合格:     3、スキップ:     0、合計:     3、期間: 13 ms - CalculatorLibrary.Tests.dll (net8.0)
```

### InvoiceFormatterTests のみ

```text
dotnet test ReportGeneratorDemo.sln --no-restore --filter "FullyQualifiedName~InvoiceFormatterTests"

成功!   -失敗:     0、合格:     3、スキップ:     0、合計:     3、期間: 13 ms - CalculatorLibrary.Tests.dll (net8.0)
```

### ReportGenerator の HTML 生成

```text
bash scripts/generate-coverage.sh

成功!   -失敗:     0、合格:     6、スキップ:     0、合計:     6、期間: 21 ms - CalculatorLibrary.Tests.dll (net8.0)

添付ファイル:
  artifacts/TestResults/e7e1ed08-7f21-49aa-973c-314a222103cb/coverage.cobertura.xml

Writing report file 'artifacts/coverage-report/index.html'
Writing report file 'artifacts/coverage-report/SummaryGithub.md'
Writing report file 'artifacts/coverage-report/Summary.txt'
Report generation took 0.1 seconds
HTML report: artifacts/coverage-report/index.html
```

## カバレッジサマリー

```text
Assemblies: 1
Classes: 2
Files: 2
Line coverage: 90.9%
Covered lines: 10
Uncovered lines: 1
Coverable lines: 11
Branch coverage: 83.3% (5 of 6)
Method coverage: 100% (4 of 4)

CalculatorLibrary                      90.9%
  CalculatorLibrary.Calculator          100%
  CalculatorLibrary.InvoiceFormatter   85.7%
```

HTML レポートのサンプルは [sample-coverage-report/index.html](sample-coverage-report/index.html) に保存しています。
