using ArapLib;
using Arttpb;
using Infragistics.Windows.Controls;
using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
using Infragistics.Windows.Editors;
using InvtLib;
using SasControls;
using SasControls.ControlLib;
using SasDataLib;
using SasDefine;
using SasErrorLib;
using SasFormBrowes;
using SasVoucherLib;
using System;
using System.Linq;
using System.Collections;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;
using System.Windows.Markup;
using System.Windows.Threading;

namespace SOCTPNF
{
    public partial class FrmSOCTPNF : FormTrans
    {
        public static int iRow = 0;
        public static int OldiRow = 0;
        public static string[] FieldKm = new string[12]
        {
      "km_ck",
      "tk_km",
      "tk_km_i",
      "t_sl_km",
      "t_tien_km_nt",
      "t_tien_km",
      "t_thue_km_nt",
      "t_thue_km",
      "tien_tc_nt",
      "tien_tc",
      "t_tt_km_nt",
      "t_tt_km"
        };
        public static string[] FieldCk = new string[8]
        {
      "tk_ck",
      "tl_ck",
      "ck",
      "ck_nt",
      "t_ck_nt",
      "t_ck",
      "t_tien_sau_ck_nt",
      "t_tien_sau_ck"
        };
        public string Old_ma_thue = string.Empty;
        public string Old_thue_suat = string.Empty;
        private bool txtDiaChiFocusable = true;
        public string ma_so_thue_dmkh = string.Empty;
        public static CodeValueBindingObject IsInEditMode;
        private CodeValueBindingObject Voucher_Ma_nt0;
        private CodeValueBindingObject Voucher_Lan0;
        private CodeValueBindingObject IsCheckedSua_tien;
        private CodeValueBindingObject IsCheckedPn_gia_tb;
        private DataSet DsVitual;
        private DataSet dsCheckData;

        public FrmSOCTPNF()
        {
            this.InitializeComponent();
            this.BindingSasObj = StartupBase.SasObj;
            this.Loaded += new RoutedEventHandler(this.FrmSOCTPNF_Loaded);
            this.C_QS = this.txtMa_qs;
            this.C_NgayHT = this.txtNgay_ct;
            this.C_So_ct = this.txtSo_ct;
            this.C_Ma_nt = this.cbMa_nt;
        }

        private void FrmSOCTPNF_Loaded(object sender, RoutedEventArgs e)
        {
            try
            {
                this.BindingSasObj = StartupBase.SasObj;
                StartUp.M_KM_CK = (int)Convert.ToInt16(this.BindingSasObj.GetOption(this.stt_mau_temlate.ToString(), "M_KM_CK"));
                StartUp.M_AR_CK = (int)Convert.ToInt16(this.BindingSasObj.GetOption(this.stt_mau_temlate.ToString(), "M_AR_CK"));
                FormTrans.currActionTask = ActionTask.View;
                if (StartUpTrans.DsTrans.Tables[0].Rows.Count > 1)
                    FrmSOCTPNF.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count - 1;
                if (FormTrans.SasO.GetOption("M_CDKH13").ToString().Trim() != "1")
                    this.txtso_du_kh.Visibility = this.tblso_du_kh.Visibility = Visibility.Hidden;
                FrmSOCTPNF.IsInEditMode = (CodeValueBindingObject)this.FormMain.FindResource((object)"IsInEditMode");
                this.Voucher_Ma_nt0 = (CodeValueBindingObject)this.FormMain.FindResource((object)"Voucher_Ma_nt0");
                this.Voucher_Lan0 = (CodeValueBindingObject)this.FormMain.FindResource((object)"Voucher_Lan0");
                this.IsCheckedSua_tien = (CodeValueBindingObject)this.FormMain.FindResource((object)"IsCheckedSua_tien");
                this.IsCheckedPn_gia_tb = (CodeValueBindingObject)this.FormMain.FindResource((object)"IsCheckedPn_gia_tb");
                this.M_LAN = StartUpTrans.M_LAN;
                this.GrdCt.Lan = StartUpTrans.M_LAN;
                this.LanguageProvider.Language = StartUpTrans.M_LAN;
                FreeCodeFieldLib.InitFreeCodeField(StartupBase.SasObj, (BasicGridView)this.GrdCt, StartUpTrans.Ma_ct, 1);
                if (StartUpTrans.DsTrans.Tables[0].Rows.Count > 0)
                {
                    this.LoadData();
                    this.SetBinding(FormTrans.IsEditModeProperty, (BindingBase)new Binding("Value")
                    {
                        Source = (object)FrmSOCTPNF.IsInEditMode,
                        Mode = BindingMode.OneWay
                    });
                    this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
                    this.IsCheckedSua_tien.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["sua_tien"].ToString() == "1";
                    this.IsCheckedPn_gia_tb.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["pn_gia_tb"].ToString() == "1";
                    this.Voucher_Lan0.Value = this.M_LAN.Trim().Equals("V");
                    this.SetFocusToolbar();
                }
                this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
                this.Voucher_Ma_nt0.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString().Equals(StartUpTrans.M_ma_nt0);
                this.loaddataDu13();
                this.UpdateTonKho();
                if (StartUp.M_KM_CK == 0)
                {
                    using (IEnumerator<Field> enumerator = this.GrdCt.FieldLayouts[0].Fields.GetEnumerator())
                    {
                        while (enumerator.MoveNext())
                        {
                            Field f = enumerator.Current;
                            if (((IEnumerable<string>)FrmSOCTPNF.FieldKm).Any<string>((Func<string, bool>)(x => x == f.Name)))
                                f.Visibility = Visibility.Collapsed;
                        }
                    }
                    using (IEnumerator<Field> enumerator = this.GrdTT.FieldLayouts[0].Fields.GetEnumerator())
                    {
                        while (enumerator.MoveNext())
                        {
                            Field f = enumerator.Current;
                            if (((IEnumerable<string>)FrmSOCTPNF.FieldKm).Any<string>((Func<string, bool>)(x => x == f.Name)))
                                f.Visibility = Visibility.Collapsed;
                        }
                    }
                }
                if (StartUp.M_AR_CK == 0)
                {
                    this.GrdLayout20.RowDefinitions[1].Height = new GridLength(0.0);
                    this.GrdLayout21.RowDefinitions[1].Height = new GridLength(0.0);
                    this.GrdLayout00.RowDefinitions[5].Height = new GridLength(114.0);
                    using (IEnumerator<Field> enumerator = this.GrdTT.FieldLayouts[0].Fields.GetEnumerator())
                    {
                        while (enumerator.MoveNext())
                        {
                            Field f = enumerator.Current;
                            if (((IEnumerable<string>)FrmSOCTPNF.FieldCk).Any<string>((Func<string, bool>)(x => x == f.Name)))
                                f.Visibility = Visibility.Collapsed;
                        }
                    }
                }
                if (StartupBase.SasObj.GetOption("M_TON_KHO13").ToString() != "1" && this.GrdCt.FieldLayouts[0].Fields.Any<Field>((Func<Field, bool>)(x => x.Name == "ton13")))
                    this.GrdCt.FieldLayouts[0].Fields["ton13"].Visibility = Visibility.Collapsed;

                //Quan ly lo
                if (StartUp.M_QL_LO_CK.ToString().Trim() != "1")
                {
                    if (this.GrdCt.FieldLayouts[0].Fields.Any<Field>((Func<Field, bool>)(x => x.Name == "ma_lo")))
                    {
                        this.GrdCt.FieldLayouts[0].Fields["ma_lo"].Visibility = Visibility.Collapsed;
                    }
                    if (this.GrdCt.FieldLayouts[0].Fields.Any<Field>((Func<Field, bool>)(x => x.Name == "ngay_hh")))
                    {
                        this.GrdCt.FieldLayouts[0].Fields["ngay_hh"].Visibility = Visibility.Collapsed;
                    }

                }
                string str = StartupBase.SasObj.GetOption("M_DC_THUE_CK").ToString();
                if (str == "2" || str == "3")
                    return;
                this.lbNhom_hh.Visibility = Visibility.Collapsed;
                this.txtNhom_hh.Visibility = Visibility.Collapsed;
                this.gridlayout50.RowDefinitions[0].Height = new GridLength(0.0);
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void LoadData()
        {
            try
            {
                StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString() + "'";
                StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString() + "'";
                this.GrdLayout00.DataContext = (object)StartUpTrans.DsTrans.Tables[0].DefaultView;
                this.gridlayout50.DataContext = (object)StartUpTrans.DsTrans.Tables[0].DefaultView;
                this.GrdLayout10.DataContext = (object)StartUpTrans.DsTrans.Tables[0].DefaultView;
                this.GrdLayout11.DataContext = (object)StartUpTrans.DsTrans.Tables[0].DefaultView;
                this.GrdLayout12.DataContext = (object)StartUpTrans.DsTrans.Tables[0].DefaultView;
                this.GrdLayout20.DataContext = (object)StartUpTrans.DsTrans.Tables[0].DefaultView;
                this.GrdLayout21.DataContext = (object)StartUpTrans.DsTrans.Tables[0].DefaultView;
                this.GrdLayout22.DataContext = (object)StartUpTrans.DsTrans.Tables[0].DefaultView;
                this.GrdLayout23.DataContext = (object)StartUpTrans.DsTrans.Tables[0].DefaultView;
                this.GrdCt.DataSource = (IEnumerable)StartUpTrans.DsTrans.Tables[1].DefaultView;
                this.txtStatus.ItemsSource = (IEnumerable)StartUpTrans.tbStatus.DefaultView;
                if (StartUpTrans.tbStatus.DefaultView.Count == 1)
                    this.txtStatus.IsEnabled = false;
                this.UpdateSLKM();
                this.UpdateTienKM_NT();
                this.UpdateTienKM();
                this.UpdateThueKM();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void V_Dau()
        {
            FrmSOCTPNF.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count < 2 ? 0 : 1;
            StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString() + "'";
            StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString() + "'";
            this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
            this.Voucher_Ma_nt0.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString().Equals(StartUpTrans.M_ma_nt0);
        }

        private void V_Truoc()
        {
            if (FrmSOCTPNF.iRow <= 1)
                return;
            --FrmSOCTPNF.iRow;
            StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString() + "'";
            StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString() + "'";
            this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
            this.Voucher_Ma_nt0.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString().Equals(StartUpTrans.M_ma_nt0);
        }

        private void V_Sau()
        {
            if (FrmSOCTPNF.iRow >= StartUpTrans.DsTrans.Tables[0].Rows.Count - 1)
                return;
            ++FrmSOCTPNF.iRow;
            StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString() + "'";
            StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString() + "'";
            this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
            this.Voucher_Ma_nt0.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString().Equals(StartUpTrans.M_ma_nt0);
        }

        private void V_Cuoi()
        {
            FrmSOCTPNF.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count - 1;
            StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString() + "'";
            StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString() + "'";
            this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
            this.Voucher_Ma_nt0.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString().Equals(StartUpTrans.M_ma_nt0);
        }

        private void V_Moi()
        {
            try
            {
                string str = DataProvider.NewTrans(StartupBase.SasObj, StartUpTrans.Ma_ct, StartUpTrans.Ws_Id);
                FormTrans.currActionTask = ActionTask.Add;
                if (string.IsNullOrEmpty(str))
                    return;
                FrmSOCTPNF.IsInEditMode.Value = true;
                this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.txtMa_kh.IsFocus = true));
                this.DsVitual = StartUpTrans.DsTrans.Copy();
                DataRow row = StartUpTrans.DsTrans.Tables[0].NewRow();
                row["stt_rec"] = (object)str;
                row["ma_ct"] = (object)StartUpTrans.Ma_ct;
                row["ngay_ct"] = !SysFunc.CheckValidNgayKs(StartupBase.SasObj, new DateTime?(this.txtNgay_ct.dValue)) ? (object)DateTime.Now.Date : (object)this.txtNgay_ct.dValue.Date;
                row["thue_dau_vao"] = !StartupBase.SasObj.GetOption("M_DEFAULT_TAX").ToString().Trim().Equals("1") ? (object)0 : (object)1;
                row["status"] = StartUpTrans.DmctInfo["ma_post"];
                if (StartUpTrans.DsTrans.Tables[0].Rows.Count == 1)
                {
                    row["ma_nt"] = StartUpTrans.DmctInfo["ma_nt"];
                    row["ma_qs"] = (object)this.GetDMQS(this.BindingSasObj, StartUpTrans.Ma_ct, Convert.ToDateTime(row["ngay_ct"]), StartUpTrans.M_User_Id);
                }
                else
                {
                    row["ma_nt"] = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["ma_nt"];
                    row["ma_qs"] = (object)this.GetDMQS(this.BindingSasObj, StartUpTrans.Ma_ct, Convert.ToDateTime(row["ngay_ct"]), StartUpTrans.M_User_Id, StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["ma_qs"].ToString().Trim());
                }
                row["sua_tien"] = (object)0;
                row["ma_gd"] = StartUpTrans.DsTrans.Tables[0].Rows.Count > 1 ? (object)StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_gd"].ToString() : (object)StartUpTrans.DmctInfo["ma_gd"].ToString();
                row["ty_giaf"] = !row["ma_nt"].ToString().Trim().Equals(StartUpTrans.M_ma_nt0.Trim()) ? (object)StartUp.GetRates(row["ma_nt"].ToString().Trim(), Convert.ToDateTime(row["ngay_ct"]).Date) : (object)1;
                row["t_so_luong"] = (object)0;
                row["ma_thue"] = (object)this.txtMa_thue.Text.ToString();
                row["thue_suat"] = (object)this.ParseDecimal((object)this.txtThue_suat.Text.ToString(), new Decimal(0));
                if (string.IsNullOrEmpty(this.txtMa_thue.Text.ToString().Trim()))
                {
                    row["tk_thue_no"] = (object)"";
                }
                else
                {
                    if (this.txtMa_thue.RowResult == null)
                        this.txtMa_thue.SearchInit();
                    row["tk_thue_no"] = (object)this.txtMa_thue.RowResult["tk_thue_no"].ToString();
                }
                row["t_tien"] = 0;
                row["t_tien_nt"] = 0;
                row["t_tien2"] = 0;
                row["t_tien_nt2"] = 0;
                row["t_thue_nt"] = 0;
                row["t_thue"] = 0;
                row["t_ck_nt"] = 0;
                row["t_ck"] = 0;
                row["t_tt_nt"] = 0;
                row["t_tt"] = 0;
                this.txtso_du_kh.Value = 0;
                StartUpTrans.DsTrans.Tables[0].Rows.Add(row);
                StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                this.NewRowCt();
                StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                this.txtngay_lct.Text = "";
                FrmSOCTPNF.OldiRow = FrmSOCTPNF.iRow;
                FrmSOCTPNF.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count - 1;
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void V_Copy()
        {
            try
            {
                if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString().Trim()))
                    return;
                FormTrans.currActionTask = ActionTask.Copy;
                FrmCopy frmCopy = new FrmCopy();
                frmCopy.Closed += new EventHandler(this._formcopy_Closed);
                frmCopy.ShowDialog();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void _formcopy_Closed(object sender, EventArgs e)
        {
            try
            {
                if (!FrmCopy.isCopy)
                    return;
                string str = DataProvider.NewTrans(StartupBase.SasObj, StartUpTrans.Ma_ct, StartUpTrans.Ws_Id);
                if (!string.IsNullOrEmpty(str))
                {
                    this.DsVitual = StartUpTrans.DsTrans.Copy();
                    this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.txtMa_kh.IsFocus = true));
                    DataRow row1 = StartUpTrans.DsTrans.Tables[0].NewRow();
                    row1.ItemArray = StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow].ItemArray;
                    row1["stt_rec"] = str;
                    row1["ngay_ct"] = FrmCopy.ngay_ct;
                    row1["ma_qs"] = this.GetDMQS(this.BindingSasObj, StartUpTrans.Ma_ct, Convert.ToDateTime(row1["ngay_ct"]), StartUpTrans.M_User_Id, row1["ma_qs"].ToString().Trim());
                    row1["so_ct"] = !(row1["ma_qs"].ToString().Trim() != "") ? (object)"" : (object)this.GetNewSoct(StartupBase.SasObj, row1["ma_qs"].ToString());
                    row1["so_cttmp"] = row1["so_ct"];
                    row1["so_ct_tt"] = "";
                    row1["ten_kh_thue"] = "";
                    row1["dia_chi"] = "";
                    StartUpTrans.DsTrans.Tables[0].Rows.Add(row1);
                    if (StartUpTrans.DsTrans.Tables[1].DefaultView.Count > 0)
                    {
                        foreach (DataRow dataRow in StartUpTrans.DsTrans.Tables[1].Select("stt_rec='" + StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() + "'"))
                        {
                            DataRow row2 = StartUpTrans.DsTrans.Tables[1].NewRow();
                            row2.ItemArray = dataRow.ItemArray;
                            row2["stt_rec"] = (object)str;
                            StartUpTrans.DsTrans.Tables[1].Rows.Add(row2);
                        }
                    }
                    FrmSOCTPNF.OldiRow = FrmSOCTPNF.iRow;
                    FrmSOCTPNF.iRow = StartUpTrans.DsTrans.Tables[0].Rows.Count - 1;
                    StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                    StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                    FrmSOCTPNF.IsInEditMode.Value = true;
                    this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void V_Sua()
        {
            try
            {
                if (StartUpTrans.DsTrans.Tables[0].Rows.Count == 0)
                {
                    int num1 = (int)ExMessageBox.Show(1360, StartupBase.SasObj, "Không có dữ liệu!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                }
                else
                {
                    if (!SysFunc.CheckValidNgayKs(StartupBase.SasObj, new DateTime?(this.txtNgay_ct.dValue)))
                    {
                        int num2 = (int)ExMessageBox.Show(1365, StartupBase.SasObj, "Ngày hạch toán phải sau ngày khóa sổ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        return;
                    }
                    FrmSOCTPNF.IsInEditMode.Value = true;
                    this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.txtMa_kh.IsFocus = true));
                    FormTrans.currActionTask = ActionTask.Edit;
                    this.DsVitual = new DataSet();
                    this.DsVitual.Tables.Add(StartUpTrans.DsTrans.Tables[0].DefaultView.ToTable());
                    this.DsVitual.Tables.Add(StartUpTrans.DsTrans.Tables[1].DefaultView.ToTable());
                    this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
                    this.Voucher_Ma_nt0.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString().Equals(StartUpTrans.M_ma_nt0);
                }
                this.txtMa_kh.SearchInit();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void V_Huy()
        {
            try
            {
                FrmSOCTPNF.IsInEditMode.Value = false;
                if (this.DsVitual == null || StartUpTrans.DsTrans.Tables[0].Rows.Count <= 0)
                    return;
                switch (FormTrans.currActionTask)
                {
                    case ActionTask.Add:
                    case ActionTask.Copy:
                        this.V_Xoa();
                        if (StartUpTrans.DsTrans.Tables[0].Rows.Count > 0)
                        {
                            FrmSOCTPNF.iRow = FrmSOCTPNF.OldiRow;
                            StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString());
                            break;
                        }
                        break;
                    case ActionTask.Edit:
                        FormTrans.currActionTask = ActionTask.View;
                        string str = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
                        StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[0]["stt_rec"].ToString() + "'";
                        StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[0]["stt_rec"].ToString() + "'";
                        if (StartUpTrans.DsTrans.Tables[1].Rows.Count > 0)
                        {
                            foreach (DataRow row in StartUpTrans.DsTrans.Tables[1].Select("stt_rec='" + str + "'"))
                                StartUpTrans.DsTrans.Tables[1].Rows.Remove(row);
                        }
                        StartUpTrans.DsTrans.Tables[0].Rows.RemoveAt(FrmSOCTPNF.iRow);
                        DataRow row1 = StartUpTrans.DsTrans.Tables[0].NewRow();
                        row1.ItemArray = this.DsVitual.Tables[0].Rows[0].ItemArray;
                        StartUpTrans.DsTrans.Tables[0].Rows.InsertAt(row1, FrmSOCTPNF.iRow);
                        StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                        StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                        StartUpTrans.DsTrans.Tables[1].Merge(this.DsVitual.Tables[1]);
                        break;
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void V_Xoa()
        {
            if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString().Trim()))
                return;
            FormTrans.currActionTask = ActionTask.Delete;
            try
            {
                string _stt_rec = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
                StartUpTrans.UpdateTkSd13(1, 0);
                StartUp.DeleteVoucher(_stt_rec);
                StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[0]["stt_rec"].ToString() + "'";
                StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[0]["stt_rec"].ToString() + "'";
                DataRow[] dataRowArray = StartUpTrans.DsTrans.Tables[0].Select("stt_rec='" + _stt_rec + "'");
                StartUpTrans.DsTrans.Tables[0].Rows.Remove(dataRowArray[0]);
                if (StartUpTrans.DsTrans.Tables[1].Rows.Count > 0)
                {
                    foreach (DataRow row in StartUpTrans.DsTrans.Tables[1].Select("stt_rec='" + _stt_rec + "'"))
                        StartUpTrans.DsTrans.Tables[1].Rows.Remove(row);
                }
                if (StartUpTrans.DsTrans.Tables[0].Rows.Count > 0)
                {
                    FrmSOCTPNF.iRow = FrmSOCTPNF.iRow > StartUpTrans.DsTrans.Tables[0].Rows.Count - 1 ? FrmSOCTPNF.iRow - 1 : FrmSOCTPNF.iRow;
                    StartUp.DataFilter(StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString());
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            FormTrans.currActionTask = ActionTask.None;
        }

        private void V_In()
        {
            try
            {
                StartUp.GetDmnt();
                new FrmIn().ShowDialog();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void V_Tim()
        {
            try
            {
                FormTrans.currActionTask = ActionTask.View;
                FrmTim frmTim = new FrmTim(StartupBase.SasObj, StartUpTrans.filterId, StartUp.tableList);
                SysFunc.LoadIcon((Window)frmTim);
                frmTim.ShowDialog();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void V_Xem()
        {
            try
            {
                FormTrans.currActionTask = ActionTask.View;
                if (StartUp.M_AR_CK == 0 && !StartUp.HiddenFieldIsSetted)
                {
                    StartUp.stringBrowse1 = StartUp.EditCkFields(StartUp.stringBrowse1);
                    StartUp.stringBrowse2 = StartUp.EditCkFields(StartUp.stringBrowse2);
                }
                if (StartUp.M_KM_CK == 0 && !StartUp.HiddenFieldIsSetted)
                {
                    StartUp.stringBrowse1 = StartUp.EditKmFields(StartUp.stringBrowse1);
                    StartUp.stringBrowse2 = StartUp.EditKmFields(StartUp.stringBrowse2);
                }
                StartUp.HiddenFieldIsSetted = true;
                StartUpTrans.DsTrans.Tables[0].AcceptChanges();
                DataTable dataTable = StartUpTrans.DsTrans.Tables[0].Copy();
                dataTable.Rows.RemoveAt(0);
                FormView formView = new FormView(StartupBase.SasObj, dataTable.DefaultView, StartUpTrans.DsTrans.Tables[1].DefaultView, StartUp.stringBrowse1, StartUp.stringBrowse2, "stt_rec");
                formView.ListFieldSum = "t_tt_nt;t_tt";
                formView.frmBrw.Title = SysFunc.Cat_Dau(this.M_LAN.Equals("V") ? StartUpTrans.CommandInfo["bar"].ToString() : StartUpTrans.CommandInfo["bar2"].ToString());
                FreeCodeFieldLib.InitFreeCodeField(StartupBase.SasObj, formView.frmBrw.oBrowseCt, StartUpTrans.Ma_ct, 1);
                formView.frmBrw.LanguageID = "SOCTPNF_7";
                formView.ShowDialog();
                if (formView.DataGrid.ActiveRecord == null)
                    return;
                int dataItemIndex = (formView.DataGrid.ActiveRecord as DataRecord).DataItemIndex;
                if (dataItemIndex >= 0)
                {
                    string str = (formView.DataGrid.DataSource as DataView)[dataItemIndex]["stt_rec"].ToString();
                    FrmSOCTPNF.iRow = dataItemIndex + 1;
                    StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                    StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + str + "'";
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void V_Nhan()
        {
            try
            {
                if (!FrmSOCTPNF.IsInEditMode.Value)
                    return;
                bool flag = false;
                if (!this.IsSequenceSave)
                {
                    StartUpTrans.DsTrans.Tables[0].AcceptChanges();
                    StartUpTrans.DsTrans.Tables[1].AcceptChanges();
                    this.GrdCt.ExecuteCommand(DataPresenterCommands.EndEditModeAndAcceptChanges);
                    if (Keyboard.FocusedElement.GetType().Equals(typeof(TextBoxAutoComplete)))
                    {
                        TextBoxAutoComplete focusedElement = Keyboard.FocusedElement as TextBoxAutoComplete;
                        if (focusedElement.ParentControl != null && !focusedElement.ParentControl.CheckLostFocus())
                            return;
                    }
                    if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_kh"].ToString()))
                    {
                        int num = (int)ExMessageBox.Show(1370, StartupBase.SasObj, "Chưa vào mã khách hàng!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        this.txtMa_kh.IsFocus = true;
                        flag = true;
                    }
                    else if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nx"].ToString()))
                    {
                        int num = (int)ExMessageBox.Show(1375, StartupBase.SasObj, "Chưa vào mã nx (tk có)!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        this.txtMa_nx.IsFocus = true;
                        flag = true;
                    }
                    else if (string.IsNullOrEmpty(this.txtNgay_ct.Text.ToString()))
                    {
                        int num = (int)ExMessageBox.Show(1380, StartupBase.SasObj, "Chưa vào ngày hạch toán!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        this.txtNgay_ct.Focus();
                        flag = true;
                    }
                    else
                    {
                        int num1;
                        if (StartUp.M_NGAY_BAT_DAU.HasValue)
                        {
                            if (this.txtNgay_ct.IsValueValid)
                            {
                                DateTime dValue1 = this.txtNgay_ct.dValue;
                                DateTime? nullable = StartUp.M_NGAY_BAT_DAU;
                                if ((nullable.HasValue ? (dValue1 < nullable.GetValueOrDefault() ? 1 : 0) : 0) == 0)
                                {
                                    DateTime dValue2 = this.txtNgay_ct.dValue;
                                    nullable = StartUp.M_NGAY_KET_THUC;
                                    num1 = (nullable.HasValue ? (dValue2 > nullable.GetValueOrDefault() ? 1 : 0) : 0) == 0 ? 1 : 0;
                                    goto label_19;
                                }
                            }
                            num1 = 0;
                        }
                        else
                            num1 = 1;
                        label_19:
                        if (num1 == 0)
                        {
                            int num2 = (int)ExMessageBox.Show(1024, StartupBase.SasObj, "Ngày hạch toán không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = true;
                            this.txtNgay_ct.Focus();
                        }
                        else if (StartUpTrans.M_ngay_lct.Equals("1") && (this.txtngay_lct.Value == null || this.txtngay_lct.Value == DBNull.Value || this.txtngay_lct.dValue == new DateTime()))
                        {
                            int num2 = (int)ExMessageBox.Show(1026, StartupBase.SasObj, "Chưa vào ngày lập phiếu nhập!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            this.txtngay_lct.Focus();
                            flag = true;
                        }
                        else if (string.IsNullOrEmpty(this.txtMa_qs.Text.Trim()))
                        {
                            int num2 = (int)ExMessageBox.Show(1888, StartupBase.SasObj, "Chưa vào quyển chứng từ!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            this.txtMa_qs.IsFocus = true;
                            flag = true;
                        }
                        else if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"].ToString().Trim()))
                        {
                            int num2 = (int)ExMessageBox.Show(1385, StartupBase.SasObj, "Chưa vào số chứng từ!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            this.txtSo_ct.Focus();
                            flag = true;
                        }
                    }
                    if (!flag)
                    {
                        bool? isChecked = this.ChkThueDauVao.IsChecked;
                        if ((!isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) != 0 && string.IsNullOrEmpty(this.txtMa_Tc.Text))
                        {
                            int num = (int)ExMessageBox.Show(1061, StartupBase.SasObj, "Chưa vào nhóm hóa đơn!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            this.txtMa_Tc.IsFocus = true;
                            flag = true;
                        }
                        if (!this.CheckVoucherOutofDate())
                            flag = true;
                    }
                }
                if (!flag)
                {
                    if (!this.IsSequenceSave)
                    {
                        if (StartUpTrans.DsTrans.Tables[1].DefaultView.Count > 0)
                        {
                            for (int index = 0; index < StartUpTrans.DsTrans.Tables[1].DefaultView.Count; ++index)
                            {
                                if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_vt"].ToString()))
                                {
                                    int num = (int)ExMessageBox.Show(1390, StartupBase.SasObj, "Chưa vào chi tiết vật tư, không lưu được!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["ma_vt"];
                                    this.GrdCt.Focus();
                                    return;
                                }
                                if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_kho_i"].ToString()))
                                {
                                    int num = (int)ExMessageBox.Show(1395, StartupBase.SasObj, "Chưa vào chi tiết vật tư, không lưu được!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["ma_kho_i"];
                                    this.GrdCt.Focus();
                                    return;
                                }
                                if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tk_vt"].ToString().Trim()) && StartUpTrans.DsTrans.Tables[1].DefaultView[index]["vt_ton_kho"].ToString().Equals("1"))
                                {
                                    int num = (int)ExMessageBox.Show(1400, StartupBase.SasObj, "Chưa vào tk kho!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["tk_vt"];
                                    this.GrdCt.Focus();
                                    return;
                                }
                                if (StartUpTrans.DsTrans.Tables[1].DefaultView[index]["km_ck"].ToString().Trim() != "1" && string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tk_tl"].ToString().Trim()))
                                {
                                    int num = (int)ExMessageBox.Show(1410, StartupBase.SasObj, "Chưa vào tk hbtl!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["tk_tl"];
                                    this.GrdCt.Focus();
                                    return;
                                }
                                if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tk_gv"].ToString().Trim()) && StartUpTrans.DsTrans.Tables[1].DefaultView[index]["vt_ton_kho"].ToString().Equals("1"))
                                {
                                    int num = (int)ExMessageBox.Show(1420, StartupBase.SasObj, "Chưa vào tk giá vốn!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["tk_gv"];
                                    this.GrdCt.Focus();
                                    return;
                                }
                                if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tk_ck"].ToString().Trim()) && (StartUp.M_AR_CK == 1 && this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tl_ck"], new Decimal(0)) != new Decimal(0)))
                                {
                                    int num = (int)ExMessageBox.Show(1430, StartupBase.SasObj, "Chưa vào tk ck!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["tk_ck"];
                                    this.GrdCt.Focus();
                                    return;
                                }
                                if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tk_km_i"].ToString().Trim()) && (StartUp.M_KM_CK == 1 && StartUpTrans.DsTrans.Tables[1].DefaultView[index]["km_ck"].ToString().Trim() == "1"))
                                {
                                    int num = (int)ExMessageBox.Show(1440, StartupBase.SasObj, "Chưa vào tk cp km!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["tk_km_i"];
                                    this.GrdCt.Focus();
                                    return;
                                }
                                if (StartUpTrans.DsTrans.Tables[1].DefaultView[index]["gia_ton"] != DBNull.Value && int.Parse(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["gia_ton"].ToString()) == 3 && Decimal.Parse(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["so_luong"].ToString()) == new Decimal(0))
                                {
                                    int num = (int)ExMessageBox.Show(1445, StartupBase.SasObj, "Vật tư tính tồn kho theo phương pháp NTXT không được nhập số lượng = 0!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[index] as DataRecord).Cells["so_luong"];
                                    this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdCt.Focus()));
                                    return;
                                }
                            }
                        }
                        if (!StartUpTrans.M_MST_CHECK.Equals("0") && (string.IsNullOrEmpty(this.ma_so_thue_dmkh) || string.IsNullOrEmpty(this.txtMaSoThue.Text.Trim().ToString()) || !SysFunc.CheckSumMaSoThue(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_so_thue"].ToString().Trim())))
                        {
                            FrmKHInfo frmKhInfo = new FrmKHInfo();
                            frmKhInfo.ShowDialog();
                            if (frmKhInfo.isError && !SysFunc.CheckSumMaSoThue(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_so_thue"].ToString().Trim()))
                            {
                                if (StartUpTrans.M_MST_CHECK.Equals("1"))
                                {
                                    int num1 = (int)ExMessageBox.Show(1455, StartupBase.SasObj, "Mã số thuế không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                }
                                else
                                {
                                    int num2 = (int)ExMessageBox.Show(1460, StartupBase.SasObj, "Mã số thuế không hợp lệ, không lưu được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                    flag = true;
                                    this.txtMaSoThue.Focus();
                                }
                            }
                        }
                        if (!flag && this.txtTk_thue_no.Text == "")
                        {
                            int num = (int)ExMessageBox.Show(725, StartupBase.SasObj, "Chưa vào tk thuế!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = true;
                            this.txtTk_thue_no.IsFocus = true;
                        }
                        if (!flag && !this.txtTk_thue_no.CheckLostFocus())
                        {
                            int num = (int)ExMessageBox.Show(730, StartupBase.SasObj, "Tk thuế không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = true;
                            this.txtTk_thue_no.IsFocus = true;
                        }
                        if (!flag && this.txtTk_thue_co.Text == "")
                        {
                            int num = (int)ExMessageBox.Show(735, StartupBase.SasObj, "Chưa vào tk thuế!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = true;
                            this.txtMa_thue.IsFocus = true;
                        }
                        if (!flag && !this.txtTk_thue_co.CheckLostFocus())
                        {
                            int num = (int)ExMessageBox.Show(740, StartupBase.SasObj, "Tk thuế không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = true;
                            this.txtTk_thue_co.IsFocus = true;
                        }
                    }
                    if (!flag)
                    {
                        if (!this.IsSequenceSave)
                        {
                            if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_gd"].ToString()))
                                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_gd"] = StartUpTrans.DmctInfo["ma_gd"];
                            for (int index = 0; index < StartUpTrans.DsTrans.Tables[1].DefaultView.Count; ++index)
                            {
                                StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ngay_ct"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ngay_ct"];
                                StartUpTrans.DsTrans.Tables[1].DefaultView[index]["so_ct"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"];
                                StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_ct"] = StartUpTrans.Ma_ct;
                            }
                            Decimal num = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"], new Decimal(0));
                            bool? isChecked = this.ChkSuaTien.IsChecked;
                            if ((isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) != 0 && num != new Decimal(0))
                                this.CanBangTien();
                            this.PhanBoThueInCT();
                            StartUpTrans.DsTrans.Tables[0].AcceptChanges();
                            StartUpTrans.DsTrans.Tables[1].AcceptChanges();
                        }
                        DataTable LocalTable1 = StartUpTrans.DsTrans.Tables[0].Clone();
                        LocalTable1.Rows.Add(StartUpTrans.DsTrans.Tables[0].DefaultView[0].Row.ItemArray);
                        if (!this.IsSequenceSave)
                            LocalTable1.Rows[0]["status"] = (object)0;
                        if (LocalTable1.Rows[0]["ten_kh_thue"].ToString().Trim() != "")
                            LocalTable1.Rows[0]["ten_kh"] = LocalTable1.Rows[0]["ten_kh_thue"];
                        DataProvider.UpdateDataTable(StartupBase.SasObj, StartUpTrans.DmctInfo["m_phdbf"].ToString(), "stt_rec", LocalTable1, "stt_rec;row_id");
                        DataTable LocalTable2 = StartUpTrans.DsTrans.Tables[1].Clone();
                        foreach (DataRowView dataRowView in StartUpTrans.DsTrans.Tables[1].DefaultView)
                        {
                            if (!this.IsSequenceSave)
                                dataRowView.Row["so_ct"] = (object)this.txtSo_ct.Text;
                            LocalTable2.Rows.Add(dataRowView.Row.ItemArray);
                        }
                        for (int index = 0; index < LocalTable2.Rows.Count; ++index)
                        {
                            //LocalTable1.Rows[index]["dvt1"] = LocalTable1.Rows[index]["dvt"];
                            if (LocalTable2.Rows[index]["dvt1"].ToString().Trim() == LocalTable2.Rows[index]["dvt"].ToString().Trim())
                            {
                                LocalTable2.Rows[index]["he_so1"] = 0;
                                LocalTable2.Rows[index]["so_luong1"] = 0;
                            }
                            if ((Decimal)LocalTable2.Rows[index]["he_so1"] != new Decimal(0))
                            {
                                LocalTable2.Rows[index]["so_luong1"] = (Decimal)(Convert.ToDecimal(LocalTable2.Rows[index]["so_luong"]) * Convert.ToDecimal(LocalTable2.Rows[index]["he_so1"]));
                            }
                        }
                        if (!DataProvider.UpdateCtTable(StartupBase.SasObj, StartUpTrans.DmctInfo["m_ctdbf"].ToString(), LocalTable2, StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString()))
                        {
                            int num1 = (int)ExMessageBox.Show(1465, StartupBase.SasObj, "Lưu không thành công, kiểm tra lại dữ liệu!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        }
                        else
                        {
                            if (!this.IsSequenceSave && !this.IsSequenceSave && !flag)
                            {
                                this.dsCheckData = StartUp.CheckData();
                                this.dsCheckData.Tables[0].AcceptChanges();
                                if (this.dsCheckData.Tables.Count > 0)
                                {
                                    foreach (DataRowView dataRowView in this.dsCheckData.Tables[0].DefaultView)
                                    {
                                        if (!flag)
                                        {
                                            switch (dataRowView[0].ToString())
                                            {
                                                case "PH01":
                                                    if (StartUpTrans.M_trung_so.Equals("1"))
                                                    {
                                                        if (ExMessageBox.Show(1470, StartupBase.SasObj, "Số chứng từ đã tồn tại, số cuối cùng là: [" + this.GetLastSoct(StartupBase.SasObj, this.txtMa_qs.Text).Trim() + "]. Có lưu chứng từ này không?", "Xac nhan nhap lieu", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                                                        {
                                                            this.txtSo_ct.SelectAll();
                                                            this.txtSo_ct.Focus();
                                                            flag = true;
                                                            break;
                                                        }
                                                        break;
                                                    }
                                                    if (StartUpTrans.M_trung_so.Equals("2"))
                                                    {
                                                        int num2 = (int)ExMessageBox.Show(1475, StartupBase.SasObj, "Số chứng từ đã tồn tại!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                        this.txtSo_ct.SelectAll();
                                                        this.txtSo_ct.Focus();
                                                        flag = true;
                                                        break;
                                                    }
                                                    break;
                                                case "PH02":
                                                    int num3 = (int)ExMessageBox.Show(1480, StartupBase.SasObj, "Tk có là tk tổng hợp, không lưu được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                    flag = true;
                                                    this.txtMa_nx.IsFocus = true;
                                                    break;
                                                case "CT01":
                                                    int int16_1 = (int)Convert.ToInt16(dataRowView[1]);
                                                    int num4 = (int)ExMessageBox.Show(1485, StartupBase.SasObj, "Tk kho là tk tổng hợp, không lưu được!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                    flag = true;
                                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[int16_1] as DataRecord).Cells["tk_vt"];
                                                    this.GrdCt.Focus();
                                                    break;
                                                case "CT02":
                                                    int int16_2 = (int)Convert.ToInt16(dataRowView[1]);
                                                    int num5 = (int)ExMessageBox.Show(1490, StartupBase.SasObj, "Tk hbtl là tk tổng hợp, không lưu được!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                    flag = true;
                                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[int16_2] as DataRecord).Cells["tk_tl"];
                                                    this.GrdCt.Focus();
                                                    break;
                                                case "CT03":
                                                    int int16_3 = (int)Convert.ToInt16(dataRowView[1]);
                                                    int num6 = (int)ExMessageBox.Show(1495, StartupBase.SasObj, "Tk giá vốn là tk tổng hợp, không lưu được!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                    flag = true;
                                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[int16_3] as DataRecord).Cells["tk_gv"];
                                                    this.GrdCt.Focus();
                                                    break;
                                                case "CT04":
                                                    if (StartUp.M_AR_CK == 1)
                                                    {
                                                        int int16_4 = (int)Convert.ToInt16(dataRowView[1]);
                                                        int num2 = (int)ExMessageBox.Show(1500, StartupBase.SasObj, "Tk ck là tk tổng hợp, không lưu được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                        flag = true;
                                                        this.GrdCt.ActiveCell = (this.GrdCt.Records[int16_4] as DataRecord).Cells["tk_ck"];
                                                        this.GrdCt.Focus();
                                                        break;
                                                    }
                                                    break;
                                                case "CT05":
                                                    int int16_5 = (int)Convert.ToInt16(dataRowView[1]);
                                                    int num7 = (int)ExMessageBox.Show(1505, StartupBase.SasObj, "Tk cp km là tk tổng hợp, không lưu được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                    flag = true;
                                                    this.GrdCt.ActiveCell = (this.GrdCt.Records[int16_5] as DataRecord).Cells["tk_km_I"];
                                                    this.GrdCt.Focus();
                                                    break;
                                            }
                                            this.dsCheckData.Tables[0].Rows.Remove(dataRowView.Row);
                                        }
                                        else
                                            break;
                                    }
                                }
                            }
                            if (!flag)
                            {
                                string _stt_rec = StartUpTrans.DsTrans.Tables[1].DefaultView[0]["stt_rec"].ToString();
                                new Thread((ThreadStart)(() =>
                               {
                                   this.Post();
                                   if (this.IsSequenceSave)
                                       return;
                                   this.Dispatcher.BeginInvoke(DispatcherPriority.Normal, (Delegate)new Action(() =>
                   {
                                     if (!_stt_rec.Equals(StartUpTrans.DsTrans.Tables[1].DefaultView[0]["stt_rec"].ToString()))
                                         return;
                                     this.loaddataDu13();
                                     this.UpdateTonKho();
                                 }));
                               })).Start();
                                if (!this.IsSequenceSave)
                                {
                                    int pos = this.GetiRow(StartUpTrans.DsTrans.Tables[0], StartUpTrans.DsTrans.Tables[1].DefaultView[0]["stt_rec"].ToString());
                                    if (FrmSOCTPNF.iRow != pos)
                                    {
                                        DataRow row1 = StartUpTrans.DsTrans.Tables[0].DefaultView[0].Row;
                                        DataRow row2 = StartUpTrans.DsTrans.Tables[0].NewRow();
                                        row2.ItemArray = row1.ItemArray;
                                        if (FrmSOCTPNF.iRow > pos)
                                            StartUpTrans.DsTrans.Tables[0].Rows.InsertAt(row2, pos);
                                        else
                                            StartUpTrans.DsTrans.Tables[0].Rows.InsertAt(row2, pos + 1);
                                        StartUpTrans.DsTrans.Tables[0].AcceptChanges();
                                        StartUpTrans.DsTrans.Tables[0].Rows.Remove(row1);
                                        StartUpTrans.DsTrans.Tables[0].AcceptChanges();
                                        FrmSOCTPNF.iRow = pos;
                                    }
                                    FormTrans.currActionTask = ActionTask.None;
                                    FrmSOCTPNF.IsInEditMode.Value = false;
                                }
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void FormMain_EditModeEnded(object sender, string menuItemName, RoutedEventArgs e)
        {
            this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
            if (StartUpTrans.DsTrans.Tables[0].DefaultView.Count <= 0)
                return;
            if (!menuItemName.Equals("btnSave"))
            {
                this.loaddataDu13();
                this.UpdateTonKho();
            }
            this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
            this.Voucher_Ma_nt0.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString().Equals(StartUpTrans.M_ma_nt0);
        }

        private void NewRowCt()
        {
            try
            {
                DataRow dataRow = StartUpTrans.DsTrans.Tables[1].NewRow();
                dataRow["stt_rec"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"];
                int result = 0;
                string str1 = "";
                if (StartUpTrans.DsTrans.Tables[1].DefaultView.Count > 0)
                {
                    string str2 = StartUpTrans.DsTrans.Tables[1].AsEnumerable().Where<DataRow>((Func<DataRow, bool>)(b => b.Field<string>("stt_rec") == StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString())).Max<DataRow, string>((Func<DataRow, string>)(x => x.Field<string>("stt_rec0")));
                    if (str2 != null)
                        int.TryParse(str2.ToString(), out result);
                    str1 = StartUpTrans.DsTrans.Tables[1].DefaultView[this.GrdCt.Records.Count - 1]["ma_kho_i"].ToString();
                }
                int num = result + 1;
                dataRow["stt_rec0"] = string.Format(StartupBase.SasObj.GetSysvar("M_FORMAT_stt_rec0").ToString(), num);
                dataRow["ma_ct"] = StartUpTrans.Ma_ct;
                dataRow["ngay_ct"] = (this.txtNgay_ct.Value == null ? DateTime.Now.Date : this.txtNgay_ct.dValue.Date);
                dataRow["ma_kho_i"] = str1;
                dataRow["km_ck"] = 0;
                dataRow["so_luong"] = 0;
                dataRow["gia_nt2"] = 0;
                dataRow["tien_nt2"] = 0;
                dataRow["tl_ck"] = 0;
                dataRow["ck_nt"] = 0;
                dataRow["gia_nt"] = 0;
                dataRow["tien_nt"] = 0;
                dataRow["gia2"] = 0;
                dataRow["tien2"] = 0;
                dataRow["gia"] = 0;
                dataRow["tien"] = 0;
                dataRow["ck"] = 0;
                dataRow["ton13"] = 0;
                FreeCodeFieldLib.CarryFreeCodeFields(StartupBase.SasObj, StartUpTrans.Ma_ct, StartUpTrans.DsTrans.Tables[1].DefaultView, dataRow, 1);
                StartUpTrans.DsTrans.Tables[1].Rows.Add(dataRow);
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private bool GrdCt_AddNewRecord(object sender, EditModeEndedEventArgs e)
        {
            this.NewRowCt();
            return true;
        }

        private void GrdCt_RecordDelete(object sender, RecordsDeletedEventArgs e)
        {
            this.txtMa_thue.IsFocus = true;
        }

        private void GrdCt_KeyUp(object sender, KeyEventArgs e)
        {
            if (!FrmSOCTPNF.IsInEditMode.Value)
                return;
            switch (e.Key)
            {
                case Key.F4:
                    if (!(this.GrdCt.ActiveRecord is DataRecord activeRecord) || activeRecord.Cells["ma_vt"].Value == null || activeRecord.Cells["ma_vt"].Value.ToString() == "")
                        break;
                    switch (Keyboard.Modifiers)
                    {
                        case ModifierKeys.None:
                            this.NewRowCt();
                            this.GrdCt.ActiveRecord = this.GrdCt.Records[this.GrdCt.Records.Count - 1];
                            this.GrdCt.ActiveCell = (this.GrdCt.ActiveRecord as DataRecord).Cells["ma_vt"];
                            break;
                        case ModifierKeys.Control:
                            this.InsertRecord((Action)(() => this.NewRowCt()), this.GrdCt, "ma_vt");
                            break;
                    }
                    break;
                case Key.F5:
                    if (this.GrdCt.ActiveRecord != null)
                    {
                        this.GrdCt.ExecuteCommand(DataPresenterCommands.EndEditModeAndAcceptChanges);
                        CellValuePresenter cellValuePresenter = CellValuePresenter.FromCell((this.GrdCt.ActiveRecord as DataRecord).Cells["ma_vt"]);
                        if (cellValuePresenter != null && cellValuePresenter.Editor is ControlHostEditor editor)
                        {
                            AutoCompleteTextBox autoCompleteControl = ControlFunction.GetAutoCompleteControl(editor);
                            if (string.IsNullOrEmpty(autoCompleteControl.Text.Trim()))
                            {
                                int num1 = (int)ExMessageBox.Show(1510, StartupBase.SasObj, "Chưa nhập mã vật tư!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            }
                            else if (autoCompleteControl != null)
                            {
                                if (autoCompleteControl.CheckLostFocus())
                                {
                                    string ma_vt = (this.GrdCt.ActiveRecord as DataRecord).Cells["ma_vt"].Value.ToString();
                                    string ten_vt = !StartUpTrans.M_LAN.Equals("V") ? (this.GrdCt.ActiveRecord as DataRecord).Cells["ten_vt2"].Value.ToString() : (this.GrdCt.ActiveRecord as DataRecord).Cells["ten_vt"].Value.ToString();
                                    string ma_kho = (this.GrdCt.ActiveRecord as DataRecord).Cells["ma_kho_i"].Value.ToString();
                                    string ma_kh = this.txtMa_kh.Text.ToString().Trim();
                                    string ngay_ct = string.IsNullOrEmpty(this.txtNgay_ct.Text.ToString()) ? "" : string.Format("{0:yyyyMMdd}", (object)(DateTime)this.txtNgay_ct.Value);
                                    DataTable soctpnfPn = StartUp.GetSOCTPNF_PN(ma_vt, ma_kho, ma_kh, ngay_ct);
                                    if (soctpnfPn.Rows.Count > 0)
                                    {
                                        FrmSOCTPNF_PN frmSoctpnfPn = new FrmSOCTPNF_PN(soctpnfPn, ten_vt);
                                        frmSoctpnfPn.ShowDialog();
                                        int index = this.GrdCt.ActiveRecord.Index;
                                        if (index >= 0 && index <= this.GrdCt.Records.Count - 1)
                                        {
                                            DataRowView drvFrmSoctpnfPn = frmSoctpnfPn.drvFrmSOCTPNF_PN;
                                            Decimal nValue = this.txtTy_gia.nValue;
                                            if (drvFrmSoctpnfPn != null)
                                            {
                                                string text = this.cbMa_nt.Text;
                                                string str = drvFrmSoctpnfPn["ma_nt"].ToString();
                                                if (text.Equals(str))
                                                {
                                                    if (text.Equals(StartUpTrans.M_ma_nt0))
                                                    {
                                                        (this.GrdCt.DataSource as DataView)[index]["gia_nt2"] = drvFrmSoctpnfPn["gia2"];
                                                        (this.GrdCt.DataSource as DataView)[index]["gia_nt"] = drvFrmSoctpnfPn["gia"];
                                                        (this.GrdCt.DataSource as DataView)[index]["gia2"] = drvFrmSoctpnfPn["gia2"];
                                                        (this.GrdCt.DataSource as DataView)[index]["gia"] = drvFrmSoctpnfPn["gia"];
                                                    }
                                                    else
                                                    {
                                                        (this.GrdCt.DataSource as DataView)[index]["gia_nt2"] = drvFrmSoctpnfPn["gia_nt2"];
                                                        (this.GrdCt.DataSource as DataView)[index]["gia_nt"] = drvFrmSoctpnfPn["gia_nt"];
                                                        (this.GrdCt.DataSource as DataView)[index]["gia2"] = (object)SysFunc.Round(Convert.ToDecimal(drvFrmSoctpnfPn["gia_nt2"].ToString()) * nValue, StartUpTrans.M_ROUND_GIA);
                                                        (this.GrdCt.DataSource as DataView)[index]["gia"] = (object)SysFunc.Round(Convert.ToDecimal(drvFrmSoctpnfPn["gia_nt"].ToString()) * nValue, StartUpTrans.M_ROUND_GIA);
                                                    }
                                                }
                                                else if (text.Equals(StartUpTrans.M_ma_nt0))
                                                {
                                                    (this.GrdCt.DataSource as DataView)[index]["gia_nt2"] = drvFrmSoctpnfPn["gia2"];
                                                    (this.GrdCt.DataSource as DataView)[index]["gia_nt"] = drvFrmSoctpnfPn["gia"];
                                                    (this.GrdCt.DataSource as DataView)[index]["gia2"] = drvFrmSoctpnfPn["gia2"];
                                                    (this.GrdCt.DataSource as DataView)[index]["gia"] = drvFrmSoctpnfPn["gia"];
                                                }
                                                else
                                                {
                                                    (this.GrdCt.DataSource as DataView)[index]["gia_nt2"] = (object)SysFunc.Round(Convert.ToDecimal(drvFrmSoctpnfPn["gia2"]) / this.txtTy_gia.nValue, StartUpTrans.M_ROUND_GIA_NT);
                                                    (this.GrdCt.DataSource as DataView)[index]["gia2"] = drvFrmSoctpnfPn["gia2"];
                                                    (this.GrdCt.DataSource as DataView)[index]["gia_nt"] = (object)SysFunc.Round(Convert.ToDecimal(drvFrmSoctpnfPn["gia"]) / this.txtTy_gia.nValue, StartUpTrans.M_ROUND_GIA_NT);
                                                    (this.GrdCt.DataSource as DataView)[index]["gia"] = drvFrmSoctpnfPn["gia"];
                                                }
                                              (this.GrdCt.DataSource as DataView)[index]["stt_rec_px"] = drvFrmSoctpnfPn["stt_rec"];
                                                (this.GrdCt.DataSource as DataView)[index]["stt_rec0px"] = drvFrmSoctpnfPn["stt_rec0"];
                                                Decimal num2 = new Decimal(0);
                                                Decimal num3 = new Decimal(0);
                                                Decimal num4 = new Decimal(0);
                                                Decimal num5 = new Decimal(0);
                                                Decimal num6 = new Decimal(0);
                                                Decimal num7 = new Decimal(0);
                                                Decimal num8 = new Decimal(0);
                                                Decimal num9 = this.ParseDecimal((object)(this.GrdCt.DataSource as DataView)[index]["gia_nt2"].ToString(), new Decimal(0));
                                                Decimal num10 = this.ParseDecimal((object)(this.GrdCt.DataSource as DataView)[index]["gia_nt"].ToString(), new Decimal(0));
                                                num4 = this.ParseDecimal((object)(this.GrdCt.DataSource as DataView)[index]["gia2"].ToString(), new Decimal(0));
                                                num5 = this.ParseDecimal((object)(this.GrdCt.DataSource as DataView)[index]["gia"].ToString(), new Decimal(0));
                                                Decimal num11 = this.ParseDecimal((object)(this.GrdCt.DataSource as DataView)[index]["so_luong"].ToString(), new Decimal(0));
                                                int num12;
                                                if (num9 * num11 != new Decimal(0))
                                                {
                                                    bool? isChecked = this.ChkSuaTien.IsChecked;
                                                    num12 = (isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) == 0 ? 1 : 0;
                                                }
                                                else
                                                    num12 = 1;
                                                if (num12 == 0)
                                                {
                                                    num6 = SysFunc.Round(num9 * num11, StartUpTrans.M_ROUND_NT);
                                                    (this.GrdCt.DataSource as DataView)[index]["tien_nt2"] = (object)num6;
                                                }
                                                int num13;
                                                if (num10 * num11 != new Decimal(0))
                                                {
                                                    bool? isChecked = this.ChkSuaTien.IsChecked;
                                                    num13 = (isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) == 0 ? 1 : 0;
                                                }
                                                else
                                                    num13 = 1;
                                                if (num13 == 0)
                                                {
                                                    num7 = SysFunc.Round(num10 * num11, StartUpTrans.M_ROUND_NT);
                                                    (this.GrdCt.DataSource as DataView)[index]["tien_nt"] = (object)num7;
                                                }
                                                int num14;
                                                if (num6 * nValue != new Decimal(0))
                                                {
                                                    bool? isChecked = this.ChkSuaTien.IsChecked;
                                                    num14 = (isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) == 0 ? 1 : 0;
                                                }
                                                else
                                                    num14 = 1;
                                                if (num14 == 0)
                                                    (this.GrdCt.DataSource as DataView)[index]["tien2"] = (object)SysFunc.Round(num6 * nValue, StartUpTrans.M_ROUND);
                                                int num15;
                                                if (num7 * nValue != new Decimal(0))
                                                {
                                                    bool? isChecked = this.ChkSuaTien.IsChecked;
                                                    num15 = (isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) == 0 ? 1 : 0;
                                                }
                                                else
                                                    num15 = 1;
                                                if (num15 == 0)
                                                    (this.GrdCt.DataSource as DataView)[index]["tien"] = (object)SysFunc.Round(num7 * nValue, StartUpTrans.M_ROUND);
                                                this.Sum_ALL();
                                            }
                                        }
                                    }
                                    else
                                    {
                                        int num16 = (int)ExMessageBox.Show(1515, StartupBase.SasObj, "Không có hóa đơn cho vật tư này!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                    }
                                }
                                else
                                {
                                    int num17 = (int)ExMessageBox.Show(1520, StartupBase.SasObj, "Không có hóa đơn cho vật tư này!", "SASERP 20 .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                }
                            }
                        }
                        break;
                    }
                    break;
                case Key.F8:
                    if (ExMessageBox.Show(1525, StartupBase.SasObj, "Có xóa dòng ghi hiện thời không?", "SASERP 20 .NET", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) != MessageBoxResult.No)
                    {
                        DataRecord dataRecord = this.GrdCt.ActiveRecord as DataRecord;
                        if(dataRecord != null)
                        {
                            int num18 = 0;
                            Cell activeCell = this.GrdCt.ActiveCell;
                            if (dataRecord.Index == 0)
                            {
                                if (this.GrdCt.Records.Count == 1)
                                {
                                    this.GrdCt_AddNewRecord(null, null);
                                }
                            }
                            else if (dataRecord.Index == this.GrdCt.Records.Count - 1)
                            {
                                num18 = dataRecord.Index - 1;
                            }
                            int num19 = this.GrdCt.ActiveCell == null ? 0 : this.GrdCt.ActiveCell.Field.Index;
                            this.GrdCt.ExecuteCommand(DataPresenterCommands.EndEditModeAndDiscardChanges);
                            if (num19 >= 0)
                            {
                                StartUpTrans.DsTrans.Tables[1].Rows.Remove(StartUpTrans.DsTrans.Tables[1].DefaultView[dataRecord.Index].Row);
                                StartUpTrans.DsTrans.Tables[1].AcceptChanges();
                                if (this.GrdCt.Records.Count > 0)
                                    this.GrdCt.ActiveRecord = this.GrdCt.Records[num18 > this.GrdCt.Records.Count - 1 ? this.GrdCt.Records.Count - 1 : num18];
                                this.Sum_ALL();
                            }
                        }
                    }
                    break;
            }
        }

        private void GrdCt_KeyDown(object sender, KeyEventArgs e)
        {
            if (!FrmSOCTPNF.IsInEditMode.Value || (!Keyboard.IsKeyDown(Key.N) || !Keyboard.IsKeyDown(Key.LeftCtrl) && !Keyboard.IsKeyDown(Key.RightCtrl)))
                return;
            this.NewRowCt();
            this.GrdCt.ActiveRecord = this.GrdCt.Records[this.GrdCt.Records.Count - 1];
            this.GrdCt.ActiveCell = (this.GrdCt.ActiveRecord as DataRecord).Cells["ma_vt"];
        }

        private void GrdCt_EditModeStarted(object sender, EditModeStartedEventArgs e)
        {
        }

        private void GrdCt_EditModeStarting(object sender, EditModeStartingEventArgs e)
        {
            try
            {
                if (!FrmSOCTPNF.IsInEditMode.Value || (this.GrdCt.ActiveCell == null || StartUpTrans.DsTrans.Tables[1].GetChanges(DataRowState.Deleted) != null))
                    return;
                switch (e.Cell.Field.Name)
                {
                    case "tk_gv":
                        AutoCompleteTextBox autoCompleteControl1 = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(e.Cell.Record.Cells["ma_vt"]).Editor as ControlHostEditor);
                        if (autoCompleteControl1 != null)
                        {
                            autoCompleteControl1.SearchInit();
                            if (autoCompleteControl1.RowResult != null)
                            {
                                AutoCompleteTextBox autoCompleteControl2 = ControlFunction.GetAutoCompleteControl(e.Editor as ControlHostEditor);
                                if (autoCompleteControl2 != null)
                                {
                                    int num = autoCompleteControl1.RowResult["vt_ton_kho"].ToString().Equals("0") ? 0 : (autoCompleteControl1.RowResult["tk_gv"] == DBNull.Value || string.IsNullOrEmpty(autoCompleteControl1.RowResult["tk_gv"].ToString().Trim()) ? 1 : (StartUp.IsTkMe(autoCompleteControl1.RowResult["tk_gv"].ToString().Trim()) ? 1 : 0));
                                    autoCompleteControl2.IsReadOnly = num == 0;
                                }
                            }
                            break;
                        }
                        break;
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }



        public static DataRow GetGiaVonByMaLo(string ma_vt, string maLo)
        {
            string query = "EXEC dbo.GetGiaVonByMaLo @Ma_vt, @MaLo";
            SqlCommand sqlCommand = new SqlCommand(query);
            sqlCommand.Parameters.Add("@Ma_vt", SqlDbType.NVarChar, 50).Value = ma_vt;
            sqlCommand.Parameters.Add("@MaLo", SqlDbType.NVarChar, 50).Value = maLo;

            DataSet dataSet = StartupBase.SasObj.ExcuteReader(sqlCommand);
            if (dataSet.Tables.Count > 0 && dataSet.Tables[0].Rows.Count > 0)
            {
                return dataSet.Tables[0].Rows[0];
            }
            return null;
        }

        private void GrdCt_EditModeEnded(object sender, EditModeEndedEventArgs e)
        {
            try
            {
                if (!FrmSOCTPNF.IsInEditMode.Value || (this.GrdCt.ActiveCell == null || StartUpTrans.DsTrans.Tables[1].GetChanges(DataRowState.Deleted) != null))
                    return;
                Decimal result1;
                Decimal result2;
                Decimal result3;
                switch (e.Cell.Field.Name)
                {
                    case "ma_vt":
                        if (e.Editor.Value == null)
                            break;
                        AutoCompleteTextBox autoCompleteControl1 = ControlFunction.GetAutoCompleteControl(e.Editor as ControlHostEditor);
                        DataRowView dataItem1 = e.Cell.Record.DataItem as DataRowView;
                        CellCollection cells = e.Cell.Record.Cells;
                        if (autoCompleteControl1.RowResult != null)
                        {
                            e.Cell.Record.Cells["ten_vt"].Value = autoCompleteControl1.RowResult["ten_vt"];
                            e.Cell.Record.Cells["ten_vt2"].Value = autoCompleteControl1.RowResult["ten_vt2"];
                            e.Cell.Record.Cells["dvt"].Value = autoCompleteControl1.RowResult["dvt"];
                            e.Cell.Record.Cells["vt_ton_kho"].Value = autoCompleteControl1.RowResult["vt_ton_kho"];
                            (e.Cell.Record.DataItem as DataRowView)["vt_ton_kho"] = autoCompleteControl1.RowResult["vt_ton_kho"];
                            e.Cell.Record.Cells["tk_vt"].Value = autoCompleteControl1.RowResult["tk_vt"];
                            AutoCompleteTextBox autoCompleteControl2 = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(e.Cell.Record.Cells["ma_kho_i"]).Editor as ControlHostEditor);
                            if (autoCompleteControl2 != null)
                            {
                                autoCompleteControl2.SearchInit();
                                if (autoCompleteControl2.RowResult == null)
                                {

                                }    
                            }
                          (e.Cell.Record.DataItem as DataRowView)["sua_tk_vt"] = autoCompleteControl1.RowResult["sua_tk_vt"];
                            e.Cell.Record.Cells["gia_ton"].Value = autoCompleteControl1.RowResult["gia_ton"];
                            AutoCompleteTextBox autoCompleteControl3 = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(e.Cell.Record.Cells["tk_gv"]).Editor as ControlHostEditor);
                            if (autoCompleteControl1.RowResult["tk_gv"] != DBNull.Value && !string.IsNullOrEmpty(autoCompleteControl1.RowResult["tk_gv"].ToString().Trim()))
                            {
                                if (e.Cell.Record.Cells["km_ck"].Value == (object)"1")
                                {
                                    if (autoCompleteControl1.RowResult["tk_km"] != DBNull.Value && !string.IsNullOrEmpty(autoCompleteControl1.RowResult["tk_km"].ToString()) && string.IsNullOrEmpty(e.Cell.Record.Cells["tk_km_i"].Value.ToString().Trim()))
                                        e.Cell.Record.Cells["tk_km_i"].Value = autoCompleteControl1.RowResult["tk_km"];
                                    e.Cell.Record.Cells["tk_gv"].Value = e.Cell.Record.Cells["tk_km_i"].Value;
                                }
                                else
                                    e.Cell.Record.Cells["tk_gv"].Value = autoCompleteControl1.RowResult["tk_gv"];
                                if (autoCompleteControl3 != null)
                                    autoCompleteControl3.IsReadOnly = true;
                            }
                            else if (autoCompleteControl3 != null)
                                autoCompleteControl3.IsReadOnly = false;
                            if (autoCompleteControl1.RowResult["tk_tl"] != DBNull.Value && !string.IsNullOrEmpty(autoCompleteControl1.RowResult["tk_tl"].ToString().Trim()))
                                e.Cell.Record.Cells["tk_tl"].Value = autoCompleteControl1.RowResult["tk_tl"];
                            if (e.Cell.Record.Cells["km_ck"].Value == (object)"1" && (autoCompleteControl1.RowResult["tk_km"] != DBNull.Value && !string.IsNullOrEmpty(autoCompleteControl1.RowResult["tk_km"].ToString().Trim())))
                                e.Cell.Record.Cells["tk_km_i"].Value = autoCompleteControl1.RowResult["tk_km"];
                            if (autoCompleteControl1.RowResult["vt_ton_kho"].ToString().Equals("0") && autoCompleteControl3 != null)
                                autoCompleteControl3.IsReadOnly = true;
                            if (autoCompleteControl1.RowResult["tk_ck"] != DBNull.Value && !string.IsNullOrEmpty(autoCompleteControl1.RowResult["tk_ck"].ToString().Trim()))
                                e.Cell.Record.Cells["tk_ck"].Value = autoCompleteControl1.RowResult["tk_ck"];
                            if (autoCompleteControl1.RowResult["vt_ton_kho"].ToString().Equals("0"))
                            {
                                e.Cell.Record.Cells["so_luong"].Value = (object)0;
                                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_so_luong"] = (object)this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].Compute("sum(so_luong)", StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter), new Decimal(0));
                                e.Cell.Record.Cells["gia_nt2"].Value = (object)0;
                                e.Cell.Record.Cells["gia_nt"].Value = (object)0;
                                e.Cell.Record.Cells["gia2"].Value = (object)0;
                                e.Cell.Record.Cells["gia"].Value = (object)0;
                            }
                            if (this.ParseInt(autoCompleteControl1.RowResult["vt_ton_kho"], 0) == 1)
                            {
                                if (!string.IsNullOrEmpty(e.Cell.Record.Cells["ma_vt"].Value.ToString()) && !string.IsNullOrEmpty(e.Cell.Record.Cells["ma_kho_i"].Value.ToString()))
                                {
                                    if (StartUp.M_QL_LO_CK.ToString().Trim() != "1")
                                    {
                                        e.Cell.Record.Cells["ton13"].Value = InFuncLib.GetTon13(StartupBase.SasObj, e.Cell.Record.Cells["ma_kho_i"].Value.ToString(), e.Cell.Record.Cells["ma_vt"].Value.ToString(), (e.Cell.Record.DataItem as DataRowView)["ma_vv_i"].ToString());
                                    }
                                    else
                                    {
                                        e.Cell.Record.Cells["ton13"].Value = InFuncLib.GetTon13Lo(StartupBase.SasObj, e.Cell.Record.Cells["ma_kho_i"].Value.ToString(), e.Cell.Record.Cells["ma_vt"].Value.ToString(), (e.Cell.Record.DataItem as DataRowView)["ma_vv_i"].ToString(), e.Cell.Record.Cells["ma_lo"].Value.ToString());
                                    }
                                }
                                else
                                    e.Cell.Record.Cells["ton13"].Value = (object)DBNull.Value;
                            }
                            else
                                e.Cell.Record.Cells["ton13"].Value = (object)DBNull.Value;


                            if (string.IsNullOrEmpty(cells["dvt1"].Value.ToString()))
                            {
                                cells["dvt1"].Value = cells["dvt"].Value;
                                AutoCompleteTextBox autoCompleteControlmavtdvt1 = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(e.Cell.Record.Cells["dvt1"]).Editor as ControlHostEditor);
                                if (autoCompleteControlmavtdvt1 != null)
                                {
                                    autoCompleteControlmavtdvt1.SearchInit();
                                    if (autoCompleteControlmavtdvt1.RowResult != null && (autoCompleteControlmavtdvt1.RowResult["hs_qd"] != DBNull.Value))
                                    {
                                        dataItem1["he_so1"] = (decimal)autoCompleteControlmavtdvt1.RowResult["hs_qd"];
                                    }
                                    else
                                    {
                                        dataItem1["he_so1"] = (decimal)0;
                                    }
                                }
                            }
                            else
                            {
                                AutoCompleteTextBox autoCompleteControlmavtdvt1 = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(e.Cell.Record.Cells["dvt1"]).Editor as ControlHostEditor);
                                if (autoCompleteControlmavtdvt1 != null)
                                {
                                    autoCompleteControlmavtdvt1.SearchInit();
                                    if (autoCompleteControlmavtdvt1.RowResult == null)
                                    {
                                        cells["dvt1"].Value = cells["dvt"].Value;
                                        autoCompleteControlmavtdvt1.SearchInit();
                                        if (autoCompleteControlmavtdvt1.RowResult != null && (autoCompleteControlmavtdvt1.RowResult["hs_qd"] != DBNull.Value))
                                        {
                                            dataItem1["he_so1"] = (decimal)autoCompleteControlmavtdvt1.RowResult["hs_qd"];
                                        }
                                        else
                                        {
                                            dataItem1["he_so1"] = (decimal)0;
                                        }
                                    }
                                    else
                                    {
                                        if ((autoCompleteControlmavtdvt1.RowResult["hs_qd"] != DBNull.Value))
                                            dataItem1["he_so1"] = (decimal)autoCompleteControlmavtdvt1.RowResult["hs_qd"];
                                        else
                                            dataItem1["he_so1"] = (decimal)0;
                                    }
                                }
                            }
                            break;
                        }
                        break;
                    case "dvt1":
                        if (e.Editor.Value == null)
                            break;
                        AutoCompleteTextBox autoCompleteControlDvt1 = ControlFunction.GetAutoCompleteControl(e.Editor as ControlHostEditor);
                        DataRowView dataItemDvt1 = e.Cell.Record.DataItem as DataRowView;
                        if (autoCompleteControlDvt1.IsDataChanged)
                        {
                            if (autoCompleteControlDvt1 != null)
                            {
                                autoCompleteControlDvt1.SearchInit();
                                if (autoCompleteControlDvt1.RowResult != null && (autoCompleteControlDvt1.RowResult["hs_qd"] != DBNull.Value))
                                {
                                    dataItemDvt1["he_so1"] = (decimal)autoCompleteControlDvt1.RowResult["hs_qd"];
                                }
                                else
                                {
                                    dataItemDvt1["he_so1"] = (decimal)0;
                                }
                            }
                            break;
                        }
                        break;
                    case "ma_kho_i":
                        if (e.Editor.Value == null)
                            break;
                        AutoCompleteTextBox autoCompleteControl4 = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(e.Cell.Record.Cells["ma_vt"]).Editor as ControlHostEditor);
                        if (autoCompleteControl4 != null)
                        {
                            autoCompleteControl4.SearchInit();
                            if (autoCompleteControl4.RowResult != null && autoCompleteControl4.RowResult["sua_tk_vt"].ToString().Equals("0"))
                                e.Cell.Record.Cells["tk_vt"].Value = autoCompleteControl4.RowResult["tk_vt"];

                            if (this.ParseInt(autoCompleteControl4.RowResult["vt_ton_kho"], 0) == 1)
                            {
                                if (!string.IsNullOrEmpty(e.Cell.Record.Cells["ma_vt"].Value.ToString()) && !string.IsNullOrEmpty(e.Cell.Record.Cells["ma_kho_i"].Value.ToString()))
                                {
                                    if (StartUp.M_QL_LO_CK.ToString().Trim() != "1")
                                    {
                                        e.Cell.Record.Cells["ton13"].Value = InFuncLib.GetTon13(StartupBase.SasObj, e.Cell.Record.Cells["ma_kho_i"].Value.ToString(), e.Cell.Record.Cells["ma_vt"].Value.ToString(), (e.Cell.Record.DataItem as DataRowView)["ma_vv_i"].ToString());
                                    }
                                    else
                                    {
                                        e.Cell.Record.Cells["ton13"].Value = InFuncLib.GetTon13Lo(StartupBase.SasObj, e.Cell.Record.Cells["ma_kho_i"].Value.ToString(), e.Cell.Record.Cells["ma_vt"].Value.ToString(), (e.Cell.Record.DataItem as DataRowView)["ma_vv_i"].ToString(), e.Cell.Record.Cells["ma_lo"].Value.ToString());
                                    }
                                }
                                else
                                    e.Cell.Record.Cells["ton13"].Value = (object)DBNull.Value;
                            }
                            else
                                e.Cell.Record.Cells["ton13"].Value = (object)DBNull.Value;
                        }
                        AutoCompleteTextBox autoCompleteControl5 = ControlFunction.GetAutoCompleteControl(e.Editor as ControlHostEditor);
                        if (autoCompleteControl5 != null)
                        {
                            autoCompleteControl5.SearchInit();
                            if (autoCompleteControl5.RowResult != null && (autoCompleteControl5.RowResult["tk_dl"] != DBNull.Value && !string.IsNullOrEmpty(autoCompleteControl5.RowResult["tk_dl"].ToString().Trim())))
                                e.Cell.Record.Cells["tk_vt"].Value = autoCompleteControl5.RowResult["tk_dl"];
                        }
                        break;
                    case "ma_lo":
                        if (e.Editor.Value == null)
                            break;
                        AutoCompleteTextBox autoCompleteControlLo = ControlFunction.GetAutoCompleteControl(e.Editor as ControlHostEditor);
                        if (autoCompleteControlLo != null)
                        {
                            autoCompleteControlLo.SearchInit();
                            if (autoCompleteControlLo.RowResult != null)
                            {
                                e.Cell.Record.Cells["ngay_hh"].Value = autoCompleteControlLo.RowResult["ngay_hh"] != DBNull.Value ? autoCompleteControlLo.RowResult["ngay_hh"] : (object)DBNull.Value;
                            }
                            else
                            {
                                e.Cell.Record.Cells["ngay_hh"].Value = (object)DBNull.Value;
                            }
                        }
                        AutoCompleteTextBox autoCompleteControVT = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(e.Cell.Record.Cells["ma_vt"]).Editor as ControlHostEditor);
                        if(autoCompleteControVT != null)
                        {
                            autoCompleteControVT.SearchInit();
                            if (autoCompleteControVT.RowResult != null)
                            {
                                if (this.ParseInt(autoCompleteControVT.RowResult["vt_ton_kho"], 0) == 1)
                                {
                                    if (!string.IsNullOrEmpty(e.Cell.Record.Cells["ma_vt"].Value.ToString()) && !string.IsNullOrEmpty(e.Cell.Record.Cells["ma_kho_i"].Value.ToString()))
                                    {
                                        if (StartUp.M_QL_LO_CK.ToString().Trim() != "1")
                                        {
                                            e.Cell.Record.Cells["ton13"].Value = InFuncLib.GetTon13(StartupBase.SasObj, e.Cell.Record.Cells["ma_kho_i"].Value.ToString(), e.Cell.Record.Cells["ma_vt"].Value.ToString(), (e.Cell.Record.DataItem as DataRowView)["ma_vv_i"].ToString());
                                        }
                                        else
                                        {
                                            e.Cell.Record.Cells["ton13"].Value = InFuncLib.GetTon13Lo(StartupBase.SasObj, e.Cell.Record.Cells["ma_kho_i"].Value.ToString(), e.Cell.Record.Cells["ma_vt"].Value.ToString(), (e.Cell.Record.DataItem as DataRowView)["ma_vv_i"].ToString(), e.Cell.Record.Cells["ma_lo"].Value.ToString());
                                        }
                                    }
                                    else
                                        e.Cell.Record.Cells["ton13"].Value = (object)DBNull.Value;
                                }
                                else
                                    e.Cell.Record.Cells["ton13"].Value = (object)DBNull.Value;
                                if (this.txtNgay_ct.dValue != new DateTime())
                                {
                                    DataRow dataRow = FrmSOCTPNF.GetGiaVonByMaLo(e.Cell.Record.Cells["ma_vt"].Value.ToString(), e.Editor.Value.ToString());
                                    if (dataRow != null)
                                    {
                                        e.Cell.Record.Cells["gia_nt"].Value = !this.C_Ma_nt.Text.Trim().Equals(StartUpTrans.M_ma_nt0.Trim()) ? dataRow["gia_nhap"] : dataRow["gia_nhap"];
                                        e.Cell.Record.Cells["gia"].Value = dataRow["gia_nhap"];
                                    }
                                }
                                break;
                            }
                        }    
                        break;
                    case "so_luong":
                        try
                        {
                            if (e.Editor.Value == DBNull.Value)
                                e.Cell.Record.Cells["so_luong"].Value = (object)0;
                            Decimal nValue1 = (e.Editor as NumericTextBox).nValue;
                            if (int.Parse(e.Cell.Record.Cells["gia_ton"].Value.ToString()) == 3 && nValue1 == new Decimal(0))
                            {
                                int num = (int)ExMessageBox.Show(1530, StartupBase.SasObj, "Vật tư tính tồn kho theo phương pháp NTXT không được nhập số lượng = 0!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdCt.ActiveCell = e.Cell.Record.Cells["so_luong"]));
                                break;
                            }
                            if (e.Cell.IsDataChanged)
                            {
                                Decimal result4;
                                Decimal.TryParse(e.Cell.Record.Cells["gia_nt"].Value.ToString(), out result4);
                                Decimal result5;
                                Decimal.TryParse(e.Cell.Record.Cells["gia_nt2"].Value.ToString(), out result5);
                                Decimal.TryParse(e.Cell.Record.Cells["gia"].Value.ToString(), out Decimal _);
                                Decimal result6;
                                Decimal.TryParse(e.Cell.Record.Cells["gia2"].Value.ToString(), out result6);
                                Decimal result7;
                                Decimal.TryParse(e.Cell.Record.Cells["tien_nt"].Value.ToString(), out result7);
                                Decimal.TryParse(e.Cell.Record.Cells["tien_nt2"].Value.ToString(), out Decimal _);
                                Decimal.TryParse(e.Cell.Record.Cells["tien2"].Value.ToString(), out result1);
                                Decimal nValue2 = this.txtTy_gia.nValue;
                                if (nValue1 == new Decimal(0))
                                {
                                    e.Cell.Record.Cells["gia_nt"].Value = (object)0;
                                    e.Cell.Record.Cells["gia_nt2"].Value = (object)0;
                                    e.Cell.Record.Cells["gia"].Value = (object)0;
                                    e.Cell.Record.Cells["gia2"].Value = (object)0;
                                }
                                if (nValue1 * result5 != new Decimal(0))
                                    e.Cell.Record.Cells["tien_nt2"].Value = (object)SysFunc.Round(nValue1 * result5, StartUpTrans.M_ROUND_NT);
                                if (nValue1 * result6 != new Decimal(0))
                                    e.Cell.Record.Cells["tien2"].Value = (object)SysFunc.Round(nValue1 * result6, StartUpTrans.M_ROUND);
                                if (nValue1 * result4 != new Decimal(0))
                                {
                                    result7 = SysFunc.Round(nValue1 * result4, StartUpTrans.M_ROUND_NT);
                                    e.Cell.Record.Cells["tien_nt"].Value = (object)result7;
                                }
                                if (result7 * nValue2 != new Decimal(0))
                                    e.Cell.Record.Cells["tien"].Value = (object)SysFunc.Round(result7 * nValue2, StartUpTrans.M_ROUND);
                                if (this.cbMa_nt.Text == StartUpTrans.M_ma_nt0)
                                {
                                    e.Cell.Record.Cells["tien2"].Value = e.Cell.Record.Cells["tien_nt2"].Value;
                                    e.Cell.Record.Cells["tien"].Value = e.Cell.Record.Cells["tien_nt"].Value;
                                }
                            }
                            this.Sum_ALL();
                            break;
                        }
                        catch (Exception ex)
                        {
                            ErrorLog.CatchMessage(ex);
                            break;
                        }
                    case "gia_nt":
                        if (e.Editor.Value == DBNull.Value)
                            e.Cell.Record.Cells["gia_nt"].Value = (object)0;
                        if (e.Cell.IsDataChanged)
                        {
                            Decimal nValue1 = (e.Editor as NumericTextBox).nValue;
                            Decimal result4;
                            Decimal.TryParse(e.Cell.Record.Cells["so_luong"].Value.ToString(), out result4);
                            Decimal result5;
                            Decimal.TryParse(e.Cell.Record.Cells["gia"].Value.ToString(), out result5);
                            Decimal.TryParse(e.Cell.Record.Cells["tien"].Value.ToString(), out result2);
                            Decimal result6;
                            Decimal.TryParse(e.Cell.Record.Cells["tien_nt"].Value.ToString(), out result6);
                            Decimal nValue2 = this.txtTy_gia.nValue;
                            if (result4 * nValue1 != new Decimal(0))
                            {
                                result6 = SysFunc.Round(result4 * nValue1, StartUpTrans.M_ROUND_NT);
                                e.Cell.Record.Cells["tien_nt"].Value = (object)result6;
                            }
                            if (nValue2 * nValue1 != new Decimal(0))
                            {
                                result5 = SysFunc.Round(nValue2 * nValue1, StartUpTrans.M_ROUND_GIA);
                                e.Cell.Record.Cells["gia"].Value = (object)result5;
                            }
                            if (result4 * result5 != new Decimal(0))
                            {
                                Decimal num = SysFunc.Round(result4 * result5, StartUpTrans.M_ROUND);
                                e.Cell.Record.Cells["tien"].Value = (object)num;
                            }
                            if (this.cbMa_nt.Text == StartUpTrans.M_ma_nt0)
                            {
                                e.Cell.Record.Cells["gia"].Value = (object)SysFunc.Round(nValue1, StartUpTrans.M_ROUND_GIA);
                                e.Cell.Record.Cells["tien"].Value = (object)SysFunc.Round(result6, StartUpTrans.M_ROUND_NT);
                            }
                        }
                        this.Sum_ALL();
                        break;
                    case "tien_nt":
                        if (e.Editor.Value == DBNull.Value)
                            e.Cell.Record.Cells["tien_nt"].Value = (object)0;
                        if (e.Cell.IsDataChanged)
                        {
                            Decimal nValue1 = (e.Editor as NumericTextBox).nValue;
                            Decimal.TryParse(e.Cell.Record.Cells["tien"].Value.ToString(), out result2);
                            Decimal nValue2 = this.txtTy_gia.nValue;
                            if (nValue1 * nValue2 != new Decimal(0))
                                e.Cell.Record.Cells["tien"].Value = (object)SysFunc.Round(nValue1 * nValue2, StartUpTrans.M_ROUND);
                            if (this.cbMa_nt.Text == StartUpTrans.M_ma_nt0)
                                e.Cell.Record.Cells["tien"].Value = (object)SysFunc.Round(nValue1, StartUpTrans.M_ROUND_NT);
                        }
                        this.Sum_ALL();
                        break;
                    case "gia_nt2":
                        if (e.Editor.Value == DBNull.Value)
                            e.Cell.Record.Cells["gia_nt2"].Value = (object)0;
                        if (e.Cell.IsDataChanged)
                        {
                            Decimal nValue1 = (e.Editor as NumericTextBox).nValue;
                            Decimal result4;
                            Decimal.TryParse(e.Cell.Record.Cells["so_luong"].Value.ToString(), out result4);
                            Decimal result5;
                            Decimal.TryParse(e.Cell.Record.Cells["gia2"].Value.ToString(), out result5);
                            Decimal result6;
                            Decimal.TryParse(e.Cell.Record.Cells["tien_nt2"].Value.ToString(), out result6);
                            Decimal.TryParse(e.Cell.Record.Cells["tien2"].Value.ToString(), out result1);
                            Decimal nValue2 = this.txtTy_gia.nValue;
                            if (result4 * nValue1 != new Decimal(0))
                            {
                                bool? isChecked = this.ChkSuaTien.IsChecked;
                                if ((!isChecked.GetValueOrDefault() ? 1 : (!isChecked.HasValue ? 1 : 0)) != 0)
                                {
                                    result6 = SysFunc.Round(result4 * nValue1, StartUpTrans.M_ROUND_NT);
                                    e.Cell.Record.Cells["tien_nt2"].Value = (object)result6;
                                }
                            }
                            if (nValue2 * nValue1 != new Decimal(0))
                            {
                                result5 = SysFunc.Round(nValue2 * nValue1, StartUpTrans.M_ROUND_GIA);
                                e.Cell.Record.Cells["gia2"].Value = (object)result5;
                            }
                            if (result4 * result5 != new Decimal(0))
                            {
                                Decimal num = SysFunc.Round(result4 * result5, StartUpTrans.M_ROUND);
                                e.Cell.Record.Cells["tien2"].Value = (object)num;
                            }
                            if (this.cbMa_nt.Text == StartUpTrans.M_ma_nt0)
                            {
                                e.Cell.Record.Cells["gia2"].Value = (object)SysFunc.Round(nValue1, StartUpTrans.M_ROUND_GIA);
                                e.Cell.Record.Cells["tien2"].Value = (object)SysFunc.Round(result6, StartUpTrans.M_ROUND);
                            }
                        }
                        this.Sum_ALL();
                        break;
                    case "tien_nt2":
                        if (e.Editor.Value == DBNull.Value)
                            e.Cell.Record.Cells["tien_nt2"].Value = (object)0;
                        if (e.Cell.IsDataChanged)
                        {
                            Decimal nValue1 = (e.Editor as NumericTextBox).nValue;
                            Decimal.TryParse(e.Cell.Record.Cells["tien2"].Value.ToString(), out result1);
                            Decimal nValue2 = this.txtTy_gia.nValue;
                            Decimal num1 = this.ParseDecimal(e.Cell.Record.Cells["so_luong"].Value, new Decimal(0));
                            Decimal num2 = this.ParseDecimal(e.Cell.Record.Cells["gia_nt2"].Value, new Decimal(0));
                            if (num2 == new Decimal(0))
                            {
                                if (num1 != new Decimal(0))
                                    num2 = SysFunc.Round(nValue1 / num1, StartUpTrans.M_ROUND_GIA);
                                e.Cell.Record.Cells["gia_nt2"].Value = (object)num2;
                                if (this.cbMa_nt.Text == StartUpTrans.M_ma_nt0)
                                    e.Cell.Record.Cells["gia2"].Value = e.Cell.Record.Cells["gia_nt2"].Value;
                            }
                            if (nValue1 * nValue2 != new Decimal(0))
                                e.Cell.Record.Cells["tien2"].Value = (object)SysFunc.Round(nValue1 * nValue2, StartUpTrans.M_ROUND);
                            if (this.cbMa_nt.Text == StartUpTrans.M_ma_nt0)
                                e.Cell.Record.Cells["tien2"].Value = (object)SysFunc.Round(nValue1, StartUpTrans.M_ROUND);
                        }
                        this.Sum_ALL();
                        break;
                    case "gia":
                        if (e.Editor.Value == DBNull.Value)
                            e.Cell.Record.Cells["gia"].Value = (object)0;
                        if (e.Cell.IsDataChanged)
                        {
                            Decimal nValue = (e.Editor as NumericTextBox).nValue;
                            Decimal result4;
                            Decimal.TryParse(e.Cell.Record.Cells["so_luong"].Value.ToString(), out result4);
                            Decimal.TryParse(e.Cell.Record.Cells["tien"].Value.ToString(), out result2);
                            if (nValue * result4 != new Decimal(0))
                                e.Cell.Record.Cells["tien"].Value = (object)SysFunc.Round(nValue * result4, StartUpTrans.M_ROUND);
                        }
                        this.Sum_ALL();
                        break;
                    case "tien":
                        if (e.Editor.Value == DBNull.Value)
                            e.Cell.Record.Cells["tien"].Value = (object)0;
                        this.Sum_ALL();
                        break;
                    case "gia2":
                        if (e.Editor.Value == DBNull.Value)
                            e.Cell.Record.Cells["gia2"].Value = (object)0;
                        if (e.Cell.IsDataChanged)
                        {
                            Decimal nValue = (e.Editor as NumericTextBox).nValue;
                            Decimal result4;
                            Decimal.TryParse(e.Cell.Record.Cells["so_luong"].Value.ToString(), out result4);
                            Decimal.TryParse(e.Cell.Record.Cells["tien2"].Value.ToString(), out result1);
                            if (nValue * result4 != new Decimal(0))
                                e.Cell.Record.Cells["tien2"].Value = (object)SysFunc.Round(nValue * result4, StartUpTrans.M_ROUND);
                        }
                        this.Sum_ALL();
                        break;
                    case "tien2":
                        if (e.Editor.Value == DBNull.Value)
                            e.Cell.Record.Cells["tien2"].Value = (object)0;
                        this.Sum_ALL();
                        break;
                    case "tl_ck":
                        if (e.Editor.Value == DBNull.Value)
                            e.Cell.Record.Cells["tl_ck"].Value = (object)0;
                        if (e.Cell.IsDataChanged)
                        {
                            Decimal nValue = (e.Editor as NumericTextBox).nValue;
                            Decimal.TryParse(e.Cell.Record.Cells["ck_nt"].Value.ToString(), out Decimal _);
                            Decimal result4;
                            Decimal.TryParse(e.Cell.Record.Cells["tien_nt2"].Value.ToString(), out result4);
                            Decimal.TryParse(e.Cell.Record.Cells["ck"].Value.ToString(), out result3);
                            Decimal result5;
                            Decimal.TryParse(e.Cell.Record.Cells["tien2"].Value.ToString(), out result5);
                            e.Cell.Record.Cells["ck_nt"].Value = (object)SysFunc.Round(result4 * nValue / new Decimal(100), StartUpTrans.M_ROUND_NT);
                            e.Cell.Record.Cells["ck"].Value = (object)SysFunc.Round(result5 * nValue / new Decimal(100), StartUpTrans.M_ROUND);
                            if (this.cbMa_nt.Text == StartUpTrans.M_ma_nt0)
                                e.Cell.Record.Cells["ck"].Value = e.Cell.Record.Cells["ck_nt"].Value;
                            if (nValue == new Decimal(0))
                                e.Cell.Record.Cells["tk_ck"].Value = (object)"";
                        }
                        this.Sum_ALL();
                        break;
                    case "ck_nt":
                        if (e.Editor.Value == DBNull.Value)
                            e.Cell.Record.Cells["ck_nt"].Value = (object)0;
                        if (e.Cell.IsDataChanged)
                        {
                            Decimal nValue1 = (e.Editor as NumericTextBox).nValue;
                            Decimal.TryParse(e.Cell.Record.Cells["ck"].Value.ToString(), out result3);
                            Decimal nValue2 = this.txtTy_gia.nValue;
                            if (nValue1 * nValue2 != new Decimal(0))
                                e.Cell.Record.Cells["ck"].Value = (object)SysFunc.Round(nValue1 * nValue2, StartUpTrans.M_ROUND);
                            if (this.cbMa_nt.Text == StartUpTrans.M_ma_nt0)
                                e.Cell.Record.Cells["ck"].Value = e.Cell.Record.Cells["ck_nt"].Value;
                        }
                        this.Sum_ALL();
                        break;
                    case "ck":
                        if (e.Editor.Value == DBNull.Value)
                            e.Cell.Record.Cells["ck"].Value = (object)0;
                        this.Sum_ALL();
                        break;
                    case "km_ck":
                        if (e.Editor.Value == DBNull.Value)
                            e.Cell.Record.Cells["km_ck"].Value = (object)0;
                        Decimal result8;
                        Decimal.TryParse(e.Cell.Record.Cells["km_ck"].Value.ToString(), out result8);
                        if (result8 == new Decimal(1))
                        {
                            AutoCompleteTextBox autoCompleteControl2 = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(e.Cell.Record.Cells["ma_vt"]).Editor as ControlHostEditor);
                            if (autoCompleteControl2 != null)
                            {
                                if (autoCompleteControl2.RowResult == null)
                                    autoCompleteControl2.SearchInit();
                                if (autoCompleteControl2.RowResult != null)
                                {
                                    e.Cell.Record.Cells["tk_tl"].Value = (object)"";
                                    if (autoCompleteControl2.RowResult["tk_km"] != DBNull.Value && !string.IsNullOrEmpty(autoCompleteControl2.RowResult["tk_km"].ToString()) && string.IsNullOrEmpty(e.Cell.Record.Cells["tk_km_i"].Value.ToString().Trim()))
                                        e.Cell.Record.Cells["tk_km_i"].Value = autoCompleteControl2.RowResult["tk_km"];
                                    e.Cell.Record.Cells["tk_gv"].Value = e.Cell.Record.Cells["tk_km_i"].Value;
                                }
                            }
                        }
                        if (result8 == new Decimal(0))
                        {
                            AutoCompleteTextBox autoCompleteControl2 = ControlFunction.GetAutoCompleteControl(CellValuePresenter.FromCell(e.Cell.Record.Cells["ma_vt"]).Editor as ControlHostEditor);
                            if (autoCompleteControl2.RowResult == null)
                                autoCompleteControl2.SearchInit();
                            e.Cell.Record.Cells["tk_km_i"].Value = (object)"";
                            if (autoCompleteControl2.RowResult != null && e.Cell.Record.Cells["tk_tl"].ToString().Trim() == "")
                                e.Cell.Record.Cells["tk_tl"].Value = autoCompleteControl2.RowResult["tk_tl"];
                        }
                        this.Sum_ALL();
                        break;
                    case "tk_km_i":
                        Decimal result9;
                        Decimal.TryParse(e.Cell.Record.Cells["km_ck"].Value.ToString(), out result9);
                        if (result9 == new Decimal(1))
                            e.Cell.Record.Cells["tk_gv"].Value = e.Cell.Record.Cells["tk_km_i"].Value;
                        this.Sum_ALL();
                        break;
                    case "ma_vv_i":
                        if (e.Cell.IsDataChanged)
                        {
                            this.UpdateTonKho();
                            break;
                        }
                        break;
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void GrdCt_CellDeactivating(object sender, CellDeactivatingEventArgs e)
        {
            try
            {
                if (!FrmSOCTPNF.IsInEditMode.Value || e.Cell.Field.Name != "ma_vt")
                    return;
                CellValuePresenter cellValuePresenter = CellValuePresenter.FromCell(e.Cell);
                if (cellValuePresenter == null || cellValuePresenter.Editor == null)
                    return;
                AutoCompleteTextBox autoCompleteControl = ControlFunction.GetAutoCompleteControl(cellValuePresenter.Editor as ControlHostEditor);
                if (autoCompleteControl == null)
                    return;
                DataRowView dataItem = e.Cell.Record.DataItem as DataRowView;
                autoCompleteControl.SearchInit();
                if (autoCompleteControl.RowResult != null)
                    e.Cell.Record.Cells["tk_vt"].Value = (object)autoCompleteControl.RowResult["tk_vt"].ToString();
            }
            catch (Exception ex)
            {
            }
        }

        private void cbMa_nt_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            try
            {
                if (this.Voucher_Ma_nt0 == null || !this.cbMa_nt.IsDataChanged)
                    return;
                this.Voucher_Ma_nt0.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
                this.Voucher_Ma_nt0.Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString().Equals(StartUpTrans.M_ma_nt0);
                this.IsVisibilityFieldsXamDataGrid(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString());
                if (this.cbMa_nt.RowResult != null)
                {
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["loai_tg"] = this.cbMa_nt.RowResult["loai_tg"];
                    if (this.cbMa_nt.RowResult["ma_nt"].ToString().Trim().Equals(StartUpTrans.M_ma_nt0.Trim()))
                        this.txtTy_gia.Value = (object)1;
                    else
                        this.txtTy_gia.Value = (object)StartUp.GetRates(this.cbMa_nt.RowResult["ma_nt"].ToString().Trim(), Convert.ToDateTime(this.txtNgay_ct.Value).Date);
                }
                this.TyGiaValueChange();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void ChkTinhThueTruocCK_Click(object sender, RoutedEventArgs e)
        {
            this.Sum_ALL();
        }

        private void ChkSuaTienThue_Click(object sender, RoutedEventArgs e)
        {
            bool? isChecked = (sender as CheckBox).IsChecked;
            if ((!isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) != 0)
            {
                this.txtT_thue_nt.IsTabStop = true;
                this.txtT_thue_nt.Focus();
            }
            else
                this.txtMa_kh.IsFocus = true;
            this.Sum_ALL();
        }

        private void ChkSuaHtThue_Click(object sender, RoutedEventArgs e)
        {
            bool? isChecked = (sender as CheckBox).IsChecked;
            if ((!isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) != 0)
            {
                this.txtTk_thue_co.IsTabStop = true;
                this.txtTk_thue_co.IsFocus = true;
            }
            else
                this.txtMa_kh.IsFocus = true;
        }

        private void ChkSuaTien_Click(object sender, RoutedEventArgs e)
        {
            this.IsCheckedSua_tien.Value = this.ChkSuaTien.IsChecked.Value;
            bool? isChecked = this.ChkSuaTien.IsChecked;
            if ((isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) == 0 || !sender.GetType().Name.Equals("CheckBox"))
                return;
            this.TyGiaValueChange();
        }

        private void ChkNhapGiaTB_Click(object sender, RoutedEventArgs e)
        {
            this.IsCheckedPn_gia_tb.Value = this.ChkNhapGiaTB.IsChecked.Value;
        }

        private void txtMa_thue_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (this.txtMa_thue.RowResult == null)
                return;
            this.Old_ma_thue = this.txtMa_thue.Text.ToString();
            this.Old_thue_suat = this.txtMa_thue.RowResult["thue_suat"].ToString();
            this.txtThue_suat.Text = this.txtMa_thue.RowResult["thue_suat"].ToString();
            this.txtTk_thue_no.Text = this.txtMa_thue.RowResult["tk_thue_no"].ToString();
            StartUpTrans.DsTrans.Tables[0].DefaultView[0]["loai_tk_no"] = this.txtMa_thue.RowResult["loai_tk_no"];
            this.txtTk_thue_no.SearchInit();
            if (this.txtTk_thue_no.RowResult != null && !string.IsNullOrEmpty(this.txtTk_thue_no.Text.Trim()))
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["tk_thue_no_cn"] = this.txtTk_thue_no.RowResult["tk_cn"];
            this.Sum_ALL();
        }

        private void txtT_thue_nt_LostFocus(object sender, RoutedEventArgs e)
        {
            Decimal result1 = new Decimal(0);
            Decimal result2 = new Decimal(0);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"].ToString(), out result1);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue_nt"].ToString(), out result2);
            int num;
            if (result2 * result1 != new Decimal(0))
            {
                bool? isChecked = this.ChkSuaTien.IsChecked;
                num = (isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) == 0 ? 1 : 0;
            }
            else
                num = 1;
            if (num == 0)
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue"] = (object)SysFunc.Round(result2 * result1, StartUpTrans.M_ROUND);
            this.Sum_ALL();
        }

        private void txtT_thue_LostFocus(object sender, RoutedEventArgs e)
        {
            this.Sum_ALL();
        }

        private void txtTy_gia_GotFocus(object sender, RoutedEventArgs e)
        {
            if (!this.Voucher_Ma_nt0.Value)
                return;
            KeyboardNavigation.SetTabNavigation((DependencyObject)this.GrdLayoutNT, KeyboardNavigationMode.Continue);
            SasFormBrowes.WinAPISenkey.SenKey(ModifierKeys.None, Key.Tab);
        }

        private void txtTy_gia_LostFocus(object sender, RoutedEventArgs e)
        {
            this.TyGiaValueChange();
        }

        public void TyGiaValueChange()
        {
            if (this.cbMa_nt.RowResult != null)
                this.txtTy_gia.Value = this.cbMa_nt.RowResult["ma_nt"] == (object)StartUpTrans.M_ma_nt0 ? (object)1 : this.txtTy_gia.Value;
            if (string.IsNullOrEmpty(this.txtTy_gia.Text.ToString()))
                this.txtTy_gia.Value = (object)0;
            try
            {
                if (FormTrans.currActionTask == ActionTask.Delete || !FrmSOCTPNF.IsInEditMode.Value || (this.txtTy_gia.Value == null || this.txtTy_gia.Value == DBNull.Value || !(this.ParseDecimal(this.txtTy_gia.Value, new Decimal(0)) != new Decimal(0))))
                    return;
                Decimal num1 = new Decimal(0);
                Decimal num2 = new Decimal(0);
                Decimal num3 = new Decimal(0);
                Decimal num4 = new Decimal(0);
                Decimal num5 = new Decimal(0);
                Decimal num6 = new Decimal(0);
                Decimal num7 = new Decimal(0);
                Decimal nValue = this.txtTy_gia.nValue;
                if (this.GrdCt.Records.Count > 0 && (this.GrdCt.DataSource as DataView).Table.DefaultView[0]["ma_vt"] != DBNull.Value)
                {
                    for (int index = 0; index < this.GrdCt.Records.Count; ++index)
                    {
                        Decimal num8 = (this.GrdCt.DataSource as DataView)[index]["so_luong"] == DBNull.Value ? new Decimal(0) : Convert.ToDecimal((this.GrdCt.Records[index] as DataRecord).Cells["so_luong"].Value);
                        Decimal num9 = (this.GrdCt.DataSource as DataView)[index]["gia_nt"] == DBNull.Value ? new Decimal(0) : Convert.ToDecimal((this.GrdCt.Records[index] as DataRecord).Cells["gia_nt"].Value);
                        Decimal num10 = (this.GrdCt.DataSource as DataView)[index]["gia_nt2"] == DBNull.Value ? new Decimal(0) : Convert.ToDecimal((this.GrdCt.Records[index] as DataRecord).Cells["gia_nt2"].Value);
                        Decimal num11 = (this.GrdCt.DataSource as DataView)[index]["ck_nt"] == DBNull.Value ? new Decimal(0) : Convert.ToDecimal((this.GrdCt.Records[index] as DataRecord).Cells["ck_nt"].Value);
                        if (num8 * num9 != new Decimal(0))
                            (this.GrdCt.DataSource as DataView)[index]["tien_nt"] = (object)SysFunc.Round(num8 * num9, StartUpTrans.M_ROUND_NT);
                        if (num8 * num10 != new Decimal(0))
                            (this.GrdCt.DataSource as DataView)[index]["tien_nt2"] = (object)SysFunc.Round(num8 * num10, StartUpTrans.M_ROUND_NT);
                        Decimal num12 = (this.GrdCt.DataSource as DataView)[index]["tien_nt"] == DBNull.Value ? new Decimal(0) : Convert.ToDecimal((this.GrdCt.Records[index] as DataRecord).Cells["tien_nt"].Value);
                        Decimal num13 = (this.GrdCt.DataSource as DataView)[index]["tien_nt2"] == DBNull.Value ? new Decimal(0) : Convert.ToDecimal((this.GrdCt.Records[index] as DataRecord).Cells["tien_nt2"].Value);
                        if (nValue * num12 != new Decimal(0))
                            (this.GrdCt.DataSource as DataView)[index]["tien"] = (object)SysFunc.Round(nValue * num12, StartUpTrans.M_ROUND);
                        if (nValue * num13 != new Decimal(0))
                            (this.GrdCt.DataSource as DataView)[index]["tien2"] = (object)SysFunc.Round(nValue * num13, StartUpTrans.M_ROUND);
                        if (nValue * num9 != new Decimal(0))
                            (this.GrdCt.DataSource as DataView)[index]["gia"] = (object)SysFunc.Round(nValue * num9, StartUpTrans.M_ROUND_GIA);
                        if (nValue * num10 != new Decimal(0))
                            (this.GrdCt.DataSource as DataView)[index]["gia2"] = (object)SysFunc.Round(nValue * num10, StartUpTrans.M_ROUND_GIA);
                        if (nValue * num11 != new Decimal(0))
                            (this.GrdCt.DataSource as DataView)[index]["ck"] = (object)SysFunc.Round(nValue * num11, StartUpTrans.M_ROUND);
                    }
                    this.Sum_ALL();
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void txtMa_nx_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (this.txtMa_nx.RowResult != null)
            {
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_tk"] = (object)this.txtMa_nx.RowResult["ten_nx"].ToString();
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_tk2"] = (object)this.txtMa_nx.RowResult["ten_nx2"].ToString();
            }
            this.loaddataDu13();
            bool? isChecked = this.ChkSuaHtThue.IsChecked;
            if ((isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) == 0)
                return;
            this.txtTk_thue_co.Text = this.txtMa_nx.Text.ToString();
        }

        private void txtMa_kh_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            try
            {
                if (FrmSOCTPNF.IsInEditMode.Value && this.txtMa_kh.RowResult != null)
                {
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_kh_thue"] = (object)this.txtMa_kh.RowResult["ten_kh"].ToString().Trim();
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_kh"] = (object)this.txtMa_kh.RowResult["ten_kh"].ToString().Trim();
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_kh2"] = (object)this.txtMa_kh.RowResult["ten_kh2"].ToString().Trim();
                    if (this.txtMa_kh.IsDataChanged)
                    {
                        this.ma_so_thue_dmkh = this.txtMa_kh.RowResult["ma_so_thue"].ToString().Trim();
                        StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_so_thue"] = (object)this.txtMa_kh.RowResult["ma_so_thue"].ToString().Trim();
                        if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ong_ba"].ToString().Trim()))
                            StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ong_ba"] = (object)this.txtMa_kh.RowResult["doi_tac"].ToString().Trim();
                        StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nx"] = string.IsNullOrEmpty(this.txtMa_nx.Text.Trim()) ? (object)this.txtMa_kh.RowResult["tk"].ToString().Trim() : (object)this.txtMa_nx.Text.Trim();
                        bool? isChecked = this.ChkSuaHtThue.IsChecked;
                        if ((isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) != 0)
                            this.txtTk_thue_co.Text = this.txtMa_nx.Text.ToString();
                        this.loaddataDu13();
                    }
                    if (this.txtMa_kh.RowResult["dia_chi"].ToString().Trim().Equals(""))
                    {
                        this.txtDiaChiFocusable = true;
                    }
                    else
                    {
                        StartUpTrans.DsTrans.Tables[0].DefaultView[0]["dia_chi"] = (object)this.txtMa_kh.RowResult["dia_chi"].ToString().Trim();
                        this.txtDiaChiFocusable = false;
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void txtDia_chi_GotFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtDiaChiFocusable)
                return;
            SasFormBrowes.WinAPISenkey.SenKey(ModifierKeys.None, Key.Tab);
        }

        private void txtNgay_ct_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtNgay_ct.Value == DBNull.Value)
                this.txtNgay_ct.Value = (object)DateTime.Now;
            if (this.txtNgay_ct.IsFocusWithin || FormTrans.currActionTask != ActionTask.Add && FormTrans.currActionTask != ActionTask.Edit && FormTrans.currActionTask != ActionTask.Copy)
                return;
            if (!(this.txtNgay_ct.dValue == new DateTime()))
                ;
            if (StartUpTrans.M_ngay_lct.Equals("0") && !string.IsNullOrEmpty(this.txtNgay_ct.Text.ToString()))
                this.txtngay_lct.Value = this.txtNgay_ct.Value;
        }

        private void txtngay_lct_GotFocus(object sender, RoutedEventArgs e)
        {
            if (StartUpTrans.M_ngay_lct.Equals("0") && !string.IsNullOrEmpty(this.txtNgay_ct.Text.ToString()))
                this.txtngay_lct.Value = this.txtNgay_ct.Value;
            else if (string.IsNullOrEmpty(this.txtngay_lct.Text.ToString()))
                this.txtngay_lct.Value = this.txtNgay_ct.Value;
        }

        private void txtngay_lct_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtngay_lct.IsFocusWithin || (FormTrans.currActionTask != ActionTask.Copy && FormTrans.currActionTask != ActionTask.Add && FormTrans.currActionTask != ActionTask.Edit || this.txtNgay_ct.dValue.Date.Equals(this.txtngay_lct.dValue.Date)))
                return;
            int num = (int)ExMessageBox.Show(1540, StartupBase.SasObj, "Ngày lập chứng từ khác với ngày hạch toán!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
        }

        private void txtMa_qs_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (!FrmSOCTPNF.IsInEditMode.Value || string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qs"].ToString()))
                return;
            if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_ct"].ToString().Trim()))
            {
                if (string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_cttmp"].ToString().Trim()) || !StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qs"].ToString().Trim().Equals(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qstmp"].ToString().Trim()))
                {
                    this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_cttmp"] = (object)this.txtSo_ct.Text;
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qstmp"] = (object)this.txtMa_qs.Text;
                }
                else
                    this.txtSo_ct.Text = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_cttmp"].ToString().Trim();
            }
            bool? isChecked = this.ChkThueDauVao.IsChecked;
            if ((isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) != 0 && this.txtMa_qs.RowResult != null)
            {
                this.txtkh_mau_hd.Text = this.txtMa_qs.RowResult["mau_hd"].ToString();
                if (string.IsNullOrEmpty(this.txtkh_mau_hd.Text.Trim()))
                    this.txtkh_mau_hd.Text = this.txtMa_qs.RowResult["kh_mau_hd"].ToString();
            }
            if (this.CheckValidSoct(StartupBase.SasObj, this.txtMa_qs.Text, this.txtSo_ct.Text, StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString()))
            {
                this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["so_cttmp"] = (object)this.txtSo_ct.Text;
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_qstmp"] = (object)this.txtMa_qs.Text;
            }
        }

        private void txtSo_ct_GotFocus(object sender, RoutedEventArgs e)
        {
            this.txtSo_ct.Text = this.txtSo_ct.Text.Trim().ToString();
            this.txtSo_ct.MaxLength = ListFunc.GetLengthColumn(ListFunc.GetSqlTableFieldList(StartupBase.SasObj, "v_PH76"), "so_ct");
        }

        private void btnThongTin_Click(object sender, RoutedEventArgs e)
        {
            if (Keyboard.FocusedElement.GetType().Equals(typeof(TextBoxAutoComplete)))
            {
                TextBoxAutoComplete focusedElement = Keyboard.FocusedElement as TextBoxAutoComplete;
                if (focusedElement.ParentControl != null && !focusedElement.ParentControl.CheckLostFocus())
                    return;
            }
            this.LoadFormThongTin();
        }

        public void LoadFormThongTin()
        {
            try
            {
                Decimal num1 = new Decimal(0);
                Decimal num2 = new Decimal(0);
                Decimal num3 = new Decimal(0);
                Decimal num4 = new Decimal(0);
                Decimal num5 = new Decimal(0);
                Decimal result1 = new Decimal(0);
                int result2 = 0;
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["thue_suat"].ToString(), out result1);
                foreach (DataRowView dataRowView in StartUpTrans.DsTrans.Tables[1].DefaultView)
                {
                    int.TryParse(dataRowView.Row["km_ck"].ToString().Trim(), out result2);
                    if (result2 == 1 && !string.IsNullOrEmpty(dataRowView.Row["tk_km_i"].ToString().Trim()))
                    {
                        num1 += this.ParseDecimal((object)dataRowView.Row["so_luong"].ToString(), new Decimal(0));
                        num2 += this.ParseDecimal((object)dataRowView.Row["tien_nt2"].ToString(), new Decimal(0));
                        num3 += this.ParseDecimal((object)dataRowView.Row["tien2"].ToString(), new Decimal(0));
                    }
                }
                Decimal num6;
                Decimal num7;
                if (StartUp.M_THUE_KM_CK == 0)
                {
                    num6 = new Decimal(0);
                    num7 = new Decimal(0);
                }
                else
                {
                    num6 = SysFunc.Round(num2 * result1 / new Decimal(100), StartUpTrans.M_ROUND_NT);
                    num7 = SysFunc.Round(num3 * result1 / new Decimal(100), StartUpTrans.M_ROUND);
                }
                FrmThongTin frmThongTin = new FrmThongTin();
                frmThongTin.Title = SysFunc.Cat_Dau(this.M_LAN.Equals("V") ? StartUpTrans.CommandInfo["bar"].ToString() : StartUpTrans.CommandInfo["bar2"].ToString());
                frmThongTin.so_luong_km = num1;
                frmThongTin.t_tien_km_nt = num2;
                frmThongTin.t_tien_km = num3;
                frmThongTin.t_thue_km_nt = num6;
                frmThongTin.t_thue_km = num7;
                if (this.cbMa_nt.Text.Trim().Equals(StartUpTrans.M_ma_nt0))
                    frmThongTin.GridLayout12.Visibility = Visibility.Hidden;
                else
                    frmThongTin.GridLayout12.Visibility = Visibility.Visible;
                frmThongTin.ShowDialog();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void Sum_ALL()
        {
            try
            {
                Decimal result1 = new Decimal(0);
                Decimal result2 = new Decimal(0);
                Decimal result3 = new Decimal(0);
                Decimal result4 = new Decimal(0);
                Decimal result5 = new Decimal(0);
                Decimal result6 = new Decimal(0);
                string filter;
                if (StartUp.M_KM_CK == 1)
                {
                    StartUpTrans.DsTrans.Tables[1].AcceptChanges();
                    filter = "km_ck = 0 AND stt_rec = '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString() + "'";
                }
                else
                    filter = "stt_rec = '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString() + "'";
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_nt2"] = (object)this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].Compute("sum(tien_nt2)", filter), new Decimal(0));
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien2"] = (object)this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].Compute("sum(tien2)", filter), new Decimal(0));
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_ck_nt"] = (object)this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].Compute("sum(ck_nt)", filter), new Decimal(0));
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_ck"] = (object)this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].Compute("sum(ck)", filter), new Decimal(0));
                this.TinhThue();
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_nt2"].ToString(), out result1);
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien2"].ToString(), out result4);
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue_nt"].ToString(), out result2);
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue"].ToString(), out result5);
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_ck_nt"].ToString(), out result3);
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_ck"].ToString(), out result6);
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tt_nt"] = (object)(result1 + result2 - result3);
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tt"] = (object)(result4 + result5 - result6);
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_so_luong"] = (object)this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].Compute("sum(so_luong)", filter), new Decimal(0));
                if (StartUp.M_KM_CK == 1)
                {
                    StartUpTrans.DsTrans.Tables[1].AcceptChanges();
                    filter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString() + "'";
                }
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_nt"] = (object)this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].Compute("sum(tien_nt)", filter), new Decimal(0));
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien"] = (object)this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].Compute("sum(tien)", filter), new Decimal(0));
                this.UpdateSLKM();
                this.UpdateTienKM_NT();
                this.UpdateTienKM();
                this.UpdateThueKM();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void UpdateSLKM()
        {
            Decimal num1 = new Decimal(0);
            Decimal num2 = new Decimal(0);
            Decimal num3 = new Decimal(0);
            int result = 0;
            foreach (DataRowView dataRowView in StartUpTrans.DsTrans.Tables[1].DefaultView)
            {
                int.TryParse(dataRowView.Row["km_ck"].ToString().Trim(), out result);
                if (result == 1 && !string.IsNullOrEmpty(dataRowView.Row["tk_km_i"].ToString().Trim()))
                    num1 += this.ParseDecimal((object)dataRowView.Row["so_luong"].ToString(), new Decimal(0));
            }
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["t_sl_km"] = (object)num1;
        }

        private void UpdateTienKM_NT()
        {
            Decimal num1 = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien_nt2", 1);
            Decimal num2 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["thue_suat"], new Decimal(0));
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["t_tien_km_nt"] = (object)num1;
            Decimal num3 = new Decimal(0);
            if (StartUp.M_THUE_KM_CK == 1)
                num3 = SysFunc.Round(num1 * num2 / new Decimal(100), StartUpTrans.M_ROUND_NT);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["t_thue_km_nt"] = (object)num3;
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["tien_tc_nt"] = (object)(num1 + num3);
        }

        private Decimal SumFunction(DataTable datatable, string columnname, int km)
        {
            Decimal num = new Decimal(0);
            Decimal? nullable = datatable.AsEnumerable().Where<DataRow>((Func<DataRow, bool>)(b => b.Field<string>("stt_rec") == StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString() && b.Field<string>("km_ck") == km.ToString())).Sum<DataRow>((Func<DataRow, Decimal?>)(x => x.Field<Decimal?>(columnname)));
            if (nullable.HasValue)
                num = this.ParseDecimal((object)nullable, new Decimal(0));
            return num;
        }

        private void UpdateTienKM()
        {
            Decimal num1 = this.SumFunction(StartUpTrans.DsTrans.Tables[1], "tien2", 1);
            Decimal num2 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["thue_suat"], new Decimal(0));
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["t_tien_km"] = (object)num1;
            Decimal num3 = new Decimal(0);
            if (StartUp.M_THUE_KM_CK == 1)
                num3 = SysFunc.Round(num1 * num2 / new Decimal(100), StartUpTrans.M_ROUND);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["t_thue_km"] = (object)num3;
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["tien_tc"] = (object)(num1 + num3);
        }

        private void UpdateThueKM()
        {
            Decimal num1 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_km_nt"], new Decimal(0));
            Decimal num2 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_km"], new Decimal(0));
            Decimal num3 = this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["thue_suat"], new Decimal(0));
            Decimal num4 = new Decimal(0);
            Decimal num5 = new Decimal(0);
            if (StartUp.M_THUE_KM_CK == 1)
            {
                num4 = SysFunc.Round(num1 * num3 / new Decimal(100), StartUpTrans.M_ROUND_NT);
                num5 = SysFunc.Round(num2 * num3 / new Decimal(100), StartUpTrans.M_ROUND);
            }
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["t_thue_km_nt"] = (object)num4;
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["t_thue_km"] = (object)num5;
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["tien_tc_nt"] = (object)(num1 + num4);
            StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["tien_tc"] = (object)(num2 + num5);
        }

        public Decimal ParseDecimal(object obj, Decimal defaultvalue)
        {
            Decimal result = new Decimal(0);
            Decimal.TryParse(obj != null ? obj.ToString() : defaultvalue.ToString(), out result);
            return result;
        }

        public override string GetLanguageString(string code, string language)
        {
            string str = code;
            switch (code)
            {
                case "M_MA_NT":
                    str = !(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString() != StartUpTrans.M_ma_nt0) ? "" : StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
                    break;
                case "M_MA_NT0":
                    str = StartUpTrans.M_ma_nt0;
                    break;
            }
            return str;
        }

        public void TinhThue()
        {
            try
            {
                int result1 = 0;
                int result2 = 0;
                int.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["sua_thue"].ToString(), out result2);
                int.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["thue_ck0"].ToString(), out result1);
                Decimal result3 = new Decimal(0);
                Decimal result4 = new Decimal(0);
                Decimal result5 = new Decimal(0);
                Decimal result6 = new Decimal(0);
                Decimal result7 = new Decimal(0);
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_nt2"].ToString(), out result3);
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien2"].ToString(), out result4);
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["thue_suat"].ToString(), out result5);
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_ck_nt"].ToString(), out result6);
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_ck"].ToString(), out result7);
                if (result2 == 0)
                {
                    if (result1 == 1)
                    {
                        StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue_nt"] = (object)SysFunc.Round(result3 * result5 / new Decimal(100), StartUpTrans.M_ROUND_NT);
                        StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue"] = (object)SysFunc.Round(result4 * result5 / new Decimal(100), StartUpTrans.M_ROUND);
                    }
                    else
                    {
                        StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue_nt"] = (object)SysFunc.Round((result3 - result6) * result5 / new Decimal(100), StartUpTrans.M_ROUND_NT);
                        StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue"] = (object)SysFunc.Round((result4 - result7) * result5 / new Decimal(100), StartUpTrans.M_ROUND);
                    }
                }
                else if (this.cbMa_nt.Text == StartUpTrans.M_ma_nt0)
                {
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue_nt"] = (object)SysFunc.Round(this.ParseDecimal((object)this.txtT_thue_nt.Text.Trim().ToString(), new Decimal(0)), StartUpTrans.M_ROUND_NT);
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue"] = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue_nt"];
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void IsVisibilityFieldsXamDataGrid(string ma_nt)
        {
            this.UpdateSLKM();
            this.UpdateTienKM_NT();
            this.UpdateTienKM();
            this.UpdateThueKM();
            FieldLength? width;
            if (ma_nt == StartUpTrans.M_ma_nt0)
            {
                this.GrdCt.FieldLayouts[0].Fields["tien"].Visibility = Visibility.Hidden;
                this.GrdCt.FieldLayouts[0].Fields["tien2"].Visibility = Visibility.Hidden;
                this.GrdCt.FieldLayouts[0].Fields["gia"].Visibility = Visibility.Hidden;
                this.GrdCt.FieldLayouts[0].Fields["gia2"].Visibility = Visibility.Hidden;
                this.GrdCt.FieldLayouts[0].Fields["ck"].Visibility = Visibility.Hidden;
                this.GrdCt.FieldLayouts[0].Fields["sua_tk_vt"].Visibility = Visibility.Hidden;
                this.GrdCt.FieldLayouts[0].Fields["tien"].Settings.CellMaxWidth = 0.0;
                this.GrdCt.FieldLayouts[0].Fields["tien2"].Settings.CellMaxWidth = 0.0;
                this.GrdCt.FieldLayouts[0].Fields["gia"].Settings.CellMaxWidth = 0.0;
                this.GrdCt.FieldLayouts[0].Fields["gia2"].Settings.CellMaxWidth = 0.0;
                this.GrdCt.FieldLayouts[0].Fields["ck"].Settings.CellMaxWidth = 0.0;
                this.GrdCt.FieldLayouts[0].Fields["sua_tk_vt"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["t_tien2"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["t_tien2"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["t_ck"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["t_ck"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["t_tien_sau_ck"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["t_tien_sau_ck"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["t_thue"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["t_thue"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["t_tt"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["t_tt"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["t_tien_km"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["t_tien_km"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["tien_tc"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["tien_tc"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["t_tt_km"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["t_tt_km"].Settings.CellMaxWidth = 0.0;
                this.GrdTT.FieldLayouts[0].Fields["t_thue_km"].Visibility = Visibility.Hidden;
                this.GrdTT.FieldLayouts[0].Fields["t_thue_km"].Settings.CellMaxWidth = 0.0;
                this.txtTy_gia.IsReadOnly = true;
            }
            else
            {
                this.GrdCt.FieldLayouts[0].Fields["tien"].Visibility = Visibility.Visible;
                this.GrdCt.FieldLayouts[0].Fields["tien2"].Visibility = Visibility.Visible;
                this.GrdCt.FieldLayouts[0].Fields["gia"].Visibility = Visibility.Visible;
                this.GrdCt.FieldLayouts[0].Fields["gia2"].Visibility = Visibility.Visible;
                this.GrdTT.FieldLayouts[0].Fields["t_tien2"].Visibility = Visibility.Visible;
                FieldSettings settings1 = this.GrdTT.FieldLayouts[0].Fields["t_tien2"].Settings;
                width = this.GrdTT.FieldLayouts[0].Fields["t_tien2"].Width;
                double num1 = width.Value.Value;
                settings1.CellMaxWidth = num1;
                this.GrdTT.FieldLayouts[0].Fields["t_thue"].Visibility = Visibility.Visible;
                FieldSettings settings2 = this.GrdTT.FieldLayouts[0].Fields["t_thue"].Settings;
                width = this.GrdTT.FieldLayouts[0].Fields["t_thue"].Width;
                double num2 = width.Value.Value;
                settings2.CellMaxWidth = num2;
                this.GrdTT.FieldLayouts[0].Fields["t_tt"].Visibility = Visibility.Visible;
                FieldSettings settings3 = this.GrdTT.FieldLayouts[0].Fields["t_tt"].Settings;
                width = this.GrdTT.FieldLayouts[0].Fields["t_thue"].Width;
                double num3 = width.Value.Value;
                settings3.CellMaxWidth = num3;
                this.GrdTT.FieldLayouts[0].Fields["t_tien_km"].Visibility = Visibility.Visible;
                FieldSettings settings4 = this.GrdTT.FieldLayouts[0].Fields["t_tien_km"].Settings;
                width = this.GrdTT.FieldLayouts[0].Fields["t_tien_km"].Width;
                double num4 = width.Value.Value;
                settings4.CellMaxWidth = num4;
                this.GrdTT.FieldLayouts[0].Fields["tien_tc"].Visibility = Visibility.Visible;
                FieldSettings settings5 = this.GrdTT.FieldLayouts[0].Fields["tien_tc"].Settings;
                width = this.GrdTT.FieldLayouts[0].Fields["tien_tc"].Width;
                double num5 = width.Value.Value;
                settings5.CellMaxWidth = num5;
                this.GrdTT.FieldLayouts[0].Fields["t_tt_km"].Visibility = Visibility.Visible;
                FieldSettings settings6 = this.GrdTT.FieldLayouts[0].Fields["t_tt_km"].Settings;
                width = this.GrdTT.FieldLayouts[0].Fields["t_tt_km"].Width;
                double num6 = width.Value.Value;
                settings6.CellMaxWidth = num6;
                this.GrdTT.FieldLayouts[0].Fields["t_thue_km"].Visibility = Visibility.Visible;
                FieldSettings settings7 = this.GrdTT.FieldLayouts[0].Fields["t_thue_km"].Settings;
                width = this.GrdTT.FieldLayouts[0].Fields["t_thue_km"].Width;
                double num7 = width.Value.Value;
                settings7.CellMaxWidth = num7;
                this.GrdCt.FieldLayouts[0].Fields["sua_tk_vt"].Visibility = Visibility.Hidden;
                FieldSettings settings8 = this.GrdCt.FieldLayouts[0].Fields["tien"].Settings;
                width = this.GrdCt.FieldLayouts[0].Fields["tien"].Width;
                double num8 = width.Value.Value;
                settings8.CellMaxWidth = num8;
                FieldSettings settings9 = this.GrdCt.FieldLayouts[0].Fields["tien2"].Settings;
                width = this.GrdCt.FieldLayouts[0].Fields["tien2"].Width;
                double num9 = width.Value.Value;
                settings9.CellMaxWidth = num9;
                FieldSettings settings10 = this.GrdCt.FieldLayouts[0].Fields["gia"].Settings;
                width = this.GrdCt.FieldLayouts[0].Fields["gia"].Width;
                double num10 = width.Value.Value;
                settings10.CellMaxWidth = num10;
                FieldSettings settings11 = this.GrdCt.FieldLayouts[0].Fields["gia2"].Settings;
                width = this.GrdCt.FieldLayouts[0].Fields["gia2"].Width;
                double num11 = width.Value.Value;
                settings11.CellMaxWidth = num11;
                this.GrdCt.FieldLayouts[0].Fields["sua_tk_vt"].Settings.CellMaxWidth = 0.0;
                if (FrmSOCTPNF.IsInEditMode.Value)
                    this.txtTy_gia.IsReadOnly = false;
                else
                    this.txtTy_gia.IsReadOnly = true;
            }
            FieldLength fieldLength;
            if (StartUp.M_AR_CK == 0)
            {
                this.ChkTinhThueTruocCK.IsEnabled = false;
                this.GrdCt.FieldLayouts[0].Fields["tl_ck"].Visibility = Visibility.Hidden;
                this.GrdCt.FieldLayouts[0].Fields["ck"].Visibility = Visibility.Hidden;
                this.GrdCt.FieldLayouts[0].Fields["ck_nt"].Visibility = Visibility.Hidden;
                this.GrdCt.FieldLayouts[0].Fields["tk_ck"].Visibility = Visibility.Hidden;
                this.GrdCt.FieldLayouts[0].Fields["tl_ck"].Settings.CellMaxWidth = 0.0;
                this.GrdCt.FieldLayouts[0].Fields["ck"].Settings.CellMaxWidth = 0.0;
                this.GrdCt.FieldLayouts[0].Fields["ck_nt"].Settings.CellMaxWidth = 0.0;
                this.GrdCt.FieldLayouts[0].Fields["tk_ck"].Settings.CellMaxWidth = 0.0;
            }
            else
            {
                if (FrmSOCTPNF.IsInEditMode.Value)
                    this.ChkTinhThueTruocCK.IsEnabled = true;
                else
                    this.ChkTinhThueTruocCK.IsEnabled = false;
                if (ma_nt != StartUpTrans.M_ma_nt0)
                {
                    this.GrdCt.FieldLayouts[0].Fields["ck"].Visibility = Visibility.Visible;
                    FieldSettings settings = this.GrdCt.FieldLayouts[0].Fields["ck"].Settings;
                    width = this.GrdCt.FieldLayouts[0].Fields["ck"].Width;
                    fieldLength = width.Value;
                    double num = fieldLength.Value;
                    settings.CellMaxWidth = num;
                }
                this.GrdCt.FieldLayouts[0].Fields["tl_ck"].Visibility = Visibility.Visible;
                this.GrdCt.FieldLayouts[0].Fields["ck_nt"].Visibility = Visibility.Visible;
                this.GrdCt.FieldLayouts[0].Fields["tk_ck"].Visibility = Visibility.Visible;
                FieldSettings settings1 = this.GrdCt.FieldLayouts[0].Fields["tl_ck"].Settings;
                width = this.GrdCt.FieldLayouts[0].Fields["tl_ck"].Width;
                fieldLength = width.Value;
                double num1 = fieldLength.Value;
                settings1.CellMaxWidth = num1;
                FieldSettings settings2 = this.GrdCt.FieldLayouts[0].Fields["ck_nt"].Settings;
                width = this.GrdCt.FieldLayouts[0].Fields["ck_nt"].Width;
                fieldLength = width.Value;
                double num2 = fieldLength.Value;
                settings2.CellMaxWidth = num2;
                FieldSettings settings3 = this.GrdCt.FieldLayouts[0].Fields["tk_ck"].Settings;
                width = this.GrdCt.FieldLayouts[0].Fields["tk_ck"].Width;
                fieldLength = width.Value;
                double num3 = fieldLength.Value;
                settings3.CellMaxWidth = num3;
            }
            if (StartUp.M_KM_CK == 0)
            {
                this.GrdCt.FieldLayouts[0].Fields["km_ck"].Visibility = Visibility.Hidden;
                this.GrdCt.FieldLayouts[0].Fields["tk_km_i"].Visibility = Visibility.Hidden;
                this.GrdCt.FieldLayouts[0].Fields["km_ck"].Settings.CellMaxWidth = 0.0;
                this.GrdCt.FieldLayouts[0].Fields["tk_km_i"].Settings.CellMaxWidth = 0.0;
            }
            else
            {
                this.GrdCt.FieldLayouts[0].Fields["km_ck"].Visibility = Visibility.Visible;
                this.GrdCt.FieldLayouts[0].Fields["tk_km_i"].Visibility = Visibility.Visible;
                FieldSettings settings1 = this.GrdCt.FieldLayouts[0].Fields["km_ck"].Settings;
                width = this.GrdCt.FieldLayouts[0].Fields["km_ck"].Width;
                fieldLength = width.Value;
                double num1 = fieldLength.Value;
                settings1.CellMaxWidth = num1;
                FieldSettings settings2 = this.GrdCt.FieldLayouts[0].Fields["tk_km_i"].Settings;
                width = this.GrdCt.FieldLayouts[0].Fields["tk_km_i"].Width;
                fieldLength = width.Value;
                double num2 = fieldLength.Value;
                settings2.CellMaxWidth = num2;
            }
            this.Old_ma_thue = this.txtMa_thue.Text.ToString();
            this.Old_thue_suat = this.txtThue_suat.Text.ToString();
            this.ChangeLanguage();
        }

        private void PhanBoThueInCT()
        {
            try
            {
                if (StartUpTrans.DsTrans.Tables[1].DefaultView.Count == 0)
                    return;
                Decimal result1 = new Decimal(0);
                Decimal result2 = new Decimal(0);
                Decimal result3 = new Decimal(0);
                Decimal result4 = new Decimal(0);
                Decimal result5 = new Decimal(0);
                int result6 = 0;
                int result7 = 0;
                string str = StartUpTrans.DsTrans.Tables[1].DefaultView[0]["stt_rec"].ToString();
                int.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["sua_thue"].ToString(), out result7);
                int.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["thue_ck0"].ToString(), out result6);
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["thue_suat"].ToString(), out result5);
                Decimal result8 = new Decimal(0);
                Decimal result9 = new Decimal(0);
                Decimal num1 = new Decimal(0);
                Decimal num2 = new Decimal(0);
                Decimal result10 = new Decimal(0);
                Decimal result11 = new Decimal(0);
                Decimal num3 = new Decimal(0);
                Decimal num4 = new Decimal(0);
                Decimal result12 = new Decimal(0);
                Decimal result13 = new Decimal(0);
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"].ToString(), out result12);
                int index1 = 0;
                bool flag = false;
                for (int index2 = 0; index2 < StartUpTrans.DsTrans.Tables[1].DefaultView.Count; ++index2)
                {
                    Decimal.TryParse(StartUpTrans.DsTrans.Tables[1].Compute("sum(tien_nt2)", "stt_rec= '" + str + "' and km_ck = 0").ToString(), out result1);
                    Decimal.TryParse(StartUpTrans.DsTrans.Tables[1].Compute("sum(tien2)", "stt_rec= '" + str + "' and km_ck = 0").ToString(), out result2);
                    Decimal.TryParse(StartUpTrans.DsTrans.Tables[1].Compute("sum(tien_nt2)", "stt_rec= '" + str + "' and km_ck = 1").ToString(), out result3);
                    Decimal.TryParse(StartUpTrans.DsTrans.Tables[1].Compute("sum(tien2)", "stt_rec= '" + str + "' and km_ck = 1").ToString(), out result4);
                    Decimal.TryParse(StartUpTrans.DsTrans.Tables[1].DefaultView[index2]["tien_nt2"].ToString(), out result8);
                    Decimal.TryParse(StartUpTrans.DsTrans.Tables[1].DefaultView[index2]["tien2"].ToString(), out result9);
                    Decimal.TryParse(StartUpTrans.DsTrans.Tables[1].DefaultView[index2]["ck_nt"].ToString(), out result10);
                    Decimal.TryParse(StartUpTrans.DsTrans.Tables[1].DefaultView[index2]["ck"].ToString(), out result11);
                    Decimal.TryParse(StartUpTrans.DsTrans.Tables[1].DefaultView[index2]["km_ck"].ToString(), out result13);
                    if (result13 == new Decimal(0))
                    {
                        if (!flag)
                        {
                            index1 = index2;
                            flag = true;
                        }
                        Decimal num5;
                        if (result8 == new Decimal(0))
                        {
                            num5 = new Decimal(0);
                        }
                        else
                        {
                            if (result6 != 1)
                            {
                                result8 -= result10;
                                result1 -= this.ParseDecimal((object)this.txtT_ck_nt.Text.Trim().ToString(), new Decimal(0));
                            }
                            num5 = result7 != 0 ? SysFunc.Round(result8 / result1 * this.ParseDecimal((object)this.txtT_thue_nt.Text.Trim().ToString(), new Decimal(0)), StartUpTrans.M_ROUND_NT) : (result1 == new Decimal(0) ? new Decimal(0) : SysFunc.Round(result8 * result5 / new Decimal(100), StartUpTrans.M_ROUND_NT));
                        }
                        Decimal num6;
                        if (result9 == new Decimal(0))
                        {
                            num6 = new Decimal(0);
                        }
                        else
                        {
                            if (result6 != 1)
                            {
                                result9 -= result11;
                                result2 -= this.ParseDecimal((object)this.txtT_ck.Text.Trim().ToString(), new Decimal(0));
                            }
                            num6 = result7 != 0 ? SysFunc.Round(result9 / result2 * this.ParseDecimal((object)this.txtT_thue.Text.Trim().ToString(), new Decimal(0)), StartUpTrans.M_ROUND) : (result2 == new Decimal(0) ? new Decimal(0) : SysFunc.Round(result9 * result5 / new Decimal(100), StartUpTrans.M_ROUND));
                        }
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index2]["thue_nt"] = (object)num5;
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index2]["thue"] = (object)num6;
                        num3 += num5;
                        num4 += num6;
                    }
                    else
                    {
                        Decimal num5;
                        if (result8 == new Decimal(0) || StartUp.M_THUE_KM_CK == 0)
                        {
                            num5 = new Decimal(0);
                        }
                        else
                        {
                            if (result6 != 1)
                                result8 -= result10;
                            num5 = result3 == new Decimal(0) ? new Decimal(0) : SysFunc.Round(result8 * result5 / new Decimal(100), StartUpTrans.M_ROUND_NT);
                        }
                        Decimal num6;
                        if (result9 == new Decimal(0) || StartUp.M_THUE_KM_CK == 0)
                        {
                            num6 = new Decimal(0);
                        }
                        else
                        {
                            if (result6 != 1)
                                result9 -= result11;
                            num6 = result4 == new Decimal(0) ? new Decimal(0) : SysFunc.Round(result9 * result5 / new Decimal(100), StartUpTrans.M_ROUND);
                        }
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index2]["thue_nt"] = (object)num5;
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index2]["thue"] = (object)num6;
                    }
                }
                Decimal result14 = new Decimal(0);
                Decimal result15 = new Decimal(0);
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue_nt"].ToString(), out result14);
                Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_thue"].ToString(), out result15);
                StartUpTrans.DsTrans.Tables[1].DefaultView[index1]["thue_nt"] = (object)(Decimal.Parse(StartUpTrans.DsTrans.Tables[1].DefaultView[index1]["thue_nt"].ToString()) + (result14 - num3));
                StartUpTrans.DsTrans.Tables[1].DefaultView[index1]["thue"] = (object)(Decimal.Parse(StartUpTrans.DsTrans.Tables[1].DefaultView[index1]["thue"].ToString()) + (result15 - num4));
                StartUpTrans.DsTrans.Tables[0].AcceptChanges();
                StartUpTrans.DsTrans.Tables[1].AcceptChanges();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void loaddataDu13()
        {
            this.txtso_du_kh.Value = (object)ArFuncLib.GetSdkh13(StartupBase.SasObj, StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_kh"].ToString(), StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nx"].ToString());
        }

        public int ParseInt(object obj, int defaultvalue)
        {
            int result = defaultvalue;
            int.TryParse(obj != null ? obj.ToString() : defaultvalue.ToString(), out result);
            return result;
        }

        private void UpdateTonKho()
        {
            string str1 = "";
            string str2 = "";
            string str3 = "";
            string strlo = "";
            for (int index = 0; index < StartUpTrans.DsTrans.Tables[1].DefaultView.Count; ++index)
            {
                if (this.ParseInt(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["vt_ton_kho"], 0) == 1)
                {
                    str1 = str1 + ";" + StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_kho_i"].ToString().Trim();
                    str2 = str2 + ";" + StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_vt"].ToString().Trim();
                    str3 = str3 + ";" + StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_vv_i"].ToString().Trim();
                    strlo = strlo + ";" + StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_lo"].ToString().Trim();
                }
                else
                    StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ton13"] = (object)DBNull.Value;
            }
            if (!string.IsNullOrEmpty(str1) && !string.IsNullOrEmpty(str2))
            {
                string ma_kho = str1.Substring(1);
                string ma_vt = str2.Substring(1);
                string ma_vv = str3.Substring(1);
                string ma_lo = strlo.Substring(1);
                DataTable listTon13 = StartUp.M_QL_LO_CK.ToString() != "1" ? InFuncLib.GetListTon13(StartupBase.SasObj, ma_kho, ma_vt, ma_vv) : InFuncLib.GetListTon13Lo(StartupBase.SasObj, ma_kho, ma_vt, ma_vv, ma_lo);
                if (listTon13 != null && listTon13.Rows.Count > 0)
                {
                    for (int index = 0; index < listTon13.Rows.Count; ++index)
                    {
                        string str4 = listTon13.Rows[index]["ma_kho"].ToString().Trim();
                        listTon13.Rows[index]["ma_kho"] = (object)str4;
                        string str5 = listTon13.Rows[index]["ma_vt"].ToString().Trim();
                        listTon13.Rows[index]["ma_vt"] = (object)str5;
                        string str6 = listTon13.Rows[index]["ma_vv"].ToString().Trim();
                        listTon13.Rows[index]["ma_vv"] = (object)str6;
                        if (StartUp.M_QL_LO_CK.ToString().Trim() == "1")
                        {
                            string str7 = listTon13.Rows[index]["ma_lo"].ToString().Trim();
                            listTon13.Rows[index]["ma_lo"] = (object)str7;
                        }
                    }
                    listTon13.AcceptChanges();
                }
                if (listTon13 != null)
                {
                    for (int index = 0; index < StartUpTrans.DsTrans.Tables[1].DefaultView.Count; ++index)
                    {
                        string str4 = StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_kho_i"].ToString().Trim();
                        string str5 = StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_vt"].ToString().Trim();
                        string str6 = StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_vv_i"].ToString().Trim();
                        string str7 = StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ma_lo"].ToString().Trim();
                        SqlCommand sqlcmd = new SqlCommand("exec [CheckTonvv] @Ma_kho");
                        sqlcmd.Parameters.Add("@Ma_kho", SqlDbType.VarChar).Value = (object)str4;
                        if (this.ParseInt(StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0].Rows[0][0], 0) == 0)
                            str6 = "";
                        DataRow[] dataRowArray = StartUp.M_QL_LO_CK.ToString() != "1" ? listTon13.Select("ma_kho LIKE '" + str4 + "' AND ma_vt LIKE '" + str5 + "' AND ma_vv LIKE '" + str6 + "'") : listTon13.Select("ma_kho LIKE '" + str4 + "' AND ma_vt LIKE '" + str5 + "' AND ma_vv LIKE '" + str6 + "' AND ma_lo LIKE '" + str7 + "'");
                        StartUpTrans.DsTrans.Tables[1].DefaultView[index]["ton13"] = dataRowArray.Length <= 0 ? (object)0 : dataRowArray[0]["ton13"];
                    }
                }
            }
            StartUpTrans.DsTrans.Tables[1].AcceptChanges();
        }

        public void CanBangTien()
        {
            Decimal result1 = new Decimal(0);
            Decimal result2 = new Decimal(0);
            Decimal result3 = new Decimal(0);
            Decimal result4 = new Decimal(0);
            Decimal result5 = new Decimal(1);
            StartUpTrans.DsTrans.Tables[0].AcceptChanges();
            StartUpTrans.DsTrans.Tables[1].AcceptChanges();
            if (StartUp.M_KM_CK == 1)
                StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "km_ck = 0 AND stt_rec = '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString() + "'";
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien_nt2"].ToString(), out result1);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien2"].ToString(), out result2);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[1].Compute("sum(tien_nt2)", StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter).ToString(), out result3);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[1].Compute("sum(tien2)", StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter).ToString(), out result4);
            Decimal.TryParse(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ty_gia"].ToString(), out result5);
            StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien2"] = (object)SysFunc.Round(result1 * result5, StartUpTrans.M_ROUND);
            for (int index = 0; index < StartUpTrans.DsTrans.Tables[1].DefaultView.Count; ++index)
            {
                if (this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tien_nt2"], new Decimal(0)) != new Decimal(0))
                {
                    StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tien2"] = (object)SysFunc.Round(this.ParseDecimal(StartUpTrans.DsTrans.Tables[1].DefaultView[index]["tien2"], new Decimal(0)) + (this.ParseDecimal(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["t_tien2"], new Decimal(0)) - result4), StartUpTrans.M_ROUND);
                    break;
                }
            }
            this.Sum_ALL();
            if (StartUp.M_KM_CK == 1)
                StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + StartUpTrans.DsTrans.Tables[0].Rows[FrmSOCTPNF.iRow]["stt_rec"].ToString() + "'";
            StartUpTrans.DsTrans.Tables[0].AcceptChanges();
            StartUpTrans.DsTrans.Tables[1].AcceptChanges();
        }

        private void txtGc_thue_PreviewKeyDown(object sender, KeyEventArgs e)
        {
        }

        private void txtTk_thue_no_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (!FrmSOCTPNF.IsInEditMode.Value || (this.txtTk_thue_no.RowResult == null || string.IsNullOrEmpty(this.txtTk_thue_no.Text.Trim())))
                return;
            StartUpTrans.DsTrans.Tables[0].DefaultView[0]["tk_thue_no_cn"] = this.txtTk_thue_no.RowResult["tk_cn"];
        }

        private void txtMa_kh2_GotFocus(object sender, RoutedEventArgs e)
        {
            if (!(StartUpTrans.DsTrans.Tables[0].DefaultView[0]["tk_thue_no_cn"].ToString() == "0"))
                return;
            (this.Toolbar.FindName("btnSave") as SasVoucherLib.ToolBarButton).Focus();
        }

        private void txtMa_bp_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (!FrmSOCTPNF.IsInEditMode.Value)
                return;
            if (this.txtMa_bp.RowResult != null)
            {
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_bp"] = (object)this.txtMa_bp.RowResult["ten_bp"].ToString();
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_bp2"] = (object)this.txtMa_bp.RowResult["ten_bp2"].ToString();
            }
            else
            {
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_bp"] = (object)"";
                StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ten_bp2"] = (object)"";
            }
        }

        private void Post()
        {
            string format = "exec [dbo].{0} @stt_rec";
            SqlCommand sqlcmd = new SqlCommand(StartUpTrans.Post_store == null || StartUpTrans.Post_store.Length <= 2 ? string.Format(format, (object)"[SOCTPNF-Post]") : string.Format(format, (object)StartUpTrans.Post_store[2]));
            sqlcmd.Parameters.Add("@stt_rec", SqlDbType.VarChar).Value = (object)StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
            StartupBase.SasObj.ExcuteNonQuery(sqlcmd);
        }

        private void txtNhom_hang_KeyDown(object sender, KeyEventArgs e)
        {
        }

        private void txtMa_kh2_KeyDown(object sender, KeyEventArgs e)
        {
            if (!Keyboard.IsKeyDown(Key.Return))
                return;
            (this.Toolbar.FindName("btnSave") as SasVoucherLib.ToolBarButton).Focus();
            e.Handled = true;
        }

        private void btnSoHD_Click(object sender, RoutedEventArgs e)
        {
            if (this.IsEditMode)
            {
                int num1 = (int)ExMessageBox.Show(960, StartupBase.SasObj, "Phải lưu chứng từ rồi mới phân bổ cho các hóa đơn!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else if (!StartUpTrans.DsTrans.Tables[0].DefaultView[0]["status"].ToString().Equals("2"))
            {
                int num2 = (int)ExMessageBox.Show(965, StartupBase.SasObj, "Phải ghi vào sổ cái rồi mới phân bổ cho hóa đơn!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
            {
                string stt_rec = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
                object obj = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ngay_ct"];
                PbInfo pbInfo = new PbInfo(obj, obj, (object)"", "", "");
                pbInfo.TitleView = "Phan bo";
                Arttpb.StartUp.Procedure = StartUpTrans.CommandInfo["parameter"].ToString().Split(';');
                new Arttpb.StartUp().Pb_tt(stt_rec, (IPhanbo)pbInfo);
                this.Dispatcher.BeginInvoke((Delegate)new Action(() =>
               {
                   SqlCommand sqlcmd = new SqlCommand("SELECT so_ct_tt FROM " + StartUpTrans.DmctInfo["m_phdbf"].ToString() + " WHERE stt_rec = @Stt_rec");
                   sqlcmd.Parameters.Add("@stt_rec", SqlDbType.VarChar, 50).Value = (object)stt_rec;
                   DataSet dataSet = StartupBase.SasObj.ExcuteReader(sqlcmd);
                   if (dataSet != null && dataSet.Tables.Count > 0 && dataSet.Tables[0].Rows.Count > 0)
                       this.lblSo_ct_tt.Text = dataSet.Tables[0].Rows[0][0].ToString();
                   else
                       this.lblSo_ct_tt.Text = "";
               }), DispatcherPriority.Background);
            }
        }

        private void GrdCt_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (!FrmSOCTPNF.IsInEditMode.Value)
                return;
            switch (e.Key)
            {
                case Key.Up:
                    if (Keyboard.Modifiers != ModifierKeys.Control)
                        break;
                    this.MoveUp((DataRecord)this.GrdCt.ActiveRecord);
                    break;
                case Key.Down:
                    if (Keyboard.Modifiers != ModifierKeys.Control)
                        break;
                    this.MoveDown((DataRecord)this.GrdCt.ActiveRecord);
                    break;
            }
        }
    }
}
