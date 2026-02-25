using Infragistics.Windows.DataPresenter;
using SasControls;
using SasDataLib;
using SasDefine;
using SasErrorLib;
using SasFormBrowes;
using SasLib;
using System;
using System.Collections;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Threading;

namespace INSD0NTXT
{
    public class StartUp : StartupBase
    {
        public static string sqlTableName = "cdntxt";
        public static string sqlTableView = "v_cdntxt";
        public static string SqlTableKey = "stt_rec_nt";
        public static string SqlTableObjectName = "ten_vt";
        public static string TableName = "cdntxt";
        public static DataTable dt = new DataTable();
        public static ActionTask currActionTask = ActionTask.None;
        public static string currSqlTableKeyValue = string.Empty;
        public static string titleWindow = string.Empty;
        public static bool IsLoadFromLookUp = false;
        public static int M_User_Id = 0;
        public static string M_User_Name = "";
        public static string ma_kho = "";
        public static string preFilter = " 1=1 ";
        public static string Ma_ct = "PNZ";
        private string strBrowse = "";
        public static FormBrowse1 oBrowse;
        public static DateTime M_NGAY_KY1;
        public static DateTime M_NGAY_KS;
        public static SqlCommand cmd;
        private static DataRow CommandInfo;

        public override void Run()
        {
            StartupBase.Namespace = "INSD0NTXT";
            StartUp.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
            StartUp.titleWindow = StartupBase.M_LAN.Equals("V") ? SysFunc.Cat_Dau(StartUp.CommandInfo["bar"].ToString()) : SysFunc.Cat_Dau(StartUp.CommandInfo["bar2"].ToString());
            StartUp.M_NGAY_KY1 = (DateTime)StartupBase.SasObj.GetSysvar("M_NGAY_KY1");
            StartUp.M_NGAY_KS = (DateTime)StartupBase.SasObj.GetSysvar("M_NGAY_KS");
            StartUp.M_User_Id = (int)Convert.ToInt16(StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString());
            StartUp.M_User_Name = StartupBase.SasObj.UserInfo.Rows[0]["user_name"].ToString();
            StartFrm startFrm = new StartFrm();
            startFrm.Title = StartUp.titleWindow;
            startFrm.ShowDialog();
            if (startFrm.isClosed)
                return;
            if (StartUp.preFilter.Length > 1)
                StartUp.cmd = new SqlCommand("select IDENTITY(INT,1,1) as stt, * INTO #tmp FROM " + StartUp.sqlTableView + " WHERE " + StartUp.preFilter + " ORDER BY ma_dvcs, ngay_ct, so_ct, ma_kho; SELECT * FROM #tmp ORDER BY stt");
            else
                StartUp.cmd = new SqlCommand("select IDENTITY(INT,1,1) as stt, * INTO #tmp from " + StartUp.sqlTableView + " ORDER BY ma_dvcs, ngay_ct, so_ct, ma_kho; SELECT * FROM #tmp ORDER BY stt");
            StartUp.dt = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[0];
            this.strBrowse = StartupBase.M_LAN.Equals("V") ? StartUp.CommandInfo["VBrowse1"].ToString().Trim() : StartUp.CommandInfo["EBrowse1"].ToString().Trim();
            StartUp.oBrowse = new FormBrowse1(StartupBase.SasObj, StartUp.dt.DefaultView, this.strBrowse);
            StartUp.oBrowse.frmBrw.Title = StartUp.titleWindow;
            StartUp.oBrowse.F2 += new FormBrowse1.GridKeyUp_F2(this.oBrowse_F2);
            StartUp.oBrowse.F3 += new FormBrowse1.GridKeyUp_F3(this.oBrowse_F3);
            StartUp.oBrowse.frmBrw.ToolBar.Cm_Sua += new ListToolBar.Execute(this.v_Sua);
            StartUp.oBrowse.F4 += new FormBrowse1.GridKeyUp_F4(this.oBrowse_F4);
            StartUp.oBrowse.frmBrw.ToolBar.Cm_Moi += new ListToolBar.Execute(this.v_Them);
            StartUp.oBrowse.F8 += new FormBrowse1.GridKeyUp_F8(this.oBrowse_F8);
            StartUp.oBrowse.frmBrw.ToolBar.Cm_Xoa += new ListToolBar.Execute(this.v_Xoa);
            StartUp.oBrowse.F11 += new FormBrowse1.GridKeyUp_F11(this.oBrowse_F11);
            ToolBarButton toolBarButton = new ToolBarButton();
            toolBarButton.Text = StartupBase.M_LAN.Equals("V") ? "Tính tổng" : "Sum";
            toolBarButton.Name = "btnTong";
            toolBarButton.ToolTip = (object)"F11";
            toolBarButton.ImagePath = "Images\\PreView.png";
            toolBarButton.BorderBrush = (Brush)null;
            toolBarButton.Click += new RoutedEventHandler(this.btnF11_Click);
            (StartUp.oBrowse.frmBrw.ToolBar.FindName("tbList") as ToolBar)?.Items.Add((object)toolBarButton);
            StartUp.oBrowse.Esc += new FormBrowse1.GridKeyUp_Esc(this.oBrowse_Esc);
            StartUp.oBrowse.frmBrw.LanguageID = "INSD0NTXT_4";
            StartUp.oBrowse.ShowDialog();
            if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                return;
            Application.Current.Shutdown();
        }

        private void oBrowse_F2(object sender, EventArgs e)
        {
            if (StartUp.oBrowse.ActiveRecord == null || StartUp.currActionTask != ActionTask.None)
                return;
            StartUp.currActionTask = ActionTask.View;
            StartUp.currSqlTableKeyValue = StartUp.GetCurrKeyValueToString(StartUp.oBrowse.ActiveRecord, StartUp.SqlTableKey);
            this.showWindow();
        }

        private void btnF11_Click(object sender, RoutedEventArgs e)
        {
            this.oBrowse_F11((object)null, (EventArgs)null);
        }

        private void oBrowse_Esc(object sender, EventArgs e)
        {
            StartUp.oBrowse.frmBrw.Close();
        }

        private void oBrowse_F11(object sender, EventArgs e)
        {
            if (StartUp.currActionTask != ActionTask.None)
                return;
            new SumFrm() { SasObj = StartupBase.SasObj }.ShowDialog();
        }

        private void v_Sua()
        {
            this.oBrowse_F3((object)null, (EventArgs)null);
        }

        private void oBrowse_F3(object sender, EventArgs e)
        {
            if (StartUp.M_NGAY_KS < StartUp.M_NGAY_KY1)
            {
                if (StartUp.oBrowse.ActiveRecord == null || StartUp.currActionTask != ActionTask.None)
                    return;
                StartUp.currActionTask = ActionTask.Edit;
                StartUp.currSqlTableKeyValue = StartUp.GetCurrKeyValueToString(StartUp.oBrowse.ActiveRecord, StartUp.SqlTableKey);
                this.showWindow();
            }
            else
            {
                int num = (int)ExMessageBox.Show(1800, StartupBase.SasObj, "Số liệu đã khóa sổ!", "SIS MAC", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
        }

        private void v_Them()
        {
            this.oBrowse_F4((object)null, (EventArgs)null);
        }

        private void oBrowse_F4(object sender, EventArgs e)
        {
            if (StartUp.M_NGAY_KS < StartUp.M_NGAY_KY1)
            {
                if (StartUp.currActionTask != ActionTask.None)
                    return;
                StartUp.currActionTask = ActionTask.Add;
                this.showWindow();
            }
            else
            {
                int num = (int)ExMessageBox.Show(1805, StartupBase.SasObj, "Số liệu đã khóa sổ!", "SIS MAC", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
        }

        private void v_Xoa()
        {
            this.oBrowse_F8((object)null, (EventArgs)null);
        }

        private void oBrowse_F8(object sender, EventArgs e)
        {
            if (StartUp.M_NGAY_KS < StartUp.M_NGAY_KY1)
            {
                if (ExMessageBox.Show(1810, StartupBase.SasObj, "Có chắc chắn xóa không ?", StartupBase.SasObj.GetSysvar("M_SAS_VER").ToString(), MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) != MessageBoxResult.Yes)
                    return;
                DataRecord activeRecord = StartUp.oBrowse.ActiveRecord;
                if (activeRecord != null && activeRecord.RecordType == RecordType.DataRecord && StartUp.currActionTask == ActionTask.None)
                {
                    string empty1 = string.Empty;
                    string empty2 = string.Empty;
                    Decimal num1 = new Decimal(0);
                    Decimal num2 = new Decimal(0);
                    Decimal num3 = new Decimal(0);
                    Decimal num4 = new Decimal(0);
                    string str1 = activeRecord.Cells["ma_kho"].Value.ToString().Trim();
                    string str2 = activeRecord.Cells["ma_vt"].Value.ToString().Trim();
                    string str3 = activeRecord.Cells["ma_lo"].Value.ToString().Trim();
                    Decimal num5 = Decimal.Parse((activeRecord.DataItem as DataRowView)["nam"].ToString());
                    Decimal num6 = Decimal.Parse(activeRecord.Cells["so_luong"].Value.ToString());
                    Decimal num7 = Decimal.Parse(activeRecord.Cells["tien"].Value.ToString());
                    Decimal num8 = Decimal.Parse(activeRecord.Cells["tien_nt"].Value.ToString());
                    StartUp.currSqlTableKeyValue = StartUp.GetCurrKeyValueToString(activeRecord, StartUp.SqlTableKey);
                    StartUp.currActionTask = ActionTask.Delete;
                    if (SysFunc.CheckPermission(StartupBase.SasObj, StartUp.currActionTask, StartupBase.Menu_Id))
                    {
                        StartUp.dt = StartUp.dt.DefaultView.ToTable();
                        this.deleteRowByKey(StartUp.sqlTableName, StartUp.SqlTableKey, StartUp.currSqlTableKeyValue, StartUp.dt, StartupBase.SasObj);
                        SqlCommand sqlCommand = new SqlCommand();
                        sqlCommand.CommandText = "UPDATE cdvtvv SET ton00 = ton00 - @so_luong, du00 = du00-@tien, du_nt00 = du_nt00-@tien_nt WHERE nam = @nam AND ma_kho LIKE @ma_kho AND ma_vt LIKE @ma_vt AND ma_lo LIKE @ma_lo; DELETE cdvtvv WHERE ton00=0 AND du00=0 AND du_nt00=0";
                        sqlCommand.Parameters.Add("@so_luong", SqlDbType.Float).Value = (object)num6;
                        sqlCommand.Parameters.Add("@tien", SqlDbType.Float).Value = (object)num7;
                        sqlCommand.Parameters.Add("@tien_nt", SqlDbType.Float).Value = (object)num8;
                        sqlCommand.Parameters.Add("@nam", SqlDbType.Float).Value = (object)num5;
                        sqlCommand.Parameters.Add("@ma_kho", SqlDbType.VarChar).Value = (object)str1;
                        sqlCommand.Parameters.Add("@ma_vt", SqlDbType.VarChar).Value = (object)str2;
                        sqlCommand.Parameters.Add("@ma_lo", SqlDbType.VarChar).Value = (object)str3;
                        StartUp.currActionTask = ActionTask.None;
                        using (SqlCommand sqlcmd = new SqlCommand())
                        {
                            sqlcmd.CommandText = "Exec INSD0NTXT_Update @ma_kho, @ma_vt, @so_luong, @tien, @tien_nt, @so_luong_old, @tien_old, @tien_nt_old, @date, @time, @user_id, @ma_lo";
                            sqlcmd.Parameters.Add("@ma_kho", SqlDbType.VarChar).Value = (object)str1;
                            sqlcmd.Parameters.Add("@ma_vt", SqlDbType.VarChar).Value = (object)str2;
                            sqlcmd.Parameters.Add("@so_luong", SqlDbType.Decimal).Value = (object)0;
                            sqlcmd.Parameters.Add("@tien", SqlDbType.Decimal).Value = (object)0;
                            sqlcmd.Parameters.Add("@tien_nt", SqlDbType.Decimal).Value = (object)0;
                            sqlcmd.Parameters.Add("@so_luong_old", SqlDbType.Decimal).Value = (object)num6;
                            sqlcmd.Parameters.Add("@tien_old", SqlDbType.Decimal).Value = (object)num7;
                            sqlcmd.Parameters.Add("@tien_nt_old", SqlDbType.Decimal).Value = (object)num8;
                            sqlcmd.Parameters.Add("@date", SqlDbType.SmallDateTime).Value = (object)DateTime.Now.Date;
                            sqlcmd.Parameters.Add("@time", SqlDbType.VarChar).Value = (object)DateTime.Now.TimeOfDay.ToString().Substring(0, 8);
                            sqlcmd.Parameters.Add("@user_id", SqlDbType.Char).Value = (object)StartUp.M_User_Id.ToString();
                            sqlcmd.Parameters.Add("@ma_lo", SqlDbType.VarChar).Value = (object)str3;
                            StartupBase.SasObj.ExcuteNonQuery(sqlcmd);
                        }
                    }
                    else
                    {
                        int num9 = (int)ExMessageBox.Show(1815, StartupBase.SasObj, "Không có quyền xóa [" + StartUp.TableName + "]", StartupBase.SasObj.GetSysvar("M_SAS_VER").ToString(), MessageBoxButton.OK, MessageBoxImage.Exclamation);
                        StartUp.currActionTask = ActionTask.None;
                    }
                }
            }
            else
            {
                int num = (int)ExMessageBox.Show(1820, StartupBase.SasObj, "Số liệu đã khóa sổ!", "SIS MAC", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
        }

        public static string GetCurrKeyValueToString(DataRecord r, string SqlTableKey)
        {
            if (r == null || r.DataItem == null)
                return string.Empty;
            string[] strArray = SqlTableKey.Split(';');
            string str1 = string.Empty;
            for (int index = 0; index < strArray.Length; ++index)
            {
                string str2 = strArray[index];
                if ((r.DataItem as DataRowView)[strArray[index]] != DBNull.Value)
                    str1 = str1 + (r.DataItem as DataRowView)[strArray[index]].ToString().Trim() + ";";
            }
            if (str1.Length > 2)
                str1 = str1.Substring(0, str1.Length - 1);
            return str1;
        }

        public static string CreateSqlfilter(string _listSqlKey, string _listSQlKeyValue)
        {
            string[] strArray1 = _listSqlKey.Split(';');
            string[] strArray2 = _listSQlKeyValue.Split(';');
            string str = "";
            for (int index = 0; index < strArray1.Length; ++index)
                str = str + " " + strArray1[index] + " = '" + strArray2[index] + "' and";
            if (str.Length > 3)
                return str.Substring(0, str.Length - 3);
            return string.Empty;
        }

        public void Extend_oBrowse_Command(SasObject SasObj, ActionTask Mode, string Current_Ma_kh)
        {
            StartUp.currActionTask = Mode;
            if (SysFunc.CheckPermission(SasObj, StartUp.currActionTask, StartupBase.Menu_Id))
            {
                StartUp.IsLoadFromLookUp = true;
                switch (Mode)
                {
                    case ActionTask.Add:
                        try
                        {
                            StartupBase.SasObj = SasObj;
                            StartUp.dt = SasObj.ExcuteReader(new SqlCommand("select * from " + StartUp.sqlTableView + " where 1=0")).Tables[0];
                            StartUp.titleWindow = "thêm mới ";
                            this.showWindow();
                            StartUp.currActionTask = ActionTask.None;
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
                            StartUp.currSqlTableKeyValue = Current_Ma_kh;
                            SqlCommand sqlcmd = new SqlCommand("select * from " + StartUp.sqlTableView + " where ma_kh=@ma_kh");
                            sqlcmd.Parameters.Add("@ma_kh", SqlDbType.Char).Value = (object)Current_Ma_kh;
                            StartUp.dt = SasObj.ExcuteReader(sqlcmd).Tables[0];
                            StartUp.titleWindow = "sửa thông tin";
                            this.showWindow();
                            StartUp.currActionTask = ActionTask.None;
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
                switch (StartUp.currActionTask)
                {
                    case ActionTask.Add:
                        int num1 = (int)ExMessageBox.Show(1825, SasObj, "Không có quyền thêm mới [" + StartUp.TableName + "]", SasObj.GetOption("M_SAS_VER").ToString());
                        break;
                    case ActionTask.Edit:
                        int num2 = (int)ExMessageBox.Show(1830, SasObj, "Không có quyền sửa thông tin [" + StartUp.TableName + "]", SasObj.GetOption("M_SAS_VER").ToString());
                        break;
                }
                StartUp.currActionTask = ActionTask.None;
            }
        }

        private void deleteRowByKey(
          string tableName,
          string strKey,
          string key,
          DataTable dt,
          SasObject SasObj)
        {
            if (StartUp.oBrowse.ActiveRecord == null)
                return;
            int index = StartUp.oBrowse.ActiveRecord.Index;
            int dataItemIndex = StartUp.oBrowse.ActiveRecord.DataItemIndex;
            int visibleIndex = StartUp.oBrowse.ActiveRecord.VisibleIndex;
            if (ListFunc.deleteRowInDatabaseByKey(tableName, strKey, dt.Rows[dataItemIndex], SasObj) >= 1)
            {
                dt.Rows[dataItemIndex].Delete();
                dt.AcceptChanges();
                StartUp.oBrowse.DataGrid.DataSource = (IEnumerable)dt.DefaultView;
                StartUp.oBrowse.frmBrw.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
              {
                  if (StartUp.oBrowse.frmBrw.oBrowse.RecordManager.GetFilteredInDataRecords().Count<DataRecord>() > visibleIndex)
                      StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord = (Record)StartUp.oBrowse.frmBrw.oBrowse.RecordManager.GetFilteredInDataRecords().ElementAt<DataRecord>(visibleIndex - 1);
                  else
                      StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord = (Record)StartUp.oBrowse.frmBrw.oBrowse.RecordManager.GetFilteredInDataRecords().LastOrDefault<DataRecord>();
                  StartUp.oBrowse.frmBrw.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() =>
          {
              if (StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord == null || StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord.VisibleIndex != -1)
                  return;
              StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord = (Record)StartUp.oBrowse.frmBrw.oBrowse.RecordManager.GetFilteredInDataRecords().LastOrDefault<DataRecord>();
          }));
              }));
            }
        }

        private void showWindow()
        {
            if (SysFunc.CheckPermission(StartupBase.SasObj, StartUp.currActionTask, StartupBase.Menu_Id))
            {
                NewFrm newFrm = new NewFrm();
                switch (StartUp.currActionTask)
                {
                    case ActionTask.View:
                        newFrm.Title = StartupBase.M_LAN.Equals("V") ? "Xem so du vat tu ton kho nhap truoc xuat truoc" : "Edit balance of materials";
                        newFrm.EnableEditMode(false);
                        break;
                    case ActionTask.Add:
                        newFrm.Title = StartupBase.M_LAN.Equals("V") ? "Them so du vat tu ton kho nhap truoc xuat truoc" : "Add balance of materials";
                        newFrm.EnableEditMode(true);
                        break;
                    case ActionTask.Edit:
                        newFrm.Title = StartupBase.M_LAN.Equals("V") ? "Sua o du vat tu ton kho nhap truoc xuat truoc" : "Edit balance of materials";
                        newFrm.EnableEditMode(true);
                        break;
                    case ActionTask.Copy:
                        newFrm.Title = StartupBase.M_LAN.Equals("V") ? "Them so du vat tu ton kho nhap truoc xuat truoc" : "Add balance of materials";
                        newFrm.EnableEditMode(true);
                        break;
                }
                newFrm.Closed += new EventHandler(this.window_Closed);
                newFrm.ShowDialog();
            }
            else
            {
                int num = (int)ExMessageBox.Show(1835, StartupBase.SasObj, "Không có quyền [" + StartUp.titleWindow.ToLower() + "]", StartupBase.SasObj.GetSysvar("M_SAS_VER").ToString());
                StartUp.currActionTask = ActionTask.None;
            }
            StartUp.oBrowse.frmBrw.Focus();
        }

        private void window_Closed(object sender, EventArgs e)
        {
            StartUp.currActionTask = ActionTask.None;
        }
    }
}
