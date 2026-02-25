using Infragistics.Windows.DataPresenter;
using SasControls;
using SasErrorLib;
using SasFormBrowes;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;

namespace CusBKDLTN
{
    internal class StartUp : StartupBase
    {
        private static SqlCommand cmd = new SqlCommand();
        public static string strLan = string.Empty;
        private static FormBrowse oBrowse;
        private static DataRow CommandInfo;
        public static DateTime M_ngay_ct0;
        public static string M_ma_nt0;
        private static FrmFilter _frmLoc;
        public static string phan_loai = string.Empty;
        public static string ma_kh = string.Empty;
        public static string so1 = "";
        public static string so2 = "";
        public static DateTime ngay1 = DateTime.MinValue;
        public static DateTime ngay2 = DateTime.MinValue;
        public static string m_user_name = string.Empty;
        public static int m_user_id = 0;
        public static string Ws_Id = string.Empty;
        public static DataTable InfoHD = null;
        public override void Run()
        {
            StartupBase.Namespace = "CusBKDLTN";
            try
            {
                DateTime now1 = DateTime.Now;
                StartUp.M_ma_nt0 = StartupBase.SasObj.GetOption("M_MA_NT0").ToString();
                StartUp.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
                StartUp.M_ngay_ct0 = (DateTime)StartupBase.SasObj.GetSysvar("M_NGAY_KY1");
                StartUp.strLan = StartupBase.SasObj.GetOption("M_LAN").ToString().ToUpper();

                if (StartUp.CommandInfo == null)
                {
                    int num = (int)ExMessageBox.Show(285, StartupBase.SasObj, "Chưa khai báo command hoặc command ngầm định sai!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                        return;
                    Application.Current.Shutdown();
                }
                StartUp.m_user_name = StartupBase.SasObj.UserInfo.Rows[0]["user_name"].ToString().Trim();
                StartUp.m_user_id = Convert.ToInt32(StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString().Trim());
               
                StartUp._frmLoc = new FrmFilter();
                StartUp._frmLoc.Title = SysFunc.Cat_Dau(StartupBase.M_LAN.Equals("V") ? StartUp.CommandInfo["bar"].ToString() : StartUp.CommandInfo["bar2"].ToString());
                StartUp._frmLoc.ShowDialog();
            }
            catch (Exception ex)
            {
                int num = (int)MessageBox.Show(ex.Message);
            }
        }

        public static void CallGridVouchers(
          object StartDate,
          object EndDate,
          string so1,
          string so2,
          string phan_loai,
          string ma_kh)
        {
            try
            {
                string[] strArray1 = StartUp.CommandInfo["store_proc"].ToString().Split('|');
                StartUp.cmd = new SqlCommand();
                StartUp.cmd.CommandText = "Exec " + strArray1[0] + " @ngay1 , @ngay2 , @so1, @so2, @phan_loai, @ma_kh";
                StartUp.cmd.Parameters.Add("@ngay1", SqlDbType.VarChar).Value = string.IsNullOrEmpty(StartDate.ToString()) ? "" : string.Format("{0:yyyyMMdd}", (DateTime)StartDate);
                StartUp.cmd.Parameters.Add("@ngay2", SqlDbType.VarChar).Value = string.IsNullOrEmpty(EndDate.ToString()) ? "" : string.Format("{0:yyyyMMdd}", (DateTime)EndDate);
                StartUp.cmd.Parameters.Add("@so1", SqlDbType.Int).Value = so1;
                StartUp.cmd.Parameters.Add("@so2", SqlDbType.Int).Value = so2;
                StartUp.cmd.Parameters.Add("@phan_loai", SqlDbType.NVarChar).Value = phan_loai;
                StartUp.cmd.Parameters.Add("@ma_kh", SqlDbType.NVarChar).Value = ma_kh;
                string a = StartupBase.SasObj.SqlString(StartUp.cmd);
                DataSet dataSet = StartupBase.SasObj.ExcuteReader(StartUp.cmd);
                DataTable dataTable1 = dataSet.Tables[0].Copy();
                string[] strArray2;
                if (StartUp.strLan.Equals("V"))
                {
                    strArray2 = StartUp.CommandInfo["VBrowse1"].ToString().Trim().Split('|');
                }
                else
                {
                    strArray2 = StartUp.CommandInfo["EBrowse1"].ToString().Trim().Split('|');
                }
                string str1 = strArray2[0];

                StartUp.oBrowse = new FormBrowse(StartupBase.SasObj, dataTable1.DefaultView, str1);
                object name = StartUp.oBrowse.frmBrw.ToolBar.FindName("tbReport");
                if (name != null)
                {
                    ToolBar toolBar = name as ToolBar;
                    int j = toolBar.Items.Count;
                    for (int i = 1; i < j; ++i)
                    {
                        toolBar.Items.RemoveAt(1);
                    }
                    SasControls.ToolBarButton toolBarButton2 = new SasControls.ToolBarButton();
                    toolBarButton2.BorderBrush = (Brush)Brushes.Transparent;
                    toolBarButton2.Name = "btnMoi";
                    toolBarButton2.Text = "Tạo mới hóa đơn";
                    toolBarButton2.ToolTip = "F4";
                    toolBarButton2.ImagePath = "Images\\AddNew.png";
                    toolBarButton2.Click += new RoutedEventHandler(newButton_Click);
                    toolBar.Items.Insert(1, toolBarButton2);
                }
                StartUp.oBrowse.CTRL_R += new FormBrowse.GridKeyUp_CTRL_R(StartUp.oBrowse_CTRL_R);
                StartUp.oBrowse.frmBrw.PreviewKeyDown += new KeyEventHandler(StartUp.PreviewKeyDown);
                StartUp.oBrowse.frmBrw.oBrowse.FieldSettings.AllowEdit = new bool?(false);
                StartUp.oBrowse.frmBrw.Title = SysFunc.Cat_Dau(StartupBase.M_LAN.Equals("V") ? StartUp.CommandInfo["bar"].ToString() : StartUp.CommandInfo["bar2"].ToString());
                StartUp.oBrowse.frmBrw.Title += " : Red - Chua co tren PMKT, Blue - Da co tren PMKT, Yellow - PMKT sai thong tin(Ban hang), Green - PMKT sai thong tin(Ban dich vu)";
                StartUp.oBrowse.frmBrw.LanguageID = "SOBKDCHDDTBKAV_1";
                StartUp.oBrowse.SetRowColorByTag("ss", "0", Colors.Red, false);//Chưa tạo phiếu
                StartUp.oBrowse.SetRowColorByTag("ss", "1", Colors.Blue, false);//dữ liệu đã đồng bộ
                StartUp.oBrowse.SetRowColorByTag("ss", "2", Colors.Yellow, false); //dữ liêu sai thông tin về số tiền - HDA
                StartUp.oBrowse.SetRowColorByTag("ss", "3", Colors.Green, false); //dữ liệu sai thông tin về số tiền - HD1
                StartUp.oBrowse.ShowDialog();
                Application.Current.Shutdown();
            }
            catch (Exception ex)
            {
                int num = (int)MessageBox.Show(ex.Message);
            }
        }

        public static void QueryData(
          bool isFirstLoad,
          object StartDate,
          object EndDate,
          string so1,
          string so2,
          string phan_loai,
          string ma_kh)
        {
            try
            {
                if (isFirstLoad)
                {
                    StartUp.CallGridVouchers(StartDate, EndDate, so1, so2, phan_loai, ma_kh);
                }
                else
                {
                    DataSet dataSet = StartupBase.SasObj.ExcuteReader(StartUp.cmd);
                    DataTable dataTable2 = dataSet.Tables[0].Copy();

                    StartUp.oBrowse.frmBrw.oBrowse.DataSource = (IEnumerable)dataTable2.DefaultView;
                    StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].SummaryDefinitions.Clear();
                    StartUp.oBrowse.UpdateSumaryFields();
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        private static void oBrowse_CTRL_R(object sender, EventArgs e)
        {
            StartUp.QueryData(false, StartUp.ngay1, StartUp.ngay2, StartUp.so1, StartUp.so2, StartUp.phan_loai, StartUp.ma_kh);
        }

        private static void PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (StartUp.oBrowse.DataGrid.ActiveRecord != null && StartUp.oBrowse.DataGrid.ActiveRecord is FilterRecord)
                return;
            if (Keyboard.Modifiers == ModifierKeys.None && e.Key == Key.Space)
            {
                e.Handled = true;
                StartUp.SelectEntry();
            }
            if (Keyboard.Modifiers != ModifierKeys.Control)
                return;
            switch (e.Key)
            {
                case Key.A:
                    StartUp.SelectAll("x");
                    break;
                case Key.U:
                    StartUp.SelectAll("");
                    break;
            }
        }

        private static void SelectEntry()
        {
            if (!(StartUp.oBrowse.DataGrid.ActiveRecord is DataRecord activeRecord) || activeRecord.RecordType != RecordType.DataRecord)
                return;
            if (activeRecord.Cells["gop"].Value.ToString().ToUpper() != "1" || activeRecord.Cells["ss"].Value.ToString().ToUpper() != "0")
                return;

            if (StartUp.oBrowse.DataGrid.ActiveCell != null)
                StartUp.oBrowse.DataGrid.ActiveCell = (Cell)null;
            Cell cell = activeRecord.Cells["tag"];


            if (cell.Value == null || cell.Value is DBNull)
                cell.Value = "";
            else
                cell.Value = cell.Value.ToString() == "x" ? "" : "x";
        }

        private static void SelectAll(string tag)
        {
            if (StartUp.oBrowse.DataGrid.ActiveCell != null)
                StartUp.oBrowse.DataGrid.ActiveCell = (Cell)null;
            for (int index = 0; index < StartUp.oBrowse.DataGrid.Records.Count; ++index)
            {
                if ((StartUp.oBrowse.DataGrid.Records[index] as DataRecord).Cells["gop"].Value.ToString() == "1" && (StartUp.oBrowse.DataGrid.Records[index] as DataRecord).Cells["ss"].Value.ToString() == "0")
                {
                    (StartUp.oBrowse.DataGrid.Records[index] as DataRecord).Cells[nameof(tag)].Value = tag;
                }
            }
        }

        private static void newButton_Click(object sender, RoutedEventArgs e)
        {
            FrmWaiting frm = new FrmWaiting(600);
            try
            {
                if (StartUp.oBrowse.DataGrid.ActiveCell != null)
                    StartUp.oBrowse.DataGrid.ActiveCell.EndEditMode();
                if (StartUp.oBrowse.DataGrid.ActiveRecord != null)
                    (StartUp.oBrowse.DataGrid.ActiveRecord as DataRecord).Update();
                DataView dataSource = StartUp.oBrowse.DataGrid.DataSource as DataView;
                DataRowView[] array = dataSource.Cast<DataRowView>().Where<DataRowView>((Func<DataRowView, bool>)(x => x["tag"].Equals("x"))).OrderBy(x => x["so_ct_hddt"]).ToArray<DataRowView>();
                if (array.Length == 0)
                {
                    int num1 = (int)ExMessageBox.Show(16, StartupBase.SasObj, "Phải đánh dấu trước khi thực hiện chức năng này!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                }
                else
                {
                    string str1 = string.Join(",", ((IEnumerable<DataRowView>)array).Where<DataRowView>((Func<DataRowView, bool>)(x => x["inv_guid"].ToString().Trim() != "")).Select<DataRowView, string>((Func<DataRowView, string>)(x => x["inv_guid"].ToString())).ToArray<string>());
                    if (str1 != "")
                    {
                        SqlCommand sqlcmd = new SqlCommand();
                        sqlcmd.CommandText = "select stt_rec from cttt20 where dbo.InList(inv_guid, '" + str1 + "', ',') = 1";
                        DataTable table = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0];
                        if (table.Rows.Count > 0)
                        {
                            string.Format("{0:00}", table.Rows[0][0]);
                            if (ExMessageBox.Show(1625, StartupBase.SasObj, "Các hóa đơn đã có. Có tạo lại không?", "", MessageBoxButton.YesNo, MessageBoxImage.Asterisk, MessageBoxResult.No) == MessageBoxResult.No)
                                return;
                        }
                    }
                    string str2 = "";
                    string str3 = "";

                    if (StartUp.oBrowse.DataGrid.ActiveDataItem != null)
                    {
                        DataRowView activeDataItem = StartUp.oBrowse.DataGrid.ActiveDataItem as DataRowView;
                        str2 = activeDataItem["ma_qs"].ToString();
                        str3 = activeDataItem["so_ct"].ToString();
                    }
                    FrmTaoHDA frmTaoHDA = new FrmTaoHDA();
                    frmTaoHDA.txtmau_hddt.Text = "";
                    frmTaoHDA.txtso_seri_hddt.Text = "";
                    frmTaoHDA.Rows = array;
                    frmTaoHDA.ShowDialog();
                    if (!frmTaoHDA.isOk)
                        return;

                    frm.Set(100);
                    frm.Show();
                    string format = "\nUPDATE bkhddt SET ma_qs = '{0}', so_ct = '{1}', so_ct_num = '{2}' WHERE inv_guid = '{3}'";
                    string cmdText = "";
                    string text = frmTaoHDA.txtMa_qs_pt.Text;
                    int num3 = 0;
                    foreach (DataRowView dataRowView in array)
                    {
                        double num4 = frmTaoHDA.So_ct_num + num3++;
                        string str4 = string.Format(frmTaoHDA.So_ct_format, num4).Trim().PadLeft(frmTaoHDA.So_ct_length);
                        dataRowView["ma_qs"] = text;
                        dataRowView["so_ct"] = str4;
                        dataRowView["so_ct_num"] = num4;
                        cmdText += string.Format(format, dataRowView["ma_qs"], dataRowView["so_ct"], dataRowView["so_ct_num"], dataRowView["inv_guid"]);
                    }
                    StartupBase.SasObj.ExcuteNonQuery(new SqlCommand(cmdText));
                    frm.Set(300);
                    string str5 = string.Join(",", ((IEnumerable<DataRowView>)array).Select<DataRowView, string>((Func<DataRowView, string>)(x => x["inv_guid"].ToString())).ToArray<string>());
                    SqlCommand sqlcmd1 = new SqlCommand();
                    if (frmTaoHDA.txtKind.Text.Trim() == "1")
                        sqlcmd1.CommandText = "Exec [dbo].[CusBKDLTN_CREATEHDA] @List, @Ma_dvcs, @user_id";
                    else
                        sqlcmd1.CommandText = "Exec [dbo].[CusBKDLTN_CREATEHD1] @List, @Ma_dvcs, @user_id";
                    sqlcmd1.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar).Value = StartUp.SasObj.M_ma_dvcs;
                    sqlcmd1.Parameters.Add("@List", SqlDbType.VarChar).Value = str5;
                    sqlcmd1.Parameters.Add("@user_id", SqlDbType.Int).Value = StartUp.m_user_id;

                    DataTable dt = StartupBase.SasObj.ExcuteReader(sqlcmd1).Tables[0];
                    dataSource.Table.AcceptChanges();
                    frm.Set(500);
                    if (dt.Rows[0]["YN"].ToString().Trim() == "1")
                    {
                        int num5 = (int)ExMessageBox.Show(256, StartupBase.SasObj, "Đã thực hiện thành công!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        StartUp.QueryData(false, StartUp.ngay1, StartUp.ngay2, StartUp.so1, StartUp.so2, StartUp.phan_loai, StartUp.ma_kh);
                    }
                    else
                    {
                        int num6 = (int)ExMessageBox.Show(2576, StartupBase.SasObj, "Lỗi không thành công!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    }
                    frm.Set(600);
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            finally
            {
                frm.Set(600);
                frm.Close();
                frm = null;
            }
        }

    }
}
