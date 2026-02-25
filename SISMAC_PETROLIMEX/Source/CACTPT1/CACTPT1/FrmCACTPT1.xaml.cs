using ArapLib;
using Arttpb;
using CatgLib;
using Infragistics.Windows.Controls;
using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
using Infragistics.Windows.Editors;
using SasControls;
using SasControls.ControlLib;
using SasDefine;
using SasErrorLib;
using SasFormBrowes;
using SasVoucherLib;
using SasLib;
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

namespace CACTPT1
{
    public partial class FrmCACTPT1 : FormTrans, IPhValue
    {
        public static int iRow = 0;
        public int iOldRow = 0;
        private bool isF8 = false;
        private bool txtDiaChiFocusable = true;
        public static CodeValueBindingObject IsInEditModeThue;
        public static CodeValueBindingObject IsInEditMode;
        public static CodeValueBindingObject IsTheodoipt;
        public static CodeValueBindingObject IsSUA_MANT_PTC;
        private CodeValueBindingObject Voucher_Ma_nt0;
        private CodeValueBindingObject Voucher_Lan0;
        private CodeValueBindingObject IsCheckedSua_tggs;
        private CodeValueBindingObject IsCheckedSua_tien;
        private CodeValueBindingObject Ty_Gia_ValueChange;
        private CodeValueBindingObject Ma_GD_Value;
        private CodeValueBindingObject Loai_tg;
        private CodeValueBindingObject Ip_tien_hd;
        private DataSet DsVitual;
        private DataSet dsCheckData;

        public FrmCACTPT1()
        {
            this.InitializeComponent();
            this.txtMa_gd_TextChanged((object)null, (TextChangedEventArgs)null);
            this.Loaded += new RoutedEventHandler(this.FormTrans_Loaded);
            this.LanguageProvider.Language = StartUpTrans.M_LAN;
            this.BindingSasObj = StartupBase.SasObj;
            this.txtMa_qs.Filter = !(StartUpTrans.Ma_ct == "BC1") ? "ma_cts like '%PT1%' and status = 1" : "ma_cts like '%BC1%' and status = 1";
            this.C_QS = this.txtMa_qs;
            this.C_NgayHT = this.txtNgay_ct;
            this.C_So_ct = this.txtSo_ct;
            this.C_Ma_nt = this.cbMa_nt;
            if (!StartupBase.SasObj.VersionInfo.Rows[0]["product_code"].ToString().Equals("FK") && (StartUp.dtRegInfo == null || !StartUp.dtRegInfo.Rows[18]["content"].ToString().Trim().Equals("FK")))
                return;
            this.btnSoHD.Visibility = Visibility.Collapsed;
            this.lblSo_ct_tt.Visibility = Visibility.Collapsed;
            this.ChkSua_tggs.Visibility = Visibility.Collapsed;
        }

        private void FormTrans_Loaded(object sender, RoutedEventArgs e)
        {
            try
            {
                FormTrans.currActionTask = ActionTask.View;
                if (this.PhData.Rows.Count > 1)
                    FrmCACTPT1.iRow = this.PhData.Rows.Count - 1;
                FrmCACTPT1.IsInEditMode = (CodeValueBindingObject)this.FormMain.FindResource((object)"IsInEditMode");
                this.Voucher_Ma_nt0 = (CodeValueBindingObject)this.FormMain.FindResource((object)"Voucher_Ma_nt0");
                this.Voucher_Lan0 = (CodeValueBindingObject)this.FormMain.FindResource((object)"Voucher_Lan0");
                this.IsCheckedSua_tggs = (CodeValueBindingObject)this.FormMain.FindResource((object)"IsCheckedSua_tggs");
                this.IsCheckedSua_tien = (CodeValueBindingObject)this.FormMain.FindResource((object)"IsCheckedSua_tien");
                FrmCACTPT1.IsInEditModeThue = (CodeValueBindingObject)this.FormMain.FindResource((object)"IsInEditModeThue");
                this.Ty_Gia_ValueChange = (CodeValueBindingObject)this.FormMain.FindResource((object)"Ty_Gia_ValueChange");
                this.Ma_GD_Value = (CodeValueBindingObject)this.FormMain.FindResource((object)"Ma_GD_Value");
                this.Loai_tg = (CodeValueBindingObject)this.FormMain.FindResource((object)"Loai_tg");
                this.Ip_tien_hd = (CodeValueBindingObject)this.FormMain.FindResource((object)"Ip_tien_hd");
                this.Ip_tien_hd.Text = StartUp.M_IP_TIEN_HD;
                FrmCACTPT1.IsTheodoipt = (CodeValueBindingObject)this.FormMain.FindResource((object)"IsTheodoipt");
                FrmCACTPT1.IsTheodoipt.Text = StartUp.M_CA_THEO_DOI_PT;
                FrmCACTPT1.IsTheodoipt.Value = StartUp.M_CA_THEO_DOI_PT == "1";

                FrmCACTPT1.IsSUA_MANT_PTC = (CodeValueBindingObject)this.FormMain.FindResource((object)"IsSUA_MANT_PTC");
                FrmCACTPT1.IsSUA_MANT_PTC.Text = StartUp.M_CA_THEO_DOI_PT;
                FrmCACTPT1.IsSUA_MANT_PTC.Value = StartUp.M_SUA_MANT_PTC == "1";

                this.txtMa_gd.Filter = string.Format("ma_ct = '{0}' and status = 1 ", (object)StartUpTrans.Ma_ct);
                this.txtMa_qs.Filter = string.Format("ma_cts like '%{0}%' and status = 1 ", (object)StartUpTrans.Ma_ct);
                this.SetBinding(FormTrans.IsEditModeProperty, (BindingBase)new Binding("Value")
                {
                    Source = (object)FrmCACTPT1.IsInEditMode,
                    Mode = BindingMode.OneWay
                });
                this.M_LAN = StartupBase.SasObj.GetOption("M_LAN").ToString();
                this.GrdCt.Lan = this.M_LAN;
                this.Voucher_Lan0.Value = this.M_LAN.Equals("V");
                FreeCodeFieldLib.InitFreeCodeField(this.BindingSasObj, (BasicGridView)this.Grdhd, StartUpTrans.Ma_ct, 1);
                FreeCodeFieldLib.InitFreeCodeField(this.BindingSasObj, (BasicGridView)this.GrdCt, StartUpTrans.Ma_ct, 1);
                if (this.PhData.Rows.Count > 0)
                {
                    this.PhView.RowFilter = "stt_rec= '" + this.Stt_rec + "'";
                    this.CtView.RowFilter = "stt_rec= '" + this.Stt_rec + "'";
                    this.GrdLayout00.DataContext = (object)this.PhView;
                    this.GrdCt.DataSource = (IEnumerable)this.CtView;
                    this.Grdhd.DataSource = (IEnumerable)this.CtView;
                    this.txtStatus.ItemsSource = (IEnumerable)StartUpTrans.tbStatus.DefaultView;
                    if (StartUpTrans.tbStatus.DefaultView.Count == 1)
                        this.txtStatus.IsEnabled = false;
                    this.PhView.ListChanged += new ListChangedEventHandler(this.phValue_ListChanged);
                    this.CtView.ListChanged += new ListChangedEventHandler(this.DefaultView_ListChanged);
                    this.IsCheckedSua_tggs.Value = this.PhView[0]["sua_tggs"].ToString() == "1";
                    this.IsCheckedSua_tien.Value = this.PhView[0]["sua_tien"].ToString() == "1";
                    this.Ty_Gia_ValueChange.Value = true;
                    this.Loai_tg.Text = this.PhView[0]["loai_tg"].ToString();
                }
                this.Voucher_Ma_nt0.Text = this.PhView[0]["ma_nt"].ToString();
                this.Voucher_Ma_nt0.Value = this.PhView[0]["ma_nt"].ToString().Equals(this.M_Ma_nt0);
                this.Ma_GD_Value.Text = this.PhView[0]["ma_gd"].ToString();
                this.Ma_GD_Value.Value = this.txtMa_gd.Text.Equals("8");
                this.SetStatusVisibleField();
                if (FormTrans.SasO.GetOption("M_CDKH13").ToString().Trim() != "1")
                    this.txtSoDuKH.Visibility = this.tblSoDuKH.Visibility = Visibility.Hidden;
                this.LoadDataDu13();
                this.SetFocusToolbar();
                if (!this.Grdhd.FieldLayouts[0].Fields.Any<Field>((Func<Field, bool>)(x => x.Name == "ma_vv_i")))
                    return;
                this.Grdhd.FieldLayouts[0].Fields["ma_vv_i"].Settings.AllowEdit = new bool?(false);
                this.Grdhd.FieldLayouts[0].Fields["ma_vv_i"].Settings.EditorStyle = (Style)null;
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void phValue_ListChanged(object sender, ListChangedEventArgs e)
        {
            this.IsCheckedSua_tggs.Value = this.PhView[0]["sua_tggs"].ToString() == "1";
        }

        private void DefaultView_ListChanged(object sender, ListChangedEventArgs e)
        {
            try
            {
            }
            catch (Exception ex)
            {
            }
        }

        private void V_Truoc()
        {
            if (FrmCACTPT1.iRow <= 1)
                return;
            --FrmCACTPT1.iRow;
            this.PhView.RowFilter = "stt_rec= '" + this.Stt_rec + "'";
            this.CtView.RowFilter = "stt_rec= '" + this.Stt_rec + "'";
            this.Voucher_Ma_nt0.Text = this.PhView[0]["ma_nt"].ToString();
            this.Voucher_Ma_nt0.Value = this.PhView[0]["ma_nt"].ToString().Equals(this.M_Ma_nt0);
            this.SetStatusVisibleField();
        }

        private void V_Sau()
        {
            if (FrmCACTPT1.iRow >= this.PhData.Rows.Count - 1)
                return;
            ++FrmCACTPT1.iRow;
            this.PhView.RowFilter = "stt_rec= '" + this.Stt_rec + "'";
            this.CtView.RowFilter = "stt_rec= '" + this.Stt_rec + "'";
            this.Voucher_Ma_nt0.Text = this.PhView[0]["ma_nt"].ToString();
            this.Voucher_Ma_nt0.Value = this.PhView[0]["ma_nt"].ToString().Equals(this.M_Ma_nt0);
            this.SetStatusVisibleField();
        }

        private void V_Dau()
        {
            FrmCACTPT1.iRow = this.PhData.Rows.Count < 2 ? 0 : 1;
            this.PhView.RowFilter = "stt_rec= '" + this.Stt_rec + "'";
            this.CtView.RowFilter = "stt_rec= '" + this.Stt_rec + "'";
            this.Voucher_Ma_nt0.Text = this.PhView[0]["ma_nt"].ToString();
            this.Voucher_Ma_nt0.Value = this.PhView[0]["ma_nt"].ToString().Equals(this.M_Ma_nt0);
            this.SetStatusVisibleField();
        }

        private void V_Cuoi()
        {
            FrmCACTPT1.iRow = this.PhData.Rows.Count - 1;
            this.PhView.RowFilter = "stt_rec= '" + this.Stt_rec + "'";
            this.CtView.RowFilter = "stt_rec= '" + this.Stt_rec + "'";
            this.Voucher_Ma_nt0.Text = this.PhView[0]["ma_nt"].ToString();
            this.Voucher_Ma_nt0.Value = this.PhView[0]["ma_nt"].ToString().Equals(this.M_Ma_nt0);
            this.SetStatusVisibleField();
        }

        private void V_Huy()
        {
            FrmCACTPT1.IsInEditMode.Value = false;
            if (this.DsVitual != null && this.PhData.Rows.Count > 0)
            {
                switch (FormTrans.currActionTask)
                {
                    case ActionTask.Add:
                    case ActionTask.Copy:
                        this.V_Xoa();
                        if (this.PhData.Rows.Count > 0)
                        {
                            FrmCACTPT1.iRow = this.iOldRow;
                            this.PhView.RowFilter = "stt_rec= '" + this.Stt_rec + "'";
                            this.CtView.RowFilter = "stt_rec= '" + this.Stt_rec + "'";
                            break;
                        }
                        break;
                    case ActionTask.Edit:
                        FormTrans.currActionTask = ActionTask.View;
                        string stt_rec = this.PhView[0]["stt_rec"].ToString();
                        this.PhView.RowFilter = "stt_rec= '" + this.PhData.Rows[0]["stt_rec"].ToString() + "'";
                        this.CtView.RowFilter = "stt_rec= '" + this.PhData.Rows[0]["stt_rec"].ToString() + "'";
                        if (this.CtData.Rows.Count > 0)
                        {
                            foreach (DataRow row in this.CtData.Select("stt_rec='" + stt_rec + "'"))
                                this.CtData.Rows.Remove(row);
                        }
                        this.PhData.Rows.RemoveAt(FrmCACTPT1.iRow);
                        DataRow row1 = this.PhData.NewRow();
                        row1.ItemArray = this.DsVitual.Tables[0].Rows[0].ItemArray;
                        this.PhData.Rows.InsertAt(row1, FrmCACTPT1.iRow);
                        this.PhView.RowFilter = "stt_rec= '" + stt_rec + "'";
                        this.CtView.RowFilter = "stt_rec= '" + stt_rec + "'";
                        this.CtData.Merge(this.DsVitual.Tables[1]);
                        this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
                       {
                           if (!this.Ma_GD_Value.Text.Equals("1"))
                               return;
                           int num = (int)StartupBase.SasObj.UserInfo.Rows[0]["user_id"];
                           stt_rec = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
                           StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
                           StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_ct"].ToString();
                       }));
                        break;
                }
            }
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
           {
               this.cbMa_nt.SearchInit();
               this.cbMa_nt.IsDataChanged = true;
               this.cbMa_nt_PreviewLostFocus((object)this.cbMa_nt, (KeyboardFocusChangedEventArgs)null);
           }));
        }

        private void V_Xoa()
        {
            if (string.IsNullOrEmpty(this.PhView[0]["stt_rec"].ToString().Trim()))
                return;
            FormTrans.currActionTask = ActionTask.Delete;
            try
            {
                string _stt_rec = this.PhView[0]["stt_rec"].ToString();
                string maGd = this.Ma_gd;
                string maNt = this.Ma_nt;
                StartUpTrans.UpdateTkSd13(1, 0);
                StartUp.DeleteVoucher(_stt_rec);
                this.PhView.RowFilter = "stt_rec= '" + this.PhData.Rows[0]["stt_rec"].ToString() + "'";
                this.CtView.RowFilter = "stt_rec= '" + this.PhData.Rows[0]["stt_rec"].ToString() + "'";
                this.PhData.Rows.RemoveAt(FrmCACTPT1.iRow);
                if (this.CtData.Rows.Count > 0)
                {
                    DataRow[] dataRowArray = this.CtData.Select("stt_rec='" + _stt_rec + "'");
                    if (maGd == "1")
                    {
                        foreach (DataRow dataRow in dataRowArray)
                        {
                            SqlCommand sqlcmd = new SqlCommand("[CACTPT1-Post];25");
                            sqlcmd.CommandType = CommandType.StoredProcedure;
                            sqlcmd.Parameters.Add("@Stt_rec", SqlDbType.NVarChar).Value = (object)_stt_rec;
                            sqlcmd.Parameters.Add("@Stt_rec_tt", SqlDbType.NVarChar).Value = dataRow["stt_rec_tt"];
                            FormTrans.SasO.ExcuteReader(sqlcmd);
                        }
                    }
                    foreach (DataRow row in dataRowArray)
                        this.CtData.Rows.Remove(row);
                }
                if (this.PhData.Rows.Count > 0)
                {
                    FrmCACTPT1.iRow = FrmCACTPT1.iRow > this.PhData.Rows.Count - 1 ? FrmCACTPT1.iRow - 1 : FrmCACTPT1.iRow;
                    this.PhView.RowFilter = "stt_rec= '" + this.Stt_rec + "'";
                    this.CtView.RowFilter = "stt_rec= '" + this.Stt_rec + "'";
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            FormTrans.currActionTask = ActionTask.View;
        }

        private void V_In()
        {
            try
            {
                StartUp.In();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void V_Copy()
        {
            if (!SysFunc.CheckValidNgayKs(StartupBase.SasObj, new DateTime?(DateTime.Now.Date)) || string.IsNullOrEmpty(this.PhView[0]["stt_rec"].ToString().Trim()))
                return;
            FormTrans.currActionTask = ActionTask.Copy;
            FrmCACTPT1Copy frmCactpT1Copy = new FrmCACTPT1Copy();
            frmCactpT1Copy.Closed += new EventHandler(this._formcopy_Closed);
            frmCactpT1Copy.ShowDialog();
        }

        private void _formcopy_Closed(object sender, EventArgs e)
        {
            if (!(sender as FrmCACTPT1Copy).isCopy)
                return;
            string str = DataProvider.NewTrans(StartupBase.SasObj, StartUpTrans.Ma_ct, StartUpTrans.Ws_Id);
            if (!string.IsNullOrEmpty(str))
            {
                this.DsVitual = StartUpTrans.DsTrans.Copy();
                DataRow row1 = this.PhData.NewRow();
                row1.ItemArray = this.PhData.Rows[FrmCACTPT1.iRow].ItemArray;
                row1["stt_rec"] = (object)str;
                row1["stt_rec_hd"] = (object)"";
                row1["ngay_ct"] = (object)FrmCACTPT1Copy.ngay_ct;
                if (StartUpTrans.M_ngay_lct.Equals("0"))
                    row1["ngay_lct"] = (object)FrmCACTPT1Copy.ngay_ct;
                row1["ma_qs"] = (object)this.GetDMQS(this.BindingSasObj, StartUpTrans.Ma_ct, Convert.ToDateTime(row1["ngay_ct"]), StartUpTrans.M_User_Id, row1["ma_qs"].ToString().Trim());
                row1["so_ct"] = !(row1["ma_qs"].ToString().Trim() != "") ? (object)"" : (object)this.GetNewSoct(StartupBase.SasObj, row1["ma_qs"].ToString());
                row1["so_cttmp"] = row1["so_ct"];
                row1["so_ct_tt"] = (object)"";
                this.PhData.Rows.Add(row1);
                if (this.CtView.Count > 0)
                {
                    foreach (DataRow dataRow in this.CtData.Select("stt_rec='" + this.PhView[0]["stt_rec"].ToString() + "'"))
                    {
                        DataRow row2 = this.CtData.NewRow();
                        row2.ItemArray = dataRow.ItemArray;
                        row2["stt_rec"] = (object)str;
                        this.CtData.Rows.Add(row2);
                    }
                }
                this.iOldRow = FrmCACTPT1.iRow;
                FrmCACTPT1.iRow = this.PhData.Rows.Count - 1;
                this.PhView.RowFilter = "stt_rec= '" + str + "'";
                this.CtView.RowFilter = "stt_rec= '" + str + "'";
                FrmCACTPT1.IsInEditMode.Value = true;
                this.SetStatusVisibleField();
                this.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (Delegate)new Action(() => this.txtMa_kh.IsFocus = true));
            }
        }

        private void NewRowCt()
        {
            DataRow dataRow = this.CtData.NewRow();
            dataRow["stt_rec"] = this.PhView[0]["stt_rec"];
            int result = 0;
            int num1 = 0;
            if (this.GrdCt.Records.Count > 0)
            {
                string str = this.CtData.AsEnumerable().Where<DataRow>((Func<DataRow, bool>)(b => b.Field<string>("stt_rec") == this.PhView[0]["stt_rec"].ToString())).Max<DataRow, string>((Func<DataRow, string>)(x => x.Field<string>("stt_rec0")));
                if (str != null)
                    int.TryParse(str.ToString(), out result);
            }
            int num2 = (result >= num1 ? result : num1) + 1;
            dataRow["stt_rec0"] = (object)string.Format(StartupBase.SasObj.GetSysvar("M_FORMAT_stt_rec0").ToString(), (object)num2);
            dataRow["tien_nt"] = (object)0;
            dataRow["tien"] = (object)0;
            dataRow["ty_giahtf2"] = (object)0;
            dataRow["ty_gia_ht2"] = (object)0;
            int count = this.CtView.Count;
            dataRow["dien_giaii"] = count <= 0 ? this.PhView[0].Row["dien_giai"] : (this.CtView[count - 1].Row["dien_giaii"].ToString() == "" ? (object)this.PhView[0]["dien_giai"].ToString() : (object)this.CtView[count - 1].Row["dien_giaii"].ToString());
            FreeCodeFieldLib.CarryFreeCodeFields(StartupBase.SasObj, StartUpTrans.Ma_ct, this.CtView, dataRow, 1);
            this.CtData.Rows.Add(dataRow);
        }

        private bool GrdCt_AddNewRecord(object sender, EditModeEndedEventArgs e)
        {
            this.NewRowCt();
            return true;
        }

        private DataRecord CalculateHd2(DataRecord record)
        {
            Decimal num1;
            Decimal num2;
            if (record.Cells["thue_suat"].Value != DBNull.Value)
            {
                num1 = new Decimal(0);
                num2 = new Decimal(0);
                Decimal num3 = new Decimal(0);
                Decimal num4 = new Decimal(0);
                Decimal dec1 = FNum.ToDec(record.Cells["thue_suat"].Value);
                Decimal dec2 = FNum.ToDec(record.Cells["tt_nt"].Value);
                Decimal dec3 = FNum.ToDec((object)this.txtTy_gia.nValue);
                Decimal num5 = dec2 / Decimal.Add(dec1 / new Decimal(100),1);
                Decimal num6 = this.cbMa_nt.Text.Trim().Equals(this.M_Ma_nt0.Trim()) ? SysFunc.Round(num5, this.M_Round) : SysFunc.Round(num5, this.M_Round_nt);
                record.Cells["tien_nt"].Value = (object)num6;
                record.Cells["thue_nt"].Value = (object)(dec2 - num6);
                if (!this.cbMa_nt.Text.Trim().Equals(this.M_Ma_nt0.Trim()))
                {
                    Decimal num7 = SysFunc.Round(num6 * dec3, this.M_Round);
                    if (num7 > new Decimal(0))
                    {
                        Decimal num8 = new Decimal(0);
                        Decimal num9 = new Decimal(0);
                        Decimal num10 = new Decimal(0);
                        Decimal num11 = new Decimal(0);
                        Decimal num12 = new Decimal(0);
                        Decimal num13 = SysFunc.Round(num7 * dec1 / new Decimal(100), this.M_Round);
                        Decimal num14 = SysFunc.Round(dec2 * dec3, this.M_Round);
                        Decimal num15 = num14 - (num7 + num13);
                        Decimal num16 = SysFunc.Round(num15 / Decimal.Add(dec1 / new Decimal(100),1), this.M_Round);
                        Decimal num17 = num15 - num16;
                        record.Cells["tien"].Value = (object)(num7 + num16);
                        record.Cells["thue"].Value = (object)(num13 + num17);
                        record.Cells["tt"].Value = (object)num14;
                    }
                }
                else
                {
                    record.Cells["tien"].Value = (object)num6;
                    record.Cells["thue"].Value = (object)(dec2 - num6);
                    record.Cells["tt"].Value = (object)dec2;
                }
            }
            else
            {
                num2 = new Decimal(0);
                Decimal num3 = new Decimal(0);
                num1 = new Decimal(0);
                Decimal dec1 = FNum.ToDec(record.Cells["tt_nt"].Value);
                Decimal dec2 = FNum.ToDec(record.Cells["thue_nt"].Value);
                Decimal num4 = dec1 - dec2;
                record.Cells["tien_nt"].Value = (object)num4;
                if (!this.cbMa_nt.Text.Trim().Equals(this.M_Ma_nt0.Trim()))
                {
                    Decimal num5 = new Decimal(0);
                    Decimal num6 = SysFunc.Round(this.txtTy_gia.nValue * num4, this.M_Round);
                    if (num6 > new Decimal(0))
                    {
                        Decimal result = new Decimal(0);
                        record.Cells["tien"].Value = (object)num6;
                        if (record.Cells["thue"].Value != DBNull.Value)
                            Decimal.TryParse(record.Cells["thue"].Value.ToString(), out result);
                        record.Cells["tt"].Value = (object)(num6 + result);
                    }
                }
                else
                {
                    record.Cells["tien"].Value = (object)num4;
                    record.Cells["thue"].Value = (object)dec2;
                    record.Cells["tt"].Value = (object)dec1;
                }
            }
            return record;
        }

        public string GetLoaiTk(AutoCompleteTextBox txt)
        {
            return txt.RowResult.Table.Columns.Contains("loai_cl_co") ? txt.RowResult["loai_cl_co"].ToString().Trim() : StartupBase.SasObj.ExcuteScalar(new SqlCommand("SELECT loai_cl_co FROM dmtk WHERE tk = '" + txt.Text.Trim() + "'")).ToString().Trim();
        }

        private void GrdCt_EditModeEnded(object sender, EditModeEndedEventArgs e)
        {
            try
            {
                if (!FrmCACTPT1.IsInEditMode.Value || this.GrdCt.ActiveCell == null || this.CtView.Count <= this.GrdCt.ActiveRecord.Index || this.CtData.GetChanges(DataRowState.Deleted) != null)
                    return;
                Decimal num1;
                switch (e.Cell.Field.Name)
                {
                    case "tk_i":
                        AutoCompleteTextBox autoCompleteControl1 = ControlFunction.GetAutoCompleteControl(e.Editor as ControlHostEditor);
                        if (autoCompleteControl1.RowResult == null)
                            break;
                        if (this.M_LAN.ToUpper().Equals("V"))
                            e.Cell.Record.Cells["ten_tk_i"].Value = autoCompleteControl1.RowResult["ten_tk"];
                        else
                            e.Cell.Record.Cells["ten_tk_i2"].Value = autoCompleteControl1.RowResult["ten_tk2"];
                        if (e.Cell.DataPresenter.FieldLayouts[0].Fields.Any<Field>((Func<Field, bool>)(x => x.Name == "loai_cl_co")))
                            e.Cell.Record.Cells["loai_cl_co"].Value = (object)this.GetLoaiTk(autoCompleteControl1);
                        break;
                    case "ma_kh_i":
                        AutoCompleteTextBox autoCompleteControl2 = ControlFunction.GetAutoCompleteControl(e.Editor as ControlHostEditor);
                        if (autoCompleteControl2.RowResult == null)
                            break;
                        if (this.M_LAN.ToUpper().Equals("V"))
                            e.Cell.Record.Cells["ten_kh_i"].Value = autoCompleteControl2.RowResult["ten_kh"];
                        else
                            e.Cell.Record.Cells["ten_kh_i2"].Value = autoCompleteControl2.RowResult["ten_kh2"];
                        break;
                    case "tien_nt":
                        bool? isChecked = this.ChkSuaTien.IsChecked;
                        if (!isChecked.Value && !string.IsNullOrEmpty(e.Editor.Text))
                        {
                            num1 = new Decimal(0);
                            Decimal num2 = new Decimal(0);
                            Decimal num3 = new Decimal(0);
                            Decimal dec = FNum.ToDec((object)this.txtTy_gia.nValue);
                            Decimal num4 = FNum.ToDec((e.Cell.Record.DataItem as DataRowView)["ty_gia_ht2"]);
                            Decimal nValue = (e.Editor as NumericTextBox).nValue;
                            Decimal num5 = SysFunc.Round(dec * nValue, this.M_Round);
                            string str = this.PhView[0]["ma_gd"].ToString();
                            string[] strArray = new string[5]
                            {
                                "3",
                                "4",
                                "6",
                                "7",
                                "5"
                            };
                            switch (this.PhView[0]["ma_gd"].ToString())
                            {
                                case "1":
                                case "2":
                                case "3":
                                case "8":
                                case "9":
                                    if (((IEnumerable<string>)strArray).Contains<string>(str))
                                    {
                                        e.Cell.Record.Cells["ty_giahtf2"].Value = this.txtTy_gia.Value;
                                        (e.Cell.Record.DataItem as DataRowView)["ty_gia_ht2"] = (object)this.txtTy_gia.nValue;
                                        num4 = dec;
                                    }
                                    isChecked = this.ChkSuaTien.IsChecked;
                                    if (!isChecked.Value && !this.PhView[0]["ma_nt"].ToString().ToUpper().Trim().Equals(this.M_Ma_nt0.ToUpper().Trim()))
                                    {
                                        e.Cell.Record.Cells["tien"].Value = (object)SysFunc.Round(num4 * nValue, this.M_Round);
                                        e.Cell.Record.Cells["tien_tt"].Value = (object)SysFunc.Round(dec * nValue, this.M_Round);
                                    }
                                    this.Tinh_tien_cltg(e.Cell.Record);
                                    break;
                                default:
                                    e.Cell.Record.Cells["tien"].Value = (object)num5;
                                    break;
                            }
                        }
                        this.UpdateTotalHT();
                        break;
                    case "ty_giahtf2":
                        if (this.ChkSuaTien.IsChecked.Value)
                            break;
                        int num6;
                        if (!string.IsNullOrEmpty(e.Editor.Text))
                            num6 = this.PhView[0]["ma_gd"].ToString().IndexOfAny(new char[2]
                            {
                                '2',
                                '9'
                            }) < 0 ? 1 : 0;
                        else
                            num6 = 1;
                        if (num6 == 0)
                        {
                            num1 = new Decimal(0);
                            Decimal num2 = new Decimal(0);
                            Decimal dec = FNum.ToDec(e.Cell.Record.Cells["tien_nt"].Value);
                            Decimal num3 = SysFunc.Round((e.Editor as ExRateTextBox).nValue * dec, this.M_Round);
                            e.Cell.Record.Cells["tien"].Value = (object)num3;
                        }
                        this.Tinh_tien_cltg(e.Cell.Record);
                        this.UpdateTotalHT();
                        break;
                    case "tk_thue_i":
                        AutoCompleteTextBox autoCompleteControl3 = ControlFunction.GetAutoCompleteControl(e.Editor as ControlHostEditor);
                        if (autoCompleteControl3.RowResult == null)
                            break;
                        (e.Cell.Record.DataItem as DataRowView)["tk_thue_cn"] = autoCompleteControl3.RowResult["tk_cn"];
                        ControlFunction.RefreshSingleBinding((DependencyObject)CellValuePresenter.FromCell(e.Cell.Record.Cells["ma_kh2_t"]), AutoCompleteTextBox.IsReadOnlyProperty);
                        break;
                    case "tien":
                        this.Tinh_tien_cltg(e.Cell.Record);
                        this.UpdateTotalHT();
                        break;
                    case "tien_tt":
                        if (!e.Cell.IsDataChanged)
                            break;
                        this.Tinh_tien_cltg(e.Cell.Record);
                        break;
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void IsVisibilityFieldsXamDataGridBySua_Tien()
        {
            this.IsCheckedSua_tien.Value = this.ChkSuaTien.IsChecked.Value;
        }

        private void V_Sua()
        {
            if (this.PhData.Rows.Count == 0)
            {
                int num1 = (int)ExMessageBox.Show(860, StartupBase.SasObj, "Không có dữ liệu!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
            {
                FormTrans.currActionTask = ActionTask.Edit;
                this.DsVitual = new DataSet();
                this.DsVitual.Tables.Add(this.PhView.ToTable());
                this.DsVitual.Tables.Add(this.CtView.ToTable());
                FrmCACTPT1.IsInEditMode.Value = true;
                if (this.txtMa_gd.Text.Trim() != "1")
                    this.txtMa_kh.IsFocus = true;
                else if (this.CtView.Cast<DataRowView>().Where<DataRowView>((Func<DataRowView, bool>)(q => q["so_ct0"].ToString().Trim() != "")).Any<DataRowView>())
                {
                    this.txtMa_kh.IsReadOnly = true;
                    this.txtDia_chi.Focus();
                }
                else
                    this.txtMa_kh.IsFocus = true;
                this.Voucher_Ma_nt0.Text = this.PhView[0]["ma_nt"].ToString();
                this.Voucher_Ma_nt0.Value = this.PhView[0]["ma_nt"].ToString().Equals(this.M_Ma_nt0);
                this.SetStatusVisibleField();
                if (this.Ma_GD_Value.Text.Equals("1"))
                {
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString();
                    StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_ct"].ToString();
                    int num2 = (int)StartupBase.SasObj.UserInfo.Rows[0]["user_id"];
                }
            }
        }

        private void ChkSua_tggs_Click(object sender, RoutedEventArgs e)
        {
            this.IsCheckedSua_tggs.Value = this.ChkSua_tggs.IsChecked.Value;
        }

        private void ChkSuaTien_Click(object sender, RoutedEventArgs e)
        {
            this.IsVisibilityFieldsXamDataGridBySua_Tien();
            Decimal nValue = this.txtTy_gia.nValue;
            Decimal num1 = new Decimal(0);
            Decimal num2 = new Decimal(0);
            Decimal num3 = new Decimal(0);
            Decimal num4 = new Decimal(0);
            bool? isChecked = this.ChkSuaTien.IsChecked;
            if ((isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) == 0 || !sender.GetType().Name.Equals("CheckBox") || this.PhView[0]["ma_nt"].ToString().ToUpper().Trim().Equals(this.M_Ma_nt0.ToUpper().Trim()))
                return;
            foreach (DataRowView dataRowView in StartUpTrans.DsTrans.Tables[1].DefaultView)
            {
                Decimal dec1 = FNum.ToDec(dataRowView["ty_giahtf2"]);
                Decimal dec2 = FNum.ToDec(dataRowView["tien_nt"]);
                Decimal num5;
                Decimal num6 = num5 = SysFunc.Round(dec2 * nValue, this.M_Round);
                if (this.Ma_gd == "1" || this.Ma_gd == "2")
                    num6 = SysFunc.Round(dec2 * dec1, this.M_Round);
                dataRowView["tien"] = (object)num6;
                dataRowView["tien_tt"] = (object)num5;
                dataRowView["tien_cltg"] = (object)(num5 - num6);
            }
        }

        private void V_Moi()
        {
            try
            {
                string str = DataProvider.NewTrans(StartupBase.SasObj, StartUpTrans.Ma_ct, StartUpTrans.Ws_Id);
                FormTrans.currActionTask = ActionTask.Add;
                if (string.IsNullOrEmpty(str))
                    return;
                this.DsVitual = StartUpTrans.DsTrans.Copy();
                this.txtMa_gd.IsFocus = true;
                DataRow row1 = this.PhData.NewRow();
                row1["stt_rec"] = (object)str;
                row1["ma_ct"] = (object)StartUpTrans.Ma_ct;
                row1["ngay_ct"] = !SysFunc.CheckValidNgayKs(StartupBase.SasObj, new DateTime?(this.txtNgay_ct.dValue)) ? (object)DateTime.Now.Date : (object)this.txtNgay_ct.dValue.Date;
                if (this.PhData.Rows.Count == 1)
                {
                    row1["ma_nt"] = StartUpTrans.DmctInfo["ma_nt"];
                    row1["ma_qs"] = (object)this.GetDMQS(this.BindingSasObj, StartUpTrans.Ma_ct, Convert.ToDateTime(row1["ngay_ct"]), StartUpTrans.M_User_Id);
                }
                else
                {
                    row1["ma_nt"] = (object)this.Ma_nt;
                    row1["ma_qs"] = (object)this.GetDMQS(this.BindingSasObj, StartUpTrans.Ma_ct, Convert.ToDateTime(row1["ngay_ct"]), StartUpTrans.M_User_Id, this.PhData.Rows[FrmCACTPT1.iRow]["ma_qs"].ToString().Trim());
                }
                DateTime dateTime;
                if (row1["ma_nt"].ToString().Trim().Equals(this.M_Ma_nt0.Trim()))
                {
                    row1["ty_giaf"] = (object)1;
                }
                else
                {
                    DataRow dataRow = row1;
                    string _ma_nt = row1["ma_nt"].ToString().Trim();
                    dateTime = Convert.ToDateTime(row1["ngay_ct"]);
                    DateTime date = dateTime.Date;
                    dataRow["ty_giaf"] = (object)StartUp.GetRates(_ma_nt, date); 
                }
                row1["ma_gd"] = this.PhData.Rows.Count > 1 ? (object)this.PhView[0]["ma_gd"].ToString() : (object)StartUpTrans.DmctInfo["ma_gd"].ToString();
                row1["tk"] = this.PhData.Rows.Count > 1 ? (object)this.PhData.Rows[FrmCACTPT1.iRow]["tk"].ToString() : (object)"";
                row1["status"] = StartUpTrans.DmctInfo["ma_post"];
                row1["t_tien_nt"] = (object)0;
                row1["t_tien"] = (object)0;
                row1["t_thue_nt"] = (object)0;
                row1["t_thue"] = (object)0;
                row1["t_tt_nt"] = (object)0;
                row1["t_tt"] = (object)0;
                row1["han_tt"] = (object)0;
                DataRow row2 = this.CtData.NewRow();
                row2["stt_rec"] = (object)str;
                row2["stt_rec0"] = (object)string.Format(StartupBase.SasObj.GetSysvar("M_FORMAT_stt_rec0").ToString(), (object)1);
                row2["ma_ct"] = (object)StartUpTrans.Ma_ct;
                DataRow dataRow1 = row2;
                DateTime date1;
                if (this.txtNgay_ct.Value != null)
                {
                    dateTime = this.txtNgay_ct.dValue;
                    date1 = dateTime.Date;
                }
                else
                {
                    dateTime = DateTime.Now;
                    date1 = dateTime.Date;
                }
                dataRow1["ngay_ct"] = (object)date1;
                row2["tien_nt"] = (object)0;
                row2["tien"] = (object)0;
                row2["tien_tt"] = (object)0;
                row2["thue_nt"] = (object)0;
                row2["thue"] = (object)0;
                row2["ty_giahtf2"] = (object)0;
                this.PhData.Rows.Add(row1);
                this.CtData.Rows.Add(row2);
                this.PhView.RowFilter = "stt_rec= '" + str + "'";
                this.CtView.RowFilter = "stt_rec= '" + str + "'";
                this.iOldRow = FrmCACTPT1.iRow;
                FrmCACTPT1.iRow = this.PhData.Rows.Count - 1;
                FrmCACTPT1.IsInEditMode.Value = true;
                this.txtTen_kh.Text = "";
                this.txtTenTK.Text = "";
                this.TabInfo.SelectedIndex = 0;
                this.txtMa_kh.IsReadOnly = false;
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void V_Nhan()
        {
            if (!this.IsSequenceSave && (this.txtNgay_ct.Value == null || this.txtNgay_ct.Value is DBNull))
            {
                int num = (int)ExMessageBox.Show(865, StartupBase.SasObj, "Chưa vào ngày chứng từ!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtNgay_ct.Focus();
            }
            else
            {
                this.GrdCt.ExecuteCommand(DataPresenterCommands.EndEditModeAndAcceptChanges);
                Catinhtg.Tinh(this.GrdCt.Records, (IPhValue)this);
                this.CalculateTyGia();
                this.Update_nt0();
                bool flag = false;
                if (!this.IsSequenceSave && FrmCACTPT1.IsInEditMode.Value)
                {
                    this.GrdCt.ExecuteCommand(DataPresenterCommands.EndEditModeAndAcceptChanges);
                    if (Keyboard.FocusedElement.GetType().Equals(typeof(TextBoxAutoComplete)))
                    {
                        TextBoxAutoComplete focusedElement = Keyboard.FocusedElement as TextBoxAutoComplete;
                        if (focusedElement.ParentControl != null && !focusedElement.ParentControl.CheckLostFocus())
                            return;
                    }
                    if (this.GrdCt.Records.Count == 0)
                    {
                        int num = (int)ExMessageBox.Show(870, StartupBase.SasObj, "Chưa vào chi tiết!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        this.GrdCt.Focus();
                        return;
                    }
                    if (string.IsNullOrEmpty(this.PhView[0]["ma_kh"].ToString().Trim()))
                    {
                        int num = (int)ExMessageBox.Show(875, StartupBase.SasObj, "Chưa có mã khách hàng!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        this.txtMa_kh.IsFocus = true;
                        flag = true;
                    }
                    else if (string.IsNullOrEmpty(this.PhView[0]["tk"].ToString().Trim()))
                    {
                        int num = (int)ExMessageBox.Show(880, StartupBase.SasObj, "Chưa vào tài khoản nợ!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        this.txtTk.IsFocus = true;
                        flag = true;
                    }
                    else if (this.Ma_gd == "3" && this.Ma_nt != this.M_Ma_nt0)
                    {
                        int num = (int)ExMessageBox.Show(66, StartupBase.SasObj, "Đồng tiền giao dịch với mã gd số 3 phải là đồng tiền hạch toán.", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        this.txtTk.IsFocus = true;
                        flag = true;
                    }
                    else if (this.txtNgay_ct.dValue == new DateTime())
                    {
                        int num = (int)ExMessageBox.Show(885, StartupBase.SasObj, "Chưa vào ngày hạch toán!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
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
                                    goto label_21;
                                }
                            }
                            num1 = 0;
                        }
                        else
                            num1 = 1;
                        label_21:
                        if (num1 == 0)
                        {
                            int num2 = (int)ExMessageBox.Show(1024, StartupBase.SasObj, "Ngày hạch toán không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            flag = true;
                            this.txtNgay_ct.Focus();
                        }
                        else if (StartUpTrans.M_ngay_lct.Equals("1") && (this.txtngay_lct.Value == null || this.txtngay_lct.Value == DBNull.Value || this.txtngay_lct.dValue == new DateTime()))
                        {
                            int num2 = (int)ExMessageBox.Show(2012, StartupBase.SasObj, "Chưa vào ngày lập chứng từ!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            this.txtngay_lct.Focus();
                            flag = true;
                        }
                        else if (string.IsNullOrEmpty(this.CtView[0]["tk_i"].ToString().Trim()) && this.txtMa_gd.Text.Trim() != "1")
                        {
                            int num2 = (int)ExMessageBox.Show(890, StartupBase.SasObj, "Chưa vào tài khoản có!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            this.TabInfo.SelectedIndex = 0;
                            this.GrdCt.ExecuteCommand(DataPresenterCommands.CellFirstOverall);
                            this.GrdCt.Focus();
                            flag = true;
                        }
                        else if (string.IsNullOrEmpty(this.CtView[0]["so_ct0"].ToString().Trim()) && this.txtMa_gd.Text.Trim() == "1")
                        {
                            int num2 = (int)ExMessageBox.Show(895, StartupBase.SasObj, "Chưa vào chi tiết!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            this.TabInfo.SelectedIndex = 0;
                            this.Grdhd.ExecuteCommand(DataPresenterCommands.CellFirstOverall);
                            this.Grdhd.Focus();
                            flag = true;
                        }
                        else if (string.IsNullOrEmpty(this.PhView[0]["so_ct"].ToString().Trim()))
                        {
                            int num2 = (int)ExMessageBox.Show(900, StartupBase.SasObj, "Chưa vào số chứng từ!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            this.txtSo_ct.Focus();
                            this.txtSo_ct.Text = this.txtSo_ct.Text.Trim();
                            flag = true;
                        }
                    }
                    if (!flag && this.CtView.Count > 0)
                    {
                        foreach (DataRowView dataRowView in this.CtView)
                        {
                            if (string.IsNullOrEmpty(dataRowView.Row["tk_i"].ToString().Trim()))
                            {
                                this.CtData.Rows.Remove(dataRowView.Row);
                                this.CtData.AcceptChanges();
                            }
                        }
                    }
                }
                if (!flag)
                {
                    if (!this.IsSequenceSave)
                    {
                        Decimal result1 = new Decimal(0);
                        Decimal num1 = new Decimal(0);
                        Decimal.TryParse(this.txtT_Tien_nt.nValue.ToString(), out result1);
                        if (this.TabInfo.SelectedIndex == 0)
                        {
                            Decimal result2 = new Decimal(0);
                            Decimal num2 = new Decimal(0);
                            Decimal.TryParse(this.txtT_Tien_nt.nValue.ToString(), out result2);
                            if (result1 != result2)
                            {
                                int num3 = (int)ExMessageBox.Show(905, StartupBase.SasObj, "Tổng tiền/ tiền ngoại tệ khác với tổng tiền/ tiền ngoại tệ trong các hóa đơn giá trị gia tăng!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                flag = true;
                            }
                            else if (!this.cbMa_nt.Text.Trim().Equals(this.M_Ma_nt0.Trim()) && num1 != num2)
                            {
                                int num3 = (int)ExMessageBox.Show(910, StartupBase.SasObj, "Tổng tiền/ tiền ngoại tệ khác với tổng tiền/ tiền ngoại tệ trong các hóa đơn giá trị gia tăng!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                flag = true;
                            }
                            this.UpdateTotalHT();
                        }
                    }
                    if (!flag)
                    {
                        if (!this.IsSequenceSave)
                        {
                            Decimal _ty_gia = this.txtTy_gia.nValue;
                            if (!this.cbMa_nt.Text.Trim().Equals(this.M_Ma_nt0.Trim()) && this.GrdCt.Records.Count > 0 && _ty_gia != new Decimal(0) && !this.ChkSuaTien.IsChecked.Value && this.CtData.AsEnumerable().Where<DataRow>((Func<DataRow, bool>)(b =>
                           {
                               int num;
                               if (b.Field<string>("stt_rec") == this.PhView[0]["stt_rec"].ToString())
                               {
                                   Decimal? nullable = b.Field<Decimal?>("tien_nt");
                                   if ((!(nullable.GetValueOrDefault() == new Decimal(0)) ? 0 : (nullable.HasValue ? 1 : 0)) != 0 || _ty_gia == new Decimal(0))
                                   {
                                       nullable = b.Field<Decimal?>("tien");
                                       num = nullable.GetValueOrDefault() != new Decimal(0) ? 1 : (!nullable.HasValue ? 1 : 0);
                                       goto label_4;
                                   }
                               }
                               num = 0;
                           label_4:
                               return num != 0;
                           })).Count<DataRow>() < this.GrdCt.Records.Count)
                            {
                                Decimal result = new Decimal(0);
                                Decimal? nullable = this.CtData.AsEnumerable().Where<DataRow>((Func<DataRow, bool>)(b => b.Field<string>("stt_rec") == this.PhView[0]["stt_rec"].ToString())).Sum<DataRow>((Func<DataRow, Decimal?>)(x => x.Field<Decimal?>("tien_nt")));
                                if (nullable.HasValue)
                                    Decimal.TryParse(nullable.ToString(), out result);
                                Decimal num1 = SysFunc.Round(_ty_gia * result, this.M_Round);
                                Decimal num2 = new Decimal(0);
                                Decimal dec1 = FNum.ToDec((object)this.CtData.AsEnumerable().Where<DataRow>((Func<DataRow, bool>)(b => b.Field<string>("stt_rec") == this.PhView[0]["stt_rec"].ToString())).Sum<DataRow>((Func<DataRow, Decimal?>)(x => x.Field<Decimal?>("tien_tt"))));
                                for (int index = 0; index < this.GrdCt.Records.Count; ++index)
                                {
                                    DataRecord record = this.GrdCt.Records[index] as DataRecord;
                                    Decimal num3 = new Decimal(0);
                                    Decimal num4 = new Decimal(0);
                                    Decimal dec2 = FNum.ToDec(record.Cells["tien_tt"].Value);
                                    if (FNum.ToDec(record.Cells["tien_nt"].Value) != new Decimal(0) && dec2 != new Decimal(0))
                                    {
                                        record.Cells["tien_tt"].Value = (object)(dec2 + num1 - dec1);
                                        this.PhView[0]["t_tien_tt"] = (object)num1;
                                        if (this.Ma_gd == "2" && this.CtData.AsEnumerable().All<DataRow>((Func<DataRow, bool>)(x => this.isEquals(FNum.ToDec(x.Field<object>("ty_gia_ht2")), this.Ty_gia, x["stt_rec"].ToString()))))
                                        {
                                            record.Cells["tien"].Value = (object)(dec2 + num1 - dec1);
                                            break;
                                        }
                                        break;
                                    }
                                }
                            }
                            if (string.IsNullOrEmpty(this.PhView[0]["ma_gd"].ToString()))
                                this.PhView[0]["ma_gd"] = StartUpTrans.DmctInfo["ma_gd"];
                            if (string.IsNullOrEmpty(this.PhView[0]["ma_dvcs"].ToString()))
                                this.PhView[0]["ma_dvcs"] = (object)StartupBase.SasObj.M_ma_dvcs;
                            if (string.IsNullOrEmpty(this.PhView[0]["loai_ct"].ToString().Trim()))
                            {
                                if (this.txtMa_gd.RowResult == null)
                                    this.txtMa_gd.SearchInit();
                                if (this.txtMa_gd.RowResult != null)
                                    this.PhView[0]["loai_ct"] = this.txtMa_gd.RowResult["loai_ct"];
                            }
                            if (this.txtT_Tien.nValue == new Decimal(0) && this.txtT_Tien_nt.nValue == new Decimal(0))
                            {
                                if (StartUp.M_CHK_ZERO == 1)
                                {
                                    int num5 = (int)ExMessageBox.Show(915, StartupBase.SasObj, "Hạch toán tiền bằng 0!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                }
                                else if (StartUp.M_CHK_ZERO == 2)
                                {
                                    int num1 = (int)ExMessageBox.Show(920, StartupBase.SasObj, "Hạch toán tiền bằng 0, không lưu được!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                    flag = true;
                                }
                            }
                        }
                        this.PhView[0]["so_ct_tt"] = (object)"";
                        DataTable LocalTable1 = this.PhData.Clone();
                        LocalTable1.Rows.Add(this.PhView[0].Row.ItemArray);
                        if (!this.IsSequenceSave)
                            LocalTable1.Rows[0]["status"] = (object)0;
                        DataProvider.UpdateDataTable(StartupBase.SasObj, StartUpTrans.DmctInfo["m_phdbf"].ToString(), "stt_rec", LocalTable1, "stt_rec;row_id");
                        DataProvider.DeleteRow(StartupBase.SasObj, StartUpTrans.DmctInfo["m_ctdbf"].ToString(), "stt_rec='" + this.PhView[0]["stt_rec"] + "'");
                        DataTable LocalTable2 = this.CtData.Clone();
                        foreach (DataRowView dataRowView in this.CtView)
                        {
                            if (!this.IsSequenceSave)
                            {
                                dataRowView["ngay_ct"] = this.PhView[0]["ngay_ct"];
                                dataRowView["so_ct"] = this.PhView[0]["so_ct"];
                                dataRowView["ma_ct"] = (object)StartUpTrans.Ma_ct;
                            }
                            LocalTable2.Rows.Add(dataRowView.Row.ItemArray);
                        }
                        if (!DataProvider.UpLoadDataTable(StartupBase.SasObj, StartUpTrans.DmctInfo["m_ctdbf"].ToString(), LocalTable2))
                            return;
                    }
                    if (!this.IsSequenceSave && !flag)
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
                                                if (ExMessageBox.Show(925, StartupBase.SasObj, "Số chứng từ đã tồn tại. Số cuối cùng là: [" + this.GetLastSoct(StartupBase.SasObj, this.txtMa_qs.Text).Trim() + "]. Có lưu chứng từ này không?", "Xac nhan nhap lieu", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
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
                                                int num = (int)ExMessageBox.Show(930, StartupBase.SasObj, "Số chứng từ đã tồn tại. Số cuối cùng là: [" + this.GetLastSoct(StartupBase.SasObj, this.txtMa_qs.Text).Trim() + "]", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                                this.txtSo_ct.SelectAll();
                                                this.txtSo_ct.Focus();
                                                flag = true;
                                                break;
                                            }
                                            break;
                                        case "PH02":
                                            int num1 = (int)ExMessageBox.Show(931, StartupBase.SasObj, "Mã n.tệ trong hóa đơn và thanh toán không giống nhau, không lưu được!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                            this.txtTk.IsFocus = true;
                                            flag = true;
                                            break;
                                        case "CT01":
                                            int int16 = (int)Convert.ToInt16(dataRowView[1]);
                                            int num2 = (int)ExMessageBox.Show(932, StartupBase.SasObj, "Tk có là tk tổng hợp, không lưu được!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                            flag = true;
                                            this.GrdCt.ActiveCell = (this.GrdCt.Records[int16] as DataRecord).Cells["tk_i"];
                                            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdCt.Focus()));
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
                        new Thread((ThreadStart)(() => this.Post())).Start();
                        if (!this.IsSequenceSave)
                        {
                            int pos = this.GetiRow(this.PhData, this.CtView[0]["stt_rec"].ToString());
                            if (FrmCACTPT1.iRow != pos)
                            {
                                DataRow row1 = this.PhView[0].Row;
                                DataRow row2 = this.PhData.NewRow();
                                row2.ItemArray = row1.ItemArray;
                                if (FrmCACTPT1.iRow > pos)
                                    this.PhData.Rows.InsertAt(row2, pos);
                                else
                                    this.PhData.Rows.InsertAt(row2, pos + 1);
                                this.PhData.AcceptChanges();
                                this.PhData.Rows.Remove(row1);
                                this.PhData.AcceptChanges();
                                FrmCACTPT1.iRow = pos;
                            }
                            FrmCACTPT1.IsInEditMode.Value = false;
                            FormTrans.currActionTask = ActionTask.View;
                        }
                    }
                }
            }
        }

        private void Post()
        {
            string format = "exec [dbo].{0} @stt_rec, @Ma_ct";
            SqlCommand sqlcmd = new SqlCommand(StartUpTrans.Post_store == null || StartUpTrans.Post_store.Length <= 2 ? string.Format(format, (object)"[CACTPT1-Post]") : string.Format(format, (object)StartUpTrans.Post_store[2]));
            sqlcmd.Parameters.Add("@stt_rec", SqlDbType.Char, 11).Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"];
            sqlcmd.Parameters.Add("@Ma_ct", SqlDbType.Char, 3).Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_ct"];
            StartupBase.SasObj.ExcuteNonQuery(sqlcmd);
            if (StartUp.M_XL_CL_TGGS == "1")
            {
                string str1 = "ph41";
                string str2 = "ct41";
                if (StartUpTrans.Ma_ct != "PT1")
                {
                    str1 = "ph51";
                    str2 = "ct51";
                }
                string str3 = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"].ToString();
                string cmdText = "SELECT stt_rec, t_tien FROM " + str1 + " WHERE stt_rec = '" + str3 + "';" + "\nSELECT stt_rec, stt_rec0, tien FROM " + str2 + " WHERE stt_rec = '" + str3 + "';";
                DataSet ds = StartupBase.SasObj.ExcuteReader(new SqlCommand(cmdText));
                if (ds.Tables.Count < 2)
                    return;
                this.Dispatcher.BeginInvoke((Delegate)new Action(() =>
               {
                   DataView defaultView = ds.Tables[1].DefaultView;
                   defaultView.Sort = "stt_rec0";
                   foreach (DataRowView dataRowView in StartUpTrans.DsTrans.Tables[1].DefaultView)
                   {
                       DataRowView[] rows = defaultView.FindRows(dataRowView["stt_rec0"]);
                       if (((IEnumerable<DataRowView>)rows).Any<DataRowView>())
                           dataRowView["tien"] = rows[0]["tien"];
                   }
               }), DispatcherPriority.Background);
            }
            this.Dispatcher.BeginInvoke((Delegate)new Action(() => this.LoadDataDu13()), DispatcherPriority.Background);
        }

        private void btnNhan_Click(object sender, RoutedEventArgs e)
        {
            this.V_Nhan();
        }

        private void V_Xem()
        {
            FormTrans.currActionTask = ActionTask.View;
            DataTable dataTable = this.PhData.Copy();
            dataTable.Rows.RemoveAt(0);
            FormView formView = new FormView(StartupBase.SasObj, dataTable.DefaultView, this.CtView, StartUp.stringBrowse1, StartUp.stringBrowse2, "stt_rec");
            FreeCodeFieldLib.InitFreeCodeField(StartupBase.SasObj, formView.frmBrw.oBrowseCt, StartUpTrans.Ma_ct, 1);
            formView.frmBrw.Title = SysFunc.Cat_Dau(this.M_LAN.Equals("V") ? StartUpTrans.CommandInfo["bar"].ToString() : StartUpTrans.CommandInfo["bar2"].ToString());
            formView.frmBrw.ShowInTaskbar = false;
            formView.ListFieldSum = "t_tien_nt;t_tien";
            formView.frmBrw.LanguageID = "CACTPT1_5";
            formView.ShowDialog();
            if (formView.DataGrid.ActiveRecord == null)
                return;
            int index = (formView.DataGrid.ActiveRecord as DataRecord).Index;
            if (index >= 0)
            {
                string str = (formView.DataGrid.DataSource as DataView)[index]["stt_rec"].ToString();
                FrmCACTPT1.iRow = index + 1;
                this.PhView.RowFilter = "stt_rec= '" + str + "'";
                this.CtView.RowFilter = "stt_rec= '" + str + "'";
                this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.SetStatusVisibleField()));
            }
        }

        private void V_Tim()
        {
            try
            {
                FormTrans.currActionTask = ActionTask.View;
                FrmTim frmTim = new FrmTim(StartupBase.SasObj, StartUpTrans.filterId, StartUpTrans.filterView);
                SysFunc.LoadIcon((Window)frmTim);
                frmTim.ShowDialog();
                this.Voucher_Ma_nt0.Text = this.PhView[0]["ma_nt"].ToString();
                this.Voucher_Ma_nt0.Value = this.PhView[0]["ma_nt"].ToString().Equals(this.M_Ma_nt0);
                this.SetStatusVisibleField();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void cbMa_nt_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (this.Voucher_Ma_nt0 == null || !this.cbMa_nt.IsDataChanged) 
                return;
            StartUpTrans.DsTrans.Tables[0].DefaultView[0]["loai_tg"] = this.cbMa_nt.RowResult["loai_tg"];
            this.Loai_tg.Text = this.cbMa_nt.RowResult["loai_tg"].ToString();
            this.Voucher_Ma_nt0.Text = this.PhView[0]["ma_nt"].ToString();
            this.Voucher_Ma_nt0.Value = this.PhView[0]["ma_nt"].ToString().Equals(this.M_Ma_nt0);
            this.SetStatusVisibleField();
            if (this.cbMa_nt.RowResult["ma_nt"].ToString().Trim().Equals(this.M_Ma_nt0.Trim()))
                this.txtTy_gia.Value = (object)1;
            else
            {
                if (this.txtTy_gia.Value.ToString().Trim() == "1" || this.txtTy_gia.Value.ToString().Trim() == "0")
                this.txtTy_gia.Value = (object)StartUp.GetRates(this.cbMa_nt.RowResult["ma_nt"].ToString().Trim(), Convert.ToDateTime(this.txtNgay_ct.Value).Date);
            }
            if (this.Ma_gd == "1")
            {
                foreach (DataRecord record in (IEnumerable<Record>)this.Grdhd.Records)
                {
                    if (record.Cells["ma_nt_i"].Value.ToString() == this.Voucher_Ma_nt0.Text)
                        record.Cells["tt_qd"].Value = record.Cells["tien_nt"].Value;
                }
            }
            this.CalculateTyGia();
        }

        private void SetStatusVisibleField()
        {
            this.ChangeLanguage();
            this.txtMa_gd_TextChanged((object)null, (TextChangedEventArgs)null);
        }

        private void txtMa_kh_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (!FrmCACTPT1.IsInEditMode.Value || (this.txtMa_kh.RowResult == null || string.IsNullOrEmpty(this.txtMa_kh.Text.Trim())))
                return;
            this.txtTen_kh.Text = !this.M_LAN.ToUpper().Equals("V") ? this.txtMa_kh.RowResult["ten_kh2"].ToString() : this.txtMa_kh.RowResult["ten_kh"].ToString();
            if (string.IsNullOrEmpty(this.txtOng_ba.Text.Trim()))
                this.txtOng_ba.Text = this.txtMa_kh.RowResult["doi_tac"].ToString();
            this.txtMaSoThue.Text = this.txtMa_kh.RowResult["ma_so_thue"].ToString();
            if (this.txtMa_kh.RowResult["dia_chi"].ToString().Trim() != "")
                this.txtDia_chi.Text = this.txtMa_kh.RowResult["dia_chi"].ToString();
            if (StartUpTrans.DsTrans.Tables[1].DefaultView.Count > 0 && string.IsNullOrEmpty(StartUpTrans.DsTrans.Tables[1].DefaultView[0]["tk_i"].ToString().Trim()))
            {
                StartUpTrans.DsTrans.Tables[1].DefaultView[0]["tk_i"] = (object)this.txtMa_kh.RowResult["tk"].ToString();
                DataSet dataSet = StartupBase.SasObj.ExcuteReader(new SqlCommand(string.Format("SELECT ten_tk, ten_tk2 FROM dmtk WHERE tk = '{0}'", (object)this.txtMa_kh.RowResult["tk"].ToString().Trim())));
                if (dataSet != null && dataSet.Tables.Count > 0 && dataSet.Tables[0].Rows.Count > 0)
                {
                    if (StartUpTrans.DsTrans.Tables[1].Columns.Contains("ten_tk_i"))
                        StartUpTrans.DsTrans.Tables[1].DefaultView[0]["ten_tk_i"] = dataSet.Tables[0].Rows[0]["ten_tk"];
                    if (StartUpTrans.DsTrans.Tables[1].Columns.Contains("ten_tk_i2"))
                        StartUpTrans.DsTrans.Tables[1].DefaultView[0]["ten_tk_i2"] = dataSet.Tables[0].Rows[0]["ten_tk2"];
                }
            }
            DataRowView dataRowView = StartUpTrans.DsTrans.Tables[0].DefaultView[0];
            DataRow rowResult = this.txtMa_kh.RowResult;
            bool? isChecked = this.ChkTheo_doi_pt.IsChecked;
            if ((!isChecked.GetValueOrDefault() ? 0 : (isChecked.HasValue ? 1 : 0)) != 0 && (FormTrans.currActionTask == ActionTask.Add || FormTrans.currActionTask == ActionTask.Copy) && this.ParseInt((object)dataRowView["han_tt"].ToString(), 0) == 0)
                dataRowView["han_tt"] = (object)this.ParseInt(rowResult["han_tt"], 0);
            this.txtDiaChiFocusable = this.txtMa_kh.RowResult["dia_chi"].ToString().Trim().Equals("");
            this.LoadDataDu13();
        }

        public int ParseInt(object obj, int defaultvalue)
        {
            int result = defaultvalue;
            int.TryParse(obj != null ? obj.ToString() : defaultvalue.ToString(), out result);
            return result;
        }

        private void txtDia_chi_GotFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtDiaChiFocusable)
                return;
            if (Keyboard.IsKeyDown(Key.Tab) && Keyboard.Modifiers == ModifierKeys.Shift)
                SasFormBrowes.WinAPISenkey.SenKey(ModifierKeys.Shift, Key.Tab);
            else
                SasFormBrowes.WinAPISenkey.SenKey(ModifierKeys.None, Key.Tab);
        }

        private void txttk_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e) 
        {
            if (!string.IsNullOrEmpty(this.txtTk.Text.Trim()) && !this.txtTk.IsReadOnly && this.txtTk.RowResult != null)
            {
                this.txtTenTK.Text = !this.M_LAN.ToUpper().Equals("V") ? this.txtTk.RowResult["ten_nx2"].ToString() : this.txtTk.RowResult["ten_nx"].ToString();
                if (this.Ma_gd == "3" && this.txtTk.RowResult["ma_nt"].ToString().Trim() != this.M_Ma_nt0)
                {
                    int num = (int)ExMessageBox.Show(66, StartupBase.SasObj, "Đồng tiền giao dịch với mã gd số 3 phải là đồng tiền hạch toán.", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.txtTk.IsFocus = true;
                    return;
                }

                if (StartUp.M_SUA_MANT_PTC.ToString().Trim() == "1")
                {
                    this.cbMa_nt.Text = !string.IsNullOrEmpty(this.cbMa_nt.Text.ToString()) ? this.cbMa_nt.Text.ToString() : this.txtTk.RowResult["ma_nt"].ToString();
                }
                else
                {
                    this.cbMa_nt.Text = this.txtTk.RowResult["ma_nt"].ToString();
                }
                
                this.cbMa_nt.SearchInit();
                this.cbMa_nt.IsDataChanged = true;
                this.cbMa_nt_PreviewLostFocus((object)this.cbMa_nt, (KeyboardFocusChangedEventArgs)null);
            }
            this.LoadDataDu13();
        }

        private void GrdCt_KeyDown(object sender, KeyEventArgs e)
        {
            if (!FrmCACTPT1.IsInEditMode.Value || (!Keyboard.IsKeyDown(Key.N) || !Keyboard.IsKeyDown(Key.LeftCtrl) && !Keyboard.IsKeyDown(Key.RightCtrl)))
                return;
            this.NewRowCt();
            this.GrdCt.ActiveRecord = this.GrdCt.Records[this.GrdCt.Records.Count - 1];
        }

        private void GrdCt_KeyUp(object sender, KeyEventArgs e)
        {
            if (!FrmCACTPT1.IsInEditMode.Value)
                return;
            switch (e.Key)
            {
                case Key.F4:
                    this.GrdCt.ExecuteCommand(DataPresenterCommands.StartEditMode);
                    if (Keyboard.FocusedElement.GetType().Name.Equals("TextBoxAutoComplete") && !(Keyboard.FocusedElement as TextBoxAutoComplete).ParentControl.CheckLostFocus())
                        break;
                    switch (Keyboard.Modifiers)
                    {
                        case ModifierKeys.None:
                            this.NewRowCt();
                            this.GrdCt.ActiveRecord = this.GrdCt.Records[this.GrdCt.Records.Count - 1];
                            this.GrdCt.ActiveCell = (this.GrdCt.ActiveRecord as DataRecord).Cells["tk_i"];
                            break;
                        case ModifierKeys.Control:
                            this.InsertRecord((Action)(() => this.NewRowCt()), this.GrdCt, "tk_i");
                            break;
                    }
                    break;
                case Key.F5:
                    Catinhtg.Tinh(this.GrdCt.Records, (IPhValue)this);
                    break;
                case Key.F8:
                    if (ExMessageBox.Show(935, StartupBase.SasObj, "Có xóa dòng ghi hiện thời không?", "Thông báo", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No || !(this.GrdCt.ActiveRecord is DataRecord activeRecord))
                        break;
                    Cell activeCell = this.GrdCt.ActiveCell;
                    int num1 = activeRecord.Index;
                    if (activeRecord.Index == 0)
                    {
                        if (this.GrdCt.Records.Count == 0)
                            this.GrdCt_AddNewRecord((object)null, (EditModeEndedEventArgs)null);
                    }
                    else if (activeRecord.Index == this.GrdCt.Records.Count - 1)
                        num1 = activeRecord.Index - 1;
                    int num2 = this.GrdCt.ActiveCell == null ? 0 : this.GrdCt.ActiveCell.Field.Index;
                    this.GrdCt.ExecuteCommand(DataPresenterCommands.EndEditModeAndDiscardChanges);
                    if (num2 >= 0)
                    {
                        this.CtData.Rows.Remove(this.CtView[activeRecord.Index].Row);
                        this.CtData.AcceptChanges();
                        if (this.GrdCt.Records.Count > 0)
                            this.GrdCt.ActiveRecord = this.GrdCt.Records[num1 > this.GrdCt.Records.Count - 1 ? this.GrdCt.Records.Count - 1 : num1];
                        this.UpdateTotalHT();
                    }
                    break;
            }
        }

        private void UpdateTotalHT()
        {
            try
            {
                if (FormTrans.currActionTask == ActionTask.View)
                    return;
                this.CtData.AcceptChanges();
                Decimal result1 = new Decimal(0);
                Decimal result2 = new Decimal(0);
                Decimal result3 = new Decimal(0);
                Decimal result4 = new Decimal(0);

                var source = from b in this.CtData.AsEnumerable()
                                              where b.Field<string>("stt_rec") == this.PhView[0]["stt_rec"].ToString()
                                              select b into x
                                              select new
                                              {
                                                  tien_nt = x.Field<Decimal?>("tien_nt"),
                                                  tien = x.Field<Decimal?>("tien"),
                                                  tien_tt = x.Field<Decimal?>("tien_tt"),
                                                  tien_cltg = x.Field<Decimal?>("tien_cltg")
                                              };

                if (source != null)
                {
                    Decimal? nullable = source.Sum(p => p.tien_nt);
                    Decimal.TryParse(nullable.ToString(), out result1);
                    nullable = source.Sum(p => p.tien);
                    Decimal.TryParse(nullable.ToString(), out result2);
                    nullable = source.Sum(p => p.tien_tt);
                    Decimal.TryParse(nullable.ToString(), out result3);
                    nullable = source.Sum(p => p.tien_cltg);
                    Decimal.TryParse(nullable.ToString(), out result4);
                    this.PhView[0]["t_tien_nt"] = (object)result1;
                    this.PhView[0]["t_tien"] = (object)result2;
                    this.PhView[0]["t_tien_tt"] = (object)result3;
                    this.PhView[0]["t_tien_cltg"] = (object)result4;
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void txtTy_gia_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtTy_gia.Value == DBNull.Value)
                this.txtTy_gia.Value = (object)0;
            try
            {
                if (FormTrans.currActionTask == ActionTask.View || !(this.txtTy_gia.OldValue != this.txtTy_gia.nValue))
                    return;
                this.CalculateTyGia();
                this.Ty_Gia_ValueChange.Value = !this.Ty_Gia_ValueChange.Value;
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void CalculateTyGia()
        {
            Decimal num1 = new Decimal(0);
            Decimal nValue1 = this.txtTy_gia.nValue;
            if (this.Sua_tien == new Decimal(1))
            {
                if (this.Ma_GD_Value.Text.Trim().ToString().IndexOfAny(new char[6]
                {
                  '2',
                  '3',
                  '4',
                  '5',
                  '6',
                  '7'
                }) >= 0 && this.PhView[0]["ma_nt"].ToString().ToUpper().Trim().Equals(this.M_Ma_nt0.ToUpper().Trim()))
                {
                    foreach (DataRecord record in (IEnumerable<Record>)this.GrdCt.Records)
                    {
                        DataRowView dataItem = record.DataItem as DataRowView;
                        dataItem["ty_giahtf2"] = this.txtTy_gia.Value;
                        dataItem["ty_gia_ht2"] = (object)this.txtTy_gia.nValue;
                        dataItem["tien_tt"] = dataItem["tien"] = dataItem["tien_nt"];
                    }
                }
                this.UpdateTotalHT();
            }
            else
            {
                foreach (DataRecord record in (IEnumerable<Record>)this.GrdCt.Records)
                {
                    DataRowView dataItem = record.DataItem as DataRowView;
                    Decimal num2 = new Decimal(0);
                    Decimal num3 = new Decimal(0);
                    Decimal num4 = new Decimal(0);
                    Decimal num5 = new Decimal(0);
                    Decimal num6 = Convert.ToDecimal(dataItem["tien_nt"]);
                    Decimal num7;
                    Decimal num8 = num7 = SysFunc.Round(nValue1 * num6, this.M_Round);
                    if (!this.PhView[0]["ma_nt"].ToString().ToUpper().Trim().Equals(this.M_Ma_nt0.ToUpper().Trim()))
                    {
                        dataItem["tien_tt"] = (object)num8;
                        if (this.PhView[0]["ma_gd"].ToString().IndexOfAny(new char[2]
                        {
              '2',
              '5'
                        }) >= 0)
                        {
                            if (dataItem["ty_gia_ht2"] != DBNull.Value)
                                dataItem["tien"] = (object)(num5 = SysFunc.Round(Convert.ToDecimal(dataItem["ty_gia_ht2"]) * num6, this.M_Round));
                            dataItem["tien_cltg"] = (object)(num7 - num5);
                        }
                    }
                    else
                    {
                        if (this.mLoai_tg != new Decimal(1))
                        {
                            dataItem["ty_giahtf2"] = this.txtTy_gia.Value;
                            Decimal nValue2 = this.txtTy_gia.nValue;
                            Decimal num9 = nValue2 == new Decimal(0) ? new Decimal(0) : SysFunc.Round(new Decimal(1) / nValue2, this.M_ROUND_TY_GIA);
                            dataItem["ty_gia_ht2"] = (object)num9;
                        }
                        dataItem["tien_tt"] = (object)num8;
                        dataItem["tien"] = (object)num8;
                    }
                }
                this.UpdateTotalHT();
            }
        }

        private void txtMa_kh_PreviewGotFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
        }

        private void txtNgay_ct_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtNgay_ct.Value == DBNull.Value)
                this.txtNgay_ct.Value = (object)DateTime.Now;
            if (this.txtNgay_ct.IsFocusWithin || FormTrans.currActionTask != ActionTask.Add && FormTrans.currActionTask != ActionTask.Edit && FormTrans.currActionTask != ActionTask.Copy || (!StartUpTrans.M_ngay_lct.Equals("0") && !(this.txtngay_lct.dValue == new DateTime()) || !(this.txtNgay_ct.dValue != new DateTime())))
                return;
            this.txtngay_lct.Value = (object)this.txtNgay_ct.dValue.Date;
        }

        private void GrdCt_RecordDelete(object sender, RecordsDeletedEventArgs e)
        {
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => (this.Toolbar.FindName("btnSave") as SasVoucherLib.ToolBarButton).Focus()));
        }

        private void FormMain_Closed(object sender, EventArgs e)
        {
            if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                return;
            Application.Current.Shutdown();
        }

        public override string GetLanguageString(string code, string language)
        {
            string str = "";
            switch (code)
            {
                case "M_MA_NT":
                    if (!this.PhView[0]["ma_nt"].ToString().Equals(this.M_Ma_nt0))
                    {
                        str = this.PhView[0]["ma_nt"].ToString();
                        break;
                    }
                    break;
                case "M_MA_NT0":
                    str = this.M_Ma_nt0;
                    break;
            }
            return str;
        }

        private void TabInfo_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            if (FrmCACTPT1.IsInEditMode == null || !FrmCACTPT1.IsInEditMode.Value)
                return;
            if (this.TabInfo.SelectedIndex == 0)
                this.UpdateTotalHT();
            else if (this.TabInfo.SelectedIndex == 1)
                this.ChkSuaThue_Click((object)null, (RoutedEventArgs)null);
        }

        private void ChkSuaThue_Click(object sender, RoutedEventArgs e)
        {
            FrmCACTPT1.IsInEditModeThue.Value = false;
        }

        private void FormMain_EditModeEnded(object sender, string menuItemName, RoutedEventArgs e)
        {
            this.ChkSuaTien_Click(sender, e);
            this.Voucher_Ma_nt0.Text = this.PhView[0]["ma_nt"].ToString();
            this.Voucher_Ma_nt0.Value = this.PhView[0]["ma_nt"].ToString().Equals(StartUpTrans.M_ma_nt0);
            this.Loai_tg.Text = this.PhView[0]["loai_tg"].ToString();
            this.Ma_GD_Value.Text = this.txtMa_gd.Text;
            this.Ma_GD_Value.Value = this.txtMa_gd.Text.Equals("9");
            FrmCACTPT1.IsInEditModeThue.Value = false;
        }

        private void LoadDataDu13()
        {
            this.txtSoDuKH.Value = (object)ArFuncLib.GetSdkh13(StartupBase.SasObj, this.PhView[0]["ma_kh"].ToString(), this.PhView[0]["tk"].ToString());
        }

        private void txtTy_gia_GotFocus(object sender, RoutedEventArgs e)
        {
            if (!this.Voucher_Ma_nt0.Value)
                return;
            KeyboardNavigation.SetTabNavigation((DependencyObject)this.GrNT, KeyboardNavigationMode.Continue);
            SasFormBrowes.WinAPISenkey.SenKey(ModifierKeys.None, Key.Tab);
        }

        private void txtMa_qs_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (!FrmCACTPT1.IsInEditMode.Value || e.NewFocus.GetType().Equals(typeof(SasVoucherLib.ToolBarButton)) || string.IsNullOrEmpty(this.PhView[0]["ma_qs"].ToString()) || !string.IsNullOrEmpty(this.PhView[0]["so_ct"].ToString().Trim()))
                return;
            if (string.IsNullOrEmpty(this.PhView[0]["so_cttmp"].ToString().Trim()) || !this.PhView[0]["ma_qs"].ToString().Trim().Equals(this.PhView[0]["ma_qstmp"].ToString().Trim()))
            {
                this.txtSo_ct.Text = this.GetNewSoct(StartupBase.SasObj, this.txtMa_qs.Text);
                this.PhView[0]["so_cttmp"] = (object)this.txtSo_ct.Text;
                this.PhView[0]["ma_qstmp"] = (object)this.txtMa_qs.Text;
            }
            else
                this.txtSo_ct.Text = this.PhView[0]["so_cttmp"].ToString().Trim();
        }

        private void txtghi_chu_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (Keyboard.IsKeyDown(Key.Return) && (Keyboard.IsKeyDown(Key.LeftAlt) || Keyboard.IsKeyDown(Key.RightAlt)))
            {
                TextBox textBox = sender as TextBox;
                textBox.SelectedText = Environment.NewLine;
                ++textBox.SelectionStart;
                textBox.SelectionLength = 1;
                e.Handled = true;
            }
            else
            {
                if (!Keyboard.IsKeyDown(Key.Return))
                    return;
                (this.Toolbar.FindName("btnSave") as SasVoucherLib.ToolBarButton).Focus();
                e.Handled = true;
            }
        }

        private void txtngay_lct_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtngay_lct.IsFocusWithin || (FormTrans.currActionTask != ActionTask.Add && FormTrans.currActionTask != ActionTask.Edit && FormTrans.currActionTask != ActionTask.Copy || this.txtNgay_ct.dValue.Date.Equals(this.txtngay_lct.dValue.Date)))
                return;
            int num = (int)ExMessageBox.Show(945, StartupBase.SasObj, "Ngày lập chứng từ khác với ngày hạch toán!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
        }

        private void txtMa_gd_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (this.txtMa_gd.RowResult == null || string.IsNullOrEmpty(this.txtMa_gd.Text.Trim()))
                return;
            this.Ma_GD_Value.Text = this.txtMa_gd.Text;
            this.txtTen_gd.Text = !this.M_LAN.ToUpper().Equals("V") ? this.txtMa_gd.RowResult["ten_gd2"].ToString() : this.txtMa_gd.RowResult["ten_gd"].ToString();
            this.Ma_GD_Value.Text = this.txtMa_gd.Text;
            this.Ma_GD_Value.Value = this.txtMa_gd.Text.Equals("9");
            this.SetStatusVisibleField();
            this.txtMa_gd_TextChanged((object)null, (TextChangedEventArgs)null);
        }

        private void GrdCt_PreviewGotKeyboardFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (FormTrans.currActionTask != ActionTask.Add || (this.CtView.Count != 1 || !(this.CtView[0]["dien_giaii"].ToString() == string.Empty)))
                return;
            this.CtView[0]["dien_giaii"] = this.PhView[0].Row["dien_giai"];
        }

        private void btnSoHD_Click(object sender, RoutedEventArgs e)
        {
            if (this.IsEditMode)
            {
                int num1 = (int)ExMessageBox.Show(960, StartupBase.SasObj, "Phải lưu chứng từ rồi mới phân bổ cho các hóa đơn!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else if (!this.PhData.DefaultView[0]["status"].ToString().Equals("2"))
            {
                int num2 = (int)ExMessageBox.Show(965, StartupBase.SasObj, "Phải ghi vào sổ cái rồi mới phân bổ cho hóa đơn!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
            {
                object ngayCt = (object)this.Ngay_ct;
                PbInfo pbInfo = new PbInfo(ngayCt, ngayCt, (object)"", "", "");
                pbInfo.TitleView = "Phan bo";
                Arttpb.StartUp.Procedure = StartUpTrans.CommandInfo["parameter"].ToString().Split(';');
                new Arttpb.StartUp().Pb_tt(this.Stt_rec, (IPhanbo)pbInfo);
                this.Dispatcher.BeginInvoke((Delegate)new Action(() =>
               {
                   SqlCommand sqlcmd = new SqlCommand("SELECT so_ct_tt FROM " + StartUpTrans.DmctInfo["m_phdbf"].ToString() + " WHERE stt_rec = @Stt_rec");
                   sqlcmd.Parameters.Add("@stt_rec", SqlDbType.VarChar, 50).Value = (object)this.Stt_rec;
                   DataSet dataSet = this.SasObj.ExcuteReader(sqlcmd);
                   if (dataSet != null && dataSet.Tables.Count > 0 && dataSet.Tables[0].Rows.Count > 0)
                       this.lblSo_ct_tt.Text = dataSet.Tables[0].Rows[0][0].ToString();
                   else
                       this.lblSo_ct_tt.Text = "";
               }), DispatcherPriority.Background);
            }
        }

        private void Grdhd_EditModeEnded(object sender, EditModeEndedEventArgs e)
        {
            try
            {
                DataRecord record = e.Cell.Record;
                if (FrmCACTPT1.IsInEditMode.Value && this.Grdhd.ActiveCell != null && this.CtView.Count > this.Grdhd.ActiveRecord.Index && this.CtData.GetChanges(DataRowState.Deleted) == null)
                {
                    switch (e.Cell.Field.Name)
                    {
                        case "tk_i":
                            AutoCompleteTextBox autoCompleteControl = ControlFunction.GetAutoCompleteControl(e.Editor as ControlHostEditor);
                            if (autoCompleteControl.RowResult != null)
                            {
                                if (this.M_LAN.ToUpper().Equals("V"))
                                    e.Cell.Record.Cells["ten_tk_i"].Value = autoCompleteControl.RowResult["ten_tk"];
                                else
                                    e.Cell.Record.Cells["ten_tk_i2"].Value = autoCompleteControl.RowResult["ten_tk2"];
                                break;
                            }
                            break;
                        case "tien_nt":
                            if (e.Cell.IsDataChanged)
                            {
                                if (this.txtTy_gia.Value != null && !string.IsNullOrEmpty(e.Editor.Text.Trim()) && !this.ChkSuaTien.IsChecked.Value)
                                {
                                    Decimal num = new Decimal(0);
                                    Decimal nValue1 = this.txtTy_gia.nValue;
                                    Decimal dec = FNum.ToDec((e.Cell.Record.DataItem as DataRowView)["ty_gia_ht2"]);
                                    Decimal nValue2 = (e.Editor as NumericTextBox).nValue;
                                    num = SysFunc.Round(nValue1 * nValue2, (int)Convert.ToInt16(StartUpTrans.M_ROUND));
                                    if (!this.PhView[0]["ma_nt"].ToString().ToUpper().Trim().Equals(this.M_Ma_nt0.ToUpper().Trim()))
                                    {
                                        e.Cell.Record.Cells["tien"].Value = (object)SysFunc.Round(dec * nValue2, this.M_Round);
                                        e.Cell.Record.Cells["tien_tt"].Value = (object)SysFunc.Round(nValue1 * nValue2, this.M_Round);
                                    }
                                    else
                                    {
                                        e.Cell.Record.Cells["tien"].Value = (object)SysFunc.Round(nValue1 * nValue2, this.M_Round);
                                        e.Cell.Record.Cells["tien_tt"].Value = (object)SysFunc.Round(nValue1 * nValue2, this.M_Round);
                                    }
                                    if (!e.Cell.Record.Cells["ma_nt_i"].Value.Equals((object)this.cbMa_nt.Text.Trim()))
                                        e.Cell.Record.Cells["tt_qd"].Value = (object)0;
                                    else
                                        e.Cell.Record.Cells["tt_qd"].Value = e.Editor.Value;
                                }
                                e.Cell.Record.Cells["phai_tt_nt2"].Value = (object)(FNum.ToDec(e.Cell.Record.Cells["phai_tt_nt"].Value) - (e.Editor as NumericTextBox).nValue);
                                this.Tinh_tien_cltg(e.Cell.Record);
                                this.UpdateTotalHT();
                                break;
                            }
                            break;
                        case "tien":
                            if (e.Cell.IsDataChanged)
                            {
                                this.Tinh_tien_cltg(e.Cell.Record);
                                this.UpdateTotalHT();
                                break;
                            }
                            break;
                        case "tien_tt":
                            if (e.Cell.IsDataChanged)
                            {
                                this.Tinh_tien_cltg(e.Cell.Record);
                                break;
                            }
                            break;
                        case "so_ct0":
                            if (this.isF8)
                                break;
                            if ((e.Editor.Value is DBNull || string.IsNullOrEmpty(e.Editor.Value.ToString().Trim())) && ExMessageBox.Show(795, StartupBase.SasObj, "Có nhập tiếp không?", StartupBase.SasObj.GetSysvar("M_SAS_VER").ToString(), MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                            {
                                if (this.Grdhd.ActiveRecord is DataRecord activeRecord1)
                                {
                                    int num1 = 0;
                                    Cell activeCell = this.Grdhd.ActiveCell;
                                    num1 = activeRecord1.Index;
                                    if (activeRecord1.Index == 0)
                                    {
                                        if (this.Grdhd.Records.Count == 1)
                                            this.Grdhd_AddNewRecord((object)null, (EditModeEndedEventArgs)null);
                                    }
                                    else if (activeRecord1.Index == this.Grdhd.Records.Count - 1)
                                        num1 = activeRecord1.Index - 1;
                                    int num2 = this.Grdhd.ActiveCell == null ? 0 : this.Grdhd.ActiveCell.Field.Index;
                                    this.Grdhd.ExecuteCommand(DataPresenterCommands.EndEditModeAndDiscardChanges);
                                    if (num2 >= 0)
                                    {
                                        this.CtData.Rows.Remove(this.CtView[activeRecord1.Index].Row);
                                        this.CtData.AcceptChanges();
                                        if (this.Grdhd.Records.Count > 0)
                                            this.Grdhd.ActiveRecord = this.Grdhd.Records[this.Grdhd.Records.Count - 1];
                                        this.UpdateTotalHT();
                                    }
                                }
                                this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => (this.Toolbar.FindName("btnSave") as SasVoucherLib.ToolBarButton).Focus()));
                                break;
                            }
                            if (this.isCurrentFormActive)
                                break;
                            FrmCACTPT1DSHD frmCactpT1Dshd = new FrmCACTPT1DSHD();
                            frmCactpT1Dshd.ShowHd(e.Editor.Value.ToString());
                            if (frmCactpT1Dshd.grdDSHD.ActiveRecord is DataRecord activeRecord && activeRecord.RecordType == RecordType.DataRecord)
                            {
                                this.Grdhd.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
                               {
                                   if (!this.Grdhd.IsFocused)
                                       return;
                                   SasFormBrowes.WinAPISenkey.SenKey(ModifierKeys.None, Key.Return);
                               }));
                                Decimal num = new Decimal(0);
                                string empty = string.Empty;
                                Decimal dec = FNum.ToDec(activeRecord.Cells["tien_dt"].Value);
                                string str = activeRecord.Cells["stt_rec"].Value.ToString();
                                record.Cells["so_ct0"].Value = (object)activeRecord.Cells["so_ct"].Value.ToString();
                                record.Cells["ngay_ct0"].Value = (object)Convert.ToDateTime(activeRecord.Cells["ngay_ct"].Value.ToString());
                                record.Cells["tk_i"].Value = (object)activeRecord.Cells["tk"].Value.ToString();
                                record.Cells["ma_nt_i"].Value = (object)activeRecord.Cells["ma_nt"].Value.ToString();
                                record.Cells["t_tt_nt0"].Value = activeRecord.Cells["tien_hd"].Value;
                                DataRow rateCl = StartUp.GetRateCL(activeRecord.Cells["ma_nt"].Value.ToString(), Convert.ToDateTime(activeRecord.Cells["ngay_ct"].Value), this.txtNgay_ct.dValue);
                                if (rateCl == null)
                                {
                                    (record.DataItem as DataRowView)["ty_giahtf2"] = (activeRecord.DataItem as DataRowView)["ty_giaf"];
                                    (record.DataItem as DataRowView)["ty_gia_ht2"] = (activeRecord.DataItem as DataRowView)["ty_gia"];
                                }
                                else
                                {
                                    (record.DataItem as DataRowView)["ty_giahtf2"] = rateCl["ty_giaf"];
                                    (record.DataItem as DataRowView)["ty_gia_ht2"] = rateCl["ty_gia"];
                                }
                                record.Cells["t_tt_qd"].Value = (object)dec;
                                record.Cells["phai_tt_nt"].Value = (object)(FNum.ToDec(record.Cells["t_tt_nt0"].Value) - FNum.ToDec(record.Cells["t_tt_qd"].Value));
                                record.Cells["phai_tt_nt2"].Value = (object)(FNum.ToDec(record.Cells["phai_tt_nt"].Value) - FNum.ToDec(record.Cells["tien_nt"].Value));
                                record.Cells["stt_rec_tt"].Value = (object)str;
                                if (record.Cells.Any<Cell>((Func<Cell, bool>)(x => x.Field.Name == "ma_vv_i")))
                                    record.Cells["ma_vv_i"].Value = (object)activeRecord.Cells["ma_vv"].Value.ToString();
                                if (record.Cells.Any<Cell>((Func<Cell, bool>)(x => x.Field.Name == "ma_td_i")))
                                    record.Cells["ma_td_i"].Value = (object)activeRecord.Cells["ma_td"].Value.ToString();
                                if (record.Cells.Any<Cell>((Func<Cell, bool>)(x => x.Field.Name == "ma_td2_i")))
                                    record.Cells["ma_td2_i"].Value = (object)activeRecord.Cells["ma_td2"].Value.ToString();
                                if (record.Cells.Any<Cell>((Func<Cell, bool>)(x => x.Field.Name == "ma_td3_i")))
                                    record.Cells["ma_td3_i"].Value = (object)activeRecord.Cells["ma_td3"].Value.ToString();
                                if (record.Cells.Any<Cell>((Func<Cell, bool>)(x => x.Field.Name == "so_lsx_i")))
                                    record.Cells["so_lsx_i"].Value = (object)activeRecord.Cells["so_lsx"].Value.ToString();
                                if (record.Cells.Any<Cell>((Func<Cell, bool>)(x => x.Field.Name == "so_dh_i")))
                                    record.Cells["so_dh_i"].Value = (object)activeRecord.Cells["so_dh"].Value.ToString();
                                if (record.Cells.Any<Cell>((Func<Cell, bool>)(x => x.Field.Name == "ma_bpht_i")))
                                    record.Cells["ma_bpht_i"].Value = (object)activeRecord.Cells["ma_bpht"].Value.ToString();
                                if (record.Cells.Any<Cell>((Func<Cell, bool>)(x => x.Field.Name == "ma_hd_i")))
                                    record.Cells["ma_hd_i"].Value = (object)activeRecord.Cells["ma_hd"].Value.ToString();
                                if (record.Cells.Any<Cell>((Func<Cell, bool>)(x => x.Field.Name == "ma_ku_i")))
                                    record.Cells["ma_ku_i"].Value = (object)activeRecord.Cells["ma_ku"].Value.ToString();
                                if (record.Cells.Any<Cell>((Func<Cell, bool>)(x => x.Field.Name == "ma_phi_i")))
                                    record.Cells["ma_phi_i"].Value = activeRecord.Cells["ma_phi"].Value;
                                if (record.Cells.Any<Cell>((Func<Cell, bool>)(x => x.Field.Name == "ma_sp")))
                                {
                                    record.Cells["ma_sp"].Value = activeRecord.Cells["ma_sp"].Value;
                                    break;
                                }
                                break;
                            }
                            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
                           {
                               this.Grdhd.ActiveCell = e.Cell;
                               this.Grdhd.ExecuteCommand(DataPresenterCommands.StartEditMode);
                           }));
                            break;
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void Grdhd_PreviewGotKeyboardFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if (FormTrans.currActionTask != ActionTask.Add || (this.CtView.Count != 1 || !(this.CtView[0]["dien_giaii"].ToString() == string.Empty)))
                return;
            this.CtView[0]["dien_giaii"] = this.PhView[0].Row["dien_giai"];
        }

        private bool Grdhd_AddNewRecord(object sender, EditModeEndedEventArgs e)
        {
            this.NewRowCt();
            return true;
        }

        private void Grdhd_RecordDelete(object sender, RecordsDeletedEventArgs e)
        {
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => (this.Toolbar.FindName("btnSave") as SasVoucherLib.ToolBarButton).Focus()));
        }

        private void Grdhd_KeyDown(object sender, KeyEventArgs e)
        {
            if (!FrmCACTPT1.IsInEditMode.Value || (!Keyboard.IsKeyDown(Key.N) || !Keyboard.IsKeyDown(Key.LeftCtrl) && !Keyboard.IsKeyDown(Key.RightCtrl)))
                return;
            this.NewRowCt();
            this.Grdhd.ActiveRecord = this.Grdhd.Records[this.Grdhd.Records.Count - 1];
        }

        private void Grdhd_KeyUp(object sender, KeyEventArgs e)
        {
            if (!FrmCACTPT1.IsInEditMode.Value)
                return;
            switch (e.Key)
            {
                case Key.F4:
                    this.Grdhd.ExecuteCommand(DataPresenterCommands.StartEditMode);
                    if (Keyboard.FocusedElement.GetType().Name.Equals("TextBoxAutoComplete") && !(Keyboard.FocusedElement as TextBoxAutoComplete).ParentControl.CheckLostFocus())
                        break;
                    switch (Keyboard.Modifiers)
                    {
                        case ModifierKeys.None:
                            this.NewRowCt();
                            this.Grdhd.ActiveRecord = this.Grdhd.Records[this.Grdhd.Records.Count - 1];
                            this.Grdhd.ActiveCell = (this.Grdhd.ActiveRecord as DataRecord).Cells["so_ct0"];
                            break;
                        case ModifierKeys.Control:
                            this.InsertRecord((Action)(() => this.NewRowCt()), this.Grdhd, "so_ct0");
                            break;
                    }
                    break;
                case Key.F8:
                    if (ExMessageBox.Show(975, StartupBase.SasObj, "Có xóa dòng ghi hiện thời không?", "Thông báo", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                        break;
                    this.isF8 = true;
                    if (this.Grdhd.ActiveRecord is DataRecord activeRecord)
                    {
                        Cell activeCell = this.Grdhd.ActiveCell;
                        int num1 = activeRecord.Index;
                        if (activeRecord.Index == 0)
                        {
                            if (this.Grdhd.Records.Count == 1)
                                this.Grdhd_AddNewRecord((object)null, (EditModeEndedEventArgs)null);
                        }
                        else if (activeRecord.Index == this.Grdhd.Records.Count - 1)
                            num1 = activeRecord.Index - 1;
                        int num2 = this.Grdhd.ActiveCell == null ? 0 : this.Grdhd.ActiveCell.Field.Index;
                        this.Grdhd.ExecuteCommand(DataPresenterCommands.EndEditModeAndDiscardChanges);
                        if (num2 >= 0 && activeRecord.Index >= 0)
                        {
                            StartUpTrans.DsTrans.Tables[1].Rows.Remove(StartUpTrans.DsTrans.Tables[1].DefaultView[activeRecord.Index].Row);
                            StartUpTrans.DsTrans.Tables[1].AcceptChanges();
                            if (this.Grdhd.Records.Count > 0)
                                this.Grdhd.ActiveRecord = this.Grdhd.Records[num1 > this.Grdhd.Records.Count - 1 ? this.Grdhd.Records.Count - 1 : num1];
                            this.UpdateTotalHT();
                        }
                    }
                    this.isF8 = false;
                    break;
            }
        }

        private bool isEquals(Decimal a, Decimal b, string stt_rec)
        {
            return stt_rec != this.Stt_rec || a == b;
        }

        public SasObject SasObj
        {
            get
            {
                return StartupBase.SasObj;
            }
        }

        public int M_Round
        {
            get
            {
                return StartUpTrans.M_ROUND;
            }
        }

        public int M_Round_nt
        {
            get
            {
                return StartUpTrans.M_ROUND_NT;
            }
        }

        public int M_ROUND_TY_GIA
        {
            get
            {
                return (int)Convert.ToInt16(StartupBase.SasObj.GetSysvar(nameof(M_ROUND_TY_GIA)));
            }
        }

        public string M_Ma_nt0
        {
            get
            {
                return StartUpTrans.M_ma_nt0;
            }
        }

        public Decimal Sua_tien
        {
            get
            {
                return FNum.ToDec(this.GetPhValue("sua_tien"));
            }
            set
            {
                this.SetPhValue("sua_tien", (object)value);
            }
        }

        public Decimal Sua_tggs
        {
            get
            {
                return FNum.ToDec(this.GetPhValue("sua_tggs"));
            }
            set
            {
                this.SetPhValue("sua_tggs", (object)value);
            }
        }

        public Decimal Ty_giaf
        {
            get
            {
                return FNum.ToDec(this.GetPhValue("ty_giaf"));
            }
            set
            {
                this.SetPhValue("ty_giaf", (object)value);
            }
        }

        public Decimal Ty_gia_htf
        {
            get
            {
                return FNum.ToDec(this.GetPhValue("ty_gia_ht2"));
            }
            set
            {
                this.SetPhValue("ty_gia_ht2", (object)value);
            }
        }

        public Decimal Ty_gia
        {
            get
            {
                return FNum.ToDec(this.GetPhValue("ty_gia"));
            }
            set
            {
                this.SetPhValue("ty_gia", (object)value);
            }
        }

        public Decimal Ty_gia_ht
        {
            get
            {
                return FNum.ToDec(this.GetPhValue("ty_gia_ht"));
            }
            set
            {
                this.SetPhValue("ty_gia_ht", (object)value);
            }
        }

        public Decimal mLoai_tg
        {
            get
            {
                return FNum.ToDec(this.GetPhValue("loai_tg"));
            }
            set
            {
                this.SetPhValue("loai_tg", (object)value);
            }
        }

        public DateTime Ngay_ct
        {
            get
            {
                return FDate.ToDate(this.GetPhValue("ngay_ct"));
            }
            set
            {
                this.SetPhValue("ngay_ct", (object)value);
            }
        }

        public string Stt_rec
        {
            get
            {
                return this.GetPhValue("stt_rec").ToString();
            }
            set
            {
                this.SetPhValue("stt_rec", (object)value);
            }
        }

        public string Ma_ct
        {
            get
            {
                return this.GetPhValue("ma_ct").ToString();
            }
            set
            {
                this.SetPhValue("ma_ct", (object)value);
            }
        }

        public string Ma_gd
        {
            get
            {
                return this.GetPhValue("ma_gd").ToString();
            }
            set
            {
                this.SetPhValue("ma_gd", (object)value);
            }
        }

        public string Ma_nt
        {
            get
            {
                return this.GetPhValue("ma_nt").ToString();
            }
            set
            {
                this.SetPhValue("ma_nt", (object)value);
            }
        }

        public string Ma_kh
        {
            get
            {
                return this.GetPhValue("ma_kh").ToString();
            }
            set
            {
                this.SetPhValue("ma_kh", (object)value);
            }
        }

        public string Ma_dvcs
        {
            get
            {
                return this.GetPhValue("ma_dvcs").ToString();
            }
            set
            {
                this.SetPhValue("ma_dvcs", (object)value);
            }
        }

        public string Tk
        {
            get
            {
                return this.GetPhValue("tk").ToString();
            }
            set
            {
                this.SetPhValue("tk", (object)value);
            }
        }

        public string So_ct
        {
            get
            {
                return this.GetPhValue("so_ct").ToString();
            }
            set
            {
                this.SetPhValue("so_ct", (object)value);
            }
        }

        public object GetPhValue(string columnName)
        {
            try
            {
                return this.PhData.Rows[FrmCACTPT1.iRow][columnName];
            }
            catch (Exception ex)
            {
                Type dataType = this.PhData.Columns[columnName].DataType;
                if (dataType.Equals(typeof(string)))
                    return (object)"";
                return dataType.Equals(typeof(DateTime)) ? (object)DateTime.Now.Date : (object)null;
            }
        }

        public void SetPhValue(string columnName, object value)
        {
            try
            {
                this.PhData.Rows[FrmCACTPT1.iRow][columnName] = value;
            }
            catch (Exception ex)
            {
            }
        }

        public void UpdateChanged()
        {
            this.PhData.AcceptChanges();
        }

        private DataView PhView
        {
            get
            {
                return this.PhData.DefaultView;
            }
        }

        private DataTable PhData
        {
            get
            {
                return StartUpTrans.DsTrans.Tables[0];
            }
        }

        private DataView CtView
        {
            get
            {
                return this.CtData.DefaultView;
            }
        }

        private DataTable CtData
        {
            get
            {
                return StartUpTrans.DsTrans.Tables[1];
            }
        }

        private void txtHan_tt_GotFocus(object sender, RoutedEventArgs e)
        {
        }

        private void txtDien_giai_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.CtView.Count != 1 || !(this.CtView[0]["dien_giaii"].ToString().Trim() == ""))
                return;
            this.CtView[0]["dien_giaii"] = this.PhView[0]["dien_giai"];
        }

        private void txtHan_tt_LostFocus(object sender, RoutedEventArgs e)
        {
        }

        private void Tinh_tien_cltg(DataRecord rec)
        {
            Decimal dec1 = FNum.ToDec(rec.Cells["tien"].Value);
            Decimal dec2 = FNum.ToDec(rec.Cells["tien_tt"].Value);
            rec.Cells["tien_cltg"].Value = (object)(dec2 - dec1);
        }

        private void Update_nt0()
        {
            if (this.Ma_nt != StartupBase.M_MA_NT0)
                return;
            this.PhView[0]["t_tien"] = this.PhView[0]["t_tien_tt"] = this.PhView[0]["t_tien_nt"];
            this.PhView[0]["t_tt"] = this.PhView[0]["t_tt_nt"];
            this.PhView[0]["t_tien_cltg"] = (object)0;
            foreach (DataRowView dataRowView in this.CtView)
            {
                dataRowView["tien"] = dataRowView["tien_tt"] = dataRowView["tien_nt"];
                dataRowView["tt"] = dataRowView["tt_nt"];
                dataRowView["tien_cltg"] = (object)0;
            }
        }

        private void GrdCt_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (!FrmCACTPT1.IsInEditMode.Value)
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

        private void Grdhd_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (!FrmCACTPT1.IsInEditMode.Value)
                return;
            switch (e.Key)
            {
                case Key.Up:
                    if (Keyboard.Modifiers != ModifierKeys.Control)
                        break;
                    this.MoveUp((DataRecord)this.Grdhd.ActiveRecord);
                    break;
                case Key.Down:
                    if (Keyboard.Modifiers != ModifierKeys.Control)
                        break;
                    this.MoveDown((DataRecord)this.Grdhd.ActiveRecord);
                    break;
            }
        }

        private void txtHan_tt_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (!Keyboard.IsKeyDown(Key.Return))
                return;
            (this.Toolbar.FindName("btnSave") as SasVoucherLib.ToolBarButton).Focus();
            e.Handled = true;
        }

        private void ChkTheo_doi_pt_IsEnabledChanged(
          object sender,
          DependencyPropertyChangedEventArgs e)
        {
        }

        private void txtMa_gd_TextChanged(object sender, TextChangedEventArgs e)
        {
            this.Dispatcher.BeginInvoke((Delegate)new Action(() =>
           {
               if (this.GrdLayout00 == null)
                   return;
               double pixels = 89.0;
               if (this.txtMa_gd.Text.Trim() != "2")
                   pixels = 64.0;
               this.GrdLayout00.RowDefinitions[3].Height = new GridLength(pixels);
           }), DispatcherPriority.Background);
        }

        private void ChkTheo_doi_pt_Unchecked(object sender, RoutedEventArgs e)
        {
            if (!FrmCACTPT1.IsInEditMode.Value || this.txthan_tt == null)
                return;
            StartUpTrans.DsTrans.Tables[0].DefaultView[0]["han_tt"] = (object)0;
        }

    }
}
