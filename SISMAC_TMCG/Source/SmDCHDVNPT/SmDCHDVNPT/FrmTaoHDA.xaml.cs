using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasLib;
using System;
using System.Data;
using System.Data.SqlClient;
using System.Windows;
using System.Windows.Input;

namespace SmDCHDVNPT
{
    public partial class FrmTaoHDA : Form
    {
        public bool isOk = false;
        public int kind = 1;
        public string filterma_qs = "";

        public DataRowView[] Rows { get; set; }

        public FrmTaoHDA()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.BindingSasObj = StartupBase.SasObj;
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            this.txtKind.Focus();
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if (string.IsNullOrEmpty(this.txtMa_qs.Text.Trim()) || !this.txtMa_qs.CheckLostFocus())
            {
                int num = (int)ExMessageBox.Show(697, StartupBase.SasObj, "Chưa vào mã quyển sổ", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtMa_qs.IsFocus = true;
            }
            else if (string.IsNullOrEmpty(this.txtMa_qs_pt.Text.Trim()) || !this.txtMa_qs_pt.CheckLostFocus())
            {
                int num = (int)ExMessageBox.Show(696, StartupBase.SasObj, "Chưa vào mã quyển sổ phiếu thu", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtMa_qs_pt.IsFocus = true;
            }
            else if (string.IsNullOrEmpty(this.txtso_ct1.Text.Trim()))
            {
                int num = (int)ExMessageBox.Show(698, StartupBase.SasObj, "Chưa vào số chứng từ!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtso_ct1.Focus();
            }
            else
            {
                this.isOk = true;
                this.Close();
            }
        }
        private void ConfirmGridView_OnCancel(object sender, RoutedEventArgs e)
        {
            this.isOk = false;
            this.Close();
        }


        public string GetNewSoct(string ma_qs)
        {
            string str1;
            DataTable table = this.BindingSasObj.ExcuteReader(new SqlCommand(Convert.ToInt16(this.BindingSasObj.GetOption("M_AUTO_SOCT").ToString()) == (short)1 ? "SELECT transform, so_ct + 1 as so_ct FROM dmqs WHERE ma_qs = '" + ma_qs.Trim() + "'" : (str1 = "EXEC  [GetNewSoct] '" + ma_qs.Trim() + "'"))).Tables[0];
            if (table.Rows.Count > 0)
            {
                DataRow row = table.Rows[0];
                if (row[1] != null && row[1] != DBNull.Value)
                {
                    string str2 = row[1].ToString();
                    return string.Format(row[0].ToString(), (object)Convert.ToDouble(str2));
                }
            }
            return "";
        }

        private void txtKind_LostFocus(object sender, RoutedEventArgs e)
        {
            if (string.IsNullOrEmpty(this.txtKind.Text))
                this.txtKind.Value = (object)this.kind;
            if (this.txtKind.Text.ToString().Trim() == "1")
            {
                this.txtMa_qs.Text = StartUp.m_ma_qs_hd.ToString().Trim();
                this.txtMa_qs.Filter = "ma_cts like '%HDA%' and status=1 \r\n AND ((NOT EXISTS(SELECT 1 FROM dmuserqs WHERE v_dmqs.ma_qs = dmuserqs.ma_qs) \r\n OR EXISTS (SELECT ma_qs FROM dmuserqs WHERE v_dmqs.ma_qs = dmuserqs.ma_qs \r\n AND [user_id] = " + StartUp.M_User_Id + ")))";
}
            else
            {
                this.txtMa_qs.Text = StartUp.m_ma_qs_hd.ToString().Trim();
                this.txtMa_qs.Filter = "ma_cts like '%HD1%' and status=1 \r\n AND ((NOT EXISTS(SELECT 1 FROM dmuserqs WHERE v_dmqs.ma_qs = dmuserqs.ma_qs) \r\n OR EXISTS (SELECT ma_qs FROM dmuserqs WHERE v_dmqs.ma_qs = dmuserqs.ma_qs \r\n  AND [user_id] = " + StartUp.M_User_Id + ")))";

            }
        }

        private void txtMa_qs_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {

        }

        private void txtMa_qs_pt_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {

        }
    }
}
