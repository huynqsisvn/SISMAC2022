using SasControls;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Windows;
using System.Windows.Input;

namespace SOBCDT01
{
    public partial class FormLoc : FormFilter
    {
        public FormLoc()
        {
            this.InitializeComponent();
            this.BindingSasObj = StartupBase.SasObj;
        }

        private void TransactionFrm_Loaded(object sender, RoutedEventArgs e)
        {
            this.FindResource((object)"TabGroupBoxStyle");
            DateTime now1 = DateTime.Now;
            this.txtMaKhach.SasObj = this.txtMaVT.SasObj = this.BindingSasObj;
            this.TxtStartDateTime.Focus();
            this.GridSearch.SasObj = this.BindingSasObj;
            this.GridSearch.tableList = "v_ct70";
            SysFunc.LoadIcon((Window)this);
            DateTime now2 = DateTime.Now;
            this.txtMaKhach.SearchInit();
            this.txtMaKho.SearchInit();
            this.txtMaVT.SearchInit();
            if (this.txtMaKhach.RowResult != null)
                this.lblTenKhach.Text = StartupBase.M_LAN.Equals("V") ? this.txtMaKhach.RowResult["ten_kh"].ToString() : this.txtMaKhach.RowResult["ten_kh2"].ToString();
            if (this.txtMaKho.RowResult != null)
                this.lblTenKho.Text = StartupBase.M_LAN.Equals("V") ? this.txtMaKho.RowResult["ten_kho"].ToString() : this.txtMaKho.RowResult["ten_kho2"].ToString();
            if (this.txtMaVT.RowResult == null)
                return;
            this.lblTenVT.Text = StartupBase.M_LAN.Equals("V") ? this.txtMaVT.RowResult["ten_vt"].ToString() : this.txtMaVT.RowResult["ten_vt2"].ToString();
        }

        private void btnHuy_Click(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        private void btnNhan_Click(object sender, RoutedEventArgs e)
        {
            if (!this.CheckValid())
                return;
            string filter = this.GetFilter();
            this.TxtStartDateTime.ValueToDisplayTextConverter = this.TxtStartDateTime.ValueToDisplayTextConverter;
            if (this.TxtStartDateTime.dValue != new DateTime())
            {
                StartUp.dtInfo.Rows[0]["StartDate"] = Convert.ToDateTime(this.TxtStartDateTime.Value).Date;
            }
            if (this.TxtEndDateTime.dValue != new DateTime())
            {
                StartUp.dtInfo.Rows[0]["EndDate"] = Convert.ToDateTime(this.TxtEndDateTime.Value).Date;
            }
            if (!string.IsNullOrEmpty(this.txtLoaiPN.Text.Trim().ToString()))
                filter = filter + " and ma_gd = '" + this.txtLoaiPN.Text.ToString() + "'";
            this.Hide();
            StartUp.QueryData(true, this.TxtStartDateTime.Value, this.TxtEndDateTime.Value, filter);
        }

        private bool CheckValid()
        {
            bool flag = true;
            if (flag && (this.TxtStartDateTime.Value == null || this.TxtStartDateTime.Value.ToString() == ""))
            {
                int num = (int)ExMessageBox.Show(50, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.TxtStartDateTime.Focus();
            }
            if (flag && !this.TxtStartDateTime.IsValueValid)
            {
                int num = (int)ExMessageBox.Show(55, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.TxtStartDateTime.Focus();
                this.TxtStartDateTime.SelectAll();
            }
            if (flag && (this.TxtEndDateTime.Value == null || this.TxtEndDateTime.Value.ToString() == ""))
            {
                int num = (int)ExMessageBox.Show(65, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.TxtEndDateTime.Focus();
            }
            if (flag && !this.TxtEndDateTime.IsValueValid)
            {
                int num = (int)ExMessageBox.Show(70, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.TxtEndDateTime.Focus();
                this.TxtEndDateTime.SelectAll();
            }
            if (flag && (DateTime)this.TxtStartDateTime.Value > (DateTime)this.TxtEndDateTime.Value)
            {
                int num = (int)ExMessageBox.Show(75, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.TxtStartDateTime.Focus();
                this.TxtStartDateTime.SelectAll();
            }
            if (flag && !this.txtMaKhach.CheckLostFocus())
            {
                int num = (int)ExMessageBox.Show(80, StartupBase.SasObj, "Mã khách không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.txtMaKhach.IsFocus = true;
            }
            if (flag && !this.txtMaVT.CheckLostFocus())
            {
                int num = (int)ExMessageBox.Show(85, StartupBase.SasObj, "Mã vật tư không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.txtMaVT.IsFocus = true;
            }
            return flag;
        }

        public string GetFilter()
        {
            int databaseFieldLength = this.BindingSasObj.GetDatabaseFieldLength("so_ct");
            string str = " and 1=1 ";
            if (!string.IsNullOrEmpty(this.TxtStartDateTime.Text))
                str = str + " and ngay_ct >= " + this.ConvertDataToSql(this.TxtStartDateTime.Value, typeof(DateTime));
            if (!string.IsNullOrEmpty(this.TxtEndDateTime.Text))
                str = str + " and ngay_ct <= " + this.ConvertDataToSql(this.TxtEndDateTime.Value, typeof(DateTime));
            if (!string.IsNullOrEmpty(this.txtSoCtBatDau.Text))
                str = str + " and so_ct >= '" + this.txtSoCtBatDau.Text.Trim().PadLeft(databaseFieldLength, ' ') + "'";
            if (!string.IsNullOrEmpty(this.txtSoCtKetThuc.Text))
                str = str + " and so_ct <= '" + this.txtSoCtKetThuc.Text.Trim().PadLeft(databaseFieldLength, ' ') + "'";
            if (!string.IsNullOrEmpty(this.txtMaKhach.Text))
                str = str + " and ma_kh Like '" + this.txtMaKhach.Text + "%'";
            if (!string.IsNullOrEmpty(this.txtMaKho.Text))
                str = str + " and ma_kho Like '" + this.txtMaKho.Text + "%'";
            if (!string.IsNullOrEmpty(this.txtMaVT.Text))
                str = str + " and ma_vt Like '" + this.txtMaVT.Text + "%'";
            if (!string.IsNullOrEmpty(this.txtMa_bp.Text))
                str = str + " and ma_bp Like '" + this.txtMa_bp.Text + "%'";
            if (!string.IsNullOrEmpty(this.txtMaDVCS.Text))
                str = str + " and ma_dvcs Like '" + this.txtMaDVCS.Text + "%'";
            this.GridSearch._GenerateSQLString();
            if (this.GridSearch.arrStrFilter != null && !string.IsNullOrEmpty(this.GridSearch.arrStrFilter[0]))
                str = str + " and " + this.GridSearch.arrStrFilter[0];
            return str;
        }

        public string ConvertDataToSql(object value, Type ValueType)
        {
            string str;
            switch (ValueType.ToString())
            {
                case "System.String":
                    str = string.Format("'{0}'", (object)(value as string).Replace("'", "'"));
                    break;
                case "System.DateTime":
                    str = string.Format("'{0}'", (object)((DateTime)value).ToString("yyyyMMdd"));
                    break;
                default:
                    str = string.Format("'{0}'", value);
                    break;
            }
            return str;
        }

        private void txtMaKhach_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtMaKhach.RowResult != null)
                this.lblTenKhach.Text = StartupBase.M_LAN.Equals("V") ? this.txtMaKhach.RowResult["ten_kh"].ToString() : this.txtMaKhach.RowResult["ten_kh2"].ToString();
            else
                this.lblTenKhach.Text = "";
        }

        private void TransactionFrm_KeyDown(object sender, KeyEventArgs e)
        {
            if (!e.Key.Equals((object)Key.Escape))
                return;
            this.Close();
        }

        private void txtMaVT_LostFocus(object sender, RoutedEventArgs e)
        {
            if (!string.IsNullOrEmpty(this.txtMaVT.Text))
            {
                if (this.txtMaVT.RowResult != null)
                    this.lblTenVT.Text = StartupBase.M_LAN.Equals("V") ? this.txtMaVT.RowResult["ten_vt"].ToString() : this.txtMaVT.RowResult["ten_vt2"].ToString();
                else
                    this.lblTenVT.Text = "";
            }
            else
                this.lblTenVT.Text = string.Empty;
        }

        private void TransactionFrm_Closed(object sender, EventArgs e)
        {
            Application.Current.Shutdown();
        }

        private void txtMaKho_LostFocus(object sender, RoutedEventArgs e)
        {
            if (!string.IsNullOrEmpty(this.txtMaKho.Text))
            {
                if (this.txtMaKho.RowResult != null)
                    this.lblTenKho.Text = StartupBase.M_LAN.Equals("V") ? this.txtMaKho.RowResult["ten_kho"].ToString() : this.txtMaKho.RowResult["ten_kho2"].ToString();
                else
                    this.lblTenKho.Text = "";
            }
            else
                this.lblTenKho.Text = string.Empty;
        }

        private void txtLoaiPN_LostFocus(object sender, RoutedEventArgs e)
        {
        }

        private void txtMa_bo_LostFocus(object sender, RoutedEventArgs e)
        {
            if (!string.IsNullOrEmpty(this.txtMa_bp.Text))
            {
                if (this.txtMa_bp.RowResult != null)
                    this.lblTen_bp.Text = StartupBase.M_LAN.Equals("V") ? this.txtMa_bp.RowResult["ten_bp"].ToString() : this.txtMa_bp.RowResult["ten_bp2"].ToString();
                else
                    this.lblTen_bp.Text = "";
            }
            else
                this.lblTen_bp.Text = string.Empty;
        }
    }
}
