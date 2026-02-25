using SasControls;
using SasFormBrowes;
using System;
using System.Data;
using System.Data.SqlClient;
using System.Windows;
using System.Windows.Input;

namespace CusBKDLTN
{
    public partial class FrmTaoHDA : Form
    {
        public bool isOk = false;
        public int kind = 1;
        public string filterma_qs = "";
        public string So_ct_format { get; set; }
        public double So_ct_num { get; set; }
        public int So_ct_length { get; set; }
        public DataRowView[] Rows { get; set; }
        public FrmTaoHDA()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.BindingSasObj = StartupBase.SasObj;
            this.So_ct_length = StartupBase.SasObj.GetDatabaseFieldLength("so_ct");
            this.txtso_ct1.MaxLength = this.So_ct_length;
            this.txtso_ct2.MaxLength = this.So_ct_length;
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            this.txtKind.Focus();
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if (string.IsNullOrEmpty(this.txtMa_qs_pt.Text.Trim()) || !this.txtMa_qs_pt.CheckLostFocus())
            {
                int num = (int)ExMessageBox.Show(697, StartupBase.SasObj, "Chưa vào mã quyển sổ", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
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
        private void txtMa_qs_pt_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (e.NewFocus == this.GrdOkCancel.pnlButton.btnOk)
                return;
            this.txtso_ct1.Text = this.GetNewSoct(this.txtMa_qs_pt.Text);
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
                this.txtKind.Value = this.kind;

            if (this.txtKind.Value.ToString().Equals("1"))
                this.txtMa_qs_pt.Filter = "ma_cts like '%HDA%' and status=1 \r\n AND ((NOT EXISTS(SELECT 1 FROM dmuserqs WHERE v_dmqs.ma_qs = dmuserqs.ma_qs) \r\n OR EXISTS (SELECT ma_qs FROM dmuserqs WHERE v_dmqs.ma_qs = dmuserqs.ma_qs \r\n AND [user_id] = " + StartUp.m_user_id + ")))";
            else
                this.txtMa_qs_pt.Filter = "ma_cts like '%HD1%' and status=1 \r\n AND ((NOT EXISTS(SELECT 1 FROM dmuserqs WHERE v_dmqs.ma_qs = dmuserqs.ma_qs) \r\n OR EXISTS (SELECT ma_qs FROM dmuserqs WHERE v_dmqs.ma_qs = dmuserqs.ma_qs \r\n  AND [user_id] = " + StartUp.m_user_id + ")))";
        }

        private void txtso_ct1_LostFocus(object sender, RoutedEventArgs e)
        {
            this.CheckSoct();
        }
        private bool CheckSoct()
        {
            string str1 = this.txtMa_qs_pt.Text.Trim();
            string str2 = this.txtso_ct1.Text.Trim();
            this.txtso_ct1.Text = this.txtso_ct1.Text.Trim().PadLeft(this.So_ct_length);
            string str3;
            DataTable table = this.BindingSasObj.ExcuteReader(new SqlCommand(Convert.ToInt16(this.BindingSasObj.GetOption("M_AUTO_SOCT").ToString()) == (short)1 ? "SELECT transform, so_ct + 1 as so_ct FROM dmqs WHERE ma_qs = '" + str1.Trim() + "'" : (str3 = "EXEC  [GetNewSoct] '" + str1.Trim() + "'"))).Tables[0];
            if (table.Rows.Count > 0)
            {
                DataRow row = table.Rows[0];
                if (row[1] != null && row[1] != DBNull.Value)
                {
                    try
                    {
                        this.So_ct_format = row[0].ToString().Trim();
                        string str4 = "";
                        int length = this.So_ct_format.IndexOf('{');
                        if (length >= 0)
                            str4 = this.So_ct_format.Substring(0, length);
                        int num = this.So_ct_format.IndexOf('}');
                        string str5 = num + 1 >= this.So_ct_format.Length ? "" : this.So_ct_format.Substring(num + 1, this.So_ct_format.Length - num - 1);
                        string str6 = str2;
                        if (str4 != "" && str2.StartsWith(str4))
                            str6 = str6.Substring(str4.Length);
                        if (str5 != "" && str2.EndsWith(str5) && str6.Length > str5.Length)
                            str6 = str6.Substring(0, str6.Length - str5.Length);
                        this.So_ct_num = Convert.ToDouble(str6);
                        if (this.Rows != null && this.Rows.Length > 0)
                            this.txtso_ct2.Text = string.Format(this.So_ct_format, (this.So_ct_num + (double)this.Rows.Length - 1.0)).Trim().PadLeft(this.So_ct_length);
                    }
                    catch (Exception ex)
                    {
                        return false;
                    }
                }
            }
            return true;
        }

    }
}
