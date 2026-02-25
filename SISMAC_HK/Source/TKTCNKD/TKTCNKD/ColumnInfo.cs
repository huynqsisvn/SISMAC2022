using Infragistics.Windows.DataPresenter;
using System;

namespace TKTCNKD
{
    public class ColumnInfo
    {
        public string ColumnName { get; private set; }

        public double Width { get; set; }

        public string ColumnLabel { get; set; }

        public int Index { get; set; }

        public bool E { get; set; }

        public bool N { get; set; }

        public bool N0 { get; set; }

        public bool N1 { get; set; }

        public bool P0 { get; set; }

        public bool P1 { get; set; }

        public bool Q { get; set; }

        public bool R { get; set; }

        public bool AS { get; set; }

        public bool S { get; set; }

        public string S2 { get; set; }

        public string SF { get; set; }

        public bool NE { get; set; }

        public bool FL { get; set; }

        public bool D { get; set; }

        public int F { get; set; }

        public bool IV { get; set; }

        public bool NF { get; set; }

        public bool HL { get; set; }

        public bool HC { get; set; }

        public bool HR { get; set; }

        public bool I0 { get; set; }

        public ColumnInfo()
        {
            this.F = -1;
            this.HR = false;
            this.HC = false;
            this.HL = false;
            this.NF = false;
            this.IV = false;
            this.D = false;
            this.FL = false;
            this.NE = false;
            this.S = false;
            this.E = false;
            this.N = false;
            this.N0 = false;
            this.N1 = false;
            this.P0 = false;
            this.P1 = false;
            this.Q = false;
            this.R = false;
            this.AS = false;
            this.I0 = false;
        }

        public ColumnInfo(string name)
        {
            this.ColumnName = name;
            this.F = -1;
        }

        public ColumnInfo(DataRecord dr)
        {
            this.ColumnName = dr.Cells[nameof(ColumnName)].Value.ToString();
            this.Width = Convert.ToDouble(dr.Cells[nameof(Width)].Value);
            this.ColumnLabel = dr.Cells[nameof(ColumnLabel)].Value.ToString();
            this.E = Convert.ToBoolean(dr.Cells[nameof(E)].Value);
            this.N = Convert.ToBoolean(dr.Cells[nameof(N)].Value);
            this.N0 = Convert.ToBoolean(dr.Cells[nameof(N0)].Value);
            this.N1 = Convert.ToBoolean(dr.Cells[nameof(N1)].Value);
            this.P0 = Convert.ToBoolean(dr.Cells[nameof(P0)].Value);
            this.P1 = Convert.ToBoolean(dr.Cells[nameof(P1)].Value);
            this.Q = Convert.ToBoolean(dr.Cells[nameof(Q)].Value);
            this.R = Convert.ToBoolean(dr.Cells[nameof(R)].Value);
            this.AS = Convert.ToBoolean(dr.Cells[nameof(AS)].Value);
            this.S = Convert.ToBoolean(dr.Cells[nameof(S)].Value);
            this.S2 = dr.Cells[nameof(S2)].Value.ToString();
            this.SF = dr.Cells[nameof(SF)].Value.ToString();
            this.NE = Convert.ToBoolean(dr.Cells[nameof(NE)].Value);
            this.FL = Convert.ToBoolean(dr.Cells[nameof(FL)].Value);
            this.D = Convert.ToBoolean(dr.Cells[nameof(D)].Value);
            this.F = (int)Convert.ToInt16(dr.Cells[nameof(F)].Value);
            this.IV = Convert.ToBoolean(dr.Cells[nameof(IV)].Value);
            this.NF = Convert.ToBoolean(dr.Cells[nameof(NF)].Value);
            this.HR = Convert.ToBoolean(dr.Cells[nameof(HR)].Value);
            this.HC = Convert.ToBoolean(dr.Cells[nameof(HC)].Value);
            this.HL = Convert.ToBoolean(dr.Cells[nameof(HL)].Value);
            this.I0 = Convert.ToBoolean(dr.Cells[nameof(I0)].Value);
        }
    }
}
