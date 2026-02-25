using SasControls;
using SasDefine;
using SasFormBrowes;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Reflection;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace TKTCNKD
{
    public partial class Gltctm15Mau : Form
    {
        public string mau = "";

        public Gltctm15Mau()
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            if (StartUp.TT40CNKD01 == null)
                return;
            StartUp.TT40CNKD01.DefaultView.Sort = "page_order";
            this.DataContext = StartUp.TT40CNKD01.DefaultView;
        }

        public Gltctm15Mau(string mau)
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            if (StartUp.TT40CNKD01 == null)
                return;
            StartUp.TT40CNKD01.DefaultView.Sort = "page_order";
            this.DataContext = StartUp.TT40CNKD01.DefaultView;
            this.mau = mau;
        }

        private void frmGltctm15Mau_Loaded(object sender, RoutedEventArgs e)
        {
        }

        private void Gltctm15Mau_PreviewMouseDown(object sender, MouseButtonEventArgs e)
        {
            ListBox listBox = sender as ListBox;
            if (e.ClickCount < 2 || listBox == null || listBox.SelectedItem == null)
                return;
            new Gltctm15Edit().Edit(listBox.SelectedItem as DataRowView);
            string cmdText = "SELECT rtrim(page_order) + '. ' +title as chi_tieu,rtrim(page_order) + '. ' +title2 as chi_tieu2, page_order, page, dbf_mau, [order], field, field2, title, title2, [procedure], aolddata, aresult, f2, f3, f4, f8, report FROM TT40CNKD01 ORDER BY page_order";
            StartUp.TT40CNKD01 = StartupBase.SasObj.ExcuteReader(new SqlCommand(cmdText)).Tables[0];
            this.DataContext = StartUp.TT40CNKD01.DefaultView;
        }

        private void Call(DataRowView item)
        {
            if (item == null)
                return;
            string[] strArray = item["procedure"].ToString().Split(';');
            if (strArray.Length < 3)
                return;
            string str = strArray[0].Trim();
            string name1 = strArray[1].Trim();
            string name2 = strArray[2].Trim();
            StartupBase.SasObj.SynchroFile(".", str);
            try
            {
                Assembly.LoadFrom(str).GetType(name1).GetMethod(name2).Invoke((object)null, new object[3]
                {
                  StartupBase.SasObj,
                  ActionTask.Edit,
                  item
                });
            }
            catch (Exception ex)
            {
            }
        }

        public void View(DataRowView item, string page)
        {
            if (StartUp.TT40CNKD01 == null)
                return;
            StartUp.TT40CNKD01.DefaultView.Sort = nameof(page);
            DataRowView[] rows = StartUp.TT40CNKD01.DefaultView.FindRows(page);
            StartUp.TT40CNKD01.DefaultView.Sort = "page_order";
            if (!((IEnumerable<DataRowView>)rows).Any<DataRowView>())
                return;
            string proItem = rows[0]["f2"].ToString();
            Gltctm15Edit.Call(ActionTask.View, item, proItem);
        }
    }
}
