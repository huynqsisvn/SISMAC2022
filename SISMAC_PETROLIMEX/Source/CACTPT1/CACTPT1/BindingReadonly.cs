using SasVoucherLib;
using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace CACTPT1
{
    public class BindingReadonly : IMultiValueConverter
    {
        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture)
        {
            if (FrmCACTPT1.IsInEditMode != null && FrmCACTPT1.IsInEditMode.Value && values != null && (values[0] != DBNull.Value && values[0] != DependencyProperty.UnsetValue))
            {
                string[] strArray = parameter.ToString().Trim().Split(';');
                switch (strArray[0])
                {
                    case "PH":
                        switch (strArray[1])
                        {
                            case "ong_ba":
                                if (StartUpTrans.M_ong_ba.Equals("1"))
                                    return (object)false;
                                break;
                            case "ngay_lct":
                                if (StartUpTrans.M_ngay_lct.Equals("1"))
                                    return (object)false;
                                break;
                            case "ma_gd":
                                if (values != null && (values[0] != DBNull.Value && values[0] != DependencyProperty.UnsetValue))
                                    return StartUpTrans.DsTrans.Tables[1].DefaultView.Count == 0 ? (object)false : (StartUpTrans.DsTrans.Tables[1].DefaultView[0]["tk_i"] == DBNull.Value ? 0 : (!string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[0]["tk_i"].ToString()) ? 1 : 0));
                                break;
                            case "ma_kh":
                                if (values[0] != DBNull.Value && values[0] != DependencyProperty.UnsetValue)
                                {
                                    if (values[0].ToString() != "1")
                                        return (object)false;
                                    return StartUpTrans.DsTrans.Tables[1].DefaultView.Count == 0 ? (object)false : (StartUpTrans.DsTrans.Tables[1].DefaultView[0]["tk_i"] == DBNull.Value ? 0 : (!string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[0]["tk_i"].ToString()) ? 1 : 0));
                                }
                                break;
                            case "han_tt":
                                if (values[0] != DBNull.Value && values[0] != DependencyProperty.UnsetValue && values[0].ToString() == "4")
                                    return (object)false;
                                break;
                            case "sua_tggs":
                                bool result1;
                                bool.TryParse(values[1].ToString(), out result1);
                                if (!result1)
                                    return (object)false;
                                return values[0].ToString() != "2" ? (object)false : (object)true;
                        }
                        break;
                    case "CT":
                        switch (strArray[1])
                        {
                            case "tien":
                                if (!values[2].Equals(DependencyProperty.UnsetValue) && (bool)values[2])
                                    return (object)false;
                                break;
                            case "tien_tt":
                                if (!values[2].Equals(DependencyProperty.UnsetValue) && (bool)values[2])
                                    return (object)false;
                                break;
                            case "TT_QD":
                                if (!values[0].Equals(DependencyProperty.UnsetValue) && !values[1].Equals(DependencyProperty.UnsetValue))
                                    return (object)(values[0].ToString() == values[1].ToString());
                                break;
                            case "ty_gia_ht2":
                                if (values[0] == DependencyProperty.UnsetValue || values[1] == DependencyProperty.UnsetValue || values[2] == DependencyProperty.UnsetValue)
                                    return (object)true;
                                if (!(bool)values[0])
                                    return (object)true;
                                if ((bool)values[1])
                                    return (object)false;
                                int result2 = 0;
                                int.TryParse(values[2].ToString(), out result2);
                                return result2 == 2 ? (object)false : (object)true;
                        }
                        break;
                }
            }
            return (object)true;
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
