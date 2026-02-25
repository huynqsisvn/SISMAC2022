using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace GLBK1_3
{
    internal class BindingCheckBox : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            return value != DependencyProperty.UnsetValue && !string.IsNullOrEmpty(value.ToString().Trim()) ? (object)true : (object)false;
        }

        public object ConvertBack(
          object value,
          Type targetType,
          object parameter,
          CultureInfo culture)
        {
            return (object)null;
        }
    }
}
