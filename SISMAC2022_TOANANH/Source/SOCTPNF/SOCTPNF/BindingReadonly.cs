using SasVoucherLib;
using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;

namespace SOCTPNF
{
    internal class BindingReadonly : IMultiValueConverter
    {
        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture)
        {
            bool flag1 = true;
            if (FrmSOCTPNF.IsInEditMode != null && !FrmSOCTPNF.IsInEditMode.Value)
                return (object)true;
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
                                if (result && StartUpTrans.M_ong_ba.Equals("1"))
                                    flag1 = false;
                                break;
                            }
                            break;
                        case "ngay_lct":
                            if (values[0] != DependencyProperty.UnsetValue)
                            {
                                bool result = false;
                                bool.TryParse(values[0].ToString(), out result);
                                if (result && StartUpTrans.M_ngay_lct.Equals("1"))
                                    flag1 = false;
                                break;
                            }
                            break;
                        case "ma_bp":
                            if (values[0] != DependencyProperty.UnsetValue)
                            {
                                bool result = false;
                                bool.TryParse(values[0].ToString(), out result);
                                if (result && StartUp.M_bp_bh.ToString().Equals("1"))
                                    flag1 = false;
                                break;
                            }
                            break;
                        case "ma_tc":
                            if (values[0] != DependencyProperty.UnsetValue && values[1] != DependencyProperty.UnsetValue)
                            {
                                bool result = false;
                                bool.TryParse(values[0].ToString(), out result);
                                bool flag2 = false;
                                if (values[1].ToString().Equals("1"))
                                    flag2 = true;
                                if (result && flag2)
                                    flag1 = false;
                                break;
                            }
                            break;
                        case "T_thue":
                        case "T_thue_nt":
                            if (values[0] != DependencyProperty.UnsetValue && values[1] != DependencyProperty.UnsetValue)
                            {
                                bool result = false;
                                bool.TryParse(values[0].ToString(), out result);
                                bool flag2 = false;
                                if (values[1].ToString().Equals("1"))
                                    flag2 = true;
                                if (result && flag2)
                                    flag1 = false;
                                break;
                            }
                            break;
                    }
                    break;
                case "CT":
                    switch (strArray[1])
                    {
                        case "gia_nt2":
                            Decimal result1 = new Decimal(0);
                            Decimal.TryParse(values[0].ToString(), out result1);
                            if (result1 != new Decimal(0))
                            {
                                flag1 = false;
                                break;
                            }
                            break;
                        case "tien_nt2":
                            Decimal result2 = new Decimal(0);
                            Decimal result3 = new Decimal(0);
                            bool result4 = false;
                            Decimal.TryParse(values[0].ToString(), out result2);
                            Decimal.TryParse(values[1].ToString(), out result3);
                            bool.TryParse(values[2].ToString(), out result4);
                            if (result2 == new Decimal(0) || result2 * result3 == new Decimal(0) || result4)
                            {
                                flag1 = false;
                                break;
                            }
                            break;
                        case "ck_nt":
                            Decimal result5 = new Decimal(0);
                            Decimal.TryParse(values[0].ToString(), out result5);
                            if (result5 != new Decimal(0))
                            {
                                flag1 = false;
                                break;
                            }
                            break;
                        case "ck":
                            Decimal result6 = new Decimal(0);
                            Decimal result7 = new Decimal(0);
                            Decimal result8 = new Decimal(0);
                            bool result9 = false;
                            Decimal.TryParse(values[0].ToString(), out result6);
                            bool.TryParse(values[1].ToString(), out result9);
                            Decimal.TryParse(values[2].ToString(), out result8);
                            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"].ToString(), out result7);
                            if (result8 != new Decimal(0) && (result6 * result7 == new Decimal(0) || result9))
                            {
                                flag1 = false;
                                break;
                            }
                            break;
                        case "gia_nt":
                            Decimal result10 = new Decimal(0);
                            Decimal result11 = new Decimal(1);
                            bool result12 = false;
                            Decimal.TryParse(values[0].ToString(), out result10);
                            bool.TryParse(values[1].ToString(), out result12);
                            Decimal.TryParse(values[2].ToString(), out result11);
                            flag1 = result12 && (result11 == new Decimal(1) || result11 == new Decimal(4));
                            break;
                        case "tien_nt":
                            Decimal result13 = new Decimal(0);
                            Decimal result14 = new Decimal(0);
                            Decimal result15 = new Decimal(1);
                            bool result16 = false;
                            bool result17 = false;
                            Decimal.TryParse(values[0].ToString(), out result13);
                            Decimal.TryParse(values[1].ToString(), out result14);
                            bool.TryParse(values[2].ToString(), out result16);
                            bool.TryParse(values[3].ToString(), out result17);
                            Decimal.TryParse(values[4].ToString(), out result15);
                            if ((result15 == new Decimal(1) && !result17 && result13 != new Decimal(0) || result15 == new Decimal(0)) && result14 == new Decimal(0))
                            {
                                flag1 = false;
                                break;
                            }
                            break;
                        case "gia2":
                            Decimal result18 = new Decimal(0);
                            Decimal result19 = new Decimal(0);
                            Decimal result20 = new Decimal(0);
                            bool result21 = false;
                            Decimal.TryParse(values[0].ToString(), out result18);
                            Decimal.TryParse(values[1].ToString(), out result19);
                            bool.TryParse(values[2].ToString(), out result21);
                            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"].ToString(), out result20);
                            if (result18 != new Decimal(0) && result19 == new Decimal(0) || result18 != new Decimal(0) && result19 != new Decimal(0) && result21 || result18 != new Decimal(0) && result19 * result20 == new Decimal(0))
                            {
                                flag1 = false;
                                break;
                            }
                            break;
                        case "tien2":
                            Decimal result22 = new Decimal(0);
                            Decimal result23 = new Decimal(0);
                            bool result24 = false;
                            Decimal.TryParse(values[0].ToString(), out result22);
                            bool.TryParse(values[1].ToString(), out result24);
                            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"].ToString(), out result23);
                            if (result24 || result22 * result23 == new Decimal(0))
                            {
                                flag1 = false;
                                break;
                            }
                            break;
                        case "gia":
                            Decimal result25 = new Decimal(0);
                            Decimal result26 = new Decimal(0);
                            Decimal result27 = new Decimal(0);
                            Decimal result28 = new Decimal(1);
                            bool result29 = false;
                            bool result30 = false;
                            Decimal.TryParse(values[0].ToString(), out result25);
                            Decimal.TryParse(values[1].ToString(), out result26);
                            bool.TryParse(values[2].ToString(), out result29);
                            bool.TryParse(values[3].ToString(), out result30);
                            Decimal.TryParse(values[4].ToString(), out result28);
                            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"].ToString(), out result27);
                            flag1 = !result30 && !(result26 * result27 == new Decimal(0)) && (result28 == new Decimal(1) || result28 == new Decimal(4));
                            break;
                        case "tien":
                            Decimal result31 = new Decimal(0);
                            Decimal result32 = new Decimal(1);
                            Decimal result33 = new Decimal(0);
                            bool result34 = false;
                            bool result35 = false;
                            Decimal.TryParse(values[0].ToString(), out result31);
                            bool.TryParse(values[1].ToString(), out result34);
                            bool.TryParse(values[2].ToString(), out result35);
                            Decimal.TryParse(values[3].ToString(), out result32);
                            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"].ToString(), out result33);
                            if ((!(result32 == new Decimal(1)) || !result35) && !(result32 == new Decimal(0)) && (result31 * result33 == new Decimal(0) || result34))
                            {
                                flag1 = false;
                                break;
                            }
                            break;
                        case "tk_vt":
                            Decimal result36 = new Decimal(0);
                            flag1 = false;
                            Decimal.TryParse(values[2].ToString(), out result36);
                            if (result36 != new Decimal(1))
                            {
                                Decimal result37 = new Decimal(0);
                                Decimal.TryParse(values[0].ToString(), out result37);
                                if (result37 != new Decimal(1))
                                    flag1 = true;
                                break;
                            }
                            break;
                        case "tk_tl":
                            if (values[0] != DependencyProperty.UnsetValue && values[1] != DependencyProperty.UnsetValue)
                            {
                                bool result37 = false;
                                flag1 = true;
                                bool.TryParse(values[0].ToString(), out result37);
                                if (result37 && values[1].ToString().Trim() == "0")
                                    flag1 = false;
                                break;
                            }
                            break;
                        case "tk_km_i":
                            Decimal result38 = new Decimal(0);
                            Decimal.TryParse(values[0].ToString(), out result38);
                            if (result38 == new Decimal(1))
                            {
                                flag1 = false;
                                break;
                            }
                            break;
                        case "tk_ck":
                            Decimal result39 = new Decimal(0);
                            Decimal.TryParse(values[0].ToString(), out result39);
                            if (result39 != new Decimal(0))
                            {
                                flag1 = false;
                                break;
                            }
                            break;
                        case "ma_kh2":
                            Decimal result40 = new Decimal(0);
                            Decimal.TryParse(values[0].ToString(), out result40);
                            if (result40 == new Decimal(1))
                            {
                                flag1 = false;
                                break;
                            }
                            break;
                        case "ma_kh2_ph":
                        case "tk_thue_co_IsReadOnly":
                            bool result41 = false;
                            bool.TryParse(values[1].ToString(), out result41);
                            if ((values[0].ToString().Equals("1") || values.Length > 2 && values[2].ToString() == "0") && result41)
                            {
                                flag1 = false;
                                break;
                            }
                            break;
                        case "tk_thue_no_IsReadOnly":
                            bool result42 = false;
                            bool.TryParse(values[1].ToString(), out result42);
                            if (result42)
                            {
                                string tk = values[0].ToString().Trim();
                                if (tk == "" || StartUp.IsTkMe(tk))
                                    flag1 = false;
                                break;
                            }
                            break;
                    }
                    break;
            }
            return (object)flag1;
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
