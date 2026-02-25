using Infragistics.Windows.DataPresenter;
using SasControls;
using SasFormBrowes;
using SasVoucherLib;
using System;
using System.Collections;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Windows;
using System.Windows.Input;
using System.Windows.Markup;
using System.Windows.Threading;

namespace CACTPT1
{
    public partial class FrmCACTPT1DSHD : Form
    {
        private bool isMePress = false;
        private CodeValueBindingObject Ip_tien_hd;
        private CodeValueBindingObject Ip_ty_gia;

        public FrmCACTPT1DSHD()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.LoadData();
        }

        private void Window_Loaded(object sender, RoutedEventArgs e)
        {
            this.Ip_tien_hd = (CodeValueBindingObject)this.FindResource((object)"Ip_tien_hd");
            this.Ip_tien_hd.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString() == StartupBase.M_MA_NT0 ? StartUp.M_IP_TIEN : StartUp.M_IP_TIEN_NT;
            this.Ip_ty_gia = (CodeValueBindingObject)this.FindResource((object)"Ip_ty_gia");
            this.Ip_ty_gia.Text = StartUp.M_IP_TY_GIA;
        }

        public void LoadData()
        {
            string empty1 = string.Empty;
            string empty2 = string.Empty;
            string empty3 = string.Empty;
            string str1 = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
            string str2 = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_kh"].ToString();
            string str3 = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
            SqlCommand sqlcmd = new SqlCommand("Exec [CACTPT1-InitTt] @stt_rec, @ma_kh,@ma_dvcs,@ma_nt");
            sqlcmd.Parameters.Add("@stt_rec", SqlDbType.VarChar).Value = (object)str1;
            sqlcmd.Parameters.Add("@ma_kh", SqlDbType.VarChar).Value = (object)str2;
            sqlcmd.Parameters.Add("@ma_dvcs", SqlDbType.VarChar).Value = (object)StartupBase.SasObj.DmdvcsInfo.Rows[0][0].ToString();
            sqlcmd.Parameters.Add("@ma_nt", SqlDbType.VarChar).Value = (object)str3;
            DataTable dataTable = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0].Copy();
            dataTable.DefaultView.Sort = "ngay_ct, so_ct";
            this.grdDSHD.DataSource = (IEnumerable)dataTable.DefaultView;
        }

        private void Window_PreviewKeyUp(object sender, KeyEventArgs e)
        {
            if (!this.isMePress || e.Key != Key.Escape && e.Key != Key.Return)
                return;
            this.Close();
        }

        private void Window_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            this.isMePress = true;
        }

        public void ShowHd(string so_ct0)
        {
            foreach (Record record in (IEnumerable<Record>)this.grdDSHD.Records)
            {
                if (record is DataRecord dataRecord && dataRecord.DataItem != null && (dataRecord.DataItem as DataRowView)["so_ct"].ToString().Trim().ToUpper() == so_ct0.Trim().ToUpper())
                {
                    this.grdDSHD.ActiveRecord = record;
                    this.grdDSHD.Focus();
                    return;
                }
            }
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
           {
               if (this.grdDSHD.Records.Count <= 0)
                   return;
               this.grdDSHD.Focus();
               this.grdDSHD.ActiveRecord = this.grdDSHD.Records[0];
           }));
            this.ShowDialog();
        }

        private void Form_Closed(object sender, EventArgs e)
        {
        }

    }
}
