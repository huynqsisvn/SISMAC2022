using System.Windows;
using System.Windows.Controls;

namespace TKTCNKD
{
    public class Group3Command : StackPanel
    {
        public Button btnNhan = new Button();
        public Button btnHuy = new Button();
        public Button btnXoa = new Button();

        public event Group3Command.EditHandler OnNhan;

        public event Group3Command.DefaultHandler OnHuy;

        public event Group3Command.XoaHandler OnXoa;

        public Group3Command()
        {
            this.Orientation = Orientation.Horizontal;
            this.btnNhan.Name = nameof(btnNhan);
            this.btnNhan.Width = 92.0;
            this.btnNhan.Height = 25.0;
            this.btnNhan.HorizontalAlignment = HorizontalAlignment.Left;
            this.btnNhan.Margin = new Thickness(0.0, 0.0, 0.0, 0.0);
            this.btnNhan.Content = (object)"_Nhận";
            this.btnNhan.Click += new RoutedEventHandler(this.btnNhan_Click);
            this.Children.Add((UIElement)this.btnNhan);
            this.btnHuy.Name = nameof(btnHuy);
            this.btnHuy.Width = 92.0;
            this.btnHuy.Height = 25.0;
            this.btnHuy.HorizontalAlignment = HorizontalAlignment.Left;
            this.btnHuy.Margin = new Thickness(12.0, 0.0, 0.0, 0.0);
            this.btnHuy.Content = (object)"_Huỷ bỏ";
            this.btnHuy.Click += new RoutedEventHandler(this.btnHuy_Click);
            this.Children.Add((UIElement)this.btnHuy);
            this.btnXoa.Name = nameof(btnXoa);
            this.btnXoa.Width = 92.0;
            this.btnXoa.Height = 25.0;
            this.btnXoa.HorizontalAlignment = HorizontalAlignment.Left;
            this.btnXoa.Margin = new Thickness(12.0, 0.0, 0.0, 0.0);
            this.btnXoa.Content = (object)"_Xoá";
            this.btnXoa.Click += new RoutedEventHandler(this.btnXoa_Click);
            this.Children.Add((UIElement)this.btnXoa);
        }

        private void btnNhan_Click(object sender, RoutedEventArgs e)
        {
            if (this.OnNhan == null)
                return;
            this.OnNhan(sender, e);
        }

        private void btnHuy_Click(object sender, RoutedEventArgs e)
        {
            if (this.OnHuy == null)
                return;
            this.OnHuy(sender, e);
        }

        private void btnXoa_Click(object sender, RoutedEventArgs e)
        {
            if (this.OnXoa == null)
                return;
            this.OnXoa(sender, e);
        }

        public delegate void EditHandler(object sender, RoutedEventArgs e);

        public delegate void DefaultHandler(object sender, RoutedEventArgs e);

        public delegate void XoaHandler(object sender, RoutedEventArgs e);
    }
}
