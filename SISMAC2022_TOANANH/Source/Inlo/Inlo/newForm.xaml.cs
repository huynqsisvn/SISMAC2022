using SasControls;
using SasDataLib;
using SasDefine;
using SasErrorLib;
using SasFormBrowes;
using System;
using System.Data;
using System.Data.SqlClient;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace Inlo
{
    public partial class newForm : FormList
    {
        public static DataSet ds = new DataSet();
        private static SqlCommand cmd = new SqlCommand();
        private DataTable newDataTable = new DataTable();
        private DataTable OldRow = (DataTable)null;
        private string temp = "0";
        private EditModeBindingObject FormInEditMode;
        public newForm()
        {
            this.InitializeComponent();
            this.BindingSasObj = StartupBase.SasObj;
            this.DisplayLanguage = StartupBase.M_LAN;
            SysFunc.LoadIcon((Window)this);
            this.FormInEditMode = (EditModeBindingObject)this.FindResource((object)"IsInEditMode");
            if (StartUp.currActionTask != ActionTask.View)
                return;
            this.ConfirmGV.ButtonType = 1;
        }

        private void LoadForm()
        {
            DataTable sqlTableFieldList = ListFunc.GetSqlTableFieldList(StartupBase.SasObj, StartUp.sqlTableName);
            this.txtma_lo.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "ma_lo");
            this.Title = SysFunc.Cat_Dau(StartUp.titleWindow);
        }

        private void newForm_Loaded(object sender, RoutedEventArgs e)
        {
            this.LoadForm();
            TextBox child1 = SysFunc.FindChild<TextBox>((DependencyObject)this, "txt" + StartUp.SqlTableKey);
            //if (child1 != null)
            //{
            //    child1.SelectAll();
            //    child1.Focus();
            //}
            switch (StartUp.currActionTask)
            {
                case ActionTask.View:
                    try
                    {
                        StartUp.LastEditTable = (DataTable)null;
                        this.newDataTable = StartUp.GetRow(StartUp.sqlTableView);
                        this.ConfirmGV.ButtonType = 1;
                        break;
                    }
                    catch (Exception ex)
                    {
                        ErrorLog.CatchMessage(ex);
                        break;
                    }
                case ActionTask.Add:
                    try
                    {
                        this.newDataTable = StartUp.GetRow(StartUp.sqlTableView);
                        DataRow row = this.newDataTable.NewRow();
                        row["status"] = "1";
                        row["ma_vt"] = StartUp.ma_vt;
                        row["part_no"] = "";// System.Guid.NewGuid().ToString("N").ToUpper();
                        row["ma_lo"] = "";
                        if (StartUp.ngay_ct != new DateTime())
                            row["ngay_lo"] = StartUp.ngay_ct;
                        //if (StartupBase.SasObj.GetOption("M_AUTO_LIST_NUM").ToString().Equals("1"))
                        //{
                        //    if (!string.IsNullOrEmpty(StartUp.currSqlTableKey) && (uint)StartupBase.SasObj.DmdmInfo.Select("ma_dm like '" + StartUp.sqlTableName + "' and  increase_type = 2").Length > 0U)
                        //    {
                        //        string str = SysFunc.IncreaseCode(StartupBase.SasObj, StartUp.currSqlTableKey, StartUp.SqlTableKey, StartUp.sqlTableName);
                        //        if (!string.IsNullOrEmpty(str) && str.Length <= this.txtma_lo.MaxLength)
                        //            row[StartUp.SqlTableKey] = (object)str;
                        //    }
                        //    if (string.IsNullOrEmpty(row[StartUp.SqlTableKey].ToString().Trim()))
                        //        row[StartUp.SqlTableKey] = (object)SysFunc.GetNewMadm(StartupBase.SasObj, StartUp.sqlTableName);
                        //}
                       
                        if (StartUp.ma_lo != "")
                            row["ma_lo"] = StartUp.ma_lo;
                        this.newDataTable.Rows.Add(row);
                        this.txtma_vt.IsFocus = true;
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
                        {
                            this.OldRow = this.newDataTable.Copy();
                        }
                        SqlCommand sqlcmd = new SqlCommand("exec dbo.CheckDeleteListId @ma_dm, @" + StartUp.SqlTableKey);
                        sqlcmd.Parameters.Add("@ma_dm", SqlDbType.Char).Value = StartUp.sqlTableName;
                        sqlcmd.Parameters.Add("@" + StartUp.SqlTableKey, SqlDbType.Char).Value = StartUp.currSqlTableKey;
                        if ((int)StartupBase.SasObj.ExcuteScalar(sqlcmd) <= 0)
                        {
                            if (child1 != null)
                                child1.IsReadOnly = true;
                            this.txtma_vt.IsReadOnly = true;
                            TextBox child2 = SysFunc.FindChild<TextBox>((DependencyObject)this, "txt" + StartUp.SqlTableObjectName);
                            if (child2 != null)
                            {
                                child2.Focus();
                                child2.SelectAll();
                                break;
                            }
                            this.txtma_vt.IsFocus = true;
                            break;
                        }
                        this.txtma_vt.IsFocus = true;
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
                        this.newDataTable.Rows[0]["part_no"] = "";// System.Guid.NewGuid().ToString("N").ToUpper();
                        this.newDataTable.Rows[0]["ma_lo"] = "";
                        //if (StartupBase.SasObj.GetOption("M_AUTO_LIST_NUM").ToString().Equals("1"))
                        //{
                        //    if (!string.IsNullOrEmpty(StartUp.currSqlTableKey) && (uint)StartupBase.SasObj.DmdmInfo.Select("ma_dm like '" + StartUp.sqlTableName + "' and  increase_type = 2").Length > 0U)
                        //    {
                        //        string str = SysFunc.IncreaseCode(StartupBase.SasObj, StartUp.currSqlTableKey, StartUp.SqlTableKey, StartUp.sqlTableName);
                        //        if (!string.IsNullOrEmpty(str) && str.Length <= this.txtma_lo.MaxLength)
                        //            this.newDataTable.Rows[0][StartUp.SqlTableKey] = (object)str;
                        //    }
                        //    if (string.IsNullOrEmpty(this.newDataTable.Rows[0][StartUp.SqlTableKey].ToString().Trim()))
                        //    {
                        //        this.newDataTable.Rows[0][StartUp.SqlTableKey] = (object)SysFunc.GetNewMadm(StartupBase.SasObj, StartUp.sqlTableName);
                        //    }
                        //}
                        this.txtma_vt.IsFocus = true;
                        break;
                    }
                    catch (Exception ex)
                    {
                        ErrorLog.CatchMessage(ex);
                        break;
                    }
            }
            this.gridMain.DataContext = this.newDataTable;
        }

        private void saveCustomer()
        {
            StartUp.LastEditTable = (DataTable)null;
            if (StartUp.currActionTask == ActionTask.View)
                return;
            this.newDataTable.AcceptChanges();
            int num = int.Parse(StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString());
            string str = StartupBase.SasObj.UserInfo.Rows[0]["user_name"].ToString().Trim();

            if (this.newDataTable.Columns.Contains("search"))
                SysFunc.SetStrSearch(StartupBase.SasObj, StartUp.sqlTableName, ref this.newDataTable);

            this.newDataTable.Rows[0]["ma_lo"] = this.newDataTable.Rows[0]["ma_lo"].ToString().Trim();
            this.newDataTable.Rows[0]["part_no"] = this.newDataTable.Rows[0]["ma_lo"].ToString().Trim().ToUpper();
            if (StartUp.currActionTask == ActionTask.Edit)
            {
                this.newDataTable.Rows[0]["date"] = (object)DateTime.Now;
                this.newDataTable.Rows[0]["time"] = (object)DateTime.Now.ToString("HH:mm:ss");
                this.newDataTable.Rows[0]["user_id"] = (object)num;
                this.newDataTable.Rows[0]["user_name"] = (object)str;
                if (this.OldRow != null)
                    ListFunc.updateRowInDatabaseByKey(StartUp.sqlTableName, StartUp.SqlTableKey, this.OldRow.Rows[0], this.newDataTable.Rows[0], StartupBase.SasObj);
            }
            else
            {
                this.newDataTable.Rows[0]["date"] = (object)DateTime.Now;
                this.newDataTable.Rows[0]["time"] = (object)DateTime.Now.ToString("HH:mm:ss");
                this.newDataTable.Rows[0]["user_id"] = (object)num;
                this.newDataTable.Rows[0]["user_name"] = (object)str;
                this.newDataTable.Rows[0]["date0"] = (object)DateTime.Now;
                this.newDataTable.Rows[0]["time0"] = (object)DateTime.Now.ToString("HH:mm:ss");
                this.newDataTable.Rows[0]["user_id0"] = (object)num;
                this.newDataTable.Rows[0]["user_name0"] = (object)str;
                ListFunc.inserRowInDataBase(StartUp.sqlTableName, this.newDataTable.Rows[0], StartupBase.SasObj);
            }
            StartUp.LastEditTable = this.newDataTable;
        }

        private bool CheckValid()
        {
            bool flag1 = true;
            if (this.txtma_lo.Text.Trim() == string.Empty & flag1)
            {
                this.TabInfor.SelectedIndex = 0;
                int num = (int)ExMessageBox.Show(1240, StartupBase.SasObj, "Chưa vào số [" + StartUp.TableName + "]!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtma_lo.Focus();
                flag1 = false;
            }
            if (flag1 && this.txtma_vt.Text.Trim() == "")
            {
                this.TabInfor.SelectedIndex = 0;
                int num = (int)ExMessageBox.Show(3596, StartupBase.SasObj, "Chưa vào mã vật tư!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtma_vt.IsFocus = true;
                flag1 = false;
            }

            if (this.txtma_lo.Text.Trim() != "" & flag1)
            {
                string str = SysFunc.CheckInValidCode(StartupBase.SasObj, this.txtma_lo.Text.Trim());
                if (str != "" & flag1)
                {
                    this.TabInfor.SelectedIndex = 0;
                    int num = (int)ExMessageBox.Show(1245, StartupBase.SasObj, "Mã không được chứa các ký tự [" + str + "]!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    this.txtma_lo.SelectAll();
                    this.txtma_lo.Focus();
                    flag1 = false;
                }
                if (flag1)
                {
                    try
                    {
                        bool flag2 = true;
                        //if (StartUp.currActionTask == ActionTask.Edit & flag1)
                        //{
                        //    flag2 = false;
                        //    if (this.OldRow.Rows[0][StartUp.SqlTableKey].ToString().Trim() != this.newDataTable.Rows[0][StartUp.SqlTableKey].ToString().Trim() || this.OldRow.Rows[0]["ma_vt"].ToString().Trim() != this.newDataTable.Rows[0]["ma_vt"].ToString().Trim())
                        //        flag2 = true;
                        //}

                        //SqlCommand sqlcmd = new SqlCommand("select count(1) from dmlo where ma_lo = @ma_lo AND ma_vt = @ma_vt");
                        //sqlcmd.Parameters.Add("@ma_vt", SqlDbType.Char).Value = this.txtma_vt.Text.Trim();
                        //sqlcmd.Parameters.Add("@" + StartUp.SqlTableKey, SqlDbType.Char).Value = this.txtma_lo.Text.Trim();

                        if (StartUp.currActionTask == ActionTask.Edit & flag1)
                        {
                            flag2 = false;
                            if (this.OldRow.Rows[0][StartUp.SqlTableKey].ToString().Trim() != this.newDataTable.Rows[0][StartUp.SqlTableKey].ToString().Trim())
                                flag2 = true;
                        }

                        SqlCommand sqlcmd = new SqlCommand("select count(1) from dmlo where LTRIM(RTRIM(ma_lo)) = @ma_lo");
                        sqlcmd.Parameters.Add("@" + StartUp.SqlTableKey, SqlDbType.VarChar).Value = this.txtma_lo.Text.Trim();

                        if ((int)StartupBase.SasObj.ExcuteScalar(sqlcmd) > 0 & flag2)
                        {
                            this.TabInfor.SelectedIndex = 0;
                            int num = (int)ExMessageBox.Show(1250, StartupBase.SasObj, "Mã đã có hoặc mã lồng nhau!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                            this.txtma_lo.SelectAll();
                            this.txtma_lo.Focus();
                            flag1 = false;
                        }
                    }
                    catch (Exception ex)
                    {
                        ErrorLog.CatchMessage(ex);
                    }
                }
            }
            if (flag1 && string.IsNullOrEmpty(this.txtngay_lo.Text.Trim()))
            {
                this.TabInfor.SelectedIndex = 0;
                int num = (int)ExMessageBox.Show(3655, StartupBase.SasObj, "Chưa vào ngày nhập!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtngay_lo.Focus();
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
                this.saveCustomer();
                StartUp.currActionTask = ActionTask.None;
                this.Close();
            }
        }

        private void txtghichu_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (!Keyboard.IsKeyDown(Key.Return) || Keyboard.Modifiers != ModifierKeys.Alt)
                return;
            TextBox textBox = sender as TextBox;
            textBox.SelectedText = Environment.NewLine;
            ++textBox.SelectionStart;
            textBox.SelectionLength = 0;
        }

        protected override bool IsEnterToPassObject(object sender)
        {
            return (!(sender is TextBox) || !((sender as TextBox).Name == "txtghichu") || Keyboard.Modifiers != ModifierKeys.Alt) && base.IsEnterToPassObject(sender);
        }

        private void txtma_lo_GotFocus(object sender, RoutedEventArgs e)
        {
        }

        private void txtpart_no_GotFocus(object sender, RoutedEventArgs e)
        {
            this.txtpart_no.Text = this.txtpart_no.Text.Trim();
            this.txtpart_no.SelectAll();
        }
        
        private void FormList_Closed(object sender, EventArgs e)
        {
            if ((uint)StartUp.currActionTask > 0U)
                SysFunc.RollbackMadm(this.BindingSasObj, StartUp.sqlTableName);
            StartUp.currActionTask = ActionTask.None;
        }

        private void ConfirmGV_OnCancel(object sender, RoutedEventArgs e)
        {
            SysFunc.RollbackMadm(this.BindingSasObj, StartUp.sqlTableName);
            StartUp.LastEditTable = (DataTable)null;
            this.Close();
        }

        private void FormList_PreviewKeyUp(object sender, KeyEventArgs e)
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

        private void txtngay_sx_GotFocus(object sender, RoutedEventArgs e)
        {
            (sender as DateTextBox).SelectAll();
        }

        private void txtngay_hh_GotFocus(object sender, RoutedEventArgs e)
        {
            (sender as DateTextBox).SelectAll();
        }
        private void txtngay_lo_GotFocus(object sender, RoutedEventArgs e)
        {
            (sender as DateTextBox).SelectAll();
        }
        private void txtngay_bh_GotFocus(object sender, RoutedEventArgs e)
        {
            (sender as DateTextBox).SelectAll();
        }

        private void txtma_vt_PreviewLostFocus(object sender, KeyboardFocusChangedEventArgs e)
        {
            if(this.txtma_vt.RowResult != null)
            {
                this.txtten_vt.Text = StartupBase.M_LAN.Equals("V") ? this.txtma_vt.RowResult["ten_vt"].ToString().Trim() : this.txtma_vt.RowResult["ten_vt2"].ToString().Trim();
            }  
            else
            {
                this.txtten_vt.Text = "";
            }    
        }

        private void txtma_lo_LostFocus(object sender, RoutedEventArgs e)
        {
            this.txtpart_no.Text = this.txtma_lo.Text;
        }
    }
}
