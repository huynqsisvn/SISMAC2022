using SasControls;
using SasFormBrowes;
using SasFormReport;
using SisTCT;
using System;
using System.Collections;
using System.Data;
using System.Windows;

namespace POImexInv
{
    public partial class FrmLayDLTCT : FormFilter
    {
        private DataTable dt = StartUp.dmtthaihd.Copy();

        public FrmLayDLTCT()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon(this);
            DataRow row = this.dt.NewRow();
            row["stt"] = 0;
            row["ma_tthai"] = "";
            row["ten_tthai"] = "Tất cả";
            row["ten_tthai2"] = "All";
            this.dt.Rows.Add(row);
            this.dt.DefaultView.Sort = "stt";
            this.cbTrang_thai_hd.ItemsSource = (IEnumerable)this.dt.DefaultView;
            this.cbTrang_thai_hd.DisplayMemberPath = StartupBase.M_LAN == "V" ? "ten_tthai" : "ten_tthai2";
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            try
            {
                if ((DateTime)this.M_NGAY_CT2 > DateTime.Today)
                    this.M_NGAY_CT2 = (object)DateTime.Today.Date;
            }
            catch (Exception ex)
            {
            }
            this.LoadNsd();
            this.cbTrang_thai_hd.SelectedIndex = 0;
            this.txtNgay_ct1.Focus();
        }

        private void LoadNsd()
        {
            DataTable table = StartupBase.SasObj.ExcuteReader(new System.Data.SqlClient.SqlCommand("EXEC POImexInv_GetTkHddv")).Tables[0];
            this.txtUser.ItemsSource = (IEnumerable)table.DefaultView;
            this.txtUser.DisplayMemberPath = "ten_nsd";
            this.txtUser.ValuePath = "ten_nsd";
            if (table.Rows.Count == 0)
                return;
            this.txtUser.SelectedItem = table.DefaultView[0];
        }

        private void GetInvoice()
        {
            new FrmWaiting()
            {
                LoaiXL = "LAYDL",
                Ngay_ct1 = this.txtNgay_ct1.dValue,
                Ngay_ct2 = this.txtNgay_ct2.dValue,
                Ten_nsd = this.txtUser.Text.Trim(),
                Mst_ban = this.txtMst_ban.Text.Trim(),
                Mau_so = this.txtKh_mau_hd.Text.Trim(),
                So_seri = this.txtSo_seri.Text.Trim(),
                So_ct = this.txtSo_ct.Text.Trim(),
                Trang_thai_hd = this.cbTrang_thai_hd.Value.ToString(),
                Kiem_tra = this.cbKiem_tra.Value.ToString()
            }.ShowDialog();
        }

        private bool CheckValid()
        {
            if (this.txtUser.Text.Trim().Length == 0)
            {
                int num = (int)ExMessageBox.Show(102, StartupBase.SasObj, "Chưa nhập tên đăng nhập!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk, MessageBoxResult.OK);
                return false;
            }
            DateTime dValue1 = this.txtNgay_ct1.dValue;
            DateTime dValue2 = this.txtNgay_ct2.dValue;
            int totalDays = (int)(dValue2 - dValue1).TotalDays;
            DateTime date = DateTime.Now.Date;
            if (!(dValue1 > dValue2) && !(dValue2 > date) && totalDays <= 31)
                return true;
            int num1 = (int)ExMessageBox.Show(103,StartupBase.SasObj, "Ngày lọc không hợp lệ!","", MessageBoxButton.OK, MessageBoxImage.Asterisk, MessageBoxResult.OK);
            return false;
        }

        private void OnOk_Clicked(object sender, RoutedEventArgs e)
        {
            if (!this.CheckValid())
                return;
             this.GetInvoice();
                this.DialogResult = new bool?(true);
        }
    }
}
