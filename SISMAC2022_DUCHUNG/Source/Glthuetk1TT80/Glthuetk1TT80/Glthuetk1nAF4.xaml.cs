using Microsoft.Win32;
using SasControls;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Data;
using System.IO;
using System.Windows;
using System.Xml;

namespace Glthuetk1TT80
{
    public partial class Glthuetk1nAF4 : FormFilter
    {
        public Glthuetk1nAF4()
        {
            this.InitializeComponent();
        }
        string plk43url = "";
        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if (!HTKK.Save(this.txtPath.Text, plk43url, StartUp.dtGlthuetk1TT80, StartUp.TT88PL43, this.txtPs.Text.Trim() == "1"))
                return;
            int num = (int)ExMessageBox.Show(3100, StartupBase.SasObj, "Chương trình đã thực hiện xong!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            this.Close();
        }

        private void Button_Click(object sender, RoutedEventArgs e)
        {
            SaveFileDialog saveFileDialog = new SaveFileDialog();
            string directoryName = Path.GetDirectoryName(this.txtPath.Text);
            if (Directory.Exists(directoryName))
                Directory.SetCurrentDirectory(directoryName);
            saveFileDialog.OverwritePrompt = false;
            saveFileDialog.AddExtension = true;
            saveFileDialog.DefaultExt = "xml";
            saveFileDialog.Filter = "File HTKK (*.Xml)|*.xml";
            saveFileDialog.FileName = Path.GetFileName(this.txtPath.Text);
            bool? nullable = saveFileDialog.ShowDialog();
            if ((!nullable.GetValueOrDefault() ? 0 : (nullable.HasValue ? 1 : 0)) == 0)
                return;
            this.txtPath.Text = saveFileDialog.FileName;
        }

        private void FrmGlthuetk1nAF4_Loaded(object sender, RoutedEventArgs e)
        {
            string htkkurl = StartupBase.SasObj.GetOption("K_XML").ToString();          
            if (!string.IsNullOrEmpty(htkkurl))
            {
                htkkurl = htkkurl + "\\" + StartUp.M_MST + "\\HEADER.xml";
            }
            else
            {
                htkkurl = @"C:\Program Files (x86)\HTKK\DataFiles\" + StartUp.M_MST + "\\HEADER.xml";
            }
            try
            {
                StartUp.htkkDS = new DataSet();
                StartUp.htkkDS.ReadXml(htkkurl);               
            }
            catch
            {
                MessageBox.Show("Không tìm thấy file cấu hình");
            }
            string maCQTQL = "";
            string mst = "";
            DataTable tblTmp = StartUp.htkkDS.Tables[3];
            foreach (DataRow r in tblTmp.Rows)
            {
                if (!string.IsNullOrEmpty(r["propertyinfo"].ToString()))
                {
                    if (r["propertyinfo"].ToString().Trim().ToLower().Equals("macqtnoinop"))
                    {
                        maCQTQL = r["value"].ToString();                       
                    }
                    if (r["propertyinfo"].ToString().Trim().ToLower().Equals("mst"))
                    {
                        mst = r["value"].ToString();                       
                    }
                }
            }
         
            this.txtPs.Text = "1";
            this.txtPs.Focus();          
            int nam2 = StartUp.Nam2;
          
            this.txtPath.Text = (StartUp.K_XML.Substring(StartUp.K_XML.Length - 1, 1).Equals("\\") ? StartUp.K_XML : StartUp.K_XML + "\\") +  mst + "\\"  + string.Format("01_GTGT_TT80_CQTQL"+ maCQTQL + "_00_{0}{1:0000}_251.xml", (object)this.GetQui(), (object)nam2);

            if(((int)StartUp.dtFilter.Rows[0]["ky1"] >= 7 && nam2 >= 2023) || ((int)StartUp.dtFilter.Rows[0]["quy"] >= 3 && nam2 >= 2023))
            {
                plk43url = (StartUp.K_XML.Substring(StartUp.K_XML.Length - 1, 1).Equals("\\") ? StartUp.K_XML : StartUp.K_XML + "\\") + mst + "\\" + string.Format("01_9_MGT_GTGT_TT80_CQTQL" + maCQTQL + "_00_{0}{1:0000}_268.xml", (object)this.GetQui(), (object)nam2);
            }
            else
            {
                plk43url = (StartUp.K_XML.Substring(StartUp.K_XML.Length - 1, 1).Equals("\\") ? StartUp.K_XML : StartUp.K_XML + "\\") + mst + "\\" + string.Format("01_8_MGT_GTGT_TT80_CQTQL" + maCQTQL + "_00_{0}{1:0000}_251.xml", (object)this.GetQui(), (object)nam2);
            }
            
            SysFunc.LoadIcon((Window)this);
        }
      
        private string GetQui()
        {
            if (Convert.ToBoolean(StartUp.dtFilter.Rows[0]["loaitkquy"]))
            {
                return string.Format("Q{0:00}", (object)StartUp.dtFilter.Rows[0]["quy"]);
            }
            else
            {
                return string.Format("{0:00}", (object)StartUp.dtFilter.Rows[0]["ky1"]);
            }
        }       
    }
}
