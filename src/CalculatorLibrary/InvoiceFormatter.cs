using System.Globalization;

namespace CalculatorLibrary;

public sealed class InvoiceFormatter
{
    public string FormatAmount(decimal amount, string cultureName)
    {
        var culture = CultureInfo.GetCultureInfo(cultureName);
        return amount.ToString("C", culture);
    }

    public string BuildInvoiceNumber(int year, int sequence)
    {
        if (year < 2000)
        {
            throw new ArgumentOutOfRangeException(nameof(year), "Year must be 2000 or later.");
        }

        if (sequence <= 0)
        {
            throw new ArgumentOutOfRangeException(nameof(sequence), "Sequence must be positive.");
        }

        return $"INV-{year}-{sequence:0000}";
    }
}
