using SasControls;
using SasLib;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Diagnostics;
using System.Linq;
using System.Windows;

namespace Incd1lohsd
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
            }
            catch (Exception ex)
            {
                int i = (int)MessageBox.Show(ex.Message);
            }
            if (StartupBase.SasObj == null)
            {
                int i = (int)MessageBox.Show("Can not connect to server. Please to login again", "Connection error", MessageBoxButton.OK, MessageBoxImage.Asterisk);
                Application.Current.Shutdown();
            }
            else
            {
                StartupBase.Menu_Id = ((IEnumerable<string>)e.Args).Count<string>() > 0 ? e.Args[0].ToString() : "65.03.05";
                StartUp startUp = new StartUp();
                startUp.Run();
                if (Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
                    return;
                Application.Current.Shutdown();
            }
        }
    }
}
