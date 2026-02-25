using System;
using System.Collections.Generic;

public class PhieuThus
{
    public bool result { get; set; }
    public IList<PhieuThu> data { get; set; }
}

public class PhieuThu
{
    public int ID { get; set; }
    public string SoPT { get; set; }
    public DateTime? NgayThu { get; set; }
    public string LyDo { get; set; }
    public decimal? SoTien { get; set; }
    public string NguoiNop { get; set; }

    public string DiaChiNguoiNop { get; set; }

    public string HinhThucTT { get; set; }
    public string TenNH { get; set; }

    public string SoTK { get; set; }

    public decimal? SoTienCT { get; set; }
    public string TKCo { get; set; }
    public string TKNo { get; set; }

    public string KyHieu { get; set; }
    public string TenKH { get; set; }
    public string GhiChuCT { get; set; }
    public string LoaiTiec { get; set; }
    public string TenPL { get; set; }

    public string MaKhachHang { get; set; }
    public string MaTiec { get; set; }
    public string MaLoaiTiec { get; set; }
}
