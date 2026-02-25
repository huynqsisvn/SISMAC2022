using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Xml.Serialization;

namespace SmGethdVNPT.Models
{
    public class TTChung
    {
        public string PBan { get; set; } = "";
        public string THDon { get; set; } = "";
        public string KHMSHDon { get; set; } = "";
        public string KHHDon { get; set; } = "";
        public int? SHDon { get; set; } = 0;
        public DateTime? NLap { get; set; }
        public string DVTTe { get; set; } = "";
        public decimal? TGia { get; set; } = 0;
        public string HTTToan { get; set; } = "";
        
        //public TTKhac TTKhac { get; set; }
    }
    public class NBan
    {
        public string Ten { get; set; }
        public string MST { get; set; }
        public string DChi { get; set; }
        public string SDThoai { get; set; }
    }
    public class NMua
    {
        public string Ten { get; set; }
        public string MST { get; set; }
        public string DChi { get; set; }
        public string MKHang { get; set; }
        public string HVTNMHang { get; set; }

        //public TTKhac TTKhac { get; set; }
    }
    public class LTSuat
    {
        public string TSuat { get; set; }
        public decimal? TThue { get; set; }
        public decimal? ThTien { get; set; }
    }
    public class TToan
    {
        public List<LTSuat> THTTLTSuat { get; set; }
        public decimal? TgTCThue { get; set; }
        public decimal? TgTThue { get; set; }
        public decimal? TgTTTBSo { get; set; }
        public string TgTTTBChu { get; set; }
    }
    public class HHDVu
    {
        public int TChat { get; set; }

        public int STT { get; set; }

        public string MHHDVu { get; set; }

        public string THHDVu { get; set; }

        public string DVTinh { get; set; }
        public string SLuong { get; set; }

        public string DGia { get; set; }
        public string TLCKhau { get; set; }

        public string STCKhau { get; set; }

        public string TSuat { get; set; }

        public string ThTien { get; set; }

        public List<TTin> TTKhac { get; set; }
    }

    public class TTin
    {
        public string TTruong { get; set; }

        public string KDLieu { get; set; }

        public string DLieu { get; set; }
    }

    public class HDon
    {
        public DLHDon DLHDon { get; set; }
        public string Fkey { get; set; }
    }

    public class DLHDon
    {
        public TTChung TTChung { get; set; }
        public NDHDon NDHDon { get; set; }
    }
    public class NDHDon
    {
        public NBan NBan { get; set; }
        public NMua NMua { get; set; }

        public List<HHDVu> DSHHDVu { get; set; }
        public TToan TToan { get; set; }
    }
   
    public class TTKhac
    {
        public TTin TTin { get; set; }
    }

    public class Item
    {
        public string index { get; set; }
        public string invToken { get; set; }
        public string fkey { get; set; }
        public string name { get; set; }
        public string publishDate { get; set; }
        public string signStatus { get; set; }
        public string total { get; set; }
        public string amount { get; set; }
        public string pattern { get; set; }
        public string serial { get; set; }
        public string invNum { get; set; }
        public string status { get; set; }
        public string cusname { get; set; }
        public string payment { get; set; }
    }

    public class Data
    {
        public Item Item { get; set; }
    }

}
