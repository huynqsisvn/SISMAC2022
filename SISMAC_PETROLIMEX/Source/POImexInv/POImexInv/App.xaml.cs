using SasControls;
using SasLib;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace POImexInv
{
    /// <summary>
    /// Interaction logic for App.xaml
    /// </summary>
    public partial class App : Application
    {
        private void Application_Startup(object sender, StartupEventArgs e)
        {
            RemotingClient.InitClientRemoteObject(ref StartupBase.SasObj);
            StartUp startUp = new StartUp();
            StartupBase.Menu_Id = ((IEnumerable<string>)e.Args).Count<string>() > 0 ? e.Args[0].ToString() : "35.45.02";
            startUp.Run();
            //Environment.Exit(0);
        }

    }
}
