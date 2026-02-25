using SasControls;
using System.Windows;
using System.Windows.Input;

namespace SmUserMinvoice
{
    public class CustomMaskedTextBox : MaskedTextBox
    {
        protected override void OnPreviewKeyDown(KeyEventArgs e)
        {
            if (Keyboard.Modifiers == ModifierKeys.None)
            {
                switch (e.Key)
                {
                    case Key.Back:
                    case Key.Delete:
                        e.Handled = true;
                        return;
                    case Key.Space:
                        if (this.IsReadOnly)
                        {
                            e.Handled = true;
                            return;
                        }
                        break;
                }
            }
            base.OnPreviewKeyDown(e);
        }

        protected override void OnPreviewKeyUp(KeyEventArgs e)
        {
            if (Keyboard.Modifiers == ModifierKeys.None && e.Key == Key.Escape)
                ((Window)StartUp.GetParent((DependencyObject)this))?.Close();
            base.OnPreviewKeyUp(e);
        }
    }
}
