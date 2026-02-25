using SasControls;
using SasDefine;
using SasFormReport;
using System;
using System.Data;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;

namespace TKTCNKD
{
    public partial class Gltctm15FHeader : FormFilter
    {
        private bool bResult = false;
        private string OldCode = "";

        public Gltctm15FHeader()
        {
            this.InitializeComponent();
        }

        public ActionTask Mode { get; set; }

        public string Kind { get; set; }

        private void FrmGltctm15F_Loaded(object sender, RoutedEventArgs e)
        {
        }

        public DataTable ReportDataTemplate { get; set; }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            this.bResult = true;
            this.Close();
        }

        public bool ShowDialog()
        {
            base.ShowDialog();
            return this.bResult;
        }

        protected override bool IsEnterToPassObject(object sender)
        {
            return sender is CustomTextBox || base.IsEnterToPassObject(sender);
        }


        private void txtKind_TextChanged(object sender, TextChangedEventArgs e)
        {

        }

    }
}
