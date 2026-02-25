using Infragistics.Windows.DataPresenter;
using SasControls;
using System;
using System.Data;
using System.Data.SqlClient;

namespace Arttpbtnkhac
{
    public class DataF3
    {
        public Decimal Tien { get; set; }

        public Decimal Tien_con_pt0 { get; set; }

        public Decimal Tien_con_pt { get; set; }

        public Decimal Tien_dt { get; set; }

        public Decimal Tien_dt0 { get; set; }

        public string Ma_ct { get; set; }

        public string Ma_nt { get; set; }

        public string Stt_rec { get; set; }

        public string Stt_rec_tt { get; set; }

        public string Tk_i { get; set; }

        public string Tk_tt { get; set; }

        public string Dien_giai { get; set; }

        public DataF3()
        {
        }

        public DataF3(DataRecord recPh, DataRecord recCt)
        {
            this.Ma_ct = recPh.Cells["ma_ct"].Value.ToString();
            this.Ma_nt = recPh.Cells["ma_nt"].Value.ToString();
            this.Stt_rec = recPh.Cells["stt_rec"].Value.ToString();
            this.Stt_rec_tt = recCt.Cells["stt_rec"].Value.ToString();
            this.Tk_i = recPh.Cells["tk_i"].Value.ToString();
            this.Tk_tt = recPh.Cells["tk_tt"].Value.ToString();
            this.Dien_giai = recPh.Cells["dien_giaii"].Value.ToString();
            this.Tien = this.Get_t_tien_nt(recPh);
            this.Tien_con_pt0 = PhanBo.ToDec(recCt.Cells["tien_con_pt0"].Value);
            this.Tien_con_pt = PhanBo.ToDec(recCt.Cells["tien_con_pt"].Value);
            this.Tien_dt0 = this.Tien_dt = PhanBo.ToDec(recCt.Cells["tien_dt"].Value);
        }

        private Decimal Get_t_tien_nt(DataRecord rec)
        {
            return PhanBo.ToDec(rec.Cells["tien_chua_pb"].Value);
        }

        public void Update(DataRecord recPh, DataRecord recCt)
        {
            this.Tien_con_pt = this.Tien_con_pt0 - this.Tien_dt;
            this.UpdateOnServer();
            this.UpdateView(recPh, recCt);
        }

        private void UpdateView(DataRecord recPh, DataRecord recCt)
        {
            DataRowView dataItem1 = recPh.DataItem as DataRowView;
            DataRowView dataItem2 = recCt.DataItem as DataRowView;
            dataItem2["tien_con_pt"] = (object)this.Tien_con_pt;
            dataItem2["tien_dt"] = (object)this.Tien_dt;
            dataItem2["tag"] = (object)"*";
            dataItem2["date_pb"] = (object)DateTime.Today.Date;
            dataItem2["time_pb"] = (object)DateTime.Now.ToString("HH:mm:ss");
            dataItem2["user_id_pb"] = StartupBase.SasObj.UserInfo.Rows[0]["user_id"];
            dataItem2["user_name_pb"] = StartupBase.SasObj.UserInfo.Rows[0]["user_name"];
            dataItem1["da_pb"] = (object)(PhanBo.ToDec(dataItem1["da_pb"]) - this.Tien_dt0 + this.Tien_dt);
            dataItem1["tien_chua_pb"] = (object)(PhanBo.ToDec(dataItem1["t_tien_nt"]) - PhanBo.ToDec(dataItem1["da_pb"]));
        }

        private void UpdateOnServer()
        {
            int num = (int)StartupBase.SasObj.UserInfo.Rows[0]["user_id"];
            SqlCommand sqlcmd = new SqlCommand(StartUp.Procedure[2]);
            sqlcmd.CommandType = CommandType.StoredProcedure;
            sqlcmd.Parameters.Add("@Stt_rec", SqlDbType.VarChar).Value = (object)this.Stt_rec;
            sqlcmd.Parameters.Add("@Stt_rec_tt", SqlDbType.VarChar).Value = (object)this.Stt_rec_tt;
            sqlcmd.Parameters.Add("@Tk", SqlDbType.VarChar).Value = (object)this.Tk_i;
            sqlcmd.Parameters.Add("@Tk_tt", SqlDbType.VarChar).Value = (object)this.Tk_tt;
            sqlcmd.Parameters.Add("@Dien_giai", SqlDbType.NVarChar).Value = (object)this.Dien_giai;
            sqlcmd.Parameters.Add("@Ma_ct", SqlDbType.VarChar).Value = (object)this.Ma_ct;
            sqlcmd.Parameters.Add("@Tien_dt", SqlDbType.Decimal).Value = (object)this.Tien_dt;
            sqlcmd.Parameters.Add("@User_id", SqlDbType.Int).Value = (object)num;
            StartupBase.SasObj.ExcuteNonQuery(sqlcmd);
        }
    }
}
