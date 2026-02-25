using SasControls;
using SasDataLib;
using SasDefine;
using SasErrorLib;
using SasFormBrowes;
using SasVoucherLib;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Linq;
using System.Text;
using System.Windows;

namespace SOCTHDL
{
    public class StartUp : StartUpTrans
    {
        public static string M_Tilte = string.Empty;
        public static string M_ma_nt = string.Empty;
        public static int M_BP_BH = 0;
        public static int M_UPDATE_GIA2 = 0;
        public static string M_CHK_DATE_YN = "";
        public static string stringBrowse1 = "";
        public static string stringBrowse2 = "";
        public static string stringBrowse3 = "";
        public static string stringBrowse4 = "";
        public static SqlCommand TransFilterCmd;
        public static int M_THUE_KM_CK;
        public static string M_CHK_TON_VT;
        public static string M_MA_THUE;
        public static string M_PHONE;
        public static DateTime? M_NGAY_BAT_DAU;
        public static DateTime? M_NGAY_KET_THUC;
        private FrmSOCTHDL _Form;
        public static DateTime M_ngay_ct0;
        public static bool IsQLHD;
        public static DateTime ngay_gia_px;
        public static DataTable dtRegInfo;
        public static string M_COMMENT_BL = string.Empty;
        public static string M_MA_KHO_BL = string.Empty;
        public static string M_MA_BP_BL = string.Empty;
        public static string M_MA_KH_BL = string.Empty;
        public static string M_MA_NX_BL = string.Empty;
        public static string M_MA_QS_BL = string.Empty;
        public static string M_MA_QS2_BL = string.Empty;
        public override void Run()
        {
            StartupBase.Namespace = "SOCTHDL";
            StartUpTrans.Ma_ct = "HDL";
            StartUpTrans.filterId = "SOCTHDL";
            StartUpTrans.M_ma_nt0 = StartupBase.SasObj.GetOption("M_MA_NT0").ToString().Trim().ToUpper();
            StartUpTrans.Ws_Id = StartupBase.SasObj.GetOption("M_WS_ID").ToString().Trim().ToUpper();
            StartUpTrans.M_LAN = StartupBase.SasObj.GetOption("M_LAN").ToString().Trim().ToUpper();
            StartUpTrans.M_MST_CHECK = StartupBase.SasObj.GetOption("M_MST_CHECK").ToString().Trim().ToUpper();
            StartUp.M_CHK_TON_VT = StartupBase.SasObj.GetOption("M_CHK_TON_VT").ToString().Trim();
            StartUp.M_MA_THUE = StartupBase.SasObj.GetOption("M_MA_THUE").ToString().Trim();
            StartUp.M_PHONE = StartupBase.SasObj.GetOption("M_PHONE").ToString().Trim();
            StartUp.M_UPDATE_GIA2 = (int)Convert.ToInt16(StartupBase.SasObj.GetOption("M_UPDATE_GIA2"));
            StartUp.M_ngay_ct0 = Convert.ToDateTime(StartupBase.SasObj.GetSysvar("M_NGAY_KY1"));
            StartUp.ngay_gia_px = DateTime.Parse(StartupBase.SasObj.GetOption("M_NGAY_GIA_PX").ToString());
            StartUp.M_MA_BP_BL = StartupBase.SasObj.UserInfo.Rows[0]["ma_bp_bl"].ToString().Trim();
            StartUp.M_MA_KH_BL = StartupBase.SasObj.UserInfo.Rows[0]["ma_kh_bl"].ToString().Trim();
            StartUp.M_MA_KHO_BL = StartupBase.SasObj.UserInfo.Rows[0]["ma_kho_bl"].ToString().Trim();
            StartUp.M_MA_NX_BL = StartupBase.SasObj.UserInfo.Rows[0]["ma_nx_bl"].ToString().Trim();
            StartUp.M_MA_QS_BL = StartupBase.SasObj.UserInfo.Rows[0]["ma_qs_bl"].ToString().Trim();
            StartUp.M_MA_QS2_BL = StartupBase.SasObj.UserInfo.Rows[0]["ma_qs_bl2"].ToString().Trim();
            StartUp.M_COMMENT_BL = StartupBase.SasObj.UserInfo.Rows[0]["comment"].ToString();
            StartUp.M_User_Id = Convert.ToInt16(StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString());

            StartUpTrans.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
            StartUpTrans.DmctInfo = DataLoader.GetSqlFieldValue(StartupBase.SasObj, "dmct", "ma_ct", StartUpTrans.Ma_ct);
            if (StartUpTrans.CommandInfo == null)
            {
                int num = (int)ExMessageBox.Show(835, StartupBase.SasObj, "Chưa khai báo command hoặc command ngầm định sai!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                    return;
                Application.Current.Shutdown();
                return;
            }
            if(StartUpTrans.DmctInfo ==null)
            {
                int num = (int)ExMessageBox.Show(840, StartupBase.SasObj, "Chưa khai báo chứng từ hoặc chứng từ ngầm định sai!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                    return;
                Application.Current.Shutdown();
                return;
            }
            StartUp.dtRegInfo = StartupBase.SasObj.GetRegInfo();
            StartUpTrans.M_ngay_lct = StartUpTrans.DmctInfo["m_ngay_lct"].ToString();
            StartUpTrans.M_ong_ba = StartUpTrans.DmctInfo["m_ong_ba"].ToString();
            StartUpTrans.Check_Valid_Store = StartUpTrans.DmctInfo["Check_Valid_Store"].ToString().Trim().Split('|');
            StartUpTrans.Post_store = StartUpTrans.DmctInfo["Post_store"].ToString().Trim().Split('|');
            StartUpTrans.Process_Store = StartUpTrans.DmctInfo["Process_Store"].ToString().Trim().Split('|');
            int.TryParse(StartUpTrans.DmctInfo["m_sl_ct0"].ToString(), out StartUpTrans.M_sl_ct0);
            int.TryParse(StartUpTrans.DmctInfo["m_bp_bh"].ToString(), out StartUp.M_BP_BH);
            string[] strArray = (string[])null;
            if (StartUpTrans.M_LAN.Trim().Equals("V"))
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
                StartUp.stringBrowse3 = strArray[2];
                StartUp.stringBrowse4 = strArray[3];
            }
            StartUpTrans.filterView = string.Format("{0};{1};{2}", StartUpTrans.DmctInfo["v_phdbf"].ToString().Trim(), StartUpTrans.DmctInfo["v_ctdbf"].ToString().Trim(), StartUpTrans.DmctInfo["v_ctgtdbf"].ToString().Trim());
            this._Form = new FrmSOCTHDL();
            StartUp.M_Tilte = SysFunc.Cat_Dau(StartUpTrans.M_LAN.Equals("V") ? StartUpTrans.CommandInfo["bar"].ToString() : StartUpTrans.CommandInfo["bar2"].ToString());
            string str = " AND 1=1";
            if(!SysFunc.CheckPermission(StartupBase.SasObj, ActionTask.View, StartupBase.Menu_Id))
                str = " AND user_id0 = " + StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString();
            StartUp.M_CHK_DATE_YN = StartupBase.SasObj.GetOption("M_CHK_DATE_YN").ToString().Trim();
            if (StartUpTrans.Editing_Stt_Rec.Equals(string.Empty) && StartUp.M_CHK_DATE_YN == "1")
            {
                SelectTime selectTime = new SelectTime();
                selectTime.LanguageID = "SOCTHDLSelTime";
                SysFunc.LoadIcon((Window)selectTime);
                selectTime.ShowDialog();
                if (selectTime.IsOK)
                {
                    StartUp.M_NGAY_BAT_DAU = new DateTime?((DateTime)selectTime.M_NGAY_CT1);
                    StartUp.M_NGAY_KET_THUC = new DateTime?((DateTime)selectTime.M_NGAY_CT2);
                    str += string.Format(" AND ngay_ct BETWEEN '{0:yyyyMMdd}' AND '{1:yyyyMMdd}'", StartUp.M_NGAY_BAT_DAU, StartUp.M_NGAY_KET_THUC);
                }
                else
                {
                    if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                        return;
                    Application.Current.Shutdown();
                    return;
                }
            }

            string format = "exec {0} @ma_ct, @PhFilter, @CtFilter, @GtFilter,@sl_ct;";
            StartUp.TransFilterCmd = new SqlCommand(StartUpTrans.Process_Store == null || StartUpTrans.Process_Store.Length <= 0 ? string.Format(format, "[LoadVoucher]") : string.Format(format, StartUpTrans.Process_Store[0]));
            StartUp.TransFilterCmd.Parameters.Add("@ma_ct", SqlDbType.Char).Value = StartUpTrans.Ma_ct;
            StartUp.TransFilterCmd.Parameters.Add("@PhFilter", SqlDbType.NVarChar, 4000).Value = (object)((StartUpTrans.Editing_Stt_Rec.Equals(string.Empty) ? "1=1 AND ma_dvcs = '" + StartupBase.SasObj.M_ma_dvcs.Trim() + "'" : "stt_rec = '" + StartUpTrans.Editing_Stt_Rec + "'") + str);
            StartUp.TransFilterCmd.Parameters.Add("@CtFilter", SqlDbType.NVarChar, 4000).Value = "1=1";
            StartUp.TransFilterCmd.Parameters.Add("@GtFilter", SqlDbType.NVarChar, 4000).Value = "1=1";
            StartUp.TransFilterCmd.Parameters.Add("@Sl_ct", SqlDbType.Int).Value = (StartUpTrans.Editing_Stt_Rec.Equals(string.Empty) ? StartUpTrans.M_sl_ct0 : 1);
            StartUpTrans.DsTrans = DataProvider.FillCommand(StartupBase.SasObj, StartUp.TransFilterCmd);
            StartUpTrans.DsTrans.Tables[0].DefaultView.Sort = "ngay_ct asc, so_ct asc";
            StartUpTrans.DsTrans.Tables[1].DefaultView.Sort = "stt_rec0";

            DataRow row = StartUpTrans.DsTrans.Tables[0].NewRow();
            row["stt_rec"] = string.Empty;
            row["ma_nt"] = StartUpTrans.M_ma_nt0;
            StartUpTrans.DsTrans.Tables[0].Rows.InsertAt(row, 0);
            StartUpTrans.tbStatus = StartupBase.SasObj.GetPostInfo(StartUpTrans.Ma_ct);
            SqlCommand sqlcmd = new SqlCommand("SELECT COUNT(*) FROM v_dmmauhd WHERE ma_ct_qs LIKE @ma_ct");
            sqlcmd.Parameters.Add("@ma_ct", SqlDbType.Char).Value = ("%" + StartUpTrans.Ma_ct + "%");
            StartUp.IsQLHD = Convert.ToDecimal(StartupBase.SasObj.ExcuteScalar(sqlcmd)) != new Decimal(0);
            this._Form.Title = StartUp.M_Tilte;
            this._Form.StartUpMain = (StartUpTrans)this;
            SysFunc.LoadIcon((Window)this._Form);
            this._Form.ShowDialog();
        }

        public static void DataFilter(string stt_rec)
        {
            StartUpTrans.DsTrans.Tables[0].DefaultView.RowFilter = "stt_rec= '" + stt_rec + "'";
            StartUpTrans.DsTrans.Tables[1].DefaultView.RowFilter = "stt_rec= '" + stt_rec + "'";
            StartUpTrans.DsTrans.Tables[1].DefaultView.Sort = "stt_rec0";
        }
        public static bool IsTkMe(string tk)
        {
            bool flag = false;
            try
            {
                SqlCommand sqlcmd = new SqlCommand("exec CheckIsTkMe @tk");
                sqlcmd.Parameters.Add("@tk", SqlDbType.Char).Value = tk;
                if ((int)StartupBase.SasObj.ExcuteScalar(sqlcmd) > 0)
                    flag = true;
            }
            catch (SqlException ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            return flag;
        }

        public static Decimal GetRates(string _ma_nt, DateTime _ngay)
        {
            try
            {
                SqlCommand sqlcmd = new SqlCommand("select [dbo].[GetRates](@ma_nt,@ngay_ct)");
                sqlcmd.Parameters.Add("@ma_nt", SqlDbType.Char, 3).Value = _ma_nt;
                sqlcmd.Parameters.Add("@ngay_ct", SqlDbType.VarChar, 8).Value = string.Format("{0:yyyyMMdd}", _ngay);
                object obj = StartupBase.SasObj.ExcuteScalar(sqlcmd);
                return Convert.ToDecimal(obj.Equals(DBNull.Value) ? 0 : obj);
            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            return new Decimal(0);
        }
        public static void DeleteVoucher(
      string _stt_rec,
      string ma_qs,
      ActionTask action,
      bool isNd51)
        {
            SqlCommand sqlcmd1 = new SqlCommand("exec [dbo].[DeleteVoucher] @ma_ct, @stt_rec");
            sqlcmd1.Parameters.Add("@ma_ct", SqlDbType.Char, 3).Value = StartUpTrans.Ma_ct;
            sqlcmd1.Parameters.Add("@stt_rec", SqlDbType.Char, 11).Value = _stt_rec;
            StartupBase.SasObj.ExcuteNonQuery(sqlcmd1);
            if (!isNd51)
                return;
            string format = "exec [dbo].{0} @stt_rec;";
            SqlCommand sqlcmd2 = new SqlCommand(StartUpTrans.Post_store == null || StartUpTrans.Post_store.Length <= 3 ? string.Format(format, "[SOCTHDL-PostCTHHD]") : string.Format(format, StartUpTrans.Post_store[3]));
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
            sqlcmd2.Parameters.Add("@stt_rec", SqlDbType.Char, 11).Value = _stt_rec;
            StartupBase.SasObj.ExcuteNonQuery(sqlcmd2);
        }
        public static void DeletePT(string _stt_rec, string ma_ct)
        {
            string format = "exec [dbo].{0} @cMa_ct,@stt_rec;";
            SqlCommand sqlcmd = new SqlCommand(StartUpTrans.Process_Store == null || StartUpTrans.Process_Store.Length <= 11 ? string.Format(format, "[DeleteVoucher]") : string.Format(format, StartUpTrans.Process_Store[11]));
            sqlcmd.Parameters.Add("@cMa_ct", SqlDbType.Char, 3).Value = ma_ct;
            sqlcmd.Parameters.Add("@stt_rec", SqlDbType.Char, 11).Value = _stt_rec;
            StartupBase.SasObj.ExcuteNonQuery(sqlcmd);
        }
        public static DataSet CheckData(int mode)
        {
            string format = "exec [dbo].{0} @status, @mode, @stt_rec;";
            SqlCommand sqlcmd = new SqlCommand(StartUpTrans.Check_Valid_Store == null || StartUpTrans.Check_Valid_Store.Length <= 8 ? string.Format(format, "[SOCTHDL-CheckData]") : string.Format(format, StartUpTrans.Check_Valid_Store[8]));
            sqlcmd.Parameters.Add("@status", SqlDbType.Char, 1).Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["status"];
            sqlcmd.Parameters.Add("@mode", SqlDbType.Int).Value = (object)mode;
            sqlcmd.Parameters.Add("@stt_rec", SqlDbType.Char, 11).Value = StartUpTrans.DsTrans.Tables[0].DefaultView[0]["stt_rec"];
            return StartupBase.SasObj.ExcuteReader(sqlcmd);
        }
        public static DataTable GetDmnt()
        {
            SqlCommand sqlcmd = new SqlCommand("Select *,@ma_nt as ma_nt0, @Type as read_num_type from dmnt");
            sqlcmd.Parameters.Add("@ma_nt", SqlDbType.Char, 3).Value = (object)StartUpTrans.M_ma_nt0;
            sqlcmd.Parameters.Add("@Type", SqlDbType.Char, 1).Value = StartupBase.SasObj.GetOption("M_READ_NUM");
            DataTable dataTable = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0].Copy();
            dataTable.TableName = "TableNTInfo";
            if (StartUpTrans.DsTrans.Tables.IndexOf("TableNTInfo") >= 0)
                StartUpTrans.DsTrans.Tables.Remove("TableNTInfo");
            return dataTable;
        }
        public static DataSet GetPhieuht(string stt_rec)
        {
            SqlCommand sqlcmd = new SqlCommand("InPhieuht");
            sqlcmd.CommandType = CommandType.StoredProcedure;
            sqlcmd.Parameters.Add("@Stt_rec", SqlDbType.VarChar).Value = stt_rec;
            DataSet _ds = StartupBase.SasObj.ExcuteReader(sqlcmd);
            StartUp.GetDmnt(_ds);
            return _ds;
        }
        public static void GetDmnt(DataSet _ds)
        {
            SqlCommand sqlcmd = new SqlCommand("Select *,@ma_nt as ma_nt0, @Type as read_num_type from dmnt");
            sqlcmd.Parameters.Add("@ma_nt", SqlDbType.Char, 3).Value = StartUpTrans.M_ma_nt0;
            sqlcmd.Parameters.Add("@Type", SqlDbType.Char, 1).Value = StartupBase.SasObj.GetOption("M_READ_NUM");
            DataTable table = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0].Copy();
            table.TableName = "TableNTInfo";
            if (_ds.Tables.IndexOf("TableNTInfo") >= 0)
                _ds.Tables.Remove("TableNTInfo");
            _ds.Tables.Add(table);
        }
    }
}
