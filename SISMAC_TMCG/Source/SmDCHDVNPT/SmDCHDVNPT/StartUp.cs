using Infragistics.Windows.DataPresenter;
using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Collections;
using System.Data;
using System.Data.SqlClient;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using SasVoucherLib;
using System.Collections.Generic;
using Infragistics.Windows.Editors;
using System.Linq;
using System.Windows.Input;
using System.Threading;

namespace SmDCHDVNPT
{
    internal class StartUp : StartupBase
    {
        public static string Ws_Id = string.Empty;
        public static DataSet DataSourceReport = new DataSet();
        private static SqlCommand cmd = new SqlCommand();
        public static string strLan = string.Empty;
        public static DataTable dtInfo;
        private static FormBrowse oBrowse;
        private static DataRow CommandInfo;
        public static DateTime M_ngay_ct0;
        public static string M_ma_nt0;
        private static FrmFilter _frmLoc;

        public static string m_ma_qs_hd = "";
        public static string m_ma_qs_pt = "";

        public static string m_user_name = string.Empty;
        public static int M_User_Id = 0;

        public static string Parameter = "";
        private static string[] CanChangeValueFields;
        public override void Run()
        {
            StartupBase.Namespace = "SmDCHDVNPT";
            try
            {
                DateTime now1 = DateTime.Now;
                StartUp.M_ma_nt0 = StartupBase.SasObj.GetOption("M_MA_NT0").ToString();
                StartUp.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
                StartUp.M_ngay_ct0 = (DateTime)StartupBase.SasObj.GetSysvar("M_NGAY_KY1");
                StartUp.strLan = StartupBase.SasObj.GetOption("M_LAN").ToString().ToUpper();
                StartUp.dtInfo = new DataTable();
                StartUp.dtInfo.TableName = "TbInfo";
                StartUp.dtInfo.Columns.Add("StartDate", typeof(DateTime));
                StartUp.dtInfo.Columns.Add("EndDate", typeof(DateTime));
                StartUp.dtInfo.Rows.Add(DateTime.Now.Date, DateTime.Now.Date);
                if (StartUp.CommandInfo == null)
                    return;
           
                StartUp.CanChangeValueFields = "ma_kh,ma_vt".Split(',');

                string[] strArray = StartUp.Parameter.Split(';');
                StartUp.Ws_Id = StartupBase.SasObj.GetOption("M_WS_ID").ToString().Trim().ToUpper();
                StartUp.m_user_name = StartupBase.SasObj.UserInfo.Rows[0]["user_name"].ToString().Trim();
                StartUp.M_User_Id = Convert.ToInt32(StartupBase.SasObj.UserInfo.Rows[0]["user_id"]);
               
                StartUp._frmLoc = new FrmFilter();
                StartUp._frmLoc.Title = SysFunc.Cat_Dau(StartupBase.M_LAN.Equals("V") ? StartUp.CommandInfo["bar"].ToString() : StartUp.CommandInfo["bar2"].ToString());
                DateTime now2 = DateTime.Now;
                StartUp._frmLoc.ShowDialog();
            }
            catch (Exception ex)
            {
                int num = (int)MessageBox.Show(ex.Message);
            }
        }

        public static void CallGridVouchers(bool isFirstLoad, string ma_bp, string mau_so, string ky_hieu, DateTime ngay_ct1, DateTime ngay_ct2, int so_ct1, int so_ct2)
        {
            try
            {
                if (isFirstLoad)
                {
                    string[] strArray1 = StartUp.CommandInfo["store_proc"].ToString().Split('|');
                    StartUp.cmd = new SqlCommand();
                    StartUp.cmd.CommandText = "Exec " + strArray1[0] + " @ma_kn,@ky_hieu,@ngay_ct1,@ngay_ct2,@so_ct1,@so_ct2";
                    StartUp.cmd.Parameters.Add("@ma_kn", SqlDbType.NVarChar).Value = ma_bp.ToString().Trim();
                    StartUp.cmd.Parameters.Add("@ky_hieu", SqlDbType.NVarChar).Value = ky_hieu.ToString().Trim();
                    StartUp.cmd.Parameters.Add("@ngay_ct1", SqlDbType.VarChar).Value = String.Format("{0:yyyyMMdd}", ngay_ct1.Date);
                    StartUp.cmd.Parameters.Add("@ngay_ct2", SqlDbType.VarChar).Value = String.Format("{0:yyyyMMdd}", ngay_ct2.Date);
                    StartUp.cmd.Parameters.Add("@so_ct1", SqlDbType.Int).Value = so_ct1;
                    StartUp.cmd.Parameters.Add("@so_ct2", SqlDbType.Int).Value = so_ct2;

                    StartUp.DataSourceReport = StartupBase.SasObj.ExcuteReader(StartUp.cmd);
                    StartUp.DataSourceReport.Tables[0].TableName = "tbDetail";
                    StartUp.DataSourceReport.Tables.Add(StartUp.dtInfo.Copy());
                    StartUp.oBrowse = new FormBrowse(StartupBase.SasObj, StartUp.DataSourceReport.Tables[0].DefaultView, StartUp.GetTableShow(false));
                    object name = StartUp.oBrowse.frmBrw.ToolBar.FindName("tbReport");
                    if (name != null)
                    {
                        ToolBar toolBar = name as ToolBar;
                        for(int i= toolBar.Items.Count - 1; i>0;i--)
                        {
                            if ((toolBar.Items[i] as SasControls.ToolBarButton).Name.ToString().Trim() != "btnRefresh" && (toolBar.Items[i] as SasControls.ToolBarButton).Name.ToString().Trim() != "btnExport")
                            {
                                toolBar.Items.Remove((toolBar.Items[i] as SasControls.ToolBarButton));
                            }
                        }

                        SasControls.ToolBarButton toolBarButton3 = new SasControls.ToolBarButton();
                        toolBarButton3.BorderBrush = (Brush)Brushes.Transparent;
                        toolBarButton3.Name = "btnXoa";
                        toolBarButton3.Text = "Cập nhật giá trị";
                        toolBarButton3.ToolTip = "F6";
                        toolBarButton3.ImagePath = "Images\\UpdateSearch.png";
                        toolBarButton3.Click += new RoutedEventHandler(ToolBarButton3_Click);
                        toolBar.Items.Insert(1, (object)toolBarButton3);

                        SasControls.ToolBarButton toolBarButton1 = new SasControls.ToolBarButton();
                        toolBarButton1.BorderBrush = (Brush)Brushes.Transparent;
                        toolBarButton1.Name = "btnMoi";
                        toolBarButton1.Text = "Tạo mới hóa đơn";
                        toolBarButton1.ToolTip = "F5";
                        toolBarButton1.ImagePath = "Images\\AddNew.png";
                        toolBarButton1.Click += new RoutedEventHandler(ToolBarButton1_Click);
                        toolBar.Items.Insert(2, (object)toolBarButton1);

                        SasControls.ToolBarButton toolBarButton2 = new SasControls.ToolBarButton();
                        toolBarButton2.BorderBrush = (Brush)Brushes.Transparent;
                        toolBarButton2.Name = "btnUpdate";
                        toolBarButton2.Text = "Cập nhật số hóa đơn";
                        toolBarButton2.ToolTip = "F6";
                        toolBarButton2.ImagePath = "Images\\Edit.png";
                        toolBarButton2.Click += new RoutedEventHandler(ToolBarButton2_Click);
                        toolBar.Items.Insert(3, (object)toolBarButton2);
                    }
                    StartUp.oBrowse.CTRL_R += new FormBrowse.GridKeyUp_CTRL_R(StartUp.oBrowse_CTRL_R);
                    StartUp.oBrowse.frmBrw.PreviewKeyDown += new KeyEventHandler(StartUp.PreviewKeyDown);

                    StartUp.oBrowse.frmBrw.oBrowse.FieldSettings.AllowEdit = new bool?(false);
                    StartUp.oBrowse.frmBrw.Title = SysFunc.Cat_Dau(StartupBase.M_LAN.Equals("V") ? StartUp.CommandInfo["bar"].ToString() : StartUp.CommandInfo["bar2"].ToString());
                    StartUp.oBrowse.frmBrw.LanguageID = "SmDCHDVNPT_1";

                    if (StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].Fields.Any<Field>((Func<Field, bool>)(x => x.Name == "tag")))
                    {
                        StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].Fields["tag"].Settings.AllowEdit = false;
                    }
                    StartUp.oBrowse.frmBrw.Title += StartUp.M_LAN=="V" ? ": (Ctrl+A - Chon tat ca, Ctrl+U - Bo chon tat ca, Space - Chon/Bo chon)" : " (Ctrl+A - Select all, Ctrl+U - Unselect all, Space - Select/Unselect)";
                }
                else
                {
                    StartUp.DataSourceReport = StartupBase.SasObj.ExcuteReader(StartUp.cmd);
                    StartUp.DataSourceReport.Tables[0].TableName = "tbDetail";
                    StartUp.DataSourceReport.Tables.Add(StartUp.dtInfo.Copy());
                    StartUp.oBrowse.frmBrw.oBrowse.DataSource = (IEnumerable)StartUp.DataSourceReport.Tables[0].DefaultView;
                }
                StartUp.oBrowse.SetRowColorByTag("ss", "1", Colors.DarkBlue, false);
                StartUp.oBrowse.SetRowColorByTag("ss", "2", Colors.Red, false);


                if (!isFirstLoad)
                    return;
                StartUp.oBrowse.ShowDialog();

                Application.Current.Shutdown();
            }
            catch (Exception ex)
            {
                int num = (int)MessageBox.Show(ex.Message);
            }
        }

        private static void ToolBarButton1_Click(object sender, RoutedEventArgs e)
        {
            StartUp.oBrowse_F5();
        }

        public static Decimal ToDec(object value)
        {
            return value == null || value == DBNull.Value ? new Decimal(0) : Convert.ToDecimal(value);
        }


        private static void oBrowse_CTRL_R(object sender, EventArgs e)
        {
            StartUp.CallGridVouchers(false, StartUp._frmLoc.txtMa_kn.Text.Trim(), StartUp._frmLoc.txtmau_so.Text, StartUp._frmLoc.txtky_hieu.Text, StartUp._frmLoc.TxtStartDateTime.dValue, StartUp._frmLoc.TxtEndDateTime.dValue, 
                Convert.ToInt32(StartUp._frmLoc.txtSoCtBatDau.Value.ToString()), Convert.ToInt32(StartUp._frmLoc.txtSoCtKetThuc.Value.ToString()));
        }

        public static string GetTableShow(bool detail)
        {
            string empty = string.Empty;
            string str;
            switch (StartupBase.SasObj.GetOption("M_LAN").ToString().ToUpper())
            {
                case "V":
                    if (detail)
                    {
                        str = StartUp.CommandInfo["Vbrowse1"].ToString().Split('|')[1];
                        break;
                    }
                    str = StartUp.CommandInfo["Vbrowse1"].ToString().Split('|')[0];
                    break;
                default:
                    if (detail)
                    {
                        str = StartUp.CommandInfo["Ebrowse1"].ToString().Split('|')[1];
                        break;
                    }
                    str = StartUp.CommandInfo["Ebrowse1"].ToString().Split('|')[0];
                    break;
            }
            return str;
        }

        private static DataRow CreateHDA(DataTable dt)
        {
            DataRow row = null;
            try
            {
                SqlCommand sqlcmd = new SqlCommand("exec [dbo].[SMHDDT_CREATEHDA] @inv_guid, @stt_rec, @ma_qs, @so_ct, @ma_kh, @ma_nx, @ma_kho, @ma_vt, @ma_ct,@user_id,@user_name,@date,@time, @ma_qs_pt");
                sqlcmd.Parameters.Add("@inv_guid", SqlDbType.VarChar).Value = dt.Rows[0]["inv_guid"].ToString();
                sqlcmd.Parameters.Add("@stt_rec", SqlDbType.VarChar).Value = dt.Rows[0]["stt_rec"].ToString();
                sqlcmd.Parameters.Add("@ma_qs", SqlDbType.VarChar).Value = dt.Rows[0]["ma_qs"].ToString();
                sqlcmd.Parameters.Add("@so_ct", SqlDbType.VarChar).Value = dt.Rows[0]["so_ct"].ToString();
                sqlcmd.Parameters.Add("@ma_kh", SqlDbType.VarChar).Value = dt.Rows[0]["ma_kh"].ToString();
                sqlcmd.Parameters.Add("@ma_nx", SqlDbType.VarChar).Value = dt.Rows[0]["ma_nx"].ToString();
                sqlcmd.Parameters.Add("@ma_kho", SqlDbType.VarChar).Value = dt.Rows[0]["ma_kho"].ToString();
                sqlcmd.Parameters.Add("@ma_vt", SqlDbType.VarChar).Value = dt.Rows[0]["ma_vt"].ToString();
                sqlcmd.Parameters.Add("@ma_ct", SqlDbType.Char, 3).Value = dt.Rows[0]["ma_ct"].ToString();
                sqlcmd.Parameters.Add("@user_id", SqlDbType.Int).Value = StartUp.M_User_Id;
                sqlcmd.Parameters.Add("@user_name", SqlDbType.VarChar).Value = StartUp.m_user_name.ToString();
                sqlcmd.Parameters.Add("@date", SqlDbType.SmallDateTime).Value = DateTime.Now.Date;
                sqlcmd.Parameters.Add("@time", SqlDbType.Char).Value = DateTime.Now.ToString("HH:mm:ss");
                sqlcmd.Parameters.Add("@ma_qs_pt", SqlDbType.VarChar).Value = dt.Rows[0]["ma_qs_pt"].ToString();
                row = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0].Rows[0];
                return row;
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
                return row;
            }
        }
        private static DataRow CreateHD1(DataTable dt)
        {
            DataRow row = null;
            try
            {
                SqlCommand sqlcmd = new SqlCommand("exec [dbo].[SMHDDT_CREATEHD1] @inv_guid, @stt_rec, @ma_qs, @so_ct, @ma_kh, @ma_nx, @ma_kho, @ma_vt, @ma_ct,@user_id,@user_name,@date,@time,@ma_qs_pt");
                sqlcmd.Parameters.Add("@inv_guid", SqlDbType.VarChar).Value = dt.Rows[0]["inv_guid"].ToString();
                sqlcmd.Parameters.Add("@stt_rec", SqlDbType.VarChar).Value = dt.Rows[0]["stt_rec"].ToString();
                sqlcmd.Parameters.Add("@ma_qs", SqlDbType.VarChar).Value = dt.Rows[0]["ma_qs"].ToString();
                sqlcmd.Parameters.Add("@so_ct", SqlDbType.VarChar).Value = dt.Rows[0]["so_ct"].ToString();
                sqlcmd.Parameters.Add("@ma_kh", SqlDbType.VarChar).Value = dt.Rows[0]["ma_kh"].ToString();
                sqlcmd.Parameters.Add("@ma_nx", SqlDbType.VarChar).Value = dt.Rows[0]["ma_nx"].ToString();
                sqlcmd.Parameters.Add("@ma_kho", SqlDbType.VarChar).Value = dt.Rows[0]["ma_kho"].ToString();
                sqlcmd.Parameters.Add("@ma_vt", SqlDbType.VarChar).Value = dt.Rows[0]["ma_vt"].ToString();
                sqlcmd.Parameters.Add("@ma_ct", SqlDbType.Char, 3).Value = dt.Rows[0]["ma_ct"].ToString();
                sqlcmd.Parameters.Add("@user_id", SqlDbType.Int).Value = StartUp.M_User_Id;
                sqlcmd.Parameters.Add("@user_name", SqlDbType.VarChar).Value = StartUp.m_user_name.ToString();
                sqlcmd.Parameters.Add("@date", SqlDbType.SmallDateTime).Value = DateTime.Now.Date;
                sqlcmd.Parameters.Add("@time", SqlDbType.Char).Value = DateTime.Now.ToString("HH:mm:ss");
                sqlcmd.Parameters.Add("@ma_qs_pt", SqlDbType.VarChar).Value = dt.Rows[0]["ma_qs_pt"].ToString();
                row = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0].Rows[0];
                return row;
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
                return row;
            }
        }

        private static void oBrowse_F5(object sender, EventArgs e)
        {
            StartUp.oBrowse_F5();
        }
        private static void oBrowse_F6(object sender, EventArgs e)
        {
            StartUp.oBrowse_F6();
        }

        private static void ToolBarButton3_Click(object sender, RoutedEventArgs e)
        {
            if (StartUp.CanChangeValueFields == null || StartUp.CanChangeValueFields.Length == 0 || StartUp.oBrowse.frmBrw.oBrowse.ActiveCell == null)
                return;
            if (StartUp.oBrowse.ActiveRecord != null)
            {
                if (StartUp.oBrowse.DataGrid.ActiveCell != null && StartUp.oBrowse.DataGrid.ActiveCell.IsInEditMode)
                    StartUp.oBrowse.DataGrid.ActiveCell.EndEditMode();
                StartUp.oBrowse.ActiveRecord.Update();
            }

            string OldValue = "";
            FieldCollection fields = StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].Fields;
            Cell cell = StartUp.oBrowse.frmBrw.oBrowse.ActiveCell;
            if(cell.Field.Name.ToString() != "ma_kh" && cell.Field.Name.ToString() != "ma_vt")
            {
                return;
            }    
            if (((IEnumerable<string>)StartUp.CanChangeValueFields).Any<string>((Func<string, bool>)(x => x == cell.Field.Name)))
                OldValue = cell.Value.ToString();

            FrmSetValue frmSetValue = new FrmSetValue(OldValue);
            frmSetValue.cbField.ItemsProvider = new ComboBoxItemsProvider();
            foreach (string updateValueField in StartUp.CanChangeValueFields)
            {
                string field = updateValueField;
                if (fields.Any<Field>((Func<Field, bool>)(x => x.Name == field)))
                    frmSetValue.cbField.ItemsProvider.Items.Add((object)new ComboBoxDataItem((object)field, fields[field].Label.ToString()));
                else
                    frmSetValue.cbField.ItemsProvider.Items.Add((object)new ComboBoxDataItem((object)field, field));
            }
            frmSetValue.cbField.ValuePath = "Value";
           
            if (((IEnumerable<string>)StartUp.CanChangeValueFields).Any<string>((Func<string, bool>)(x => x == cell.Field.Name)))
            {
                frmSetValue.cbField.Value = (object)cell.Field.Name;
            }   
            else
                frmSetValue.cbField.SelectedIndex = 0;

            if(frmSetValue.cbField.Value.ToString().Trim() == "ma_kh")
            {
                frmSetValue.txtNewValue.ListID = "dmkh";
                frmSetValue.Title = "Cap nhat thong tin ma khach hang";
            }
            else if (frmSetValue.cbField.Value.ToString().Trim() == "ma_vt")
            {
                frmSetValue.txtNewValue.ListID = "dmvt";
                frmSetValue.Title = "Cap nhat thong tin ma vat tu";
            }

            bool? nullable = frmSetValue.ShowDialog();
            if ((!nullable.GetValueOrDefault() ? 1 : (!nullable.HasValue ? 1 : 0)) != 0 || (frmSetValue.cbField.Value == null || frmSetValue.cbField.Value.ToString().Trim() == ""))
            {
                return;
            }
            string col = frmSetValue.cbField.Value.ToString();
            string value = frmSetValue.txtNewValue.Text.ToString();
            if (ExMessageBox.Show(1122, StartupBase.SasObj, "Có muốn cập nhật số liệu không?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.Yes) == MessageBoxResult.No)
                return;

            Record[] array1 = (Record[])StartUp.oBrowse.frmBrw.oBrowse.RecordManager.GetFilteredInDataRecords().ToArray<DataRecord>();
            int length = array1.Length;
            SasFormBrowes.FrmWaiting frmwait = new SasFormBrowes.FrmWaiting(length);
            try
            {
                frmwait.Show();
                for (int index1 = 0; index1 < length; ++index1)
                {
                    frmwait.Set(index1 + 1);
                    DataRecord dataRecord = array1[index1] as DataRecord;
                    DataRow rowFromBrowse = (dataRecord.DataItem as DataRowView).Row;
                    rowFromBrowse[col] = value;

                    SqlCommand sqlCommand = new SqlCommand(string.Format("UPDATE [{0}] SET [{1}] = @Value WHERE inv_guid = '{2}'", "bkhdvnpt", col, rowFromBrowse["inv_guid"].ToString().Trim()));
                    sqlCommand.Parameters.Add("@Value", SqlDbType.VarChar).Value = frmSetValue.txtNewValue.Text.ToString().Trim();
                    StartupBase.SasObj.ExcuteNonQuery(sqlCommand);
                }
                frmwait.Set(length);
                frmwait.Hide();
            }
            catch(Exception ex)
            {
                frmwait.Hide();
                ErrorLog.CatchMessage(ex);
            }
            finally
            {
                frmwait.Hide();
                frmwait.Close();
                frmwait = null;
            }
        }

        #region "Danh dau hoa don"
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
                    StartUp.SelectAll(true);
                    break;
                case Key.U:
                    StartUp.SelectAll(false);
                    break;
            }
        }

        private static void SelectEntry()
        {
            if (!(StartUp.oBrowse.DataGrid.ActiveRecord is DataRecord activeRecord) || activeRecord.RecordType != RecordType.DataRecord)
                return;
            if (StartUp.oBrowse.DataGrid.ActiveCell != null)
                StartUp.oBrowse.DataGrid.ActiveCell = (Cell)null;

            Cell cellsx = activeRecord.Cells["ss"];
            if(cellsx.Value.ToString() == "1" || cellsx.Value.ToString() == "2")
            {
                return;
            }    
            Cell cell = activeRecord.Cells["tag"];
            if (cell.Value == null || cell.Value is DBNull)
                cell.Value = false;
            else
                cell.Value = !(bool)cell.Value;
        }

        private static void SelectAll(bool tag)
        {
            if (StartUp.oBrowse.DataGrid.ActiveCell != null)
                StartUp.oBrowse.DataGrid.ActiveCell = (Cell)null;

            SasFormBrowes.FrmWaiting frmWaiting = new SasFormBrowes.FrmWaiting((StartUp.oBrowse.DataGrid.DataSource as DataView).Count);
            try
            {
                frmWaiting.Set(0);
                frmWaiting.Show();
                for (int index = 0; index < StartUp.oBrowse.DataGrid.Records.Count; ++index)
                {
                    frmWaiting.Set(index);
                    if ((StartUp.oBrowse.DataGrid.Records[index] as DataRecord).Cells["ss"].Value.ToString() == "1" || (StartUp.oBrowse.DataGrid.Records[index] as DataRecord).Cells["ss"].Value.ToString() == "2")
                    {
                        (StartUp.oBrowse.DataGrid.Records[index] as DataRecord).Cells[nameof(tag)].Value = false;
                    }
                    else
                    {
                        (StartUp.oBrowse.DataGrid.Records[index] as DataRecord).Cells[nameof(tag)].Value = tag;
                    }
                }
            }
            catch { }
            finally
            {
                frmWaiting.Hide();
                frmWaiting.Close();
            }
        }
        #endregion

        private static void oBrowse_F5()
        {
            SasFormBrowes.FrmWaiting frmWaiting = new SasFormBrowes.FrmWaiting(600.0);
            try
            {
                if (StartUp.oBrowse.ActiveRecord == null)
                    return;

                if (StartUp.oBrowse.DataGrid.ActiveCell != null && StartUp.oBrowse.DataGrid.ActiveCell.IsInEditMode)
                    StartUp.oBrowse.DataGrid.ActiveCell.EndEditMode();
                StartUp.oBrowse.ActiveRecord.Update();

                DataView dataView = StartUp.oBrowse.DataGrid.DataSource as DataView;
                //DataRowView[] array = (from DataRowView x in dataView
                //                       where (bool)x["tag"]
                //                       orderby x["so_ct_order"]
                //                       select x).ToArray();

                DataTable distinctValues = dataView.ToTable(true, "tag", "fkey", "so_ct_hddt", "so_ct_order");

                DataRowView[] array = (from DataRowView x in distinctValues.DefaultView
                                       where (bool)x["tag"]
                                       orderby x["so_ct_order"]
                                       select x).ToArray();
                if (array.Length == 0)
                {
                    int num = (int)ExMessageBox.Show(16, StartupBase.SasObj, "Phải đánh dấu trước khi thực hiện chức năng này!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    return;
                }

                DataRowView[] arrayKH = (from DataRowView x in dataView
                                       where (bool)x["tag"] && x["ma_kh"].ToString().Trim().Equals("")
                                       orderby x["so_ct_order"]
                                       select x).ToArray();
                if (arrayKH.Length > 0)
                {
                    int num = (int)ExMessageBox.Show(900, StartupBase.SasObj, "Có hóa đơn chưa khai báo mã khách hàng trên phần mềm kế toán!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    return;
                }
                DataRowView[] arrayVT = (from DataRowView x in dataView
                                         where (bool)x["tag"] && x["ma_vt"].ToString().Trim().Equals("")
                                         orderby x["so_ct_order"]
                                         select x).ToArray();
                if (arrayVT.Length > 0)
                {
                    int num = (int)ExMessageBox.Show(910, StartupBase.SasObj, "Có hóa đơn chưa khai báo mã vật tư trên phần mềm kế toán!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    return;
                }

                string list_fkey = string.Join(",", (from x in array
                                                     where x["fkey"].ToString().Trim() != "" 
                                                     select x["fkey"].ToString().Trim()).ToArray());

                if (list_fkey != "")
                {
                    SqlCommand sqlCommand = new SqlCommand();
                    sqlCommand.CommandText = "select stt_rec from cttt20 where inv_guid in (select Items from [dbo].[Split](@strList,','))";
                    sqlCommand.Parameters.Add("@strList", SqlDbType.NVarChar).Value = list_fkey;
                    DataTable dataTable = StartupBase.SasObj.ExcuteReader(sqlCommand).Tables[0];
                    if (dataTable.Rows.Count > 0)
                    {
                        if (ExMessageBox.Show(1625, StartupBase.SasObj, "Các hóa đơn đã có. Có tạo lại không?", "", MessageBoxButton.YesNo, MessageBoxImage.Asterisk, MessageBoxResult.No) == MessageBoxResult.No)
                        {
                            return;
                        }
                    }
                }

                DataRecord dataRecord = StartUp.oBrowse.ActiveRecord as DataRecord;
                DataRow rowFromBrowse = (dataRecord.DataItem as DataRowView).Row;

                string mau_hddt = rowFromBrowse["mau_hddt"].ToString();
                string so_seri_hddt = rowFromBrowse["so_seri_hddt"].ToString();
                StartUp.m_ma_qs_hd = string.IsNullOrEmpty(StartUp.m_ma_qs_hd) ? mau_hddt.Trim() + so_seri_hddt.Trim() : StartUp.m_ma_qs_hd;
                string listSo_ct = string.Join(", ", array.Select((DataRowView x) => x["so_ct_hddt"].ToString().Trim()).ToArray());

                FrmTaoHDA frmTaoHDA = new FrmTaoHDA();
                frmTaoHDA.txtmau_hddt.Text = mau_hddt;
                frmTaoHDA.txtso_seri_hddt.Text = so_seri_hddt;
                frmTaoHDA.txtMa_qs.Text = m_ma_qs_hd;
                frmTaoHDA.txtMa_qs_pt.Text = m_ma_qs_pt;
                frmTaoHDA.txtso_ct1.Text = listSo_ct;
                frmTaoHDA.Rows = array;
                frmTaoHDA.ShowDialog();
                if (frmTaoHDA.isOk)
                {
                    string ma_qs = frmTaoHDA.txtMa_qs.Text.Trim();
                    string ma_qs_pt = frmTaoHDA.txtMa_qs_pt.Text.Trim();
                    frmWaiting.Set(100.0);
                    frmWaiting.Show();

                    frmWaiting.Set(200.0);

                    string msg_err = "";
                    int dem_err = 0;
                    string msg_result = "";
                    int dem_result = 0;
                    int demct = array.Length;
                    for (int i = 0; i < demct; i++)
                    {
                        SqlCommand sqlCommand2 = new SqlCommand();
                        string fkeyhd = array[i]["fkey"].ToString();
                        string fsohd = array[i]["so_ct_hddt"].ToString().Trim();

                        string sqlCreatePT1 = string.Format("EXEC [dbo].[VNPT_HDA_TAOPT] '{0}'", fkeyhd.ToString().Trim());
                        if (frmTaoHDA.txtKind.Text.Trim() == "1")
                        {
                            sqlCommand2.CommandText = "Exec [dbo].[VNPT_CREATEHDA] @List, @Ma_dvcs, @user_id, @Ma_qs";
                            sqlCreatePT1 = string.Format("EXEC [dbo].[VNPT_HDA_TAOPT] '{0}','{1}'", fkeyhd.ToString().Trim(), ma_qs_pt);
                        }
                        else
                        {
                            sqlCommand2.CommandText = "Exec [dbo].[VNPT_CREATEHD1] @List, @Ma_dvcs, @user_id, @Ma_qs";
                            sqlCreatePT1 = string.Format("EXEC [dbo].[VNPT_HD1_TAOPT] '{0}','{1}'", fkeyhd.ToString().Trim(), ma_qs_pt);
                        }
                        sqlCommand2.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar).Value = StartupBase.SasObj.M_ma_dvcs.ToString().Trim();
                        sqlCommand2.Parameters.Add("@List", SqlDbType.VarChar).Value = fkeyhd.ToString().Trim();
                        sqlCommand2.Parameters.Add("@user_id", SqlDbType.Int).Value = StartUp.M_User_Id;
                        sqlCommand2.Parameters.Add("@Ma_qs", SqlDbType.VarChar).Value = ma_qs.ToString().Trim();

                        DataSet ds = StartupBase.SasObj.ExcuteReader(sqlCommand2);
                        DataTable dataTable2 = ds.Tables[ds.Tables.Count - 1];
                        if (dataTable2.Rows[0]["YN"].ToString().Trim() == "1")
                        {
                            msg_result += (string.IsNullOrEmpty(msg_result) ? "" : "; ") + fsohd;
                            dem_result++;

                            StartupBase.SasObj.ExcuteReader(new SqlCommand(sqlCreatePT1));
                        }
                        else
                        {
                            msg_err += (string.IsNullOrEmpty(msg_err) ? "" : "; ") + fsohd;
                            dem_err++;
                        }
                    }

                    if (!string.IsNullOrEmpty(msg_result))
                    {
                        int num4 = (int)MessageBox.Show("Đã thực hiện thành công (" + dem_result.ToString() + " Số hóa đơn) : " + msg_result, "Thông báo", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    }

                    if (!string.IsNullOrEmpty(msg_err))
                    {
                        int num5 = (int)MessageBox.Show("Lỗi thực hiện (" + dem_err.ToString() + " số hóa đơn) : " + msg_err, "Thông báo", MessageBoxButton.OK, MessageBoxImage.Error);
                    }
                }
            }
            catch (Exception ex)
            {
                frmWaiting.Hide();
                int i = (int)MessageBox.Show(ex.Message);
            }
            finally
            {
                frmWaiting.Hide();
                frmWaiting.Close();
            }
            StartUp.oBrowse_CTRL_R(null, null);
        }


        //Cap nhat so hoa don ve phan mem
        private static void ToolBarButton2_Click(object sender, RoutedEventArgs e)
        {
            StartUp.oBrowse_F6();
        }

        private static void oBrowse_F6()
        {
            if (StartUp.oBrowse.ActiveRecord == null)
                return;
            SasFormBrowes.FrmWaiting frmWaiting = null;
            try
            {
                if (StartUp.oBrowse.DataGrid.ActiveCell != null && StartUp.oBrowse.DataGrid.ActiveCell.IsInEditMode)
                    StartUp.oBrowse.DataGrid.ActiveCell.EndEditMode();
                StartUp.oBrowse.ActiveRecord.Update();

                if (ExMessageBox.Show(1125, StartupBase.SasObj, "Có đồng ý cập nhật lại số hóa đơn điện tử, đẩy từ phần lên không.?", "", MessageBoxButton.YesNo, MessageBoxImage.Asterisk, MessageBoxResult.No) == MessageBoxResult.No)
                {
                    return;
                }

                DataView dataView = StartUp.oBrowse.DataGrid.DataSource as DataView;

                DataTable distinctValues = dataView.ToTable(true, "tag", "fkey", "so_ct_hddt", "mau_hddt", "so_seri_hddt");

               
                frmWaiting = new SasFormBrowes.FrmWaiting(distinctValues.Rows.Count);
                frmWaiting.Set(0);
                frmWaiting.Show();
                int dem = 0;
                int count = 0;
                string strSohd = "";
                foreach(DataRow dataRow in distinctValues.Rows)
                {
                    count++;
                    frmWaiting.Set(count);
                    string stt_rec = dataRow["fkey"].ToString();
                    string mau_hddt = dataRow["mau_hddt"].ToString();
                    string so_seri_hddt = dataRow["so_seri_hddt"].ToString();
                    string so_ct_hddt = string.Format("{0:0000000}", Convert.ToInt32(dataRow["so_ct_hddt"].ToString()));

                    SqlCommand sqlcmd1 = new SqlCommand();
                    sqlcmd1.CommandText = "Update PH81 SET mau_hddt= @mau_hddt, so_seri_hddt = @so_seri_hddt, so_ct_hddt = @so_ct_hddt, so_ct = @so_ct_hddt WHERE stt_rec = '" + stt_rec.Trim() + "'";
                    sqlcmd1.CommandText += "; \n Update PH21 SET mau_hddt= @mau_hddt, so_seri_hddt = @so_seri_hddt, so_ct_hddt = @so_ct_hddt, so_ct = @so_ct_hddt WHERE stt_rec = '" + stt_rec.Trim() + "'";
                    sqlcmd1.CommandText += "; \n Update CTTT20 SET mau_hddt= @mau_hddt, so_seri_hddt = @so_seri_hddt, so_ct_hddt = @so_ct_hddt, so_ct = @so_ct_hddt WHERE stt_rec = '" + stt_rec.Trim() + "'";
                    sqlcmd1.CommandText += "; \n Update CT00 SET mau_hddt= @mau_hddt, so_seri_hddt = @so_seri_hddt, so_ct_hddt = @so_ct_hddt, so_ct = @so_ct_hddt WHERE stt_rec = '" + stt_rec.Trim() + "'";
                    sqlcmd1.CommandText += "; \n Update CT70 SET mau_hddt= @mau_hddt, so_seri_hddt = @so_seri_hddt, so_ct_hddt = @so_ct_hddt, so_ct = @so_ct_hddt WHERE stt_rec = '" + stt_rec.Trim() + "'";
                    sqlcmd1.CommandText += "; \n Update CTGT20 SET mau_hddt= @mau_hddt, so_seri_hddt = @so_seri_hddt, so_ct_hddt = @so_ct_hddt, so_ct = @so_ct_hddt WHERE stt_rec = '" + stt_rec.Trim() + "'";

                    sqlcmd1.Parameters.Add("@mau_hddt", SqlDbType.NVarChar).Value = mau_hddt.ToString().Trim();
                    sqlcmd1.Parameters.Add("@so_seri_hddt", SqlDbType.NVarChar).Value = so_seri_hddt.ToString().Trim();
                    sqlcmd1.Parameters.Add("@so_ct_hddt", SqlDbType.NVarChar).Value = so_ct_hddt.ToString().Trim();
                 
                    int j = StartupBase.SasObj.ExcuteNonQuery(sqlcmd1);
                    if (j > 0)
                    {
                        dem++;
                        strSohd += (String.IsNullOrEmpty(strSohd) ? "" : ",") + so_ct_hddt.Trim();
                    }
                }

                frmWaiting.Hide();
                if(dem>0)
                {
                    int i = (int)MessageBox.Show("Đã cập nhật số " + dem.ToString().Trim() + " hóa đơn về.!\n" + strSohd);
                }
                else
                {
                    int i = (int)MessageBox.Show("Không có hóa đơn nào tạo từ phần mềm kế toán. để cập nhật số hóa đơn về.!");
                }
            }
            catch (Exception ex)
            {
                if (frmWaiting != null)
                {
                    frmWaiting.Hide();
                }
                int i = (int)MessageBox.Show(ex.Message);
                int i1 = (int)MessageBox.Show("Lỗi cập nhật số hóa đơn?");
            }
            finally
            {
                if(frmWaiting != null)
                {
                    frmWaiting.Hide();
                    frmWaiting.Close();
                    frmWaiting = null;
                }  
            }
        }
    }
}
