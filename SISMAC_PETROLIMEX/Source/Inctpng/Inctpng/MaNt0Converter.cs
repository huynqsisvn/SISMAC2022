using SasControls;
using SasVoucherLib;
using System;
using System.Globalization;
using System.Windows.Data;

namespace Inctpng
{
    public class MaNt0Converter : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            Console.WriteLine("Vao ne");
            return StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString() == StartupBase.SasObj.GetOption("M_MA_NT0").ToString() ? (object)"Visible" : (object)"Hidden";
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
