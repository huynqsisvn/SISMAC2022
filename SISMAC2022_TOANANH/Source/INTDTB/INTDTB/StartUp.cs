using SasControls;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Collections;
using System.Data;
using System.Data.SqlClient;
using System.Windows;
using System.Windows.Media;

namespace INTDTB
{    public class StartUp : StartupBase
    {
        public static string m_ngay_ms = string.Empty;
        public static DataSet dsglso1 = new DataSet();
        private static int KindStyleReport = -1;
        public static string TableList = "v_ct84";
        public static string Title = "";
        public static DataRow CommandInfo;
        public static DateTime M_ngay_ct0;
        public static string M_IP_TIEN;
        public static string M_IP_TIEN_NT;
        public static string M_ma_nt0;
        private static FrmINTDTB _Form;
        private static SasFormBrowes.FormBrowse oBrowse;
        private static SqlCommand cmd;
        public override void Run()
        {
            StartupBase.Namespace = "INTDTB";
            StartUp.M_ma_nt0 = StartupBase.SasObj.GetOption("M_MA_NT0").ToString();
            StartUp.M_ngay_ct0 = (DateTime)StartupBase.SasObj.GetSysvar("M_NGAY_KY1");
            StartUp.m_ngay_ms = StartupBase.SasObj.GetSysvar("M_NGAY_MS") == null ? "" : (!((DateTime)StartupBase.SasObj.GetSysvar("M_NGAY_MS") == new DateTime()) ? ((DateTime)StartupBase.SasObj.GetSysvar("M_NGAY_MS")).Date.ToShortDateString() : "");
            StartUp.M_IP_TIEN = StartupBase.SasObj.GetOption("M_IP_TIEN").ToString();
            StartUp.M_IP_TIEN_NT = StartupBase.SasObj.GetOption("M_IP_TIEN_NT").ToString();
            StartUp.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
            StartUp.Title = SysFunc.Cat_Dau(StartUp.CommandInfo["title"].ToString());
            if (StartupBase.M_LAN != "V")
                StartUp.Title = SysFunc.Cat_Dau(StartUp.CommandInfo["title2"].ToString());
            if (StartUp.CommandInfo == null)
                return;
            StartUp._Form = new FrmINTDTB();
            SysFunc.LoadIcon((Window)StartUp._Form);
            StartUp._Form.Title = StartUp.Title;
            StartUp._Form.ShowDialog();
        }

        public static void CallReport(
          bool isFirstLoad,      
          object tu_ngay,
          object den_ngay,
          int mau_bc)
        {
            if (isFirstLoad)
            {
                string str = StartUp.CommandInfo["store_proc"].ToString();
                string tableShow = StartUp.GetTableShow(mau_bc);
                StartUp.KindStyleReport = mau_bc;
                StartUp.cmd = new SqlCommand("EXEC @store @ngay_ct1, @ngay_ct2");
                StartUp.cmd.Parameters.Add("@store", SqlDbType.VarChar).Value = (object)str;
                StartUp.cmd.Parameters.Add("@ngay_ct1", SqlDbType.VarChar).Value = string.IsNullOrEmpty(tu_ngay.ToString()) ? (object)"" : (object)string.Format("{0:yyyyMMdd}", tu_ngay);
                StartUp.cmd.Parameters.Add("@ngay_ct2", SqlDbType.VarChar).Value = string.IsNullOrEmpty(den_ngay.ToString()) ? (object)"" : (object)string.Format("{0:yyyyMMdd}", den_ngay);
            
                DataTable table1 = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[0];
                table1.TableName = "tbMain";          
                StartUp.dsglso1.Tables.Add(table1.Copy());
                StartUp.oBrowse = new SasFormBrowes.FormBrowse(StartupBase.SasObj, table1.DefaultView, tableShow);
                StartUp.oBrowse.F7 += new SasFormBrowes.FormBrowse.GridKeyUp_F7(StartUp.oBrowse_F7);
                StartUp.oBrowse.CTRL_R += new SasFormBrowes.FormBrowse.GridKeyUp_CTRL_R(StartUp.oBrowse_CTRL_R);
                StartUp.oBrowse.frmBrw.oBrowse.FieldSettings.AllowEdit = new bool?(false);
                StartUp.oBrowse.SetRowColorByTag("color_tag", "1", Colors.Green, false);
                StartUp.oBrowse.SetRowColorByTag("color_tag", "2", Colors.Yellow, false);
                StartUp.oBrowse.SetRowColorByTag("color_tag", "3", Colors.Red, false);
                StartUp.oBrowse.SetRowColorByTag("color_tag", "4", Colors.Violet, false);

            }
            else
            {
                StartUp.dsglso1.Tables.Remove("tbMain");      
                DataTable table1 = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[0].Copy();             
                table1.TableName = "tbMain";           
                StartUp.oBrowse.frmBrw.oBrowse.DataSource = (IEnumerable)table1.Copy().DefaultView;
                StartUp.dsglso1.Tables.Add(table1);   
                StartUp.oBrowse.frmBrw.oBrowse.FieldLayouts[0].SummaryDefinitions.Clear();
                StartUp.oBrowse.UpdateSumaryFields();
            }
           
            StartUp.oBrowse.frmBrw.LanguageID = "INTDTBBrowse";
            StartUp.oBrowse.ShowDialog();
            StartUp._Form.Close();
        }
   
        private static void oBrowse_CTRL_R(object sender, EventArgs e)
        {
            int mau_bc = 0;
            if (StartUp._Form.cbmau_bc.Value.ToString().Equals("1"))
                mau_bc = 1;
            StartUp.CallReport(false,  StartUp._Form.txtngay_ct1.Value, StartUp._Form.txtngay_ct2.Value, mau_bc);
        }

        private static void oBrowse_Esc(object sender, EventArgs e)
        {
        }

        private static void oBrowse_F7(object sender, EventArgs e)
        {
            ReportManager reportManager = new ReportManager(StartupBase.SasObj, StartUp.CommandInfo["rep_file"].ToString(), StartUp.KindStyleReport);
            if (!StartUp.dsglso1.Tables["tbMain"].Columns.Contains("pageIndex"))
                StartUp.dsglso1.Tables["tbMain"].Columns.Add("pageIndex", typeof(int));
            reportManager.Preview(StartUp.dsglso1);
        }

        private static string GetTableShow(int mau_bc)
        {
            string empty = string.Empty;
            switch (StartupBase.M_LAN)
            {
                case "V":
                    switch (mau_bc)
                    {
                        case 0:
                            empty = StartUp.CommandInfo["Vbrowse1"].ToString();
                            break;
                        case 1:
                            empty = StartUp.CommandInfo["Vbrowse2"].ToString();
                            break;
                    }
                    break;
                default:
                    switch (mau_bc)
                    {
                        case 0:
                            empty = StartUp.CommandInfo["Ebrowse1"].ToString();
                            break;
                        case 1:
                            empty = StartUp.CommandInfo["Ebrowse2"].ToString();
                            break;
                    }
                    break;
            }
            return empty;
        }

        private static Decimal DecimalTryParse(object value)
        {
            Decimal result = new Decimal(0);
            if (value != null)
                Decimal.TryParse(value.ToString(), out result);
            return result;
        }
    }
}
