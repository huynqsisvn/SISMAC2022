using SasMauBC;
using Infragistics.Windows.Editors;
using SasControls;
using SasFormReport;
using System;
using System.Collections;
using System.Data;
using System.Data.SqlClient;
using System.Windows;
using System.Windows.Input;
using System.Windows.Threading;

namespace TKTCNKD
{
    public partial class Gltctm15Loc : FormFilter
    {
        private bool bResult = false;
        private Manager manager;

        public Gltctm15Loc()
        {
            this.InitializeComponent();
            this.LoadReportTemplate();
            this.Dispatcher.BeginInvoke((Delegate)new Action(() =>
           {
               this.txtMaDVCS.SearchInit();
               this.txtMaDVCS_LostFocus((object)null, (RoutedEventArgs)null);
           }), DispatcherPriority.Background);
        }

        public string AdvanceFilter
        {
            get
            {
                this.GridSearch._GenerateSQLString();
                return this.GridSearch.arrStrFilter[0];
            }
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            //if (this.txtNgay_ct1.Value == null || this.txtNgay_ct1.Value is DBNull || !this.txtNgay_ct1.IsValueValid)
            //{
            //    int num = (int)ExMessageBox.Show(2355, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            //    this.txtNgay_ct1.Focus();
            //}
            //else if (this.txtNgay_ct2.Value == null || this.txtNgay_ct2.Value is DBNull || !this.txtNgay_ct2.IsValueValid)
            //{
            //    int num = (int)ExMessageBox.Show(2360, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            //    this.txtNgay_ct2.Focus();
            //}
            //else if ((DateTime)this.txtNgay_ct1.Value > (DateTime)this.txtNgay_ct2.Value)
            //{
            //    int num = (int)ExMessageBox.Show(2370, StartupBase.SasObj, "Chứng từ từ ngày phải nhỏ hơn đến ngày!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            //    this.txtNgay_ct2.Focus();
            //}
            //else if (!this.txtNgay_ct3.IsValueValid)
            //{
            //    int num = (int)ExMessageBox.Show(2375, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            //    this.txtNgay_ct3.Focus();
            //}
            //else if (!this.txtNgay_ct4.IsValueValid)
            //{
            //    int num = (int)ExMessageBox.Show(2380, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            //    this.txtNgay_ct4.Focus();
            //}
            //else if (this.txtNgay_ct3.Value != null && this.txtNgay_ct4.Value != null && (DateTime)this.txtNgay_ct3.Value > (DateTime)this.txtNgay_ct4.Value)
            //{
            //    int num = (int)ExMessageBox.Show(2385, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            //    this.txtNgay_ct4.Focus();
            //}
            //else
            //{
                this.bResult = true;
                this.Hide();
            //}
        }

        public bool ShowDialog()
        {
            base.ShowDialog();
            return this.bResult;
        }

        protected override bool IsEnterToPassObject(object sender)
        {
            if (!(sender is XamCheckEditor))
                return base.IsEnterToPassObject(sender);
            (sender as XamCheckEditor).MoveFocus(new TraversalRequest(FocusNavigationDirection.Next));
            return true;
        }

        private void FrmGltctm15Loc_Loaded(object sender, RoutedEventArgs e)
        {
            this.GridSearch.SasObj = this.BindingSasObj;
            this.GridSearch.filterID = "TKTCNKD";
            this.GridSearch.tableList = "ct00";
           
            this.txtNam.Value = DateTime.Now.Year;
            this.txtThang1_Nam.Value = 1;
            this.txtThang2_Nam.Value = DateTime.Now.Month;
            StartUp._nam = DateTime.Now.Day;
            this.txtNam.Focus();
            this.Chktokhai_nam.IsChecked = true;
        }

        private void LoadReportTemplate()
        {
            string cmdText = "SELECT * FROM TT40CNKD01Bak ORDER BY stt";
            DataSet dataSet = StartupBase.SasObj.ExcuteReader(new SqlCommand(cmdText));
            if (dataSet.Tables.Count == 0)
                return;
            this.cboChon_mau.SelectedIndex = -1;
            this.cboChon_mau.ItemsSource = (IEnumerable)dataSet.Tables[0].DefaultView;
            this.cboChon_mau.DisplayMemberPath = StartupBase.M_LAN == "V" ? "dien_giai" : "dien_giai2";
            this.cboChon_mau.ValuePath = "stt";
            this.cboChon_mau.SelectedIndex = 0;
        }

        public string Mau_bc { get; set; }

        private void btnTaoMau_Click(object sender, RoutedEventArgs e)
        {
            Gltctm15Mau gltctm15Mau = new Gltctm15Mau(this.cboChon_mau.Value.ToString());
            if (StartupBase.M_LAN != "V")
                gltctm15Mau.Title = "Report page list";
            try
            {
                gltctm15Mau.ShowDialog();
            }
            catch (Exception ex)
            {
            }
        }

        private void txtMaDVCS_LostFocus(object sender, RoutedEventArgs e)
        {
        }

        private void Chktokhai_Checked(object sender, RoutedEventArgs e)
        {
            string name = ((System.Windows.FrameworkElement)sender).Name.ToString();
            bool flag = (bool)((System.Windows.Controls.Primitives.ToggleButton)sender).IsChecked;

            switch (name)
            {
                case "Chktokhai_nam":
                    if (flag)
                    {
                        Chktokhai_thang.IsChecked = false;
                        Chktokhai_quy.IsChecked = false;
                        Chktokhai_ps.IsChecked = false;
                        this.grdNam.Visibility = Visibility.Visible;
                        this.grdQuy.Visibility = Visibility.Hidden;
                        this.grdThang.Visibility = Visibility.Hidden;
                        this.grdPS.Visibility = Visibility.Hidden;
                        this.grdRow2.Height = new GridLength(75.0);
                        StartUp.K_ky_tinh_thue = "NAM";
                        this.txtNam.Value = DateTime.Now.Year;
                        this.txtThang1_Nam.Value = 1;
                        this.txtThang2_Nam.Value = 12;
                    }
                    break;
                case "Chktokhai_thang":
                    if (flag)
                    {
                        Chktokhai_nam.IsChecked = false;
                        Chktokhai_quy.IsChecked = false;
                        Chktokhai_ps.IsChecked = false;
                        this.grdNam.Visibility = Visibility.Hidden;
                        this.grdQuy.Visibility = Visibility.Hidden;
                        this.grdThang.Visibility = Visibility.Visible;
                        this.grdPS.Visibility = Visibility.Hidden;
                        this.grdRow2.Height = new GridLength(50.0);
                        StartUp.K_ky_tinh_thue = "THANG";
                        this.txtThang1_Thang.Value = DateTime.Now.Month;
                        this.txtNam_thang.Value = DateTime.Now.Year;
                    }
                    break;
                case "Chktokhai_quy":
                    if (flag)
                    {
                        Chktokhai_nam.IsChecked = false;
                        Chktokhai_thang.IsChecked = false;
                        Chktokhai_ps.IsChecked = false;
                        this.grdNam.Visibility = Visibility.Hidden;
                        this.grdQuy.Visibility = Visibility.Visible;
                        this.grdThang.Visibility = Visibility.Hidden;
                        this.grdPS.Visibility = Visibility.Hidden;
                        this.grdRow2.Height = new GridLength(100.0);
                        StartUp.K_ky_tinh_thue = "QUY";
                        
                        string quy = this.txtQuy.Value.ToString().Trim();
                        switch (quy)
                        {
                            case "1":
                                this.txtThang1_Quy.Value = 1;
                                this.txtThang2_Quy.Value = 3;
                                break;
                            case "2":
                                this.txtThang1_Quy.Value = 4;
                                this.txtThang2_Quy.Value = 6;
                                break;
                            case "3":
                                this.txtThang1_Quy.Value = 7;
                                this.txtThang2_Quy.Value = 9;
                                break;
                            case "4":
                                this.txtThang1_Quy.Value = 10;
                                this.txtThang2_Quy.Value = 12;
                                break;
                        }
                        StartUp._quy = Convert.ToInt32(quy);
                        this.txtNam_Quy.Value = DateTime.Now.Year;
                    }
                    break;
                case "Chktokhai_ps":
                    if (flag)
                    {
                        Chktokhai_nam.IsChecked = false;
                        Chktokhai_thang.IsChecked = false;
                        Chktokhai_quy.IsChecked = false;
                        this.grdNam.Visibility = Visibility.Hidden;
                        this.grdQuy.Visibility = Visibility.Hidden;
                        this.grdThang.Visibility = Visibility.Hidden;
                        this.grdPS.Visibility = Visibility.Visible;
                        this.grdRow2.Height = new GridLength(25.0);
                        StartUp.K_ky_tinh_thue = "NGAY";
                        this.txtNgay_PS.dValue = DateTime.Now.Date;
                    }
                    break;
            }
            this.SetNgayCT1_NgayCT2();
        }

        private void SetNgayCT1_NgayCT2()
        {
            DateTime dateTime1;
            DateTime dateTime2;
            int thang1 = 0;
            int thang2 = 0;
            int nam = 0;
            switch (StartUp.K_ky_tinh_thue)
            {
                case "NGAY":
                    dateTime1 = this.txtNgay_PS.dValue.Date;
                    StartUp._ngay_ct1 = dateTime1;
                    StartUp._ngay_ct2 = dateTime1;
                    StartUp._nam = dateTime1.Year;
                    break;
                case "THANG":
                    nam = Convert.ToInt32(this.txtNam.Value.ToString());
                    thang1 = Convert.ToInt32(txtThang1_Thang.Value.ToString());
                    thang2 = Convert.ToInt32(txtThang1_Thang.Value.ToString());
                    this.txtThang1_Thang.Value = thang2;
                    dateTime1 = new DateTime(nam, thang1, 1);
                    dateTime2 = new DateTime(nam, thang2, 1).AddMonths(1).AddDays(-1.0);
                    StartUp._ngay_ct1 = dateTime1;
                    StartUp._ngay_ct2 = dateTime2;
                    StartUp._nam = nam;
                    break;
                case "QUY":
                    nam = Convert.ToInt32(this.txtNam.Value.ToString());
                    string quy = this.txtQuy.Value.ToString().Trim();
                    switch(quy)
                    {
                        case "1":
                            thang1 = 1;
                            thang2 = 3;
                            break;
                        case "2":
                            thang1 = 4;
                            thang2 = 6;
                            break;
                        case "3":
                            thang1 = 7;
                            thang2 = 9;
                            break;
                        case "4":
                            thang1 = 10;
                            thang2 = 12;
                            break;
                    }
                    this.txtThang1_Quy.Value = thang1;
                    this.txtThang2_Quy.Value = thang2;
                    dateTime1 = new DateTime(nam, thang1, 1);
                    dateTime2 = new DateTime(nam, thang2, 1).AddMonths(1).AddDays(-1.0);
                    StartUp._ngay_ct1 = dateTime1;
                    StartUp._ngay_ct2 = dateTime2;
                    StartUp._quy = Convert.ToInt32(quy);
                    StartUp._nam = nam;
                    break;
                case "NAM":
                    nam = Convert.ToInt32(this.txtNam.Value.ToString());
                    thang1 = Convert.ToInt32(txtThang1_Nam.Value.ToString());
                    thang2 = Convert.ToInt32(txtThang2_Nam.Value.ToString());
                    this.txtThang1_Thang.Value = thang1;
                    this.txtThang2_Nam.Value = thang2;
                    dateTime1 = new DateTime(nam, thang1, 1);
                    dateTime2 = new DateTime(nam, thang2, 1).AddMonths(1).AddDays(-1.0);
                    StartUp._ngay_ct1 = dateTime1;
                    StartUp._ngay_ct2 = dateTime2;
                    StartUp._nam = nam;
                    break;
            }    
        }
        private void txt_GotFocus(object sender, RoutedEventArgs e)
        {
            (sender as NumericTextBox).SelectAll();
        }

        private void txtQuy_SelectedItemChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            this.SetNgayCT1_NgayCT2();
        }

        private void txtYear2_LostFocus(object sender, RoutedEventArgs e)
        {
            StartUp._ngay_ct1 = new DateTime(Convert.ToInt32(this.txtNam.Value.ToString()), Convert.ToInt32(this.txtThang1_Nam.Value.ToString()), 1);
            StartUp._ngay_ct2 = new DateTime(Convert.ToInt32(this.txtNam.Value.ToString()), Convert.ToInt32(this.txtThang2_Nam.Value.ToString()), 1).AddMonths(1).AddDays(-1.0);
        }
        private void txtPeriod1_LostFocus(object sender, RoutedEventArgs e)
        {
            StartUp._ngay_ct1 = new DateTime(Convert.ToInt32(this.txtNam.Value.ToString()), Convert.ToInt32(this.txtThang1_Nam.Value.ToString()), 1);
        }

        private void txtPeriod2_LostFocus(object sender, RoutedEventArgs e)
        {
            StartUp._ngay_ct2 = new DateTime(Convert.ToInt32(this.txtNam.Value.ToString()), Convert.ToInt32(this.txtThang2_Nam.Value.ToString()), 1).AddMonths(1).AddDays(-1.0);
        }

        private void txtNam_Quy_LostFocus(object sender, RoutedEventArgs e)
        {
            StartUp._ngay_ct1 = new DateTime(Convert.ToInt32(this.txtNam_Quy.Value.ToString()), Convert.ToInt32(this.txtThang1_Quy.Value.ToString()), 1);
            StartUp._ngay_ct2 = new DateTime(Convert.ToInt32(this.txtNam_Quy.Value.ToString()), Convert.ToInt32(this.txtThang2_Quy.Value.ToString()), 1).AddMonths(1).AddDays(-1.0);
        }
        private void txtThang1_Quy_LostFocus(object sender, RoutedEventArgs e)
        {
            StartUp._ngay_ct1 = new DateTime(Convert.ToInt32(this.txtNam_Quy.Value.ToString()), Convert.ToInt32(this.txtThang1_Quy.Value.ToString()), 1);
        }

        private void txtThang2_Quy_LostFocus(object sender, RoutedEventArgs e)
        {
            StartUp._ngay_ct2 = new DateTime(Convert.ToInt32(this.txtNam_Quy.Value.ToString()), Convert.ToInt32(this.txtThang2_Quy.Value.ToString()), 1).AddMonths(1).AddDays(-1.0);
        }

        private void txtNam_thang_LostFocus(object sender, RoutedEventArgs e)
        {
            StartUp._ngay_ct1 = new DateTime(Convert.ToInt32(this.txtNam_thang.Value.ToString()), Convert.ToInt32(this.txtThang1_Thang.Value.ToString()), 1);
            StartUp._ngay_ct2 = new DateTime(Convert.ToInt32(this.txtNam_thang.Value.ToString()), Convert.ToInt32(this.txtThang1_Thang.Value.ToString()), 1).AddMonths(1).AddDays(-1.0);
        }

        private void txtThang1_Thang_LostFocus(object sender, RoutedEventArgs e)
        {
            StartUp._ngay_ct1 = new DateTime(Convert.ToInt32(this.txtNam_thang.Value.ToString()), Convert.ToInt32(this.txtThang1_Thang.Value.ToString()), 1);
            StartUp._ngay_ct2 = new DateTime(Convert.ToInt32(this.txtNam_thang.Value.ToString()), Convert.ToInt32(this.txtThang1_Thang.Value.ToString()), 1).AddMonths(1).AddDays(-1.0);
        }

        private void txtNgay_PS_LostFocus(object sender, RoutedEventArgs e)
        {
            StartUp._ngay_ct1 = this.txtNgay_PS.dValue.Date;
            StartUp._ngay_ct2 = this.txtNgay_PS.dValue.Date;
        }
    }
}
