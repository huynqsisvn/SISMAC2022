using SasControls;
using SisTCT;
using System;
using System.CodeDom.Compiler;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Diagnostics;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Controls.Primitives;
using System.Windows.Markup;
using System.Windows.Threading;

namespace POImexInv
{
    public partial class FrmWaiting : Form
    {
        private Thread t = (Thread)null;
        public DateTime Ngay_ct1;
        public DateTime Ngay_ct2;
        public string Ten_nsd;
        public string Mst_ban;
        public string Mau_so;
        public string So_seri;
        public string So_ct;
        public string Trang_thai_hd;
        public string Kiem_tra;
        private static FrmWaiting Frm;
        public DataTable tblXLLai;
        public List<DataRow> ListOK;
        private double Sl_con;

        internal string LoaiXL { get; set; }

        public FrmWaiting()
        {
            this.InitializeComponent();
            this.tblTitle.Text = StartupBase.SasObj.GetSysvar("M_SAS_VER").ToString().Trim();
            if (StartupBase.M_LAN == "V")
                return;
            this.lblCount.Text = "Invoice count:";
            this.lblDa.Text = "Exited count:";
            this.lblXl.Text = "Processing";
            this.lblNguoi_ban.Text = "Saller:";
            this.lblNgay_ct0.Text = "Invoice date:";
            this.lblSo_ct0.Text = "Invoice no.:";
        }

        protected override void OnClosing(CancelEventArgs e)
        {
            if (this.t != null)
                e.Cancel = true;
            else
                base.OnClosing(e);
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            if (this.LoaiXL == "XLLAI")
            {
                (this.lblDa.Parent as Grid).RowDefinitions[Grid.GetRow((UIElement)this.lblDa)].Height = new GridLength(0.0);
                this.Height -= 25.0;
            }
            this.t = new Thread((ParameterizedThreadStart)(x =>
           {
               FrmWaiting.Frm = this;
               try
               {
                   if (this.LoaiXL == "LAYDL")
                       this.LayDL();
                   else
                       this.XLLai();
               }
               catch (Exception ex)
               {
               }
               this.t = (Thread)null;
           }));
            this.t.CurrentCulture = StartupBase.SasObj.SasCultureInfo;
            this.t.Start();
        }

        public static void SetMessage(int i, string nguoi_ban, string ngay_ct0, string so_ct0)
        {
            if (FrmWaiting.Frm == null)
                return;
            FrmWaiting.Frm.Dispatcher.BeginInvoke((Delegate)new Action(() =>
           {
               FrmWaiting.Frm.txtNguoi_ban.Text = nguoi_ban;
               FrmWaiting.Frm.txtNgay_ct0.Text = ngay_ct0;
               FrmWaiting.Frm.txtSo_ct0.Text = so_ct0;
               FrmWaiting.Frm.PBar.Value = (double)i;
               if (StartupBase.M_LAN == "V")
               {
                   if (FrmWaiting.Frm.Sl_con > 0.0)
                       FrmWaiting.Frm.txtMsg.Content = (object)string.Format("Đã thực hiện {0}/{1} hóa đơn ({2}%)", (object)i, (object)FrmWaiting.Frm.Sl_con, (object)Math.Round((double)i * 100.0 / FrmWaiting.Frm.Sl_con, 2));
                   else
                       FrmWaiting.Frm.txtMsg.Content = (object)string.Format("Đã thực hiện {0}/{1} hóa đơn", (object)i, (object)FrmWaiting.Frm.Sl_con);
               }
               else if (FrmWaiting.Frm.Sl_con > 0.0)
                   FrmWaiting.Frm.txtMsg.Content = (object)string.Format("There are {0}/{1} invoices ({2}%) completed", (object)i, (object)FrmWaiting.Frm.Sl_con, (object)Math.Round((double)i * 100.0 / FrmWaiting.Frm.Sl_con, 2));
               else
                   FrmWaiting.Frm.txtMsg.Content = (object)string.Format("There are {0}/{1} invoices completed", (object)i, (object)FrmWaiting.Frm.Sl_con);
           }), DispatcherPriority.Background);
        }

        public static void SetStatus(string msg)
        {
            if (FrmWaiting.Frm == null)
                return;
            FrmWaiting.Frm.Dispatcher.BeginInvoke((Delegate)new Action(() => FrmWaiting.Frm.txtMsg.Content = (object)msg), DispatcherPriority.Background);
        }

        public static void Finish(string msg)
        {
            if (FrmWaiting.Frm == null)
                return;
            FrmWaiting.Frm.Dispatcher.BeginInvoke((Delegate)new Action(() =>
           {
               int num = (int)ExMessageBox.Show(StartupBase.SasObj,msg, "", MessageBoxButton.OK, MessageBoxImage.Asterisk, MessageBoxResult.OK);
               FrmWaiting.Frm.Finish();
           }), DispatcherPriority.Background);
        }

        private void Finish()
        {
            FrmWaiting.Frm = (FrmWaiting)null;
            this.Close();
        }

        public static void SetInfo(int sl_hd, int sl_da, int sl_con)
        {
            if (FrmWaiting.Frm == null)
                return;
            FrmWaiting.Frm.Sl_con = (double)sl_con;
            FrmWaiting.Frm.Dispatcher.BeginInvoke((Delegate)new Action(() =>
           {
               FrmWaiting.Frm.txtCount.Text = string.Format("{0}", sl_hd);
               FrmWaiting.Frm.txtDa.Text = string.Format("{0}", sl_da);
               FrmWaiting.Frm.PBar.Maximum = (double)sl_con;
           }), DispatcherPriority.Background);
        }
        public void LayDL()
        {
            if (StartupBase.M_LAN == "V")
            {
                SetStatus("Đang lấy danh sách hóa đơn");
            }
            else
            {
                SetStatus("Listing invoices");
            }
            string token = StartUp.GetToken(Ten_nsd);
            DataSet dataSet = new DataSet();
            string pageState = "";
            do
            {
                string jsondata = Hddv.GetTaxInvoiceList(token, Ngay_ct1, Ngay_ct2, Mst_ban, Mau_so, So_seri, So_ct, Trang_thai_hd, Kiem_tra, pageState);
                if (!jsondata.StartsWith("{"))
                {
                    if (!jsondata.Contains("(500) Internal Server Error"))
                    {
                        base.Dispatcher.BeginInvoke((Action)delegate
                        {
                            if (jsondata.Contains("(401) Unauthorized"))
                            {
                                ExMessageBox.Show(202, StartupBase.SasObj, "Vui lòng đăng nhập trước khi thực hiện chức năng này!","", MessageBoxButton.OK, MessageBoxImage.Asterisk, MessageBoxResult.OK);
                            }
                            if (jsondata.Contains("(400) Bad Request"))
                            {
                                ExMessageBox.Show(203, StartupBase.SasObj, "Thông tin lọc dữ liệu không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk, MessageBoxResult.OK);
                            }
                            Finish();
                        }, DispatcherPriority.Background);
                        return;
                    }
                    jsondata = "";
                }
                if (!(jsondata != ""))
                {
                    break;
                }
                DataSet dataSet2 = Func.LoadPhData(jsondata);
                if (dataSet.Tables.Count == 0)
                {
                    dataSet = dataSet2;
                }
                else
                {
                    for (int i = 0; i < dataSet2.Tables.Count; i++)
                    {
                        dataSet.Tables[i].Merge(dataSet2.Tables[i]);
                    }
                }
                pageState = JsonData.SelectToken(jsondata, "state");
            }
            while (!(pageState == ""));
            Func.UploadInv(token, dataSet);
        }

        public void XLLai()
        {
            if (this.tblXLLai == null)
                return;
            FrmWaiting.SetInfo(this.tblXLLai.Rows.Count, 0, this.tblXLLai.Rows.Count);
            FrmWaiting.SetStatus("Đang lấy dữ liệu");
            this.ListOK = Func.UploadFiles(StartUp.GetToken(this.Ten_nsd), this.tblXLLai, Func.GetConnection());
            string msg = string.Format("Có {0}/{1} hóa đơn được xử lý lại thành công!", (object)this.ListOK.Count, (object)this.tblXLLai.Rows.Count);
            if (StartupBase.M_LAN != "V")
                msg = string.Format("There are {0}/{1} invoices that were successfully reprocessed!", (object)this.ListOK.Count, (object)this.tblXLLai.Rows.Count);
            FrmWaiting.Finish(msg);
        }
    }
}
