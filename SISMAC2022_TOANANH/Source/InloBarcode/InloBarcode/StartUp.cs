using Infragistics.Windows.DataPresenter;
using SasControls;
using SasDefine;
using SasLib;
using SasFormReport;
using System;
using System.Collections;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using SasFormBrowes;
using System.Linq;
using iTextSharp.text.pdf;
using iTextSharp.text;
using System.IO;

namespace InloBarcode
{
    public class StartUp : StartupBase
    {
        public static DataTable dt = new DataTable();
        public static string titleWindow = string.Empty;
        public static int M_User_Id = 0;
        public static string M_User_Name = "";
        public static bool firstLoad = true;
        public static FormBrowse1 oBrowse;
        public static SqlCommand cmd;
        private static DataRow CommandInfo;

        public override void Run()
        {
            if (StartUp.firstLoad)
            {
                StartupBase.Namespace = "InloBarcode";
                StartUp.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
                StartUp.titleWindow = StartupBase.M_LAN.Equals("V") ? SysFunc.Cat_Dau(StartUp.CommandInfo["bar"].ToString()) : SysFunc.Cat_Dau(StartUp.CommandInfo["bar2"].ToString());                
                StartUp.M_User_Id = (int)Convert.ToInt16(StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString());
                StartUp.M_User_Name = StartupBase.SasObj.UserInfo.Rows[0]["user_name"].ToString();
                StartUp.cmd = new SqlCommand("select CAST(0 AS BIT) as tag,CAST(2 AS INT) sl_tem, * FROM v_dmlo");
                StartUp.dt = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[0];                
                
                StartUp.oBrowse = new FormBrowse1(StartupBase.SasObj, StartUp.dt.DefaultView, this.GetTableShow());
                StartUp.oBrowse.frmBrw.Title = StartUp.titleWindow;
                ToolBar name = StartUp.oBrowse.frmBrw.ToolBar.FindName("tbList") as ToolBar;
                ToolBarButton toolBarButton1 = new ToolBarButton();
                toolBarButton1.Text = StartupBase.M_LAN.Equals("V") ? "Làm tươi" : "Refresh";
                toolBarButton1.Name = "btnRefresh";
                toolBarButton1.ImagePath = "Images\\Refresh.png";
                toolBarButton1.BorderBrush = (Brush)null;
                toolBarButton1.ToolTip = (object)"Ctr+R";
                toolBarButton1.Click += new RoutedEventHandler(this.btnRefresh_Click);
                name?.Items.Add((object)toolBarButton1);
                ToolBarButton toolBarButton2 = new ToolBarButton();
                toolBarButton2.Text = StartupBase.M_LAN.Equals("V") ? "In" : "Print";
                toolBarButton2.Name = "btnPrint";
                toolBarButton2.ImagePath = "Images\\Printer.png";
                toolBarButton2.BorderBrush = (Brush)null;
                toolBarButton2.ToolTip = (object)"F7, Ctr + P";
                toolBarButton2.Click += new RoutedEventHandler(this.btnPrint_Click);
                name?.Items.Add((object)toolBarButton2);
                (name.Items[5] as ToolBarButton).Visibility = Visibility.Collapsed;
                StartUp.oBrowse.Esc += new FormBrowse1.GridKeyUp_Esc(this.oBrowse_Esc);
                StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].SortedFields.Add(new FieldSortDescription("ma_vt", ListSortDirection.Ascending, false));
                StartUp.oBrowse.ObrowseView.Sort = "ma_vt";
                StartUp.oBrowse.frmBrw.PreviewKeyDown += new KeyEventHandler(this.frmBrw_PreviewKeyDown);
                StartUp.oBrowse.frmBrw.LanguageID = "InloBarcodeBrowse";
                StartUp.oBrowse.ShowDialog();
                if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                    return;
                Application.Current.Shutdown();
            }
            else
            {
               
                StartUp.dt = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[0];
                StartUp.oBrowse.frmBrw.oBrowse.DataSource = StartUp.dt.DefaultView;
                if (StartUp.oBrowse.ObrowseView.ToTable().Rows.Count > 0)
                {
                    StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord = (Record)StartUp.oBrowse.frmBrw.oBrowse.RecordManager.GetFilteredInDataRecords().FirstOrDefault<DataRecord>();
                    StartUp.oBrowse.DataGrid.ActiveCell = StartUp.oBrowse.ActiveRecord.Cells["tag"];
                }
            }
        }

        private void btnRefresh_Click(object sender, RoutedEventArgs e)
        {
            StartUp.firstLoad = false;
            this.Run();
        }

        private void btnPrint_Click(object sender, RoutedEventArgs e)
        {
            StartUp.oBrowse.DataGrid.ExecuteCommand(DataPresenterCommands.EndEditModeAndAcceptChanges);
            //if (StartUp.oBrowse.ActiveRecord != null)
            //{
            //    if (StartUp.oBrowse.DataGrid.ActiveCell != null && StartUp.oBrowse.DataGrid.ActiveCell.IsInEditMode)
            //        StartUp.oBrowse.DataGrid.ActiveCell.EndEditMode();
            //    StartUp.oBrowse.ActiveRecord.Update();
            //}
            DataView defaultView = (StartUp.oBrowse.DataGrid.DataSource as DataView).ToTable().DefaultView;
            defaultView.RowFilter = "tag = 1";
            if (defaultView.Count == 0)
            {
                int num = (int)MessageBox.Show("Vui lòng chọn vật tư để in barcode!");
            }
            else
            {
                DataTable dataTable =new DataTable();
                dataTable.TableName = "Table";
                dataTable.Columns.Add("part_no", typeof(String));
                dataTable.Columns.Add("ma_lo", typeof(String));
                dataTable.Columns.Add("ma_vt", typeof(String));
                dataTable.Columns.Add("ten_vt", typeof(String));
                dataTable.Columns.Add("ten_vt2", typeof(String));
                dataTable.Columns.Add("img_barcode", typeof(byte[]));
                foreach (DataRow row in defaultView.ToTable().Rows)
                {
                   
                    int count = Convert.ToInt32(row["sl_tem"].ToString());
                    byte[] byteImg = CreateImgaeBarcode(row["part_no"].ToString().Trim());
                    for (int i = 0;i<count;i++)
                    {
                        DataRow newRow = dataTable.NewRow();
                        newRow["part_no"] = row["part_no"].ToString().Trim();
                        newRow["ma_lo"] = row["ma_lo"].ToString().Trim();
                        newRow["ma_vt"] = row["ma_vt"].ToString().Trim();
                        newRow["ten_vt"] = row["ten_vt"].ToString().Trim();
                        newRow["ten_vt2"] = row["ten_vt2"].ToString().Trim();
                        newRow["img_barcode"] = (byte[])byteImg;
                        dataTable.Rows.Add(newRow);
                    }    
                }
                DataSet LocalDataSet = new DataSet();
                LocalDataSet.Tables.Add(dataTable);

                new ReportManager(StartupBase.SasObj, StartUp.CommandInfo["rep_file"].ToString()).Preview(LocalDataSet);

                //foreach (DataRow row in StartUp.dt.Rows)
                //{
                //    row["tag"] = 0;
                //    row["sl_tem"] = 2;
                //}
                for (int index = 0; index < StartUp.oBrowse.DataGrid.Records.Count; ++index)
                {
                    (StartUp.oBrowse.DataGrid.Records[index] as DataRecord).Cells["tag"].Value = false;
                    (StartUp.oBrowse.DataGrid.Records[index] as DataRecord).Cells["sl_tem"].Value = 2;
                }
                StartUp.oBrowse.DataGrid.ExecuteCommand(DataPresenterCommands.EndEditModeAndAcceptChanges);
            }
        }

        private void frmBrw_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (Keyboard.Modifiers == ModifierKeys.None)
            {
                switch (e.Key)
                {
                    case Key.Space:
                        e.Handled = true;
                        this.SelectEntry();
                        break;
                    case Key.F7:
                        this.btnPrint_Click(sender, (RoutedEventArgs)e);
                        break;
                }
            }
            if (Keyboard.Modifiers != ModifierKeys.Control)
                return;
            switch (e.Key)
            {
                case Key.A:
                    this.SelectAll(true);
                    break;
                case Key.P:
                    this.btnPrint_Click(sender, (RoutedEventArgs)e);
                    break;
                case Key.R:
                    this.btnRefresh_Click(sender, (RoutedEventArgs)e);
                    break;
                case Key.U:
                    this.SelectAll(false);
                    break;
            }
        }

        private void SelectEntry()
        {
            DataRecord activeRecord = StartUp.oBrowse.DataGrid.ActiveRecord as DataRecord;
            if (activeRecord == null || activeRecord.RecordType != RecordType.DataRecord)
                return;
            if (StartUp.oBrowse.DataGrid.ActiveCell != null)
                StartUp.oBrowse.DataGrid.ActiveCell = (Cell)null;
            Cell cell = activeRecord.Cells["tag"];
            if (cell.Value == null || cell.Value is DBNull)
                cell.Value = (object)false;
            else
                cell.Value = (object)!(bool)cell.Value;
        }

        private void SelectAll(bool tag)
        {
            if (StartUp.oBrowse.DataGrid.ActiveCell != null)
                StartUp.oBrowse.DataGrid.ActiveCell = (Cell)null;
            for (int index = 0; index < StartUp.oBrowse.DataGrid.Records.Count; ++index)
                (StartUp.oBrowse.DataGrid.Records[index] as DataRecord).Cells[nameof(tag)].Value = (object)tag;
        }

        private void oBrowse_Esc(object sender, EventArgs e)
        {
            StartUp.oBrowse.frmBrw.Close();
        }

        private string GetTableShow()
        {
            string empty = string.Empty;
            switch (StartupBase.SasObj.GetOption("M_LAN").ToString().ToUpper())
            {
                case "V":
                    empty = StartUp.CommandInfo["Vbrowse1"].ToString();
                    break;
                default:
                    empty = StartUp.CommandInfo["Ebrowse1"].ToString();
                    break;
            }
            return empty;
        }

        private byte[] CreateImgaeBarcode(string part_no)
        {
            byte[] result = null;
            try
            {
                Barcode128 barcode128 = new Barcode128();
                barcode128.ChecksumText = true;
                barcode128.TextAlignment = Element.ALIGN_CENTER;
                barcode128.CodeType = Barcode128.CODE128;
                barcode128.Code = part_no.ToString().Trim().ToUpper();
                System.Drawing.Bitmap bm = new System.Drawing.Bitmap(barcode128.CreateDrawingImage(System.Drawing.Color.Black, System.Drawing.Color.White));
                result = ImageToByte(bm);
            }
            catch(Exception ex)
            {
                SasErrorLib.ErrorLog.CatchMessage(ex);
            }
            return result;

        }
        private byte[] ImageToByte(System.Drawing.Image img)
        {
            using (var stream = new MemoryStream())
            {
                img.Save(stream, System.Drawing.Imaging.ImageFormat.Png);
                return stream.ToArray();
            }
        }
    }
}
