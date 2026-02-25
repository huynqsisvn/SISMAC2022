using SasVoucherLib;
using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace INCTPXE
{
    public class BindingReadonly : IMultiValueConverter
    {
        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture)
        {
            bool flag = true;
            string[] strArray = parameter.ToString().Split(';');
            if (strArray.Length < 2)
                return (object)true;
            switch (strArray[0])
            {
                case "PH":
                    switch (strArray[1])
                    {
                        case "ong_ba":
                            if (values[0] != DependencyProperty.UnsetValue)
                            {
                                bool result = false;
                                bool.TryParse(values[0].ToString(), out result);
                                if (result && StartUpTrans.M_ong_ba.Equals("1") && result)
                                    flag = false;
                                break;
                            }
                            break;
                        case "ngay_lct":
                            if (values[0] != DependencyProperty.UnsetValue)
                            {
                                bool result = false;
                                bool.TryParse(values[0].ToString(), out result);
                                if (result && StartUpTrans.M_ngay_lct.Equals("1") && result)
                                    flag = false;
                                break;
                            }
                            break;
                    }
                    break;
                case "CT":
                    switch (strArray[1])
                    {
                        case "so_luong":
                            if (values[0] != DependencyProperty.UnsetValue && values[1] != DependencyProperty.UnsetValue)
                            {
                                bool result = false;
                                bool.TryParse(values[0].ToString(), out result);
                                if (result && (values[1] != DBNull.Value && !string.IsNullOrEmpty(values[1].ToString().Trim())))
                                    flag = false;
                                break;
                            }
                            break;
                        case "gia_nt":
                            if (values[0] != DependencyProperty.UnsetValue && values[1] != DependencyProperty.UnsetValue && (values[2] != DependencyProperty.UnsetValue && values[3] != DependencyProperty.UnsetValue) && values[4] != DependencyProperty.UnsetValue)
                            {
                                bool result1 = false;
                                bool.TryParse(values[1].ToString(), out result1);
                                if (result1)
                                {
                                    bool result2 = false;
                                    bool.TryParse(values[0].ToString(), out result2);
                                    int result3 = 0;
                                    int.TryParse(values[4].ToString(), out result3);
                                    int result4 = 0;
                                    if (int.TryParse(values[3].ToString(), out result4) && result4 == 1 && result3 == 2 && (values[2] != DBNull.Value && !string.IsNullOrEmpty(values[2].ToString()) && (Decimal)values[2] != new Decimal(0)))
                                        flag = false;
                                    if (result2 && (result3 == 1 || result3 == 4))
                                        flag = false;
                                }
                                break;
                            }
                            break;
                        case "tien_nt":
                            if (values[0] != DependencyProperty.UnsetValue && values[1] != DependencyProperty.UnsetValue && (values[2] != DependencyProperty.UnsetValue && values[3] != DependencyProperty.UnsetValue) && values[4] != DependencyProperty.UnsetValue && values[5] != DependencyProperty.UnsetValue)
                            {
                                bool result1 = false;
                                bool.TryParse(values[3].ToString(), out result1);
                                if (result1)
                                {
                                    double result2 = 0.0;
                                    double result3 = 0.0;
                                    bool result4 = false;
                                    bool.TryParse(values[2].ToString(), out result4);
                                    bool result5 = false;
                                    bool.TryParse(values[6].ToString(), out result5);
                                    double.TryParse(values[0].ToString(), out result2);
                                    double.TryParse(values[1].ToString(), out result3);
                                    int result6 = 0;
                                    int.TryParse(values[5].ToString(), out result6);
                                    int result7 = 0;
                                    if (int.TryParse(values[4].ToString(), out result7) && result7 == 1 && ((result4 || result2 * result3 == 0.0) && (result5 && (result6 == 1 || result6 == 4) || result6 == 2)))
                                        flag = false;
                                }
                                break;
                            }
                            break;
                        case "gia":
                            if (values[0] != DependencyProperty.UnsetValue && values[1] != DependencyProperty.UnsetValue && (values[2] != DependencyProperty.UnsetValue && values[3] != DependencyProperty.UnsetValue) && (values[4] != DependencyProperty.UnsetValue && values[5] != DependencyProperty.UnsetValue) && values[6] != DependencyProperty.UnsetValue)
                            {
                                bool result1 = false;
                                bool.TryParse(values[2].ToString(), out result1);
                                if (result1)
                                {
                                    Decimal result2 = new Decimal(0);
                                    Decimal result3 = new Decimal(0);
                                    bool result4 = false;
                                    bool.TryParse(values[1].ToString(), out result4);
                                    int result5 = 0;
                                    int.TryParse(values[6].ToString(), out result5);
                                    Decimal.TryParse(values[0].ToString(), out result2);
                                    Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"].ToString(), out result3);
                                    int result6 = 0;
                                    if (int.TryParse(values[5].ToString(), out result6) && result6 == 1 && (result5 == 2 && result2 * result3 == new Decimal(0)) && (values[4] != DBNull.Value && !string.IsNullOrEmpty(values[4].ToString()) && (Decimal)values[4] != new Decimal(0)))
                                        flag = false;
                                    if (result4 && (result5 == 1 || result5 == 4))
                                        flag = false;
                                }
                                break;
                            }
                            break;
                        case "tien":
                            if (values[0] != DependencyProperty.UnsetValue && values[1] != DependencyProperty.UnsetValue && (values[2] != DependencyProperty.UnsetValue && values[3] != DependencyProperty.UnsetValue) && values[4] != DependencyProperty.UnsetValue && values[5] != DependencyProperty.UnsetValue)
                            {
                                bool result1 = false;
                                bool.TryParse(values[3].ToString(), out result1);
                                if (result1)
                                {
                                    double result2 = 0.0;
                                    double result3 = 0.0;
                                    bool result4 = false;
                                    double.TryParse(values[0].ToString(), out result2);
                                    double.TryParse(values[1].ToString(), out result3);
                                    bool.TryParse(values[2].ToString(), out result4);
                                    bool result5 = false;
                                    bool.TryParse(values[7].ToString(), out result5);
                                    int result6 = 0;
                                    int.TryParse(values[6].ToString(), out result6);
                                    int result7 = 0;
                                    if (int.TryParse(values[5].ToString(), out result7) && result7 == 1 && ((result4 || result2 * result3 == 0.0) && (result5 && (result6 == 1 || result6 == 4) || result6 == 2)))
                                        flag = false;
                                    break;
                                }
                                break;
                            }
                            if (values[0] == DependencyProperty.UnsetValue)
                            {
                                flag = false;
                                break;
                            }
                            break;
                        case "tk_co":
                            if (values[0] != DependencyProperty.UnsetValue && values[1] != DependencyProperty.UnsetValue && values[2] != DependencyProperty.UnsetValue)
                            {
                                bool result1 = false;
                                bool.TryParse(values[1].ToString(), out result1);
                                if (result1)
                                {
                                    int result2 = 0;
                                    if (int.TryParse(values[2].ToString(), out result2) && result2 == 1)
                                    {
                                        int result3 = 0;
                                        if (int.TryParse(values[0].ToString(), out result3) && result3 == 1)
                                            flag = false;
                                    }
                                }
                                break;
                            }
                            break;
                        case "ma_nx_i":
                            if (values[0] != DependencyProperty.UnsetValue && values[1] != DependencyProperty.UnsetValue)
                            {
                                bool result = false;
                                bool.TryParse(values[1].ToString(), out result);
                                if (result)
                                {
                                    flag = (bool)values[0];
                                    break;
                                }
                                break;
                            }
                            bool result8 = false;
                            if (values[1] != DependencyProperty.UnsetValue)
                                bool.TryParse(values[1].ToString(), out result8);
                            if (result8)
                                flag = false;
                            break;
                    }
                    break;
            }
            return (object)flag;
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
