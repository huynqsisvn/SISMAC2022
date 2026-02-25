using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

namespace CusGETHD
{
    public class PhieuChis
    {
        public bool result { get; set; }
        public IList<PhieuChi> data { get; set; }
    }
    public class PhieuChi
    {
        public string TenKN { get; set; }
        public string TenLoai { get; set; }
        public string SoPC { get; set; }
        public DateTime NgayChi { get; set; }
        public string LyDo { get; set; }
        public decimal SoTien { get; set; }
        public string KyHieu { get; set; }
        public string TenKH { get; set; }
        public string NguoiChi { get; set; }
        public string NguoiNhan { get; set; }
        public string DiaChiNN { get; set; }
        public string HinhThucTT { get; set; }
        public string SoTK { get; set; }
        public string TenNH { get; set; }
        public string MaDMChi { get; set; }
        public string SoTaiKhoan { get; set; }
        public decimal SoTienCT { get; set; }
        public string GhiChuCT { get; set; }
        public string TKCo { get; set; }
        public string TKNo { get; set; }
        public int ID { get; set; }
    }

}
