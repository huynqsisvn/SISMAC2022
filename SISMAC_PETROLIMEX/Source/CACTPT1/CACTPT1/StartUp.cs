using Infragistics.Windows.DataPresenter;
using SasControls;
using SasDataLib;
using SasDefine;
using SasErrorLib;
using SasFormBrowes;
using SasVoucherLib;
using System;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Windows;

namespace CACTPT1
{
    public class StartUp : StartUpTrans
    {
        public static ActionTask currActionTask = ActionTask.None;
        public static string titleWindow = string.Empty;
        public static string M_ma_nt = string.Empty;
        public static string stringBrowse1 = "";
        public static string stringBrowse2 = "";
        public static string[] M_Gd_2Tg_List = "4,5,6,7,8,9".Split(',');
        public static string M_CHK_DATE_YN = "";
        public static string M_XL_CL_TGGS = "0";
        public static string M_CA_THEO_DOI_PT = "0";
        public static SqlCommand TransFilterCmd;
        public static string M_IP_TIEN;
        public static string M_IP_TIEN_NT;
        public static string M_IP_TY_GIA;
        public static string M_IP_TIEN_HD;
        public static int M_CHK_ZERO;
        public static DataTable dtRegInfo;
        public static DateTime? M_NGAY_BAT_DAU;
        public static DateTime? M_NGAY_KET_THUC;
        public static string M_SUA_MANT_PTC = "0";
        public override void Run()
        {
            StartupBase.Namespace = "CACTPT1";
            try
            {
                StartupBase.SasObj.SynchroFile(".", "CatgLib.dll");
                StartUpTrans.filterId = "CACTPT1";
                StartUp.M_Gd_2Tg_List = StartupBase.SasObj.GetSysvar("M_GD_2TG_LIST").ToString().Trim().Split(',');
                StartUpTrans.M_ma_nt0 = StartupBase.SasObj.GetOption("M_MA_NT0").ToString();
                StartUpTrans.Ws_Id = StartupBase.SasObj.GetOption("M_WS_ID").ToString();
                StartUpTrans.M_LAN = StartupBase.SasObj.GetOption("M_LAN").ToString();
                StartUpTrans.M_MST_CHECK = StartupBase.SasObj.GetOption("M_MST_CHECK").ToString().Trim();
                StartUp.M_SUA_MANT_PTC = StartupBase.SasObj.GetOption("M_SUA_MANT_PTC").ToString().Trim();
                StartUpTrans.M_User_Id = (int)Convert.ToInt16(StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString());
                StartUp.M_CHK_ZERO = (int)Convert.ToInt16(StartupBase.SasObj.GetOption("M_CHK_ZERO").ToString());
                StartUp.M_IP_TIEN = StartupBase.SasObj.GetOption("M_IP_TIEN").ToString();
                StartUp.M_IP_TIEN_NT = StartupBase.SasObj.GetOption("M_IP_TIEN_NT").ToString();
                StartUp.M_IP_TIEN_HD = StartupBase.SasObj.GetOption("M_IP_TIEN_NT").ToString();
                StartUp.M_IP_TY_GIA = StartupBase.SasObj.GetOption("M_IP_TY_GIA").ToString();
                StartUpTrans.M_IN_HOI_CK = (int)Convert.ToInt16(StartupBase.SasObj.GetOption("M_IN_HOI_CK").ToString());
                StartUp.M_XL_CL_TGGS = StartupBase.SasObj.GetSysvar("M_XL_CL_TGGS").ToString().Trim();
                StartUp.M_CA_THEO_DOI_PT = StartupBase.SasObj.GetSysvar("M_CA_THEO_DOI_PT").ToString().Trim();
                StartUpTrans.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
                if (StartUpTrans.CommandInfo == null)
                {
                    int num = (int)ExMessageBox.Show(1025, StartupBase.SasObj, "Chưa khai báo command hoặc command ngầm định sai!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                        return;
                    Application.Current.Shutdown();
                }
                else
                {
                    DataRow commandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartUpTrans.CommandInfo["menu_copy"].ToString().Trim());
                    if (commandInfo != null)
                    {
                        StartUpTrans.CommandInfo["vbrowse2"] = commandInfo["vbrowse2"];
                        StartUpTrans.CommandInfo["ebrowse2"] = commandInfo["ebrowse2"];
                    }
                    StartUpTrans.Ma_ct = StartUpTrans.CommandInfo["ma_ct"].ToString().Trim();
                    StartUpTrans.DmctInfo = DataLoader.GetSqlFieldValue(StartupBase.SasObj, "dmct", "ma_ct", StartUpTrans.Ma_ct);
                    if (StartUpTrans.DmctInfo == null)
                    {
                        int num = (int)ExMessageBox.Show(1030, StartupBase.SasObj, "Chưa khai báo chứng từ hoặc chứng từ ngầm định sai!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                        if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                            return;
                        Application.Current.Shutdown();
                    }
                    else
                    {
                        StartUpTrans.filterId = StartUpTrans.Ma_ct;
                        StartUpTrans.filterView = string.Format("{0};{1}", (object)StartUpTrans.DmctInfo["v_phdbf"].ToString().Trim(), (object)StartUpTrans.DmctInfo["v_ctdbf"].ToString().Trim(), (object)StartUpTrans.DmctInfo["v_ctgtdbf"].ToString().Trim());
                        StartUp.dtRegInfo = StartupBase.SasObj.GetRegInfo();
                        string[] strArray = (string[])null;
                        if (StartUpTrans.M_LAN.Equals("V"))
                        {
                            if (StartUpTrans.CommandInfo["Vbrowse2"].ToString().Trim() != "")
                                strArray = StartUpTrans.CommandInfo["Vbrowse2"].ToString().Split('|');
                        }
                        else if (StartUpTrans.CommandInfo["Ebrowse2"].ToString().Trim() != "")
                            strArray = StartUpTrans.CommandInfo["Ebrowse2"].ToString().Split('|');
                        if (strArray != null)
                        {
                            StartUp.stringBrowse1 = strArray[0];
                            StartUp.stringBrowse2 = strArray[1];
                        }
                        StartUpTrans.M_ngay_lct = StartUpTrans.DmctInfo["m_ngay_lct"].ToString();
                        StartUpTrans.M_ong_ba = StartUpTrans.DmctInfo["m_ong_ba"].ToString();
                        StartUpTrans.Check_Valid_Store = StartUpTrans.DmctInfo["Check_Valid_Store"].ToString().Trim().Split('|');
                        StartUpTrans.Post_store = StartUpTrans.DmctInfo["Post_store"].ToString().Trim().Split('|');
                        StartUpTrans.Process_Store = StartUpTrans.DmctInfo["Process_Store"].ToString().Trim().Split('|');
                        int.TryParse(StartUpTrans.DmctInfo["m_sl_ct0"].ToString(), out StartUpTrans.M_sl_ct0);
                        FrmCACTPT1 frmCactpT1 = new FrmCACTPT1();
                        string str = " AND 1=1";
                        if (!SysFunc.CheckPermission(StartupBase.SasObj, ActionTask.View, StartupBase.Menu_Id))
                            str = " AND user_id0 = " + StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString();
                        StartUp.M_CHK_DATE_YN = StartupBase.SasObj.GetOption("M_CHK_DATE_YN").ToString().Trim();
                        if (StartUpTrans.Editing_Stt_Rec.Equals(string.Empty) && StartUp.M_CHK_DATE_YN == "1")
                        {
                            SelectTime selectTime = new SelectTime();
                            selectTime.LanguageID = "CACTPT1SelTime";
                            SysFunc.LoadIcon((Window)selectTime);
                            selectTime.ShowDialog();
                            if (selectTime.IsOK)
                            {
                                StartUp.M_NGAY_BAT_DAU = new DateTime?((DateTime)selectTime.M_NGAY_CT1);
                                StartUp.M_NGAY_KET_THUC = new DateTime?((DateTime)selectTime.M_NGAY_CT2);
                                str += string.Format(" AND ngay_ct BETWEEN '{0:yyyyMMdd}' AND '{1:yyyyMMdd}'", (object)StartUp.M_NGAY_BAT_DAU, (object)StartUp.M_NGAY_KET_THUC);
                            }
                        }
                        string format = "exec {0} @ma_ct, @PhFilter, @CtFilter, @GtFilter,@sl_ct;";
                        StartUp.TransFilterCmd = new SqlCommand(StartUpTrans.Process_Store == null || StartUpTrans.Process_Store.Length <= 0 ? string.Format(format, (object)"[LoadVoucher]") : string.Format(format, (object)StartUpTrans.Process_Store[0]));
                        StartUp.TransFilterCmd.Parameters.Add("@ma_ct", SqlDbType.Char).Value = (object)StartUpTrans.Ma_ct;
                        StartUp.TransFilterCmd.Parameters.Add("@PhFilter", SqlDbType.NVarChar, 4000).Value = (object)((StartUpTrans.Editing_Stt_Rec.Equals(string.Empty) ? "1=1 AND ma_dvcs = '" + StartupBase.SasObj.M_ma_dvcs.Trim() + "'" : "stt_rec = '" + StartUpTrans.Editing_Stt_Rec + "'") + str);
                        StartUp.TransFilterCmd.Parameters.Add("@CtFilter", SqlDbType.NVarChar, 4000).Value = (object)"1=1";
                        StartUp.TransFilterCmd.Parameters.Add("@GtFilter", SqlDbType.NVarChar, 4000).Value = (object)"";
                        StartUp.TransFilterCmd.Parameters.Add("@sl_ct", SqlDbType.Int).Value = (object)(StartUpTrans.Editing_Stt_Rec.Equals(string.Empty) ? StartUpTrans.M_sl_ct0 : 1);
                        StartUpTrans.DsTrans = DataProvider.FillCommand(StartupBase.SasObj, StartUp.TransFilterCmd);
                        StartUpTrans.DsTrans.Tables[0].DefaultView.Sort = "ngay_ct asc, so_ct asc";
                        StartUpTrans.DsTrans.Tables[1].DefaultView.Sort = "stt_rec0";
                        DataRow row = StartUpTrans.DsTrans.Tables[0].NewRow();
                        row["stt_rec"] = (object)string.Empty;
                        row["ma_nt"] = (object)StartUpTrans.M_ma_nt0;
                        StartUpTrans.DsTrans.Tables[0].Rows.InsertAt(row, 0);
                        StartUpTrans.tbStatus = StartupBase.SasObj.GetPostInfo(StartUpTrans.Ma_ct);
                        SysFunc.LoadIcon((Window)frmCactpT1);
                        frmCactpT1.Title = SysFunc.Cat_Dau(StartUpTrans.M_LAN.Equals("V") ? StartUpTrans.CommandInfo["bar"].ToString() : StartUpTrans.CommandInfo["bar2"].ToString());
                        frmCactpT1.StartUpMain = (StartUpTrans)this;
                        frmCactpT1.ShowDialog();
                    }
                }
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        public static void DeleteVoucher(string _stt_rec)
        {
            try
            {
                if (StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_gd"].ToString().Trim().Equals("1"))
                {
                    string format = "exec [dbo].[ArttpbDel] '{0}','{1}','{2}','{3}';\n";
                    string str = "";
                    foreach (DataRowView dataRowView in StartUpTrans.DsTrans.Tables[1].DefaultView)
                        str += string.Format(format, (object)_stt_rec, (object)StartUpTrans.Ma_ct, (object)dataRowView["tk_i"].ToString().Trim(), StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_kh"]);
                    Debug.WriteLine(str);
                    SqlCommand sqlcmd = new SqlCommand(str);
                    StartupBase.SasObj.ExcuteNonQuery(sqlcmd);
                }
                string format1 = "exec [dbo].{0} @cMa_ct,@stt_rec;";
                SqlCommand sqlcmd1 = new SqlCommand(StartUpTrans.Process_Store == null || StartUpTrans.Process_Store.Length <= 11 ? string.Format(format1, (object)"[DeleteVoucher]") : string.Format(format1, (object)StartUpTrans.Process_Store[11]));
                sqlcmd1.Parameters.Add("@cMa_ct", SqlDbType.Char, 3).Value = (object)StartUpTrans.Ma_ct;
                sqlcmd1.Parameters.Add("@stt_rec", SqlDbType.Char, 11).Value = (object)_stt_rec;
                StartupBase.SasObj.ExcuteNonQuery(sqlcmd1);
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        public static DataRow GetRateCL(string ma_nt, DateTime ngay_hd, DateTime ngay_ct)
        {
            SqlCommand sqlcmd = new SqlCommand("exec [CACTPT1-GetRateCL] @ma_nt,@ngay_hd,@ngay_ct");
            sqlcmd.Parameters.Add("@ma_nt", SqlDbType.Char, 3).Value = (object)ma_nt;
            sqlcmd.Parameters.Add("@ngay_hd", SqlDbType.SmallDateTime).Value = (object)ngay_hd;
            sqlcmd.Parameters.Add("@ngay_ct", SqlDbType.SmallDateTime).Value = (object)ngay_ct;
            DataSet dataSet = StartupBase.SasObj.ExcuteReader(sqlcmd);
            return dataSet.Tables[0].Rows.Count == 0 ? (DataRow)null : dataSet.Tables[0].Rows[0];
        }

        public static double GetRates(string _ma_nt, DateTime _ngay)
        {
            try
            {
                SqlCommand sqlcmd = new SqlCommand("select [dbo].[GetRates](@ma_nt,@ngay_ct)");
                sqlcmd.Parameters.Add("@ma_nt", SqlDbType.Char, 3).Value = (object)_ma_nt;
                sqlcmd.Parameters.Add("@ngay_ct", SqlDbType.VarChar, 8).Value = (object)string.Format("{0:yyyyMMdd}", (object)_ngay);
                object obj = StartupBase.SasObj.ExcuteScalar(sqlcmd);
                return Convert.ToDouble(obj.Equals((object)DBNull.Value) ? (object)0 : obj);
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            return 0.0;
        }

        public static int UpdateRates(string _ma_nt, DateTime _ngay, Decimal _ty_gia)
        {
            try
            {
                SqlCommand sqlcmd = new SqlCommand("exec [dbo].[SetRates] @ma_nt,@ngay_ct,@ty_gia,@user_id");
                sqlcmd.Parameters.Add("@ma_nt", SqlDbType.Char, 3).Value = (object)_ma_nt;
                sqlcmd.Parameters.Add("@ngay_ct", SqlDbType.VarChar, 8).Value = (object)string.Format("{0:yyyyMMdd}", (object)_ngay);
                sqlcmd.Parameters.Add("@ty_gia", SqlDbType.Decimal).Value = (object)_ty_gia;
                sqlcmd.Parameters.Add("@user_id", SqlDbType.Decimal).Value = (object)StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString();
                return StartupBase.SasObj.ExcuteNonQuery(sqlcmd);
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            return 0;
        }

        public static DataSet CheckData()
        {
            string format = "exec [dbo].{0} @status, @stt_rec;";
            SqlCommand sqlcmd = new SqlCommand(StartUpTrans.Check_Valid_Store == null || StartUpTrans.Check_Valid_Store.Length <= 7 ? string.Format(format, (object)"[CACTPT1-CheckData]") : string.Format(format, (object)StartUpTrans.Check_Valid_Store[7]));
            sqlcmd.Parameters.Add("@status", SqlDbType.Char, 1).Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["status"];
            sqlcmd.Parameters.Add("@stt_rec", SqlDbType.Char, 11).Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"];
            return StartupBase.SasObj.ExcuteReader(sqlcmd);
        }

        public static void In()
        {
            try
            {
                new FrmIn().ShowDialog();
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
        }

        public static void GetDmnt(DataSet _ds)
        {
            SqlCommand sqlcmd = new SqlCommand("Select *,@ma_nt as ma_nt0, @Type as read_num_type from dmnt");
            sqlcmd.Parameters.Add("@ma_nt", SqlDbType.Char, 3).Value = (object)StartUpTrans.M_ma_nt0;
            sqlcmd.Parameters.Add("@Type", SqlDbType.Char, 1).Value = StartupBase.SasObj.GetOption("M_READ_NUM");
            DataTable table = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0].Copy();
            table.TableName = "TableNTInfo";
            if (_ds.Tables.IndexOf("TableNTInfo") >= 0)
                _ds.Tables.Remove("TableNTInfo");
            _ds.Tables.Add(table);
        }

        public static DataSet GetPhieuht(string stt_rec)
        {
            SqlCommand sqlcmd = new SqlCommand("InPhieuht");
            sqlcmd.CommandType = CommandType.StoredProcedure;
            sqlcmd.Parameters.Add("@Stt_rec", SqlDbType.VarChar).Value = (object)stt_rec;
            DataSet _ds = StartupBase.SasObj.ExcuteReader(sqlcmd);
            StartUp.GetDmnt(_ds);
            return _ds;
        }

        public static string GetLanguageString(string code, string language)
        {
            return code == "M_MA_NT" ? (!StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString().Equals(StartUpTrans.M_ma_nt0) ? StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString() : "") : (code == "M_MA_NT0" ? StartUpTrans.M_ma_nt0 : code);
        }

        public static void CreateTableInfo(DataSet _ds)
        {
            DataTable table = new DataTable();
            table.TableName = "TableInfo";
            string str1 = StartUp.M_IP_TIEN;
            if (StartupBase.SasObj.GetOption("M_KIEU_SO_AM").ToString().Equals("2"))
            {
                string[] strArray = str1.Split(';');
                if (strArray.Length > 1 && strArray[1].StartsWith("-"))
                    strArray[1] = "(" + strArray[1].Substring(1).Trim() + ")";
                str1 = string.Join(";", strArray);
            }
            table.Columns.Add(new DataColumn("M_IP_TIEN", typeof(string))
            {
                DefaultValue = (object)str1
            });
            table.Columns.Add(new DataColumn("M_IP_TY_GIA", typeof(string))
            {
                DefaultValue = (object)StartUp.M_IP_TY_GIA
            });
            string str2 = StartUp.M_IP_TIEN_NT;
            if (StartupBase.SasObj.GetOption("M_KIEU_SO_AM").ToString().Equals("2"))
            {
                string[] strArray = str2.Split(';');
                if (strArray.Length > 1 && strArray[1].StartsWith("-"))
                    strArray[1] = "(" + strArray[1].Substring(1).Trim() + ")";
                str2 = string.Join(";", strArray);
            }
            table.Columns.Add(new DataColumn("M_IP_TIEN_NT", typeof(string))
            {
                DefaultValue = (object)str2
            });
            table.Columns.Add(new DataColumn("M_MA_NT0", typeof(string))
            {
                DefaultValue = (object)StartUpTrans.M_ma_nt0
            });
            DataRow row = table.NewRow();
            table.Rows.Add(row);
            if (_ds.Tables.IndexOf("TableInfo") >= 0)
                _ds.Tables.Remove("TableInfo");
            _ds.Tables.Add(table);
        }

        private static void DataGrid_Loaded(object sender, RoutedEventArgs e)
        {
            BasicGridView basicGridView = (BasicGridView)sender;
            for (int index = 0; index < basicGridView.Records.Count; ++index)
            {
                if (((basicGridView.Records[index] as DataRecord).DataItem as DataRowView)["bold"].ToString().Equals("1"))
                    RecordPresenter.FromRecord(basicGridView.Records[index]).FontWeight = FontWeights.Bold;
            }
            basicGridView.Loaded -= new RoutedEventHandler(StartUp.DataGrid_Loaded);
        }

        private static void frmBrw_Closing(object sender, CancelEventArgs e)
        {
            new FrmIn().ShowDialog();
            (sender as FrmBrowse).Closing -= new CancelEventHandler(StartUp.frmBrw_Closing);
        }

        private static void oBrowse_F7(object sender, EventArgs e)
        {
            new FrmIn().ShowDialog();
        }

        private static void oBrowse_Esc(object sender, EventArgs e)
        {
            (sender as SasFormBrowes.FormBrowse).frmBrw.Close();
        }
    }
}
