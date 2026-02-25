using Infragistics.Windows.DataPresenter;
using SasControls;
using SasFormBrowes;
using SasLib;
using System;
using System.Collections.ObjectModel;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Windows;

namespace Arttpbtnkhac
{
    public class StartUp : StartupBase
    {
        private ArttpbtnkhacView view = (ArttpbtnkhacView)null;
        public static string M_Ma_nt0 = "VND";
        public static string Language = "V";
        public static string Title = "";
        public static string M_IP_TIEN_NT = "#,0.00";
        public static string M_IP_TIEN = "#,0";
        public static string M_IP_GIA_NT = "#,0.00";
        public static string M_IP_GIA = "#,0";
        public static string M_IP_TY_GIA = "-#,0.00";
        public static string M_PB_DVCS_CK = "0";
        public static string Ma_nt = "";
        private DataRow drCommandInfo;
        public static SqlCommand CmdQuery;
        public static DateTime M_ngay_ct0;
        public static string[] Procedure;
        public static int pbtien = 1;

        public static DataTable dtCTPBTNK = null;
        public override void Run()
        {
            StartupBase.Namespace = "Arttpbtnkhac";
            this.Show(StartupBase.Menu_Id);
        }

        //static StartUp()
        //{
        //    try
        //    {
        //        RemotingClient.InitClientRemoteObject(ref StartupBase.SasObj);
        //        StartUp.M_IP_TIEN_NT = StartupBase.SasObj.GetOption(nameof(M_IP_TIEN_NT)).ToString() ?? "";
        //        StartUp.M_IP_TIEN = StartupBase.SasObj.GetOption(nameof(M_IP_TIEN)).ToString() ?? "";
        //        StartUp.M_IP_TY_GIA = StartupBase.SasObj.GetOption(nameof(M_IP_TY_GIA)).ToString() ?? "";
        //        StartUp.M_Ma_nt0 = StartupBase.SasObj.GetOption("M_MA_NT0").ToString();
        //        StartUp.Ma_nt = "";
        //    }
        //    catch (Exception ex)
        //    {
        //    }
        //}

        private void Show(string id)
        {
            StartUp.M_IP_TIEN_NT = StartupBase.SasObj.GetOption(nameof(M_IP_TIEN_NT)).ToString() ?? "";
            StartUp.M_IP_TIEN = StartupBase.SasObj.GetOption(nameof(M_IP_TIEN)).ToString() ?? "";
            StartUp.M_IP_TY_GIA = StartupBase.SasObj.GetOption(nameof(M_IP_TY_GIA)).ToString() ?? "";
            StartUp.M_Ma_nt0 = StartupBase.SasObj.GetOption("M_MA_NT0").ToString();
            StartUp.Ma_nt = "";
            this.drCommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, id);
            StartUp.M_Ma_nt0 = (string)StartupBase.SasObj.GetOption("M_MA_NT0");
            StartUp.Language = StartupBase.SasObj.GetOption("M_LAN").ToString();
            StartUp.M_ngay_ct0 = (DateTime)StartupBase.SasObj.GetSysvar("M_NGAY_KY1");
            StartUp.M_IP_TIEN_NT = StartupBase.SasObj.GetOption("M_IP_TIEN_NT").ToString() ?? "";
            StartUp.M_IP_TIEN = StartupBase.SasObj.GetOption("M_IP_TIEN").ToString() ?? "";
            StartUp.M_IP_TY_GIA = StartupBase.SasObj.GetOption("M_IP_TY_GIA").ToString() ?? "";
            StartUp.M_PB_DVCS_CK = StartupBase.SasObj.GetOption("M_PB_DVCS_CK").ToString();
            if (this.drCommandInfo == null || this.drCommandInfo.ItemArray.Length == 0)
            {
                if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                    return;
                Application.Current.Shutdown();
            }
            else
            {
                StartUp.dtCTPBTNK = StartupBase.SasObj.ExcuteReader(new SqlCommand("select * from ctttpbtnkh where 1=0")).Tables[0];
                StartUp.Procedure = this.drCommandInfo["store_proc"].ToString().Split(';');
                StartUp.Title = SysFunc.Cat_Dau(StartupBase.M_LAN.Equals("V") ? this.drCommandInfo["bar"].ToString() : this.drCommandInfo["bar2"].ToString());
                this.view = new ArttpbtnkhacView();
                ArttpbtnkhacLoc ArttpbtnkhacLoc = new ArttpbtnkhacLoc();
                ArttpbtnkhacLoc.Title = SysFunc.Cat_Dau(StartupBase.M_LAN.Equals("V") ? this.drCommandInfo["bar"].ToString() : this.drCommandInfo["bar2"].ToString());
                SysFunc.LoadIcon((Window)ArttpbtnkhacLoc);
                ArttpbtnkhacLoc.BindingSasObj = StartupBase.SasObj;
                bool? nullable = ArttpbtnkhacLoc.ShowDialog();
                if ((nullable.GetValueOrDefault() ? 0 : (nullable.HasValue ? 1 : 0)) != 0)
                {
                    if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                        return;
                    Application.Current.Shutdown();
                }
                else
                {
                    StartUp.Ma_nt = ArttpbtnkhacLoc.txtMa_nt.Text;
                    ArttpbtnkhacLoc.TitleView = SysFunc.Cat_Dau(StartupBase.M_LAN.Equals("V") ? this.drCommandInfo["bar"].ToString() : this.drCommandInfo["bar2"].ToString());
                    this.Pb_tt("", (IPhanbo)ArttpbtnkhacLoc);
                }
            }
        }

        public void Pb_tt(string stt_rec, IPhanbo loc)
        {
            string str = "";
            if (stt_rec == "")
                str = (loc as ArttpbtnkhacLoc).txtTk_tt.Text.Trim();
            StartUp.CmdQuery = new SqlCommand(StartUp.Procedure[0]);
            StartUp.CmdQuery.CommandType = CommandType.StoredProcedure;
            StartUp.CmdQuery.Parameters.Add("@Ngay_ct1", SqlDbType.SmallDateTime).Value = loc.M_NGAY_CT1;
            StartUp.CmdQuery.Parameters.Add("@Ngay_ct2", SqlDbType.SmallDateTime).Value = loc.M_NGAY_CT2;
            StartUp.CmdQuery.Parameters.Add("@Ma_kh", SqlDbType.VarChar).Value = loc.Ma_kh.Trim();
            StartUp.CmdQuery.Parameters.Add("@Tk", SqlDbType.VarChar).Value = (loc.M_TK.ToString().Trim() + "%");
            StartUp.CmdQuery.Parameters.Add("@Tk_tt", SqlDbType.VarChar).Value = str;
            StartUp.CmdQuery.Parameters.Add("@Ma_dvcs", SqlDbType.VarChar).Value = (loc.Ma_Dvcs.Trim() + "%");
            StartUp.CmdQuery.Parameters.Add("@Stt_rec", SqlDbType.VarChar).Value = stt_rec;
            StartUp.CmdQuery.Parameters.Add("@Ma_nt", SqlDbType.VarChar).Value = StartUp.Ma_nt;
            DataSet dataSet = StartupBase.SasObj.ExcuteReader(StartUp.CmdQuery);
            if (dataSet == null || dataSet.Tables.Count < 2)
                return;
            if (stt_rec != "" && dataSet.Tables[0].Rows.Count > 0)
                StartUp.Ma_nt = dataSet.Tables[0].Rows[0]["ma_nt"].ToString().Trim();
            if (this.view == null)
                this.view = new ArttpbtnkhacView();
            this.Verify(dataSet.Tables[0], this.view.grdPh);
            SysFunc.LoadIcon((Window)this.view);
            this.view.Title = loc.TitleView;
            this.view.BindingSasObj = StartupBase.SasObj;
            this.view.SetSource(dataSet.Tables[0], dataSet.Tables[1]);
            if (!(loc is ArttpbtnkhacLoc))
            {
                this.view.ShowInTaskbar = false;
                this.view.Title = StartupBase.M_LAN.Equals("V") ? "Phan bo so tien thanh toan cho cac hoa don" : "Allocation of payment for bills";
            }
            this.view.ShowDialog();
        }

        private void Verify(DataTable data, string fieldList)
        {
            if (data == null || data.Columns.Count == 0 || (fieldList == null || fieldList.Length == 0))
                return;
            DataColumnCollection columns = data.Columns;
            foreach (string str in fieldList.Split(";".ToCharArray()))
            {
                string[] strArray = str.Split(":".ToCharArray());
                bool flag = false;
                for (int index = 0; index < columns.Count; ++index)
                {
                    if (columns[index].ColumnName == strArray[0])
                    {
                        flag = true;
                        break;
                    }
                }
                if (!flag)
                    Debug.WriteLine(string.Format("Column {0} is invalid.", strArray[0]));
            }
        }

        private void Verify(DataTable data, BasicGridView view)
        {
            if (data == null || data.Columns.Count == 0 || (view == null || view.FieldLayouts.Count == 0))
                return;
            DataColumnCollection columns = data.Columns;
            foreach (Field field in (Collection<Field>)view.FieldLayouts[0].Fields)
            {
                if (!columns.Contains(field.Name))
                    Debug.WriteLine(string.Format("Column {0} is invalid.", field.Name));
            }
        }
    }
}
