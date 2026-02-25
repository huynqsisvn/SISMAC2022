using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
using Infragistics.Windows.Editors;
using SasControls;
using SasErrorLib;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Collections;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Globalization;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Threading;

namespace Glthuetk1TT80
{
    public partial class Glthuetk1nALoc : FormFilter
    {
        private bool bResult = false;
        private SasFormBrowes.FormBrowse oBrowse;
        private static object[] arraySeletedCells;

        public Glthuetk1nALoc()
        {
            this.InitializeComponent();
        }

        public string AdvanceFilter
        {
            get
            {
                this.GridSearch._GenerateSQLString();
                return this.GridSearch.arrStrFilter[0];
            }
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if (!this.CheckValid())
                return;
            int nValue1 = (int)this.txtPeriod1.nValue;
            int nValue2 = (int)this.txtPeriod2.nValue;
            //  StartUp.nLanbosung = (int)this.txtLanBosung.nValue;
            if (Convert.ToBoolean(StartUp.dtFilter.Rows[0]["loaitkthang"]))
                StartUp.dtFilter.Rows[0]["ky2"] = StartUp.dtFilter.Rows[0]["ky1"];
            StartUp.dtFilter.Rows[0]["kyKKhai"] = (StartUp.dtFilter.Rows[0]["ky1"] + "/" + StartUp.dtFilter.Rows[0]["nam1"]);
            StartUp.dtFilter.Rows[0]["KKhaiTungay"] = new DateTime(Convert.ToInt32(StartUp.dtFilter.Rows[0]["nam1"]), Convert.ToInt32(StartUp.dtFilter.Rows[0]["ky1"]), 1);
            StartUp.dtFilter.Rows[0]["KKhaiDenngay"] = new DateTime(Convert.ToInt32(StartUp.dtFilter.Rows[0]["nam2"]), Convert.ToInt32(StartUp.dtFilter.Rows[0]["ky2"]), Getlastdayofmonth(Convert.ToInt32(StartUp.dtFilter.Rows[0]["nam2"]), Convert.ToInt32(StartUp.dtFilter.Rows[0]["ky2"])));
            this.BindingSasObj.SetSysvar("M_THANG1", (object)nValue1);
            this.BindingSasObj.SetSysvar("M_THANG2", (object)nValue2);
            this.bResult = true;
            this.Hide();
        }
        static int Getlastdayofmonth(int nam, int thang)
        {
            int cday = DateTime.DaysInMonth(nam, thang);
            DateTime curday = new DateTime(nam, thang, cday);
            return curday.Day;
        }
        private bool CheckValid()
        {
            bool flag = true;
            NgayTC.GetYearOfDate(StartUp.M_ngay_ct0);
            NgayTC.GetPeriodOfDate(StartUp.M_ngay_ct0);
            int int16_1 = (int)Convert.ToInt16(this.txtYear2.Value);
            int int16_2 = (int)Convert.ToInt16(this.txtPeriod1.Value);
            if (int16_2 == 0 && flag)
            {
                int num = (int)ExMessageBox.Show(3125, this.BindingSasObj, "Kỳ từ 1 đến 12!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.txtPeriod1.Focus();
            }
            int int16_3 = (int)Convert.ToInt16(this.txtYear2.Value);
            int int16_4 = (int)Convert.ToInt16(this.txtPeriod2.Value);
            if (int16_4 == 0 && flag)
            {
                int num = (int)ExMessageBox.Show(3140, this.BindingSasObj, "Kỳ từ 1 đến 12!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                flag = false;
                this.txtPeriod2.Focus();
            }
           
            if (!(this.txtMaDVCS.Text != "") || this.txtMaDVCS.CheckLostFocus())
                return flag;
            int num1 = (int)ExMessageBox.Show(5610, StartupBase.SasObj, "Mã ĐVCS không hợp lệ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            this.txtMaDVCS.Focus();
            return false;
        }

        public bool ShowDialog()
        {
            base.ShowDialog();
            return this.bResult;
        }

        private void FrmGlthuetk1nALoc_Loaded(object sender, RoutedEventArgs e)
        {
            this.GridSearch.SasObj = this.BindingSasObj;
            this.GridSearch.filterID = "Glthuetk1TT80";
            this.GridSearch.tableList = "ct00";
            this.txtPeriod1_LostFocus((object)null, (RoutedEventArgs)null);
            this.txtPeriod2_LostFocus((object)null, (RoutedEventArgs)null);
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.txtYear2.Focus()));

            DataTable dataContext = this.DataContext as DataTable;
            dataContext.Rows[0]["loaitkthang"] = (object)true;
            dataContext.Rows[0]["ky2"] = dataContext.Rows[0]["ky1"] = DateTime.Now.Month;
        }

        protected override bool IsEnterToPassObject(object sender)
        {
            return sender is XamComboEditor || base.IsEnterToPassObject(sender);
        }

        private void txt_GotFocus(object sender, RoutedEventArgs e)
        {
            (sender as NumericTextBox).SelectAll();
        }

        private void FrmGlthuetk1nALoc_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (Keyboard.Modifiers != ModifierKeys.None || e.Key != Key.F3)
                return;
            this.EditTemplate();
        }

        private DataTable GetTemplate()
        {
            SqlCommand sqlcmd = new SqlCommand("select mau_bc, form, stt, ma_so0, ma_so, loai_ct, cach_tinh0, cach_tinh, chi_tieu, chi_tieu2, type, dbf, ma_thue, thue_suat, tk_no, tk_co, ds, thue, ds_nt, thue_nt, in_ck, bold, ids, iscal, auto, ma_so01, ma_so02, ma_ms from v_Glthuetk1TT80 order by stt");
            DataSet dataSet = StartupBase.SasObj.ExcuteReader(sqlcmd);
            if (dataSet != null && dataSet.Tables.Count != 0)
                return dataSet.Tables[0];
            if (!Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                Application.Current.Shutdown(0);
            return (DataTable)null;
        }

        private void EditTemplate()
        {
            DataTable template = this.GetTemplate();
            if (template == null)
                return;
            string templateFields = StartUp.TemplateFields;
            StartUp.Verify(template, templateFields);
            this.oBrowse = new SasFormBrowes.FormBrowse(StartupBase.SasObj, template.DefaultView, templateFields);
            this.oBrowse.DataGrid.FieldLayoutInitialized += new EventHandler<FieldLayoutInitializedEventArgs>(this.DataGrid_FieldLayoutInitialized);
            this.oBrowse.DataGrid.RecordActivated += new EventHandler<RecordActivatedEventArgs>(this.DataGrid_RecordActivated);
            this.oBrowse.DataGrid.RecordDeactivating += new EventHandler<RecordDeactivatingEventArgs>(this.DataGrid_RecordDeactivating);
            this.oBrowse.AllowModifyVoucher = false;
            this.oBrowse.CTRL_R += new SasFormBrowes.FormBrowse.GridKeyUp_CTRL_R(this.oBrowse_CTRL_R);
            object name = this.oBrowse.frmBrw.ToolBar.FindName("tbReport");
            Debug.WriteLine(name, "tbReport");
            if (name != null)
            {
                ToolBar toolBar = name as ToolBar;
            }
            SysFunc.LoadIcon((Window)this.oBrowse.frmBrw);
            this.oBrowse.frmBrw.DisplayLanguage = StartupBase.M_LAN;
            this.oBrowse.frmBrw.Title = SysFunc.Cat_Dau("Sửa mẫu");
            if (StartupBase.M_LAN != "V")
                this.oBrowse.frmBrw.Title = SysFunc.Cat_Dau("Edit template");
            this.oBrowse.frmBrw.LanguageID = "Glthuetk1TT156EditTemp";
            this.oBrowse.ShowDialog();
        }

        private void oBrowse_CTRL_R(object sender, EventArgs e)
        {
            DataTable template = this.GetTemplate();
            if (template == null)
                return;
            this.oBrowse.DataGrid.DataSource = (IEnumerable)template.DefaultView;
        }

        private void DataGrid_RecordDeactivating(object sender, RecordDeactivatingEventArgs e)
        {
            DataRecord record = e.Record as DataRecord;
            this.UpdateDataChanged(Glthuetk1nALoc.arraySeletedCells, record);
        }

        private void DataGrid_RecordActivated(object sender, RecordActivatedEventArgs e)
        {
            DataRecord record = e.Record as DataRecord;
            if (Glthuetk1nALoc.arraySeletedCells == null)
                Glthuetk1nALoc.arraySeletedCells = new object[record.Cells.Count];
            for (int index = 0; index < Glthuetk1nALoc.arraySeletedCells.Length; ++index)
                Glthuetk1nALoc.arraySeletedCells[index] = record.Cells[index].Value;
        }

        private void DataGrid_FieldLayoutInitialized(object sender, FieldLayoutInitializedEventArgs e)
        {
            XamDataGrid xamDataGrid = sender as XamDataGrid;
            Style style = new Style(typeof(XamNumericEditor));
            Setter setter1 = new Setter(XamMaskedEditor.MaskProperty, (object)"{double:-16.0}");
            Setter setter2 = new Setter(ValueEditor.FormatProviderProperty, (object)Thread.CurrentThread.CurrentCulture);
            Setter setter3 = new Setter(XamMaskedEditor.PromptCharProperty, (object)' ');
            style.Setters.Add((SetterBase)setter1);
            style.Setters.Add((SetterBase)setter2);
            style.Setters.Add((SetterBase)setter3);
            xamDataGrid.FieldLayouts[0].Fields["stt"].Settings.EditorStyle = style;
            xamDataGrid.FieldLayouts[0].Fields["in_ck"].Settings.EditorStyle = style;
            xamDataGrid.FieldLayouts[0].Fields["bold"].Settings.EditorStyle = style;
        }

        private void UpdateDataChanged(object[] oldData, DataRecord newData)
        {
            CultureInfo currentCulture = Thread.CurrentThread.CurrentCulture;
            Thread.CurrentThread.CurrentCulture = new CultureInfo("en-US");
            int count = newData.Cells.Count;
            string str1 = "";
            string str2 = "";
            object obj1;
            object obj2 = (object)(string)(obj1 = (object)"");
            try
            {
                for (int index = 0; index < count; ++index)
                {
                    object obj3 = oldData[index];
                    object obj4 = newData.Cells[index].Value;
                    string name = newData.Cells[index].Field.Name;
                    Type dataType = newData.Cells[index].Field.DataType;
                    if (!(name == "tag") && obj4 != null && obj3 != null)
                    {
                        DateTime dateTime;
                        if (!obj3.Equals(obj4))
                        {
                            int num;
                            switch (obj4)
                            {
                                case null:
                                case DBNull _:
                                    num = 1;
                                    break;
                                default:
                                    num = dataType != typeof(DateTime) ? 1 : 0;
                                    break;
                            }
                            if (num == 0)
                            {
                                string[] strArray1 = new string[6]
                                {
                  str1,
                  ",",
                  name,
                  "='",
                  null,
                  null
                                };
                                string[] strArray2 = strArray1;
                                dateTime = (DateTime)obj4;
                                string str3 = dateTime.ToString("d", (IFormatProvider)new CultureInfo("zh-CN"));
                                strArray2[4] = str3;
                                strArray1[5] = "'";
                                str1 = string.Concat(strArray1);
                            }
                            else if (dataType == typeof(int) || dataType == typeof(Decimal) || dataType == typeof(double))
                            {
                                if (obj4 == null || obj4 is DBNull)
                                    obj4 = (object)0;
                                string str3 = obj4.ToString().Trim();
                                if (str3 == "")
                                    str3 = "0";
                                str1 = str1 + "," + name + "=" + str3;
                            }
                            else
                            {
                                if (obj4 == null || obj4 is DBNull)
                                    obj4 = (object)"";
                                str1 = str1 + "," + name + "=N'" + obj4.ToString() + "'";
                            }
                        }
                        if (obj3 == null || obj3 is DBNull)
                            str2 = str2 + " AND " + name + " IS NULL";
                        else if (dataType == typeof(DateTime))
                        {
                            string[] strArray1 = new string[6]
                            {
                str2,
                " AND ",
                name,
                "='",
                null,
                null
                            };
                            string[] strArray2 = strArray1;
                            dateTime = (DateTime)obj3;
                            string str3 = dateTime.ToString("d", (IFormatProvider)new CultureInfo("zh-CN"));
                            strArray2[4] = str3;
                            strArray1[5] = "'";
                            str2 = string.Concat(strArray1);
                        }
                        else if (dataType == typeof(int) || dataType == typeof(Decimal) || dataType == typeof(double))
                        {
                            string str3 = obj3.ToString().Trim();
                            if (str3 == "")
                                str3 = "0";
                            str2 = str2 + " AND " + name + "=" + str3;
                        }
                        else
                            str2 = str2 + " AND " + name + "=N'" + obj3.ToString() + "'";
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            if (str1 != "")
            {
                string str3 = "UPDATE dmmaubcct SET " + str1.Substring(1) + " WHERE " + str2.Substring(5);
                Debug.WriteLine(str3);
                SqlCommand sqlcmd = new SqlCommand(str3);
                StartupBase.SasObj.ExcuteNonQuery(sqlcmd);
            }
            Thread.CurrentThread.CurrentCulture = currentCulture;
        }

        private void txtPeriod1_LostFocus(object sender, RoutedEventArgs e)
        {
            //DateTime dateTime;
            //if (this.txtPeriod1.Value == DBNull.Value || this.txtPeriod1.Value.ToString() == "0" || Convert.ToInt16(this.txtPeriod1.Value) < (short)1 || Convert.ToInt16(this.txtPeriod1.Value) > (short)12)
            //{
            //    NumericTextBox txtPeriod1 = this.txtPeriod1;
            //    dateTime = DateTime.Now;
            //    string str = dateTime.Month.ToString();
            //    txtPeriod1.Text = str;
            //}
            //DataTable dataContext = this.DataContext as DataTable;
            //int year = (int)dataContext.Rows[0]["nam2"];
            //int month = (int)dataContext.Rows[0]["ky1"];
            //this.txtNgay_ct11.Value = (object)new DateTime(year, month, 1);
            //DateTextBox txtNgayCt12 = this.txtNgay_ct12;
            //dateTime = new DateTime(year, month, 1);
            //dateTime = dateTime.AddMonths(1);
            //txtNgayCt12.Value = dateTime.AddDays(-1.0);
        }

        private void txtPeriod2_LostFocus(object sender, RoutedEventArgs e)
        {
            //DateTime dateTime;
            //if (this.txtPeriod2.Value == DBNull.Value || this.txtPeriod2.Value.ToString() == "0" || Convert.ToInt16(this.txtPeriod2.Value) < (short)1 || Convert.ToInt16(this.txtPeriod2.Value) > (short)12)
            //{
            //    NumericTextBox txtPeriod2 = this.txtPeriod2;
            //    dateTime = DateTime.Now;
            //    string str = dateTime.Month.ToString();
            //    txtPeriod2.Text = str;
            //}
            //DataTable dataContext = this.DataContext as DataTable;
            //int year = (int)dataContext.Rows[0]["nam2"];
            //int month = (int)dataContext.Rows[0]["ky2"];
            //this.txtNgay_ct21.Value = (object)new DateTime(year, month, 1);
            //DateTextBox txtNgayCt22 = this.txtNgay_ct22;
            //dateTime = new DateTime(year, month, 1);
            //dateTime = dateTime.AddMonths(1);
            //txtNgayCt22.Value = dateTime.AddDays(-1.0);
        }

        private void txtYear2_LostFocus(object sender, RoutedEventArgs e)
        {
            if (this.txtYear2.Value == DBNull.Value || this.txtYear2.Value.ToString() == "0" || Convert.ToInt32(this.txtYear2.Value) < 1900 || Convert.ToInt32(this.txtYear2.Value) > 2078)
                this.txtYear2.Text = DateTime.Now.Year.ToString();
            this.txtPeriod1_LostFocus((object)null, (RoutedEventArgs)null);
            this.txtPeriod2_LostFocus((object)null, (RoutedEventArgs)null);
        }

        private void txtLanBosung_LostFocus(object sender, RoutedEventArgs e)
        {
            //if (!string.IsNullOrEmpty(this.txtLanBosung.Text.Trim().ToString()))
            //    return;
            //this.txtLanBosung.Text = "0";
        }

        private void txtLanBosung_GotFocus(object sender, RoutedEventArgs e)
        {
            //this.txtLanBosung.SelectAll();
        }

        private void RdQuy_Checked(object sender, RoutedEventArgs e)
        {
            txtPeriod1.IsEnabled = false;
            txtPeriod2.IsEnabled = false;
            CBQuy.Visibility = Visibility.Visible;
            Tblquy.Visibility = Visibility.Visible;
            lblPeriod2.Visibility = Visibility.Visible;
            txtPeriod2.Visibility = Visibility.Visible;
            lblPeriod1.Text = "Từ tháng";
            DataTable dataContext = this.DataContext as DataTable;
            dataContext.Rows[0]["quy"] = (int)1;
            dataContext.Rows[0]["loaitkquy"] = (object)true;           
            dataContext.Rows[0]["ky1"] = (object)1;
            dataContext.Rows[0]["ky2"] = (object)3;
            this.grdCon.RowDefinitions[2].Height = new GridLength(25.0);            
        }

        private void RdThang_Checked(object sender, RoutedEventArgs e)
        {
            txtPeriod1.IsEnabled = true;
            CBQuy.Visibility = Visibility.Hidden;
            Tblquy.Visibility = Visibility.Hidden;
            lblPeriod2.Visibility = Visibility.Hidden;
            txtPeriod2.Visibility = Visibility.Hidden;
            lblPeriod1.Text = "Tháng";
            this.grdCon.RowDefinitions[2].Height = new GridLength(0.0);
            DataTable dataContext = this.DataContext as DataTable;
            dataContext.Rows[0]["loaitkthang"] = (object)true;
            dataContext.Rows[0]["ky2"] = dataContext.Rows[0]["ky1"]  = DateTime.Now.Month;
        }

        private void RdQuy_Unchecked(object sender, RoutedEventArgs e)
        {
            DataTable dataContext = this.DataContext as DataTable;
            dataContext.Rows[0]["loaitkquy"] = (object)false;
        }

        private void RdThang_Unchecked(object sender, RoutedEventArgs e)
        {
            DataTable dataContext = this.DataContext as DataTable;
            dataContext.Rows[0]["loaitkthang"] = (object)false;
            dataContext.Rows[0]["ky2"] = dataContext.Rows[0]["ky1"];
        }

        private void CBQuy_SelectedItemChanged(object sender, RoutedPropertyChangedEventArgs<object> e)
        {
            DataTable dataContext = this.DataContext as DataTable;
            int quy = Convert.ToInt16(dataContext.Rows[0]["quy"]);
            int thang1 = (quy * 3) - 2;
            int thang2 = (quy * 3);
            dataContext.Rows[0]["ky1"] = (object)thang1;
            dataContext.Rows[0]["ky2"] = (object)thang2;
        }
    }
}
