using SasControls;
using SasVoucherLib;
using SasLib;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Diagnostics;

namespace SOCTHDL
{
    /// <summary>
    /// Interaction logic for App.xaml
    /// </summary>
    public partial class App : Application
    {
        private void Application_Startup(object sender, StartupEventArgs e)
        {
            try
            {
                RemotingClient.InitClientRemoteObject(ref StartupBase.SasObj);
                    if(StartupBase.SasObj == null)
                {
                    int num = (int)MessageBox.Show("Can not connect to server. Please login again", "Connection Error", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                    Application.Current.Shutdown();
                }
                else
                {
                    StartUp startUp = new StartUp();
                    StartupBase.Menu_Id = ((IEnumerable<string>)e.Args).Count<string>() > 0 ? e.Args[0].ToString().Trim() : "04.01.09";
                    StartUpTrans.Editing_Stt_Rec = ((IEnumerable<string>)e.Args).Count<string>() > 1 ? e.Args[1].ToString().Trim() : string.Empty;
                    startUp.Run();
                    if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                        return;
                    Application.Current.Shutdown();
                }
            }
            catch
            {

            }
        }
    }
}
