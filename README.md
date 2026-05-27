# ReportGenerator Demo for .NET 8 and MSTest

.NET 8 + MSTest のテストコードを実行し、coverlet でカバレッジを収集して、ReportGenerator で HTML レポートを作るサンプルです。

## このリポジトリの構成

- `src/CalculatorLibrary`: テスト対象のクラスライブラリ
- `tests/CalculatorLibrary.Tests`: MSTest のテストプロジェクト
- `build/Coverage.proj`: `dotnet msbuild` でカバレッジレポートを生成するためのターゲット
- `scripts/generate-coverage.ps1`: Windows PowerShell で HTML カバレッジレポートを生成するスクリプト
- `scripts/generate-coverage.sh`: macOS/Linux 用の生成スクリプト
- `docs/coverage-setup.md`: 既存の MSTest プロジェクトへ導入する手順
- `docs/class-filtering.md`: 特定クラスのテストだけを実行する手順

## 前提

- .NET 8 SDK 以降
- NuGet にアクセスできるネットワーク

## 初回セットアップ

PowerShell でリポジトリのルートへ移動し、依存パッケージと ReportGenerator のローカルツールを復元します。

```powershell
cd C:\Users\admin\source\repos\SSsan-00\ReportGeneratorDemo
dotnet restore
dotnet tool restore
```

## 全テストを実行する

```powershell
dotnet test .\ReportGeneratorDemo.sln
```

## デフォルトのレポート生成コマンド

担当クラスごとのエビデンスを作る標準コマンドはこれです。

```powershell
dotnet msbuild .\build\Coverage.proj -t:ClassCoverage -p:TestClass=CalculatorLibrary.Tests.CalculatorTests
```

`TestClass` には MSTest の完全修飾テストクラス名を指定します。完全修飾テストクラス名は、テストコードの `namespace` と `class` をつなげた名前です。

```csharp
namespace CalculatorLibrary.Tests;

public class CalculatorTests
```

この場合、完全修飾テストクラス名は次です。

```text
CalculatorLibrary.Tests.CalculatorTests
```

入力値からコマンドを作る場合は、ブラウザで [docs/CABAO.html](docs/CABAO.html) を開きます。ユーザーは完全修飾テストクラス名と出力先パスだけを入力します。生成コマンドは HTML 作成後にテスト結果を削除します。ソリューションファイル名とアセンブリ名は、HTML内の `projectSettings` を管理者が環境に合わせて設定します。入力値はブラウザのローカルストレージに保存されます。

## HTML カバレッジレポートを生成する

標準運用では `dotnet msbuild` を使います。

```powershell
dotnet msbuild .\build\Coverage.proj -t:Coverage
```

生成された HTML レポートを開きます。

```powershell
start .\artifacts\coverage-report\index.html
```

未カバー行は HTML レポート上で赤く表示されます。分岐の一部だけが未カバーの場合はオレンジで表示されます。

## 特定クラスのテストだけを実行する

MSTest では `dotnet test` の `--filter` を使います。

```powershell
dotnet test .\ReportGeneratorDemo.sln --filter "FullyQualifiedName~CalculatorTests"
dotnet test .\ReportGeneratorDemo.sln --filter "FullyQualifiedName~InvoiceFormatterTests"
```

特定クラスのテストだけでカバレッジ HTML を作る場合は、次のように実行します。

```powershell
dotnet msbuild .\build\Coverage.proj -t:ClassCoverage -p:TestClass=CalculatorLibrary.Tests.CalculatorTests
```

生成された HTML レポートを開きます。

```powershell
start .\artifacts\coverage-evidence\CalculatorLibrary.Tests.CalculatorTests\index.html
```

詳しくは [docs/class-filtering.md](docs/class-filtering.md) を参照してください。

PowerShell スクリプトからも同じことができます。

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\generate-class-coverage.ps1 -TestClass CalculatorLibrary.Tests.CalculatorTests -OpenReport
```

生成先:

```text
artifacts\coverage-evidence\CalculatorLibrary.Tests.CalculatorTests\index.html
artifacts\coverage-evidence\CalculatorLibrary.Tests.CalculatorTests\Summary.txt
artifacts\coverage-evidence\CalculatorLibrary.Tests.CalculatorTests\SummaryGithub.md
```

## 既存プロジェクトへの導入

既存の MSTest プロジェクトに導入する場合、Visual Studio の NuGet GUI ではテストプロジェクトだけに `coverlet.collector` を追加します。ReportGenerator は NuGet 由来の `dotnet tool` として管理します。アプリ本体のプロジェクトへ依存を追加する必要はありません。

手順は [docs/coverage-setup.md](docs/coverage-setup.md) にまとめています。
