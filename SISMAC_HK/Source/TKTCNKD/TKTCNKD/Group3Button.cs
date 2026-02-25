using System.Windows;
using System.Windows.Controls;

namespace TKTCNKD
{
    public class Group3Button : StackPanel
    {
        public Button btnPrint = new Button();
        public Button btnSave = new Button();
        public Button btnView = new Button();
        public Button btnExit = new Button();

        public event Group3Button.EditHandler OnPrint;

        public event Group3Button.SaveHandler OnSave;

        public event Group3Button.ViewHandler OnView;

        public event Group3Button.ExitHandler OnExit;

        public Group3Button()
        {
            this.Orientation = Orientation.Horizontal;
            //this.btnPrint.Name = nameof(btnPrint);
            //this.btnPrint.Width = 92.0;
            //this.btnPrint.Height = 25.0;
            //this.btnPrint.HorizontalAlignment = HorizontalAlignment.Left;
            //this.btnPrint.Margin = new Thickness(0.0, 0.0, 0.0, 0.0);
            //this.btnPrint.Content = (object)"_In";
            //this.btnPrint.Click += new RoutedEventHandler(this.btnPrint_Click);
            //this.Children.Add((UIElement)this.btnPrint);

            this.btnSave.Name = nameof(btnSave);
            this.btnSave.Width = 92.0;
            this.btnSave.Height = 25.0;
            this.btnSave.HorizontalAlignment = HorizontalAlignment.Left;
            this.btnSave.Margin = new Thickness(12.0, 0.0, 0.0, 0.0);
            this.btnSave.Content = (object)"_Lưu";
            this.btnSave.Click += new RoutedEventHandler(this.btnSave_Click);
            this.Children.Add((UIElement)this.btnSave);
            this.btnView.Name = nameof(btnView);
            this.btnView.Width = 92.0;
            this.btnView.Height = 25.0;
            this.btnView.HorizontalAlignment = HorizontalAlignment.Left;
            this.btnView.Margin = new Thickness(12.0, 0.0, 0.0, 0.0);
            this.btnView.Content = (object)"_Xem";
            this.btnView.Click += new RoutedEventHandler(this.btnView_Click);
            this.btnExit.Name = "btnPreview";
            this.btnExit.Width = 92.0;
            this.btnExit.Height = 25.0;
            this.btnExit.HorizontalAlignment = HorizontalAlignment.Left;
            this.btnExit.Margin = new Thickness(12.0, 0.0, 0.0, 0.0);
            this.btnExit.Content = (object)"_Quay ra";
            this.btnExit.Click += new RoutedEventHandler(this.btnExit_Click);
            this.Children.Add((UIElement)this.btnExit);
        }

        private void btnPrint_Click(object sender, RoutedEventArgs e)
        {
            if (this.OnPrint == null)
                return;
            this.OnPrint(sender, e);
        }

        private void btnSave_Click(object sender, RoutedEventArgs e)
        {
            if (this.OnSave == null)
                return;
            this.OnSave(sender, e);
        }

        private void btnView_Click(object sender, RoutedEventArgs e)
        {
            if (this.OnView == null)
                return;
            this.OnView(sender, e);
        }

        private void btnExit_Click(object sender, RoutedEventArgs e)
        {
            if (this.OnExit == null)
                return;
            this.OnExit(sender, e);
        }

        public delegate void EditHandler(object sender, RoutedEventArgs e);

        public delegate void SaveHandler(object sender, RoutedEventArgs e);

        public delegate void ViewHandler(object sender, RoutedEventArgs e);

        public delegate void ExitHandler(object sender, RoutedEventArgs e);
    }
}
