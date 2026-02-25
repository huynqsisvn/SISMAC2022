using SasControls;
using SasDefine;
using SasErrorLib;
using SasFormBrowes;
using SmImexInv;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace POImexInv.Componentes
{
    /// <summary>
    /// Interaction logic for TaoPhieu.xaml
    /// </summary>
    public partial class TaoPhieu : ContextMenu
    {
        public TaoPhieu()
        {
            this.InitializeComponent();
            this.AddHandler(MenuItem.ClickEvent, (Delegate)new RoutedEventHandler(this.mnu_OnClicked));
        }
        private void mnu_Loaded(object sender, RoutedEventArgs e)
        {
            if (StartupBase.M_LAN == "V")
                return;

            var headers = new Dictionary<string, string>
    {
        { "mnuPK1", "Accounting Voucher" },
        { "mnuPNA", "Purchase Voucher" },
        { "mnuPNG", "Direct Export Voucher" },
        { "mnuPC1", "Cash Payment Voucher" },
        
        { "mnuPN1", "Service Purchase Voucher" },
        { "mnuPN2", "Advance Settlement Voucher" }
    };

            foreach (MenuItem menuItem in this.Items)
            {
                if (headers.TryGetValue(menuItem.Name, out var header))
                    menuItem.Header = header;
            }
        }


        private void mnu_OnClicked(object sender, RoutedEventArgs e)
        {
            MenuItem originalSource = e.OriginalSource as MenuItem;
            if (originalSource == null)
                return;
            string name = originalSource.Name;

            switch (name)
            {
                case "mnuPK1":
                    createPK1();
                    break;

                case "mnuPNA":
                    createPNA();
                    break;

                case "mnuPNG":
                    createPNG();

                    break;

                case "mnuPC1":
                    createPC1();

                    break;                

                case "mnuPN1":
                    createPN1();

                    break;

                case "mnuPN2":
                    createPN2();

                    break;
            }


        }
        private void btnViewPhieu_Click(string ma_ct,string stt_rec)
        {
            try
            {
                SysFunc.EditVoucherFromBrowse(StartupBase.SasObj, ma_ct, stt_rec, Path.GetDirectoryName(Assembly.GetExecutingAssembly().Location), StartupBase.SasObj.M_ProcessName);
                StartUp.Refresh();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }
        private void createPK1()
        {

            if (StartUp.obrowse.ActiveRecord == null)
                return;

            if (StartUp.obrowse.DataGrid.ActiveCell != null && StartUp.obrowse.DataGrid.ActiveCell.IsInEditMode)
                StartUp.obrowse.DataGrid.ActiveCell.EndEditMode();
            StartUp.obrowse.ActiveRecord.Update();

            DataView dataView = StartUp.obrowse.DataGrid.DataSource as DataView;

            DataTable distinctValues = dataView.ToTable(true, "chon", "id_hd", "so_ct0", "ngay_ct0", "ss");

            DataRowView[] array = (from DataRowView x in distinctValues.DefaultView
                                   where (bool)x["chon"]
                                   orderby x["ngay_ct0"]
                                   select x).ToArray();
            if (ExMessageBox.Show(8002, StartupBase.SasObj, "Bạn có muốn tạo phiếu kế toán không?", "", MessageBoxButton.YesNo, MessageBoxImage.Asterisk, MessageBoxResult.No) == MessageBoxResult.No)
            {
                string id_hd = "";
                if (StartUp.obrowse.ActiveRecord != null)
                    id_hd = (StartUp.obrowse.ActiveRecord.DataItem as DataRowView)["id_hd"].ToString();
                return;
            }
            if (array.Any(x => x["ss"]?.ToString() == "1"))
            {
                int num = (int)ExMessageBox.Show(322, StartupBase.SasObj, "Có hóa đơn đã được xử lý kế toán, không thể tạo lại phiếu kế toán!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return;
            }

            if (array.Length > 0)
            {


                DataTable dtList = new DataTable();
                dtList.Columns.Add("id_hd", typeof(Guid));

                foreach (var x in array)
                {
                    string s = x["id_hd"] == null ? "" : x["id_hd"].ToString().Trim();
                    if (s != "")
                    {
                        try
                        {
                            Guid g = new Guid(s);   // <-- .NET cũ dùng cách này
                            dtList.Rows.Add(g);
                        }
                        catch (Exception ex)
                        {
                            Console.WriteLine(ex.Message);
                        }
                    }
                }

                if (dtList.Rows.Count > 0)
                {

                    SqlCommand sqlCommand2 = new SqlCommand();
                    sqlCommand2.CommandText = "dbo.POImexInv_PK1";
                    sqlCommand2.CommandType = CommandType.StoredProcedure;

                    sqlCommand2.Parameters.Add("@User_id", SqlDbType.Int)
                        .Value = StartUp.m_user_id;

                    sqlCommand2.Parameters.Add("@Ma_qs", SqlDbType.VarChar)
                        .Value = "DVPKT02";

                    sqlCommand2.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar)
                    .Value = StartupBase.SasObj.M_ma_dvcs.Trim();

                    sqlCommand2.Parameters.Add("@Xu_ly", SqlDbType.Char)
                        .Value = '0';

                    SqlParameter pList = sqlCommand2.Parameters.Add(
                        "@List",
                        SqlDbType.Structured
                    );
                    pList.TypeName = "dbo.GuidList";
                    pList.Value = dtList;

                    DataSet ds = StartupBase.SasObj.ExcuteReader(sqlCommand2);

                    DataTable dataTable2 = ds.Tables[ds.Tables.Count - 1];
                    string stt_rec = dataTable2.Rows[0]["stt_rec"].ToString().Trim();

                    btnViewPhieu_Click("PK1",stt_rec);
                }

            }
        }
        private void createPN1()
        {

            if (StartUp.obrowse.ActiveRecord == null)
                return;

            if (StartUp.obrowse.DataGrid.ActiveCell != null && StartUp.obrowse.DataGrid.ActiveCell.IsInEditMode)
                StartUp.obrowse.DataGrid.ActiveCell.EndEditMode();
            StartUp.obrowse.ActiveRecord.Update();

            DataView dataView = StartUp.obrowse.DataGrid.DataSource as DataView;

            DataTable distinctValues = dataView.ToTable(true, "chon", "id_hd", "so_ct0", "ngay_ct0", "ss");

            DataRowView[] array = (from DataRowView x in distinctValues.DefaultView
                                   where (bool)x["chon"]
                                   orderby x["ngay_ct0"]
                                   select x).ToArray();
            if (ExMessageBox.Show(8003, StartupBase.SasObj, "Bạn có muốn tạo hóa đơn mua dịch vụ không?", "", MessageBoxButton.YesNo, MessageBoxImage.Asterisk, MessageBoxResult.No) == MessageBoxResult.No)
            {
                string id_hd = "";
                if (StartUp.obrowse.ActiveRecord != null)
                    id_hd = (StartUp.obrowse.ActiveRecord.DataItem as DataRowView)["id_hd"].ToString();
                return;
            }
            if (array.Any(x => x["ss"]?.ToString() == "1"))
            {
                int num = (int)ExMessageBox.Show(322, StartupBase.SasObj, "Có hóa đơn đã được xử lý kế toán, không thể tạo lại hóa đơn mua dịch vụ !", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return;
            }

            if (array.Length > 0)
            {


                DataTable dtList = new DataTable();
                dtList.Columns.Add("id_hd", typeof(Guid));

                foreach (var x in array)
                {
                    string s = x["id_hd"] == null ? "" : x["id_hd"].ToString().Trim();
                    if (s != "")
                    {
                        try
                        {
                            Guid g = new Guid(s);   // <-- .NET cũ dùng cách này
                            dtList.Rows.Add(g);
                        }
                        catch (Exception ex)
                        {
                            Console.WriteLine(ex.Message);
                        }
                    }
                }

                if (dtList.Rows.Count > 0)
                {

                    SqlCommand sqlCommand2 = new SqlCommand();
                    sqlCommand2.CommandText = "dbo.POImexInv_PN1";
                    sqlCommand2.CommandType = CommandType.StoredProcedure;

                    sqlCommand2.Parameters.Add("@User_id", SqlDbType.Int)
                        .Value = StartUp.m_user_id;

                    sqlCommand2.Parameters.Add("@Ma_qs", SqlDbType.VarChar)
                        .Value = "DVMDV02";

                    sqlCommand2.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar)
                    .Value = StartupBase.SasObj.M_ma_dvcs.Trim();

                    sqlCommand2.Parameters.Add("@Xu_ly", SqlDbType.Char)
                        .Value = '0';

                    SqlParameter pList = sqlCommand2.Parameters.Add(
                        "@List",
                        SqlDbType.Structured
                    );
                    pList.TypeName = "dbo.GuidList";
                    pList.Value = dtList;

                    DataSet ds = StartupBase.SasObj.ExcuteReader(sqlCommand2);

                    DataTable dataTable2 = ds.Tables[ds.Tables.Count - 1];
                    string stt_rec = dataTable2.Rows[0]["stt_rec"].ToString().Trim();

                    btnViewPhieu_Click("PN1", stt_rec);
                }

            }

        }
        private void createPT1()
        {

            if (StartUp.obrowse.ActiveRecord == null)
                return;

            if (StartUp.obrowse.DataGrid.ActiveCell != null && StartUp.obrowse.DataGrid.ActiveCell.IsInEditMode)
                StartUp.obrowse.DataGrid.ActiveCell.EndEditMode();
            StartUp.obrowse.ActiveRecord.Update();

            DataView dataView = StartUp.obrowse.DataGrid.DataSource as DataView;

            DataTable distinctValues = dataView.ToTable(true, "chon", "id_hd", "so_ct0", "ngay_ct0", "ss");

            DataRowView[] array = (from DataRowView x in distinctValues.DefaultView
                                   where (bool)x["chon"]
                                   orderby x["ngay_ct0"]
                                   select x).ToArray();
            if (ExMessageBox.Show(8004, StartupBase.SasObj, "Bạn có muốn tạo phiếu thu không?", "", MessageBoxButton.YesNo, MessageBoxImage.Asterisk, MessageBoxResult.No) == MessageBoxResult.No)
            {
                string id_hd = "";
                if (StartUp.obrowse.ActiveRecord != null)
                    id_hd = (StartUp.obrowse.ActiveRecord.DataItem as DataRowView)["id_hd"].ToString();
                return;
            }
            if (array.Any(x => x["ss"]?.ToString() == "1"))
            {
                int num = (int)ExMessageBox.Show(322, StartupBase.SasObj, "Có hóa đơn đã được xử lý kế toán, không thể tạo lại phiếu thu!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return;
            }

            if (array.Length > 0)
            {


                DataTable dtList = new DataTable();
                dtList.Columns.Add("id_hd", typeof(Guid));

                foreach (var x in array)
                {
                    string s = x["id_hd"] == null ? "" : x["id_hd"].ToString().Trim();
                    if (s != "")
                    {
                        try
                        {
                            Guid g = new Guid(s);   
                            dtList.Rows.Add(g);
                        }
                        catch (Exception ex)
                        {
                            Console.WriteLine(ex.Message);
                        }
                    }
                }

                if (dtList.Rows.Count > 0)
                {

                    SqlCommand sqlCommand2 = new SqlCommand();
                    sqlCommand2.CommandText = "dbo.POImexInv_PT1";
                    sqlCommand2.CommandType = CommandType.StoredProcedure;

                    sqlCommand2.Parameters.Add("@User_id", SqlDbType.Int)
                        .Value = StartUp.m_user_id;

                    sqlCommand2.Parameters.Add("@Ma_qs", SqlDbType.VarChar)
                        .Value = "PKT";

                    sqlCommand2.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar)
                    .Value = StartupBase.SasObj.M_ma_dvcs.Trim();

                    sqlCommand2.Parameters.Add("@Xu_ly", SqlDbType.Char)
                        .Value = '0';

                    SqlParameter pList = sqlCommand2.Parameters.Add(
                        "@List",
                        SqlDbType.Structured
                    );
                    pList.TypeName = "dbo.GuidList";
                    pList.Value = dtList;

                    DataSet ds = StartupBase.SasObj.ExcuteReader(sqlCommand2);

                    DataTable dataTable2 = ds.Tables[ds.Tables.Count - 1];
                    string stt_rec = dataTable2.Rows[0]["stt_rec"].ToString().Trim();

                    btnViewPhieu_Click("PT1", stt_rec);
                }

            }
        }
        private void createPNA()
        {

            if (StartUp.obrowse.ActiveRecord == null)
                return;

            if (StartUp.obrowse.DataGrid.ActiveCell != null && StartUp.obrowse.DataGrid.ActiveCell.IsInEditMode)
                StartUp.obrowse.DataGrid.ActiveCell.EndEditMode();
            StartUp.obrowse.ActiveRecord.Update();

            DataView dataView = StartUp.obrowse.DataGrid.DataSource as DataView;

            DataTable distinctValues = dataView.ToTable(true, "chon", "id_hd", "so_ct0", "ngay_ct0", "ss");

            DataRowView[] array = (from DataRowView x in distinctValues.DefaultView
                                   where (bool)x["chon"]
                                   orderby x["ngay_ct0"]
                                   select x).ToArray();
            if (ExMessageBox.Show(8005, StartupBase.SasObj, "Bạn có muốn tạo phiếu nhập hàng không?", "", MessageBoxButton.YesNo, MessageBoxImage.Asterisk, MessageBoxResult.No) == MessageBoxResult.No)
            {
                string id_hd = "";
                if (StartUp.obrowse.ActiveRecord != null)
                    id_hd = (StartUp.obrowse.ActiveRecord.DataItem as DataRowView)["id_hd"].ToString();
                return;
            }
            if (array.Any(x => x["ss"]?.ToString() == "1"))
            {
                int num = (int)ExMessageBox.Show(322, StartupBase.SasObj, "Có hóa đơn đã được xử lý kế toán, không thể tạo lại phiếu nhập hàng!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return;
            }

            if (array.Length > 0)
            {


                DataTable dtList = new DataTable();
                dtList.Columns.Add("id_hd", typeof(Guid));

                foreach (var x in array)
                {
                    string s = x["id_hd"] == null ? "" : x["id_hd"].ToString().Trim();
                    if (s != "")
                    {
                        try
                        {
                            Guid g = new Guid(s);   
                            dtList.Rows.Add(g);
                        }
                        catch (Exception ex)
                        {
                            Console.WriteLine(ex.Message);
                        }
                    }
                }

                if (dtList.Rows.Count > 0)
                {

                    SqlCommand sqlCommand2 = new SqlCommand();
                    sqlCommand2.CommandText = "dbo.POImexInv_PNA";
                    sqlCommand2.CommandType = CommandType.StoredProcedure;

                    sqlCommand2.Parameters.Add("@User_id", SqlDbType.Int)
                        .Value = StartUp.m_user_id;

                    sqlCommand2.Parameters.Add("@Ma_qs", SqlDbType.VarChar)
                        .Value = "PN01";

                    sqlCommand2.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar)
                    .Value = StartupBase.SasObj.M_ma_dvcs.Trim();

                    sqlCommand2.Parameters.Add("@Xu_ly", SqlDbType.Char)
                        .Value = '0';

                    SqlParameter pList = sqlCommand2.Parameters.Add(
                        "@List",
                        SqlDbType.Structured
                    );
                    pList.TypeName = "dbo.GuidList";
                    pList.Value = dtList;

                    DataSet ds = StartupBase.SasObj.ExcuteReader(sqlCommand2);

                    DataTable dataTable2 = ds.Tables[ds.Tables.Count - 1];
                    string stt_rec = dataTable2.Rows[0]["stt_rec"].ToString().Trim();

                    btnViewPhieu_Click("PNA", stt_rec);
                }

            }
        }
        private void createPNG()
        {

            if (StartUp.obrowse.ActiveRecord == null)
                return;

            if (StartUp.obrowse.DataGrid.ActiveCell != null && StartUp.obrowse.DataGrid.ActiveCell.IsInEditMode)
                StartUp.obrowse.DataGrid.ActiveCell.EndEditMode();
            StartUp.obrowse.ActiveRecord.Update();

            DataView dataView = StartUp.obrowse.DataGrid.DataSource as DataView;

            DataTable distinctValues = dataView.ToTable(true, "chon", "id_hd", "so_ct0", "ngay_ct0", "ss");

            DataRowView[] array = (from DataRowView x in distinctValues.DefaultView
                                   where (bool)x["chon"]
                                   orderby x["ngay_ct0"]
                                   select x).ToArray();
            if (ExMessageBox.Show(8006, StartupBase.SasObj, "Bạn có muốn tạo phiếu nhập mua xuất thẳng không?", "", MessageBoxButton.YesNo, MessageBoxImage.Asterisk, MessageBoxResult.No) == MessageBoxResult.No)
            {
                string id_hd = "";
                if (StartUp.obrowse.ActiveRecord != null)
                    id_hd = (StartUp.obrowse.ActiveRecord.DataItem as DataRowView)["id_hd"].ToString();
                return;
            }
            if (array.Any(x => x["ss"]?.ToString() == "1"))
            {
                int num = (int)ExMessageBox.Show(322, StartupBase.SasObj, "Có hóa đơn đã được xử lý kế toán, không thể tạo lại phiếu nhập mua xuất thẳng!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return;
            }

            if (array.Length > 0)
            {


                DataTable dtList = new DataTable();
                dtList.Columns.Add("id_hd", typeof(Guid));

                foreach (var x in array)
                {
                    string s = x["id_hd"] == null ? "" : x["id_hd"].ToString().Trim();
                    if (s != "")
                    {
                        try
                        {
                            Guid g = new Guid(s);  
                            dtList.Rows.Add(g);
                        }
                        catch (Exception ex)
                        {
                            Console.WriteLine(ex.Message);
                        }
                    }
                }

                if (dtList.Rows.Count > 0)
                {

                    SqlCommand sqlCommand2 = new SqlCommand();
                    sqlCommand2.CommandText = "dbo.POImexInv_PNG";
                    sqlCommand2.CommandType = CommandType.StoredProcedure;

                    sqlCommand2.Parameters.Add("@User_id", SqlDbType.Int)
                        .Value = StartUp.m_user_id;

                    sqlCommand2.Parameters.Add("@Ma_qs", SqlDbType.VarChar)
                        .Value = "PNXT2601";

                    sqlCommand2.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar)
                    .Value = StartupBase.SasObj.M_ma_dvcs.Trim();

                    sqlCommand2.Parameters.Add("@Xu_ly", SqlDbType.Char)
                        .Value = '0';

                    SqlParameter pList = sqlCommand2.Parameters.Add(
                        "@List",
                        SqlDbType.Structured
                    );
                    pList.TypeName = "dbo.GuidList";
                    pList.Value = dtList;

                    DataSet ds = StartupBase.SasObj.ExcuteReader(sqlCommand2);

                    DataTable dataTable2 = ds.Tables[ds.Tables.Count - 1];
                    string stt_rec = dataTable2.Rows[0]["stt_rec"].ToString().Trim();

                    btnViewPhieu_Click("PNG", stt_rec);
                }

            }
        }
        private void createPC1()
        {

            if (StartUp.obrowse.ActiveRecord == null)
                return;

            if (StartUp.obrowse.DataGrid.ActiveCell != null && StartUp.obrowse.DataGrid.ActiveCell.IsInEditMode)
                StartUp.obrowse.DataGrid.ActiveCell.EndEditMode();
            StartUp.obrowse.ActiveRecord.Update();

            DataView dataView = StartUp.obrowse.DataGrid.DataSource as DataView;

            DataTable distinctValues = dataView.ToTable(true, "chon", "id_hd", "so_ct0", "ngay_ct0", "ss");

            DataRowView[] array = (from DataRowView x in distinctValues.DefaultView
                                   where (bool)x["chon"]
                                   orderby x["ngay_ct0"]
                                   select x).ToArray();
            if (ExMessageBox.Show(8007, StartupBase.SasObj, "Bạn có muốn tạo phiếu chi không?", "", MessageBoxButton.YesNo, MessageBoxImage.Asterisk, MessageBoxResult.No) == MessageBoxResult.No)
            {
                string id_hd = "";
                if (StartUp.obrowse.ActiveRecord != null)
                    id_hd = (StartUp.obrowse.ActiveRecord.DataItem as DataRowView)["id_hd"].ToString();
                return;
            }
            if (array.Any(x => x["ss"]?.ToString() == "1"))
            {
                int num = (int)ExMessageBox.Show(322, StartupBase.SasObj, "Có hóa đơn đã được xử lý kế toán, không thể tạo lại phiếu chi!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return;
            }

            if (array.Length > 0)
            {


                DataTable dtList = new DataTable();
                dtList.Columns.Add("id_hd", typeof(Guid));

                foreach (var x in array)
                {
                    string s = x["id_hd"] == null ? "" : x["id_hd"].ToString().Trim();
                    if (s != "")
                    {
                        try
                        {
                            Guid g = new Guid(s);   
                            dtList.Rows.Add(g);
                        }
                        catch (Exception ex)
                        {
                            Console.WriteLine(ex.Message);
                        }
                    }
                }

                if (dtList.Rows.Count > 0)
                {

                    SqlCommand sqlCommand2 = new SqlCommand();
                    sqlCommand2.CommandText = "dbo.POImexInv_PC1";
                    sqlCommand2.CommandType = CommandType.StoredProcedure;

                    sqlCommand2.Parameters.Add("@User_id", SqlDbType.Int)
                        .Value = StartUp.m_user_id;

                    sqlCommand2.Parameters.Add("@Ma_qs", SqlDbType.VarChar)
                        .Value = "PC2602";

                    sqlCommand2.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar)
                    .Value = StartupBase.SasObj.M_ma_dvcs.Trim();

                    sqlCommand2.Parameters.Add("@Xu_ly", SqlDbType.Char)
                        .Value = '0';

                    SqlParameter pList = sqlCommand2.Parameters.Add(
                        "@List",
                        SqlDbType.Structured
                    );
                    pList.TypeName = "dbo.GuidList";
                    pList.Value = dtList;

                    DataSet ds = StartupBase.SasObj.ExcuteReader(sqlCommand2);

                    DataTable dataTable2 = ds.Tables[ds.Tables.Count - 1];
                    string stt_rec = dataTable2.Rows[0]["stt_rec"].ToString().Trim();

                    btnViewPhieu_Click("PC1", stt_rec);
                }

            }
        }
        private void createPN2()
        {

            if (StartUp.obrowse.ActiveRecord == null)
                return;

            if (StartUp.obrowse.DataGrid.ActiveCell != null && StartUp.obrowse.DataGrid.ActiveCell.IsInEditMode)
                StartUp.obrowse.DataGrid.ActiveCell.EndEditMode();
            StartUp.obrowse.ActiveRecord.Update();

            DataView dataView = StartUp.obrowse.DataGrid.DataSource as DataView;

            DataTable distinctValues = dataView.ToTable(true, "chon", "id_hd", "so_ct0", "ngay_ct0", "ss");

            DataRowView[] array = (from DataRowView x in distinctValues.DefaultView
                                   where (bool)x["chon"]
                                   orderby x["ngay_ct0"]
                                   select x).ToArray();
            if (ExMessageBox.Show(8008, StartupBase.SasObj, "Bạn có muốn tạo phiếu thanh toán tạm ứng không?", "", MessageBoxButton.YesNo, MessageBoxImage.Asterisk, MessageBoxResult.No) == MessageBoxResult.No)
            {
                string id_hd = "";
                if (StartUp.obrowse.ActiveRecord != null)
                    id_hd = (StartUp.obrowse.ActiveRecord.DataItem as DataRowView)["id_hd"].ToString();
                return;
            }
            if (array.Any(x => x["ss"]?.ToString() == "1"))
            {
                int num = (int)ExMessageBox.Show(322, StartupBase.SasObj, "Có hóa đơn đã được xử lý kế toán, không thể tạo lại phiếu thanh toán tạm ứng!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return;
            }

            if (array.Length > 0)
            {


                DataTable dtList = new DataTable();
                dtList.Columns.Add("id_hd", typeof(Guid));

                foreach (var x in array)
                {
                    string s = x["id_hd"] == null ? "" : x["id_hd"].ToString().Trim();
                    if (s != "")
                    {
                        try
                        {
                            Guid g = new Guid(s);  
                            dtList.Rows.Add(g);
                        }
                        catch (Exception ex)
                        {
                            Console.WriteLine(ex.Message);
                        }
                    }
                }

                if (dtList.Rows.Count > 0)
                {

                    SqlCommand sqlCommand2 = new SqlCommand();
                    sqlCommand2.CommandText = "dbo.POImexInv_PN2";
                    sqlCommand2.CommandType = CommandType.StoredProcedure;

                    sqlCommand2.Parameters.Add("@User_id", SqlDbType.Int)
                        .Value = StartUp.m_user_id;

                    sqlCommand2.Parameters.Add("@Ma_qs", SqlDbType.VarChar)
                        .Value = "TTTU2602";

                    sqlCommand2.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar)
                    .Value = StartupBase.SasObj.M_ma_dvcs.Trim();

                    sqlCommand2.Parameters.Add("@Xu_ly", SqlDbType.Char)
                        .Value = '0';

                    SqlParameter pList = sqlCommand2.Parameters.Add(
                        "@List",
                        SqlDbType.Structured
                    );
                    pList.TypeName = "dbo.GuidList";
                    pList.Value = dtList;

                    DataSet ds = StartupBase.SasObj.ExcuteReader(sqlCommand2);

                    DataTable dataTable2 = ds.Tables[ds.Tables.Count - 1];
                    string stt_rec = dataTable2.Rows[0]["stt_rec"].ToString().Trim();

                    btnViewPhieu_Click("PN2", stt_rec);
                }

            }
        }
    }
}
