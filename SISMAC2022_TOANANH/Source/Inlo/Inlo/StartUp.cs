using Infragistics.Windows.DataPresenter;
using SasControls;
using SasDataLib;
using SasDefine;
using SasErrorLib;
using SasFormBrowes;
using SasFormReport;
using SasLib;
using SasVoucherLib;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;

namespace Inlo
{
    public class StartUp : StartupBase
    {
        public static string sqlTableName = "dmlo";
        public static string sqlTableView = "v_dmlo";
        public static string SqlTableKey = "ma_lo";
        public static string SqlTableObjectName = "ten_lo";
        public static ActionTask currActionTask = ActionTask.None;
        public static string currSqlTableKey = string.Empty;
        public static string titleWindow = string.Empty;
        public static bool IsLoadFromLookUp = false;
        public static DataTable LastEditTable = (DataTable)null;
        public static DataRow CommandInfo;
        public static string TableName;
        public static FrameBrowse oBrowse;

        public static string ma_vt = "";
        public static string ma_lo = "";
        public static DateTime ngay_ct = new DateTime();

        public override void Run()
        {
            StartupBase.Namespace = "Inlo";
            try
            {
                StartUp.TableName = StartupBase.M_LAN.Equals("V") ? "seri" : "seri";
                StartUp.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
                if (StartUp.CommandInfo == null)
                {
                    int num = (int)ExMessageBox.Show(285, StartupBase.SasObj, "Chưa khai báo command hoặc command ngầm định sai!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                        return;
                    Application.Current.Shutdown();
                }
                else
                {
                    StartUp.oBrowse = new FrameBrowse(StartupBase.SasObj, StartUp.sqlTableName);
                    StartUp.oBrowse.frmBrw.Title = SysFunc.Cat_Dau(StartupBase.M_LAN.Equals("V") ? StartUp.CommandInfo["bar"].ToString() : StartUp.CommandInfo["bar2"].ToString());
                    SysFunc.LoadIcon((Window)StartUp.oBrowse.frmBrw);
                    StartUp.oBrowse.F2 += new FrameBrowse.GridKeyUp_F2(this.oBrowse_F2);
                    StartUp.oBrowse.F3 += new FrameBrowse.GridKeyUp_F3(this.oBrowse_F3);
                    StartUp.oBrowse.F4 += new FrameBrowse.GridKeyUp_F4(this.oBrowse_F4);
                    StartUp.oBrowse.Ctrl_F4 += new FrameBrowse.GridKeyUp_Ctrl_F4(this.oBrowse_Ctrl_F4);
                    //StartUp.oBrowse.F6 += new FrameBrowse.GridKeyUp_F6(this.oBrowse_F6);
                    StartUp.oBrowse.F7 += new FrameBrowse.GridKeyUp_F7(this.oBrowse_F7);
                    StartUp.oBrowse.F8 += new FrameBrowse.GridKeyUp_F8(this.oBrowse_F8);
                    StartUp.oBrowse.frmBrw.ToolBar.Cm_Moi += new ListToolBar.Execute(this.ToolBar_Cm_Moi);
                    StartUp.oBrowse.frmBrw.ToolBar.Cm_Sua += new ListToolBar.Execute(this.ToolBar_Cm_Sua);
                    StartUp.oBrowse.frmBrw.ToolBar.Cm_In += new ListToolBar.Execute(this.ToolBar_Cm_In);
                    StartUp.oBrowse.frmBrw.ToolBar.Cm_Xoa += new ListToolBar.Execute(this.ToolBar_Cm_Xoa);
                    StartUp.oBrowse.frmBrw.ToolBar.Cm_Copy += new ListToolBar.Execute(this.ToolBar_Cm_Copy);
                    //StartUp.oBrowse.frmBrw.ToolBar.Cm_DoiMa += new ListToolBar.Execute(this.ToolBar_Cm_DoiMa);

                    StartUp.oBrowse.frmBrw.ShowInTaskbar = true;
                    StartUp.oBrowse.frmBrw.LanguageID = "InloBrowse";
                    StartUp.oBrowse.ShowDialog();
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }
        private void oBrowse_Ctrl_F4(object sender, EventArgs e)
        {
            this.Copy();
        }

        private void ToolBar_Cm_DoiMa()
        {
            this.DoiMa();
        }

        private void ToolBar_Cm_Copy()
        {
            this.Copy();
        }

        private void ToolBar_Cm_In()
        {
            this.In();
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
            StartUp.currSqlTableKey = StartUp.oBrowse.ActiveRecord.Cells[StartUp.SqlTableKey].Value.ToString().Trim();
            StartUp.titleWindow = StartupBase.M_LAN.Equals("V") ? "Xem thông tin " + StartUp.TableName : "View " + StartUp.TableName + " information";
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
            StartUp.currSqlTableKey = StartUp.oBrowse.ActiveRecord.Cells[StartUp.SqlTableKey].Value.ToString().Trim();
            StartUp.titleWindow = StartupBase.M_LAN.Equals("V") ? "Sửa thông tin " + StartUp.TableName : "Edit " + StartUp.TableName + " information";
            this.showWindow();
        }

        private void oBrowse_F4(object sender, EventArgs e)
        {
            this.Them();
        }

        private void Them()
        {
            if ((uint)StartUp.currActionTask > 0U)
                return;
            StartUp.currActionTask = ActionTask.Add;
            StartUp.currSqlTableKey = StartUp.oBrowse.ActiveRecord != null && StartUp.oBrowse.ActiveRecord.RecordType == RecordType.DataRecord ? StartUp.oBrowse.ActiveRecord.Cells[StartUp.SqlTableKey].Value.ToString().Trim() : "";
            StartUp.titleWindow = (StartupBase.M_LAN.Equals("V") ? "Thêm " : "Add ") + StartUp.TableName;
            this.showWindow();
        }

        private void Copy()
        {
            if (StartUp.currActionTask != ActionTask.None || StartUp.oBrowse.ActiveRecord == null)
                return;
            StartUp.currActionTask = ActionTask.Copy;
            StartUp.currSqlTableKey = StartUp.oBrowse.ActiveRecord.Cells[StartUp.SqlTableKey].Value.ToString().Trim();
            StartUp.titleWindow = (StartupBase.M_LAN.Equals("V") ? "Thêm " : "Add ") + StartUp.TableName;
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
        StartupBase.M_LAN.Equals("V") ? "Doi ma " + StartUp.TableName : "Change " + StartUp.TableName + " code",
        StartupBase.M_LAN.Equals("V") ? "ten_lo" : "ten_lo2"
            };
            SysFunc.ChangeListID(StartupBase.SasObj, StartUp.sqlTableName, StartUp.oBrowse, StartUp.SqlTableKey, TitleAndName);
        }

        private void oBrowse_F7(object sender, EventArgs e)
        {
            this.In();
        }

        private void In()
        {
            SqlCommand sqlcmd = new SqlCommand("select " + SysFunc.GetFieldFromStrBrowse(StartUp.oBrowse.Listinfo["full_field"].ToString()) + " from " + StartUp.sqlTableView);
            DataSet datasetreport = StartupBase.SasObj.ExcuteReader(sqlcmd);
            ReportManager reportManager = new ReportManager(StartupBase.SasObj, StartUp.CommandInfo["rep_file"].ToString());
            SysFunc.DSCopyWithFilter(StartUp.oBrowse.frmBrw.GetAllData(), ref datasetreport, 0);
            reportManager.Preview(datasetreport);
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
                        if (ExMessageBox.Show(1810, StartupBase.SasObj, "Có chắc chắn xóa không?", "Xac nhan nhap lieu", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.Yes)
                            this.deleteRowByKey(StartUp.sqlTableName);
                    }
                    else
                    {
                        int num = (int)ExMessageBox.Show(1815, StartupBase.SasObj, "Đã có phát sinh không được xóa!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    }
                }
                catch (SqlException ex)
                {
                    ErrorLog.CatchMessage(ex);
                }
            }
            else
            {
                int num1 = (int)ExMessageBox.Show(1280, StartupBase.SasObj, "Không có quyền xóa [" + StartUp.TableName + "]!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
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

        public DataTable Extend_oBrowse_Command(
          SasObject SasObj,
          ActionTask Mode,
          string Current_Ma_kh)
        {
            StartUp.ma_lo = "";
            foreach (Window window in Application.Current.Windows)
            {
                if (window is FormTrans)
                {
                    UIElement child1 = (UIElement)SysFuncCus.FindChild<TabControl>((DependencyObject)window.Content);
                    if (child1 != null)
                    {
                        foreach (ContentControl contentControl in (IEnumerable)(child1 as TabControl).Items)
                        {
                            XamDataGrid child2 = (XamDataGrid)SysFuncCus.FindChild<XamDataGrid>((DependencyObject)contentControl.Content);
                            if (child2 != null && child2.FieldLayouts[0].Fields.Any<Field>((Func<Field, bool>)(x => x.Name == "ma_vt")))
                            {
                                if (child2.ActiveRecord != null)
                                {
                                    StartUp.ma_vt = (child2.ActiveRecord as DataRecord).Cells["ma_vt"].Value.ToString();
                                    StartUp.ngay_ct = (DateTime)StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ngay_ct"];
                                }
                                if (child2.FieldLayouts[0].Fields.Any<Field>((Func<Field, bool>)(x => x.Name == "lot_nbr")) && child2.ActiveRecord != null)
                                    StartUp.ma_lo = (child2.ActiveRecord as DataRecord).Cells["ma_lo"].Value.ToString();
                            }
                        }
                    }
                }
            }

            StartUp.currActionTask = Mode;
            if (SysFunc.CheckPermission(SasObj, StartUp.currActionTask, StartupBase.Menu_Id))
            {
                StartUp.IsLoadFromLookUp = true;
                try
                {
                    StartupBase.SasObj = SasObj;
                    StartUp.currSqlTableKey = Current_Ma_kh.Trim();
                    switch (Mode)
                    {
                        case ActionTask.View:
                            StartUp.titleWindow = StartupBase.M_LAN.Equals("V") ? "Xem thông tin " + StartUp.TableName : "View " + StartUp.TableName + " information";
                            break;
                        case ActionTask.Add:
                        case ActionTask.Copy:
                            StartUp.titleWindow = (StartupBase.M_LAN.Equals("V") ? "Thêm " : "Add ") + StartUp.TableName;
                            break;
                        case ActionTask.Edit:
                            StartUp.titleWindow = StartupBase.M_LAN.Equals("V") ? "Sửa thông tin " + StartUp.TableName : "Edit " + StartUp.TableName + " information";
                            break;
                    }
                    this.showWindow();
                }
                catch (Exception ex)
                {
                    ErrorLog.CatchMessage(ex);
                }
            }
            else
            {
                int num = (int)ExMessageBox.Show(1285, SasObj, "Không có quyền [" + StartUp.titleWindow.ToLower() + "]!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                StartUp.currActionTask = ActionTask.None;
            }
            return StartUp.LastEditTable;
        }

        private void showWindow()
        {
            if (SysFunc.CheckPermission(StartupBase.SasObj, StartUp.currActionTask, StartupBase.Menu_Id))
            {
                newForm newForm = new newForm();
                switch (StartUp.currActionTask)
                {
                    case ActionTask.View:
                        newForm.EnableEditMode(false);
                        break;
                    case ActionTask.Add:
                        newForm.EnableEditMode(true);
                        break;
                    case ActionTask.Edit:
                        newForm.EnableEditMode(true);
                        break;
                    case ActionTask.Copy:
                        newForm.EnableEditMode(true);
                        break;
                }
                newForm.ShowDialog();
                if (StartUp.currActionTask == ActionTask.View || (StartUp.LastEditTable == null || StartUp.oBrowse == null))
                    return;
                StartUp.oBrowse.frmBrw.ReloadData(StartUp.LastEditTable.Rows[0]);
            }
            else
            {
                int num = (int)ExMessageBox.Show(1290, StartupBase.SasObj, "Không có quyền [" + StartUp.titleWindow.ToLower() + "]!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                StartUp.currActionTask = ActionTask.None;
            }
        }

        public static DataTable GetRow(string sqlTableName)
        {
            DataTable dataTable = (DataTable)null;
            SqlCommand sqlcmd = new SqlCommand();
            try
            {
                string str = "select * from " + sqlTableName + " where ";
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
                        str = str + " LTRIM(RTRIM(" + strArray2[index] + "))=@" + strArray2[index].ToString().Trim();
                        sqlcmd.Parameters.Add("@" + strArray2[index], ListFunc.GetSqlDBType(dataRowArray[0]["datatype"].ToString())).Value = (object)strArray1[index];
                    }
                }
                sqlcmd.CommandText = str;
                dataTable = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0];
                if (dataTable.Rows.Count > 0)
                    dataTable.Rows[0][StartUp.SqlTableKey] = (object)dataTable.Rows[0][StartUp.SqlTableKey].ToString().Trim();
            }
            catch (SqlException ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            return dataTable;
        }
    }
}
