using SasControls;
using SasLib;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace SOBCDT02
{
    /// <summary>
    /// Interaction logic for App.xaml
    /// </summary>
    public partial class App : Application
    {
        private void Application_Startup(object sender, StartupEventArgs e)
        {
            RemotingClient.InitClientRemoteObject(ref StartupBase.SasObj);
            StartupBase.Menu_Id = ((IEnumerable<string>)e.Args).Count<string>() > 0 ? e.Args[0].ToString() : "04.28.02";
            new StartUp().Run();
        }
    }
}
