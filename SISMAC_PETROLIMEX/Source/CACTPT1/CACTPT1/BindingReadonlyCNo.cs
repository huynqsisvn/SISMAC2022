using System;
using System.Globalization;
using System.Windows.Data;

namespace CACTPT1
{
    public class BindingReadonlyCNo : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            return FrmCACTPT1.IsInEditMode != null && FrmCACTPT1.IsInEditMode.Value && value != null ? (object)!value.ToString().Trim().Equals("1") : (object)true;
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
