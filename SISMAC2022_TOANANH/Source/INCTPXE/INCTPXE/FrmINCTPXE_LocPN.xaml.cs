using Infragistics.Windows.DataPresenter;
using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasVoucherLib;
using System;
using System.Data;
using System.Windows;
using System.Windows.Input;

namespace INCTPXE
{
    public partial class FrmINCTPXE_LocPN : Form
    {
        public string ngay_ct = string.Empty;
        public bool isOk = false;
        public string so_ct = string.Empty;
        public DataTable tbCT;
        public DataTable tbPH;

        public FrmINCTPXE_LocPN()
        {
            this.InitializeComponent();
            this.Loaded += new RoutedEventHandler(this.FrmCopy_Loaded);
            SysFunc.LoadIcon((Window)this);
        }

        private void FrmCopy_Loaded(object sender, RoutedEventArgs e)
        {
            this.Title = SysFunc.Cat_Dau(this.Title);
            this.txtNgay_ct2.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ngay_ct"];
            this.txtNgay_ct1.Focus();
        }

        private string GenKey()
        {
            int databaseFieldLength = this.BindingSasObj.GetDatabaseFieldLength("so_ct");
            string str = " 1=1 " + " and ma_dvcs like '" + StartupBase.SasObj.DmdvcsInfo.Rows[0][0].ToString() + "%'";
            if (!string.IsNullOrEmpty(this.txtNgay_ct1.Text))
                str = str + " and ngay_ct >= " + this.ConvertDataToSql(this.txtNgay_ct1.Value, typeof(DateTime));
            if (!string.IsNullOrEmpty(this.txtNgay_ct2.Text))
                str = str + " and ngay_ct <= " + this.ConvertDataToSql(this.txtNgay_ct2.Value, typeof(DateTime));
            if (!string.IsNullOrEmpty(this.txtSo_ct1.Text))
                str = str + " and so_ct >= '" + this.txtSo_ct1.Text.Trim().PadLeft(databaseFieldLength, ' ') + "'";
            if (!string.IsNullOrEmpty(this.txtSo_ct2.Text))
                str = str + " and so_ct <= '" + this.txtSo_ct2.Text.Trim().PadLeft(databaseFieldLength, ' ') + "'";
            if (!string.IsNullOrEmpty(this.txtMa_kh.Text))
                str = str + " and ma_kh = " + this.ConvertDataToSql((object)this.txtMa_kh.Text.Trim(), typeof(string));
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

        private void btnNhan_Click(object sender, RoutedEventArgs e)
        {
            try
            {
                if (!string.IsNullOrEmpty(this.txtNgay_ct1.Text) && !this.txtNgay_ct1.IsValueValid)
                {
                    int num = (int)ExMessageBox.Show(105, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.txtNgay_ct1.Focus();
                    this.txtNgay_ct1.SelectAll();
                }
                else if (!string.IsNullOrEmpty(this.txtNgay_ct2.Text) && !this.txtNgay_ct2.IsValueValid)
                {
                    int num = (int)ExMessageBox.Show(110, StartupBase.SasObj, "Ngày lọc chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.txtNgay_ct2.Focus();
                    this.txtNgay_ct2.SelectAll();
                }
                else if (!string.IsNullOrEmpty(this.txtNgay_ct1.Text) && !string.IsNullOrEmpty(this.txtNgay_ct2.Text) && (DateTime)this.txtNgay_ct1.Value > (DateTime)this.txtNgay_ct2.Value)
                {
                    int num = (int)ExMessageBox.Show(980, StartupBase.SasObj, "Ngày lọc chứng từ chưa hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.txtNgay_ct1.Focus();
                    this.txtNgay_ct1.SelectAll();
                }
                else
                {
                    this.tbCT = (DataTable)null;
                    this.tbPH = (DataTable)null;
                    DataSet ds = StartUp.LoadPN(this.GenKey());
                    if (ds.Tables[0].Rows.Count > 0)
                    {
                        FrmView frmView = new FrmView(ds);
                        FreeCodeFieldLib.InitFreeCodeField(StartupBase.SasObj, frmView.GrdBrowseCt, "PNA", 1);
                        frmView.LanguageID = "INCTPXE_7";
                        frmView.ShowDialog();
                        if (frmView.isOk)
                        {
                            int index = (frmView.GrdBrowse.ActiveRecord as DataRecord).Index;
                            if (index >= 0)
                            {
                                this.tbPH = ds.Tables[0].Clone();
                                this.tbPH.Rows.Add(ds.Tables[0].Select(" stt_rec ='" + ds.Tables[0].DefaultView[index]["stt_rec"].ToString() + "'")[0].ItemArray);
                                this.tbCT = ds.Tables[1].Clone();
                                foreach (DataRow dataRow in ds.Tables[1].Select(" stt_rec ='" + ds.Tables[0].DefaultView[index]["stt_rec"].ToString() + "'"))
                                    this.tbCT.Rows.Add(dataRow.ItemArray);
                                this.so_ct = ds.Tables[0].DefaultView[index]["so_ct"].ToString();
                            }
                        }
                    }
                    else
                    {
                        int num = (int)ExMessageBox.Show(1365, StartupBase.SasObj, "Không có chứng từ nào như vậy!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    }
                    this.isOk = true;
                    this.Close();
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void Form_KeyUp(object sender, KeyEventArgs e)
        {
            if (e.Key != Key.Escape)
                return;
            this.isOk = false;
            this.Close();
        }

        private void txtMa_kh_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtMa_kh.RowResult == null)
                this.tblten_kh.Text = "";
            else
                this.tblten_kh.Text = !(StartUpTrans.M_LAN == "V") ? this.txtMa_kh.RowResult["ten_kh2"].ToString() : this.txtMa_kh.RowResult["ten_kh"].ToString();
        }

    }
}
