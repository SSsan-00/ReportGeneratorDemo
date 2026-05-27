# MSTest でクラス別にテストを実行する方法

`dotnet test` の `--filter` は、MSTest のテストケース名、完全修飾名、カテゴリなどを条件にして実行対象を絞り込めます。

## テストクラス名で絞り込む

最も扱いやすい方法は `FullyQualifiedName~クラス名` です。`~` は部分一致です。

```bash
dotnet test ReportGeneratorDemo.sln --filter "FullyQualifiedName~CalculatorTests"
```

このサンプルでは、次のテストだけが実行されます。

- `CalculatorLibrary.Tests.CalculatorTests.Add_ReturnsSum`
- `CalculatorLibrary.Tests.CalculatorTests.Divide_ReturnsQuotient`
- `CalculatorLibrary.Tests.CalculatorTests.Divide_ZeroDivisor_Throws`

## 名前空間を含めて絞り込む

クラス名が重複する可能性がある場合は、名前空間を含めて部分一致させます。末尾の `.` によって、`CalculatorTests` で始まる別名のクラスと区別しやすくなります。

```bash
dotnet test ReportGeneratorDemo.sln --filter "FullyQualifiedName~CalculatorLibrary.Tests.CalculatorTests."
```

`FullyQualifiedName=CalculatorLibrary.Tests.CalculatorTests` のような完全一致は、MSTest ではメソッド名まで含む完全修飾名との一致になり、クラス単位の実行には使えません。

## メソッド単位で実行する

```bash
dotnet test ReportGeneratorDemo.sln --filter "FullyQualifiedName~CalculatorTests.Add_ReturnsSum"
```

## 複数条件を指定する

`|` は OR、`&` は AND として使えます。

```bash
dotnet test ReportGeneratorDemo.sln --filter "FullyQualifiedName~CalculatorTests|FullyQualifiedName~InvoiceFormatterTests"
```

シェルで `|` がパイプとして解釈されないよう、条件全体を引用符で囲んでください。

## カバレッジをクラス別実行と組み合わせる

クラス別に実行したテストだけでカバレッジを収集する場合:

```bash
dotnet test ReportGeneratorDemo.sln \
  --configuration Release \
  --filter "FullyQualifiedName~CalculatorTests" \
  --collect:"XPlat Code Coverage" \
  --results-directory artifacts/TestResults/CalculatorTests
```

その後、ReportGenerator で HTML 化します。

```bash
dotnet tool run reportgenerator \
  "-reports:artifacts/TestResults/CalculatorTests/**/coverage.cobertura.xml" \
  "-targetdir:artifacts/coverage-report-calculator" \
  "-reporttypes:Html;MarkdownSummaryGithub;TextSummary" \
  "-assemblyfilters:+CalculatorLibrary;-CalculatorLibrary.Tests"
```

## よく使うフィルター

| 目的 | コマンド例 |
| --- | --- |
| テストクラスの部分一致 | `--filter "FullyQualifiedName~CalculatorTests"` |
| テストメソッドの部分一致 | `--filter "FullyQualifiedName~Add_ReturnsSum"` |
| 2 クラスの OR 条件 | `--filter "FullyQualifiedName~CalculatorTests|FullyQualifiedName~InvoiceFormatterTests"` |
| 特定クラスを除外 | `--filter "FullyQualifiedName!~InvoiceFormatterTests"` |
