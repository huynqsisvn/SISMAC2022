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
using SasDataLib;

namespace Arttpbtnkhac
{
    internal class PhanBo
    {
        public void F3(DataRecord recPh, DataRecord recCt)
        {
            if (recPh == null || recCt == null)
                return;
            DataF3 dataF3 = new DataF3(recPh, recCt);

            if (dataF3.Tien <= new Decimal(0))
            {
                int num = (int)ExMessageBox.Show(-2630, StartupBase.SasObj, "Phiếu đã phân bổ hết, không thể phân bổ tiếp!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            else
            {
                ArttpbtnkhacF3 ArttpbtnkhacF3 = new ArttpbtnkhacF3();
                ArttpbtnkhacF3.Title = this.GetTitle(recCt.Cells["ngay_ct"].Value, recCt.Cells["so_ct"].Value.ToString().Trim());
                SysFunc.LoadIcon((Window)ArttpbtnkhacF3);
                ArttpbtnkhacF3.BindingSasObj = StartupBase.SasObj;
                ArttpbtnkhacF3.Data = dataF3;
                bool? nullable = ArttpbtnkhacF3.ShowDialog();
                if ((nullable.GetValueOrDefault() ? 0 : (nullable.HasValue ? 1 : 0)) != 0)
                    return;
                ArttpbtnkhacF3.Data.Update(recPh, recCt);
            }
        }

        public void F8(DataRecord recPh, DataRecord recCt)
        {
            if (recPh == null || recCt == null)
                return;
            string ma_ct = recPh.Cells["ma_ct"].Value.ToString();
            if (ExMessageBox.Show(-2635, StartupBase.SasObj, "Xóa phân bổ cho hóa đơn hiện thời?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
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

        public void Auto(DataRecord recPh, BasicGridView grdCt, LoaiPb pb)
        {
            if (recPh == null || grdCt == null)
                return;
            string ma_ct = recPh.Cells["ma_ct"].Value.ToString();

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

        public void Delete(DataRecord recPh, BasicGridView grdCt)
        {
            if (recPh == null || grdCt == null)
                return;
            string ma_ct = recPh.Cells["ma_ct"].Value.ToString();
            string stt_rec = recPh.Cells["stt_rec"].Value.ToString();

            if (ExMessageBox.Show(-2665, StartupBase.SasObj, "Có chắc chắn xóa không?", "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No)
                return;
            this.DeleteOnServer(stt_rec, ma_ct);
            this.DeleteView(recPh, grdCt);
        }

        private void DeleteView(DataRecord recPh, BasicGridView grdCt)
        {
            DataRowView dataItem = recPh.DataItem as DataRowView;
            foreach (DataRowView dataRowView in grdCt.DataSource)
            {
                if (dataRowView["tag"].ToString().ToUpper() == "TRUE")
                {
                    dataRowView["tag"] = false;
                    dataRowView["tien_tb"] = 0;
                    dataRowView["tien_tb_nt"] = 0;
                }
            }
        }

        private void DeleteOnServer(string stt_rec, string ma_ct)
        {
            SqlCommand sqlcmd = new SqlCommand(StartUp.Procedure[1]);
            sqlcmd.CommandType = CommandType.StoredProcedure;
            sqlcmd.Parameters.Add("@Stt_rec", SqlDbType.VarChar).Value = stt_rec;
            sqlcmd.Parameters.Add("@Ma_ct", SqlDbType.VarChar).Value = ma_ct;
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
            DataRowView dataItem = recPh.DataItem as DataRowView;
            //Thuc hien xoa phan bo
            string Stt_rec = dataItem["stt_rec"].ToString();
            string Ma_ct = dataItem["ma_ct"].ToString();
            this.DeleteOnServer(Stt_rec, Ma_ct);

            if ((decimal)PhanBo.ToDec(dataItem["tien"]) == 0)
            {
                ExMessageBox.Show(950, StartupBase.SasObj, "Doanh thu = 0 không thể phân bổ!", "SIS .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return false;
            }
            DataView source = grdCt.DataSource as DataView;
            DataRowView[] array = (from DataRowView x in source where (bool)x["tag"] select x).ToArray();
            if (array.Length == 0)
            {
                ExMessageBox.Show(50, StartupBase.SasObj, "Chưa chọn vật tư để phân bổ!", "SIS .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return false;
            }
            decimal t_tien_vt = 0;

            decimal t_tien_pb = PhanBo.ToDec(dataItem["tien"]);
            DataRowView[] array2 = array;
            decimal tien_pb = 0;
            decimal t_tien_pb_tmp = 0;

            if (StartUp.pbtien == 1)
            {
                t_tien_vt = source.ToTable().AsEnumerable().Where(p => p.Field<bool>("tag")).Sum(x => x.Field<decimal>("tien2"));
                foreach (DataRowView item in array2)
                {
                    tien_pb = SysFunc.Round(t_tien_pb * SysFunc.Parsedecimal(item["tien2"], 0) / t_tien_vt);
                    item["tien_tb"] = tien_pb;
                    item["tien_tb_nt"] = 0;

                    t_tien_pb_tmp = t_tien_pb_tmp + tien_pb;
                }
                array2[0]["tien_tb"] = PhanBo.ToDec(array2[0]["tien_tb"]) + (t_tien_pb_tmp - t_tien_pb);
            }
            else
            {
                t_tien_vt = source.ToTable().AsEnumerable().Where(p => p.Field<bool>("tag")).Sum(x => x.Field<decimal>("so_luong"));
                foreach (DataRowView item in array2)
                {
                    tien_pb = SysFunc.Round(t_tien_pb * SysFunc.Parsedecimal(item["so_luong"], 0) / t_tien_vt);
                    item["tien_tb"] = tien_pb;
                    item["tien_tb_nt"] = 0;


                    t_tien_pb_tmp = t_tien_pb_tmp + tien_pb;
                }
                array2[0]["tien_tb"] = PhanBo.ToDec(array2[0]["tien_tb"]) + (t_tien_pb_tmp - t_tien_pb);
            }


            int m_user_id = Convert.ToInt32(StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString());
            foreach (DataRowView item in array2)
            {
                DataRow row = StartUp.dtCTPBTNK.NewRow();
                row["stt_rec"] = item["stt_rec"];
                row["stt_rec0"] = item["stt_rec0"];
                row["ma_ct"] = item["ma_ct"];
                row["ngay_ct"] = item["ngay_ct"];
                row["so_ct"] = item["so_ct"];
                row["ma_kho_i"] = item["ma_kho_i"];
                row["ma_vt"] = item["ma_vt"];
                row["ma_lo"] = item["ma_lo"];
                row["so_luong"] = item["so_luong"];
                row["so_luong1"] = item["so_luong1"];

                row["dvt1"] = item["dvt1"];
                row["he_so1"] = item["he_so1"];

                row["tien_tb"] = item["tien_tb"];
                row["tien_tb_nt"] = item["tien_tb_nt"];

                row["stt_rec_pb"] = dataItem["stt_rec"];
                row["ma_ct_pb"] = dataItem["ma_ct"];
                row["ngay_ct_pb"] = dataItem["ngay_ct"];
                row["date_pb"] = DateTime.Now.Date;
                row["time_pb"] = DateTime.Now.ToString("HH:mm:ss");
                row["user_id_pb"] = m_user_id;
                row["pb_tn"] = 0;
                ListFunc.inserRowInDataBase("ctttpbtnkh", row, StartupBase.SasObj);
            }
            return true;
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

        public void Auto_Tunhap(DataRecord recPh, BasicGridView grdCt, LoaiPb pb)
        {
            if (recPh == null || grdCt == null)
                return;
            string ma_ct = recPh.Cells["ma_ct"].Value.ToString();

            string str = "ngay_dh";
            if (pb == LoaiPb.Hoa_don)
                str = "ngay_ct,so_ct";
            (grdCt.DataSource as DataView).Sort = str;

            if (this.Phan_bo_tu_nhap(recPh, grdCt))
            {
                int num2 = (int)ExMessageBox.Show(-2655, StartupBase.SasObj, "Đã phân bổ xong!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
            }
            (grdCt.DataSource as DataView).Sort = "";

        }

        private bool Phan_bo_tu_nhap(DataRecord recPh, BasicGridView grdCt)
        {
            DataRowView dataItem = recPh.DataItem as DataRowView;
            //Thuc hien xoa phan bo
            string Stt_rec = dataItem["stt_rec"].ToString();
            string Ma_ct = dataItem["ma_ct"].ToString();
            this.DeleteOnServer(Stt_rec, Ma_ct);

            if ((decimal)PhanBo.ToDec(dataItem["tien"]) == 0)
            {
                ExMessageBox.Show(950, StartupBase.SasObj, "Doanh thu = 0 không thể phân bổ!", "SIS .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return false;
            }
            DataView source = grdCt.DataSource as DataView;
            DataRowView[] array = (from DataRowView x in source where (decimal)x["tien_tb"] != 0 select x).ToArray();
            if (array.Length == 0)
            {
                ExMessageBox.Show(50, StartupBase.SasObj, "Chưa chọn vật tư để phân bổ!", "SIS .NET", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                return false;
            }
            DataRowView[] array2 = array;

            int m_user_id = Convert.ToInt32(StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString());
            foreach (DataRowView item in array2)
            {
                DataRow row = StartUp.dtCTPBTNK.NewRow();
                row["stt_rec"] = item["stt_rec"];
                row["stt_rec0"] = item["stt_rec0"];
                row["ma_ct"] = item["ma_ct"];
                row["ngay_ct"] = item["ngay_ct"];
                row["so_ct"] = item["so_ct"];
                row["ma_kho_i"] = item["ma_kho_i"];
                row["ma_vt"] = item["ma_vt"];
                row["ma_lo"] = item["ma_lo"];
                row["so_luong"] = item["so_luong"];
                row["so_luong1"] = item["so_luong1"];

                row["dvt1"] = item["dvt1"];
                row["he_so1"] = item["he_so1"];

                row["tien_tb"] = item["tien_tb"];
                row["tien_tb_nt"] = item["tien_tb_nt"];

                row["stt_rec_pb"] = dataItem["stt_rec"];
                row["ma_ct_pb"] = dataItem["ma_ct"];
                row["ngay_ct_pb"] = dataItem["ngay_ct"];
                row["date_pb"] = DateTime.Now.Date;
                row["time_pb"] = DateTime.Now.ToString("HH:mm:ss");
                row["user_id_pb"] = m_user_id;
                row["pb_tn"] = 1;

                ListFunc.inserRowInDataBase("ctttpbtnkh", row, StartupBase.SasObj);
            }
            return true;
        }
    }
}
