using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace CACTPT1
{
    public class BindingVisibility : IMultiValueConverter
    {
        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture)
        {
            string[] strArray = parameter.ToString().Trim().Split(';');
            Visibility visibility = Visibility.Visible;
            if (values != null && values[0] != DependencyProperty.UnsetValue)
            {
                switch (strArray[0])
                {
                    case "MaNt0":
                    case "NotMaNt0":
                        return new SasVoucherLib.BindingVisibility().Convert(values, targetType, parameter, culture);
                }
            }
            return (object)visibility;
        }

        public object[] ConvertBack(
          object value,
          Type[] targetTypes,
          object parameter,
          CultureInfo culture)
        {
            throw new NotImplementedException();
        }
    }
}
