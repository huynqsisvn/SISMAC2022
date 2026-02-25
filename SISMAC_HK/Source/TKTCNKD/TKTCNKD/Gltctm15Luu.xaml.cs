using SasControls;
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
using System.Windows.Threading;

namespace TKTCNKD
{
    public partial class Gltctm15Luu : Form
    {
        private DataSet ds = (DataSet)null;
        private string tableName = "TT40CNKD01Mau";

        public Gltctm15Luu()
        {
            this.InitializeComponent();
            this.LoadReportTemplate();
            SysFunc.LoadIcon((Window)this);
            this.Dispatcher.BeginInvoke((Delegate)new Action(() => this.txtMau.Focus()), DispatcherPriority.Background);
        }

        public DataSet DataSource { get; set; }

        private void LoadReportTemplate()
        {
            string cmdText = "SELECT * FROM TT40CNKD01Bak WHERE stt != ''";
            this.ds = StartupBase.SasObj.ExcuteReader(new SqlCommand(cmdText));
            if (this.ds.Tables.Count == 0)
                return;
            this.lstMau.ItemsSource = (IEnumerable)this.ds.Tables[0].DefaultView;
            this.lstMau.DisplayMemberPath = StartupBase.M_LAN == "V" ? "dien_giai" : "dien_giai2";
        }

        private void GlstMau_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            if ((sender as ListBox).SelectedItem == null)
                return;
            DataRowView selectedItem = (sender as ListBox).SelectedItem as DataRowView;
            this.txtMau.DataContext = (object)selectedItem;
            this.txtMau.Text = selectedItem[StartupBase.M_LAN == "V" ? "dien_giai" : "dien_giai2"].ToString();
        }

        private void OnNhan(object sender, RoutedEventArgs e)
        {
            if (this.txtMau.Text.Trim() == "")
            {
                int num1 = (int)ExMessageBox.Show(12, StartupBase.SasObj, "Chưa nhập tên tệp!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk, MessageBoxResult.OK);
            }
            else
            {
                string colName = StartupBase.M_LAN == "V" ? "dien_giai" : "dien_giai2";
                string name = this.txtMau.Text.Trim();
                DataRow r = (DataRow)null;
                DataRow item = (DataRow)null;
                if (this.ds.Tables[0].AsEnumerable().Any<DataRow>((Func<DataRow, bool>)(x =>
               {
                   if (x.RowState != DataRowState.Deleted)
                   {
                       try
                       {
                           if (x[colName].ToString() == name)
                           {
                               r = x;
                               return true;
                           }
                       }
                       catch (Exception ex)
                       {
                       }
                   }
                   return false;
               })))
                {
                    item = r;
                    if (ExMessageBox.Show(23, StartupBase.SasObj, "Có số liệu cũ. Có muốn ghi đè lên không?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                        return;
                }
                if (item == null)
                {
                    item = this.ds.Tables[0].DefaultView.AddNew().Row;
                    object obj = this.ds.Tables[0].Compute("MAX(stt)", "");
                    if (obj == null || obj == DBNull.Value)
                        obj = (object)"1";
                    int result = 1;
                    int.TryParse(obj.ToString(), out result);
                    int num2 = result + 1;
                    item["stt"] = (object)num2.ToString("0000000000");
                    item["dien_giai"] = (object)this.txtMau.Text;
                    item["dien_giai2"] = (object)this.txtMau.Text;
                    this.Dispatcher.BeginInvoke((Delegate)new Action(() => this.lstMau.SelectedItem = (object)item), DispatcherPriority.Background);
                }
                this.Save(item);
                this.Close();
            }
        }

        private void OnHuy(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        private void OnXoa(object sender, RoutedEventArgs e)
        {
            DataRowView dataRowView = (DataRowView)null;
            if (this.txtMau.DataContext != null)
                dataRowView = this.txtMau.DataContext as DataRowView;
            if (dataRowView == null || ExMessageBox.Show(13, StartupBase.SasObj, "Có chắc chắn xóa không?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                return;
            string str = dataRowView["stt"].ToString().Trim();
            if (str == "")
                return;
            SqlCommand sqlcmd1 = new SqlCommand(string.Format("DELETE TT40CNKD01Bak WHERE stt = '{0}'", (object)str));
            StartupBase.SasObj.ExcuteNonQuery(sqlcmd1);
            SqlCommand sqlcmd2 = new SqlCommand(string.Format("DELETE {1} WHERE mau = '{0}'", (object)str, (object)this.tableName));
            StartupBase.SasObj.ExcuteNonQuery(sqlcmd2);
            int index = this.lstMau.SelectedIndex;
            dataRowView.Delete();
            if (this.lstMau.Items.Count > 0)
            {
                if (index >= this.lstMau.Items.Count)
                    --index;
                if (index >= 0)
                    this.Dispatcher.BeginInvoke((Delegate)new Action(() => this.lstMau.SelectedIndex = index), DispatcherPriority.Background);
            }
        }

        private void Save(DataRow item)
        {
            string stt = item["stt"].ToString().Trim();
            if (stt == "")
                return;
            SqlCommand sqlcmd1 = new SqlCommand(string.Format("DELETE TT40CNKD01Bak WHERE stt = '{0}'", (object)stt));
            StartupBase.SasObj.ExcuteNonQuery(sqlcmd1);
            SqlCommand sqlcmd2 = new SqlCommand(string.Format("delete TT40CNKD01Mau2 where mau = '{0}'", (object)stt));
            StartupBase.SasObj.ExcuteNonQuery(sqlcmd2);
            SqlCommand sqlcmd3 = new SqlCommand(string.Format("INSERT INTO TT40CNKD01Bak(stt, dien_giai, dien_giai2) VALUES(N'{0}', N'{1}', N'{2}')", (object)stt, item["dien_giai"], item["dien_giai2"]));
            StartupBase.SasObj.ExcuteNonQuery(sqlcmd3);
            SqlCommand sqlcmd4 = new SqlCommand(string.Format("DELETE {1} WHERE mau = '{0}'", (object)stt, (object)this.tableName));
            StartupBase.SasObj.ExcuteNonQuery(sqlcmd4);
            foreach (DataTable table in (InternalDataCollectionBase)this.DataSource.Tables)
            {
                if (table.Columns.Contains("kind"))
                {
                    DataRow[] dataRowArray = !(table.TableName == "KQHDKD") && !(table.TableName == "PTNB") && !(table.TableName == "DTTC") && !(table.TableName == "DTCP") ? table.Select("1=1") : table.Select("1=1");
                    if (dataRowArray != null && ((IEnumerable<DataRow>)dataRowArray).Any<DataRow>())
                        this.UploadData(stt, ((IEnumerable<DataRow>)dataRowArray).CopyToDataTable<DataRow>());
                }
            }
        }

        private void UploadData(string stt, DataTable data)
        {
            if (data == null || !data.Columns.Contains("page") || data.Rows.Count == 0)
                return;
            string str1 = data.Rows[0]["page"].ToString().Trim();
            string str2 = "";
            for (int index = 0; index < data.Rows.Count; ++index)
            {
                DataRow row = data.Rows[index];
                row["mau"] = (object)stt;
                if (str1 == "CHUNG" || str1 == "DGTC")
                {
                    int num = (int)(Decimal)row["bac_ct"];
                    if (num > 1)
                    {
                        row["chi_tieu"] = (object)row["chi_tieu"].ToString().Substring((num - 1) * 3);
                        row["chi_tieu2"] = (object)row["chi_tieu2"].ToString().Substring((num - 1) * 3);
                    }
                }
                string ma_so = row["ma_so"].ToString();
                string mau = row["mau"].ToString();
                str2 += Gltctm15Luu.GetInsertCommandString(this.tableName, data.Columns, row, mau, ma_so);
                if (index % 9 == 0)
                {
                    StartupBase.SasObj.ExcuteNonQuery(new SqlCommand(str2));
                    str2 = "";
                }
            }
            if (!(str2 != ""))
                return;
            Debug.WriteLine(str2);
            StartupBase.SasObj.ExcuteNonQuery(new SqlCommand(str2));
        }

        private static string GetUpdateCommandString(
          string tableName,
          DataColumnCollection columns,
          DataRow row)
        {
            string str1;
            string str2 = str1 = "";
            SqlCommand sqlCommand = new SqlCommand();
            DataSet dataSet = StartupBase.SasObj.ExcuteReader(new SqlCommand("SELECT c.Name FROM sys.identity_columns c JOIN sys.Objects o ON c.object_id = o.object_id WHERE o.Name = '" + tableName + "'"));
            if (dataSet != null && dataSet.Tables.Count > 0 && dataSet.Tables[0].Rows.Count > 0)
                dataSet.Tables[0].PrimaryKey = new DataColumn[1]
                {
          dataSet.Tables[0].Columns[0]
                };
            foreach (DataColumn column in (InternalDataCollectionBase)columns)
            {
                if ((dataSet == null || dataSet.Tables.Count <= 0 || dataSet.Tables[0].Rows.Count <= 0 || dataSet.Tables[0].Rows.Find((object)column.ColumnName) == null) && !(column.ColumnName == "No") && !column.ColumnName.EndsWith("html"))
                {
                    str2 = str2 + "," + column.ColumnName;
                    str1 = str1 + "," + column.ColumnName + "=" + Gltctm15Luu.GetSqlValue(column.DataType, row[column.ColumnName]);
                }
            }
            return string.Format("\nUPDATE {0} SET {1}", (object)tableName, (object)str1.Substring(1));
        }

        private static string GetInsertCommandString(
          string tableName,
          DataColumnCollection columns,
          DataRow row,
          string mau,
          string ma_so)
        {
            string str1;
            string str2 = str1 = "";
            SqlCommand sqlCommand = new SqlCommand();
            DataSet dataSet = StartupBase.SasObj.ExcuteReader(new SqlCommand("SELECT c.Name FROM sys.identity_columns c JOIN sys.Objects o ON c.object_id = o.object_id WHERE o.Name = '" + tableName + "'"));
            if (dataSet != null && dataSet.Tables.Count > 0 && dataSet.Tables[0].Rows.Count > 0)
                dataSet.Tables[0].PrimaryKey = new DataColumn[1]
                {
          dataSet.Tables[0].Columns[0]
                };
            foreach (DataColumn column in (InternalDataCollectionBase)columns)
            {
                if ((dataSet == null || dataSet.Tables.Count <= 0 || dataSet.Tables[0].Rows.Count <= 0 || dataSet.Tables[0].Rows.Find((object)column.ColumnName) == null) && !(column.ColumnName == "No") && !column.ColumnName.EndsWith("html"))
                {
                    if (column.ColumnName.StartsWith("A"))
                        StartupBase.SasObj.ExcuteNonQuery(new SqlCommand("Insert into TT40CNKD01Mau2(mau,ma_so,column_name,column_value) values('" + mau + "','" + ma_so + "','" + column.ColumnName + "','" + Gltctm15Luu.GetSqlValue(column.DataType, row[column.ColumnName]) + "')"));
                    else if (column.ColumnName.StartsWith("B"))
                        StartupBase.SasObj.ExcuteNonQuery(new SqlCommand("Insert into TT40CNKD01Mau2(mau,ma_so,column_name,column_value) values('" + mau + "','" + ma_so + "','" + column.ColumnName + "','" + Gltctm15Luu.GetSqlValue(column.DataType, row[column.ColumnName]) + "')"));
                    else if (column.ColumnName.StartsWith("T"))
                    {
                        StartupBase.SasObj.ExcuteNonQuery(new SqlCommand("Insert into TT40CNKD01Mau2(mau,ma_so,column_name,column_value) values('" + mau + "','" + ma_so + "','" + column.ColumnName + "','" + Gltctm15Luu.GetSqlValue(column.DataType, row[column.ColumnName]) + "')"));
                    }
                    else
                    {
                        str2 = str2 + "," + column.ColumnName;
                        str1 = str1 + "," + Gltctm15Luu.GetSqlValue(column.DataType, row[column.ColumnName]);
                    }
                }
            }
            return string.Format("\nINSERT INTO {0} ({1}) VALUES ({2})", (object)tableName, (object)str2.Substring(1), (object)str1.Substring(1));
        }

        private static string GetSqlValue(Type colType, object value)
        {
            if (value == null || value is DBNull)
                return "NULL";
            if (colType == typeof(DateTime))
                return "'" + ((DateTime)value).ToString("MMM dd yyyy", (IFormatProvider)StartUp.enusCulture) + "'";
            if (colType != typeof(int) && colType != typeof(Decimal) && colType != typeof(double))
                return "N'" + value.ToString().Replace("'", "''") + "'";
            string str = (colType != typeof(int) ? (Decimal)value : (Decimal)(int)value).ToString((IFormatProvider)StartUp.enusCulture).Trim();
            if (str == "")
                str = "0";
            return str;
        }
    }
}
