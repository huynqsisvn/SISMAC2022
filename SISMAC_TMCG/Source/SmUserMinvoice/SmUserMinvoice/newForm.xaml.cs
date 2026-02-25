using SasControls;
using SasDataLib;
using SasDefine;
using SasErrorLib;
using SasFormBrowes;
using System;
using System.Data;
using System.Windows;
using System.Windows.Input;

namespace SmUserMinvoice
{
    public partial class newForm : FormList
    {
        private EditModeBindingObject FormInEditMode;
        private DataTable newDataTable = new DataTable();
        private DataTable OldRow = (DataTable)null;

        public newForm()
        {
            this.InitializeComponent();
            this.FormInEditMode = (EditModeBindingObject)this.FindResource("IsInEditMode");
            this.DisplayLanguage = StartupBase.M_LAN;
            SysFunc.LoadIcon((Window)this);
            if (StartUp.currActionTask != ActionTask.View)
                return;
            this.ConfirmGV.ButtonType = 1;
        }

        private void LoadForm()
        {
            this.Title = StartUp.titleWindow;
            DataTable sqlTableFieldList = ListFunc.GetSqlTableFieldList(StartupBase.SasObj, StartUp.sqlTableName);
            this.txtma_kn.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "ma_kn");
            this.txtten_kn.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "ten_kn");
            this.txtten_kn2.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "ten_kn2");
            this.txtmst.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "mst");
            this.txtuserName.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "userName");
            this.txtpassWord.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "passWord");
            this.txtmauSo.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "mauSo");
            this.txtkyHieu.MaxLength = ListFunc.GetLengthColumn(sqlTableFieldList, "kyHieu");
            this.Title = StartUp.titleWindow;
        }
        private void newForm_Loaded(object sender, RoutedEventArgs e)
        {
            this.LoadForm();
            switch (StartUp.currActionTask)
            {
                case ActionTask.View:
                    try
                    {
                        this.newDataTable = StartUp.GetRow(StartUp.sqlTableView);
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
                    }
                    catch (Exception ex)
                    {
                        ErrorLog.CatchMessage(ex);
                    }
                    this.txtten_kn.Focus();
                    this.EnableEditMode(true);
                    break;
            }
            this.gridMain.DataContext = this.newDataTable;
        }

        public void EnableEditMode(bool isEditMode) => this.FormInEditMode.IsEditMode = isEditMode;

        private void saveForm()
        {
            StartUp.LastEditRow = (DataRow)null;
            this.newDataTable.Rows[0].SetField<DateTime>("date", DateTime.Now.Date);
            this.newDataTable.Rows[0].SetField<string>("time", DateTime.Now.ToString("HH:mm:ss"));
            this.newDataTable.Rows[0]["user_id"] = StartupBase.SasObj.UserInfo.Rows[0]["user_id"];
            this.newDataTable.Rows[0]["user_name"] = StartupBase.SasObj.UserInfo.Rows[0]["user_name"];
            this.newDataTable.AcceptChanges();
            if (StartUp.currActionTask != ActionTask.Edit)
                return;
            if (this.OldRow != null)
                ListFunc.updateRowInDatabaseByKey(StartUp.sqlTableName, StartUp.SqlTableKey, this.OldRow.Rows[0], this.newDataTable.Rows[0], StartupBase.SasObj);
            StartUp.LastEditRow = this.newDataTable.Select()[0];
        }

        private bool CheckValid()
        {
            bool flag1 = true;
            if (this.txtten_kn.Text.Trim() == string.Empty && flag1)
            {
                this.TabInfor.SelectedIndex = 0;
                int num = (int)ExMessageBox.Show(15, StartupBase.SasObj, "Chưa vào tên kết nối.!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtten_kn.Focus();
                flag1 = false;
            }
            if (this.txtmst.Text.Trim() == string.Empty && flag1)
            {
                this.TabInfor.SelectedIndex = 0;
                int num = (int)ExMessageBox.Show(12, StartupBase.SasObj, "Chưa vào mã số thuế.!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtmst.Focus();
                flag1 = false;
            }
            if (this.txtuserName.Text.Trim() == string.Empty && flag1)
            {
                this.TabInfor.SelectedIndex = 0;
                int num = (int)ExMessageBox.Show(20, StartupBase.SasObj, "Chưa vào user.!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtuserName.Focus();
                flag1 = false;
            }
            if (this.txtpassWord.Text.Trim() == string.Empty && flag1)
            {
                this.TabInfor.SelectedIndex = 0;
                int num = (int)ExMessageBox.Show(25, StartupBase.SasObj, "Chưa vào mật khẩu.!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtpassWord.Focus();
                flag1 = false;
            }
            if (this.txtmauSo.Text.Trim() == string.Empty && flag1)
            {
                this.TabInfor.SelectedIndex = 0;
                int num = (int)ExMessageBox.Show(30, StartupBase.SasObj, "Chưa vào mẫu số.!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtmauSo.Focus();
                flag1 = false;
            }

            if (this.txtkyHieu.Text.Trim() == string.Empty && flag1)
            {
                this.TabInfor.SelectedIndex = 0;
                int num = (int)ExMessageBox.Show(35, StartupBase.SasObj, "Chưa vào ký hiệu.!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                this.txtkyHieu.Focus();
                flag1 = false;
            }
            return flag1;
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
                this.saveForm();
                StartUp.currActionTask = ActionTask.None;
                this.Close();
            }
        }
        

        private void FormList_Closed(object sender, EventArgs e) => StartUp.currActionTask = ActionTask.None;

        protected override bool IsEnterToPassObject(object sender) => sender is CustomMaskedTextBox || base.IsEnterToPassObject(sender);

        private void ConfirmGV_OnCancel(object sender, RoutedEventArgs e)
        {
            StartUp.LastEditRow = (DataRow)null;
            this.Close();
        }

        private void FormList_PreviewKeyUp(object sender, KeyEventArgs e)
        {
            if (Keyboard.Modifiers != ModifierKeys.None || e.Key != Key.Escape)
                return;
            StartUp.LastEditRow = (DataRow)null;
            this.Close();
        }
    }
}
