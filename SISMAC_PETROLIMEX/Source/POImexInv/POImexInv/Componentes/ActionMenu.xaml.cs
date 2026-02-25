using Microsoft.Win32;
using SasControls;
using SasFormBrowes;
using SmImexInv;
using System;
using System.Collections;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace POImexInv.Componentes
{
    public partial class ActionMenu : ContextMenu
    {

        public ActionMenu()
        {
            this.InitializeComponent();
            this.AddHandler(MenuItem.ClickEvent, (Delegate)new RoutedEventHandler(this.mnu_OnClicked));
        }

        private void mnu_Loaded(object sender, RoutedEventArgs e)
        {
            if (StartupBase.M_LAN == "V")
                return;
            foreach (MenuItem menuItem in (IEnumerable)this.Items)
            {
                string name = menuItem.Name;
                if (!(name == "mnuLogin"))
                {
                    if (!(name == "mnuLayDL"))
                    {
                        if (!(name == "mnuKtr"))
                        {
                            if (name == "mnuUpload")
                                menuItem.Header = (object)"Update PDF";
                        }
                        else
                            menuItem.Header = (object)"Check saler info";
                    }
                    else
                        menuItem.Header = (object)"Get data";
                }
                else
                    menuItem.Header = (object)"Login system";
            }
        }

        private void mnu_OnClicked(object sender, RoutedEventArgs e)
        {
            MenuItem originalSource = e.OriginalSource as MenuItem;
            if (originalSource == null)
                return;
            string name = originalSource.Name;
            if (!(name == "mnuLogin"))
            {
                if (!(name == "mnuLayDL"))
                {
                    if (!(name == "mnuKtr"))
                    {
                        if (!(name == "mnuUpload") || (StartUp.obrowse == null || StartUp.obrowse.ActiveRecord == null))
                            return;
                        string str = (StartUp.obrowse.ActiveRecord.DataItem as DataRowView)["id_hd"].ToString().Trim();
                        if (str == "")
                            return;
                        string pdf = ActionMenu.GetPDF();
                        if (string.IsNullOrEmpty(pdf))
                            return;
                        try
                        {
                            SqlCommand cmd = new SqlCommand("EXEC POImexInv_UploadFile @Id_hd, @File_name, @File_type, @Hash_code, @File_contain");
                            string md5HashFromFile = SisConverts.GetMD5HashFromFile(pdf);
                            cmd.Parameters.Add("@Id_hd", SqlDbType.VarChar).Value = str;
                            cmd.Parameters.Add("@File_name", SqlDbType.NVarChar).Value = Path.GetFileName(pdf);
                            cmd.Parameters.Add("@File_type", SqlDbType.VarChar).Value = "3";
                            cmd.Parameters.Add("@Hash_code", SqlDbType.VarChar).Value = md5HashFromFile;
                            cmd.Parameters.Add("@File_contain", SqlDbType.Image).Value = File.ReadAllBytes(pdf);
                            StartupBase.SasObj.ExcuteNonQuery(cmd);
                        }
                        catch (Exception ex)
                        {
                        }
                    }
                    else
                    {
                        if (StartUp.obrowse == null || StartUp.obrowse.ActiveRecord == null)
                            return;
                        string str = StartUp.obrowse.ActiveRecord.Cells["mst_ban"].Value.ToString().Trim();
                        if (str == "")
                            return;
                        Point _localtion = new Point(SystemParameters.PrimaryScreenWidth / 2.0 - 325.0, SystemParameters.PrimaryScreenHeight / 2.0 - 191.0);
                        DataTable infoMst = SisTCT.Util.getInfoMST(str);
                        if (infoMst == null)
                            return;
                        SisTCT.FrmMstInfo frmMstInfo = new SisTCT.FrmMstInfo(_localtion, str, infoMst);
                        frmMstInfo.Title = StartupBase.M_LAN == "V" ? "Thong tin nguoi ban" : "Seller info";
                        frmMstInfo.ShowDialog();
                    }
                }
                else
                {
                    new FrmLayDLTCT().ShowDialog();
                    StartUp.Refresh();
                }
            }
            else
            {
                bool? nullable = new FrmLogin().ShowDialog();
                bool flag = true;
                if (!(nullable.GetValueOrDefault() == flag & nullable.HasValue))
                    return;
                int num = (int)ExMessageBox.Show(208, StartupBase.SasObj, "Đăng nhập thành công!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk, MessageBoxResult.OK);
            }
        }

        internal static string GetPDF()
        {
            OpenFileDialog openFileDialog = new OpenFileDialog();
            openFileDialog.Multiselect = true;
            openFileDialog.Filter = "PDF files (*.pdf)|*.pdf";
            openFileDialog.DefaultExt = "*.pdf";
            openFileDialog.RestoreDirectory = true;
            openFileDialog.Multiselect = false;
            bool? nullable = openFileDialog.ShowDialog();
            bool flag = true;
            if (!(nullable.GetValueOrDefault() == flag & nullable.HasValue))
                return "";
            return openFileDialog.FileName;
        }
    }
}