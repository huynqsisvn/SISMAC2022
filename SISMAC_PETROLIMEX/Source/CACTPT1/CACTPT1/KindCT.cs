using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Windows.Data;

namespace CACTPT1
{
    public class KindCT : IValueConverter
    {
        private string[] listBtPb = new string[3]
        {
      "2",
      "3",
      "9"
        };
        private string[] listGdCt = new string[8]
        {
      "2",
      "3",
      "4",
      "5",
      "6",
      "7",
      "9",
      ""
        };
        private string[] listGdHd = new string[1] { "1" };

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            string str1 = value.ToString();
            string str2 = parameter.ToString();
            return ((IEnumerable<string>)this.listGdCt).Contains<string>(str1) && str2 == "CT" || ((IEnumerable<string>)this.listGdHd).Contains<string>(str1) && str2 == "HD" || ((IEnumerable<string>)this.listBtPb).Contains<string>(str1) && str2 == "PB" ? (object)"Visible" : (object)"Collapsed";
        }

        public object ConvertBack(
          object value,
          Type targetType,
          object parameter,
          CultureInfo culture)
        {
            return (object)null;
        }
    }
}
