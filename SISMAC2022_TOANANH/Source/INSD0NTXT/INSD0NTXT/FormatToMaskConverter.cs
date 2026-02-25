
using System;
using System.Globalization;
using System.Windows.Data;

namespace INSD0NTXT
{
  internal class FormatToMaskConverter : IValueConverter
  {
    public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
    {
      return (object) "{double:-6.5}";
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
