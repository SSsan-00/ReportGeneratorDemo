# ReportGenerator Demo for .NET 8 and MSTest

.NET 8 + MSTest の既存ユニットテストを使い、Coverlet でカバレッジを収集し、ReportGenerator で HTML レポートを作る最小サンプルです。

## 前提

- .NET 8 SDK
- NuGet にアクセスできるネットワーク

このリポジトリは `net8.0` をターゲットにしています。新しい SDK でもビルドできる場合がありますが、実運用では .NET 8 SDK を入れてから実行してください。

## セットアップ

```bash
dotnet restore
dotnet tool restore
```

## 全テストの実行

```bash
dotnet test ReportGeneratorDemo.sln
```

## クラス別にテストを実行

MSTest では `--filter` を使うと、特定のテストクラスだけを実行できます。

```bash
dotnet test ReportGeneratorDemo.sln --filter "FullyQualifiedName~CalculatorTests"
dotnet test ReportGeneratorDemo.sln --filter "FullyQualifiedName~InvoiceFormatterTests"
```

名前空間まで明示する場合:

```bash
dotnet test ReportGeneratorDemo.sln --filter "FullyQualifiedName~CalculatorLibrary.Tests.CalculatorTests."
```

詳しい使い分けは [docs/class-filtering.md](docs/class-filtering.md) にまとめています。

## HTML カバレッジレポートの作成

macOS/Linux:

```bash
bash scripts/generate-coverage.sh
```

Windows PowerShell:

```powershell
pwsh scripts/generate-coverage.ps1
```

生成される HTML は `artifacts/coverage-report/index.html` です。

## この環境での実行サンプル

実際にこの作業環境で実行した結果は [docs/sample-results.md](docs/sample-results.md) に記録しています。
生成済みの HTML レポートのサンプルは [docs/sample-coverage-report/index.html](docs/sample-coverage-report/index.html) です。
