using SasControls;
using SasDataLib;
using SasDefine;
using SasErrorLib;
using SasFormBrowes;
using SasLib;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Windows;

namespace SmUserVnpt
{
    public class StartUp : StartupBase
    {
        public static string sqlTableName = "user_vnpt";
        public static string sqlTableView = "v_user_vnpt";
        public static string SqlTableKey = "ma_kn";
        public static string SqlTableObjectName = "ten_kn";
        public static string TableName = "Khai báo kết nối hóa đơn điện tử VNPT";
        public static string TableName_CatDau = "Khai bao ket noi hoa don dien tu VNPT";
        public static string TableName_CatDau2 = "VNPT accounts connect electronic invoice";
        public static ActionTask currActionTask = ActionTask.None;
        public static string currSqlTableKey = string.Empty;
        public static string titleWindow = string.Empty;
        public static bool IsLoadFromLookUp = false;
        public static DataTable LastEditTable = (DataTable)null;
        public static DataRow CommandInfo;
        public static FrameBrowse oBrowse;

        public override void Run()
        {
            StartupBase.Namespace = "SmUserVnpt";
            try
            {
                if (StartupBase.M_LAN != "V")
                {
                    StartUp.TableName = "User VNPT";
                    StartUp.TableName_CatDau = "User VNPT";
                }
                StartUp.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
                StartUp.oBrowse = new FrameBrowse(StartupBase.SasObj, StartUp.sqlTableName);
                StartUp.oBrowse.frmBrw.Title = SysFunc.Cat_Dau(StartUp.CommandInfo["title"].ToString());
                if (StartupBase.M_LAN != "V")
                    StartUp.oBrowse.frmBrw.Title = SysFunc.Cat_Dau(StartUp.CommandInfo["title2"].ToString());
                SysFunc.LoadIcon((Window)StartUp.oBrowse.frmBrw);
                StartUp.oBrowse.F2 += new FrameBrowse.GridKeyUp_F2(this.oBrowse_F2);
                StartUp.oBrowse.F3 += new FrameBrowse.GridKeyUp_F3(this.oBrowse_F3);
                StartUp.oBrowse.F4 += new FrameBrowse.GridKeyUp_F4(this.oBrowse_F4);
                StartUp.oBrowse.Ctrl_F4 += new FrameBrowse.GridKeyUp_Ctrl_F4(this.oBrowse_Ctrl_F4);
                StartUp.oBrowse.F8 += new FrameBrowse.GridKeyUp_F8(this.oBrowse_F8);
                StartUp.oBrowse.F6 += new FrameBrowse.GridKeyUp_F6(this.oBrowse_F6);
                StartUp.oBrowse.frmBrw.ToolBar.Cm_DoiMa += new ListToolBar.Execute(this.ToolBar_Cm_DoiMa);
                StartUp.oBrowse.frmBrw.ToolBar.Cm_Moi += new ListToolBar.Execute(this.ToolBar_Cm_Moi);
                StartUp.oBrowse.frmBrw.ToolBar.Cm_Sua += new ListToolBar.Execute(this.ToolBar_Cm_Sua);
                StartUp.oBrowse.frmBrw.ToolBar.Cm_Xoa += new ListToolBar.Execute(this.ToolBar_Cm_Xoa);
                StartUp.oBrowse.frmBrw.ToolBar.Cm_Copy += new ListToolBar.Execute(this.ToolBar_Cm_Copy);
                StartUp.oBrowse.frmBrw.ShowInTaskbar = true;
                StartUp.oBrowse.frmBrw.LanguageID = "SmUserVnptBrowse";
                StartUp.oBrowse.ShowDialog();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void ToolBar_Cm_DoiMa()
        {
            this.DoiMa();
        }

        private void oBrowse_Ctrl_F4(object sender, EventArgs e)
        {
            this.Copy();
        }

        private void ToolBar_Cm_Copy()
        {
            this.Copy();
        }

        private void ToolBar_Cm_Xoa()
        {
            this.Xoa();
        }

        private void ToolBar_Cm_Sua()
        {
            this.Sua();
        }

        private void ToolBar_Cm_Moi()
        {
            this.Them();
        }

        private void oBrowse_F2(object sender, EventArgs e)
        {
            if (StartUp.currActionTask != ActionTask.None || StartUp.oBrowse.ActiveRecord == null)
                return;
            StartUp.currActionTask = ActionTask.View;
            StartUp.currSqlTableKey = StartUp.oBrowse.ActiveRecord.Cells[StartUp.SqlTableKey].Value.ToString();
            StartUp.titleWindow = StartupBase.M_LAN.Equals("V") ? "Xem thông tin " + StartUp.TableName : "View " + StartUp.TableName_CatDau2;
            this.showWindow();
        }

        private void oBrowse_F3(object sender, EventArgs e)
        {
            this.Sua();
        }

        private void Sua()
        {
            if (StartUp.currActionTask != ActionTask.None || StartUp.oBrowse.ActiveRecord == null)
                return;
            StartUp.currActionTask = ActionTask.Edit;
            StartUp.currSqlTableKey = StartUp.oBrowse.ActiveRecord.Cells[StartUp.SqlTableKey].Value.ToString();
            StartUp.titleWindow = StartupBase.M_LAN.Equals("V") ? "Sửa thông tin " + StartUp.TableName : StartUp.TableName_CatDau2;
            this.showWindow();
        }

        private void oBrowse_F4(object sender, EventArgs e)
        {
            this.Them();
        }

        private void Them()
        {
            if (StartUp.currActionTask != ActionTask.None)
                return;
            StartUp.currActionTask = ActionTask.Add;
            if (StartUp.oBrowse.ActiveRecord != null)
                StartUp.currSqlTableKey = StartUp.oBrowse.ActiveRecord.Cells[StartUp.SqlTableKey].Value.ToString().Trim();
            StartUp.titleWindow = StartupBase.M_LAN.Equals("V") ? "Thêm " + StartUp.TableName : "New " + StartUp.TableName_CatDau2;
            this.showWindow();
        }

        private void Copy()
        {
            if (StartUp.currActionTask != ActionTask.None || StartUp.oBrowse.ActiveRecord == null)
                return;
            StartUp.currActionTask = ActionTask.Copy;
            StartUp.currSqlTableKey = StartUp.oBrowse.ActiveRecord.Cells[StartUp.SqlTableKey].Value.ToString().Trim();
            StartUp.titleWindow = StartupBase.M_LAN.Equals("V") ? "Thêm " + StartUp.TableName : "New " + StartUp.TableName_CatDau2;
            this.showWindow();
        }

        private void oBrowse_F6(object sender, EventArgs e)
        {
            this.DoiMa();
        }

        private void DoiMa()
        {
            if (StartUp.currActionTask != ActionTask.None || StartUp.oBrowse.ActiveRecord == null)
                return;
            string[] TitleAndName = new string[2]
            {
                StartupBase.M_LAN.Equals("V") ? "Doi ma " + SysFunc.Cat_Dau(StartUp.TableName) : "Change " + StartUp.TableName + " code",
                StartupBase.M_LAN.Equals("V") ? "ten_kn" : "ten_kn2"
            };
            SysFunc.ChangeListID(StartupBase.SasObj, StartUp.sqlTableName, StartUp.oBrowse, StartUp.SqlTableKey, TitleAndName);
        }
        private void oBrowse_F8(object sender, EventArgs e)
        {
            this.Xoa();
        }

        private void Xoa()
        {
            if (StartUp.currActionTask != ActionTask.None || StartUp.oBrowse.ActiveRecord == null)
                return;
            StartUp.currSqlTableKey = StartUp.oBrowse.ActiveRecord.Cells[StartUp.SqlTableKey].Value.ToString();
            StartUp.currActionTask = ActionTask.Delete;
            if (SysFunc.CheckPermission(StartupBase.SasObj, StartUp.currActionTask, StartupBase.Menu_Id))
            {
                try
                {
                    SqlCommand sqlcmd = new SqlCommand("exec dbo.CheckDeleteListId @ma_dm, @" + StartUp.SqlTableKey);
                    sqlcmd.Parameters.Add("@ma_dm", SqlDbType.Char).Value = (object)StartUp.sqlTableName;
                    sqlcmd.Parameters.Add("@" + StartUp.SqlTableKey, SqlDbType.Char).Value = (object)StartUp.currSqlTableKey;
                    if ((int)StartupBase.SasObj.ExcuteScalar(sqlcmd) > 0)
                    {
                        if (ExMessageBox.Show(835, StartupBase.SasObj, "Có chắc chắn xóa không?", "Xac nhan nhap lieu", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.Yes)
                            this.deleteRowByKey(StartUp.sqlTableName);
                    }
                    else
                    {
                        int num = (int)ExMessageBox.Show(840, StartupBase.SasObj, "Đã có phát sinh không được xóa!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    }
                }
                catch (SqlException ex)
                {
                    ErrorLog.CatchMessage(ex);
                }
            }
            else
            {
                int num1 = (int)ExMessageBox.Show(845, StartupBase.SasObj, "Không có quyền xóa [" + StartUp.TableName + "]!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            StartUp.currActionTask = ActionTask.None;
            StartUp.oBrowse.frmBrw.ReloadData();
        }

        private void deleteRowByKey(string tableName)
        {
            DataTable row = StartUp.GetRow(tableName);
            if (row.Rows.Count <= 0)
                return;
            ListFunc.deleteRowInDatabaseByKey(tableName, StartUp.SqlTableKey, row.Rows[0], StartupBase.SasObj);
        }

        public DataTable Extend_oBrowse_Command(SasObject SasObj, ActionTask Mode, string Current_Ma_kh)
        {
            StartUp.currActionTask = Mode;
            if (SysFunc.CheckPermission(SasObj, StartUp.currActionTask, StartupBase.Menu_Id))
            {
                StartUp.IsLoadFromLookUp = true;
                switch (Mode)
                {
                    case ActionTask.View:
                        try
                        {
                            StartupBase.SasObj = SasObj;
                            StartUp.currSqlTableKey = Current_Ma_kh;
                            StartUp.titleWindow = StartupBase.M_LAN.Equals("V") ? "Xem thong tin " + StartUp.TableName_CatDau : "View " + StartUp.TableName_CatDau2;
                            this.showWindow();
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
                            StartupBase.SasObj = SasObj;
                            StartUp.currSqlTableKey = Current_Ma_kh;
                            StartUp.titleWindow = StartupBase.M_LAN.Equals("V") ? "Thêm " + StartUp.TableName : "New " + StartUp.TableName_CatDau2;
                            this.showWindow();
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
                            StartupBase.SasObj = SasObj;
                            StartUp.currSqlTableKey = Current_Ma_kh;
                            StartUp.titleWindow = StartupBase.M_LAN.Equals("V") ? "Sửa thông tin " + StartUp.TableName : "Edit " + StartUp.TableName_CatDau2;
                            this.showWindow();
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
                            StartupBase.SasObj = SasObj;
                            StartUp.currSqlTableKey = Current_Ma_kh;
                            StartUp.titleWindow = StartupBase.M_LAN.Equals("V") ? "Thêm " + StartUp.TableName : "New " + StartUp.TableName_CatDau2; ;
                            this.showWindow();
                            break;
                        }
                        catch (Exception ex)
                        {
                            ErrorLog.CatchMessage(ex);
                            break;
                        }
                }
            }
            else
            {
                int num = (int)ExMessageBox.Show(850, SasObj, "Không có quyền [" + StartUp.titleWindow.ToLower() + "]!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                StartUp.currActionTask = ActionTask.None;
            }
            return StartUp.LastEditTable;
        }

        private void showWindow()
        {
            if (SysFunc.CheckPermission(StartupBase.SasObj, StartUp.currActionTask, StartupBase.Menu_Id))
            {
                FrmNew frmNew = new FrmNew();
                switch (StartUp.currActionTask)
                {
                    case ActionTask.View:
                        frmNew.EnableEditMode(false);
                        break;
                    case ActionTask.Add:
                        frmNew.EnableEditMode(true);
                        break;
                    case ActionTask.Edit:
                        frmNew.EnableEditMode(true);
                        break;
                    case ActionTask.Copy:
                        frmNew.EnableEditMode(true);
                        break;
                }
                frmNew.ShowDialog();
                if (StartUp.currActionTask == ActionTask.View || (StartUp.LastEditTable == null || StartUp.oBrowse == null))
                    return;
                StartUp.oBrowse.frmBrw.ReloadData(StartUp.LastEditTable.Rows[0]);
            }
            else
            {
                int num = (int)ExMessageBox.Show(855, StartupBase.SasObj, "Không có quyền [" + StartUp.titleWindow.ToLower() + "]!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                StartUp.currActionTask = ActionTask.None;
            }
        }

        public static DataTable GetRow(string sqlTableName)
        {
            DataTable dataTable = (DataTable)null;
            SqlCommand sqlcmd = new SqlCommand();
            try
            {
                string str = "SELECT * FROM " + sqlTableName + " where ";
                if (StartUp.currActionTask == ActionTask.Add)
                {
                    str += "1=0";
                }
                else
                {
                    DataTable sqlTableFieldList = ListFunc.GetSqlTableFieldList(StartupBase.SasObj, sqlTableName);
                    string[] strArray1 = StartUp.currSqlTableKey.Split(';');
                    string[] strArray2 = StartUp.SqlTableKey.Split(';');
                    for (int index = 0; index < ((IEnumerable<string>)strArray2).Count<string>(); ++index)
                    {
                        if (index > 0)
                            str += " and";
                        DataRow[] dataRowArray = sqlTableFieldList.Select("name='" + strArray2[index] + "'");
                        str = str + " " + strArray2[index] + "=@" + strArray2[index];
                        sqlcmd.Parameters.Add("@" + strArray2[index], ListFunc.GetSqlDBType(dataRowArray[0]["datatype"].ToString())).Value = strArray1[index];
                    }
                }
                sqlcmd.CommandText = str;
                dataTable = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0];
            }
            catch (SqlException ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            return dataTable;
        }
    }
}
