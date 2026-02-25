using Infragistics.Windows.DataPresenter;
using SasControls;
using SasDefine;
using SasFormBrowes;
using System;
using System.Collections;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Markup;
using System.Windows.Threading;

namespace INSD0
{
    public partial class NewFrm : Form
    {
        public static readonly DependencyProperty currRecordProperty = DependencyProperty.Register(nameof(currRecord), typeof(DataRecord), typeof(NewFrm), (PropertyMetadata)new UIPropertyMetadata((PropertyChangedCallback)null));
        private string ma_kh_old = string.Empty;
        private string ma_lo_old = string.Empty;
        private string tk_old = string.Empty;
        private string M_LAN = string.Empty;
        public bool IsChanged = false;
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

        public NewFrm()
        {
            this.InitializeComponent();
            this.FormInEditMode = (EditModeBindingObject)this.FindResource((object)"IsInEditMode");
            this.BindingSasObj = StartupBase.SasObj;
            if (StartUp.dt.Rows.Count <= 0)
                return;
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

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            this.M_LAN = this.BindingSasObj.GetOption("M_LAN").ToString();
            AutoCompleteTextBox txtMaKho = this.txtMaKho;
            txtMaKho.FilterAdd = txtMaKho.FilterAdd + " ma_kho like '" + StartUp.ma_kho.Trim() + "%' AND ma_dvcs LIKE '" + StartupBase.SasObj.M_ma_dvcs.Trim() + "%' AND ton_kho_vv = 0";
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
                            this.txtMaKho.Text = this.currRecord.Cells["ma_kho"].Value.ToString();
                            this.txtMaVT.Text = this.currRecord.Cells["ma_vt"].Value.ToString();
                            this.txtMaLo.Text = this.currRecord.Cells["ma_lo"].Value.ToString();
                            this.txtDuDau.Text = this.currRecord.Cells["du00"].Value.ToString();
                            this.txtTonDau.Text = this.currRecord.Cells["ton00"].Value.ToString();
                            this.txtDuDauNT.Text = this.currRecord.Cells["du_nt00"].Value.ToString();
                            this.lbTenKho.Text = StartupBase.M_LAN.Equals("V") ? (this.currRecord.DataItem as DataRowView)["ten_kho"].ToString() : (this.currRecord.DataItem as DataRowView)["ten_kho2"].ToString();
                            this.lbTenVT.Text = StartupBase.M_LAN.Equals("V") ? (this.currRecord.DataItem as DataRowView)["ten_vt"].ToString() : (this.currRecord.DataItem as DataRowView)["ten_vt2"].ToString();
                            this.lbTenLo.Text = StartupBase.M_LAN.Equals("V") ? (this.currRecord.DataItem as DataRowView)["ten_lo"].ToString() : (this.currRecord.DataItem as DataRowView)["ten_lo2"].ToString();
                        }
                        this._confirmGridview.ButtonType = 1;
                        this.Dispatcher.BeginInvoke((Delegate)new Action(() => this._confirmGridview.pnlButton.btnOk.Focus()), DispatcherPriority.Background);
                        break;
                    case ActionTask.Add:
                        if (this.currRecord != null && this.currRecord.DataItem != null && this.currRecord.RecordType == RecordType.DataRecord)
                        {
                            this.txtMaKho.Text = this.currRecord.Cells["ma_kho"].Value.ToString();
                            this.lbTenKho.Text = StartupBase.M_LAN.Equals("V") ? (this.currRecord.DataItem as DataRowView)["ten_kho"].ToString() : (this.currRecord.DataItem as DataRowView)["ten_kho2"].ToString();
                        }
                        this.txtMaKho.IsFocus = true;
                        break;
                    case ActionTask.Edit:
                        if (this.currRecord == null || this.currRecord.DataItem == null || this.currRecord.RecordType != RecordType.DataRecord)
                            break;
                        this.txtMaKho.Text = this.tk_old = this.currRecord.Cells["ma_kho"].Value.ToString();
                        this.txtMaVT.Text = this.ma_kh_old = this.currRecord.Cells["ma_vt"].Value.ToString();
                        this.txtMaLo.Text = this.ma_lo_old = this.currRecord.Cells["ma_lo"].Value.ToString();
                        this.txtDuDau.Value = this.currRecord.Cells["du00"].Value;
                        this.txtTonDau.Value = this.currRecord.Cells["ton00"].Value;
                        this.txtDuDauNT.Value = this.currRecord.Cells["du_nt00"].Value;
                        this.lbTenKho.Text = StartupBase.M_LAN.Equals("V") ? (this.currRecord.DataItem as DataRowView)["ten_kho"].ToString() : (this.currRecord.DataItem as DataRowView)["ten_kho2"].ToString();
                        this.lbTenVT.Text = StartupBase.M_LAN.Equals("V") ? (this.currRecord.DataItem as DataRowView)["ten_vt"].ToString() : (this.currRecord.DataItem as DataRowView)["ten_vt2"].ToString();
                        this.lbTenLo.Text = StartupBase.M_LAN.Equals("V") ? (this.currRecord.DataItem as DataRowView)["ten_lo"].ToString() : (this.currRecord.DataItem as DataRowView)["ten_lo2"].ToString();
                        this.txtMaKho.IsFocus = true;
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
                    string _listSQlKeyValue1 = "" + this.txtMaLo.Text.Trim() + ";" + this.txtMaVT.Text.Trim() + ";" + this.txtMaKho.Text.Trim() + ";" + NgayTC.GetYearOfDate(StartUp.M_NGAY_KY1);

                    string _listSQlKeyValue2 = "" + this.ma_lo_old.Trim() + ";" + this.ma_kh_old.Trim() + ";" + this.tk_old.Trim() + ";" + NgayTC.GetYearOfDate(StartUp.M_NGAY_KY1);

                    string sqlfilter1 = StartUp.CreateSqlfilter(StartUp.SqlTableKey, _listSQlKeyValue1);
                    string sqlfilter2 = StartUp.CreateSqlfilter(StartUp.SqlTableKey, _listSQlKeyValue2);
                    bool flag1 = true;
                    if (_listSQlKeyValue1.Equals(_listSQlKeyValue2))
                        flag1 = false;
                    bool flag2 = !flag1 || this.BindingSasObj.ExcuteReader(new SqlCommand("Select * from " + StartUp.sqlTableName + " WHERE " + sqlfilter1)).Tables[0].Rows.Count == 0;
                    bool flag3 = false;
                    switch (StartUp.currActionTask)
                    {
                        case ActionTask.View:
                            this.Close();
                            break;
                        case ActionTask.Add:
                            string sqlfilter3 = StartUp.CreateSqlfilter(StartUp.SqlTableKey, _listSQlKeyValue1);
                            if (this.BindingSasObj.ExcuteReader(new SqlCommand("Select * from " + StartUp.sqlTableName + " WHERE " + sqlfilter3)).Tables[0].Rows.Count != 0)
                            {
                                int num = (int)ExMessageBox.Show(1720, StartupBase.SasObj, "Tồn kho của mã vật tư này đã có!", this.BindingSasObj.GetSysvar("M_SAS_VER").ToString(), MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                break;
                            }
                            string str1 = "Insert into " + StartUp.sqlTableName + " (nam,ma_kho,ma_vt,ma_lo,ton00,du00,du_nt00,[date],[time],user_id,date0,time0,user_id0) " + "VALUES " + " (@nam,@ma_kho,@ma_vt,@ma_lo,@ton00,@du00,@du_nt00,@date,@time,@user_id,@date0,@time0,@user_id0)";
                            SqlCommand sqlcmd1 = new SqlCommand();
                            sqlcmd1.CommandText = str1;
                            sqlcmd1.Parameters.Add("@nam", SqlDbType.Char).Value = NgayTC.GetYearOfDate(StartUp.M_NGAY_KY1).ToString();
                            sqlcmd1.Parameters.Add("@ma_kho", SqlDbType.VarChar).Value = this.txtMaKho.Text.Trim();
                            sqlcmd1.Parameters.Add("@ma_vt", SqlDbType.VarChar).Value = this.txtMaVT.Text.Trim();
                            sqlcmd1.Parameters.Add("@ma_lo", SqlDbType.VarChar).Value = this.txtMaLo.Text.Trim();
                            sqlcmd1.Parameters.Add("@ton00", SqlDbType.Decimal).Value = this.txtTonDau.nValue;
                            sqlcmd1.Parameters.Add("@du00", SqlDbType.Decimal).Value = this.txtDuDau.nValue;
                            sqlcmd1.Parameters.Add("@du_nt00", SqlDbType.Decimal).Value = this.txtDuDauNT.nValue;
                            sqlcmd1.Parameters.Add("@date0", SqlDbType.VarChar).Value = DateTime.Now.Date.ToString("yyyyMMdd");
                            sqlcmd1.Parameters.Add("@time0", SqlDbType.Char).Value = DateTime.Now.ToString("HH:mm:ss");
                            sqlcmd1.Parameters.Add("@user_id0", SqlDbType.VarChar).Value = StartUp.M_User_Id.ToString();
                            sqlcmd1.Parameters.Add("@date", SqlDbType.VarChar).Value = DateTime.Now.Date.ToString("yyyyMMdd");
                            sqlcmd1.Parameters.Add("@time", SqlDbType.Char).Value = DateTime.Now.ToString("HH:mm:ss");
                            sqlcmd1.Parameters.Add("@user_id", SqlDbType.VarChar).Value = StartUp.M_User_Id.ToString();
                            if (this.BindingSasObj.ExcuteNonQuery(sqlcmd1) > 0)
                            {
                                StartUp.dt = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[0];
                                StartUp.oBrowse.frmBrw.oBrowse.DataSource = (IEnumerable)StartUp.dt.DefaultView;
                                for (int index = 0; index < StartUp.dt.Rows.Count; ++index)
                                {
                                    DataRow _dr = StartUp.dt.Rows[index];
                                    if (_dr["ma_kho"].ToString().Trim() == this.txtMaKho.Text.Trim() && _dr["ma_vt"].ToString().Trim() == this.txtMaVT.Text.Trim())
                                        this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => StartUp.oBrowse.frmBrw.oBrowse.ActiveDataItem = (object)_dr));
                                }
                                flag3 = true;
                            }
                            this.Close();
                            break;
                        case ActionTask.Edit:
                            if (flag2)
                            {
                                string str3 = "Update " + StartUp.sqlTableName + " Set " + "ma_kho =@ma_kho, " + "ma_vt =@ma_vt, " + "ma_lo =@ma_lo, " + "ton00=@ton00, " + "du00=@du00, " + "du_nt00=@du_nt00, " + "[date]=@date, " + "[time]=@time, " + "user_id=@user_id " + " WHERE " + sqlfilter2;
                                SqlCommand sqlcmd2 = new SqlCommand();
                                sqlcmd2.CommandText = str3;
                                sqlcmd2.Parameters.Add("@ma_kho", SqlDbType.VarChar).Value = this.txtMaKho.Text.Trim();
                                sqlcmd2.Parameters.Add("@ma_vt", SqlDbType.VarChar).Value = this.txtMaVT.Text.Trim();
                                sqlcmd2.Parameters.Add("@ma_lo", SqlDbType.VarChar).Value = this.txtMaLo.Text.Trim();
                                sqlcmd2.Parameters.Add("@ton00", SqlDbType.Decimal).Value = this.txtTonDau.nValue;
                                sqlcmd2.Parameters.Add("@du00", SqlDbType.Decimal).Value = this.txtDuDau.nValue;
                                sqlcmd2.Parameters.Add("@du_nt00", SqlDbType.Decimal).Value = this.txtDuDauNT.nValue;
                                sqlcmd2.Parameters.Add("@date", SqlDbType.VarChar).Value = DateTime.Now.Date.ToString("yyyyMMdd");
                                sqlcmd2.Parameters.Add("@time", SqlDbType.Char).Value = DateTime.Now.ToString("HH:mm:ss");
                                sqlcmd2.Parameters.Add("@user_id", SqlDbType.VarChar).Value = StartUp.M_User_Id.ToString();
                                string a = this.BindingSasObj.SqlString(sqlcmd2);
                                if (this.BindingSasObj.ExcuteNonQuery(sqlcmd2) > 0)
                                {
                                    if (this.txtMaKho.RowResult != null)
                                        this.currRecord.Cells["ma_dvcs"].Value = this.txtMaKho.RowResult["ma_dvcs"].ToString().Trim();
                                    this.currRecord.Cells["ma_kho"].Value = this.txtMaKho.Text.Trim();
                                    this.currRecord.Cells["ma_vt"].Value = this.txtMaVT.Text.Trim();
                                    this.currRecord.Cells["ma_lo"].Value = this.txtMaLo.Text.Trim();
                                    if (this.txtMaVT != null && this.txtMaVT.RowResult != null)
                                    {
                                        (this.currRecord.DataItem as DataRowView)["ten_vt"] = this.txtMaVT.RowResult["ten_vt"].ToString().Trim();
                                        (this.currRecord.DataItem as DataRowView)["ten_vt2"] = this.txtMaVT.RowResult["ten_vt2"].ToString().Trim();
                                        this.currRecord.Cells["tk_vt"].Value = this.txtMaVT.RowResult["tk_vt"].ToString().Trim();
                                        this.currRecord.Cells["nh_vt1"].Value = this.txtMaVT.RowResult["nh_vt1"].ToString().Trim();
                                        this.currRecord.Cells["nh_vt2"].Value = this.txtMaVT.RowResult["nh_vt2"].ToString().Trim();
                                        this.currRecord.Cells["nh_vt3"].Value = this.txtMaVT.RowResult["nh_vt3"].ToString().Trim();
                                    }
                                    this.currRecord.Cells["date"].Value = DateTime.Now.Date;
                                    this.currRecord.Cells["time"].Value = DateTime.Now.ToString("HH:mm:ss");
                                    this.currRecord.Cells["user_name"].Value = StartUp.M_User_Name;
                                    this.currRecord.Cells["ton00"].Value = this.txtTonDau.nValue;
                                    this.currRecord.Cells["du00"].Value = this.txtDuDau.nValue;
                                    this.currRecord.Cells["du_nt00"].Value = this.txtDuDauNT.nValue;
                                    flag3 = true;
                                }
                                this.Close();
                                break;
                            }
                            int num1 = (int)ExMessageBox.Show(1715, StartupBase.SasObj, "Tồn kho của mã vật tư này đã có!", this.BindingSasObj.GetSysvar("M_SAS_VER").ToString(), MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            return;
                    }
                    if (flag3)
                        ;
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
            this.txtMaKho.SearchInit();
            this.txtMaVT.SearchInit();
            if (string.IsNullOrEmpty(this.txtMaKho.Text.Trim()))
            {
                flag = false;
                int num = (int)ExMessageBox.Show(1725, StartupBase.SasObj, "Chưa nhập mã kho!", this.BindingSasObj.GetSysvar("M_SAS_VER").ToString(), MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtMaVT.IsFocus = true;
            }
            else if (string.IsNullOrEmpty(this.txtMaVT.Text.Trim()))
            {
                flag = false;
                int num = (int)ExMessageBox.Show(1730, StartupBase.SasObj, "Chưa nhập mã vật tư!", this.BindingSasObj.GetSysvar("M_SAS_VER").ToString(), MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtMaVT.IsFocus = true;
            }
            return flag;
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
                string str2 = " ma_vt LIKE '" + this.txtMaVT.Text.ToString().Trim() + "' ";
                str2 = str2 + " AND ngay_lo <= '" + string.Format("{0:yyyyMMdd}", StartUp.M_NGAY_KY1.ToShortDateString()) + "'";

                this.txtMaLo.FilterAdd = str2;
            }    
            else
                this.lbTenVT.Text = string.Empty;
        }

        private void txtMaKho_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtMaKho.RowResult != null)
                this.lbTenKho.Text = StartupBase.M_LAN.Equals("V") ? this.txtMaKho.RowResult["ten_kho"].ToString() : this.txtMaKho.RowResult["ten_kho2"].ToString();
            else
                this.lbTenKho.Text = string.Empty;
        }
        private void txtMaLo_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtMaLo.RowResult != null)
                this.lbTenLo.Text = StartupBase.M_LAN.Equals("V") ? this.txtMaLo.RowResult["ten_lo"].ToString() : this.txtMaLo.RowResult["ten_lo2"].ToString();
            else
                this.lbTenLo.Text = string.Empty;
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
    }
}
