using Microsoft.Win32;
using SasControls;
using SasFormBrowes;
using SasFormReport;
using System.Data;
using System.IO;
using System.Windows;

namespace TKTCNKD
{
    public partial class Glthuetk1nAF4 : FormFilter
    {
        public Glthuetk1nAF4()
        {
            this.InitializeComponent();
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            if (!HTKK.Save(this.txtPath.Text, StartUp.dsGltctm15.Tables["TT40CNKD01M2"]))
                return;
            if(StartUp.K_ky_tinh_thue.ToString().Trim() != "NAM")
            {
                //if (!HTKK.Save_BK(this.txtPath_bk.Text, StartUp.dsGltctm15.Tables["TT40CNKD01M2"]))
                //    return;
                if (!HTKK.Save_PL(this.txtPath_pl.Text, StartUp.dsGltctm15.Tables["TT40CNKD01M22"]))
                    return;
            }    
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

        private void ButtonBk_Click(object sender, RoutedEventArgs e)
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
            this.txtPath_bk.Text = saveFileDialog.FileName;
        }

        private void Buttonpl_Click(object sender, RoutedEventArgs e)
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
            this.txtPath_bk.Text = saveFileDialog.FileName;
        }

        private void FrmGlthuetk1nAF4_Loaded(object sender, RoutedEventArgs e)
        {
            string htkkurl = StartupBase.SasObj.GetOption("K_XML").ToString();
            if (!string.IsNullOrEmpty(htkkurl))
            {
                htkkurl = htkkurl + "\\" + StartUp.M_MA_SO_THUE + "\\HEADER.xml";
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
                MessageBox.Show("Không tìm thấy file HEADER.xml cấu hình");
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
                        maCQTQL = "CQTQL" + r["value"].ToString();
                    }
                    if (r["propertyinfo"].ToString().Trim().ToLower().Equals("mst"))
                    {
                        mst = r["value"].ToString();
                    }
                }
            }

            this.txtPath.Text = (StartUp.K_XML.Substring(StartUp.K_XML.Length - 1, 1).Equals("\\") ? StartUp.K_XML : StartUp.K_XML + "\\") + mst + "\\" + string.Format("01_CNKD_TT40_{0}_{1}_253.xml", maCQTQL, GetKyTinhThue());
            if(StartUp.K_ky_tinh_thue != "NAM")
            {
                this.txtPath_bk.Text = (StartUp.K_XML.Substring(StartUp.K_XML.Length - 1, 1).Equals("\\") ? StartUp.K_XML : StartUp.K_XML + "\\") + mst + "\\" + string.Format("01_1_CNKD_TT40_{0}_{1}_253.xml", maCQTQL, GetKyTinhThue());
                this.txtPath_pl.Text = (StartUp.K_XML.Substring(StartUp.K_XML.Length - 1, 1).Equals("\\") ? StartUp.K_XML : StartUp.K_XML + "\\") + mst + "\\" + string.Format("01_3_CNKD_TT40_{0}_{1}_253.xml", maCQTQL, GetKyTinhThue());
                this.txtPath_bk.Visibility = Visibility.Visible;
                this.btnbk.Visibility = Visibility.Visible;
                this.lblPath_bk.Visibility = Visibility.Visible;
                this.btnpl.Visibility = Visibility.Visible;
                this.lblPath_pl.Visibility = Visibility.Visible;
            }    
            else 
            {
                this.txtPath_bk.Text = "";
                this.txtPath_bk.Visibility = Visibility.Hidden;
                this.btnbk.Visibility = Visibility.Hidden;
                this.lblPath_bk.Visibility = Visibility.Hidden;
                this.btnpl.Visibility = Visibility.Hidden;
                this.lblPath_pl.Visibility = Visibility.Hidden;
            }
            SysFunc.LoadIcon((Window)this);
        }

        private string GetKyTinhThue()
        {
            switch(StartUp.K_ky_tinh_thue)
            {
                case "NAM":
                    return string.Format("{0:0000}", StartUp._nam) + "_" + string.Format("{0:00}", StartUp._ngay_ct1.Month) + string.Format("{0:0000}", StartUp._ngay_ct1.Year) + "_" + string.Format("{0:00}", StartUp._ngay_ct2.Month) + string.Format("{0:0000}", StartUp._ngay_ct2.Year);
                case "QUY":
                    return string.Format("Q{0:00}{1:0000}", StartUp._quy, StartUp._nam) + "_" + string.Format("{0:00}", StartUp._ngay_ct1.Month) + string.Format("{0:0000}", StartUp._ngay_ct1.Year)+"_" + string.Format("{0:00}", StartUp._ngay_ct2.Month) + string.Format("{0:0000}", StartUp._ngay_ct2.Year);
                case "THANG":
                    return string.Format("{0:00}", StartUp._ngay_ct1.Month) + string.Format("{0:0000}", StartUp._ngay_ct1.Year);
                case "NGAY":
                    return string.Format("{0:00}", StartUp._ngay_ct1.Day) + string.Format("{0:00}", StartUp._ngay_ct1.Month) + string.Format("{0:0000}", StartUp._ngay_ct1.Year);
                default:
                    return "";
            }    
        }
    }
}
