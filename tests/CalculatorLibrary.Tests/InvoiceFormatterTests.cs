using CalculatorLibrary;

namespace CalculatorLibrary.Tests;

[TestClass]
public sealed class InvoiceFormatterTests
{
    private readonly InvoiceFormatter _formatter = new();

    [TestMethod]
    public void BuildInvoiceNumber_ReturnsPaddedNumber()
    {
        var result = _formatter.BuildInvoiceNumber(2026, 12);

        Assert.AreEqual("INV-2026-0012", result);
    }

    [TestMethod]
    public void BuildInvoiceNumber_InvalidYear_Throws()
    {
        Assert.ThrowsExactly<ArgumentOutOfRangeException>(() => _formatter.BuildInvoiceNumber(1999, 1));
    }

    [TestMethod]
    public void FormatAmount_UsesCultureCurrency()
    {
        var result = _formatter.FormatAmount(1234m, "en-US");

        Assert.AreEqual("$1,234.00", result);
    }
}
