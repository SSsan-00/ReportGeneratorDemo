# MSTest でクラス別にテストを実行する方法

`dotnet test` の `--filter` は、MSTest のテストケース名、完全修飾名、カテゴリなどを条件にして実行対象を絞り込めます。

PowerShell で実行する場合も、フィルター条件全体を引用符で囲みます。

## デフォルトのコマンド

担当クラスごとのカバレッジレポートは、次のコマンドで作成します。

```powershell
dotnet msbuild .\build\Coverage.proj -t:ClassCoverage -p:TestClass=CalculatorLibrary.Tests.CalculatorTests
```

生成した HTML を開きます。

```powershell
start .\artifacts\coverage-evidence\CalculatorLibrary.Tests.CalculatorTests\index.html
```

コマンドを画面で作成したい場合は、ブラウザで [coverage-command-builder.html](coverage-command-builder.html) を開きます。ユーザーが完全修飾テストクラス名と出力先パスを入力すると、クリーン、カバレッジ収集、HTML生成、テスト結果削除、レポート表示のコマンドをまとめてコピーできます。ソリューションファイル名とアセンブリ名は、HTML内の `projectSettings` を管理者が環境に合わせて設定します。

## ソリューションファイル名とアセンブリ名を調べる

`coverage-command-builder.html` の `projectSettings` には、ソリューションファイル名、カバレッジ対象アセンブリ名、除外するテストアセンブリ名を設定します。

ソリューションファイル名は、リポジトリルートで次を実行して確認します。

```powershell
Get-ChildItem -Filter *.sln
```

このリポジトリでは次です。

```text
ReportGeneratorDemo.sln
```

アセンブリ名は、通常は `.csproj` のファイル名から拡張子を除いた名前です。まずプロジェクトファイルを確認します。

```powershell
Get-ChildItem -Recurse -Filter *.csproj
```

このリポジトリでは次の対応になります。

```text
src\CalculatorLibrary\CalculatorLibrary.csproj
  -> CalculatorLibrary

tests\CalculatorLibrary.Tests\CalculatorLibrary.Tests.csproj
  -> CalculatorLibrary.Tests
```

ただし `.csproj` に `<AssemblyName>` が指定されている場合は、その値がアセンブリ名になります。

```powershell
Get-ChildItem -Recurse -Filter *.csproj | Select-String -Pattern "<AssemblyName>"
```

何も表示されなければ、基本的に `.csproj` のファイル名がアセンブリ名です。

HTML内の設定例:

```js
const projectSettings = {
  solution: ".\\ReportGeneratorDemo.sln",
  productAssembly: "CalculatorLibrary",
  testAssembly: "CalculatorLibrary.Tests"
};
```

## 完全修飾テストクラス名を調べる

`TestClass` には、MSTest の完全修飾テストクラス名を指定します。完全修飾テストクラス名は、テストコードの `namespace` と `class` をつなげた名前です。

```csharp
namespace CalculatorLibrary.Tests;

public class CalculatorTests
{
}
```

この場合は次を指定します。

```text
CalculatorLibrary.Tests.CalculatorTests
```

PowerShell でテストファイルから確認する場合:

```powershell
Select-String .\tests\CalculatorLibrary.Tests\*.cs -Pattern "namespace |class .*Tests"
```

TRX から `className` を確認する場合:

```powershell
dotnet test .\ReportGeneratorDemo.sln --logger "trx;LogFileName=tests.trx" --results-directory .\artifacts\TestResults\Discovery
Select-String .\artifacts\TestResults\Discovery\tests.trx -Pattern "className="
```

TRX には次のような値が出ます。

```text
className="CalculatorLibrary.Tests.CalculatorTests"
```

## テストクラス名で絞り込む

最も扱いやすい方法は `FullyQualifiedName~クラス名` です。`~` は部分一致です。

```powershell
dotnet test .\ReportGeneratorDemo.sln --filter "FullyQualifiedName~CalculatorTests"
```

このサンプルでは、次のテストだけが実行されます。

- `CalculatorLibrary.Tests.CalculatorTests.Add_ReturnsSum`
- `CalculatorLibrary.Tests.CalculatorTests.Divide_ReturnsQuotient`
- `CalculatorLibrary.Tests.CalculatorTests.Divide_ZeroDivisor_Throws`

## 名前空間を含めて絞り込む

クラス名が重複する可能性がある場合は、名前空間を含めて部分一致させます。末尾の `.` によって、`CalculatorTests` で始まる別名のクラスと区別しやすくなります。

```powershell
dotnet test .\ReportGeneratorDemo.sln --filter "ClassName=CalculatorLibrary.Tests.CalculatorTests"
```

クラスを一意に定めたい場合は、`FullyQualifiedName~...` の部分一致ではなく、`ClassName=完全修飾テストクラス名` を使います。

## メソッド単位で実行する

```powershell
dotnet test .\ReportGeneratorDemo.sln --filter "FullyQualifiedName~CalculatorTests.Add_ReturnsSum"
```

## 複数条件を指定する

`|` は OR、`&` は AND として使えます。

```powershell
dotnet test .\ReportGeneratorDemo.sln --filter "FullyQualifiedName~CalculatorTests|FullyQualifiedName~InvoiceFormatterTests"
```

シェルで `|` がパイプとして解釈されないよう、条件全体を引用符で囲んでください。

## カバレッジをクラス別実行と組み合わせる

標準運用では `dotnet msbuild` でクラス別のカバレッジレポートを作成します。

```powershell
dotnet msbuild .\build\Coverage.proj -t:ClassCoverage -p:TestClass=CalculatorLibrary.Tests.CalculatorTests
```

生成した HTML を開きます。

```powershell
start .\artifacts\coverage-evidence\CalculatorLibrary.Tests.CalculatorTests\index.html
```

このレポートでは、指定したテストクラスを実行した結果だけでカバレッジを確認できます。未カバー行は赤、分岐の一部だけ未カバーの行はオレンジで表示されます。

内部では、次の `dotnet test` と `dotnet tool run reportgenerator` を順番に実行しています。

```powershell
dotnet test .\ReportGeneratorDemo.sln `
  --configuration Release `
  --filter "ClassName=CalculatorLibrary.Tests.CalculatorTests" `
  --collect:"XPlat Code Coverage" `
  --results-directory .\artifacts\TestResults\CalculatorLibrary.Tests.CalculatorTests

dotnet tool run reportgenerator `
  "-reports:.\artifacts\TestResults\CalculatorLibrary.Tests.CalculatorTests\**\coverage.cobertura.xml" `
  "-targetdir:.\artifacts\coverage-evidence\CalculatorLibrary.Tests.CalculatorTests" `
  "-reporttypes:Html;MarkdownSummaryGithub;TextSummary" `
  "-assemblyfilters:+CalculatorLibrary;-CalculatorLibrary.Tests"
```

## 担当クラスのエビデンスをスクリプトで作成する

毎回コマンドを手で組み立てずに、担当クラス用のカバレッジレポートを作成できます。`dotnet` コマンド前提の運用では次を使います。

```powershell
dotnet msbuild .\build\Coverage.proj -t:ClassCoverage -p:TestClass=CalculatorLibrary.Tests.CalculatorTests
```

PowerShell スクリプトからも同じことができます。

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\generate-class-coverage.ps1 -TestClass CalculatorLibrary.Tests.CalculatorTests -OpenReport
```

`-TestClass` には MSTest の完全修飾テストクラス名を指定します。

```powershell
dotnet msbuild .\build\Coverage.proj -t:ClassCoverage -p:TestClass=CalculatorLibrary.Tests.InvoiceFormatterTests
dotnet msbuild .\build\Coverage.proj -t:ClassCoverage -p:TestClass=CalculatorLibrary.Tests.CalculatorTests
```

スクリプトは実行前に対象クラス用の古い結果を削除します。そのため、過去の `coverage.cobertura.xml` が混ざりません。

生成先:

```text
artifacts\coverage-evidence\<完全修飾テストクラス名>\index.html
artifacts\coverage-evidence\<完全修飾テストクラス名>\Summary.txt
artifacts\coverage-evidence\<完全修飾テストクラス名>\SummaryGithub.md
```

古い結果を残して追加集計したい場合だけ、`-NoClean` を指定します。

```powershell
dotnet msbuild .\build\Coverage.proj -t:ClassCoverage -p:TestClass=CalculatorLibrary.Tests.CalculatorTests -p:NoClean=true
```

## テストコード自体を確認する

このサンプルのテストコードは次のファイルにあります。

- `tests/CalculatorLibrary.Tests/CalculatorTests.cs`
- `tests/CalculatorLibrary.Tests/InvoiceFormatterTests.cs`

PowerShell で内容を確認する場合:

```powershell
Get-Content .\tests\CalculatorLibrary.Tests\CalculatorTests.cs
Get-Content .\tests\CalculatorLibrary.Tests\InvoiceFormatterTests.cs
```

## よく使うフィルター

| 目的 | コマンド例 |
| --- | --- |
| テストクラスの部分一致 | `--filter "FullyQualifiedName~CalculatorTests"` |
| テストメソッドの部分一致 | `--filter "FullyQualifiedName~Add_ReturnsSum"` |
| 2 クラスの OR 条件 | `--filter "FullyQualifiedName~CalculatorTests|FullyQualifiedName~InvoiceFormatterTests"` |
| 特定クラスを除外 | `--filter "FullyQualifiedName!~InvoiceFormatterTests"` |
