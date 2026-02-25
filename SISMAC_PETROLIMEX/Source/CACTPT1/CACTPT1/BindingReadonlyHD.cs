using SasVoucherLib;
using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace CACTPT1
{
    public class BindingReadonlyHD : IMultiValueConverter
    {
        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture)
        {
            if (FrmCACTPT1.IsInEditMode == null || !FrmCACTPT1.IsInEditMode.Value || values == null || (values[0] == DBNull.Value || values[0] == DependencyProperty.UnsetValue))
                return (object)true;
            string str = parameter.ToString().Trim();
            if (str.Equals("tien"))
                return !values[2].Equals(DependencyProperty.UnsetValue) && (bool)values[2] ? (object)false : (object)true;
            if (!str.Equals("tien_tt"))
                return (object)false;
            if (!values[2].Equals(DependencyProperty.UnsetValue) && (bool)values[2])
                return (object)false;
            return !values[0].Equals(DependencyProperty.UnsetValue) && !values[1].Equals(DependencyProperty.UnsetValue) && !string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"].ToString()) && System.Convert.ToDouble(values[0]) * System.Convert.ToDouble(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"].ToString()) == 0.0 ? (object)false : (object)true;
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
