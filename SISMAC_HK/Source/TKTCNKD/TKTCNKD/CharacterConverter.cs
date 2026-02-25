using System;
using System.Data;
using System.Globalization;
using System.Windows.Data;

namespace TKTCNKD
{
    [ValueConversion(typeof(string), typeof(bool))]
    internal class CharacterConverter : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            if (parameter == null || value == null)
                return value;
            DataView defaultView = (value as DataView).ToTable().DefaultView;
            defaultView.RowFilter = "chapter = " + parameter.ToString();
            return defaultView;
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
