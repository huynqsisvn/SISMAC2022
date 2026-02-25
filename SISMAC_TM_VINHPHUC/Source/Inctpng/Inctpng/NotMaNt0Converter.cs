using SasControls;
using System;
using System.Globalization;
using System.Windows.Data;

namespace Inctpng
{
    public class NotMaNt0Converter : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            Console.WriteLine("Vao ne");
            return value.ToString().Trim().Equals(StartupBase.SasObj.GetOption("M_MA_NT0").ToString().Trim()) ? (object)"Hidden" : (object)"Visible";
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
