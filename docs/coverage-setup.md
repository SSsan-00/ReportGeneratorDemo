# 既存の MSTest プロジェクトへカバレッジ HTML レポートを導入する

外部依存がないアプリ本体のプロジェクトでも、カバレッジ収集と HTML 生成は導入できます。依存を追加するのは基本的にテストプロジェクト側だけです。

## 導入方針

- アプリ本体のプロジェクトには追加パッケージを入れない
- `coverlet.collector` は Visual Studio の NuGet GUI でテストプロジェクトだけに追加する
- ReportGenerator は NuGet 由来の `dotnet tool` として管理する
- 開発者が実行する標準コマンドは `dotnet msbuild` に寄せる
- 生成物は `artifacts/` 配下に出力し、Git 管理対象から外す

役割は次のように分けます。

```text
coverlet.collector
  -> テスト実行時にカバレッジを収集するためのパッケージ
  -> テストプロジェクトだけに PackageReference として追加

dotnet-reportgenerator-globaltool
  -> coverage.cobertura.xml を HTML に変換する CLI ツール
  -> dotnet tool として dotnet-tools.json で管理
```

## 1. テストプロジェクトへ coverlet.collector を追加する

Visual Studio の NuGet GUI から追加する場合は、**テストプロジェクトだけ**にチェックを入れて `coverlet.collector` をインストールします。アプリ本体のプロジェクトにはチェックを入れません。

```text
src\Product\Product.csproj
  -> チェックしない

tests\Product.Tests\Product.Tests.csproj
  -> coverlet.collector をインストールする
```

CLI で追加する場合は、PowerShell でソリューションのルートへ移動してから、テストプロジェクトにだけ追加します。

```powershell
cd <ソリューションのルート>
```

```powershell
dotnet add .\tests\<TestProject>\<TestProject>.csproj package coverlet.collector
```

例:

```powershell
dotnet add .\tests\CalculatorLibrary.Tests\CalculatorLibrary.Tests.csproj package coverlet.collector
```

追加後、変更されるのはテストプロジェクトの `.csproj` です。

```xml
<PackageReference Include="coverlet.collector" Version="x.x.x">
  <PrivateAssets>all</PrivateAssets>
  <IncludeAssets>runtime; build; native; contentfiles; analyzers; buildtransitive</IncludeAssets>
</PackageReference>
```

本体プロジェクトに `coverlet.collector` を追加する必要はありません。

## 2. ReportGenerator をローカルツールとして追加する

ReportGenerator は、Visual Studio の NuGet GUI でテストプロジェクトに入れるのではなく、`dotnet tool` として管理します。実体は NuGet から取得されますが、`PackageReference` ではなく `dotnet-tools.json` に記録されます。

まだ tool manifest がない場合は作成します。

```powershell
dotnet new tool-manifest
```

このコマンドにより、通常は次のファイルが作成されます。

```text
.config\dotnet-tools.json
```

ReportGenerator を追加します。

```powershell
dotnet tool install dotnet-reportgenerator-globaltool
```

このリポジトリのように `dotnet-tools.json` をルートで管理する場合は、そのファイルに ReportGenerator のバージョンとコマンド名が記録されます。

```json
{
  "tools": {
    "dotnet-reportgenerator-globaltool": {
      "version": "5.4.18",
      "commands": [
        "reportgenerator"
      ]
    }
  }
}
```

すでに `dotnet-tools.json` があるリポジトリでは、別端末や別PCで次を実行すれば同じツールを復元できます。

```powershell
dotnet tool restore
```

インストール済みのツールを確認する場合:

```powershell
dotnet tool list
```

ReportGenerator の実行形式:

```powershell
dotnet tool run reportgenerator
```

`dotnet tool` は開発用 CLI ツールを管理する仕組みです。アプリ本体やテストコードから参照するライブラリではないため、本体プロジェクトの依存関係は汚しません。

## 3. ソリューションファイル名とアセンブリ名を確認する

ソリューションファイル名は、ソリューションのルートで次を実行して確認します。

```powershell
Get-ChildItem -Filter *.sln
```

アセンブリ名は、通常は `.csproj` のファイル名から拡張子を除いた名前です。プロジェクトファイルを確認します。

```powershell
Get-ChildItem -Recurse -Filter *.csproj
```

例:

```text
src\OrderApp\OrderApp.csproj
  -> OrderApp

tests\OrderApp.Tests\OrderApp.Tests.csproj
  -> OrderApp.Tests
```

`.csproj` に `<AssemblyName>` が指定されている場合は、その値を使います。

```powershell
Get-ChildItem -Recurse -Filter *.csproj | Select-String -Pattern "<AssemblyName>"
```

何も表示されなければ、基本的に `.csproj` のファイル名がアセンブリ名です。

`CABAO.html` を使う場合は、HTML内の `projectSettings` を環境に合わせて変更します。

```js
const projectSettings = {
  solution: ".\\OrderApp.sln",
  productAssembly: "OrderApp",
  testAssembly: "OrderApp.Tests"
};
```

## 4. カバレッジを収集する

`dotnet test` に `--collect:"XPlat Code Coverage"` を付けます。

```powershell
dotnet test .\<YourSolution>.sln `
  --collect:"XPlat Code Coverage" `
  --results-directory .\artifacts\TestResults
```

実行後、`artifacts\TestResults\<GUID>\coverage.cobertura.xml` が生成されます。

## 5. ReportGenerator で HTML 化する

```powershell
dotnet tool run reportgenerator `
  "-reports:.\artifacts\TestResults\**\coverage.cobertura.xml" `
  "-targetdir:.\artifacts\coverage-report" `
  "-reporttypes:Html;MarkdownSummaryGithub;TextSummary"
```

テストプロジェクトをレポート対象から除外し、アプリ本体だけを見たい場合は `-assemblyfilters` を指定します。

```powershell
dotnet tool run reportgenerator `
  "-reports:.\artifacts\TestResults\**\coverage.cobertura.xml" `
  "-targetdir:.\artifacts\coverage-report" `
  "-reporttypes:Html;MarkdownSummaryGithub;TextSummary" `
  "-assemblyfilters:+<本体AssemblyName>;-<TestAssemblyName>"
```

このリポジトリの例:

```powershell
dotnet tool run reportgenerator `
  "-reports:.\artifacts\TestResults\**\coverage.cobertura.xml" `
  "-targetdir:.\artifacts\coverage-report" `
  "-reporttypes:Html;MarkdownSummaryGithub;TextSummary" `
  "-assemblyfilters:+CalculatorLibrary;-CalculatorLibrary.Tests"
```

## 6. HTML レポートを開く

```powershell
start .\artifacts\coverage-report\index.html
```

HTML レポートでは、未カバー行が赤、部分的にカバーされた分岐がオレンジで表示されます。

## 日常的に使うコマンド

このリポジトリでは `build/Coverage.proj` にカバレッジ生成用ターゲットを用意しています。セットアップ後、全体カバレッジは次で生成します。

```powershell
dotnet msbuild .\build\Coverage.proj -t:Coverage
```

担当クラスごとのエビデンスは次で生成します。

```powershell
dotnet msbuild .\build\Coverage.proj -t:ClassCoverage -p:TestClass=CalculatorLibrary.Tests.CalculatorTests
```

`TestClass` には完全修飾テストクラス名を指定します。完全修飾テストクラス名は、テストコードの `namespace` と `class` をつなげた名前です。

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

TRX から確認する場合:

```powershell
dotnet test .\<YourSolution>.sln --logger "trx;LogFileName=tests.trx" --results-directory .\artifacts\TestResults\Discovery
Select-String .\artifacts\TestResults\Discovery\tests.trx -Pattern "className="
```

出力先:

```text
artifacts\coverage-evidence\CalculatorLibrary.Tests.CalculatorTests\index.html
artifacts\coverage-evidence\CalculatorLibrary.Tests.CalculatorTests\Summary.txt
artifacts\coverage-evidence\CalculatorLibrary.Tests.CalculatorTests\SummaryGithub.md
```

古い結果を削除せずに追加集計したい場合だけ、`NoClean=true` を指定します。

```powershell
dotnet msbuild .\build\Coverage.proj -t:ClassCoverage -p:TestClass=CalculatorLibrary.Tests.CalculatorTests -p:NoClean=true
```

`build/Coverage.proj` を用意しない場合は、次の 2 つを手動で実行します。

```powershell
dotnet test .\<YourSolution>.sln `
  --collect:"XPlat Code Coverage" `
  --results-directory .\artifacts\TestResults

dotnet tool run reportgenerator `
  "-reports:.\artifacts\TestResults\**\coverage.cobertura.xml" `
  "-targetdir:.\artifacts\coverage-report" `
  "-reporttypes:Html;MarkdownSummaryGithub;TextSummary"
```

## Git 管理から除外する生成物

`.gitignore` に次を追加しておくと、テスト結果と HTML レポートをコミットせずに済みます。

```gitignore
artifacts/TestResults/
artifacts/coverage-report/
*.trx
*.coverage
*.coveragexml
```
