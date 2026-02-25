using SasControls;
using SisTCT;
using SmImexInv;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Windows;
using System.Windows.Controls;

namespace POImexInv.Componentes
{
    public partial class InfoKiemTra : GridLayout
    {
        private FrmMain _owner = (FrmMain)null;

        public InfoKiemTra()
        {
            this.InitializeComponent();
        }

        private FrmMain Owner
        {
            get
            {
                if (this._owner == null)
                    this._owner = (FrmMain)Window.GetWindow((DependencyObject)this);
                return this._owner;
            }
        }

        private DataRowView Data
        {
            get
            {
                return this.DataContext as DataRowView;
            }
        }

        private void btnDinhkem_Click(object sender, RoutedEventArgs e)
        {
        }

        private void DocBox_OnDownload(object sender, EventArgs e)
        {
            //Hddv.SaveFile(SisConverts.ToInt((sender as TextBlock).Tag));
        }

        private void DocBox_OnDelete(object sender, EventArgs e)
        {
            TextBlock textBlock = sender as TextBlock;
            List<int> intList = new List<int>();
            List<string> stringList = new List<string>();
            foreach (TextBlock child in (textBlock.Parent as StackPanel).Children)
            {
                if (child != null && child.Tag != null && !string.IsNullOrEmpty(child.Text) && textBlock != child)
                {
                    intList.Add(SisConverts.ToInt(child.Tag));
                    stringList.Add(child.Text.Trim().Trim('\r').Trim(','));
                }
            }
            this.Data["doc_ids"] = (object)string.Join("\r", intList.Select(x => x.ToString()).ToArray());
            this.Data["doc_files"] = (object)string.Join("\r", stringList.ToArray());
        }

        private void DocBox_OnShow(object sender, EventArgs e)
        {
            //Hddv.ShowFile(SisConverts.ToInt((sender as TextBlock).Tag));
        }
    }
}
