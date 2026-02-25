using Infragistics.Excel;
using Infragistics.Windows.DataPresenter;
using Microsoft.Win32;
using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Linq;
using System.Collections.Generic;
using System.Data;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Threading;

namespace TKTCNKD
{
    public partial class Gltctm15In : Form
    {
        private string rep_file = "TT40CNKD01";
        public DataSet DsPrint = new DataSet();
        private bool isdoubleclick = false;
        private static string lan = "V";
        public static readonly DependencyProperty Kieu_InProperty = DependencyProperty.Register(nameof(Kieu_In), typeof(string), typeof(Gltctm15In), (PropertyMetadata)new UIPropertyMetadata((object)"2", new PropertyChangedCallback(Gltctm15In.OnKieuInChanged)));
        public static readonly DependencyProperty Trang1Property = DependencyProperty.Register(nameof(Trang1), typeof(int), typeof(Gltctm15In), (PropertyMetadata)new UIPropertyMetadata((object)1));
        public static readonly DependencyProperty Trang2Property = DependencyProperty.Register(nameof(Trang2), typeof(int), typeof(Gltctm15In), (PropertyMetadata)new UIPropertyMetadata((object)1));
        public DataTable tbHeader;
        public DataTable tbColumn;

        public Gltctm15In()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.GridSearch.LocalSasObj = StartupBase.SasObj;
            this.GridSearch.ReportGroupName = this.rep_file = StartUp.drCommandInfo[nameof(rep_file)].ToString().Trim();
            this.Kieu_In = StartUp.Kieu_In;
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
            this.GridSearch.DSource = this.DsPrint;
            this.GridSearch.ReportPreviewMouseDoubleClick += new ControlFilterReport.MouseClick(this.GridSearch_ReportPreviewMouseDoubleClick);
            this.txtKieuIn.Text = this.Kieu_In;
            if (this.DsPrint.Tables.IndexOf("tbHeader") == -1)
            {
                this.tbHeader = new DataTable("tbHeader");
                this.tbHeader.Columns.Add("header1");
                this.tbHeader.Columns.Add("header2");
                this.tbHeader.Columns.Add("header3");
                this.tbHeader.Columns.Add("header4");
                this.tbHeader.Columns.Add("header5");
                this.tbHeader.Columns.Add("header6");
                this.tbHeader.Columns.Add("header7");
                this.tbHeader.Columns.Add("header8");
                this.tbHeader.Columns.Add("headerEN1");
                this.tbHeader.Columns.Add("headerEN2");
                this.tbHeader.Columns.Add("headerEN3");
                this.tbHeader.Columns.Add("headerEN4");
                this.tbHeader.Columns.Add("headerEN5");
                this.tbHeader.Columns.Add("headerEN6");
                this.tbHeader.Columns.Add("headerEN7");
                this.tbHeader.Columns.Add("headerEN8");
                this.DsPrint.Tables.Add(this.tbHeader);
            }
            if (this.DsPrint.Tables.IndexOf("tbColumn") != -1)
                return;
            this.tbColumn = new DataTable("tbColumn");
            this.tbColumn.Columns.Add("bold", typeof(int));
            this.tbColumn.Columns.Add("chi_tieu");
            this.tbColumn.Columns.Add("chi_tieu2");
            this.tbColumn.Columns.Add("Column1", typeof(Decimal));
            this.tbColumn.Columns.Add("Column2", typeof(Decimal));
            this.tbColumn.Columns.Add("Column3", typeof(Decimal));
            this.tbColumn.Columns.Add("Column4", typeof(Decimal));
            this.tbColumn.Columns.Add("Column5", typeof(Decimal));
            this.tbColumn.Columns.Add("Column6", typeof(Decimal));
            this.tbColumn.Columns.Add("Column7", typeof(Decimal));
            this.tbColumn.Columns.Add("Column8", typeof(Decimal));
            this.DsPrint.Tables.Add(this.tbColumn);
        }

        private void GridSearch_ReportPreviewMouseDoubleClick(object sender, MouseButtonEventArgs e)
        {
            if (this.isdoubleclick)
                return;
            this.isdoubleclick = true;
            this.btnxem_Click((object)null, (RoutedEventArgs)null);
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.isdoubleclick = false));
        }

        private void Form_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key != Key.Escape)
                return;
            this.Close();
        }

        private void btnthoat_Click(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        private void XemVONCSH(bool isPreview, string subreportname, string table_name)
        {
            DataTable dataTable1 = new DataTable("Dmtk");
            DataRow[] dataRowArray = this.DsPrint.Tables["Dmtk"].Select();
            if (dataRowArray.Length > 0)
                dataTable1 = ((IEnumerable<DataRow>)dataRowArray).CopyToDataTable<DataRow>();
            int count = dataTable1.Rows.Count;
            int num1 = count / 8;
            int num2 = count % 8;
            for (int index1 = 0; index1 < num1 + (num2 > 0 ? 1 : 0); ++index1)
            {
                string str1;
                string str2;
                string index2;
                if (8 * index1 < dataTable1.Rows.Count)
                {
                    str1 = dataTable1.Rows[8 * index1]["ten_tk"].ToString().Trim();
                    str2 = dataTable1.Rows[8 * index1]["ten_tk2"].ToString().Trim();
                    index2 = 8 * index1 != dataTable1.Rows.Count - 1 ? "A" + dataTable1.Rows[8 * index1]["tk"].ToString().Trim() : "T_A";
                }
                else
                {
                    str1 = "";
                    str2 = "";
                    index2 = (string)null;
                }
                string str3;
                string str4;
                string index3;
                if (8 * index1 + 1 < dataTable1.Rows.Count)
                {
                    str3 = dataTable1.Rows[8 * index1 + 1]["ten_tk"].ToString().Trim();
                    str4 = dataTable1.Rows[8 * index1 + 1]["ten_tk2"].ToString().Trim();
                    index3 = 8 * index1 + 1 != dataTable1.Rows.Count - 1 ? "A" + dataTable1.Rows[8 * index1 + 1]["tk"].ToString().Trim() : "T_A";
                }
                else
                {
                    str3 = "";
                    str4 = "";
                    index3 = (string)null;
                }
                string str5;
                string str6;
                string index4;
                if (8 * index1 + 2 < dataTable1.Rows.Count)
                {
                    str5 = dataTable1.Rows[8 * index1 + 2]["ten_tk"].ToString().Trim();
                    str6 = dataTable1.Rows[8 * index1 + 2]["ten_tk2"].ToString().Trim();
                    index4 = 8 * index1 + 2 != dataTable1.Rows.Count - 1 ? "A" + dataTable1.Rows[8 * index1 + 2]["tk"].ToString().Trim() : "T_A";
                }
                else
                {
                    str5 = "";
                    str6 = "";
                    index4 = (string)null;
                }
                string str7;
                string str8;
                string index5;
                if (8 * index1 + 3 < dataTable1.Rows.Count)
                {
                    str7 = dataTable1.Rows[8 * index1 + 3]["ten_tk"].ToString().Trim();
                    str8 = dataTable1.Rows[8 * index1 + 3]["ten_tk2"].ToString().Trim();
                    index5 = 8 * index1 + 3 != dataTable1.Rows.Count - 1 ? "A" + dataTable1.Rows[8 * index1 + 3]["tk"].ToString().Trim() : "T_A";
                }
                else
                {
                    str7 = "";
                    str8 = "";
                    index5 = (string)null;
                }
                string str9;
                string str10;
                string index6;
                if (8 * index1 + 4 < dataTable1.Rows.Count)
                {
                    str9 = dataTable1.Rows[8 * index1 + 4]["ten_tk"].ToString().Trim();
                    str10 = dataTable1.Rows[8 * index1 + 4]["ten_tk2"].ToString().Trim();
                    index6 = 8 * index1 + 4 != dataTable1.Rows.Count - 1 ? "A" + dataTable1.Rows[8 * index1 + 4]["tk"].ToString().Trim() : "T_A";
                }
                else
                {
                    str9 = "";
                    str10 = "";
                    index6 = (string)null;
                }
                string str11;
                string str12;
                string index7;
                if (8 * index1 + 5 < dataTable1.Rows.Count)
                {
                    str11 = dataTable1.Rows[8 * index1 + 5]["ten_tk"].ToString().Trim();
                    str12 = dataTable1.Rows[8 * index1 + 5]["ten_tk2"].ToString().Trim();
                    index7 = 8 * index1 + 5 != dataTable1.Rows.Count - 1 ? "A" + dataTable1.Rows[8 * index1 + 5]["tk"].ToString().Trim() : "T_A";
                }
                else
                {
                    str11 = "";
                    str12 = "";
                    index7 = (string)null;
                }
                string str13;
                string str14;
                string index8;
                if (8 * index1 + 6 < dataTable1.Rows.Count)
                {
                    str13 = dataTable1.Rows[8 * index1 + 6]["ten_tk"].ToString().Trim();
                    str14 = dataTable1.Rows[8 * index1 + 6]["ten_tk2"].ToString().Trim();
                    index8 = 8 * index1 + 6 != dataTable1.Rows.Count - 1 ? "A" + dataTable1.Rows[8 * index1 + 6]["tk"].ToString().Trim() : "T_A";
                }
                else
                {
                    str13 = "";
                    str14 = "";
                    index8 = (string)null;
                }
                string str15;
                string str16;
                string index9;
                if (8 * index1 + 7 < dataTable1.Rows.Count)
                {
                    str15 = dataTable1.Rows[8 * index1 + 7]["ten_tk"].ToString().Trim();
                    str16 = dataTable1.Rows[8 * index1 + 7]["ten_tk2"].ToString().Trim();
                    index9 = 8 * index1 + 7 != dataTable1.Rows.Count - 1 ? "A" + dataTable1.Rows[8 * index1 + 7]["tk"].ToString().Trim() : "T_A";
                }
                else
                {
                    str15 = "";
                    str16 = "";
                    index9 = (string)null;
                }
                this.DsPrint.Tables["tbHeader"].Clear();
                DataRow row1 = this.DsPrint.Tables["tbHeader"].NewRow();
                row1["header1"] = (object)str1.Trim();
                row1["header2"] = (object)str3.Trim();
                row1["header3"] = (object)str5.Trim();
                row1["header4"] = (object)str7.Trim();
                row1["header5"] = (object)str9.Trim();
                row1["header6"] = (object)str11.Trim();
                row1["header7"] = (object)str13.Trim();
                row1["header8"] = (object)str15.Trim();
                row1["headerEN1"] = (object)str2.Trim();
                row1["headerEN2"] = (object)str4.Trim();
                row1["headerEN3"] = (object)str6.Trim();
                row1["headerEN4"] = (object)str8.Trim();
                row1["headerEN5"] = (object)str10.Trim();
                row1["headerEN6"] = (object)str12.Trim();
                row1["headerEN7"] = (object)str14.Trim();
                row1["headerEN8"] = (object)str16.Trim();
                this.DsPrint.Tables["tbHeader"].Rows.Add(row1);
                this.DsPrint.Tables["tbColumn"].Clear();
                DataTable dataTable2 = new DataTable();
                if (index2 == null)
                    dataTable2 = this.DsPrint.Tables["VONCSH"].DefaultView.ToTable(true, "ma_so", "bold", "chi_tieu", "chi_tieu2").Copy();
                else if (index3 == null)
                    dataTable2 = this.DsPrint.Tables["VONCSH"].DefaultView.ToTable(true, "ma_so", "bold", "chi_tieu", "chi_tieu2", index2).Copy();
                else if (index4 == null)
                    dataTable2 = this.DsPrint.Tables["VONCSH"].DefaultView.ToTable(true, "ma_so", "bold", "chi_tieu", "chi_tieu2", index2, index3).Copy();
                else if (index5 == null)
                    dataTable2 = this.DsPrint.Tables["VONCSH"].DefaultView.ToTable(true, "ma_so", "bold", "chi_tieu", "chi_tieu2", index2, index3, index4).Copy();
                else if (index6 == null)
                    dataTable2 = this.DsPrint.Tables["VONCSH"].DefaultView.ToTable(true, "ma_so", "bold", "chi_tieu", "chi_tieu2", index2, index3, index4, index5).Copy();
                else if (index7 == null)
                    dataTable2 = this.DsPrint.Tables["VONCSH"].DefaultView.ToTable(true, "ma_so", "bold", "chi_tieu", "chi_tieu2", index2, index3, index4, index5, index6).Copy();
                else if (index8 == null)
                    dataTable2 = this.DsPrint.Tables["VONCSH"].DefaultView.ToTable(true, "ma_so", "bold", "chi_tieu", "chi_tieu2", index2, index3, index4, index5, index6, index7).Copy();
                else if (index9 == null)
                    dataTable2 = this.DsPrint.Tables["VONCSH"].DefaultView.ToTable(true, "ma_so", "bold", "chi_tieu", "chi_tieu2", index2, index3, index4, index5, index6, index8).Copy();
                foreach (DataRow row2 in (InternalDataCollectionBase)dataTable2.Rows)
                {
                    DataRow row3 = this.DsPrint.Tables["tbColumn"].NewRow();
                    row3["bold"] = row2["bold"];
                    row3["chi_tieu"] = row2["chi_tieu"];
                    row3["chi_tieu2"] = row2["chi_tieu2"];
                    if (index2 != null)
                        row3["Column1"] = row2[index2];
                    if (index3 != null)
                        row3["Column2"] = row2[index3];
                    if (index4 != null)
                        row3["Column3"] = row2[index4];
                    if (index5 != null)
                        row3["Column4"] = row2[index5];
                    if (index6 != null)
                        row3["Column5"] = row2[index6];
                    if (index7 != null)
                        row3["Column6"] = row2[index7];
                    if (index8 != null)
                        row3["Column7"] = row2[index8];
                    if (index9 != null)
                        row3["Column8"] = row2[index9];
                    this.DsPrint.Tables["tbColumn"].Rows.Add(row3);
                }
                if (isPreview)
                    this.GridSearch.V_Xem(false, subreportname, table_name, "ReportFooterBand");
                else
                    this.GridSearch.V_In((short)1, false, subreportname, table_name, "ReportFooterBand");
            }
        }

        private void Xem(bool isPreview, int tutrang, int dentrang)
        {
            StartUp.Kieu_In = this.Kieu_In;
            this.DsPrint.Tables["tblInfo"].Rows[0]["kieu_in"] = (object)this.Kieu_In;
            if (this.Kieu_In == "1")
            {
                string str1 = "";
                string str2 = "";
                for (int index = 0; index < StartUp.TT40CNKD01.Rows.Count; ++index)
                {
                    str1 = str1 + "|" + StartUp.TT40CNKD01.Rows[index]["report"].ToString().Trim();
                    str2 = str2 + "|" + StartUp.TT40CNKD01.Rows[index]["page"].ToString().Trim();
                }
                string subReports = str1.Substring(1) + "|TT40CNKD01Sign";
                string tableForSubreports = str2.Substring(1);
                if (isPreview)
                    this.GridSearch.V_Xem(false, subReports, tableForSubreports, "ReportFooterBand");
                else
                    this.GridSearch.V_In((short)1, false, subReports, tableForSubreports, "ReportFooterBand");
            }
            else
            {
                this.DsPrint.Tables["tblInfo"].Rows[0]["ngay_gio_in"] = (object)(DateTime.Now.ToShortDateString() + ", " + DateTime.Now.ToString("hh:mm:ss"));
                if (tutrang > dentrang)
                {
                    int num = tutrang;
                    tutrang = dentrang;
                    dentrang = num;
                }
                for (int index = tutrang; index <= dentrang; ++index)
                {
                    string str = "P" + index.ToString().PadLeft(2, '0');
                    DataRow[] dataRowArray = StartUp.TT40CNKD01.Select("page_order = '" + str + "'");
                    if (dataRowArray.Length == 1)
                    {
                        string subReports = dataRowArray[0]["report"].ToString().Trim();
                        string tableForSubreports = dataRowArray[0]["page"].ToString().Trim();
                        if (isPreview)
                            this.GridSearch.V_Xem(index + 1 != dentrang, subReports, tableForSubreports, "ReportFooterBand");
                        else
                            this.GridSearch.V_In((short)1, index + 1 != dentrang, subReports, tableForSubreports, "ReportFooterBand");
                    }
                }
            }
            this.Close();
        }

        private void btnxem_Click(object sender, RoutedEventArgs e)
        {
            if (!(this.GridSearch.XGReport.ActiveRecord is DataRecord activeRecord))
                return;
            Gltctm15In.lan = activeRecord.Cells["lan"].Value.ToString().Trim();
            Gltctm15In.lan = Gltctm15In.lan.Equals("Việt") ? "V" : "E";
            this.Xem(true, (int)this.txtTrang1.nValue, (int)this.txtTrang2.nValue);
        }

        private void btnin_Click(object sender, RoutedEventArgs e)
        {
            if (!(this.GridSearch.XGReport.ActiveRecord is DataRecord activeRecord))
                return;
            Gltctm15In.lan = activeRecord.Cells["lan"].Value.ToString().Trim();
            Gltctm15In.lan = Gltctm15In.lan.Equals("Việt") ? "V" : "E";
            this.Xem(false, (int)this.txtTrang1.nValue, (int)this.txtTrang2.nValue);
        }

        public string Kieu_In
        {
            get
            {
                return (string)this.GetValue(Gltctm15In.Kieu_InProperty);
            }
            set
            {
                this.SetValue(Gltctm15In.Kieu_InProperty, (object)value);
            }
        }

        private static void OnKieuInChanged(
          DependencyObject sender,
          DependencyPropertyChangedEventArgs e)
        {
        }

        private void txtKieuIn_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtKieuIn.Text.Trim().Length == 0)
                this.txtKieuIn.Text = "1";
            this.Kieu_In = this.txtKieuIn.Text.ToString();
        }

        public int Trang1
        {
            get
            {
                return (int)this.GetValue(Gltctm15In.Trang1Property);
            }
            set
            {
                this.SetValue(Gltctm15In.Trang1Property, (object)value);
            }
        }

        public int Trang2
        {
            get
            {
                return (int)this.GetValue(Gltctm15In.Trang2Property);
            }
            set
            {
                this.SetValue(Gltctm15In.Trang2Property, (object)value);
            }
        }

        private void txtKieuIn_TextChanged(object sender, TextChangedEventArgs e)
        {
            this.txtTrang1.IsEnabled = this.txtKieuIn.Text.Trim() == "2";
            this.txtTrang2.IsEnabled = this.txtKieuIn.Text.Trim() == "2";
        }

        private void txtTrang2_GotFocus(object sender, RoutedEventArgs e)
        {
            this.txtTrang2.SelectAll();
        }

        private void txtTrang1_GotFocus(object sender, RoutedEventArgs e)
        {
            this.txtTrang1.SelectAll();
        }

        private void btnExportExcel_Click(object sender, RoutedEventArgs e)
        {
            //Gltctm15In.Export(this.GridSearch.XGReport.ActiveRecord as DataRecord, (int)this.txtTrang1.nValue, (int)this.txtTrang2.nValue);
            Gltctm15In.Export(this.GridSearch.XGReport.ActiveRecord as DataRecord, 1, 3);
        }

        public static void Export(DataRecord record, int trang1, int trang2)
        {
            try
            {
                DataSet dataSet = Gltctm15In.FilteData(trang1, trang2);
                Gltctm15In.lan = "Việt";
                if (record != null)
                    Gltctm15In.lan = record.Cells["lan"].Value.ToString().Trim();
                Gltctm15In.lan = Gltctm15In.lan.Equals("Việt") ? "V" : "E";
                SaveFileDialog saveFileDialog = new SaveFileDialog();
                saveFileDialog.DefaultExt = ".txt";
                saveFileDialog.Filter = "Excel files (*.xls)|*.xls";
                saveFileDialog.Title = "Export Excel File To";
                saveFileDialog.FileName = string.Format("Tờ khai thuế (TT40)({0})", (object)DateTime.Now.ToShortDateString());
                bool? nullable = saveFileDialog.ShowDialog();
                if ((!nullable.GetValueOrDefault() ? 0 : (nullable.HasValue ? 1 : 0)) != 0)
                {
                    string fileName = saveFileDialog.FileName;
                    if (string.IsNullOrEmpty(fileName))
                        return;
                    Workbook workbook = new Workbook();
                    for (int index1 = trang1; index1 <= trang2; ++index1)
                    {
                        string name = string.Format("P{0:00}", (object)index1);
                        Worksheet worksheet = workbook.Worksheets.Add(name);
                        int index2 = 0;
                        for (int index3 = 0; index3 < StartUp.dgw[index1 - 1].Length; ++index3)
                        {
                            XamDataGrid xamDataGrid = StartUp.dgw[index1 - 1][index3];
                            for (int index4 = 0; index4 < xamDataGrid.FieldLayouts[0].Fields.Count; ++index4)
                            {
                                object width = (object)xamDataGrid.FieldLayouts[0].Fields[index4].Width;
                                int num = width == null ? 4550 : int.Parse(width.ToString()) * 40;
                                string str = xamDataGrid.FieldLayouts[0].Fields[index4].Name.ToString();
                                worksheet.Rows[index2].Cells[index4].CellFormat.WrapText = ExcelDefaultableBoolean.True;
                                worksheet.Rows[index2].Cells[index4].CellFormat.Alignment = HorizontalCellAlignment.Center;
                                worksheet.Rows[index2].Cells[index4].CellFormat.Font.Bold = ExcelDefaultableBoolean.True;
                                
                                worksheet.Rows[index2].Cells[index4].CellFormat.FillPatternForegroundColor = System.Drawing.Color.FromArgb(224, 242, 224);
                                worksheet.Rows[index2].Cells[index4].Value = xamDataGrid.FieldLayouts[0].Fields[index4].Label;
                                
                                if (num > worksheet.Columns[index4].Width)
                                    worksheet.Columns[index4].Width = num;
                                if (str.Equals("bac_ct") || str.Equals("stt") || (str.Equals("ma_so") || str.Equals("bold")) || str.Equals("kind") || str.Equals("ma_so0"))
                                    worksheet.Columns[index4].Hidden = true;
                                if (str.Equals("chi_tieu"))
                                    worksheet.Columns[index4].Hidden = Gltctm15In.lan.Equals("E");
                                if (str.Equals("chi_tieu2"))
                                    worksheet.Columns[index4].Hidden = Gltctm15In.lan.Equals("V");
                            }
                            ++index2;
                            DataTable table = dataSet.Tables[name + string.Format("_{0:00}", (object)index3)];
                            foreach (DataRow row in (InternalDataCollectionBase)table.Rows)
                            {
                                if (row["ket_xuat"].ToString().Equals("1"))
                                {
                                    for (int index4 = 0; index4 < table.Columns.Count; ++index4)
                                    {
                                        object tag = xamDataGrid.FieldLayouts[0].Fields[index4].Tag;
                                        if (tag != null)
                                            worksheet.Rows[index2].Cells[index4].CellFormat.FormatString = Gltctm15In.GetFormatString(tag);
                                        worksheet.Rows[index2].Cells[index4].Value = row[index4];
                                        worksheet.Rows[index2].Cells[index4].CellFormat.WrapText = ExcelDefaultableBoolean.True;
                                        if (row["bold"].ToString().Trim() == "1")
                                            worksheet.Rows[index2].Cells[index4].CellFormat.Font.Bold = ExcelDefaultableBoolean.True;
                                    }
                                    ++index2;
                                }
                            }
                            worksheet.DisplayOptions.PanesAreFrozen = true;
                            if (index1 != 1 && index1 != 2 && index1 != 8)
                            {
                                worksheet.DisplayOptions.FrozenPaneSettings.FrozenRows = 1;
                                worksheet.DisplayOptions.FrozenPaneSettings.FrozenColumns = 4;
                            }
                        }
                    }
                    workbook.WindowOptions.SelectedWorksheet = workbook.Worksheets.ElementAt<Worksheet>(0);
                    workbook.Save(fileName);
                    Process.Start(fileName);
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        public static string GetDataType(object id)
        {
            if (id == null)
                return "";
            switch (id.ToString())
            {
                case "M_IP_SL":
                    return "NUM";
                case "M_IP_TIEN":
                    return "NUM";
                case "M_IP_TIEN_NT":
                    return "NUM";
                default:
                    return "";
            }
        }

        public static string GetFormatString(object tag)
        {
            if (tag == null)
                return "";
            switch (tag.ToString())
            {
                case "M_IP_SL":
                    return StartUp.sIp_sl;
                case "M_IP_TIEN":
                    return "#,#;(#,#);0";
                case "M_IP_TIEN_NT":
                    return StartUp.sIp_tien_nt;
                default:
                    return "";
            }
        }

        public static DataSet FilteData(int trang1, int trang2)
        {
            DataSet dataSet = new DataSet();
            for (int index1 = trang1; index1 <= trang2; ++index1)
            {
                for (int index2 = 0; index2 < StartUp.dgw[index1 - 1].Length; ++index2)
                {
                    XamDataGrid xamDataGrid = StartUp.dgw[index1 - 1][index2];
                    DataTable table = new DataTable();
                    table.TableName = string.Format("P{0:00}", (object)index1) + string.Format("_{0:00}", (object)index2);
                    for (int index3 = 1; index3 < xamDataGrid.FieldLayouts[0].Fields.Count + 1; ++index3)
                    {
                        DataColumn column = new DataColumn();
                        column.ColumnName = xamDataGrid.FieldLayouts[0].Fields[index3 - 1].Name;
                        if (!table.Columns.Contains(column.ColumnName))
                        {
                            column.DataType = !(Gltctm15In.GetDataType(xamDataGrid.FieldLayouts[0].Fields[index3 - 1].Tag) == "NUM") ? typeof(string) : typeof(double);
                            column.Caption = xamDataGrid.FieldLayouts[0].Fields[index3 - 1].Label.ToString();
                            table.Columns.Add(column);
                        }
                    }
                    //if (index1 == 1)
                    //{
                    //    DataRow row1 = table.NewRow();
                    //    row1["bold"] = (object)0;
                    //    row1["ket_xuat"] = (object)1;
                    //    if (StartupBase.SasObj.GetRegInfo() != null)
                    //    {
                    //        row1["chi_tieu"] = (object)StartupBase.SasObj.GetRegInfo().Rows[0]["content"].ToString();
                    //        row1["chi_tieu2"] = (object)StartupBase.SasObj.GetRegInfo().Rows[2]["content"].ToString();
                    //    }
                    //    table.Rows.Add(row1);
                    //    DataRow row2 = table.NewRow();
                    //    row2["bold"] = (object)0;
                    //    row2["ket_xuat"] = (object)1;
                    //    if (StartupBase.SasObj.GetRegInfo() != null)
                    //    {
                    //        row2["chi_tieu"] = (object)StartupBase.SasObj.GetRegInfo().Rows[4]["content"].ToString();
                    //        row2["chi_tieu2"] = (object)StartupBase.SasObj.GetRegInfo().Rows[6]["content"].ToString();
                    //    }
                    //    table.Rows.Add(row2);
                    //    DataRow row3 = table.NewRow();
                    //    row3["ket_xuat"] = (object)1;
                    //    table.Rows.Add(row3);
                    //    DataRow row4 = table.NewRow();
                    //    row4["stt"] = (object)10000;
                    //    row4["ket_xuat"] = (object)1;
                    //    row4["bold"] = (object)1;
                    //    row4["chi_tieu"] = (object)"BẢN THUYẾT MINH BÁO CÁO TÀI CHÍNH";
                    //    row4["chi_tieu2"] = (object)"INTERPRETATION OF FINANCIAL STATEMENT";
                    //    table.Rows.Add(row4);
                    //    DataRow row5 = table.NewRow();
                    //    row5["ket_xuat"] = (object)1;
                    //    table.Rows.Add(row5);
                    //    DataRow row6 = table.NewRow();
                    //    row6["stt"] = (object)10001;
                    //    row6["bold"] = (object)0;
                    //    row6["ket_xuat"] = (object)1;
                    //    row6["chi_tieu"] = (object)("KỲ TRƯỚC TỪ NGÀY: " + StartUp._ngay_ct1.ToShortDateString() + " ĐẾN NGÀY: " + StartUp._ngay_ct2.ToShortDateString());
                    //    row6["chi_tieu2"] = (object)("PREVIOUS PERIOD FROM: " + StartUp._ngay_ct1.ToShortDateString() + " TO: " + StartUp._ngay_ct2.ToShortDateString());
                    //    table.Rows.Add(row6);
                    //    DataRow row7 = table.NewRow();
                    //    row7["stt"] = (object)10001;
                    //    row7["ket_xuat"] = (object)1;
                    //    row7["bold"] = (object)0;
                    //    row7["chi_tieu"] = (object)("KỲ NÀY TỪ NGÀY: " + StartUp._ngay_ct1.ToShortDateString() + " ĐẾN NGÀY: " + StartUp._ngay_ct2.ToShortDateString());
                    //    row7["chi_tieu2"] = (object)("CURRENT PERIOD FROM: " + StartUp._ngay_ct1.ToShortDateString() + " TO: " + StartUp._ngay_ct2.ToShortDateString());
                    //    table.Rows.Add(row7);
                    //    DataRow row8 = table.NewRow();
                    //    row8["ket_xuat"] = (object)1;
                    //    table.Rows.Add(row8);
                    //}
                    foreach (DataRecord filteredInDataRecord in xamDataGrid.RecordManager.GetFilteredInDataRecords())
                    {
                        DataRowView dataItem = filteredInDataRecord.DataItem as DataRowView;
                        DataRow row1 = table.NewRow();
                        for (int index3 = 0; index3 < table.Columns.Count; ++index3)
                            row1[table.Columns[index3].ColumnName] = filteredInDataRecord.Cells[index3].Value;
                        table.Rows.Add(row1);
                        if (dataItem["noi_dung"].ToString().Trim() != "")
                        {
                            DataRow row2 = table.NewRow();
                            row2["chi_tieu"] = dataItem["noi_dung"];
                            row2["ket_xuat"] = (object)1;
                            table.Rows.Add(row2);
                        }
                    }
                    dataSet.Tables.Add(table);
                }
            }
            return dataSet;
        }
        private void BtnExport_Click(object sender, RoutedEventArgs e)
        {
            IntPtr handle = new WindowInteropHelper((Window)this).Handle;
            this.GridSearch.V_XuatPdf(string.Empty, handle);
        }
    }
}
