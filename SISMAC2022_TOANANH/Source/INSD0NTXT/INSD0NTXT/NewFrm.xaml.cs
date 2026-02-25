using Infragistics.Windows.DataPresenter;
using SasControls;
using SasDefine;
using SasFormBrowes;
using System;
using System.Collections;
using System.Data;
using System.Data.SqlClient;
using System.Windows;
using System.Windows.Input;
using System.Windows.Threading;

namespace INSD0NTXT
{
    public partial class NewFrm : Form
    {
        public static readonly DependencyProperty currRecordProperty = DependencyProperty.Register(nameof(currRecord), typeof(DataRecord), typeof(NewFrm), (PropertyMetadata)new UIPropertyMetadata((PropertyChangedCallback)null));
        public static readonly DependencyProperty M_MAU_BC_NTProperty = DependencyProperty.Register("M_MAU_BC_NT", typeof(object), typeof(NewFrm), (PropertyMetadata)new UIPropertyMetadata((object)0));
        public string stt_rec_nt = string.Empty;
        public string so_ct_old = string.Empty;
        public Decimal so_luong_old = new Decimal(0);
        public Decimal tien_old = new Decimal(0);
        public Decimal tien_nt_old = new Decimal(0);
        private EditModeBindingObject FormInEditMode;
        public DataRecord currRecord
        {
            get
            {
                return (DataRecord)this.GetValue(NewFrm.currRecordProperty);
            }
            set
            {
                this.SetValue(NewFrm.currRecordProperty, (object)value);
            }
        }

        public object ma_nt
        {
            get
            {
                return this.GetValue(NewFrm.M_MAU_BC_NTProperty);
            }
            set
            {
                this.SetValue(NewFrm.M_MAU_BC_NTProperty, value);
            }
        }

        public NewFrm()
        {
            this.InitializeComponent();
            this.FormInEditMode = (EditModeBindingObject)this.FindResource((object)"IsInEditMode");
            this.BindingSasObj = StartupBase.SasObj;
            if (StartUp.dt.Rows.Count > 0)
            {
                if (StartUp.oBrowse.ActiveRecord != null && StartUp.oBrowse.ActiveRecord.Index != -1)
                {
                    this.currRecord = StartUp.oBrowse.ActiveRecord;
                }
                else
                {
                    this.currRecord = StartUp.oBrowse.frmBrw.oBrowse.Records[0] as DataRecord;
                    StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord = StartUp.oBrowse.frmBrw.oBrowse.Records[0];
                }
            }
            this.txtSoCt.MaxLength = this.BindingSasObj.GetDatabaseFieldLength("so_ct");
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            this.txtMaKho.FilterAdd = StartUp.ma_kho.Length <= 0 ? "ma_dvcs like '" + StartupBase.SasObj.M_ma_dvcs.Trim() + "%'" : "ma_kho like '" + StartUp.ma_kho.Trim() + "%'";
            string str1 = this.BindingSasObj.GetOption("M_IP_TIEN_NT").ToString() ?? "";
            string str2 = this.BindingSasObj.GetOption("M_IP_TIEN").ToString() ?? "";
            string str3 = this.BindingSasObj.GetOption("M_IP_SL").ToString() ?? "";
            this.txtDuDauNT.Format = str1;
            this.txtDuDau.Format = str2;
            this.txtTonDau.Format = str3;
            SysFunc.LoadIcon((Window)this);
            try
            {
                switch (StartUp.currActionTask)
                {
                    case ActionTask.View:
                        if (this.currRecord != null && this.currRecord.DataItem != null && this.currRecord.RecordType == RecordType.DataRecord)
                        {
                            this.txtNgayCt.Text = this.currRecord.Cells["ngay_ct"].Value.ToString();
                            this.txtSoCt.Text = this.currRecord.Cells["so_ct"].Value.ToString().Trim().PadLeft(this.BindingSasObj.GetDatabaseFieldLength("so_ct"), ' ');
                            this.txtMaKho.Text = this.currRecord.Cells["ma_kho"].Value.ToString();
                            this.txtMaVT.Text = this.currRecord.Cells["ma_vt"].Value.ToString();
                            this.txtMaLo.Text = this.currRecord.Cells["ma_lo"].Value.ToString();
                            this.txtDuDau.Value = this.currRecord.Cells["tien"].Value;
                            this.txtTonDau.Value = this.currRecord.Cells["so_luong"].Value;
                            this.txtDuDauNT.Value = this.currRecord.Cells["tien_nt"].Value;
                            this.txtMaNt.Text = (this.currRecord.DataItem as DataRowView)["ma_nt"].ToString();
                            this.lbTenKho.Text = StartupBase.M_LAN.Equals("V") ? (this.currRecord.DataItem as DataRowView)["ten_kho"].ToString() : (this.currRecord.DataItem as DataRowView)["ten_kho2"].ToString();
                            this.lbTenVT.Text = StartupBase.M_LAN.Equals("V") ? (this.currRecord.DataItem as DataRowView)["ten_vt"].ToString() : (this.currRecord.DataItem as DataRowView)["ten_vt2"].ToString();
                            this.lbDvt.Text = (this.currRecord.DataItem as DataRowView)["dvt"].ToString();
                        }
                        this._confirmGridview.ButtonType = 1;
                        this.Dispatcher.BeginInvoke((Delegate) new Action(() => this._confirmGridview.pnlButton.btnOk.Focus()), DispatcherPriority.Background);
                        break;
                    case ActionTask.Add:
                        if (this.currRecord != null && this.currRecord.DataItem != null && this.currRecord.RecordType == RecordType.DataRecord)
                        {
                            this.txtNgayCt.Text = this.currRecord.Cells["ngay_ct"].Value.ToString();
                            this.txtSoCt.Text = this.currRecord.Cells["so_ct"].Value.ToString().Trim().PadLeft(this.BindingSasObj.GetDatabaseFieldLength("so_ct"), ' ');
                            this.txtMaKho.Text = this.currRecord.Cells["ma_kho"].Value.ToString();
                            this.txtMaVT.Text = this.currRecord.Cells["ma_vt"].Value.ToString();
                            this.txtMaLo.Text = this.currRecord.Cells["ma_lo"].Value.ToString();
                            this.txtDuDau.Value = this.currRecord.Cells["tien"].Value;
                            this.txtTonDau.Value = this.currRecord.Cells["so_luong"].Value;
                            this.txtDuDauNT.Value = this.currRecord.Cells["tien_nt"].Value;
                            this.txtMaNt.Text = (this.currRecord.DataItem as DataRowView)["ma_nt"].ToString();
                            this.lbTenKho.Text = StartupBase.M_LAN.Equals("V") ? (this.currRecord.DataItem as DataRowView)["ten_kho"].ToString() : (this.currRecord.DataItem as DataRowView)["ten_kho2"].ToString();
                            this.lbTenVT.Text = StartupBase.M_LAN.Equals("V") ? (this.currRecord.DataItem as DataRowView)["ten_vt"].ToString() : (this.currRecord.DataItem as DataRowView)["ten_vt2"].ToString();
                            this.lbDvt.Text = (this.currRecord.DataItem as DataRowView)["dvt"].ToString();
                        }
                        else
                        {
                            this.txtNgayCt.Text = StartUp.M_NGAY_KY1.AddDays(-1.0).Date.ToString();
                            this.txtMaNt.Text = StartupBase.M_MA_NT0;
                        }
                        this.txtNgayCt.Focus();
                        break;
                    case ActionTask.Edit:
                        if (this.currRecord == null || this.currRecord.DataItem == null || this.currRecord.RecordType != RecordType.DataRecord)
                            break;
                        this.stt_rec_nt = this.currRecord.Cells["stt_rec_nt"].Value.ToString();
                        this.txtNgayCt.Text = this.currRecord.Cells["ngay_ct"].Value.ToString();
                        this.txtSoCt.Text = this.so_ct_old = this.currRecord.Cells["so_ct"].Value.ToString().Trim().PadLeft(this.BindingSasObj.GetDatabaseFieldLength("so_ct"), ' ');
                        this.txtMaKho.Text = this.currRecord.Cells["ma_kho"].Value.ToString();
                        this.txtMaVT.Text = this.currRecord.Cells["ma_vt"].Value.ToString();
                        this.txtMaLo.Text = this.currRecord.Cells["ma_lo"].Value.ToString();
                        this.txtDuDau.Value = (object)(this.tien_old = Decimal.Parse(this.currRecord.Cells["tien"].Value.ToString()));
                        this.txtTonDau.Value = (object)(this.so_luong_old = Decimal.Parse(this.currRecord.Cells["so_luong"].Value.ToString()));
                        this.txtDuDauNT.Value = (object)(this.tien_nt_old = Decimal.Parse(this.currRecord.Cells["tien_nt"].Value.ToString()));
                        this.txtMaNt.Text = (this.currRecord.DataItem as DataRowView)["ma_nt"].ToString();
                        this.lbTenKho.Text = StartupBase.M_LAN.Equals("V") ? (this.currRecord.DataItem as DataRowView)["ten_kho"].ToString() : (this.currRecord.DataItem as DataRowView)["ten_kho2"].ToString();
                        this.lbTenVT.Text = StartupBase.M_LAN.Equals("V") ? (this.currRecord.DataItem as DataRowView)["ten_vt"].ToString() : (this.currRecord.DataItem as DataRowView)["ten_vt2"].ToString();
                        this.lbDvt.Text = (this.currRecord.DataItem as DataRowView)["dvt"].ToString();
                        this.txtNgayCt.Focus();
                        break;
                }
            }
            catch (Exception ex)
            {
                int num = (int)MessageBox.Show(ex.Message);
            }
        }

        public void EnableEditMode(bool isEditMode)
        {
            this.FormInEditMode.IsEditMode = isEditMode;
        }

        private void _confirmGridview_OnOk(object sender, RoutedEventArgs e)
        {
            try
            {
                if (Keyboard.FocusedElement.GetType().Equals(typeof(TextBoxAutoComplete)))
                {
                    TextBoxAutoComplete focusedElement = Keyboard.FocusedElement as TextBoxAutoComplete;
                    if (focusedElement.ParentControl != null && !focusedElement.ParentControl.CheckLostFocus())
                        return;
                }
                if (this.IsValid())
                {
                    if (StartUp.currActionTask != ActionTask.View && this.checkExistsSoCt(this.txtSoCt.Text.Trim()) && ExMessageBox.Show(1780, this.BindingSasObj, "Có chứng từ trùng số. Có lưu chứng từ này không?", "", MessageBoxButton.YesNo, MessageBoxImage.Question) == MessageBoxResult.No)
                    {
                        this.txtSoCt.Focus();
                    }
                    else
                    {
                        switch (StartUp.currActionTask)
                        {
                            case ActionTask.View:
                                this.Close();
                                break;
                            case ActionTask.Add:
                                string empty = string.Empty;
                                SqlCommand sqlcmd1 = new SqlCommand();
                                sqlcmd1.CommandText = "Exec [GetSttRec] @ma_ct, @ws_id";
                                sqlcmd1.Parameters.Add("@ma_ct", SqlDbType.VarChar).Value = (object)StartUp.Ma_ct;
                                sqlcmd1.Parameters.Add("@ws_id", SqlDbType.VarChar).Value = (object)this.BindingSasObj.GetOption("M_WS_ID").ToString();
                                string str1 = this.BindingSasObj.ExcuteScalar(sqlcmd1).ToString();
                                SqlCommand sqlcmd2 = new SqlCommand();
                                sqlcmd2.CommandText = "Exec INSD0NTXT @ptype, @stt_rec_nt, @ngay_ct, @so_ct, @ma_kho, @ma_vt, @ma_nt, @so_luong, @tien, @tien_nt, @date, @time, @user_id, @ma_lo";
                                sqlcmd2.Parameters.Add("@ptype", SqlDbType.Int).Value = (object)0;
                                sqlcmd2.Parameters.Add("@stt_rec_nt", SqlDbType.VarChar).Value = (object)str1;
                                sqlcmd2.Parameters.Add("@ngay_ct", SqlDbType.SmallDateTime).Value = (object)Convert.ToDateTime(this.txtNgayCt.dValue).Date;
                                sqlcmd2.Parameters.Add("@so_ct", SqlDbType.VarChar).Value = (object)this.txtSoCt.Text.Trim().PadLeft(this.BindingSasObj.GetDatabaseFieldLength("so_ct"), ' ');
                                sqlcmd2.Parameters.Add("@ma_kho", SqlDbType.VarChar).Value = (object)this.txtMaKho.Text.Trim();
                                sqlcmd2.Parameters.Add("@ma_vt", SqlDbType.VarChar).Value = (object)this.txtMaVT.Text.Trim();
                                sqlcmd2.Parameters.Add("@ma_nt", SqlDbType.VarChar).Value = (object)this.txtMaNt.Text.Trim();
                                sqlcmd2.Parameters.Add("@so_luong", SqlDbType.Decimal).Value = (object)this.txtTonDau.nValue;
                                sqlcmd2.Parameters.Add("@tien", SqlDbType.Decimal).Value = (object)this.txtDuDau.nValue;
                                sqlcmd2.Parameters.Add("@tien_nt", SqlDbType.Decimal).Value = (object)this.txtDuDauNT.nValue;
                                sqlcmd2.Parameters.Add("@date", SqlDbType.SmallDateTime).Value = (object)DateTime.Now.Date;
                                sqlcmd2.Parameters.Add("@time", SqlDbType.VarChar).Value = (object)DateTime.Now.TimeOfDay.ToString().Substring(0, 8);
                                sqlcmd2.Parameters.Add("@user_id", SqlDbType.Char).Value = (object)StartUp.M_User_Id.ToString();
                                sqlcmd2.Parameters.Add("@ma_lo", SqlDbType.VarChar).Value = (object)this.txtMaLo.Text.Trim();
                                if (this.BindingSasObj.ExcuteNonQuery(sqlcmd2) > 0)
                                {
                                    SqlCommand sqlcmd3 = new SqlCommand();
                                    sqlcmd3.CommandText = "Exec INSD0NTXT_Update @ma_kho, @ma_vt, @so_luong, @tien, @tien_nt, @so_luong_old, @tien_old, @tien_nt_old, @date, @time, @user_id, @ma_lo";
                                    sqlcmd3.Parameters.Add("@ma_kho", SqlDbType.VarChar).Value = (object)this.txtMaKho.Text.Trim();
                                    sqlcmd3.Parameters.Add("@ma_vt", SqlDbType.VarChar).Value = (object)this.txtMaVT.Text.Trim();
                                    sqlcmd3.Parameters.Add("@so_luong", SqlDbType.Decimal).Value = (object)this.txtTonDau.nValue;
                                    sqlcmd3.Parameters.Add("@tien", SqlDbType.Decimal).Value = (object)this.txtDuDau.nValue;
                                    sqlcmd3.Parameters.Add("@tien_nt", SqlDbType.Decimal).Value = (object)this.txtDuDauNT.nValue;
                                    sqlcmd3.Parameters.Add("@so_luong_old", SqlDbType.Decimal).Value = (object)0;
                                    sqlcmd3.Parameters.Add("@tien_old", SqlDbType.Decimal).Value = (object)0;
                                    sqlcmd3.Parameters.Add("@tien_nt_old", SqlDbType.Decimal).Value = (object)0;
                                    sqlcmd3.Parameters.Add("@date", SqlDbType.SmallDateTime).Value= DateTime.Now.Date;
                                    sqlcmd3.Parameters.Add("@time", SqlDbType.VarChar).Value= DateTime.Now.ToString("HH:mm:ss");
                                    sqlcmd3.Parameters.Add("@user_id", SqlDbType.Char).Value = (object)StartUp.M_User_Id.ToString();
                                    sqlcmd3.Parameters.Add("@ma_lo", SqlDbType.VarChar).Value = (object)this.txtMaLo.Text.Trim();
                                    this.BindingSasObj.ExcuteNonQuery(sqlcmd3);
                                    StartUp.dt = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[0];
                                    StartUp.oBrowse.frmBrw.oBrowse.DataSource = (IEnumerable)StartUp.dt.DefaultView;
                                    for (int index = 0; index < StartUp.dt.Rows.Count; ++index)
                                    {
                                        DataRow _dr = StartUp.dt.Rows[index];
                                        if (_dr["stt_rec_nt"].ToString().Trim() == str1.Trim())
                                            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate) new Action(() => StartUp.oBrowse.frmBrw.oBrowse.ActiveDataItem = (object)_dr));
                                    }
                                }
                                this.Close();
                                break;
                            case ActionTask.Edit:
                                SqlCommand sqlcmd4 = new SqlCommand();
                                sqlcmd4.CommandText = "Exec INSD0NTXT @ptype, @stt_rec_nt, @ngay_ct, @so_ct, @ma_kho, @ma_vt, @ma_nt, @so_luong, @tien, @tien_nt, @date, @time, @user_id, @ma_lo";
                                sqlcmd4.Parameters.Add("@ptype", SqlDbType.Int).Value = (object)1;
                                sqlcmd4.Parameters.Add("@stt_rec_nt", SqlDbType.VarChar).Value = (object)this.stt_rec_nt;
                                sqlcmd4.Parameters.Add("@ngay_ct", SqlDbType.SmallDateTime).Value = (object)Convert.ToDateTime(this.txtNgayCt.dValue).Date;
                                sqlcmd4.Parameters.Add("@so_ct", SqlDbType.VarChar).Value = (object)this.txtSoCt.Text.Trim().PadLeft(this.BindingSasObj.GetDatabaseFieldLength("so_ct"), ' ');
                                sqlcmd4.Parameters.Add("@ma_kho", SqlDbType.VarChar).Value = (object)this.txtMaKho.Text.Trim();
                                sqlcmd4.Parameters.Add("@ma_vt", SqlDbType.VarChar).Value = (object)this.txtMaVT.Text.Trim();
                                sqlcmd4.Parameters.Add("@ma_nt", SqlDbType.VarChar).Value = (object)this.txtMaNt.Text.Trim();
                                sqlcmd4.Parameters.Add("@so_luong", SqlDbType.Decimal).Value = (object)this.txtTonDau.nValue;
                                sqlcmd4.Parameters.Add("@tien", SqlDbType.Decimal).Value = (object)this.txtDuDau.nValue;
                                sqlcmd4.Parameters.Add("@tien_nt", SqlDbType.Decimal).Value = (object)this.txtDuDauNT.nValue;
                                sqlcmd4.Parameters.Add("@date", SqlDbType.SmallDateTime).Value = (object)DateTime.Now.Date;
                                sqlcmd4.Parameters.Add("@time", SqlDbType.VarChar).Value = (object)DateTime.Now.ToString("HH:mm:ss");
                                sqlcmd4.Parameters.Add("@user_id", SqlDbType.Char).Value = (object)StartUp.M_User_Id.ToString();
                                sqlcmd4.Parameters.Add("@ma_lo", SqlDbType.VarChar).Value = (object)this.txtMaLo.Text.Trim();
                                if (this.BindingSasObj.ExcuteNonQuery(sqlcmd4) > 0)
                                {
                                    SqlCommand sqlcmd3 = new SqlCommand();
                                    sqlcmd3.CommandText = "Exec INSD0NTXT_Update @ma_kho, @ma_vt, @so_luong, @tien, @tien_nt, @so_luong_old, @tien_old, @tien_nt_old, @date, @time, @user_id, @ma_lo";
                                    sqlcmd3.Parameters.Add("@ma_kho", SqlDbType.VarChar).Value = (object)this.txtMaKho.Text.Trim();
                                    sqlcmd3.Parameters.Add("@ma_vt", SqlDbType.VarChar).Value = (object)this.txtMaVT.Text.Trim();
                                    sqlcmd3.Parameters.Add("@so_luong", SqlDbType.Decimal).Value = (object)this.txtTonDau.nValue;
                                    sqlcmd3.Parameters.Add("@tien", SqlDbType.Decimal).Value = (object)this.txtDuDau.nValue;
                                    sqlcmd3.Parameters.Add("@tien_nt", SqlDbType.Decimal).Value = (object)this.txtDuDauNT.nValue;
                                    sqlcmd3.Parameters.Add("@so_luong_old", SqlDbType.Decimal).Value = (object)this.so_luong_old;
                                    sqlcmd3.Parameters.Add("@tien_old", SqlDbType.Decimal).Value = (object)this.tien_old;
                                    sqlcmd3.Parameters.Add("@tien_nt_old", SqlDbType.Decimal).Value = (object)this.tien_nt_old;
                                    sqlcmd3.Parameters.Add("@date", SqlDbType.SmallDateTime).Value = DateTime.Now.Date;
                                    sqlcmd3.Parameters.Add("@time", SqlDbType.VarChar).Value= DateTime.Now.ToString("HH:mm:ss");
                                    sqlcmd3.Parameters.Add("@user_id", SqlDbType.Char).Value = (object)StartUp.M_User_Id.ToString();
                                    sqlcmd3.Parameters.Add("@ma_lo", SqlDbType.VarChar).Value = (object)this.txtMaLo.Text.Trim();
                                    this.BindingSasObj.ExcuteNonQuery(sqlcmd3);
                                    this.currRecord.Cells["ngay_ct"].Value = (object)this.txtNgayCt.dValue;
                                    this.currRecord.Cells["so_ct"].Value = (object)this.txtSoCt.Text.Trim().PadLeft(this.BindingSasObj.GetDatabaseFieldLength("so_ct"), ' ');
                                    this.currRecord.Cells["ma_kho"].Value = (object)this.txtMaKho.Text.Trim();
                                    this.currRecord.Cells["ma_vt"].Value = (object)this.txtMaVT.Text.Trim();
                                    this.currRecord.Cells["ma_lo"].Value = (object)this.txtMaLo.Text.Trim();
                                    if (this.txtMaVT != null && this.txtMaVT.RowResult != null)
                                        this.currRecord.Cells["ten_vt"].Value = (object)this.txtMaVT.RowResult["ten_vt"].ToString().Trim();
                                    this.currRecord.Cells["ma_nt"].Value = (object)this.txtMaNt.Text.Trim();
                                    this.currRecord.Cells["date"].Value= DateTime.Now.Date;
                                    this.currRecord.Cells["time"].Value = DateTime.Now.ToString("HH:mm:ss");
                                    this.currRecord.Cells["user_name"].Value = (object)StartUp.M_User_Name;
                                    this.currRecord.Cells["so_luong"].Value = (object)this.txtTonDau.nValue;
                                    this.currRecord.Cells["tien"].Value = (object)this.txtDuDau.nValue;
                                    this.currRecord.Cells["tien_nt"].Value = (object)this.txtDuDauNT.nValue;
                                }
                                this.Close();
                                break;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                int num = (int)MessageBox.Show(ex.Message);
            }
        }

        private void INSD0_Closed(object sender, EventArgs e)
        {
        }

        private bool IsValid()
        {
            bool flag = true;
            if (StartUp.currActionTask != ActionTask.View)
            {
                this.txtMaKho.SearchInit();
                if (string.IsNullOrEmpty(this.txtMaKho.Text.Trim()))
                {
                    flag = false;
                    int num = (int)ExMessageBox.Show(1785, this.BindingSasObj, "Chưa nhập mã kho!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.txtMaKho.IsFocus = true;
                }
                else if (this.txtMaKho.RowResult == null)
                {
                    flag = false;
                    int num = (int)ExMessageBox.Show(1787, this.BindingSasObj, "Mã kho không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.txtMaKho.IsFocus = true;
                }
                else if (string.IsNullOrEmpty(this.txtMaVT.Text.Trim()))
                {
                    flag = false;
                    int num = (int)ExMessageBox.Show(1790, this.BindingSasObj, "Chưa nhập mã vật tư!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.txtMaVT.IsFocus = true;
                }
                else if (!string.IsNullOrEmpty(this.txtNgayCt.dValue.ToString()) && this.txtNgayCt.dValue >= StartUp.M_NGAY_KY1)
                {
                    flag = false;
                    int num = (int)ExMessageBox.Show(1795, this.BindingSasObj, "Ngày chứng từ không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.txtNgayCt.Focus();
                }
            }
            return flag;
        }

        private bool checkExistsSoCt(string so_ct)
        {
            SqlCommand sqlcmd = new SqlCommand();
            sqlcmd.CommandText = "Select count(stt_rec_nt) From cdntxt Where LTRIM(RTRIM(so_ct)) = @so_ct and stt_rec_nt <> @stt_rec_nt";
            sqlcmd.Parameters.Add("@so_ct", SqlDbType.VarChar).Value = (object)so_ct;
            sqlcmd.Parameters.Add("@stt_rec_nt", SqlDbType.VarChar).Value = (object)this.stt_rec_nt;
            return int.Parse(this.BindingSasObj.ExcuteScalar(sqlcmd).ToString()) != 0;
        }

        private void INSD0_KeyDown(object sender, KeyEventArgs e)
        {
            if (!e.Key.Equals((object)Key.Escape))
                return;
            this.Close();
        }

        private void txtMaVT_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtMaVT.RowResult != null)
            {
                this.lbTenVT.Text = StartupBase.M_LAN.Equals("V") ? this.txtMaVT.RowResult["ten_vt"].ToString() : this.txtMaVT.RowResult["ten_vt2"].ToString();
                this.lbDvt.Text = this.txtMaVT.RowResult["dvt"].ToString();

                string str2 = " ma_vt LIKE '" + this.txtMaVT.Text.ToString().Trim() + "' ";
                str2 = str2 + " AND ngay_lo <= '" + string.Format("{0:yyyyMMdd}", StartUp.M_NGAY_KY1.ToShortDateString()) + "'";

                this.txtMaLo.FilterAdd = str2;
            }
            else
            {
                this.lbTenVT.Text = string.Empty;
                this.lbDvt.Text = string.Empty;
            }
        }

        private void txtMaKho_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtMaKho.RowResult != null)
                this.lbTenKho.Text = StartupBase.M_LAN.Equals("V") ? this.txtMaKho.RowResult["ten_kho"].ToString() : this.txtMaKho.RowResult["ten_kho2"].ToString();
            else
                this.lbTenKho.Text = string.Empty;
        }

        private void _confirmGridview_OnCancel(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        private void txtTonDau_GotFocus(object sender, RoutedEventArgs e)
        {
            this.txtTonDau.SelectAll();
        }

        private void txtDuDau_GotFocus(object sender, RoutedEventArgs e)
        {
            this.txtDuDau.SelectAll();
        }

        private void txtDuDauNT_GotFocus(object sender, RoutedEventArgs e)
        {
            this.txtDuDauNT.SelectAll();
        }

        private void txtSoCt_GotFocus(object sender, RoutedEventArgs e)
        {
            this.txtSoCt.SelectAll();
        }
    }
}
