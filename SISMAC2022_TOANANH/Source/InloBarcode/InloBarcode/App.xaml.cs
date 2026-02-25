using SasControls;
using SasLib;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace InloBarcode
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
                StartUp startUp = new StartUp();
                StartupBase.Menu_Id = ((IEnumerable<string>)e.Args).Count<string>() > 0 ? e.Args[0].ToString() : "08.60.02";
                startUp.Run();
            }
            catch (Exception ex)
            {
                int num = (int)MessageBox.Show(ex.Message);
            }
        }
    }
}
