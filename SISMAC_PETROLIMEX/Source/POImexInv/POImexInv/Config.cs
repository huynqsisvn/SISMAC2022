using SasControls;

namespace POImexInv
{
    internal class Config
    {
        private static string M_HDDV_CHK_ADRR = StartupBase.SasObj.GetOption("M_HDDV_CHK_ADRR").ToString().Trim();

        internal static bool IsChkAdrr
        {
            get
            {
                return Config.M_HDDV_CHK_ADRR != "0";
            }
        }
    }
}
