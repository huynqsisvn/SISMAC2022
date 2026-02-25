using System;
using System.Globalization;
using System.Windows.Data;

namespace TKTCNKD
{
    [ValueConversion(typeof(Decimal), typeof(bool))]
    internal class KhongAmConvertor : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            return (object)((Decimal)value == new Decimal(1));
        }

        public object ConvertBack(
          object value,
          Type targetType,
          object parameter,
          CultureInfo culture)
        {
            return (object)((bool)value ? 1 : 0);
        }
    }
}
