using System;
using System.Collections.Generic;

namespace CusGETHD_TC
{
    public class DoanhThus
    {
        public bool result { get; set; }
        public IList<DoanhThu> data { get; set; }
    }

    public class DoanhThu
    {
        public int ID { get; set; }
        public string SoPKT { get; set; }
        public DateTime? NgayCT { get; set; }
        public string LyDo { get; set; }
        public decimal? TienTruocThue { get; set; }
        public decimal? TienThue { get; set; }
        public decimal? SoTien { get; set; }
        public decimal? TienTruocThueCT { get; set; }
        public decimal? TienThueCT { get; set; }
        public decimal? PTThueCT { get; set; }
        public decimal? SoTienCT { get; set; }
        public string GhiChuCT { get; set; }
        public string MaKhachHang { get; set; }
        public string MaTiec { get; set; }
        public string MaLoaiTiec { get; set; }
        public string TKNo { get; set; }
        public string TKCo { get; set; }
    }
}
