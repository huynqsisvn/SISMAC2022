using Newtonsoft.Json;
using SasControls;
using SasDataLib;
using SasErrorLib;
using SasFormBrowes;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.IO;
using System.Net;
using System.Text;
using System.Windows;

namespace CusGETHD_TC
{
    public class StartUp : StartupBase
    {
        private static DataRow CommandInfo;
        public static DateTime M_ngay_ct0;
        public static string M_ma_nt0;
        private static FrmFilter _frmLoc;
        public static string m_user_name = string.Empty;
        public static int m_user_id = 0;
        public static string WsUrl = "";
        public static DateTime ngay1;
        public static DateTime ngay2;
        public static string type = "1";
        public static int so_ct1;
        public static int so_ct2;
        public static DataTable newDataTable = null;
        public static DataTable newDataTableDT = null;
        public static DataTable sqlTableFieldList = null;
        public static DataTable sqlTableFieldListDT = null;
        private static string url_phieu_thu = @"http://14.224.228.156:8187/api/apiCTMSKPhieuThu/ExportPhieuThu";
        private static string url_doanh_thu = @"http://14.224.228.156:8187/api/apiCTMSKPhieuHachToan/ExportPhieuHachToan";
        private static string url_dmkh = @"http://14.224.228.156:8187/api/apiCTMSKKhachHang/SearchKhachHang";
        private static DataTable TableKH;
        private static DataTable TableDT;
        private static DataTable TablePT;
        public static string[] url_arr;
        public override void Run()
        {
            StartupBase.Namespace = "CusGETHD_TC";
            try
            {
                StartUp.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
                if (StartUp.CommandInfo == null)
                {
                    int num = (int)ExMessageBox.Show(285, StartupBase.SasObj, "Chưa khai báo command hoặc command ngầm định sai!", "", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                        return;
                    Application.Current.Shutdown();
                }

                string ipinfo = "";
                try
                {
                    ipinfo = new WebClient().DownloadString("https://ipinfo.io/ip");
                }
                catch
                {
                }
                if (ipinfo == "14.224.228.156")
                {
                    url_phieu_thu = "http://14.224.228.156:8187/api/apiCTMSKPhieuThu/ExportPhieuThu";
                    url_doanh_thu = "http://14.224.228.156:8187/api/apiCTMSKPhieuHachToan/ExportPhieuHachToan";
                    url_dmkh = "http://14.224.228.156:8187/api/apiCTMSKKhachHang/SearchKhachHang";
                }
                else
                {
                    url_phieu_thu = "http://172.16.10.74:8187/api/apiCTMSKPhieuThu/ExportPhieuThu";
                    url_doanh_thu = "http://172.16.10.74:8187/api/apiCTMSKPhieuHachToan/ExportPhieuHachToan";
                    url_dmkh = "http://172.16.10.74:8187/api/apiCTMSKKhachHang/SearchKhachHang";
                }

                StartUp.TablePT = StartUp.GetRow("TC_PHIEUTHU");
                StartUp.TableKH = StartUp.GetRow("dmkhimex");

                StartUp.m_user_name = StartupBase.SasObj.UserInfo.Rows[0]["user_name"].ToString().Trim();
                StartUp.m_user_id = Convert.ToInt32(StartupBase.SasObj.UserInfo.Rows[0]["user_id"].ToString().Trim());

                sqlTableFieldList = ListFunc.GetSqlTableFieldList(StartupBase.SasObj, "bkctqltn");
                StartUp.newDataTable = StartUp.GetRow("bkctqltn");

                sqlTableFieldListDT = ListFunc.GetSqlTableFieldList(StartupBase.SasObj, "ImexHD1");
                StartUp.newDataTableDT = StartUp.GetRow("ImexHD1");
                StartUp.TableDT = StartUp.newDataTableDT;
                StartUp._frmLoc = new FrmFilter();
                StartUp._frmLoc.Title = SysFunc.Cat_Dau(StartupBase.M_LAN.Equals("V") ? StartUp.CommandInfo["bar"].ToString() : StartUp.CommandInfo["bar2"].ToString());
                StartUp._frmLoc.ShowDialog();
            }
            catch (Exception ex)
            {
                int num = (int)MessageBox.Show(ex.Message);
            }
        }

        public static void QueryData(DateTime ngay_ct1, DateTime ngay_ct2, string type)
        {
            try
            {
                string str = "";
                type = type ?? "1";
                int count = 0;
                int countDT = 0;
                int countKH = 0;
                if (type.Trim() == "1")
                {
                    // ==========================================
                    // 1️⃣ XÓA PHIẾU THU THEO NGÀY
                    // ==========================================
                    var cmdDelete = new SqlCommand(
                        "DELETE FROM TC_PHIEUTHU WHERE NgayThu BETWEEN @d1 AND @d2"
                    );
                    cmdDelete.Parameters.AddWithValue("@d1", ngay_ct1.ToString("yyyyMMdd"));
                    cmdDelete.Parameters.AddWithValue("@d2", ngay_ct2.ToString("yyyyMMdd"));

                    StartupBase.SasObj.ExcuteNonQuery(cmdDelete);

                    // ==========================================
                    // 2️⃣ GỌI API LẤY DỮ LIỆU
                    // ==========================================
                    string str1 = GETDAT_QLTN(url_phieu_thu);
                    PhieuThus phieuThus = JsonConvert.DeserializeObject<PhieuThus>(str1);

                    if (phieuThus == null || !phieuThus.result || phieuThus.data == null)
                    {
                        MessageBox.Show("Không có số liệu để tạo phiếu");
                        return;
                    }

                    int countPT = 0;
                    int countKH1 = 0;
                    int lastID = -1;
                    int stt = 0;

                    List<string> newKHs = new List<string>(); 

                    // ==========================================
                    // 3️⃣ XỬ LÝ TỪNG PHIẾU THU
                    // ==========================================
                    foreach (var item in phieuThus.data)
                    {
                        DataRow row = StartUp.TablePT.NewRow();
                        row["ID"] = item.ID;
                        row["SoPT"] = item.SoPT?.Trim() ?? "";
                        row["NgayThu"] = item.NgayThu ?? (object)DBNull.Value;
                        row["LyDo"] = item.LyDo?.Trim() ?? "";
                        row["SoTien"] = item.SoTien ?? 0;
                        row["TKNo"] = item.TKNo?.Trim() ?? "";
                        row["TKCo"] = item.TKCo?.Trim() ?? "";
                        row["NguoiNop"] = item.NguoiNop?.Trim() ?? "";
                        row["HinhThucTT"] = item.HinhThucTT?.Trim() ?? "";
                        row["TenNH"] = item.TenNH?.Trim() ?? "";
                        row["SoTK"] = item.SoTK?.Trim() ?? ""; 
                        row["DiaChiNguoiNop"] = item.DiaChiNguoiNop?.Trim() ?? "";
                        row["GhiChuCT"] = item.GhiChuCT?.Trim() ?? "";
                        row["SoTienCT"] = item.SoTienCT ?? 0;
                        row["TenPL"] = item.TenPL?.Trim() ?? "";
                        row["MaTiec"] = item.MaTiec?.Trim() ?? "";
                        row["MaLoaiTiec"] = item.MaLoaiTiec?.Trim() ?? "";
                        row["MaKhachHang"] = item.MaKhachHang?.Trim() ?? "";
                        row["TenKN"] = DBNull.Value;
                        row["TenLoai"] = DBNull.Value;
                        row["KyHieu"] = DBNull.Value;
                        row["TenKH"] = DBNull.Value;
                        row["MaKhoanMuc"] = DBNull.Value;
                        row["SoTaiKhoan"] = DBNull.Value;
                        row["LoaiTiec"] = DBNull.Value;
                        row["GioThu"] = DBNull.Value;
                        row["stt_rec0"] = DBNull.Value;

               
                        // ==========================================
                        // 4️⃣ CHECK + INSERT KH
                        // ==========================================
                        string ma_kh = item.MaKhachHang?.Trim() ?? "";

                        if (!string.IsNullOrEmpty(ma_kh))
                        {
                            SqlCommand cmdCheck = new SqlCommand(
                                "SELECT COUNT(*) FROM dmkhimex WHERE ma_kh = @ma_kh"
                            );
                            cmdCheck.Parameters.AddWithValue("@ma_kh", ma_kh);

                            int exists = ParseInt(StartupBase.SasObj.ExcuteScalar(cmdCheck), 0);

                            if (exists == 0)
                            {
                                string jsonKH = GETDAT_DMKH(ma_kh, true);

                                if (!string.IsNullOrEmpty(jsonKH))
                                {
                                    DmKhs khs = JsonConvert.DeserializeObject<DmKhs>(jsonKH);

                                    if (khs != null && khs.result && khs.data.Count > 0)
                                    {
                                        var kh = khs.data[0];

                                        DataRow rowKH = StartUp.TableKH.NewRow();
                                        rowKH["ma_kh"] = kh.MaKhachHang?.Trim() ?? "";
                                        rowKH["ten_kh"] = kh.TenKH?.Trim() ?? "";
                                        rowKH["ma_so_thue"] = kh.MaSoThueKH?.Trim() ?? "";
                                        rowKH["dia_chi"] = kh.DiaChiKH?.Trim() ?? "";
                                        rowKH["dien_thoai"] = kh.DienThoaiKH?.Trim() ?? "";
                                        rowKH["e_mail"] = kh.EmailKH?.Trim() ?? "";
                                        rowKH["fax"] = kh.FaxKH?.Trim() ?? "";
                                        rowKH["ong_ba"] = kh.DaiDienKH?.Trim() ?? "";
                                        rowKH["ten_bp"] = kh.ChucVuDaiDienKH?.Trim() ?? "";
                                        rowKH["ma_td1"] = kh.NhomKH?.Trim() ?? "";
                                        rowKH["ma_td2"] = kh.MaTiec?.Trim() ?? "";
                                        rowKH["ma_td3"] = kh.MaLoaiTiec?.Trim() ?? "";
                                        rowKH["date"] = DateTime.Now;

                                        ListFunc.inserRowInDataBase("dmkhimex", rowKH, StartupBase.SasObj);
                                        countKH++;

                                        newKHs.Add(ma_kh);
                                    }
                                }
                            }
                        }

                        // ==========================================
                        // 5️⃣ COUNT GROUP
                        // ==========================================
                        int currID = StartUp.ParseInt(item.ID, 0);
                        if (currID == lastID)
                        {
                            stt++;
                        }
                        else
                        {
                            lastID = currID;
                            stt = 1;
                            countPT++;
                        }


                        StartUp.TablePT.Rows.Add(row);
                        ListFunc.inserRowInDataBase("TC_PHIEUTHU", row, StartupBase.SasObj);
                    }

                    // ==========================================
                    // 6️⃣ SYNC KHÁCH HÀNG 1 LẦN DUY NHẤT
                    // ==========================================
                    if (newKHs.Count > 0)
                    {
                        SqlCommand syncKH = new SqlCommand(
                            "EXEC smimexdmkh @CheckTrung,@CheckLong,@User_id,@OverWrite,@Ma_dvcs"
                        );
                        syncKH.Parameters.Add("@CheckTrung", SqlDbType.Char, 11).Value = "0";
                        syncKH.Parameters.Add("@CheckLong", SqlDbType.Char, 11).Value = "0";
                        syncKH.Parameters.Add("@User_id", SqlDbType.Char, 11).Value = "1";
                        syncKH.Parameters.Add("@OverWrite", SqlDbType.Char, 11).Value = "0";
                        syncKH.Parameters.Add("@Ma_dvcs", SqlDbType.Char, 11).Value = "CTY";

                        StartupBase.SasObj.ExcuteNonQuery(syncKH);
                    }

                    // ==========================================
                    // 7️⃣ GỌI TẠO PHIẾU
                    // ==========================================
                    SqlCommand sqlcmd99 = new SqlCommand(
                        "EXEC [dbo].[TCPhieuThuCreate] @ngay1, @ngay2, @ma_dvcs, @user_id, @user_name"
                    );

                    sqlcmd99.Parameters.Add("@ngay1", SqlDbType.VarChar).Value = ngay_ct1.ToString("yyyyMMdd");
                    sqlcmd99.Parameters.Add("@ngay2", SqlDbType.VarChar).Value = ngay_ct2.ToString("yyyyMMdd");
                    sqlcmd99.Parameters.Add("@ma_dvcs", SqlDbType.VarChar).Value = StartupBase.SasObj.M_ma_dvcs;
                    sqlcmd99.Parameters.Add("@user_id", SqlDbType.Int).Value = StartUp.m_user_id;
                    sqlcmd99.Parameters.Add("@user_name", SqlDbType.VarChar).Value = StartUp.m_user_name;

                    DataSet ds = StartupBase.SasObj.ExcuteReader(sqlcmd99);

                    SqlCommand sqlcmd98 = new SqlCommand( "EXEC [dbo].[TCPostPending] @ngay1, @ngay2");

                    sqlcmd98.Parameters.Add("@ngay1", SqlDbType.VarChar).Value = ngay_ct1.ToString("yyyyMMdd");
                    sqlcmd98.Parameters.Add("@ngay2", SqlDbType.VarChar).Value = ngay_ct2.ToString("yyyyMMdd");

                    StartupBase.SasObj.ExcuteNonQuery(sqlcmd98);
                    if (ds != null && ds.Tables.Count > 0)
                    {
                        var tb = ds.Tables[ds.Tables.Count - 1];

                        if (tb.Rows.Count > 0 && tb.Rows[0]["YN"].ToString().Trim() == "1")
                            MessageBox.Show($"Tạo phiếu thành công: {countPT} phiếu");
                        else
                            MessageBox.Show($"Lỗi tạo phiếu");
                    }
                    else
                    {
                        MessageBox.Show("Lỗi SQL khi tạo phiếu");
                    }

                    MessageBox.Show($"Import hoàn tất!\nSố phiếu: {countPT}\nKH mới: {countKH1}");
                }
                else if (type.Trim() == "2")
                {
                    sqlTableFieldList = sqlTableFieldListDT;
                    newDataTable = newDataTableDT;
                    str = GETDAT_QLTN(url_doanh_thu);

                    // đo tổng thời gian cho vui, không bắt buộc
                    Stopwatch swTotal = Stopwatch.StartNew();

                    DoanhThus doanhthus = null;
                    try
                    {
                        doanhthus = JsonConvert.DeserializeObject<DoanhThus>(str);
                    }
                    catch (Exception ex)
                    {
                        Console.WriteLine("Lỗi deserialize DoanhThus: " + ex.Message);
                        MessageBox.Show("Lỗi đọc dữ liệu doanh thu từ API!");
                        return;
                    }

                    if (doanhthus != null && doanhthus.result && doanhthus.data != null)
                    {
                        // cache những mã KH đã xử lý (đã có/đã insert)
                        HashSet<string> handledCustomers = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

                        int i = 0;
                        int id = 0;

                        foreach (var item in doanhthus.data)
                        {
                            string ma_kh = item.MaKhachHang?.Trim() ?? string.Empty;
                            string ma_tiec = item.MaTiec?.Trim() ?? string.Empty;

                            // =============================
                            // 1️⃣ CHECK / IMPORT KHÁCH HÀNG (có cache)
                            // =============================
                            if (!string.IsNullOrEmpty(ma_kh) && !handledCustomers.Contains(ma_kh))
                            {
                                // bước 1: check trong DB
                                SqlCommand cmdCheck = new SqlCommand("SELECT COUNT(*) FROM dmkhimex WHERE ma_kh = @ma_kh");
                                cmdCheck.Parameters.AddWithValue("@ma_kh", ma_kh);

                                int exists = ParseInt(StartupBase.SasObj.ExcuteScalar(cmdCheck), 0);

                                if (exists == 0)
                                {
                                    // chưa có → gọi API lấy thông tin KH
                                    string jsonKH = GETDAT_DMKH(ma_kh, true);
                                    if (!string.IsNullOrEmpty(jsonKH))
                                    {
                                        DmKhs khs = null;
                                        try
                                        {
                                            khs = JsonConvert.DeserializeObject<DmKhs>(jsonKH);
                                        }
                                        catch (Exception ex)
                                        {
                                            Console.WriteLine("Lỗi deserialize DmKhs (KH " + ma_kh + "): " + ex.Message);
                                        }

                                        if (khs != null && khs.result && khs.data != null && khs.data.Count > 0)
                                        {
                                            var kh = khs.data[0];

                                            DataRow rowKH = StartUp.TableKH.NewRow();
                                            rowKH["ma_kh"] = kh.MaKhachHang?.Trim() ?? "";
                                            rowKH["ten_kh"] = kh.TenKH?.Trim() ?? "";
                                            rowKH["ma_so_thue"] = kh.MaSoThueKH?.Trim() ?? "";
                                            rowKH["dia_chi"] = kh.DiaChiKH?.Trim() ?? "";
                                            rowKH["dien_thoai"] = kh.DienThoaiKH?.Trim() ?? "";
                                            rowKH["e_mail"] = kh.EmailKH?.Trim() ?? "";
                                            rowKH["fax"] = kh.FaxKH?.Trim() ?? "";
                                            rowKH["ong_ba"] = kh.DaiDienKH?.Trim() ?? "";
                                            rowKH["ten_bp"] = kh.ChucVuDaiDienKH?.Trim() ?? "";
                                            rowKH["ma_td1"] = kh.NhomKH?.Trim() ?? "";
                                            rowKH["ma_td2"] = kh.MaTiec?.Trim() ?? "";
                                            rowKH["ma_td3"] = kh.MaLoaiTiec?.Trim() ?? "";
                                            rowKH["date"] = DateTime.Now;

                                            // insert KH
                                            ListFunc.inserRowInDataBase("dmkhimex", rowKH, StartupBase.SasObj);
                                            countKH++;
                                        }
                                    }
                                }

                                // Sau khi xử lý xong (kể cả exists = 1 từ DB) → sync dmkh
                                SqlCommand sqlcmd = new SqlCommand("EXEC [smimexdmkh] @CheckTrung,@CheckLong,@User_id,@OverWrite,@Ma_dvcs");
                                sqlcmd.Parameters.Add("@CheckTrung", SqlDbType.Char, 11).Value = "0";
                                sqlcmd.Parameters.Add("@CheckLong", SqlDbType.Char, 11).Value = "0";
                                sqlcmd.Parameters.Add("@User_id", SqlDbType.Char, 11).Value = StartUp.m_user_id;
                                sqlcmd.Parameters.Add("@OverWrite", SqlDbType.Char, 11).Value = "0";
                                sqlcmd.Parameters.Add("@Ma_dvcs", SqlDbType.Char, 11).Value = StartupBase.SasObj.M_ma_dvcs;

                                StartupBase.SasObj.ExcuteNonQuery(sqlcmd);

                                // nhớ đánh dấu nếu đã xử lý mã này rồi
                                handledCustomers.Add(ma_kh);
                            }

                            // =============================
                            // 2️⃣ GROUPING PHIẾU HẠCH TOÁN THEO ID
                            // =============================
                            string currentId = item.ID.ToString();

                            if (currentId == id.ToString())
                            {
                                i++;    // dòng chi tiết tiếp theo
                            }
                            else
                            {
                                countDT++;
                                i = 1;
                                id = item.ID;
                            }

                            // =============================
                            // 3️⃣ DỮ LIỆU PHIẾU HẠCH TOÁN
                            // =============================
                            DataRow row = StartUp.TableDT.NewRow();

                            row["stt_rec"] = currentId;
                            row["ma_kh"] = ma_kh;
                            row["ma_ct"] = "HD1";
                            row["ma_dvcs"] = "CTY";
                            row["so_ct"] = item.SoPKT?.Trim() ?? "";

                            if (item.NgayCT.HasValue)
                                row["ngay_ct"] = item.NgayCT.Value;
                            else
                                row["ngay_ct"] = DateTime.Now;

                            row["dien_giai"] = item.LyDo?.Trim() ?? "";

                            // các tổng t_tien, t_thue master bạn đang comment, để nguyên:
                            // row["t_tien2"]   = Parsedecimal(item.TienTruocThue, 0);
                            // row["t_tien_nt2"]= Parsedecimal(item.TienTruocThue, 0);
                            // row["t_thue"]    = Parsedecimal(item.TienThue, 0);
                            // row["t_thue_nt"] = Parsedecimal(item.TienThue, 0);
                            // row["t_tt_nt"]   = Parsedecimal(item.SoTien, 0);
                            // row["t_tt"]      = Parsedecimal(item.SoTien, 0);

                            row["tk_dt"] = item.TKCo?.Trim() ?? "";
                            row["ma_nx"] = item.TKNo?.Trim() ?? "";

                            row["tien_nt2"] = Parsedecimal(item.TienTruocThueCT, 0);
                            row["tien2"] = Parsedecimal(item.TienTruocThueCT, 0);

                            // ban đầu bạn set thue = TienTruocThueCT, chỗ này mình sửa lại cho đúng CT:
                            row["thue_nt"] = Parsedecimal(item.TienThueCT, 0);
                            row["thue"] = Parsedecimal(item.TienThueCT, 0);

                            row["dien_giai"] = item.GhiChuCT?.Trim() ?? "";
                            row["ma_td_i"] = item.MaTiec?.Trim() ?? "";
                            row["ma_td2_i"] = item.MaLoaiTiec?.Trim() ?? "";
                            row["ma_vt"] = "";

                            decimal ptThue = item.PTThueCT.HasValue ? item.PTThueCT.Value * 100 : 0;
                            row["thue_suati"] = ptThue;
                            row["thue_suat"] = ptThue;

                            row["loai_ct"] = "";
                            row["date"] = DateTime.Now;
                            row["user_id"] = "1";


                            StartUp.TableDT.Rows.Add(row);
                            // insert từng dòng chi tiết như cũ
                            ListFunc.inserRowInDataBase("ImexHD1", row, StartupBase.SasObj);
                        }

                        // =============================
                        // 4️⃣ Chạy store xử lý chứng từ sau khi import
                        // =============================
                        SqlCommand sqlcmd2 = new SqlCommand("EXEC [SmImexHD1_TC] @User_id,@Ma_qs,@Ma_dvcs,@Xu_ly");
                        sqlcmd2.Parameters.Add("@User_id", SqlDbType.Char, 11).Value = StartUp.m_user_id;
                        sqlcmd2.Parameters.Add("@Ma_qs", SqlDbType.Char, 11).Value = "DVBDV04";
                        sqlcmd2.Parameters.Add("@Ma_dvcs", SqlDbType.Char, 11).Value = StartupBase.SasObj.M_ma_dvcs;
                        sqlcmd2.Parameters.Add("@Xu_ly", SqlDbType.Char, 11).Value = "1";

                        StartupBase.SasObj.ExcuteNonQuery(sqlcmd2);

                        swTotal.Stop();
                        Console.WriteLine("TOTAL import time (type=2): " + swTotal.ElapsedMilliseconds + " ms");

                        MessageBox.Show("🔥 Import phiếu hạch toán\n🧾 Thêm mới khách hàng!");
                    }
                }

                //else if (type.Trim() == "2")
                //{
                //    sqlTableFieldList = sqlTableFieldListDT;
                //    newDataTable = newDataTableDT;
                //    str = GETDAT_QLTN(url_doanh_thu);

                //    DoanhThus doanhthus = JsonConvert.DeserializeObject<DoanhThus>(str);

                //    if (doanhthus != null && doanhthus.result && doanhthus.data != null)
                //    {
                //        int i = 0;
                //        int id = 0;

                //        foreach (var item in doanhthus.data)
                //        {
                //            string ma_kh = item.MaKhachHang?.Trim() ?? "";
                //            string ma_tiec = item.MaTiec?.Trim() ?? "";

                //            // =============================
                //            // 1️⃣ CHECK KHÁCH HÀNG
                //            // =============================
                //            if (!string.IsNullOrEmpty(ma_kh))
                //            {
                //                SqlCommand cmdCheck = new SqlCommand("SELECT COUNT(*) FROM dmkhimex WHERE ma_kh = @ma_kh");
                //                cmdCheck.Parameters.AddWithValue("@ma_kh", ma_kh);
                //                int exists = ParseInt(StartupBase.SasObj.ExcuteScalar(cmdCheck), 0);

                //                if (exists == 0)
                //                {
                //                    string jsonKH = GETDAT_DMKH(ma_kh, true);
                //                    if (!string.IsNullOrEmpty(jsonKH))
                //                    {
                //                        DmKhs khs = JsonConvert.DeserializeObject<DmKhs>(jsonKH);
                //                        if (khs != null && khs.result && khs.data.Count > 0)
                //                        {
                //                            var kh = khs.data[0];

                //                            DataRow rowKH = StartUp.TableKH.NewRow();
                //                            rowKH["ma_kh"] = kh.MaKhachHang?.Trim() ?? "";
                //                            rowKH["ten_kh"] = kh.TenKH?.Trim() ?? "";
                //                            rowKH["ma_so_thue"] = kh.MaSoThueKH?.Trim() ?? "";
                //                            rowKH["dia_chi"] = kh.DiaChiKH?.Trim() ?? "";
                //                            rowKH["dien_thoai"] = kh.DienThoaiKH?.Trim() ?? "";
                //                            rowKH["e_mail"] = kh.EmailKH?.Trim() ?? "";
                //                            rowKH["fax"] = kh.FaxKH?.Trim() ?? "";
                //                            rowKH["ong_ba"] = kh.DaiDienKH?.Trim() ?? "";
                //                            rowKH["ten_bp"] = kh.ChucVuDaiDienKH?.Trim() ?? "";
                //                            rowKH["ma_td1"] = kh.NhomKH?.Trim() ?? "";
                //                            rowKH["ma_td2"] = kh.MaTiec?.Trim() ?? "";
                //                            rowKH["ma_td3"] = kh.MaLoaiTiec?.Trim() ?? "";
                //                            rowKH["date"] = DateTime.Now;

                //                            ListFunc.inserRowInDataBase("dmkhimex", rowKH, StartupBase.SasObj);
                //                            countKH++;
                //                        }

                //                    }
                //                }
                //                SqlCommand sqlcmd = new SqlCommand("EXEC [smimexdmkh] @CheckTrung,@CheckLong,@User_id,@OverWrite,@Ma_dvcs");
                //                sqlcmd.Parameters.Add("@CheckTrung", SqlDbType.Char, 11).Value = (object)"0";
                //                sqlcmd.Parameters.Add("@CheckLong", SqlDbType.Char, 11).Value = (object)"0";
                //                sqlcmd.Parameters.Add("@User_id", SqlDbType.Char, 11).Value = (object)StartUp.m_user_id;
                //                sqlcmd.Parameters.Add("@OverWrite", SqlDbType.Char, 11).Value = (object)"0";
                //                sqlcmd.Parameters.Add("@Ma_dvcs", SqlDbType.Char, 11).Value = (object)StartupBase.SasObj.M_ma_dvcs;
                //                StartupBase.SasObj.ExcuteNonQuery(sqlcmd);

                //            }

                //            // =============================
                //            // 2️⃣ GROUPING PHIẾU HẠCH TOÁN THEO ID
                //            // =============================
                //            string currentId = item.ID.ToString();

                //            if (currentId == id.ToString())
                //            {
                //                i++;    // dòng chi tiết tiếp theo
                //            }
                //            else
                //            {
                //                countDT++;
                //                i = 1;
                //                id = item.ID;
                //            }

                //            // =============================
                //            // 3️⃣ DỮ LIỆU PHIẾU HẠCH TOÁN
                //            // =============================
                //            DataRow row = StartUp.TableDT.NewRow();

                //            // stt_rec = ID phiếu hạch toán
                //            row["stt_rec"] = currentId;
                //            row["ma_kh"] = ma_kh;
                //            row["ma_ct"] = "HD1";
                //            row["ma_dvcs"] = "CTY";
                //            row["so_ct"] = item.SoPKT?.Trim() ?? "";
                //            if (item.NgayCT.HasValue)
                //                row["ngay_ct"] = item.NgayCT.Value;
                //            else
                //                row["ngay_ct"] = DateTime.Now;
                //            row["dien_giai"] = item.LyDo?.Trim() ?? "";
                //         //   row["t_tien2"] = Parsedecimal(item.TienTruocThue, 0);
                //         //   row["t_tien_nt2"] = Parsedecimal(item.TienTruocThue, 0);
                //         //   row["t_thue"] = Parsedecimal(item.TienThue, 0);
                //         //   row["t_thue_nt"] = Parsedecimal(item.TienThue, 0);
                //        //    row["t_tt_nt"] = Parsedecimal(item.SoTien, 0);
                //        //    row["t_tt"] = Parsedecimal(item.SoTien, 0);
                //            row["tk_dt"] = item.TKCo?.Trim() ?? "";
                //            row["ma_nx"] = item.TKNo?.Trim() ?? "";
                //            row["tien_nt2"] = Parsedecimal(item.TienTruocThueCT, 0);
                //            row["tien2"] = Parsedecimal(item.TienTruocThueCT, 0);
                //            row["thue_nt"] = Parsedecimal(item.TienTruocThueCT, 0);
                //            row["thue"] = Parsedecimal(item.TienTruocThueCT, 0);
                //            row["dien_giai"] = item.GhiChuCT?.Trim() ?? "";
                //            row["ma_td_i"] = item.MaTiec?.Trim() ?? "";
                //            row["ma_td2_i"] = item.MaLoaiTiec?.Trim() ?? "";
                //            row["ma_vt"] = "";
                //            row["thue_suati"] = item.PTThueCT * 100 ?? 0;
                //            row["thue_suat"] = item.PTThueCT * 100 ?? 0;
                //            row["thue_nt"] = Parsedecimal(item.TienThueCT, 0);
                //            row["thue"] = Parsedecimal(item.TienThueCT, 0);
                //            row["loai_ct"] = "";
                //            row["date"] = DateTime.Now;
                //            row["user_id"] = "1";

                //            ListFunc.inserRowInDataBase("ImexHD1", row, StartupBase.SasObj);
                //        }
                //        SqlCommand sqlcmd2 = new SqlCommand("EXEC [SmImexHD1_TC] @User_id,@Ma_qs,@Ma_dvcs,@Xu_ly");
                //        sqlcmd2.Parameters.Add("@User_id", SqlDbType.Char, 11).Value = (object)(object)StartUp.m_user_id;
                //        sqlcmd2.Parameters.Add("@Ma_qs", SqlDbType.Char, 11).Value = (object)"DVBDV04";
                //        sqlcmd2.Parameters.Add("@Ma_dvcs", SqlDbType.Char, 11).Value = (object)StartupBase.SasObj.M_ma_dvcs;
                //        sqlcmd2.Parameters.Add("@Xu_ly", SqlDbType.Char, 11).Value = (object)"1";
                //        StartupBase.SasObj.ExcuteNonQuery(sqlcmd2);

                //        MessageBox.Show($"🔥 Import phiếu hạch toán\n🧾 Thêm mới khách hàng!");
                //    }
                //}


            }
            catch (Exception ex)
            {
                ErrorLog.CatchMessage(ex);
                int num = (int)MessageBox.Show("Thực hiện lỗi");
            }

        }
        public static DataTable GetRow(string sqlTableName)
        {
            DataTable dataTable = (DataTable)null;
            SqlCommand sqlcmd = new SqlCommand();
            try
            {
                string str = "select * from " + sqlTableName + " where 1=0";
                sqlcmd.CommandText = str;
                dataTable = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0];
            }
            catch (SqlException ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            return dataTable;
        }
        public static DataTable GetRow(string sqlTableName, string sqlwhere)
        {
            DataTable dataTable = (DataTable)null;
            SqlCommand sqlcmd = new SqlCommand();
            try
            {
                string str = "select * from " + sqlTableName + " where " + sqlwhere;
                sqlcmd.CommandText = str;
                dataTable = StartupBase.SasObj.ExcuteReader(sqlcmd).Tables[0];
            }
            catch (SqlException ex)
            {
                ErrorLog.CatchMessage(ex);
            }
            return dataTable;
        }

        private static string GETDAT_QLTN(string url)
        {
            try
            {
                string postData = "{\"TuNgay\":\"" + StartUp.ngay1.ToString("dd/MM/yyyy").Replace("-", "/") + "\",\"DenNgay\":\"" + StartUp.ngay2.ToString("dd/MM/yyyy").Replace("-", "/") + "\"}";

                byte[] data = Encoding.UTF8.GetBytes(postData);

                HttpWebRequest myHttpWebRequest = (HttpWebRequest)WebRequest.Create(url);
                myHttpWebRequest.Method = "POST";
                myHttpWebRequest.ContentType = @"application/json; charset=utf-8"; //"application/json"; 
                myHttpWebRequest.Accept = "text";
                myHttpWebRequest.ContentLength = data.Length;
                Stream stream = myHttpWebRequest.GetRequestStream();
                stream.Write(data, 0, data.Length);
                stream.Close();
                StreamReader sr = new StreamReader(myHttpWebRequest.GetResponse().GetResponseStream());
                string Result = sr.ReadToEnd();

                return Result;
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
                return "";
            }

        }
        private static string GETDAT_DMKH(string key, bool isMaKhachHang)
        {
            try
            {
                string url = $"{url_dmkh}?Key={Uri.EscapeDataString(key)}&IsMaKhachHang={isMaKhachHang.ToString().ToLower()}";

                HttpWebRequest request = (HttpWebRequest)WebRequest.Create(url);
                request.Method = "GET";
                request.Accept = "application/json";
                request.Timeout = 30000;

                using (HttpWebResponse response = (HttpWebResponse)request.GetResponse())
                using (StreamReader reader = new StreamReader(response.GetResponseStream()))
                {
                    return reader.ReadToEnd();
                }
            }
            catch (WebException ex)
            {
                string resp = "";
                if (ex.Response != null)
                {
                    using (var reader = new StreamReader(ex.Response.GetResponseStream()))
                        resp = reader.ReadToEnd();
                }
                MessageBox.Show($"❌ Lỗi API DMKH ({key}): {ex.Message}\n\nChi tiết: {resp}");
                return "";
            }
            catch (Exception ex)
            {
                MessageBox.Show($"❌ Lỗi khi gọi API DMKH ({key}): {ex.Message}");
                return "";
            }
        }

        private static Decimal Parsedecimal(object obj, Decimal defaultvalue)
        {
            Decimal result = defaultvalue;
            Decimal.TryParse(obj != null ? obj.ToString() : defaultvalue.ToString(), out result);
            return result;
        }
        private static int ParseInt(object obj, int defaultvalue)
        {
            int result = defaultvalue;
            int.TryParse(obj != null ? obj.ToString() : defaultvalue.ToString(), out result);
            return result;
        }
    }
}
