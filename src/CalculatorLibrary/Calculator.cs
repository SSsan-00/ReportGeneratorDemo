namespace CalculatorLibrary;

public sealed class Calculator
{
    public int Add(int left, int right)
    {
        return left + right;
    }

    public int Divide(int dividend, int divisor)
    {
        if (divisor == 0)
        {
            throw new DivideByZeroException("Divisor must not be zero.");
        }

        return dividend / divisor;
    }
}
