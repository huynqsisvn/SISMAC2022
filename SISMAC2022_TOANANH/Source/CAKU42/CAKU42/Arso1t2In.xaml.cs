using SasControls;
using SasFormBrowes;
using System;
using System.Windows;
using System.Windows.Input;

namespace CAKU42
{
    public partial class Arso1t2In : Form
    {
        public Arso1t2In()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.GridSearch.LocalSasObj = StartupBase.SasObj;
            this.GridSearch.ReportGroupName = StartUp.drCommandInfo["rep_file"].ToString();
            this.GridSearch.DSource = StartUp.DsReport;
        }

        private void Form_Loaded(object sender, RoutedEventArgs e)
        {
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

        private void btnin_Click(object sender, RoutedEventArgs e)
        {
            if (this.txtNgay_ms.dValue != new DateTime())
                StartUp.DsReport.Tables["tbInfo"].Rows[0]["ngay_ms"] = (object)this.txtNgay_ms.dValue;
            this.GridSearch.V_In((short)1);
            this.Close();
        }

        private void GridSearch_ReportPreviewMouseDoubleClick(object sender, MouseButtonEventArgs e)
        {
            if (this.txtNgay_ms.dValue != new DateTime())
                StartUp.DsReport.Tables["tbInfo"].Rows[0]["ngay_ms"] = (object)this.txtNgay_ms.dValue;
            this.GridSearch.V_Xem();
        }
    }
}
