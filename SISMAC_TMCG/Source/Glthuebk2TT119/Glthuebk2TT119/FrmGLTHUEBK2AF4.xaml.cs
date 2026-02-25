using Microsoft.Win32;
using SasControls;
using SasFormReport;
using System;
using System.IO;
using System.Windows;

namespace Glthuebk2TT119
{
    public partial class FrmGLTHUEBK2AF4 : FormFilter
    {
        private bool isOk = false;

        public FrmGLTHUEBK2AF4()
        {
            this.InitializeComponent();
        }

        private void _FrmGLTHUEBK2AF4_Loaded(object sender, RoutedEventArgs e)
        {
            this.txtPath.Text = StartUp.K_XML + string.Format("01_1_GTGT_{0}{1:0000}.xml", (object)this.GetQui(), (object)StartUp.ngay_ct2.Year);
            this.txtPath.Focus();
        }

        private string GetQui()
        {
            if (StartUp.ngay_ct1.Month == StartUp.ngay_ct2.Month)
                return string.Format("{0:00}", (object)StartUp.ngay_ct2.Month);
            switch (StartUp.ngay_ct2.Month)
            {
                case 3:
                    return string.Format("Q{0:00}", (object)1);
                case 6:
                    return string.Format("Q{0:00}", (object)2);
                case 9:
                    return string.Format("Q{0:00}", (object)3);
                default:
                    return string.Format("Q{0:00}", (object)4);
            }
        }

        private void Button_Click(object sender, RoutedEventArgs e)
        {
            SaveFileDialog saveFileDialog = new SaveFileDialog();
            saveFileDialog.OverwritePrompt = false;
            saveFileDialog.AddExtension = true;
            saveFileDialog.DefaultExt = "xml";
            saveFileDialog.Filter = "File HTKK (*.Xml)|*.xml";
            saveFileDialog.FileName = this.txtPath.Text;
            bool? nullable = saveFileDialog.ShowDialog();
            if ((!nullable.GetValueOrDefault() ? 0 : (nullable.HasValue ? 1 : 0)) == 0)
                return;
            this.txtPath.Text = saveFileDialog.FileName;
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            string path = this.txtPath.Text.Trim();
            if (string.IsNullOrEmpty(path) || File.Exists(path) && ExMessageBox.Show(2615, StartupBase.SasObj, "Tập tin [" + path + "] đã tồn tại, có ghi đè không?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                return;
            this.isOk = HTKK.Save(this.txtPath.Text, StartUp.dsReport.Tables["tbDetail"].DefaultView.ToTable(), "#");
            if (this.isOk)
            {
                this.Close();
            }
            else
            {
                this.txtPath.Focus();
                this.txtPath.SelectAll();
            }
        }

        private void _FrmGLTHUEBK2AF4_Closed(object sender, EventArgs e)
        {
            if (!this.isOk)
                return;
            int num = (int)ExMessageBox.Show(2620, StartupBase.SasObj, "Chương trình đã thực hiện xong!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
        }

        private void grdConfirm_OnCancel(object sender, RoutedEventArgs e)
        {
            this.isOk = false;
            this.Close();
        }
    }
}
