using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasVoucherLib;
using System;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Markup;
using System.Windows.Threading;

namespace Socthda
{
    public partial class FrmThayThe : Form
    {
        public bool isOk = false;
        public int kind = 1;
        public string Ma_nt_ht = "";
        public string so_hd = "";
        public string ngay_hd = "";
        public string filterma_qs = "";
        public DataTable tbInfoPT = (DataTable)null;
        /*public FrmThayThe()
        {
          this.InitializeComponent();
          SysFunc.LoadIcon((Window) this);
          this.BindingSasObj = StartupBase.SasObj;
          this.GrdOkCancel.pnlButton.btnCancel.Visibility = Visibility.Collapsed;
         *//* this.txtso_ct_pt.MaxLength = this.BindingSasObj.GetDatabaseFieldLength("so_ct");
          this.txtnguoi_nop.MaxLength = this.BindingSasObj.GetDatabaseFieldLength("ong_ba");
          this.txtlydo_nop.MaxLength = this.BindingSasObj.GetDatabaseFieldLength("dien_giai");*//*
        }*/
        public static string _ma_qs { get; set; }

        public FrmThayThe(string _ma_qs)
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.BindingSasObj = StartupBase.SasObj;
            //this.GrdOkCancel.pnlButton.btnCancel.Visibility = Visibility.Collapsed;
            FrmThayThe._ma_qs = _ma_qs;
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            string msg = string.Empty;
            using (SqlCommand sqlcmd = new SqlCommand("select token as bkav_token, guid as bkav_guid, pattern as bkav_form, serial as bkav_seri, url as bkav_url from user_bkav where serial = '" + _ma_qs + "'"))
            {
                DataTable dt = this.BindingSasObj.ExcuteReader(sqlcmd).Tables[0];
                if (dt.Rows.Count != 1)
                {
                    int num = (int)ExMessageBox.Show(785, StartupBase.SasObj, "Kiểm tra lại khai báo tài khoản hóa đơn điện tử BKAV!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.Close();
                }
                else
                {
                    this.txtmau_hddt.Text = dt.Rows[0]["bkav_form"].ToString().Trim();
                    this.txtky_hieu.Text = dt.Rows[0]["bkav_seri"].ToString().Trim();
                }
            }
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            FormTrans owner = this.Owner as FormTrans;
            if (string.IsNullOrEmpty(this.txtso_ct_tt.Text.Trim()))
            {
                int num = (int)ExMessageBox.Show(714, StartupBase.SasObj, "Chưa vào số hóa đơn thay đổi!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtso_ct_tt.Focus();
            }
            else if (string.IsNullOrEmpty(this.txtLy_do.Text.Trim()))
            {
                int num = (int)ExMessageBox.Show(715, StartupBase.SasObj, "Chưa vào lý do thay đổi!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtLy_do.Focus();
            }
            else
            {

                FrmWaiting frmWaiting = new FrmWaiting(600);
                try
                {
                    frmWaiting.Show();
                    frmWaiting.Set(100);
                    
                        string voucherIds = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();

                        string msg = string.Empty;
                        string sGUID = string.Empty;
                        string sInvoiceForm = string.Empty;
                        string sInvoiceSerial = string.Empty;
                        string sInvoiceNo = string.Empty;
                        DataSet ds = null;
                        string format = "exec {0} @ma_ct, @PhFilter, @CtFilter, @GtFilter,@sl_ct;";
                        using (SqlCommand sqlcmd = new SqlCommand(StartUpTrans.Process_Store == null || StartUpTrans.Process_Store.Length <= 0 ? string.Format(format, "[LoadVoucher]") : string.Format(format, StartUpTrans.Process_Store[0])))
                        {
                            sqlcmd.Parameters.Add("@ma_ct", SqlDbType.Char).Value = StartUpTrans.Ma_ct;
                            sqlcmd.Parameters.Add("@PhFilter", SqlDbType.NVarChar, 4000).Value = "stt_rec = '" + voucherIds + "'";
                            sqlcmd.Parameters.Add("@CtFilter", SqlDbType.NVarChar, 4000).Value = "1=1";
                            sqlcmd.Parameters.Add("@GtFilter", SqlDbType.NVarChar, 4000).Value = "1=1";
                            sqlcmd.Parameters.Add("@Sl_ct", SqlDbType.Int).Value = 1;
                            ds = DataProvider.FillCommand(StartupBase.SasObj, sqlcmd);
                        }

                        if (ds != null)
                        {
                            ds.Tables[0].Columns.Add(new DataColumn("hd_tt"));
                            ds.Tables[0].Columns.Add(new DataColumn("ly_do_tt"));
                            ds.Tables[0].Rows[0]["hd_tt"] = "[" + txtmau_hddt.Text.Trim() + "]_[" + txtky_hieu.Text.Trim() + "]_[" + txtso_ct_tt.Text.Trim() + "]";
                            ds.Tables[0].Rows[0]["ly_do_tt"] = txtLy_do.Text.Trim();

                            SasCusEinvoice.UpdateInvoice updateInvoice = new SasCusEinvoice.UpdateInvoice(StartupBase.SasObj, ds.Copy(), "BKAV", "HDA");
                            ds.Clear();
                            ds.Dispose();
                            msg = updateInvoice.BKAV_Replace(out sGUID, out sInvoiceForm, out sInvoiceSerial, out sInvoiceNo);
                            frmWaiting.Set(300);
                            if (msg.Length > 0)
                            {
                                MessageBox.Show(msg, "Thong bao");
                            }
                            else
                            {
                                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["inv_guid"] = sGUID.ToString().Trim();
                                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct_hddt"] = sInvoiceNo.ToString().Trim();
                                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_seri_hddt"] = sInvoiceSerial.ToString().Trim();
                                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["mau_hddt"] = sInvoiceForm.ToString().Trim();

                                SqlCommand sqlcmd1 = new SqlCommand();
                                sqlcmd1.CommandText = "Update PH81 SET inv_guid = @sGUID, mau_hddt= @sInvoiceForm, so_seri_hddt = @sInvoiceSerial, so_ct_hddt = @sInvoiceNo WHERE stt_rec = '" + voucherIds + "'";
                                sqlcmd1.CommandText += "; \n Update CTTT20 SET inv_guid = @sGUID, mau_hddt= @sInvoiceForm, so_seri_hddt = @sInvoiceSerial, so_ct_hddt = @sInvoiceNo WHERE stt_rec = '" + voucherIds + "'";
                                sqlcmd1.CommandText += "; \n Update CT00 SET mau_hddt= @sInvoiceForm, so_seri_hddt = @sInvoiceSerial, so_ct_hddt = @sInvoiceNo WHERE stt_rec = '" + voucherIds + "'";
                                sqlcmd1.CommandText += "; \n Update CT70 SET mau_hddt= @sInvoiceForm, so_seri_hddt = @sInvoiceSerial, so_ct_hddt = @sInvoiceNo WHERE stt_rec = '" + voucherIds + "'";
                                sqlcmd1.CommandText += "; \n Update CTGT20 SET mau_hddt= @sInvoiceForm, so_seri_hddt = @sInvoiceSerial, so_ct_hddt = @sInvoiceNo WHERE stt_rec = '" + voucherIds + "'";
                                sqlcmd1.Parameters.Add("@sGUID", SqlDbType.NVarChar).Value = sGUID.ToString().Trim();
                                sqlcmd1.Parameters.Add("@sInvoiceForm", SqlDbType.NVarChar).Value = sInvoiceForm.ToString().Trim();
                                sqlcmd1.Parameters.Add("@sInvoiceSerial", SqlDbType.NVarChar).Value = sInvoiceSerial.ToString().Trim();
                                sqlcmd1.Parameters.Add("@sInvoiceNo", SqlDbType.NVarChar).Value = sInvoiceNo.ToString().Trim();

                                if (StartupBase.SasObj.ExcuteNonQuery(sqlcmd1) > 0)
                                    MessageBox.Show("Thêm mới thành công: " + sGUID.ToString().Trim(), "Thong bao");
                                else
                                    MessageBox.Show("Thêm mới thành công: " + sGUID.ToString().Trim() + " - Lỗi cập nhật mẫu số, ký hiệu số hóa đơn điện tử vào phần mềm?!", "Thong bao");
                            }
                        }
                        else
                        {
                            MessageBox.Show("Lỗi, không tìm thấy dữ liệu để cập nhật sang HĐĐT: Stt_rec = " + voucherIds.ToString().Trim(), "Thong bao");
                        }
                        frmWaiting.Set(500);
                    
                }
                catch (Exception ex)
                {
                    ErrorLog.CatchMessage(ex);
                }
                frmWaiting.Set(600);
                frmWaiting.Close();
                frmWaiting = null;

                this.isOk = true;
                this.Close();
            }
        }

        public static void BrowseError(DataTable data, string fields, string title)
        {
            FormBrowse oBrowse = new FormBrowse(StartupBase.SasObj, data.DefaultView, fields);
            oBrowse.SetRowColorByTag("tag", "1", System.Windows.Media.Colors.Red, false);//Chưa tạo phiếu
            oBrowse.frmBrw.Title = "Thong bao day du lieu len hoa don dien tu";
            oBrowse.frmBrw.LanguageID = "Socthda_viewError";
            oBrowse.frmBrw.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Action)delegate
            {
                oBrowse.frmBrw.ChangeLanguage(StartupBase.M_LAN);
            });
            oBrowse.ShowDialog();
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
        private void ConfirmGridView_OnCancel(object sender, RoutedEventArgs e)
        {
            this.Close();
        }
    }
}
