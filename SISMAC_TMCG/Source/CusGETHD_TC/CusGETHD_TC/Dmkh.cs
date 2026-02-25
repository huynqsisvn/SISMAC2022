using System;
using System.Collections.Generic;

namespace CusGETHD_TC
{
    public class DmKhs
    {
        public bool result { get; set; }
        public IList<DmKh> data { get; set; }
    }

    public class DmKh
    {
        public string NhomKH { get; set; }      
        public string MaKhachHang { get; set; }     
        public string TenKH { get; set; }           
        public string ChucVuDaiDienKH { get; set; }  
        public string DaiDienKH { get; set; }        
        public string MaSoThueKH { get; set; }       
        public string DiaChiKH { get; set; }          
        public string DienThoaiKH { get; set; }       
        public string EmailKH { get; set; }           
        public string FaxKH { get; set; }           
        public string MaTiec { get; set; }           
        public string MaLoaiTiec { get; set; }      
    }
}
