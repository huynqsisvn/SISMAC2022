using Infragistics.Windows.DataPresenter;
using Infragistics.Windows.DataPresenter.Events;
using SasControls;
using System;
using System.Linq;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Reflection;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Threading;

namespace TKTCNKD
{
    public partial class FrmStrBrowse2 : Form
    {
        private List<string> ListStrField = new List<string>();
        private List<ColumnInfo> ListField = new List<ColumnInfo>();
        private int icbChuoi = -1;
        private DataTable Dmbrowse = new DataTable();
        public bool isOk = false;
        private string M_LAN = string.Empty;
        private string M_Connect_String = string.Empty;
        private DataTable LanguageDictionary;
        public FrmStrBrowse2(string strBrowse, string M_Connect_String, string M_LAN)
        {
            this.InitializeComponent();
            this.Loaded += new RoutedEventHandler(this.FrmStrBrowse2_Loaded);
            this.cbChuoi.SelectionChanged += new SelectionChangedEventHandler(this.cbChuoi_SelectionChanged);
            this.txtStrBrowse1.Text = strBrowse;
            this.GrdListStrBrowse.Focus();
            SqlConnection sqlConnection = new SqlConnection(M_Connect_String);
            sqlConnection.Open();
            SqlCommand selectCommand = new SqlCommand();
            selectCommand.CommandText = "SELECT id,id0,(CASE WHEN dbo.TRIM(ISNULL(id0,'')) LIKE '' THEN stringbrowse ELSE (SELECT stringbrowse FROM dmbrowse WHERE id = a.id) END) AS stringbrowse ";
            selectCommand.CommandText += "FROM dmbrowse a";
            selectCommand.Connection = sqlConnection;
            new SqlDataAdapter(selectCommand).Fill(this.Dmbrowse);
            this.M_Connect_String = M_Connect_String;
            this.M_LAN = M_LAN;
        }

        private void FrmStrBrowse2_Loaded(object sender, RoutedEventArgs e)
        {
            this.WindowState = WindowState.Maximized;
            this.txtStrBrowse1_LostFocus((object)null, (RoutedEventArgs)null);
            this.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate)new Action(() => this.GrdListStrBrowse.FieldLayoutSettings.AllowDelete = new bool?(true)));
        }

        private void cbChuoi_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            if (this.cbChuoi.SelectedIndex < 0)
                return;
            this.icbChuoi = this.cbChuoi.SelectedIndex;
            this.InitGrdListStrBrowse(this.cbChuoi.SelectedIndex);
        }

        private void InitCbChuoi()
        {
            string str = this.txtStrBrowse1.Text.Trim();
            if (string.IsNullOrEmpty(str))
                return;
            this.ListStrField.Clear();
            this.cbChuoi.Items.Clear();
            int index = 0;
            while (true)
            {
                if (index < str.Split('|').Length)
                {
                    ComboBoxItem comboBoxItem = new ComboBoxItem();
                    comboBoxItem.Content = (object)index.ToString();
                    this.cbChuoi.Items.Add((object)comboBoxItem);
                    this.ListStrField.Add(str.Split('|')[index]);
                    ++index;
                }
                else
                    break;
            }
        }

        public string GetStringBrowse(string name)
        {
            string str = "";
            try
            {
                DataRow[] dataRowArray = this.Dmbrowse.Select("id like '" + name + "'");
                if (dataRowArray.Length > 0)
                {
                    DataRow dataRow = dataRowArray[0];
                    if (dataRow["id0"] != DBNull.Value && !string.IsNullOrEmpty(dataRow["id0"].ToString()))
                        return this.GetStringBrowse(dataRow["id0"].ToString());
                    str = dataRow["stringbrowse"].ToString().Trim();
                }
            }
            catch (Exception ex)
            {
                int num = (int)MessageBox.Show(ex.Message);
            }
            return str;
        }

        private void InitGrdListStrBrowse(int i)
        {
            try
            {
                string str = this.ListStrField[i];
                this.ListField.Clear();
                int index1 = 0;
                while (true)
                {
                    if (index1 < str.Split(';').Length)
                    {
                        string[] strArray1 = str.Split(';')[index1].Trim().Split(':');
                        ColumnInfo columnInfo = new ColumnInfo(strArray1[0]);
                        columnInfo.Index = index1 + 1;
                        for (int index2 = 1; index2 <= strArray1.Length - 1; ++index2)
                        {
                            if (strArray1[index2].IndexOf('=') < 0)
                            {
                                switch (strArray1[index2].Trim().ToUpper())
                                {
                                    case "E":
                                        columnInfo.E = true;
                                        continue;
                                    case "N":
                                        columnInfo.N = true;
                                        continue;
                                    case "N0":
                                        columnInfo.N0 = true;
                                        continue;
                                    case "N1":
                                        columnInfo.N1 = true;
                                        continue;
                                    case "P0":
                                        columnInfo.P0 = true;
                                        continue;
                                    case "P1":
                                        columnInfo.P1 = true;
                                        continue;
                                    case "Q":
                                        columnInfo.Q = true;
                                        continue;
                                    case "R":
                                        columnInfo.R = true;
                                        continue;
                                    case "AS":
                                        columnInfo.AS = true;
                                        continue;
                                    case "NE":
                                        columnInfo.NE = true;
                                        continue;
                                    case "FL":
                                        columnInfo.FL = true;
                                        continue;
                                    case "S":
                                        columnInfo.S = true;
                                        continue;
                                    case "D":
                                        columnInfo.D = true;
                                        continue;
                                    case "NF":
                                        columnInfo.NF = true;
                                        continue;
                                    case "IV":
                                        columnInfo.IV = true;
                                        continue;
                                    case "HL":
                                        columnInfo.HL = true;
                                        continue;
                                    case "HC":
                                        columnInfo.HC = true;
                                        continue;
                                    case "HR":
                                        columnInfo.HR = true;
                                        continue;
                                    case "I0":
                                        columnInfo.I0 = true;
                                        continue;
                                    default:
                                        columnInfo.Width = Convert.ToDouble(strArray1[index2]);
                                        continue;
                                }
                            }
                            else
                            {
                                string[] strArray2 = strArray1[index2].Split('=');
                                switch (strArray2[0].Trim().ToUpper())
                                {
                                    case "H":
                                        columnInfo.ColumnLabel = strArray2[1].Trim();
                                        break;
                                    case "S":
                                        columnInfo.S2 = strArray2[1].Trim();
                                        break;
                                    case "SF":
                                        columnInfo.SF = strArray2[1].Trim();
                                        break;
                                    case "F":
                                        int result = -1;
                                        int.TryParse(strArray2[1].Trim(), out result);
                                        columnInfo.F = result;
                                        break;
                                }
                            }
                        }
                        this.ListField.Add(columnInfo);
                        ++index1;
                    }
                    else
                        break;
                }
                this.GrdListStrBrowse.DataSource = (IEnumerable)null;
                this.GrdListStrBrowse.DataSource = (IEnumerable)this.ToDataTable<ColumnInfo>(this.ListField).DefaultView;
                this.RefreshStringBrowse();
            }
            catch (Exception ex)
            {
                int num = (int)MessageBox.Show(ex.Message);
            }
        }

        private DataTable ToDataTable<T>(List<T> items)
        {
            DataTable dataTable = new DataTable(typeof(T).Name);
            PropertyInfo[] properties = typeof(T).GetProperties(BindingFlags.Instance | BindingFlags.Public);
            foreach (PropertyInfo propertyInfo in properties)
            {
                Type coreType = FrmStrBrowse2.GetCoreType(propertyInfo.PropertyType);
                dataTable.Columns.Add(propertyInfo.Name, coreType);
            }
            foreach (T obj in items)
            {
                object[] objArray = new object[properties.Length];
                for (int index = 0; index < properties.Length; ++index)
                    objArray[index] = properties[index].GetValue((object)obj, (object[])null);
                dataTable.Rows.Add(objArray);
            }
            return dataTable;
        }

        public static bool IsNullable(Type t)
        {
            return !t.IsValueType || t.IsGenericType && t.GetGenericTypeDefinition() == typeof(Nullable<>);
        }

        public static Type GetCoreType(Type t)
        {
            return t != null && FrmStrBrowse2.IsNullable(t) && t.IsValueType ? Nullable.GetUnderlyingType(t) : t;
        }

        private List<T> ConvertTo<T>(DataTable datatable) where T : new()
        {
            List<T> objList = new List<T>();
            try
            {
                List<string> columnsNames = new List<string>();
                foreach (DataColumn column in (InternalDataCollectionBase)datatable.Columns)
                    columnsNames.Add(column.ColumnName);
                return datatable.AsEnumerable().ToList<DataRow>().ConvertAll<T>((Converter<DataRow, T>)(row => this.getObject<T>(row, columnsNames)));
            }
            catch
            {
                return objList;
            }
        }

        private T getObject<T>(DataRow row, List<string> columnsName) where T : new()
        {
            T obj = new T();
            try
            {
                PropertyInfo[] properties = typeof(T).GetProperties();
                foreach (PropertyInfo propertyInfo in properties)
                {
                    PropertyInfo objProperty = propertyInfo;
                    string index = columnsName.Find((Predicate<string>)(name => name.ToLower() == objProperty.Name.ToLower()));
                    if (!string.IsNullOrEmpty(index))
                    {
                        string str1 = row[index].ToString();
                        if (!string.IsNullOrEmpty(str1))
                        {
                            if (Nullable.GetUnderlyingType(objProperty.PropertyType) != null)
                            {
                                string str2 = row[index].ToString().Replace("$", "").Replace(",", "");
                                objProperty.SetValue((object)obj, Convert.ChangeType((object)str2, Type.GetType(Nullable.GetUnderlyingType(objProperty.PropertyType).ToString())), (object[])null);
                            }
                            else
                                objProperty.SetValue((object)obj, Convert.ChangeType((object)str1, Type.GetType(objProperty.PropertyType.ToString())), (object[])null);
                        }
                    }
                }
                return obj;
            }
            catch
            {
                return obj;
            }
        }

        private void GrdListStrBrowse_EditModeEnded(object sender, EditModeEndedEventArgs e)
        {
            if (!e.Cell.IsDataChanged || e.Cell.Record.IsAddRecord)
                return;
            this.GrdListStrBrowse.Records.RefreshSort();
            this.RefreshStringBrowse();
        }

        private void checkbox_Click_GrdListStrBrowse(object sender, RoutedEventArgs e)
        {
            this.RefreshStringBrowse();
        }

        private void RefreshStringBrowse()
        {
            string str = string.Empty;
            if (this.GrdListStrBrowse.DataSource == null)
                return;
            foreach (ColumnInfo columnInfo in this.ConvertTo<ColumnInfo>((this.GrdListStrBrowse.DataSource as DataView).ToTable()).OrderBy<ColumnInfo, int>((Func<ColumnInfo, int>)(element => element.Index)).ToList<ColumnInfo>())
            {
                str += columnInfo.ColumnName;
                if (!string.IsNullOrEmpty(columnInfo.Width.ToString()))
                {
                    str += ":";
                    str += columnInfo.Width.ToString();
                }
                if (!string.IsNullOrEmpty(columnInfo.ColumnLabel))
                {
                    str += ":h=";
                    str += columnInfo.ColumnLabel;
                }
                if (!string.IsNullOrEmpty(columnInfo.S2))
                {
                    str += ":S=";
                    str += columnInfo.S2;
                }
                if (!string.IsNullOrEmpty(columnInfo.SF))
                {
                    str += ":SF=";
                    str += columnInfo.SF;
                }
                if (columnInfo.F >= 0)
                {
                    str += ":F=";
                    str += columnInfo.F.ToString();
                }
                str += columnInfo.E ? ":E" : "";
                str += columnInfo.N ? ":N" : "";
                str += columnInfo.N0 ? ":N0" : "";
                str += columnInfo.N1 ? ":N1" : "";
                str += columnInfo.P0 ? ":P0" : "";
                str += columnInfo.P1 ? ":P1" : "";
                str += columnInfo.Q ? ":Q" : "";
                str += columnInfo.R ? ":R" : "";
                str += columnInfo.AS ? ":AS" : "";
                str += columnInfo.S ? ":S" : "";
                str += columnInfo.NE ? ":NE" : "";
                str += columnInfo.FL ? ":FL" : "";
                str += columnInfo.D ? ":D" : "";
                str += columnInfo.IV ? ":IV" : "";
                str += columnInfo.NF ? ":NF" : "";
                str += columnInfo.HL ? ":HL" : "";
                str += columnInfo.HC ? ":HC" : "";
                str += columnInfo.HR ? ":HR" : "";
                str += columnInfo.I0 ? ":I0" : "";
                str += ";";
            }
            if (!string.IsNullOrEmpty(str))
                str = str.Substring(0, str.Length - 1);
            if (this.cbChuoi.SelectedIndex >= 0)
                this.ListStrField[this.cbChuoi.SelectedIndex] = str;
            this.txtStrBrowse.Text = string.Join("|", this.ListStrField.ToArray());
        }

        private void txtStrBrowse1_LostFocus(object sender, RoutedEventArgs e)
        {
            this.InitCbChuoi();
            if (this.cbChuoi.Items.Count <= 0)
                return;
            this.cbChuoi.SelectedIndex = 0;
        }

        private void Button_Click(object sender, RoutedEventArgs e)
        {
            this.txtStrBrowse.SelectAll();
            this.txtStrBrowse.Copy();
            this.isOk = true;
            this.Close();
        }

        private void GrdListStrBrowse_RecordsDeleted(object sender, RecordsDeletedEventArgs e)
        {
            this.RefreshStringBrowse();
        }

        private void GrdListStrBrowse_RecordAdded(object sender, RecordAddedEventArgs e)
        {
            if (!e.Record.IsAddRecord)
                return;
            e.Record.Tag = (object)"IsAddRecord";
        }

        private void GrdListStrBrowse_RecordUpdated(object sender, RecordUpdatedEventArgs e)
        {
            if (!(e.Record.Tag is string) || !((string)e.Record.Tag == "IsAddRecord"))
                return;
            this.RefreshStringBrowse();
            e.Record.Tag = (object)null;
        }

        private void Grd_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key == Key.F9)
            {
                SelectedRecordCollection records = this.GrdListStrBrowse.SelectedItems.Records;
                if (records.Count <= 0)
                    return;
                if (this.LanguageDictionary == null && !this.M_LAN.Equals("V"))
                {
                    SqlConnection sqlConnection = new SqlConnection(this.M_Connect_String);
                    try
                    {
                        sqlConnection.Open();
                        SqlCommand selectCommand = new SqlCommand();
                        selectCommand.CommandText = "SELECT * ";
                        selectCommand.CommandText += "FROM LanguageDictionary";
                        selectCommand.Connection = sqlConnection;
                        SqlDataAdapter sqlDataAdapter = new SqlDataAdapter(selectCommand);
                        this.LanguageDictionary = new DataTable();
                        sqlDataAdapter.Fill(this.LanguageDictionary);
                        sqlConnection.Close();
                    }
                    catch (Exception ex)
                    {
                        int num = (int)MessageBox.Show(ex.Message);
                    }
                }
                for (int index1 = 0; index1 < records.Count; ++index1)
                {
                    DataRecord dataRecord = records[index1] as DataRecord;
                    string stringBrowse = this.GetStringBrowse(dataRecord.Cells["ColumnName"].Value.ToString());
                    if (!string.IsNullOrEmpty(stringBrowse))
                    {
                        string[] strArray1 = stringBrowse.Split(':');
                        for (int index2 = 1; index2 <= strArray1.Length - 1; ++index2)
                        {
                            if (strArray1[index2].IndexOf('=') < 0)
                            {
                                switch (strArray1[index2].Trim().ToUpper())
                                {
                                    case "E":
                                        dataRecord.Cells["E"].Value = (object)true;
                                        continue;
                                    case "N":
                                        dataRecord.Cells["N"].Value = (object)true;
                                        continue;
                                    case "N0":
                                        dataRecord.Cells["N0"].Value = (object)true;
                                        continue;
                                    case "N1":
                                        dataRecord.Cells["N1"].Value = (object)true;
                                        continue;
                                    case "P0":
                                        dataRecord.Cells["P0"].Value = (object)true;
                                        continue;
                                    case "P1":
                                        dataRecord.Cells["P1"].Value = (object)true;
                                        continue;
                                    case "Q":
                                        dataRecord.Cells["Q"].Value = (object)true;
                                        continue;
                                    case "R":
                                        dataRecord.Cells["R"].Value = (object)true;
                                        continue;
                                    case "AS":
                                        dataRecord.Cells["AS"].Value = (object)true;
                                        continue;
                                    case "NE":
                                        dataRecord.Cells["NE"].Value = (object)true;
                                        continue;
                                    case "FL":
                                        dataRecord.Cells["FL"].Value = (object)true;
                                        continue;
                                    case "S":
                                        dataRecord.Cells["S"].Value = (object)true;
                                        continue;
                                    case "D":
                                        dataRecord.Cells["D"].Value = (object)true;
                                        continue;
                                    case "NF":
                                        dataRecord.Cells["NF"].Value = (object)true;
                                        continue;
                                    case "IV":
                                        dataRecord.Cells["IV"].Value = (object)true;
                                        continue;
                                    case "HL":
                                        dataRecord.Cells["HL"].Value = (object)true;
                                        continue;
                                    case "HC":
                                        dataRecord.Cells["HC"].Value = (object)true;
                                        continue;
                                    case "HR":
                                        dataRecord.Cells["HR"].Value = (object)true;
                                        continue;
                                    case "I0":
                                        dataRecord.Cells["I0"].Value = (object)true;
                                        continue;
                                    default:
                                        dataRecord.Cells["Width"].Value = (object)Convert.ToDouble(strArray1[index2]);
                                        continue;
                                }
                            }
                            else
                            {
                                string[] strArray2 = strArray1[index2].Split('=');
                                switch (strArray2[0].Trim().ToUpper())
                                {
                                    case "H":
                                        string str = strArray2[1].Trim();
                                        if (!this.M_LAN.Equals("V"))
                                        {
                                            DataRow[] dataRowArray = this.LanguageDictionary.Select("caption LIKE '" + str + "'");
                                            str = dataRowArray.Length <= 0 ? "" : dataRowArray[0]["ecaption"].ToString();
                                        }
                                        dataRecord.Cells["ColumnLabel"].Value = (object)str;
                                        break;
                                    case "S":
                                        dataRecord.Cells["S2"].Value = (object)strArray2[1].Trim();
                                        break;
                                    case "SF":
                                        dataRecord.Cells["SF"].Value = (object)strArray2[1].Trim();
                                        break;
                                    case "F":
                                        int result = -1;
                                        int.TryParse(strArray2[1].Trim(), out result);
                                        dataRecord.Cells["F"].Value = (object)result;
                                        break;
                                }
                            }
                        }
                    }
                }
            }
            else
            {
                if (e.Key != Key.F4)
                    return;
                SelectedRecordCollection records = this.GrdListStrBrowse.SelectedItems.Records;
                if (records.Count > 0 && MessageBox.Show("Do you want to upload format on dmbrowse?", "Warning", MessageBoxButton.YesNo, MessageBoxImage.Asterisk) == MessageBoxResult.Yes)
                {
                    DataTable table = this.Dmbrowse.Clone();
                    for (int index = 0; index < records.Count; ++index)
                    {
                        DataRecord dr = records[index] as DataRecord;
                        ColumnInfo columnInfo = new ColumnInfo(dr);
                        string str1 = "";
                        double width = columnInfo.Width;
                        if (!string.IsNullOrEmpty(width.ToString()))
                        {
                            string str2 = str1 + ":";
                            width = columnInfo.Width;
                            string str3 = width.ToString();
                            str1 = str2 + str3;
                        }
                        if (!string.IsNullOrEmpty(columnInfo.ColumnLabel))
                            str1 = str1 + ":h=" + columnInfo.ColumnLabel;
                        if (!string.IsNullOrEmpty(columnInfo.S2))
                            str1 = str1 + ":S=" + columnInfo.S2;
                        if (!string.IsNullOrEmpty(columnInfo.SF))
                            str1 = str1 + ":SF=" + columnInfo.SF;
                        if (columnInfo.F >= 0)
                            str1 = str1 + ":F=" + columnInfo.F.ToString();
                        string str4 = str1 + (columnInfo.E ? ":E" : "") + (columnInfo.N ? ":N" : "") + (columnInfo.N0 ? ":N0" : "") + (columnInfo.N1 ? ":N1" : "") + (columnInfo.P0 ? ":P0" : "") + (columnInfo.P1 ? ":P1" : "") + (columnInfo.Q ? ":Q" : "") + (columnInfo.R ? ":R" : "") + (columnInfo.AS ? ":AS" : "") + (columnInfo.S ? ":S" : "") + (columnInfo.NE ? ":NE" : "") + (columnInfo.FL ? ":FL" : "") + (columnInfo.D ? ":D" : "") + (columnInfo.IV ? ":IV" : "") + (columnInfo.NF ? ":NF" : "") + (columnInfo.HL ? ":HL" : "") + (columnInfo.HC ? ":HC" : "") + (columnInfo.HR ? ":HR" : "") + (columnInfo.I0 ? ":I0" : "");
                        if (this.Dmbrowse.Select("id LIKE '" + dr.Cells["ColumnName"].Value.ToString().Trim() + "'").Length > 0)
                        {
                            if (MessageBox.Show("Format is exists.Do you want to upload format of " + dr.Cells["ColumnName"].Value.ToString().Trim() + " on dmbrowse?", "Warning", MessageBoxButton.YesNo, MessageBoxImage.Asterisk) == MessageBoxResult.Yes)
                            {
                                SqlConnection sqlConnection = new SqlConnection(this.M_Connect_String);
                                try
                                {
                                    sqlConnection.Open();
                                    SqlCommand sqlCommand1 = new SqlCommand();
                                    sqlCommand1.CommandText = "UPDATE Dmbrowse ";
                                    SqlCommand sqlCommand2 = sqlCommand1;
                                    sqlCommand2.CommandText = sqlCommand2.CommandText + "SET stringbrowse = N'" + str4 + "'";
                                    SqlCommand sqlCommand3 = sqlCommand1;
                                    sqlCommand3.CommandText = sqlCommand3.CommandText + "where id LIKE '" + columnInfo.ColumnName + "'";
                                    sqlCommand1.Connection = sqlConnection;
                                    sqlCommand1.ExecuteNonQuery();
                                    sqlConnection.Close();
                                }
                                catch (Exception ex)
                                {
                                    int num = (int)MessageBox.Show(ex.Message);
                                }
                            }
                        }
                        else
                            table.Rows.Add((object)columnInfo.ColumnName, (object)"", (object)str4);
                    }
                    if (table.Rows.Count > 0)
                    {
                        SqlConnection connection = new SqlConnection(this.M_Connect_String);
                        connection.Open();
                        SqlTransaction externalTransaction = connection.BeginTransaction();
                        SqlBulkCopy sqlBulkCopy = new SqlBulkCopy(connection, SqlBulkCopyOptions.Default, externalTransaction);
                        SqlCommand sqlCommand = new SqlCommand();
                        sqlCommand.Transaction = externalTransaction;
                        sqlCommand.Connection = connection;
                        try
                        {
                            sqlBulkCopy.BatchSize = 500;
                            sqlBulkCopy.DestinationTableName = "Dmbrowse";
                            sqlCommand.CommandText = "";
                            foreach (DataColumn column in (InternalDataCollectionBase)table.Columns)
                                sqlBulkCopy.ColumnMappings.Add(column.ColumnName, column.ColumnName);
                            sqlBulkCopy.WriteToServer(table);
                            externalTransaction.Commit();
                            connection.Close();
                        }
                        catch (Exception ex)
                        {
                            int num = (int)MessageBox.Show(ex.Message);
                            externalTransaction.Rollback();
                            connection.Close();
                        }
                    }
                }
            }
        }
    }
}
