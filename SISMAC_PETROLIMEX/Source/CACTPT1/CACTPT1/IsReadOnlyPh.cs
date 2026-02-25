using SasVoucherLib;
using System;
using System.Globalization;
using System.Windows.Data;

namespace CACTPT1
{
    public class IsReadOnlyPh : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            bool result = false;
            bool.TryParse(value.ToString(), out result);
            switch (parameter.ToString())
            {
                case "ong_ba":
                    if (result && StartUpTrans.M_ong_ba.Equals("1"))
                        return (object)false;
                    break;
                case "ngay_lct":
                    if (result && StartUpTrans.M_ngay_lct.Equals("1"))
                        return (object)false;
                    break;
            }
            return (object)true;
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
