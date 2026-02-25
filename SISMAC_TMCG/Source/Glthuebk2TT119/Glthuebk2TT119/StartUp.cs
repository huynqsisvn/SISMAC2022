using Infragistics.Excel;
using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
using Microsoft.Win32;
using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Linq;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;

namespace Glthuebk2TT119
{
    internal class StartUp : StartupBase
    {
        public static DataSet dsReport = new DataSet();
        public static int kindStyleReport = -1;
        public static string tableList = "V_GLTHUEBK2TT28";
        private static SqlCommand cmd = new SqlCommand();
        public static string K_XML = "";
        private static string title = "";
        public static DataTable dtInfo;
        public static FormBrowse oBrowse;
        public static FrmGLTHUEBK2A _frmGLTHUEBK2A;
        public static DataRow commandInfo;
        public static string M_ma_nt0;
        public static DateTime M_ngay_ct0;
        public static DateTime ngay_ct1;
        public static DateTime ngay_ct2;
        public static string M_IP_TIEN_NT;
        public static string M_IP_TIEN;

        public override void Run()
        {
            StartupBase.Namespace = "Glthuebk2TT119";
            try
            {
                StartUp.M_ngay_ct0 = (DateTime)StartupBase.SasObj.GetSysvar("M_NGAY_KY1");
                StartUp.M_ma_nt0 = StartupBase.SasObj.GetOption("M_MA_NT0").ToString();
                StartUp.dtInfo = new DataTable();
                StartUp.dtInfo.TableName = "tbInfo";
                StartUp.dtInfo.Columns.Add("StartDate", typeof(DateTime));
                StartUp.dtInfo.Columns.Add("EndDate", typeof(DateTime));
                StartUp.dtInfo.Columns.Add("M_MA_THUE", typeof(string));
                StartUp.dtInfo.Columns.Add("M_MA_NT0", typeof(string));
                StartUp.dtInfo.Rows.Add((object)new DateTime(), (object)new DateTime(), (object)"", (object)"");
                StartUp.M_IP_TIEN_NT = StartupBase.SasObj.GetOption("M_IP_TIEN_NT").ToString();
                StartUp.M_IP_TIEN = StartupBase.SasObj.GetOption("M_IP_TIEN").ToString();
                StartUp.K_XML = StartupBase.SasObj.GetOption("K_XML").ToString();
                StartUp.commandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
                if (StartUp.commandInfo == null)
                    return;
                StartUp.title = !(StartupBase.M_LAN == "V") ? SysFunc.Cat_Dau(StartUp.commandInfo["bar2"].ToString()) : SysFunc.Cat_Dau(StartUp.commandInfo["bar"].ToString());
                StartUp._frmGLTHUEBK2A = new FrmGLTHUEBK2A();
                StartUp._frmGLTHUEBK2A.Title = StartUp.title;
                StartUp._frmGLTHUEBK2A.ShowDialog();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        public static void CallGridGLTHUEBK2A(
          bool isFirstLoad,
          object StartDate,
          object EndDate,
          int Nhom_ct,
          string strCondition,
          int kindReport)
        {
            if (isFirstLoad)
            {
                StartUp.ngay_ct1 = Convert.ToDateTime(StartDate);
                StartUp.ngay_ct2 = Convert.ToDateTime(EndDate);
                StartUp.cmd.CommandText = "Exec " + StartUp.commandInfo["store_proc"] + " @StartDate, @EndDate, @Nhom_ct, @Condition";
                StartUp.cmd.Parameters.Add("@StartDate", SqlDbType.VarChar).Value = string.IsNullOrEmpty(StartDate.ToString()) ? (object)"" : (object)string.Format("{0:yyyyMMdd}", (object)(DateTime)StartDate);
                StartUp.cmd.Parameters.Add("@EndDate", SqlDbType.VarChar).Value = string.IsNullOrEmpty(EndDate.ToString()) ? (object)"" : (object)string.Format("{0:yyyyMMdd}", (object)(DateTime)EndDate);
                StartUp.cmd.Parameters.Add("@Nhom_ct", SqlDbType.Int).Value = (object)Nhom_ct;
                StartUp.cmd.Parameters.Add("@Condition", SqlDbType.NVarChar).Value = (object)strCondition;
                DataTable table = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[0].Copy();
                table.TableName = "tbDetail";
                StartUp.dsReport.Tables.Add(StartUp.dtInfo);
                StartUp.dsReport.Tables.Add(table);
                StartUp.kindStyleReport = kindReport;
                table.DefaultView.RowFilter = "thong_tu LIKE '%119%'";
                StartUp.oBrowse = new FormBrowse(StartupBase.SasObj, table.DefaultView, StartUp.fieldShow(StartUp.kindStyleReport));
                StartUp.oBrowse.Esc += new FormBrowse.GridKeyUp_Esc(StartUp.oBrowse_Esc);
                StartUp.oBrowse.F7 += new FormBrowse.GridKeyUp_F7(StartUp.oBrowse_F7);
                StartUp.oBrowse.CTRL_R += new FormBrowse.GridKeyUp_CTRL_R(StartUp.oBrowse_CTRL_R);
                StartUp.oBrowse.F4 += new FormBrowse.GridKeyUp_F4(StartUp.oBrowse_F4);
                StartUp.oBrowse.F5 += new FormBrowse.GridKeyUp_F5(StartUp.oBrowse_F5);
                StartUp.oBrowse.F11 += new FormBrowse.GridKeyUp_F11(StartUp.oBrowse_F11);
                StartUp.oBrowse.DataGrid.FieldLayoutInitialized += new EventHandler<FieldLayoutInitializedEventArgs>(StartUp.DataGrid_FieldLayoutInitialized);
                StartUp.oBrowse.frmBrw.oBrowse.FieldSettings.AllowEdit = new bool?(false);
                StartUp.oBrowse.frmBrw.Title = StartUp.title;
                StartUp.oBrowse.SetRowColorByTag2("bold", "1");
                object name = StartUp.oBrowse.frmBrw.ToolBar.FindName("tbReport");
                (StartUp.oBrowse.frmBrw.ToolBar.FindName("btnDetail") as Button).Visibility = Visibility.Collapsed;
                if (name != null)
                {
                    ToolBar toolBar = name as ToolBar;
                    ToolBarButton toolBarButton1 = new ToolBarButton();
                    toolBarButton1.Name = "btnF4";
                    toolBarButton1.Text = "Xuất XML";
                    toolBarButton1.ToolTip = (object)"F4";
                    toolBarButton1.ImagePath = "Images\\Export.png";
                    toolBarButton1.BorderBrush = (Brush)Brushes.Transparent;
                    toolBarButton1.Click += new RoutedEventHandler(StartUp.btnXuatXML_Click);
                    toolBar.Items.Insert(2, (object)toolBarButton1);
                    ToolBarButton toolBarButton2 = new ToolBarButton();
                    toolBarButton2.Name = "btnF5";
                    toolBarButton2.Text = "Excel HTKK";
                    toolBarButton2.ToolTip = (object)"F5";
                    toolBarButton2.ImagePath = "Images\\Export.png";
                    toolBarButton2.BorderBrush = (Brush)Brushes.Transparent;
                    toolBarButton2.Click += new RoutedEventHandler(StartUp.btHTKK_Click);
                    toolBar.Items.Insert(3, (object)toolBarButton2);
                    (toolBar.FindName("btnOption") as ToolBarButton).Text = "Sắp xếp";
                }
            }
            else
            {
                if (StartUp.dsReport.Tables.Count > 2)
                {
                    StartUp.dsReport.Tables.Remove("tbTong");
                    StartUp.dsReport.Tables.Remove("masothue");
                }
                StartUp.dsReport.Tables.Remove("tbDetail");
                DataTable table = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[0].Copy();
                table.TableName = "tbDetail";
                table.DefaultView.RowFilter = "thong_tu LIKE '%119%'";
                StartUp.oBrowse.frmBrw.oBrowse.DataSource = (IEnumerable)table.DefaultView;
                StartUp.dsReport.Tables.Add(table);
                StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].SummaryDefinitions.Clear();
                StartUp.oBrowse.UpdateSumaryFields();
            }
            if (!isFirstLoad)
                return;
            StartUp.oBrowse.frmBrw.LanguageID = "glthuebk2TT28Browse";
            StartUp.oBrowse.ShowDialog();
            StartUp._frmGLTHUEBK2A.Close();
        }

        private static void DataGrid_FieldLayoutInitialized(
          object sender,
          FieldLayoutInitializedEventArgs e)
        {
            XamDataGrid xamDataGrid = sender as XamDataGrid;
            string str = StartupBase.SasObj.GetOption("M_DC_THUE_CK").ToString();
            if (!(str == "2") && !(str == "3") && xamDataGrid.FieldLayouts[0].Fields.Any<Field>((Func<Field, bool>)(x => x.Name == "ten_vt")))
            {
                xamDataGrid.FieldLayouts[0].Fields["ten_vt"].Visibility = Visibility.Collapsed;
                xamDataGrid.FieldLayouts[0].Fields["ten_vt"].Width = new FieldLength?(new FieldLength(0.0));
            }
            if (str == "1" || str == "3" || !xamDataGrid.FieldLayouts[0].Fields.Any<Field>((Func<Field, bool>)(x => x.Name == "dia_chi")))
                return;
            xamDataGrid.FieldLayouts[0].Fields["dia_chi"].Visibility = Visibility.Collapsed;
            xamDataGrid.FieldLayouts[0].Fields["dia_chi"].Width = new FieldLength?(new FieldLength(0.0));
        }

        private static void oBrowse_F11(object sender, EventArgs e)
        {
            StartUp.SapXep();
        }

        private static void SapXep()
        {
            DataView dataSource = StartUp.oBrowse.frmBrw.oBrowse.DataSource as DataView;
            FrmGLTHueBK2AOrder frmGltHueBk2Aorder = new FrmGLTHueBK2AOrder();
            frmGltHueBk2Aorder.ShowDialog();
            if (!frmGltHueBk2Aorder.isOk)
                return;
            string str1 = "ma_nh";
            switch (frmGltHueBk2Aorder.txtOrder.Text)
            {
                case "1":
                    str1 += ",so_ct0";
                    break;
                case "2":
                    str1 += ",ngay_ct0,so_ct0";
                    break;
            }
            dataSource.Sort = str1;
            StartUp.dsReport.Tables["tbDetail"].DefaultView.Sort = str1;
            string str2 = "";
            int num1 = 1;
            for (int index = 0; index < dataSource.Count; ++index)
            {
                if (!string.IsNullOrEmpty(dataSource[index]["stt"].ToString().Trim()))
                {
                    if (!dataSource[index]["ma_nh"].ToString().Equals(str2))
                    {
                        num1 = 1;
                        str2 = dataSource[index]["ma_nh"].ToString();
                        dataSource[index]["stt"] = (object)num1.ToString();
                    }
                    else
                    {
                        ++num1;
                        dataSource[index]["stt"] = (object)num1.ToString();
                    }
                }
            }
            int num2 = 0;
            int result = -1;
            for (int index = 0; index < StartUp.dsReport.Tables["tbDetail"].DefaultView.Count; ++index)
            {
                if (int.TryParse(StartUp.dsReport.Tables["tbDetail"].DefaultView[index]["stt"].ToString(), out result))
                {
                    ++num2;
                    StartUp.dsReport.Tables["tbDetail"].DefaultView[index]["stt"] = (object)num2.ToString();
                }
                else
                    num2 = 0;
            }
        }

        private static void btHTKK_Click(object sender, RoutedEventArgs e)
        {
            StartUp.XuatExcelHTKK();
        }

        public static DataTable FilteData()
        {
            DataTable dataTable = new DataTable();
            dataTable.Columns.Add("stt", typeof(int));
            dataTable.Columns.Add("kh_mau_hd", typeof(string));
            dataTable.Columns.Add("so_seri", typeof(string));
            dataTable.Columns.Add("so_ct", typeof(string));
            dataTable.Columns.Add("ngay_lct", typeof(string));
            dataTable.Columns.Add("ten_kh", typeof(string));
            dataTable.Columns.Add("ma_so_thue", typeof(string));
            dataTable.Columns.Add("ten_vt", typeof(string));
            dataTable.Columns.Add("t_tien2", typeof(double));
            dataTable.Columns.Add("t_thue", typeof(double));
            dataTable.Columns.Add("ghi_chu", typeof(string));
            dataTable.Columns.Add("ma_nh", typeof(string));
            dataTable.Columns.Add("ten_nh", typeof(string));
            foreach (DataRow dataRow in StartUp.dsReport.Tables["tbDetail"].DefaultView.ToTable().Select("ct = 2"))
            {
                if (string.IsNullOrEmpty(dataRow["so_ct0"].ToString().Trim()))
                {
                    if (StartUp.dsReport.Tables["tbDetail"].Select("ma_nh = '" + dataRow["ma_nh"].ToString() + "' AND ISNULL(so_ct0,'''') NOT LIKE ''''").Length == 0)
                    {
                        DataRowCollection rows = dataTable.Rows;
                        object[] objArray1 = new object[13];
                        objArray1[0] = (object)1;
                        objArray1[4] = (object)"  /  /    ";
                        objArray1[8] = (object)0;
                        objArray1[9] = (object)0;
                        objArray1[11] = dataRow["ma_nh"];
                        objArray1[12] = dataRow["ten_nh"];
                        object[] objArray2 = objArray1;
                        rows.Add(objArray2);
                    }
                }
                else
                {
                    DateTime dateTime = (DateTime)dataRow["ngay_ct0"];
                    string str1 = dateTime.ToString("dd");
                    dateTime = (DateTime)dataRow["ngay_ct0"];
                    string str2 = dateTime.ToString("MM");
                    dateTime = (DateTime)dataRow["ngay_ct0"];
                    string str3 = dateTime.ToString("yyyy");
                    string str4 = string.Format("{0}/{1}/{2}", (object)str1, (object)str2, (object)str3);
                    dataTable.Rows.Add(dataRow["stt"], dataRow["kh_mau_hd"], dataRow["so_seri"], dataRow["so_ct0"], (object)str4, dataRow["ten_kh"], dataRow["ma_so_thue"], dataRow["ten_vt"], dataRow["t_tien2"], dataRow["t_thue"], dataRow["ghi_chu"], dataRow["ma_nh"], dataRow["ten_nh"]);
                }
            }
            return dataTable;
        }

        public static void XuatExcelHTKK()
        {
            SaveFileDialog saveFileDialog = new SaveFileDialog();
            saveFileDialog.Filter = "Excel 2003 (.xls)|*.xls";
            bool? nullable = saveFileDialog.ShowDialog();
            if ((!nullable.GetValueOrDefault() ? 0 : (nullable.HasValue ? 1 : 0)) == 0)
                return;
            string fileName1 = saveFileDialog.FileName;
            string fileName2 = AppDomain.CurrentDomain.BaseDirectory + "Excel-Mau\\Glthuebk2TT119.xls";
            StartupBase.SasObj.SynchroFile(".\\Excel-Mau", "Glthuebk2TT119.xls");
            Workbook workbook1 = new Workbook();
            Workbook workbook2 = Workbook.Load(fileName2);
            Worksheet worksheet = workbook2.Worksheets.ElementAt<Worksheet>(0);
            int index1 = 16;
            int num1;
            bool flag1 = (num1 = 0) != 0;
            bool flag2 = num1 != 0;
            bool flag3 = num1 != 0;
            bool flag4 = num1 != 0;
            bool flag5 = num1 != 0;
            DataTable dataTable1 = new DataTable();
            DataTable dataTable2 = StartUp.FilteData();
            Decimal num2 = new Decimal(0);
            Decimal num3 = new Decimal(0);
            worksheet.Columns[2].Hidden = true;
            worksheet.Columns[3].Hidden = true;
            worksheet.Columns[8].Hidden = true;
            foreach (DataRow row in (InternalDataCollectionBase)dataTable2.Rows)
            {
                if (row["ma_nh"].ToString().Trim() == "1")
                {
                    if (!flag5)
                    {
                        flag5 = true;
                        worksheet.Rows[index1].Cells[1].Value = (object)("1." + row["ten_nh"].ToString().Trim() + ":");
                        ++index1;
                    }
                    for (int index2 = 1; index2 < 12; ++index2)
                        worksheet.Rows[index1].Cells[index2].Value = row[index2 - 1];
                    num2 += Decimal.Parse(row["t_tien2"].ToString().Trim());
                    num3 += Decimal.Parse(row["t_thue"].ToString().Trim());
                }
                if (row["ma_nh"].ToString().Trim() == "2")
                {
                    if (!flag4)
                    {
                        worksheet.Rows[index1].Cells[1].Value = (object)"Tổng";
                        worksheet.Rows[index1].Cells[9].Value = (object)num2;
                        worksheet.Rows[index1].Cells[10].Value = (object)num3;
                        num2 = num3 = new Decimal(0);
                        ++index1;
                        flag4 = true;
                        worksheet.Rows[index1].Cells[1].Value = (object)("2." + row["ten_nh"].ToString().Trim() + ":");
                        ++index1;
                    }
                    for (int index2 = 1; index2 < 12; ++index2)
                        worksheet.Rows[index1].Cells[index2].Value = row[index2 - 1];
                    num2 += Decimal.Parse(row["t_tien2"].ToString().Trim());
                    num3 += Decimal.Parse(row["t_thue"].ToString().Trim());
                }
                if (row["ma_nh"].ToString().Trim() == "3")
                {
                    if (!flag3)
                    {
                        worksheet.Rows[index1].Cells[1].Value = (object)"Tổng";
                        worksheet.Rows[index1].Cells[9].Value = (object)num2;
                        worksheet.Rows[index1].Cells[10].Value = (object)num3;
                        num2 = num3 = new Decimal(0);
                        ++index1;
                        flag3 = true;
                        worksheet.Rows[index1].Cells[1].Value = (object)("3." + row["ten_nh"].ToString().Trim() + ":");
                        ++index1;
                    }
                    for (int index2 = 1; index2 < 12; ++index2)
                        worksheet.Rows[index1].Cells[index2].Value = row[index2 - 1];
                    num2 += Decimal.Parse(row["t_tien2"].ToString().Trim());
                    num3 += Decimal.Parse(row["t_thue"].ToString().Trim());
                }
                if (row["ma_nh"].ToString().Trim() == "4")
                {
                    if (!flag2)
                    {
                        worksheet.Rows[index1].Cells[1].Value = (object)"Tổng";
                        worksheet.Rows[index1].Cells[9].Value = (object)num2;
                        worksheet.Rows[index1].Cells[10].Value = (object)num3;
                        num2 = num3 = new Decimal(0);
                        ++index1;
                        flag2 = true;
                        worksheet.Rows[index1].Cells[1].Value = (object)("4." + row["ten_nh"].ToString().Trim() + ":");
                        ++index1;
                    }
                    for (int index2 = 1; index2 < 12; ++index2)
                        worksheet.Rows[index1].Cells[index2].Value = row[index2 - 1];
                    num2 += Decimal.Parse(row["t_tien2"].ToString().Trim());
                    num3 += Decimal.Parse(row["t_thue"].ToString().Trim());
                }
                if (row["ma_nh"].ToString().Trim() == "5")
                {
                    if (!flag1)
                    {
                        worksheet.Rows[index1].Cells[1].Value = (object)"Tổng";
                        worksheet.Rows[index1].Cells[9].Value = (object)num2;
                        worksheet.Rows[index1].Cells[10].Value = (object)num3;
                        num2 = num3 = new Decimal(0);
                        ++index1;
                        flag1 = true;
                        worksheet.Rows[index1].Cells[1].Value = (object)"5. Hàng hóa, dịch vụ không phải tổng hợp trên tờ khai 01/GTGT:";
                        worksheet.Rows[index1].Hidden = true;
                        ++index1;
                    }
                    worksheet.Rows[index1].Hidden = true;
                    for (int index2 = 1; index2 < 12; ++index2)
                        worksheet.Rows[index1].Cells[index2].Value = row[index2 - 1];
                    num2 += Decimal.Parse(row["t_tien2"].ToString().Trim());
                    num3 += Decimal.Parse(row["t_thue"].ToString().Trim());
                }
                ++index1;
            }
            worksheet.Rows[index1].Cells[1].Value = (object)"Tổng";
            worksheet.Rows[index1].Cells[9].Value = (object)num2;
            worksheet.Rows[index1].Cells[10].Value = (object)num3;
            if (((IEnumerable<DataRow>)dataTable2.Select("ma_nh = 5")).Count<DataRow>() == 0)
            {
                int index2 = index1 + 1;
                worksheet.Rows[index2].Cells[1].Value = (object)"5. Hàng hóa, dịch vụ không phải tổng hợp trên tờ khai 01/GTGT:";
                worksheet.Rows[index2].Hidden = true;
                int index3 = index2 + 1;
                worksheet.Rows[index3].Hidden = true;
                int index4 = index3 + 1;
                worksheet.Rows[index4].Cells[1].Value = (object)"Tổng";
                worksheet.Rows[index4].Cells[9].Value = (object)0;
                worksheet.Rows[index4].Cells[10].Value = (object)0;
                worksheet.Rows[index4].Hidden = true;
            }
            workbook2.Save(fileName1);
            if (File.Exists(fileName1))
                Process.Start(fileName1);
        }

        public static string GetTenNhom(DataRow dt_Row)
        {
            return dt_Row["ma_nh"].ToString().Trim();
        }

        private static void btnXuatXML_Click(object sender, RoutedEventArgs e)
        {
            StartUp.XuatXML();
        }

        private static void oBrowse_F4(object sender, EventArgs e)
        {
            StartUp.XuatXML();
        }

        private static void oBrowse_F5(object sender, EventArgs e)
        {
            StartUp.XuatExcelHTKK();
        }

        private static void XuatXML()
        {
            FrmGLTHUEBK2AF4 frmGlthuebK2Af4 = new FrmGLTHUEBK2AF4();
            frmGlthuebK2Af4.Title = StartUp.title;
            SysFunc.LoadIcon((Window)frmGlthuebK2Af4);
            frmGlthuebK2Af4.ShowDialog();
        }

        public static void oBrowse_Esc(object sender, EventArgs e)
        {
        }

        public static void oBrowse_F7(object sender, EventArgs e)
        {
            ReportManager reportManager = new ReportManager(StartupBase.SasObj, StartUp.commandInfo["rep_file"].ToString(), StartUp.kindStyleReport);
            DataTable dataTable = StartUp.dsReport.Tables[1].Copy();
            double num1 = 0.0;
            double num2 = 0.0;
            double num3 = 0.0;
            double num4 = 0.0;
            double num5 = 0.0;
            double num6 = 0.0;
            foreach (DataRow row in (InternalDataCollectionBase)dataTable.Rows)
            {
                if ((row["ma_thue"].ToString().Trim() == "00" || row["ma_thue"].ToString().Trim() == "05" || row["ma_thue"].ToString().Trim() == "10" || row["ma_thue"].ToString().Trim() == "08") && !string.IsNullOrEmpty(row["t_tien2"].ToString().Trim()))
                    num1 += double.Parse(row["t_tien2"].ToString().Trim());
                if ((row["ma_thue"].ToString().Trim() == "00" || row["ma_thue"].ToString().Trim() == "05" || row["ma_thue"].ToString().Trim() == "10" || row["ma_thue"].ToString().Trim() == "08") && !string.IsNullOrEmpty(row["t_tien2"].ToString().Trim()))
                    num2 += double.Parse(row["t_tien2"].ToString().Trim());
                if ((row["ma_thue"].ToString().Trim() == "00" || row["ma_thue"].ToString().Trim() == "05" || row["ma_thue"].ToString().Trim() == "10" || row["ma_thue"].ToString().Trim() == "08") && !string.IsNullOrEmpty(row["t_thue"].ToString().Trim()))
                    num3 += double.Parse(row["t_thue"].ToString().Trim());
                if ((row["ma_thue"].ToString().Trim() == "00" || row["ma_thue"].ToString().Trim() == "05" || (row["ma_thue"].ToString().Trim() == "10" || row["ma_thue"].ToString().Trim() == "KT" || row["ma_thue"].ToString().Trim() == "08")) && !string.IsNullOrEmpty(row["t_tien_nt2"].ToString().Trim()))
                    num4 += double.Parse(row["t_tien_nt2"].ToString().Trim());
                if ((row["ma_thue"].ToString().Trim() == "00" || row["ma_thue"].ToString().Trim() == "05" || row["ma_thue"].ToString().Trim() == "10" || row["ma_thue"].ToString().Trim() == "08") && !string.IsNullOrEmpty(row["t_tien_nt2"].ToString().Trim()))
                    num5 += double.Parse(row["t_tien_nt2"].ToString().Trim());
                if ((row["ma_thue"].ToString().Trim() == "00" || row["ma_thue"].ToString().Trim() == "05" || row["ma_thue"].ToString().Trim() == "10" || row["ma_thue"].ToString().Trim() == "08") && !string.IsNullOrEmpty(row["t_thue_nt"].ToString().Trim()))
                    num6 += double.Parse(row["t_thue_nt"].ToString().Trim());
            }
            if (StartUp.dsReport.Tables.Count == 4)
            {
                StartUp.dsReport.Tables.Remove("tbTong");
                StartUp.dsReport.Tables.Remove("masothue");
            }
            StartUp.dsReport.Tables.Add(new DataTable()
            {
                TableName = "tbtong",
                Columns = {
          {
            "tBanra",
            typeof (double)
          },
          {
            "tBanraGTGT",
            typeof (double)
          },
          {
            "tTienThue",
            typeof (double)
          },
          {
            "tBanra_nt",
            typeof (double)
          },
          {
            "tBanraGTGT_nt",
            typeof (double)
          },
          {
            "tTienThue_nt",
            typeof (double)
          }
        },
                Rows = {
          new object[6]
          {
            (object) num1,
            (object) num2,
            (object) num3,
            (object) num4,
            (object) num5,
            (object) num6
          }
        }
            });
            string str1 = StartUp.dsReport.Tables[0].Rows[0]["M_MA_THUE"].ToString();
            DataTable table = new DataTable();
            string str2 = str1.Replace("-", "").Replace(" ", "");
            table.TableName = "masothue";
            string[] strArray = new string[str2.Length];
            for (int index = 0; index < str2.Length; ++index)
            {
                table.Columns.Add("So" + index.ToString(), typeof(char));
                strArray[index] = str2[index].ToString();
            }
            table.Rows.Add((object[])strArray);
            StartUp.dsReport.Tables.Add(table);
            DataSet LocalDataSet = StartUp.dsReport.Copy();
            LocalDataSet.Tables["tbDetail"].DefaultView.Sort = StartUp.dsReport.Tables["tbDetail"].DefaultView.Sort;
            for (int index = 0; index < LocalDataSet.Tables["tbDetail"].Rows.Count; ++index)
            {
                if (LocalDataSet.Tables["tbDetail"].Rows[index]["ma_ct"].ToString().Trim().Equals(""))
                {
                    LocalDataSet.Tables["tbDetail"].Rows[index]["ten_kh"] = (object)"";
                    LocalDataSet.Tables["tbDetail"].Rows[index]["ten_kh2"] = (object)"";
                }
            }
            LocalDataSet.Tables["tbDetail"].DefaultView.RowFilter = "thong_tu LIKE '%119%' and ct = 2";
            reportManager.Preview(LocalDataSet);
        }

        public static void oBrowse_CTRL_R(object sender, EventArgs e)
        {
            StartUp.CallGridGLTHUEBK2A(false, StartUp._frmGLTHUEBK2A.txtTuNgay.Value, StartUp._frmGLTHUEBK2A.txtDenNgay.Value, int.Parse(StartUp._frmGLTHUEBK2A.cbNhom_ct.Value.ToString()), StartUp._frmGLTHUEBK2A.GetCondition(), StartUp.kindStyleReport);
        }

        public static string fieldShow(int kindReport)
        {
            string empty = string.Empty;
            switch (StartupBase.SasObj.GetOption("M_LAN").ToString().ToUpper())
            {
                case "V":
                    switch (kindReport)
                    {
                        case 0:
                            empty = StartUp.commandInfo["Vbrowse1"].ToString();
                            break;
                        case 1:
                            empty = StartUp.commandInfo["Vbrowse2"].ToString();
                            break;
                    }
                    break;
                default:
                    switch (kindReport)
                    {
                        case 0:
                            empty = StartUp.commandInfo["Ebrowse1"].ToString();
                            break;
                        case 1:
                            empty = StartUp.commandInfo["Ebrowse2"].ToString();
                            break;
                    }
                    break;
            }
            return empty;
        }
    }
}
