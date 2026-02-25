using SasControls;
using SasDataLib;
using SasDefine;
using SasErrorLib;
using SasFormBrowes;
using SasVoucherLib;
using System;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Windows;

namespace INCTPXE
{
    public class StartUp : StartUpTrans
    {
        public static ActionTask currActionTask = ActionTask.None;
        public static string M_Tilte = string.Empty;
        public static string M_ma_nt = string.Empty;
        public static string M_CHK_TON_VT = string.Empty;
        public static string M_CHK_DATE_YN = "";
        public static SqlCommand TransFilterCmd;
        public static bool IsQLHD;
        public static DateTime ngay_gia_px;
        public static DateTime? M_NGAY_BAT_DAU;
        public static DateTime? M_NGAY_KET_THUC;
        public static string M_QL_LO_CK = "0";

        public override void Run()
        {
            StartupBase.Namespace = "INCTPXE";
            StartUpTrans.Ma_ct = "PXE";
            StartUpTrans.filterId = "INCTPXE";
            StartUpTrans.M_ma_nt0 = StartupBase.SasObj.GetOption("M_MA_NT0").ToString();
            StartUpTrans.Ws_Id = StartupBase.SasObj.GetOption("M_WS_ID").ToString();
            StartUpTrans.M_User_Id = (int)Convert.ToInt16(StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString());
            StartUpTrans.M_IN_HOI_CK = (int)Convert.ToInt16(StartupBase.SasObj.GetOption("M_IN_HOI_CK").ToString());
            StartUp.M_CHK_TON_VT = StartupBase.SasObj.GetOption("M_CHK_TON_VT").ToString();
            StartUpTrans.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
            StartUpTrans.M_ROUND = (int)Convert.ToInt16(StartupBase.SasObj.GetSysvar("M_ROUND"));
            StartUpTrans.M_ROUND_NT = (int)Convert.ToInt16(StartupBase.SasObj.GetSysvar("M_ROUND_NT"));
            StartUpTrans.M_ROUND_GIA = (int)Convert.ToInt16(StartupBase.SasObj.GetSysvar("M_ROUND_GIA"));
            StartUpTrans.M_ROUND_GIA_NT = (int)Convert.ToInt16(StartupBase.SasObj.GetSysvar("M_ROUND_GIA_NT"));
            StartUp.M_QL_LO_CK = StartupBase.SasObj.GetOption("M_QL_LO_CK").ToString().Trim();
            StartUp.ngay_gia_px = DateTime.Parse(StartupBase.SasObj.GetOption("M_NGAY_GIA_PX").ToString());
            StartUpTrans.DmctInfo = DataLoader.GetSqlFieldValue(StartupBase.SasObj, "dmct", "ma_ct", StartUpTrans.Ma_ct);
            StartUpTrans.filterView = string.Format("{0};{1}", (object)StartUpTrans.DmctInfo["v_phdbf"].ToString().Trim(), (object)StartUpTrans.DmctInfo["v_ctdbf"].ToString().Trim());
            if (StartUpTrans.CommandInfo == null)
            {
                int num = (int)ExMessageBox.Show(1395, StartupBase.SasObj, "Chưa khai báo command hoặc command ngầm định sai!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                    return;
                Application.Current.Shutdown();
            }
            else
            {
                if (!StartUpTrans.CommandInfo["ma_phan_he"].ToString().Trim().Equals("IN"))
                    Application.Current.Shutdown();
                if (StartUpTrans.DmctInfo == null)
                {
                    int num = (int)ExMessageBox.Show(1400, StartupBase.SasObj, "Chưa khai báo chứng từ hoặc chứng từ ngầm định sai!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                        return;
                    Application.Current.Shutdown();
                }
                else
                {
                    StartUpTrans.M_ngay_lct = StartUpTrans.DmctInfo["m_ngay_lct"].ToString();
                    StartUpTrans.M_ong_ba = StartUpTrans.DmctInfo["m_ong_ba"].ToString();
                    StartUpTrans.Check_Valid_Store = StartUpTrans.DmctInfo["Check_Valid_Store"].ToString().Trim().Split('|');
                    StartUpTrans.Post_store = StartUpTrans.DmctInfo["Post_store"].ToString().Trim().Split('|');
                    StartUpTrans.Process_Store = StartUpTrans.DmctInfo["Process_Store"].ToString().Trim().Split('|');
                    int.TryParse(StartUpTrans.DmctInfo["m_sl_ct0"].ToString(), out StartUpTrans.M_sl_ct0);
                    FrmINCTPXE frmInctpxe = new FrmINCTPXE();
                    string str = " AND 1=1";
                    if (!SysFunc.CheckPermission(StartupBase.SasObj, ActionTask.View, StartupBase.Menu_Id))
                        str = " AND user_id0 = " + StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString();
                    StartUp.M_CHK_DATE_YN = StartupBase.SasObj.GetOption("M_CHK_DATE_YN").ToString().Trim();
                    if (StartUpTrans.Editing_Stt_Rec.Equals(string.Empty) && StartUp.M_CHK_DATE_YN == "1")
                    {
                        SelectTime selectTime = new SelectTime();
                        selectTime.LanguageID = "INCTPXESelTime";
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
                    row["ma_nt"] = StartUpTrans.DmctInfo["ma_nt"];
                    row["sl_in"] = (object)0;
                    StartUpTrans.DsTrans.Tables[0].Rows.InsertAt(row, 0);
                    StartUpTrans.tbStatus = DataProvider.FillCommand(StartupBase.SasObj, new SqlCommand("Select * from dmPost where ma_ct like '%" + StartUpTrans.Ma_ct + "%'")).Tables[0];
                    SqlCommand sqlcmd = new SqlCommand("SELECT COUNT(*) FROM v_dmmauhd WHERE ma_ct_qs LIKE @ma_ct");
                    sqlcmd.Parameters.Add("@ma_ct", SqlDbType.Char).Value = (object)("%" + StartUpTrans.Ma_ct + "%");
                    StartUp.IsQLHD = Convert.ToDecimal(StartupBase.SasObj.ExcuteScalar(sqlcmd)) != new Decimal(0);
                    StartUp.M_Tilte = StartUpTrans.M_LAN.Equals("V") ? SysFunc.Cat_Dau(StartUpTrans.CommandInfo["bar"].ToString()) : SysFunc.Cat_Dau(StartUpTrans.CommandInfo["bar2"].ToString());
                    SysFunc.LoadIcon((Window)frmInctpxe);
                    frmInctpxe.StartUpMain = (StartUpTrans)this;
                    frmInctpxe.Title = StartUp.M_Tilte;
                    frmInctpxe.ShowDialog();
                    if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                        return;
                    Application.Current.Shutdown();
                }
            }
        }

        public static DataSet LoadPN(string filterPH)
        {
            DataSet dataSet1 = new DataSet();
            try
            {
                SqlCommand cmd = new SqlCommand("exec LoadVoucher @ma_ct, @PhFilter, @CtFilter, @GtFilter, @sl_ct");
                cmd.Parameters.Add("@ma_ct", SqlDbType.Char).Value = (object)"PNA";
                cmd.Parameters.Add("@PhFilter", SqlDbType.NVarChar, 4000).Value = (object)filterPH;
                cmd.Parameters.Add("@CtFilter", SqlDbType.NVarChar, 4000).Value = (object)"1=1";
                cmd.Parameters.Add("@GtFilter", SqlDbType.NVarChar, 4000).Value = (object)"";
                cmd.Parameters.Add("@sl_ct", SqlDbType.Int).Value = (object)-1;
                dataSet1 = DataProvider.FillCommand(StartupBase.SasObj, cmd);
                cmd.Parameters["@ma_ct"].Value = (object)"PNB";
                DataSet dataSet2 = DataProvider.FillCommand(StartupBase.SasObj, cmd);
                dataSet1.Tables[0].Merge(dataSet2.Tables[0], true, MissingSchemaAction.Ignore);
                dataSet1.Tables[1].Merge(dataSet2.Tables[1], true, MissingSchemaAction.Ignore);
                cmd.Parameters["@ma_ct"].Value = (object)"PND";
                DataSet dataSet3 = DataProvider.FillCommand(StartupBase.SasObj, cmd);
                dataSet1.Tables[0].Merge(dataSet3.Tables[0], true, MissingSchemaAction.Ignore);
                dataSet1.Tables[1].Merge(dataSet3.Tables[1], true, MissingSchemaAction.Ignore);
                StartUpTrans.DsTrans.Tables[0].DefaultView.Sort = "ngay_ct asc, so_ct asc";
                StartUpTrans.DsTrans.Tables[1].DefaultView.Sort = "stt_rec0";
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            return dataSet1;
        }

        public static Decimal GetTonKho(
          string ma_kho,
          string ma_vt,
          string stt_rec,
          object ngay_ct)
        {
            Decimal num = new Decimal(0);
            try
            {
                string str = "ma_kho = '" + ma_kho + "'" + " AND ma_vt = '" + ma_vt + "'";
                SqlCommand sqlcmd = new SqlCommand("exec CheckTonXuatAm 1, @ngay_ct,@Stt_rec, @advance");
                sqlcmd.Parameters.Add("@ngay_ct", SqlDbType.SmallDateTime).Value = ngay_ct;
                sqlcmd.Parameters.Add("@Stt_rec", SqlDbType.Char).Value = (object)stt_rec;
                sqlcmd.Parameters.Add("@advance", SqlDbType.VarChar).Value = (object)str;
                DataTable table = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0];
                if (table.Rows.Count > 0)
                    num = StartUp.ParseDecimal(table.Rows[0]["ton00"], new Decimal(0));
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            return num;
        }

        public static Decimal ParseDecimal(object obj, Decimal defaultvalue)
        {
            Decimal result = defaultvalue;
            Decimal.TryParse(obj != null ? obj.ToString() : defaultvalue.ToString(), out result);
            return result;
        }

        public DateTime GetEndDate(int year, int month)
        {
            DateTime dateTime = new DateTime();
            switch (month)
            {
                case 1:
                case 3:
                case 5:
                case 7:
                case 8:
                case 10:
                case 12:
                    dateTime = new DateTime(year, month, 31);
                    break;
                case 2:
                    dateTime = year % 4 != 0 || year % 100 != 0 ? new DateTime(year, month, 28) : new DateTime(year, month, 29);
                    break;
                case 4:
                case 6:
                case 9:
                case 11:
                    dateTime = new DateTime(year, month, 30);
                    break;
            }
            return dateTime;
        }

        public static Decimal GetRates(string _ma_nt, DateTime _ngay)
        {
            try
            {
                SqlCommand sqlcmd = new SqlCommand("select [dbo].[GetRates](@ma_nt,@ngay_ct)");
                sqlcmd.Parameters.Add("@ma_nt", SqlDbType.Char, 3).Value = (object)_ma_nt;
                sqlcmd.Parameters.Add("@ngay_ct", SqlDbType.VarChar, 8).Value = (object)string.Format("{0:yyyyMMdd}", (object)_ngay);
                object obj = StartupBase.SasObj.ExcuteScalar(sqlcmd);
                return Convert.ToDecimal(obj.Equals((object)DBNull.Value) ? (object)0 : obj);
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            return new Decimal(0);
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

        public static void DataFilter(string stt_rec)
        {
            StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + stt_rec + "'";
            StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + stt_rec + "'";
            StartUpTrans.DsTrans.Tables[1].DefaultView.Sort = "stt_rec0";
        }

        public static string GetLanguageString(string code, string language)
        {
            return code == "M_MA_NT" ? (!StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString().Equals(StartUpTrans.M_ma_nt0) ? StartUpTrans.DsTrans.Tables[0].DefaultView[0]["ma_nt"].ToString() : "") : (code == "M_MA_NT0" ? StartUpTrans.M_ma_nt0 : code);
        }

        public static DataSet CheckData(int mode)
        {
            string format = "exec [dbo].{0} @status, @mode, @stt_rec;";
            SqlCommand sqlcmd = new SqlCommand(StartUpTrans.Check_Valid_Store == null || StartUpTrans.Check_Valid_Store.Length <= 8 ? string.Format(format, (object)"[INCTPXE-CheckData]") : string.Format(format, (object)StartUpTrans.Check_Valid_Store[8]));
            sqlcmd.Parameters.Add("@status", SqlDbType.Char, 1).Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["status"];
            sqlcmd.Parameters.Add("@mode", SqlDbType.Int).Value = (object)mode;
            sqlcmd.Parameters.Add("@stt_rec", SqlDbType.Char, 11).Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"];
            return StartupBase.SasObj.ExcuteReader(sqlcmd);
        }

        public static void GetDmnt(DataSet ds)
        {
            SqlCommand sqlcmd = new SqlCommand("Select *,@ma_nt as ma_nt0, @Type as read_num_type from dmnt");
            sqlcmd.Parameters.Add("@ma_nt", SqlDbType.Char, 3).Value = (object)StartUpTrans.M_ma_nt0;
            sqlcmd.Parameters.Add("@Type", SqlDbType.Char, 1).Value = StartupBase.SasObj.GetOption("M_READ_NUM");
            DataTable table = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0].Copy();
            table.TableName = "TableNTInfo";
            if (ds.Tables.IndexOf("TableNTInfo") >= 0)
                ds.Tables.Remove("TableNTInfo");
            ds.Tables.Add(table);
        }

        public static DataTable GetGiaPN(string ngay_ct, string ma_vt, string ma_kho)
        {
            string format = "Exec {0} @ngay_ct, @ma_vt,@ma_kho;";
            SqlCommand sqlcmd = new SqlCommand(StartUpTrans.Process_Store == null || StartUpTrans.Process_Store.Length <= 11 ? string.Format(format, (object)"[INCTPXE-PN]") : string.Format(format, (object)StartUpTrans.Process_Store[11]));
            sqlcmd.Parameters.Add("@ngay_ct", SqlDbType.VarChar, 8).Value = (object)ngay_ct;
            sqlcmd.Parameters.Add("@ma_vt", SqlDbType.Char, 16).Value = (object)ma_vt;
            sqlcmd.Parameters.Add("@ma_kho", SqlDbType.Char, 8).Value = (object)ma_kho;
            return StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0].Copy();
        }

        public static void DeleteVoucher(
          string _stt_rec,
          string ma_qs,
          ActionTask action,
          bool isNd51)
        {
            string format1 = "exec [dbo].{0} @cMa_ct,@stt_rec;";
            SqlCommand sqlcmd1 = new SqlCommand(StartUpTrans.Process_Store == null || StartUpTrans.Process_Store.Length <= 12 ? string.Format(format1, (object)"[DeleteVoucher]") : string.Format(format1, (object)StartUpTrans.Process_Store[12]));
            sqlcmd1.Parameters.Add("@cMa_ct", SqlDbType.Char, 3).Value = (object)StartUpTrans.Ma_ct;
            sqlcmd1.Parameters.Add("@stt_rec", SqlDbType.Char, 11).Value = (object)_stt_rec;
            StartupBase.SasObj.ExcuteNonQuery(sqlcmd1);
            if (!isNd51)
                return;
            string format2 = "exec [dbo].{0} @stt_rec;";
            SqlCommand sqlcmd2 = new SqlCommand(StartUpTrans.Post_store == null || StartUpTrans.Post_store.Length <= 3 ? string.Format(format2, (object)"[INCTPXE-PostCTHHD]") : string.Format(format2, (object)StartUpTrans.Post_store[3]));
            if (action == ActionTask.Delete)
            {
                sqlcmd2.CommandText += " DECLARE @ngay_ct smalldatetime;";
                sqlcmd2.CommandText += " DECLARE @so_ct numeric(16, 0), @so_ct1 numeric(16, 0);";
                SqlCommand sqlCommand1 = sqlcmd2;
                sqlCommand1.CommandText = sqlCommand1.CommandText + " SELECT @so_ct = so_ct - 1, @so_ct1 = so_ct1 - 1 FROM dmqs WHERE ma_qs='" + ma_qs.Trim() + "';";
                sqlcmd2.CommandText += " IF @so_ct = @so_ct1";
                SqlCommand sqlCommand2 = sqlcmd2;
                sqlCommand2.CommandText = sqlCommand2.CommandText + "    SELECT @ngay_ct = ngay_qs1 FROM dmqs WHERE ma_qs='" + ma_qs.Trim() + "';";
                sqlcmd2.CommandText += " ELSE";
                SqlCommand sqlCommand3 = sqlcmd2;
                sqlCommand3.CommandText = sqlCommand3.CommandText + "    SELECT TOP 1 @ngay_ct = ngay_ct FROM cthhd WHERE ma_qs='" + ma_qs.Trim() + "' AND so_ct IS NOT NULL ORDER BY ngay_ct DESC;";
                SqlCommand sqlCommand4 = sqlcmd2;
                sqlCommand4.CommandText = sqlCommand4.CommandText + " UPDATE dmqs SET so_ct = @so_ct, ngay_ct = ISNULL(@ngay_ct,ngay_qs1) WHERE ma_qs='" + ma_qs.Trim() + "';";
            }
            sqlcmd2.Parameters.Add("@stt_rec", SqlDbType.Char, 11).Value = (object)_stt_rec;
            StartupBase.SasObj.ExcuteNonQuery(sqlcmd2);
        }

        public static bool IsTkMe(string tk)
        {
            bool flag = false;
            try
            {
                SqlCommand sqlcmd = new SqlCommand("exec CheckIsTkMe @tk");
                sqlcmd.Parameters.Add("@tk", SqlDbType.Char).Value = (object)tk;
                if ((int)StartupBase.SasObj.ExcuteScalar(sqlcmd) > 0)
                    flag = true;
            }
            catch (SqlException ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            return flag;
        }
    }
}
