using SasControls;
using SasFormReport;
using System;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Markup;
using System.Windows.Threading;

namespace Arttpb
{
    public partial class ArttpbLoc : FormFilter, IPhanbo
    {
        public ArttpbLoc()
        {
            this.InitializeComponent();
        }

        private void ArttpbLoc_Loaded(object sender, RoutedEventArgs e)
        {
            this.txtMa_dvcs.SearchInit();
            this.txtMa_kh.SearchInit();
            this.txtTk.SearchInit();
            this.txtTen_dvcs.Text = this.txtMa_dvcs.RowResult == null ? "" : (StartupBase.SasObj.GetOption("M_LAN").ToString() == "V" ? this.txtMa_dvcs.RowResult["ten_dvcs"].ToString() : this.txtMa_dvcs.RowResult["ten_dvcs2"].ToString());
            this.txtTen_kh.Text = this.txtMa_kh.RowResult == null ? "" : (StartupBase.SasObj.GetOption("M_LAN").ToString() == "V" ? this.txtMa_kh.RowResult["ten_kh"].ToString() : this.txtMa_kh.RowResult["ten_kh2"].ToString());
            this.txtTen_tk.Text = this.txtTk.RowResult == null ? "" : (StartupBase.SasObj.GetOption("M_LAN").ToString() == "V" ? this.txtTk.RowResult["ten_tk"].ToString() : this.txtTk.RowResult["ten_tk2"].ToString());
            this.Dispatcher.BeginInvoke((Delegate)new Action(() =>
           {
               DataSet dataSet = StartupBase.SasObj.ExcuteReader(new SqlCommand("select count(1) from dmdvcs"));
               if (dataSet == null || dataSet.Tables.Count <= 0 || dataSet.Tables[0].Rows.Count <= 0)
                   return;
               this.txtMa_dvcs.IsReadOnly = ArttpbLoc.ToDec(dataSet.Tables[0].Rows[0][0]) <= 1;
           }), DispatcherPriority.Background);
            this.txtMa_nt.Text = StartUp.M_Ma_nt0;
            this.txtMa_nt.IsFocus = true;
            this.txtMa_nt.SelectAllOnFocus = true;
        }

        public static int ToDec(object value)
        {
            if (value == null || value is DBNull)
                return 0;
            return (int)value;
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if (this.txtNgay_ct1.Value is DBNull || this.txtNgay_ct1.Value == null || !this.txtNgay_ct1.IsValueValid || this.txtNgay_ct1.Value.ToString() == "")
            {
                int num = (int)ExMessageBox.Show(-2605, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", StartupBase.SasObj.GetSysvar("M_SAS_VER").ToString(), MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtNgay_ct1.Focus();
            }
            else if (this.txtNgay_ct2.Value is DBNull || this.txtNgay_ct2.Value == null || !this.txtNgay_ct2.IsValueValid || this.txtNgay_ct2.Value.ToString() == "")
            {
                int num = (int)ExMessageBox.Show(-2610, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", StartupBase.SasObj.GetSysvar("M_SAS_VER").ToString(), MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtNgay_ct2.Focus();
            }
            else if ((DateTime)this.txtNgay_ct1.Value > (DateTime)this.txtNgay_ct2.Value)
            {
                int num = (int)ExMessageBox.Show(-2620, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtNgay_ct2.Focus();
            }
            else
                this.DialogResult = new bool?(true);
        }

        private void txtTk_LostFocus(object sender, RoutedEventArgs e)
        {
            AutoCompleteTextBox autoCompleteTextBox = sender as AutoCompleteTextBox;
            if (autoCompleteTextBox.RowResult == null)
            {
                this.txtTen_tk.Text = "";
            }
            else
            {
                try
                {
                    this.txtTen_tk.Text = StartupBase.M_LAN.Equals("V") ? autoCompleteTextBox.RowResult["ten_tk"].ToString() : autoCompleteTextBox.RowResult["ten_tk2"].ToString();
                }
                catch (Exception ex)
                {
                    Debug.WriteLine(ex.Message);
                }
            }
        }

        private void txtTk_tt_LostFocus(object sender, RoutedEventArgs e)
        {
            AutoCompleteTextBox autoCompleteTextBox = sender as AutoCompleteTextBox;
            if (autoCompleteTextBox.RowResult == null)
            {
                this.txtTen_tk.Text = "";
            }
            else
            {
                try
                {
                    this.txtTen_tk_tt.Text = StartupBase.M_LAN.Equals("V") ? autoCompleteTextBox.RowResult["ten_tk"].ToString() : autoCompleteTextBox.RowResult["ten_tk2"].ToString();
                }
                catch (Exception ex)
                {
                    Debug.WriteLine(ex.Message);
                }
            }
        }

        private void txtMa_kh_LostFocus(object sender, RoutedEventArgs e)
        {
            AutoCompleteTextBox autoCompleteTextBox = sender as AutoCompleteTextBox;
            autoCompleteTextBox.Text = autoCompleteTextBox.Text.ToUpper();
            if (autoCompleteTextBox.RowResult == null)
            {
                this.txtTen_kh.Text = "";
            }
            else
            {
                try
                {
                    this.txtTen_kh.Text = StartupBase.M_LAN.Equals("V") ? autoCompleteTextBox.RowResult["ten_kh"].ToString() : autoCompleteTextBox.RowResult["ten_kh2"].ToString();
                }
                catch (Exception ex)
                {
                    Debug.WriteLine(ex.Message);
                }
            }
        }

        private void txtMa_nt_LostFocus(object sender, RoutedEventArgs e)
        {
            AutoCompleteTextBox autoCompleteTextBox = sender as AutoCompleteTextBox;
            autoCompleteTextBox.Text = autoCompleteTextBox.Text.ToUpper();
            if (autoCompleteTextBox.RowResult == null)
            {
                this.txtTen_nt.Text = "";
            }
            else
            {
                try
                {
                    this.txtTen_nt.Text = StartupBase.M_LAN.Equals("V") ? autoCompleteTextBox.RowResult["ten_nt"].ToString() : autoCompleteTextBox.RowResult["ten_nt2"].ToString();
                }
                catch (Exception ex)
                {
                    Debug.WriteLine(ex.Message);
                }
            }
        }

        private void txtMa_dvcs_LostFocus(object sender, RoutedEventArgs e)
        {
            AutoCompleteTextBox autoCompleteTextBox = sender as AutoCompleteTextBox;
            if (autoCompleteTextBox.RowResult == null)
            {
                this.txtTen_dvcs.Text = "";
            }
            else
            {
                try
                {
                    this.txtTen_dvcs.Text = StartupBase.M_LAN.Equals("V") ? autoCompleteTextBox.RowResult["ten_dvcs"].ToString() : autoCompleteTextBox.RowResult["ten_dvcs2"].ToString();
                }
                catch (Exception ex)
                {
                    Debug.WriteLine(ex.Message);
                }
            }
        }

        public string Ma_kh
        {
            get
            {
                if (this.M_MA_KH == null)
                    return "";
                return this.M_MA_KH.ToString();
            }
            set
            {
                this.M_MA_KH = (object)value;
            }
        }

        public string Ma_Dvcs
        {
            get
            {
                if (this.M_MA_DVCS == null)
                    return "";
                return this.M_MA_DVCS.ToString();
            }
            set
            {
                this.M_MA_DVCS = (object)value;
            }
        }

        public string TitleView { get; set; }

        object get_M_NGAY_CT1()
        {
            return this.M_NGAY_CT1;
        }

        void set_M_NGAY_CT1([In] object obj0)
        {
            this.M_NGAY_CT1 = obj0;
        }

        object get_M_NGAY_CT2()
        {
            return this.M_NGAY_CT2;
        }

        void set_M_NGAY_CT2([In] object obj0)
        {
            this.M_NGAY_CT2 = obj0;
        }

        object get_M_TK()
        {
            return this.M_TK;
        }

        void set_M_TK([In] object obj0)
        {
            this.M_TK = obj0;
        }
    }
}
