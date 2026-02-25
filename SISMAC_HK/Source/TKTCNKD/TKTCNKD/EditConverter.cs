using System;
using System.Diagnostics;
using System.Globalization;
using System.Windows.Data;

namespace TKTCNKD
{
    [ValueConversion(typeof(string), typeof(bool))]
    internal class EditConverter : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            Debug.WriteLine(value, nameof(EditConverter));
            if (parameter == null || value == null)
                return (object)false;
            if (parameter.ToString().Trim() == "3" || parameter.ToString().Trim() == "4" || parameter.ToString().Trim() == "5")
            {
                if (value.ToString().Trim() != "3")
                    return (object)true;
            }
            else if (value.ToString().Trim() != "4")
                return (object)true;
            return (object)false;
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
