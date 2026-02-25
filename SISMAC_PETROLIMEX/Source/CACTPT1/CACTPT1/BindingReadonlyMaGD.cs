using SasVoucherLib;
using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace CACTPT1
{
    public class BindingReadonlyMaGD : IMultiValueConverter
    {
        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture)
        {
            if (values == null || (values[0] == DBNull.Value || values[0] == DependencyProperty.UnsetValue))
                return (object)true;
            return StartUpTrans.DsTrans.Tables[1].DefaultView.Count == 0 ? (object)false : (StartUpTrans.DsTrans.Tables[1].DefaultView[0]["tk_i"] == DBNull.Value ? 0 : (!string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[0]["tk_i"].ToString()) ? 1 : 0));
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
