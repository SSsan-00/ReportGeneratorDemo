using CalculatorLibrary;

namespace CalculatorLibrary.Tests;

[TestClass]
public sealed class CalculatorTests
{
    private readonly Calculator _calculator = new();

    [TestMethod]
    public void Add_ReturnsSum()
    {
        var result = _calculator.Add(10, 32);

        Assert.AreEqual(42, result);
    }

    [TestMethod]
    public void Divide_ReturnsQuotient()
    {
        var result = _calculator.Divide(21, 3);

        Assert.AreEqual(7, result);
    }

    [TestMethod]
    public void Divide_ZeroDivisor_Throws()
    {
        Assert.ThrowsExactly<DivideByZeroException>(() => _calculator.Divide(10, 0));
    }
}
