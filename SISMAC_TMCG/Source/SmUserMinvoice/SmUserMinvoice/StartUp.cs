using SasControls;
using SasDataLib;
using SasDefine;
using SasErrorLib;
using SasFormBrowes;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Windows;
using System.Windows.Media;

namespace SmUserMinvoice
{
    public class StartUp : StartupBase
    {
        public static string sqlTableName = "user_minvoice";
        public static string sqlTableView = "user_minvoice";
        public static string SqlTableKey = "ma_kn";
        public static string SqlTableObjectName = "ten_kn";
        public static string TableName = "Khai bao ket noi hoa don dien tu MINVOICE";
        public static DataRow CommandInfo;
        public static SasFormBrowes.FrameBrowse oBrowse;
        public static ActionTask currActionTask = ActionTask.None;
        public static string currSqlTableKey = string.Empty;
        public static string titleWindow = string.Empty;
        public static bool IsLoadFromLookUp = false;
        public static DataRow LastEditRow = (DataRow)null;

        public override void Run()
        {
            StartupBase.Namespace = "SmUserMinvoice";
            try
            {
                StartupBase.M_LAN = StartupBase.SasObj.GetOption("M_LAN").ToString();
                StartUp.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
                StartUp.oBrowse = new SasFormBrowes.FrameBrowse(StartupBase.SasObj, StartUp.sqlTableName);
                StartUp.oBrowse.frmBrw.Title = SysFunc.Cat_Dau(StartupBase.M_LAN.Equals("V") ? StartUp.CommandInfo["bar"].ToString() : StartUp.CommandInfo["bar2"].ToString());
                SysFunc.LoadIcon((Window)StartUp.oBrowse.frmBrw);
                StartUp.oBrowse.F2 += new SasFormBrowes.FrameBrowse.GridKeyUp_F2(this.oBrowse_F2);
                StartUp.oBrowse.F3 += new SasFormBrowes.FrameBrowse.GridKeyUp_F3(this.oBrowse_F3);
                StartUp.oBrowse.frmBrw.ToolBar.Cm_Sua += new ListToolBar.Execute(this.ToolBar_Cm_Sua);
                StartUp.oBrowse.frmBrw.LanguageID = "SmUserMinvoice_1";
                StartUp.oBrowse.ShowDialog();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private void ToolBar_Cm_Sua() => this.Sua();

        private void oBrowse_F2(object sender, EventArgs e)
        {
            if (StartUp.currActionTask != ActionTask.None || StartUp.oBrowse.ActiveRecord == null)
                return;
            StartUp.currActionTask = ActionTask.View;
            StartUp.currSqlTableKey = this.strKeyValue();
            StartUp.titleWindow = StartupBase.M_LAN.Equals("V") ? "Xem thong tin ket noi du lieu" : "View information of data connection";
            this.showWindow();
        }

        private void oBrowse_F3(object sender, EventArgs e) => this.Sua();

        private void Sua()
        {
            if (StartUp.currActionTask != ActionTask.None || StartUp.oBrowse.ActiveRecord == null)
                return;
            StartUp.currActionTask = ActionTask.Edit;
            StartUp.currSqlTableKey = this.strKeyValue();
            StartUp.titleWindow = StartupBase.M_LAN.Equals("V") ? "Sua thong tin ket noi du lieu" : "Modify information of data connection";
            this.showWindow();
        }

        private string strKeyValue()
        {
            string[] source = StartUp.SqlTableKey.Split(';');
            string str = string.Empty;
            string empty = string.Empty;
            for (int index = 0; index < ((IEnumerable<string>)source).Count<string>(); ++index)
            {
                string name = source[index];
                str = index != ((IEnumerable<string>)source).Count<string>() - 1 ? str + StartUp.oBrowse.ActiveRecord.Cells[name].Value.ToString() + ";" : str + StartUp.oBrowse.ActiveRecord.Cells[name].Value.ToString();
            }
            return str;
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
                if (StartUp.currActionTask == ActionTask.View || StartUp.LastEditRow == null || StartUp.oBrowse == null)
                    return;
                StartUp.oBrowse.frmBrw.ReloadData(StartUp.LastEditRow);
            }
            else
            {
                int num = (int)ExMessageBox.Show(320, StartupBase.SasObj, "Không có quyền [" + StartUp.titleWindow.ToLower() + "]!", "Xac nhan nhap lieu", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                StartUp.currActionTask = ActionTask.None;
            }
        }

        public static DataTable GetRow(string sqlTableName)
        {
            DataTable row = (DataTable)null;
            SqlCommand sqlcmd = new SqlCommand();
            try
            {
                string str1 = "select * from " + sqlTableName + " where ";
                if (StartUp.currActionTask == ActionTask.Add)
                {
                    str1 += "1=0";
                }
                else
                {
                    DataTable sqlTableFieldList = ListFunc.GetSqlTableFieldList(StartupBase.SasObj, sqlTableName);
                    string[] strArray = StartUp.currSqlTableKey.Split(';');
                    string[] source = StartUp.SqlTableKey.Split(';');
                    string empty = string.Empty;
                    for (int index = 0; index < ((IEnumerable<string>)source).Count<string>(); ++index)
                    {
                        string str2 = source[index];
                        if (index > 0)
                            str1 += " and";
                        DataRow[] dataRowArray = sqlTableFieldList.Select("name='" + str2 + "'");
                        str1 = str1 + " " + str2 + "=@" + str2;
                        sqlcmd.Parameters.Add("@" + str2, ListFunc.GetSqlDBType(dataRowArray[0]["datatype"].ToString())).Value = (object)strArray[index];
                    }
                }
                sqlcmd.CommandText = str1;
                row = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0];
            }
            catch (SqlException ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            return row;
        }

        public static DependencyObject GetParent(DependencyObject obj)
        {
            if (obj == null)
                return (DependencyObject)null;
            return obj is Window ? obj : StartUp.GetParent(VisualTreeHelper.GetParent(obj));
        }
    }
}
