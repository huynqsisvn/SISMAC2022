using Infragistics.Windows.DataPresenter;
using SasControls;
using SasFormBrowes;
using System;
using System.Collections;
using System.Data;
using System.Data.SqlClient;
using System.Windows;
using System.Windows.Input;

namespace Glthuebk2TT119
{
    public partial class FrmMATCTHUE : FormList
    {
        public string strMatc = string.Empty;
        public bool isOk = false;
        private DataTable dtDMTCTHUE;

        public FrmMATCTHUE()
        {
            this.InitializeComponent();
        }

        public FrmMATCTHUE(string txtMatc)
        {
            this.InitializeComponent();
            SysFunc.LoadIcon((Window)this);
            this.strMatc = txtMatc;
        }

        private void FormDMMATC_Loaded(object sender, RoutedEventArgs e)
        {
            SqlCommand sqlcmd = new SqlCommand();
            sqlcmd.CommandText = "Select Cast(0 as bit) is_check, ma_thue, ten_thue, ten_thue2 From dmthue order by ma_thue";
            this.dtDMTCTHUE = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0];
            string strMatc = this.strMatc;
            char[] chArray = new char[1] { ',' };
            foreach (string str in strMatc.Split(chArray))
            {
                for (int index = 0; index < this.dtDMTCTHUE.Rows.Count; ++index)
                {
                    if (this.dtDMTCTHUE.Rows[index]["ma_thue"].ToString().Trim().Equals(str.Trim().ToString()))
                        this.dtDMTCTHUE.Rows[index]["is_check"] = (object)"True";
                }
            }
            if (StartupBase.M_LAN == "V")
            {
                this.GrdMaTCThue.FieldLayouts[0].Fields["ten_thue2"].Visibility = Visibility.Collapsed;
                this.GrdMaTCThue.FieldLayouts[0].Fields["ten_thue2"].Width = new FieldLength?(new FieldLength(0.0));
            }
            else
            {
                this.GrdMaTCThue.FieldLayouts[0].Fields["ten_thue"].Visibility = Visibility.Collapsed;
                this.GrdMaTCThue.FieldLayouts[0].Fields["ten_thue"].Width = new FieldLength?(new FieldLength(0.0));
                this.Title = "Tax rate list";
            }
            this.GrdMaTCThue.DataSource = (IEnumerable)this.dtDMTCTHUE.DefaultView;
        }

        private void FormDMMATC_Closed(object sender, EventArgs e)
        {
            this.strMatc = "";
            for (int index = 0; index < this.dtDMTCTHUE.DefaultView.Count; ++index)
            {
                if (this.dtDMTCTHUE.DefaultView[index]["is_check"].ToString().Trim().Equals("True"))
                {
                    this.strMatc += ", ";
                    this.strMatc += this.dtDMTCTHUE.DefaultView[index]["ma_thue"].ToString().Trim();
                }
            }
            if (this.strMatc.Length <= 2)
                return;
            this.strMatc = this.strMatc.Substring(2, this.strMatc.Length - 2);
        }

        private void FormDMMATC_PreviewKeyUp(object sender, KeyEventArgs e)
        {
        }

        private void FormDMMATC_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (Keyboard.Modifiers == ModifierKeys.Control && e.Key == Key.A)
            {
                for (int index = 0; index < this.dtDMTCTHUE.DefaultView.Count; ++index)
                    this.dtDMTCTHUE.Rows[index]["is_check"] = (object)"True";
            }
            if (Keyboard.Modifiers == ModifierKeys.Control && e.Key == Key.U)
            {
                for (int index = 0; index < this.dtDMTCTHUE.DefaultView.Count; ++index)
                    this.dtDMTCTHUE.Rows[index]["is_check"] = (object)"False";
            }
            if (e.Key != Key.Space)
                return;
            DataRecord activeRecord = this.GrdMaTCThue.ActiveRecord as DataRecord;
            if (activeRecord != null)
            {
                if (this.dtDMTCTHUE.Rows[activeRecord.Index]["is_check"].ToString().Trim().Equals("True"))
                    this.dtDMTCTHUE.Rows[activeRecord.Index]["is_check"] = (object)"False";
                else
                    this.dtDMTCTHUE.Rows[activeRecord.Index]["is_check"] = (object)"True";
            }
        }

        private void ConfirmGridView_OnOk(object sender, RoutedEventArgs e)
        {
            this.isOk = true;
            this.Close();
        }
    }
}
