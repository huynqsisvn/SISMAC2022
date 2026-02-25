using System;
using System.Globalization;
using System.Windows.Data;

namespace INCTPKK
{
    internal class BindingTextStatus : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            return (bool)value ? "Xử lý" : "Trạng thái";
        }

        public object ConvertBack(
          object value,
          Type targetType,
          object parameter,
          CultureInfo culture)
        {
            throw new NotImplementedException();
        }
    }
}
