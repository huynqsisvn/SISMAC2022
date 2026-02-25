using SasControls;
using SasFormBrowes;
using SasFormReport;
using System;
using System.Collections;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Windows;

namespace CAKU42
{
    public class StartUp : StartupBase
    {
        private static int KindStyleReport = -1;
        public static string Ma_nt0 = "VND";
        public static string Language = "V";
        public static string ReportID = "";
        public static string ReportGroup = "";
        public static string Kieu_in = "2";
        public static string Parameter = "341";
        private string FieldDetails = "";
        private string AdvanceFilter = "";
        private DataSet dsArso1t2;
        public static DataSet DsReport;
        public static DataRow drCommandInfo;
        public static DataTable dtInfo;
        private FormBrowse oBrowse;
        private string[] sFieldArrays;
        private SqlCommand cmdQuery;
        private string sIp_gia;
        private string sIp_gia_nt;
        private string sIp_tien;
        private string sIp_tien_nt;
        private string sIp_sl;
        private string sNum_separator;
        private static string M_IP_TIEN;
        private static string M_IP_TIEN_NT;
        private DateTime ngay_ct1;
        private DateTime ngay_ct2;
        public static Arso1t2Loc loc;

        public override void Run()
        {
            StartupBase.Namespace = "CAKU42";
            new StartUp().Show(StartupBase.Menu_Id);
        }

        private void Show(string id)
        {
            StartUp.drCommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, id);
            StartUp.ReportID = StartUp.drCommandInfo["rep_file"].ToString();
            StartUp.M_IP_TIEN = StartupBase.SasObj.GetOption("M_IP_TIEN").ToString();
            StartUp.M_IP_TIEN_NT = StartupBase.SasObj.GetOption("M_IP_TIEN_NT").ToString();
            StartUp.Ma_nt0 = (string)StartupBase.SasObj.GetOption("M_MA_NT0");
            StartUp.Language = StartupBase.SasObj.GetOption("M_LAN").ToString();
            if (StartUp.drCommandInfo == null || StartUp.drCommandInfo.ItemArray.Length == 0)
            {
                if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                    return;
                Application.Current.Shutdown();
            }
            else
            {
                StartUp.Parameter = StartUp.drCommandInfo["Parameter"].ToString().Trim();
                if (StartUp.Parameter == "")
                    StartUp.Parameter = "341";
                StartUp.dtInfo = new DataTable("tbInfo");
                StartUp.dtInfo.Columns.Add(new DataColumn("ngay_ct1", typeof(DateTime)));
                StartUp.dtInfo.Columns.Add(new DataColumn("ngay_ct2", typeof(DateTime)));
                StartUp.dtInfo.Columns.Add(new DataColumn("tk", typeof(string)));
                StartUp.dtInfo.Columns.Add(new DataColumn("ten_tk", typeof(string)));
                StartUp.dtInfo.Columns.Add(new DataColumn("ten_tk2", typeof(string)));
                StartUp.dtInfo.Columns.Add(new DataColumn("ma_kh", typeof(string)));
                StartUp.dtInfo.Columns.Add(new DataColumn("ten_kh", typeof(string)));
                StartUp.dtInfo.Columns.Add(new DataColumn("ten_kh2", typeof(string)));
                StartUp.dtInfo.Columns.Add(new DataColumn("dia_chi", typeof(string)));
                StartUp.dtInfo.Columns.Add(new DataColumn("dien_thoai", typeof(string)));
                StartUp.dtInfo.Columns.Add(new DataColumn("ngay_ms", typeof(string)));
                StartUp.loc = new Arso1t2Loc();
                StartUp.loc.DisplayLanguage = StartUp.Language;
                StartUp.loc.BindingSasObj = StartupBase.SasObj;
                try
                {
                    this.sNum_separator = (string)StartupBase.SasObj.GetOption("M_NUM_SEPARATOR");
                    this.sIp_gia = (string)StartupBase.SasObj.GetOption("M_IP_GIA");
                    this.sIp_gia_nt = (string)StartupBase.SasObj.GetOption("M_IP_GIA_NT");
                    this.sIp_tien = (string)StartupBase.SasObj.GetOption("M_IP_TIEN");
                    this.sIp_tien_nt = (string)StartupBase.SasObj.GetOption("M_IP_TIEN_NT");
                    this.sIp_sl = (string)StartupBase.SasObj.GetOption("M_IP_SL");
                }
                catch (Exception ex)
                {
                }
                StartUp.loc.Title = SysFunc.Cat_Dau(StartupBase.M_LAN.Equals("V") ? StartUp.drCommandInfo["bar"].ToString() : StartUp.drCommandInfo["bar2"].ToString());
                SysFunc.LoadIcon((Window)StartUp.loc);
                if (!StartUp.loc.ShowDialog())
                {
                    if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                        return;
                    Application.Current.Shutdown();
                }
                else
                    this.CallReport(true);
            }
        }

        public void CallReport(bool IsFirst)
        {
            DataTable table1;
            if (IsFirst)
            {
                this.ngay_ct1 = (DateTime)StartUp.loc.M_NGAY_CT1;
                this.ngay_ct2 = (DateTime)StartUp.loc.M_NGAY_CT2;
                object obj = (object)"";
                if (StartUp.loc.txtNgay_ms.Value != null && StartUp.loc.txtNgay_ms.Value != DBNull.Value)
                    obj = (object)((DateTime)StartUp.loc.txtNgay_ms.Value).ToString("dd-MM-yyyy");
                StartUp.loc.txtMa_Kh.SearchInit();
                if (StartUp.loc.txtTk.RowResult == null)
                    StartUp.loc.txtTk.SearchInit();
                StartUp.dtInfo.Rows.Add((DateTime)StartUp.loc.txtNgay_ct1.Value, (object)(DateTime)StartUp.loc.txtNgay_ct2.Value, (object)StartUp.loc.txtTk.Text.ToString().Trim(), (object)StartUp.loc.txtTk.RowResult["ten_tk"].ToString().Trim(), (object)StartUp.loc.txtTk.RowResult["ten_tk2"].ToString().Trim(), (object)StartUp.loc.txtMa_Kh.Text.ToString().Trim(), (object)StartUp.loc.txtMa_Kh.RowResult["ten_kh"].ToString().Trim(), (object)StartUp.loc.txtMa_Kh.RowResult["ten_kh2"].ToString().Trim(), (object)StartUp.loc.txtMa_Kh.RowResult["dia_chi"].ToString(), StartUp.loc.txtMa_Kh.RowResult["dien_thoai"].ToString(), obj);
                StartUp.DsReport = new DataSet();
                StartUp.DsReport.Tables.Add(StartUp.dtInfo);
                this.cmdQuery = new SqlCommand(StartUp.drCommandInfo["store_proc"].ToString());
                this.cmdQuery.CommandType = CommandType.StoredProcedure;
                this.cmdQuery.Parameters.Add("@StartDate", SqlDbType.VarChar).Value = (object)string.Format("{0:yyyyMMdd}", (object)this.ngay_ct1);
                this.cmdQuery.Parameters.Add("@EndDate", SqlDbType.VarChar).Value = (object)string.Format("{0:yyyyMMdd}", (object)this.ngay_ct2);
                this.cmdQuery.Parameters.Add("@tk", SqlDbType.VarChar).Value = (object)(StartUp.loc.txtTk.Text.ToString().Trim() + "%");
                this.cmdQuery.Parameters.Add("@ma_kh", SqlDbType.VarChar).Value = (object)(StartUp.loc.txtMa_Kh.Text.ToString().Trim() + "%");
                this.cmdQuery.Parameters.Add("@ma_dvcs", SqlDbType.VarChar).Value = (object)(StartUp.loc.txtMaDVCS.Text.ToString().Trim() + "%");
                this.dsArso1t2 = StartupBase.SasObj.ExcuteReader(this.cmdQuery);
                DataTable table2 = this.dsArso1t2.Tables[0].Copy();
                table2.TableName = "tbDu";
                StartUp.DsReport.Tables.Add(table2);
                DataTable table3 = this.dsArso1t2.Tables[1].Copy();
                table3.TableName = "tbDetail";
                StartUp.DsReport.Tables.Add(table3);
                table1 = this.dsArso1t2.Tables[0];
                if (this.dsArso1t2 == null || this.dsArso1t2.Tables.Count < 2)
                {
                    if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                        return;
                    Application.Current.Shutdown();
                    return;
                }
                string cmdText = "SELECT u.ma_ku, RTRIM(u.ma_ku) + ' - ' + u.ten_ku as ten_ku, RTRIM(u.ma_ku) + ' - ' + u.ten_ku2 as ten_ku2 FROM dmku u WHERE u.ma_kh = '" + StartUp.loc.txtMa_Kh.Text.Trim() + "'";
                DataSet dataSet = StartupBase.SasObj.ExcuteReader(new SqlCommand(cmdText));
                if (dataSet != null && dataSet.Tables.Count > 0)
                {
                    dataSet.Tables[0].TableName = "tbKu";
                    if (dataSet.Tables[0].Rows.Count > 0)
                    {
                        dataSet.Tables[0].Rows[0][1] = (object)dataSet.Tables[0].Rows[0][1].ToString().ToUpper();
                        dataSet.Tables[0].Rows[0][2] = (object)dataSet.Tables[0].Rows[0][2].ToString().ToUpper();
                    }
                    StartUp.DsReport.Tables.Add(dataSet.Tables[0].Copy());
                }
                StartUp.KindStyleReport = (int)Convert.ToInt16(StartUp.loc.txtMau_bc.Value);
                string strBrowse = !StartupBase.M_LAN.Equals("V") ? (StartUp.KindStyleReport != 1 ? StartUp.drCommandInfo["Ebrowse2"].ToString() : StartUp.drCommandInfo["Ebrowse1"].ToString()) : (StartUp.KindStyleReport != 1 ? StartUp.drCommandInfo["Vbrowse2"].ToString() : StartUp.drCommandInfo["Vbrowse1"].ToString());
                this.oBrowse = new FormBrowse(StartupBase.SasObj, this.dsArso1t2.Tables[1].DefaultView, strBrowse);
                this.oBrowse.F7 += new FormBrowse.GridKeyUp_F7(this._browser_F7);
                this.oBrowse.CTRL_R += new FormBrowse.GridKeyUp_CTRL_R(this.oBrowse_CTRL_R);
                SysFunc.LoadIcon((Window)this.oBrowse.frmBrw);
                this.oBrowse.frmBrw.DisplayLanguage = StartUp.Language;
                if (StartupBase.M_LAN.Equals("V"))
                    this.oBrowse.frmBrw.Title = string.Format("{0}: Tk {1}, khe uoc {2} - {3}", (object)SysFunc.Cat_Dau(StartUp.drCommandInfo["bar"].ToString()), (object)StartUp.loc.txtTk.Text.Trim(), (object)StartUp.loc.txtMa_Kh.Text.Trim(), (object)SysFunc.Cat_Dau(StartUp.loc.lblTenKh.Text));
                else
                    this.oBrowse.frmBrw.Title = string.Format("{0}: Account {1}, loan contract {2} - {3}", (object)SysFunc.Cat_Dau(StartUp.drCommandInfo["bar2"].ToString()), (object)StartUp.loc.txtTk.Text.Trim(), (object)StartUp.loc.txtMa_Kh.Text.Trim(), (object)SysFunc.Cat_Dau(StartUp.loc.lblTenKh.Text));
            }
            else
            {
                StartUp.DsReport.Tables.Remove("tbDetail");
                StartUp.DsReport.Tables.Remove("tbDu");
                this.dsArso1t2 = StartupBase.SasObj.ExcuteReader(this.cmdQuery);
                DataTable table2 = this.dsArso1t2.Tables[0].Copy();
                table2.TableName = "tbDu";
                StartUp.DsReport.Tables.Add(table2);
                DataTable table3 = this.dsArso1t2.Tables[1].Copy();
                table3.TableName = "tbDetail";
                StartUp.DsReport.Tables.Add(table3);
                table1 = this.dsArso1t2.Tables[0];
                this.oBrowse.DataGrid.DataSource = (IEnumerable)table3.DefaultView;
                this.oBrowse.frmBrw.oBrowse.FieldLayouts[0].SummaryDefinitions.Clear();
            }
            if (StartUp.KindStyleReport == 1)
            {
                FormBrowse oBrowse1 = this.oBrowse;
                string[] fieldNames1 = new string[3]
                {
          "dien_giai",
          "ps_no",
          "ps_co"
                };
                string[] strArray1 = new string[3]
                {
          StartupBase.M_LAN.Equals("V") ? "Số dư " + (StartUp.DecimalTryParse((object) table1.Rows[0]["no_dau"].ToString()) > new Decimal(0) ? "nợ " : (StartUp.DecimalTryParse((object) table1.Rows[0]["co_dau"].ToString()) > new Decimal(0) ? "có " : "")) + "đầu kỳ:" : "Opening " + (StartUp.DecimalTryParse((object) table1.Rows[0]["no_dau"].ToString()) > new Decimal(0) ? "debit " : (StartUp.DecimalTryParse((object) table1.Rows[0]["co_dau"].ToString()) > new Decimal(0) ? "credit " : "")) + "balance:",
          null,
          null
                };
                string[] strArray2 = strArray1;
                Decimal num = StartUp.DecimalTryParse((object)table1.Rows[0]["no_dau"].ToString());
                string str1 = num.ToString(StartUp.M_IP_TIEN);
                strArray2[1] = str1;
                string[] strArray3 = strArray1;
                num = StartUp.DecimalTryParse((object)table1.Rows[0]["co_dau"].ToString());
                string str2 = num.ToString(StartUp.M_IP_TIEN);
                strArray3[2] = str2;
                string[] strArray4 = strArray1;
                oBrowse1.AddValueSummary(fieldNames1, strArray4);
                FormBrowse oBrowse2 = this.oBrowse;
                string[] fieldNames2 = new string[3]
                {
          "dien_giai",
          "ps_no",
          "ps_co"
                };
                string[] strArray5 = new string[3]
                {
          StartupBase.M_LAN.Equals("V") ? "Tổng phát sinh trong kỳ:" : "Total arising amount: ",
          null,
          null
                };
                string[] strArray6 = strArray5;
                num = StartUp.DecimalTryParse((object)table1.Rows[0]["ps_no"].ToString());
                string str3 = num.ToString(StartUp.M_IP_TIEN);
                strArray6[1] = str3;
                string[] strArray7 = strArray5;
                num = StartUp.DecimalTryParse((object)table1.Rows[0]["ps_co"].ToString());
                string str4 = num.ToString(StartUp.M_IP_TIEN);
                strArray7[2] = str4;
                string[] strArray8 = strArray5;
                oBrowse2.AddValueSummary(fieldNames2, strArray8);
                FormBrowse oBrowse3 = this.oBrowse;
                string[] fieldNames3 = new string[3]
                {
          "dien_giai",
          "ps_no",
          "ps_co"
                };
                string[] strArray9 = new string[3]
                {
          StartupBase.M_LAN.Equals("V") ? "Số dư " + (StartUp.DecimalTryParse((object) table1.Rows[0]["no_cuoi"].ToString()) > new Decimal(0) ? "nợ " : (StartUp.DecimalTryParse((object) table1.Rows[0]["co_cuoi"].ToString()) > new Decimal(0) ? "có " : "")) + "cuối kỳ:" : "Closing " + (StartUp.DecimalTryParse((object) table1.Rows[0]["no_cuoi"].ToString()) > new Decimal(0) ? "debit " : (StartUp.DecimalTryParse((object) table1.Rows[0]["co_cuoi"].ToString()) > new Decimal(0) ? "credit " : "")) + "balance:",
          null,
          null
                };
                string[] strArray10 = strArray9;
                num = StartUp.DecimalTryParse((object)table1.Rows[0]["no_cuoi"].ToString());
                string str5 = num.ToString(StartUp.M_IP_TIEN);
                strArray10[1] = str5;
                string[] strArray11 = strArray9;
                num = StartUp.DecimalTryParse((object)table1.Rows[0]["co_cuoi"].ToString());
                string str6 = num.ToString(StartUp.M_IP_TIEN);
                strArray11[2] = str6;
                string[] strArray12 = strArray9;
                oBrowse3.AddValueSummary(fieldNames3, strArray12);
            }
            else
            {
                FormBrowse oBrowse1 = this.oBrowse;
                string[] fieldNames1 = new string[5]
                {
          "dien_giai",
          "ps_no",
          "ps_co",
          "ps_no_nt",
          "ps_co_nt"
                };
                string[] strArray1 = new string[5]
                {
          StartupBase.M_LAN.Equals("V") ? "Số dư " + (StartUp.DecimalTryParse((object) table1.Rows[0]["no_dau"].ToString()) > new Decimal(0) ? "nợ " : (StartUp.DecimalTryParse((object) table1.Rows[0]["co_dau"].ToString()) > new Decimal(0) ? "có " : "")) + "đầu kỳ:" : "Opening " + (StartUp.DecimalTryParse((object) table1.Rows[0]["no_dau"].ToString()) > new Decimal(0) ? "debit " : (StartUp.DecimalTryParse((object) table1.Rows[0]["co_dau"].ToString()) > new Decimal(0) ? "credit " : "")) + "balance:",
          null,
          null,
          null,
          null
                };
                string[] strArray2 = strArray1;
                Decimal num = StartUp.DecimalTryParse((object)table1.Rows[0]["no_dau"].ToString());
                string str1 = num.ToString(StartUp.M_IP_TIEN);
                strArray2[1] = str1;
                string[] strArray3 = strArray1;
                num = StartUp.DecimalTryParse((object)table1.Rows[0]["co_dau"].ToString());
                string str2 = num.ToString(StartUp.M_IP_TIEN);
                strArray3[2] = str2;
                string[] strArray4 = strArray1;
                num = StartUp.DecimalTryParse((object)table1.Rows[0]["no_dau_nt"].ToString());
                string str3 = num.ToString(StartUp.M_IP_TIEN_NT);
                strArray4[3] = str3;
                string[] strArray5 = strArray1;
                num = StartUp.DecimalTryParse((object)table1.Rows[0]["co_dau_nt"].ToString());
                string str4 = num.ToString(StartUp.M_IP_TIEN_NT);
                strArray5[4] = str4;
                string[] strArray6 = strArray1;
                oBrowse1.AddValueSummary(fieldNames1, strArray6);
                FormBrowse oBrowse2 = this.oBrowse;
                string[] fieldNames2 = new string[5]
                {
          "dien_giai",
          "ps_no",
          "ps_co",
          "ps_no_nt",
          "ps_co_nt"
                };
                string[] strArray7 = new string[5]
                {
          StartupBase.M_LAN.Equals("V") ? "Tổng phát sinh trong kỳ:" : "Total arising amount: ",
          null,
          null,
          null,
          null
                };
                string[] strArray8 = strArray7;
                num = StartUp.DecimalTryParse((object)table1.Rows[0]["ps_no"].ToString());
                string str5 = num.ToString(StartUp.M_IP_TIEN);
                strArray8[1] = str5;
                string[] strArray9 = strArray7;
                num = StartUp.DecimalTryParse((object)table1.Rows[0]["ps_co"].ToString());
                string str6 = num.ToString(StartUp.M_IP_TIEN);
                strArray9[2] = str6;
                string[] strArray10 = strArray7;
                num = StartUp.DecimalTryParse((object)table1.Rows[0]["ps_no_nt"].ToString());
                string str7 = num.ToString(StartUp.M_IP_TIEN_NT);
                strArray10[3] = str7;
                string[] strArray11 = strArray7;
                num = StartUp.DecimalTryParse((object)table1.Rows[0]["ps_co_nt"].ToString());
                string str8 = num.ToString(StartUp.M_IP_TIEN_NT);
                strArray11[4] = str8;
                string[] strArray12 = strArray7;
                oBrowse2.AddValueSummary(fieldNames2, strArray12);
                FormBrowse oBrowse3 = this.oBrowse;
                string[] fieldNames3 = new string[5]
                {
          "dien_giai",
          "ps_no",
          "ps_co",
          "ps_no_nt",
          "ps_co_nt"
                };
                string[] strArray13 = new string[5]
                {
          StartupBase.M_LAN.Equals("V") ? "Số dư " + (StartUp.DecimalTryParse((object) table1.Rows[0]["no_cuoi"].ToString()) > new Decimal(0) ? "nợ " : (StartUp.DecimalTryParse((object) table1.Rows[0]["co_cuoi"].ToString()) > new Decimal(0) ? "có " : "")) + "cuối kỳ:" : "Closing " + (StartUp.DecimalTryParse((object) table1.Rows[0]["no_cuoi"].ToString()) > new Decimal(0) ? "debit " : (StartUp.DecimalTryParse((object) table1.Rows[0]["co_cuoi"].ToString()) > new Decimal(0) ? "credit " : "")) + "balance:",
          null,
          null,
          null,
          null
                };
                string[] strArray14 = strArray13;
                num = StartUp.DecimalTryParse((object)table1.Rows[0]["no_cuoi"].ToString());
                string str9 = num.ToString(StartUp.M_IP_TIEN);
                strArray14[1] = str9;
                string[] strArray15 = strArray13;
                num = StartUp.DecimalTryParse((object)table1.Rows[0]["co_cuoi"].ToString());
                string str10 = num.ToString(StartUp.M_IP_TIEN);
                strArray15[2] = str10;
                string[] strArray16 = strArray13;
                num = StartUp.DecimalTryParse((object)table1.Rows[0]["no_cuoi_nt"].ToString());
                string str11 = num.ToString(StartUp.M_IP_TIEN_NT);
                strArray16[3] = str11;
                string[] strArray17 = strArray13;
                num = StartUp.DecimalTryParse((object)table1.Rows[0]["co_cuoi_nt"].ToString());
                string str12 = num.ToString(StartUp.M_IP_TIEN_NT);
                strArray17[4] = str12;
                string[] strArray18 = strArray13;
                oBrowse3.AddValueSummary(fieldNames3, strArray18);
            }
            if (!IsFirst)
                return;
            this.oBrowse.frmBrw.LanguageID = "CAKU42_2";
            this.oBrowse.ShowDialog();
            if (!Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                Application.Current.Shutdown();
        }

        private static Decimal DecimalTryParse(object value)
        {
            Decimal result = new Decimal(0);
            if (value != null)
                Decimal.TryParse(value.ToString(), out result);
            return result;
        }

        private void oBrowse_CTRL_R(object sender, EventArgs e)
        {
            this.CallReport(false);
        }

        private void _browser_F7(object sender, EventArgs e)
        {
            ReportManager reportManager = new ReportManager(StartupBase.SasObj, StartUp.drCommandInfo["rep_file"].ToString(), StartUp.KindStyleReport);
            SysFunc.DSCopyWithFilter(this.oBrowse.frmBrw.oBrowse, ref StartUp.DsReport, "tbDetail");
            reportManager.Preview(StartUp.DsReport);
        }
    }
}
