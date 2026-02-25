using SasVoucherLib;
using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace CACTPT1
{
    public class GrdCtColumnVisible : IMultiValueConverter
    {
        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture)
        {
            Visibility visibility = Visibility.Visible;
            if (values != null && (values[0] != DBNull.Value && values[0] != DependencyProperty.UnsetValue))
            {
                switch (parameter.ToString().Trim())
                {
                    case "ma_kh_i":
                        int result1 = 2;
                        int.TryParse(values[0].ToString(), out result1);
                        visibility = result1 == 3 ? Visibility.Visible : Visibility.Collapsed;
                        break;
                    case "ten_kh_i":
                        int result2 = 2;
                        int.TryParse(values[0].ToString(), out result2);
                        visibility = result2 != 3 || !StartUpTrans.M_LAN.Equals("V") ? Visibility.Collapsed : Visibility.Visible;
                        break;
                    case "ten_kh_i2":
                        int result3 = 2;
                        int.TryParse(values[0].ToString(), out result3);
                        visibility = result3 != 3 || !StartUpTrans.M_LAN.Equals("E") ? Visibility.Collapsed : Visibility.Visible;
                        break;
                    case "ten_tk_i":
                        visibility = StartUpTrans.M_LAN.Equals("V") ? Visibility.Visible : Visibility.Collapsed;
                        break;
                    case "ten_tk_i2":
                        visibility = StartUpTrans.M_LAN.Equals("E") ? Visibility.Visible : Visibility.Collapsed;
                        break;
                    case "tien_tt":
                        visibility = values[0].ToString().IndexOfAny(new char[2]
                        {
                          '2',
                          '9'
                        }) < 0 || !(values[1].ToString() != StartUpTrans.M_ma_nt0) ? Visibility.Collapsed : Visibility.Visible;
                        break;
                    case "tien":
                        visibility = values[0].ToString() != StartUpTrans.M_ma_nt0 ? Visibility.Visible : Visibility.Collapsed;
                        break;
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
