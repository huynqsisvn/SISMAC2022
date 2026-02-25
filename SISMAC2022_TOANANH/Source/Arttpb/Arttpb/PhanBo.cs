using Infragistics.Windows.DataPresenter;
using SasControls;
using SasFormBrowes;
using System;
using System.Linq;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Globalization;
using System.Windows;

namespace Arttpb
{
    internal class PhanBo
    {
        public void F3(DataRecord recPh, DataRecord recCt)
        {
            if (recPh == null || recCt == null)
                return;
            DataF3 dataF3 = new DataF3(recPh, recCt);
            if (!this.CanModify(dataF3.Stt_rec, dataF3.Ma_ct, nameof(F3)))
                return;
            if (dataF3.Tien <= new Decimal(0))
            {
                int num = (int)ExMessageBox.Show(-2630, StartupBase.SasObj, "Phiếu đã phân bổ hết, không thể phân bổ tiếp!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
            {
                ArttpbF3 arttpbF3 = new ArttpbF3();
                arttpbF3.Title = this.GetTitle(recCt.Cells["ngay_ct"].Value, recCt.Cells["so_ct"].Value.ToString().Trim());
                SysFunc.LoadIcon((Window)arttpbF3);
                arttpbF3.BindingSasObj = StartupBase.SasObj;
                arttpbF3.Data = dataF3;
                bool? nullable = arttpbF3.ShowDialog();
                if ((nullable.GetValueOrDefault() ? 0 : (nullable.HasValue ? 1 : 0)) != 0)
                    return;
                arttpbF3.Data.Update(recPh, recCt);
            }
        }

        public void F8(DataRecord recPh, DataRecord recCt)
        {
            if (recPh == null || recCt == null)
                return;
            string ma_ct = recPh.Cells["ma_ct"].Value.ToString();
            if (!this.CanModify(recPh.Cells["stt_rec"].Value.ToString(), ma_ct, nameof(F8)) || ExMessageBox.Show(-2635, StartupBase.SasObj, "Xóa phân bổ cho hóa đơn hiện thời?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                return;
            DataF8.Delete(recPh, recCt);
        }

        private string GetTitle(object ngay_ct, string so_hd)
        {
            string str = "";
            if (!(ngay_ct is DBNull))
                str = ((DateTime)ngay_ct).ToString("dd-MM-yyyy");
            string empty = string.Empty;
            return SysFunc.Cat_Dau(!StartupBase.M_LAN.Equals("V") ? "Input payments amount for invoice no. " + so_hd + ", date " + str : "Nhap tien thanh toan dot nay cho hoa don so " + so_hd + ", ngày " + str);
        }

        private bool CanModify(string stt_rec, string ma_ct, string action)
        {
            SqlCommand sqlcmd = new SqlCommand(StartUp.Procedure[1]);
            sqlcmd.CommandType = CommandType.StoredProcedure;
            sqlcmd.Parameters.Add("@Stt_rec", SqlDbType.VarChar).Value = (object)stt_rec;
            sqlcmd.Parameters.Add("@Ma_ct", SqlDbType.VarChar).Value = (object)ma_ct;
            DataSet dataSet = StartupBase.SasObj.ExcuteReader(sqlcmd);
            if (dataSet == null || dataSet.Tables.Count <= 0 || dataSet.Tables[0].Rows.Count <= 0 || !(dataSet.Tables[0].Rows[0][0].ToString() != "1"))
                return true;
            switch (action)
            {
                case "F3":
                    int num1 = (int)ExMessageBox.Show(-2640, StartupBase.SasObj, "Không sửa được phiếu này!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    break;
                case "F8":
                    int num2 = (int)ExMessageBox.Show(-2645, StartupBase.SasObj, "Không xoá được phân bổ của phiếu này!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    break;
            }
            return false;
        }

        public void Auto(DataRecord recPh, BasicGridView grdCt, LoaiPb pb)
        {
            if (recPh == null || grdCt == null)
                return;
            string ma_ct = recPh.Cells["ma_ct"].Value.ToString();
            if (!this.CanModify(recPh.Cells["stt_rec"].Value.ToString(), ma_ct, "F3"))
                return;
            if (grdCt.Records.Any<Record>((Func<Record, bool>)(x => (x as DataRecord).Cells["tag"].Value.ToString() == "*")))
            {
                int num1 = (int)ExMessageBox.Show(-2650, StartupBase.SasObj, "Phải xóa phân bổ của các hóa đơn trước!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
            {
                string str = "ngay_dh";
                if (pb == LoaiPb.Hoa_don)
                    str = "ngay_ct,so_ct";
                (grdCt.DataSource as DataView).Sort = str;
                if (this.Phan_bo(recPh, grdCt))
                {
                    int num2 = (int)ExMessageBox.Show(-2655, StartupBase.SasObj, "Đã phân bổ xong!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                }
              (grdCt.DataSource as DataView).Sort = "";
            }
        }

        public void Delete(DataRecord recPh, BasicGridView grdCt)
        {
            if (recPh == null || grdCt == null)
                return;
            string ma_ct = recPh.Cells["ma_ct"].Value.ToString();
            string stt_rec = recPh.Cells["stt_rec"].Value.ToString();
            string tk = recPh.Cells["tk_i"].Value.ToString();
            string ma_kh = recPh.Cells["ma_kh"].Value.ToString();
            if (!this.CanModify(stt_rec, ma_ct, "F8"))
                return;
            if (!grdCt.Records.Any<Record>((Func<Record, bool>)(x => (x as DataRecord).Cells["tag"].Value.ToString() == "*")))
            {
                int num = (int)ExMessageBox.Show(-2660, StartupBase.SasObj, "Phiếu này chưa được phân bổ!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
            {
                if (ExMessageBox.Show(-2665, StartupBase.SasObj, "Có chắc chắn xóa không?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                    return;
                this.DeleteOnServer(stt_rec, ma_ct, tk, ma_kh);
                this.DeleteView(recPh, grdCt);
            }
        }

        private void DeleteView(DataRecord recPh, BasicGridView grdCt)
        {
            DataRowView dataItem = recPh.DataItem as DataRowView;
            dataItem["da_pb"] = (object)0;
            dataItem["tien_chua_pb"] = dataItem["t_tien_nt"];
            foreach (DataRowView dataRowView in grdCt.DataSource)
            {
                if (dataRowView["tag"].ToString() == "*")
                {
                    dataRowView["tag"] = (object)"";
                    dataRowView["tien_con_pt"] = (object)(Decimal)dataRowView["tien_con_pt0"];
                    dataRowView["tien_dt"] = (object)0;
                    dataRowView["date_pb"] = (object)DBNull.Value;
                    dataRowView["time_pb"] = (object)DBNull.Value;
                    dataRowView["user_id_pb"] = (object)DBNull.Value;
                    dataRowView["user_name_pb"] = (object)DBNull.Value;
                }
            }
        }

        private void DeleteOnServer(string stt_rec, string ma_ct, string tk, string ma_kh)
        {
            SqlCommand sqlcmd = new SqlCommand(StartUp.Procedure[5]);
            sqlcmd.CommandType = CommandType.StoredProcedure;
            sqlcmd.Parameters.Add("@Stt_rec", SqlDbType.VarChar).Value = (object)stt_rec;
            sqlcmd.Parameters.Add("@Ma_ct", SqlDbType.VarChar).Value = (object)ma_ct;
            sqlcmd.Parameters.Add("@Tk", SqlDbType.VarChar).Value = (object)tk;
            sqlcmd.Parameters.Add("@Ma_kh", SqlDbType.VarChar).Value = (object)ma_kh;
            StartupBase.SasObj.ExcuteNonQuery(sqlcmd);
        }

        private Decimal GetTienPb(DataRecord rec)
        {
            string str = "SELECT stt_rec, SUM(tien_dt) as tien_dt FROM cttt20 WHERE stt_rec_tt IS NOT NULL AND RTRIM(stt_rec_tt) != '' AND stt_rec = '{1}' AND tk = '{2}' AND ma_kh = '{3}' GROUP BY stt_rec";
            Debug.WriteLine(str);
            string cmdText = string.Format(str, (object)StartUp.M_Ma_nt0, (object)rec.Cells["stt_rec"].Value.ToString(), (object)rec.Cells["tk_i"].Value.ToString(), (object)rec.Cells["ma_kh"].Value.ToString());
            DataSet dataSet = StartupBase.SasObj.ExcuteReader(new SqlCommand(cmdText));
            Decimal dec = PhanBo.ToDec(rec.Cells["t_tien_nt"].Value);
            Decimal num = new Decimal(0);
            if (dataSet != null && dataSet.Tables.Count > 0 && dataSet.Tables[0].Rows.Count > 0)
                num = PhanBo.ToDec(dataSet.Tables[0].Rows[0]["tien_dt"]);
            rec.Cells["tien_chua_pb"].Value = (object)(dec - num);
            return dec - num;
        }

        private bool Phan_bo(DataRecord recPh, BasicGridView grdCt)
        {
            DataF3 dataF3 = new DataF3();
            dataF3.Tien = this.GetTienPb(recPh);
            if (dataF3.Tien <= new Decimal(0))
            {
                int num = (int)ExMessageBox.Show(-2670, StartupBase.SasObj, "Phiếu đã phân bổ hết, không thể phân bổ tiếp!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return false;
            }
            string str1 = "";
            dataF3.Stt_rec = recPh.Cells["stt_rec"].Value.ToString();
            dataF3.Ma_ct = recPh.Cells["ma_ct"].Value.ToString();
            dataF3.Tk_i = recPh.Cells["tk_i"].Value.ToString();
            dataF3.Tk_tt = recPh.Cells["tk_tt"].Value.ToString();
            string dien_giai = recPh.Cells["dien_giaii"].Value.ToString().Replace("'", "''");
            Decimal num1 = new Decimal(0);
            DataRowView dataItem = recPh.DataItem as DataRowView;
            foreach (DataRowView dataRowView in grdCt.DataSource as DataView)
            {
                dataF3.Tien_dt = dataF3.Tien_con_pt = PhanBo.ToDec(dataRowView["tien_con_pt"]);
                if (dataF3.Tien < dataF3.Tien_dt)
                    dataF3.Tien_dt = dataF3.Tien;
                if (!(dataF3.Tien_dt <= new Decimal(0)))
                {
                    dataF3.Stt_rec_tt = dataRowView["stt_rec"].ToString();
                    dataRowView["tag"] = (object)"*";
                    dataRowView["tien_con_pt"] = (object)(dataF3.Tien_con_pt - dataF3.Tien_dt);
                    dataRowView["tien_dt"] = (object)dataF3.Tien_dt;
                    dataRowView["date_pb"] = (object)DateTime.Today.Date;
                    dataRowView["time_pb"] = (object)DateTime.Now.ToString("HH:mm:ss");
                    dataRowView["user_id_pb"] = StartupBase.SasObj.UserInfo.Rows[0]["user_id"];
                    dataRowView["user_name_pb"] = StartupBase.SasObj.UserInfo.Rows[0]["user_name"];
                    str1 += this.GetUpdateCommand(dataF3.Stt_rec, dataF3.Stt_rec_tt, dataF3.Tk_i, dataF3.Tk_tt, dien_giai, dataF3.Ma_ct, (Decimal)dataRowView["tien_dt"]);
                    dataF3.Tien -= dataF3.Tien_dt;
                    num1 += dataF3.Tien_dt;
                    if (dataF3.Tien <= new Decimal(0))
                        break;
                }
            }
            dataItem["da_pb"] = (object)num1;
            dataItem["tien_chua_pb"] = (object)(PhanBo.ToDec(dataItem["t_tien_nt"]) - num1);
            string str2 = str1 + string.Format("\nEXEC dbo.Arttpb;70 '{0}', '{1}'", (object)dataF3.Stt_rec, (object)dataF3.Ma_ct);
            Debug.WriteLine(str2);
            StartupBase.SasObj.ExcuteNonQuery(new SqlCommand(str2));
            return true;
        }

        private string GetUpdateCommand(
          string stt_rec,
          string stt_rec_tt,
          string tk,
          string tk_tt,
          string dien_giai,
          string ma_ct,
          Decimal tien_dt)
        {
            int num = (int)StartupBase.SasObj.UserInfo.Rows[0]["user_id"];
            return string.Format("\nEXEC ArttpbF3 '{0}', '{1}', '{2}', N'{3}', '{4}', '{5}', {6}, 1, {7};", (object)stt_rec, (object)stt_rec_tt, (object)tk, (object)tk_tt, (object)dien_giai, (object)ma_ct, (object)PhanBo.ToS((object)tien_dt), (object)num);
        }

        public static Decimal ToDec(object value)
        {
            if (value == null || value is DBNull)
                return new Decimal(0);
            return (Decimal)value;
        }

        public static string ToS(object value)
        {
            if (value == null || value is DBNull)
                return "";
            return ((Decimal)value).ToString((IFormatProvider)new CultureInfo("en-US")).Replace(',', '.');
        }
    }
}
