using SasControls;
using SasFormBrowes;
using SasVoucherLib;
using System;
using System.ComponentModel;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Markup;

namespace SOCTPNF
{
    public partial class FrmThongTin : Form
    {
        public Decimal so_luong = new Decimal(0);
        public Decimal so_luong_km = new Decimal(0);
        public Decimal t_tien_nt = new Decimal(0);
        public Decimal t_tien = new Decimal(0);
        public Decimal t_tien_nt2 = new Decimal(0);
        public Decimal t_ck_nt = new Decimal(0);
        public Decimal t_ck = new Decimal(0);
        public Decimal t_tien2_ck = new Decimal(0);
        public Decimal t_tien2 = new Decimal(0);
        public Decimal t_thue_nt = new Decimal(0);
        public Decimal t_thue = new Decimal(0);
        public Decimal t_tt_nt = new Decimal(0);
        public Decimal t_tt = new Decimal(0);
        public Decimal t_tien_km_nt = new Decimal(0);
        public Decimal t_tien_km = new Decimal(0);
        public Decimal t_thue_km_nt = new Decimal(0);
        public Decimal t_thue_km = new Decimal(0);
        public Decimal tong_tien_nt = new Decimal(0);
        public Decimal tong_tien = new Decimal(0);
        public Decimal t_tien_nt2_ck_nt;

        public FrmThongTin()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
        }

        private void btnCancel_Click(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            string empty1 = string.Empty;
            string empty2 = string.Empty;
            string empty3 = string.Empty;
            string empty4 = string.Empty;
            string empty5 = string.Empty;
            string str1 = StartupBase.SasObj.GetOption("M_IP_SL").ToString();
            string str2 = StartupBase.SasObj.GetOption("M_IP_TIEN_NT").ToString();
            string str3 = StartupBase.SasObj.GetOption("M_IP_TIEN").ToString();
            StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString() + "'";
            StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString() + "'";
            if (StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].Equals((object)StartUpTrans.M_ma_nt0))
                str2 = str3;
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_so_luong"].ToString(), out this.so_luong);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_nt"].ToString(), out this.t_tien_nt);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien"].ToString(), out this.t_tien);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_nt2"].ToString(), out this.t_tien_nt2);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien2"].ToString(), out this.t_tien2);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_ck_nt"].ToString(), out this.t_ck_nt);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_ck"].ToString(), out this.t_ck);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue_nt"].ToString(), out this.t_thue_nt);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue"].ToString(), out this.t_thue);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tt_nt"].ToString(), out this.t_tt_nt);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tt"].ToString(), out this.t_tt);
            this.t_tien_nt2_ck_nt = this.t_tien_nt2 - this.t_ck_nt;
            this.t_tien2_ck = this.t_tien2 - this.t_ck;
            this.tong_tien_nt = this.t_tt_nt + this.t_tien_km_nt + this.t_thue_km_nt;
            this.tong_tien = this.t_tt + this.t_tien_km + this.t_thue_km;
            this.txtso_luong.Text = this.so_luong.ToString();
            this.txtso_luong.Format = str1;
            this.txtso_luong_km.Text = this.so_luong_km.ToString();
            this.txtso_luong_km.Format = str1;
            this.txtt_tien_nt.Text = this.t_tien_nt.ToString();
            this.txtt_tien_nt.Format = str2;
            this.txtt_tien.Text = this.t_tien.ToString();
            this.txtt_tien.Format = str3;
            this.txtt_tien_nt2.Text = this.t_tien_nt2.ToString();
            this.txtt_tien_nt2.Format = str2;
            this.txtt_tien2.Text = this.t_tien2.ToString();
            this.txtt_tien2.Format = str3;
            this.txtt_ck_nt.Text = this.t_ck_nt.ToString();
            this.txtt_ck_nt.Format = str2;
            this.txtt_ck.Text = this.t_ck.ToString();
            this.txtt_ck.Format = str3;
            this.txtt_tien_nt2_ck_nt.Text = this.t_tien_nt2_ck_nt.ToString();
            this.txtt_tien_nt2_ck_nt.Format = str2;
            this.txtt_tien2_ck.Text = this.t_tien2_ck.ToString();
            this.txtt_tien2_ck.Format = str3;
            this.txtt_thue_nt.Text = this.t_thue_nt.ToString();
            this.txtt_thue_nt.Format = str2;
            this.txtt_thue.Text = this.t_thue.ToString();
            this.txtt_thue.Format = str3;
            this.txtt_tt_nt.Text = this.t_tt_nt.ToString();
            this.txtt_tt_nt.Format = str2;
            this.txtt_tt.Text = this.t_tt.ToString();
            this.txtt_tt.Format = str3;
            this.txtt_tien_km_nt.Text = this.t_tien_km_nt.ToString();
            this.txtt_tien_km_nt.Format = str2;
            this.txtt_tien_km.Text = this.t_tien_km.ToString();
            this.txtt_tien_km.Format = str3;
            this.txtt_thue_km_nt.Text = this.t_thue_km_nt.ToString();
            this.txtt_thue_km_nt.Format = str2;
            this.txtt_thue_km.Text = this.t_thue_km.ToString();
            this.txtt_thue_km.Format = str3;
            this.txttong_tien_nt.Text = this.tong_tien_nt.ToString();
            this.txttong_tien_nt.Format = str2;
            this.txttong_tien.Text = this.tong_tien.ToString();
            this.txttong_tien.Format = str3;
            this.btnCancel.Focus();
        }

    }
}
