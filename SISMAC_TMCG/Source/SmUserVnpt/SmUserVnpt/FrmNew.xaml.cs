using SasControls;
using SasDataLib;
using SasDefine;
using SasErrorLib;
using SasFormBrowes;
using System;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Threading;

namespace SmUserVnpt
{
    /// <summary>
    /// Interaction logic for FrmNew.xaml
    /// </summary>
    public partial class FrmNew : FormList
    {
        private DataTable newDataTable = new DataTable();
        private DataTable OldRow = (DataTable)null;
        private EditModeBindingObject FormInEditMode;
        public FrmNew()
        {
            this.InitializeComponent();
            this.BindingSasObj = StartupBase.SasObj;
            this.DisplayLanguage = StartupBase.M_LAN;
            SysFunc.LoadIcon((Window)this);
            this.FormInEditMode = (EditModeBindingObject)this.FindResource("IsInEditMode");
            if (StartUp.currActionTask != ActionTask.View)
                return;
            this.ConfirmGV.ButtonType = 1;
        }

        private void LoadForm()
        {
            DataTable sqlTableFieldList = ListFunc.GetSqlTableFieldList(StartupBase.SasObj, StartUp.sqlTableName);
            this.txtma_kn.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "ma_kn");
            this.txtten_kn.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "ten_kn");
            this.txtten_kn2.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "ten_kn2");
            this.txtaccount.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "account");
            this.txtacpass.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "acpass");
            this.txtusersv.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "usersv");
            this.txtpasssv.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "passsv");
            this.txtpattern.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "pattern");
            this.txtserial.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "serial");
            this.txturl_publish.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "url_publish");
            this.txturl_portal.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "url_portal");

            this.txtuser_inbot.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "user_inbot");
            this.txtpass_inbot.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "pass_inbot");
            this.txturl_inbot.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "url_inbot");

            this.Title = SysFunc.Cat_Dau(StartUp.titleWindow);
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
            {
                this.txtuser_name2.SearchInit();
                if (this.txtuser_name2.RowResult == null)
                    return;
                this.lblten_user_name2.Text = this.txtuser_name2.RowResult["comment"].ToString();
            }));
        }

        private void FrmNew_Loaded(object sender, RoutedEventArgs e)
        {
            this.LoadForm();
            TextBox child1 = SysFunc.FindChild<TextBox>((DependencyObject)this, "txt" + StartUp.SqlTableKey);
            if (child1 != null)
            {
                child1.SelectAll();
                child1.Focus();
            }
            else
                Debug.Write("Findchild not found");
            this.txtma_kn.Focus();
            switch (StartUp.currActionTask)
            {
                case ActionTask.View:
                    try
                    {
                        StartUp.LastEditTable = (DataTable)null;
                        this.newDataTable = StartUp.GetRow(StartUp.sqlTableView);
                    }
                    catch (Exception ex)
                    {
                        ErrorLog.CatchMessage(ex);
                    }
                    this.ConfirmGV.ButtonType = 1;
                    this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
                    {
                        if (StartUp.currActionTask != ActionTask.View)
                            return;
                        this.ConfirmGV.pnlButton.btnOk.Focus();
                    }));
                    break;
                case ActionTask.Add:
                    try
                    {
                        this.newDataTable = StartUp.GetRow(StartUp.sqlTableView);
                        DataRow row = this.newDataTable.NewRow();
                        if (StartupBase.SasObj.GetOption("M_AUTO_LIST_NUM").ToString().Equals("1"))
                        {
                            if (!string.IsNullOrEmpty(StartUp.currSqlTableKey) && StartupBase.SasObj.DmdmInfo.Select("ma_dm like '" + StartUp.sqlTableName + "' and  increase_type = 2").Length > 0)
                            {
                                string str = SysFunc.IncreaseCode(StartupBase.SasObj, StartUp.currSqlTableKey, StartUp.SqlTableKey, StartUp.sqlTableName);
                                if (!string.IsNullOrEmpty(str) && str.Length <= this.txtma_kn.MaxLength)
                                    row[StartUp.SqlTableKey] = (object)str;
                            }
                            if (string.IsNullOrEmpty(row[StartUp.SqlTableKey].ToString().Trim()))
                                row[StartUp.SqlTableKey] = (object)SysFunc.GetNewMadm(StartupBase.SasObj, StartUp.sqlTableName);
                        }
                        this.newDataTable.Rows.Add(row);
                        break;
                    }
                    catch (Exception ex)
                    {
                        ErrorLog.CatchMessage(ex);
                        break;
                    }
                case ActionTask.Edit:
                    try
                    {
                        this.newDataTable = StartUp.GetRow(StartUp.sqlTableView);
                        if (this.newDataTable.Rows.Count > 0)
                            this.OldRow = this.newDataTable.Copy();
                        SqlCommand sqlcmd = new SqlCommand("exec dbo.CheckDeleteListId @ma_dm, @" + StartUp.SqlTableKey);
                        sqlcmd.Parameters.Add("@ma_dm", SqlDbType.Char).Value = (object)StartUp.sqlTableName;
                        sqlcmd.Parameters.Add("@" + StartUp.SqlTableKey, SqlDbType.Char).Value = (object)StartUp.currSqlTableKey;
                        if ((int)StartupBase.SasObj.ExcuteScalar(sqlcmd) <= 0 && child1 != null)
                            child1.IsReadOnly = true;
                        TextBox child2 = SysFunc.FindChild<TextBox>((DependencyObject)this, "txt" + StartUp.SqlTableObjectName);
                        if (child2 != null)
                        {
                            child2.SelectAll();
                            child2.Focus();
                            break;
                        }
                        break;
                    }
                    catch (Exception ex)
                    {
                        ErrorLog.CatchMessage(ex);
                        break;
                    }
                case ActionTask.Copy:
                    try
                    {
                        this.newDataTable = StartUp.GetRow(StartUp.sqlTableView);
                        if (StartupBase.SasObj.GetOption("M_AUTO_LIST_NUM").ToString().Equals("1"))
                        {
                            if (!string.IsNullOrEmpty(StartUp.currSqlTableKey) && StartupBase.SasObj.DmdmInfo.Select("ma_dm like '" + StartUp.sqlTableName + "' and  increase_type = 2").Length > 0)
                            {
                                string str = SysFunc.IncreaseCode(StartupBase.SasObj, StartUp.currSqlTableKey, StartUp.SqlTableKey, StartUp.sqlTableName);
                                if (!string.IsNullOrEmpty(str) && str.Length <= this.txtma_kn.MaxLength)
                                    this.newDataTable.Rows[0][StartUp.SqlTableKey] = str;
                            }
                            if (string.IsNullOrEmpty(this.newDataTable.Rows[0][StartUp.SqlTableKey].ToString().Trim()))
                                this.newDataTable.Rows[0][StartUp.SqlTableKey] = SysFunc.GetNewMadm(StartupBase.SasObj, StartUp.sqlTableName);
                            break;
                        }
                        break;
                    }
                    catch (Exception ex)
                    {
                        ErrorLog.CatchMessage(ex);
                        break;
                    }
            }
            this.gridMain.DataContext = (object)this.newDataTable;

        }

        private void saveRecord()
        {
            StartUp.LastEditTable = (DataTable)null;
            if (StartUp.currActionTask == ActionTask.View)
                return;
            this.newDataTable.AcceptChanges();
            int num = int.Parse(StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString());
            string str = StartupBase.SasObj.UserInfo.Rows[0]["user_name"].ToString();
            if (this.newDataTable.Columns.Contains("search"))
                SysFunc.SetStrSearch(StartupBase.SasObj, StartUp.sqlTableName, ref this.newDataTable);
            DateTime dateTime = DateTime.Now;
            if (StartUp.currActionTask == ActionTask.Edit)
            {
                this.newDataTable.Rows[0]["date"] = dateTime.Date;
                this.newDataTable.Rows[0]["time"] = dateTime.ToString("HH:mm:ss");
                this.newDataTable.Rows[0]["user_id"] = num;
                this.newDataTable.Rows[0]["user_name"] = str;
                if (this.OldRow != null)
                    ListFunc.updateRowInDatabaseByKey(StartUp.sqlTableName, StartUp.SqlTableKey, this.OldRow.Rows[0], this.newDataTable.Rows[0], StartupBase.SasObj);
            }
            else
            {
                this.newDataTable.Rows[0]["date"] = dateTime.Date;
                this.newDataTable.Rows[0]["time"] = dateTime.ToString("HH:mm:ss");
                this.newDataTable.Rows[0]["user_id"] = num;
                this.newDataTable.Rows[0]["user_name"] = str;
                this.newDataTable.Rows[0]["date0"] = dateTime.Date;
                this.newDataTable.Rows[0]["time0"] = dateTime.ToString("HH:mm:ss");
                this.newDataTable.Rows[0]["user_id0"] = num;
                this.newDataTable.Rows[0]["user_name0"] = str;
                ListFunc.inserRowInDataBase(StartUp.sqlTableName, this.newDataTable.Rows[0], StartupBase.SasObj);
            }
            StartUp.LastEditTable = this.newDataTable;
        }

        private bool CheckValid()
        {
            bool flag1 = true;
            if (this.txtma_kn.Text.Trim() == string.Empty && flag1)
            {
                this.TabInfor.SelectedIndex = 0;
                this.txtma_kn.Focus();
                flag1 = false;
            }
            if (flag1 && this.txtma_kn.Text.Trim() != string.Empty)
            {
                string str = SysFunc.CheckInValidCode(StartupBase.SasObj, this.txtma_kn.Text.Trim());
                if (str != "" && flag1)
                {
                    this.TabInfor.SelectedIndex = 0;
                    int num = (int)ExMessageBox.Show(820, StartupBase.SasObj, "Mã không được chứa các ký tự [" + str + "] !", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.txtma_kn.SelectAll();
                    this.txtma_kn.Focus();
                    flag1 = false;
                }
                if (flag1)
                {
                    try
                    {
                        bool flag2 = true;
                        if (StartUp.currActionTask == ActionTask.Edit && flag1)
                        {
                            flag2 = false;
                            if (this.OldRow.Rows[0][StartUp.SqlTableKey].ToString().Trim() != this.newDataTable.Rows[0][StartUp.SqlTableKey].ToString().Trim())
                                flag2 = true;
                        }
                        SqlCommand sqlcmd = new SqlCommand("exec dbo.CheckExistListId @ma_dm, @" + StartUp.SqlTableKey);
                        sqlcmd.Parameters.Add("@ma_dm", SqlDbType.Char).Value = (object)StartUp.sqlTableName;
                        sqlcmd.Parameters.Add("@" + StartUp.SqlTableKey, SqlDbType.Char).Value = this.txtma_kn.Text.Trim();
                        if ((int)StartupBase.SasObj.ExcuteScalar(sqlcmd) > 0 && flag2)
                        {
                            this.TabInfor.SelectedIndex = 0;
                            int num = (int)ExMessageBox.Show(825, StartupBase.SasObj, "Mã đã có hoặc mã lồng nhau!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            this.txtma_kn.SelectAll();
                            this.txtma_kn.Focus();
                            flag1 = false;
                        }
                        if (flag1 && flag2)
                        {
                            string Value_old = "";
                            if (StartUp.currActionTask == ActionTask.Edit)
                                Value_old = this.OldRow.Rows[0][StartUp.SqlTableKey].ToString().Trim();
                            if (SysFunc.CheckStringContain(StartupBase.SasObj, StartUp.sqlTableName, StartUp.SqlTableKey, this.txtma_kn.Text.Trim(), Value_old))
                            {
                                this.TabInfor.SelectedIndex = 0;
                                int num = (int)ExMessageBox.Show(830, StartupBase.SasObj, "Mã đã có hoặc mã lồng nhau!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                                this.txtma_kn.SelectAll();
                                this.txtma_kn.Focus();
                                flag1 = false;
                            }
                        }
                    }
                    catch (Exception ex)
                    {
                        ErrorLog.CatchMessage(ex);
                    }
                }
            }
            if (flag1 && string.IsNullOrEmpty(this.txtten_kn.Text.Trim()))
            {
                int num = (int)ExMessageBox.Show(831, StartupBase.SasObj, "Chưa vào tên ĐVCS!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtten_kn.SelectAll();
                this.txtten_kn.Focus();
                flag1 = false;
            }
            return flag1;
        }

        public void EnableEditMode(bool isEditMode)
        {
            this.FormInEditMode.IsEditMode = isEditMode;
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if (StartUp.currActionTask == ActionTask.View)
            {
                this.Close();
            }
            else
            {
                if (!this.CheckValid())
                    return;
                this.saveRecord();
                StartUp.currActionTask = ActionTask.None;
                this.Close();
            }
        }

        private void FrmNew_Closed(object sender, EventArgs e)
        {
            StartUp.currActionTask = ActionTask.None;
        }

        private void ConfirmGV_OnCancel(object sender, RoutedEventArgs e)
        {
            StartUp.LastEditTable = (DataTable)null;
            this.Close();
        }

        private void FrmNew_PreviewKeyUp(object sender, KeyEventArgs e)
        {
            if (Keyboard.Modifiers != ModifierKeys.None || e.Key != Key.Escape)
                return;
            StartUp.LastEditTable = (DataTable)null;
            this.Close();
        }

        private void txtstatus_LostFocus(object sender, RoutedEventArgs e)
        {
            if (!(this.txtstatus.Text == ""))
                return;
            this.newDataTable.Rows[0]["status"] = (object)0;
        }
        private void txuser_name2_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtuser_name2.RowResult != null)
                this.lblten_user_name2.Text = this.txtuser_name2.RowResult["comment"].ToString();
            else
                this.lblten_user_name2.Text = "";
        }

        private void txtma_kho_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtma_kho.RowResult != null)
                this.lblten_kho.Text = StartupBase.M_LAN == "V" ? this.txtma_kho.RowResult["ten_kho"].ToString() : this.txtma_kho.RowResult["ten_kho2"].ToString();
            else
                this.lblten_kho.Text = "";
        }

        private void txttk_cn_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txttk_cn.RowResult != null)
                this.lblten_tk_cn.Text = StartupBase.M_LAN == "V" ? this.txttk_cn.RowResult["ten_tk"].ToString() : this.txttk_cn.RowResult["ten_tk2"].ToString();
            else
                this.lblten_tk_cn.Text = "";
        }

        private void txttk_dt_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txttk_dt.RowResult != null)
                this.lblten_tk_dt.Text = StartupBase.M_LAN == "V" ? this.txttk_dt.RowResult["ten_tk"].ToString() : this.txttk_dt.RowResult["ten_tk2"].ToString();
            else
                this.lblten_tk_dt.Text = "";
        }

        private void txttk_tm_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txttk_tm.RowResult != null)
                this.lblten_tk_tm.Text = StartupBase.M_LAN == "V" ? this.txttk_tm.RowResult["ten_tk"].ToString() : this.txttk_tm.RowResult["ten_tk2"].ToString();
            else
                this.lblten_tk_tm.Text = "";
        }


        private void txttk_ck_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txttk_ck.RowResult != null)
                this.lblten_tk_ck.Text = StartupBase.M_LAN == "V" ? this.txttk_ck.RowResult["ten_tk"].ToString() : this.txttk_ck.RowResult["ten_tk2"].ToString();
            else
                this.lblten_tk_ck.Text = "";
        }

        private void txtma_qs_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtma_qs.RowResult != null)
                this.lblten_qs.Text = StartupBase.M_LAN == "V" ? this.txtma_qs.RowResult["ten_qs"].ToString() : this.txtma_qs.RowResult["ten_qs2"].ToString();
            else
                this.lblten_qs.Text = "";
        }
        private void txtma_qs_pt_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtma_qs_pt.RowResult != null)
                this.lblten_qs_pt.Text = StartupBase.M_LAN == "V" ? this.txtma_qs_pt.RowResult["ten_qs"].ToString() : this.txtma_qs_pt.RowResult["ten_qs2"].ToString();
            else
                this.lblten_qs_pt.Text = "";
        }
        private void txttk_co_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txttk_co.RowResult != null)
                this.lblten_tk_co.Text = StartupBase.M_LAN == "V" ? this.txttk_co.RowResult["ten_tk"].ToString() : this.txttk_co.RowResult["ten_tk2"].ToString();
            else
                this.lblten_tk_co.Text = "";
        }
        private void txttk_no_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txttk_no.RowResult != null)
                this.lblten_tk_no.Text = StartupBase.M_LAN == "V" ? this.txttk_no.RowResult["ten_tk"].ToString() : this.txttk_no.RowResult["ten_tk2"].ToString();
            else
                this.lblten_tk_no.Text = "";
        }

        private void txtma_kho_pna_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtma_kho_pna.RowResult != null)
                this.lblten_kho_pna.Text = StartupBase.M_LAN == "V" ? this.txtma_kho_pna.RowResult["ten_kho"].ToString() : this.txtma_kho_pna.RowResult["ten_kho2"].ToString();
            else
                this.lblten_kho_pna.Text = "";
        }
        private void txtma_qs_pna_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtma_qs_pna.RowResult != null)
                this.lblten_qs_pna.Text = StartupBase.M_LAN == "V" ? this.txtma_qs_pna.RowResult["ten_qs"].ToString() : this.txtma_qs_pna.RowResult["ten_qs2"].ToString();
            else
                this.lblten_qs_pna.Text = "";
        }
        private void txtma_qs_pn1_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtma_qs_pn1.RowResult != null)
                this.lblten_qs_pn1.Text = StartupBase.M_LAN == "V" ? this.txtma_qs_pn1.RowResult["ten_qs"].ToString() : this.txtma_qs_pn1.RowResult["ten_qs2"].ToString();
            else
                this.lblten_qs_pn1.Text = "";
        }

        private void txtma_qs_pc_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtma_qs_pc.RowResult != null)
                this.lblten_qs_pc.Text = StartupBase.M_LAN == "V" ? this.txtma_qs_pc.RowResult["ten_qs"].ToString() : this.txtma_qs_pc.RowResult["ten_qs2"].ToString();
            else
                this.lblten_qs_pc.Text = "";
        }
    }
}
