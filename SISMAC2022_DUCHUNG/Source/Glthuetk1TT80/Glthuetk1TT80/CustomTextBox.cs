using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;

namespace Glthuetk1TT80
{
    public class CustomTextBox : TextBox
    {
        public static readonly DependencyProperty InputMaskProperty = DependencyProperty.Register(nameof(InputMask), typeof(string), typeof(CustomTextBox), (PropertyMetadata)new UIPropertyMetadata((object)"", new PropertyChangedCallback(CustomTextBox.OnInputMaskChanged)));
        public static readonly DependencyProperty ValueProperty = DependencyProperty.Register(nameof(Value), typeof(object), typeof(CustomTextBox), (PropertyMetadata)new UIPropertyMetadata((PropertyChangedCallback)null));

        public CustomTextBox()
        {
            this.SetBinding(CustomTextBox.ValueProperty, (BindingBase)new Binding("Text")
            {
                Source = (object)this,
                UpdateSourceTrigger = UpdateSourceTrigger.PropertyChanged,
                Mode = BindingMode.TwoWay
            });
        }

        private char[] ValidChars { get; set; }

        public string InputMask
        {
            get
            {
                return (string)this.GetValue(CustomTextBox.InputMaskProperty);
            }
            set
            {
                this.SetValue(CustomTextBox.InputMaskProperty, (object)value);
            }
        }

        private static void OnInputMaskChanged(
          DependencyObject sender,
          DependencyPropertyChangedEventArgs e)
        {
            (sender as CustomTextBox).ValidChars = e.NewValue.ToString().Trim().ToUpper().ToCharArray();
        }

        protected override void OnPreviewKeyDown(KeyEventArgs e)
        {
            switch (Keyboard.Modifiers)
            {
                case ModifierKeys.None:
                    switch (e.Key)
                    {
                        case Key.Tab:
                        case Key.Return:
                        case Key.Escape:
                        case Key.Left:
                        case Key.Up:
                        case Key.Right:
                        case Key.Down:
                            break;
                        case Key.Space:
                            e.Handled = true;
                            if (this.IsReadOnly)
                                return;
                            if (this.Text.Trim() == "1")
                            {
                                this.Text = "0";
                                break;
                            }
                            this.Text = "1";
                            break;
                        case Key.D0:
                        case Key.NumPad0:
                            e.Handled = true;
                            if (this.IsReadOnly)
                                return;
                            if (((IEnumerable<char>)this.ValidChars).Contains<char>('0'))
                            {
                                this.Text = "0";
                                break;
                            }
                            break;
                        case Key.D1:
                        case Key.NumPad1:
                            e.Handled = true;
                            if (this.IsReadOnly)
                                return;
                            if (((IEnumerable<char>)this.ValidChars).Contains<char>('1'))
                            {
                                this.Text = "1";
                                break;
                            }
                            break;
                        case Key.D2:
                        case Key.NumPad2:
                            e.Handled = true;
                            if (this.IsReadOnly)
                                return;
                            if (((IEnumerable<char>)this.ValidChars).Contains<char>('2'))
                            {
                                this.Text = "2";
                                break;
                            }
                            break;
                        case Key.D3:
                        case Key.NumPad3:
                            e.Handled = true;
                            if (this.IsReadOnly)
                                return;
                            if (((IEnumerable<char>)this.ValidChars).Contains<char>('3'))
                            {
                                this.Text = "3";
                                break;
                            }
                            break;
                        default:
                            e.Handled = true;
                            break;
                    }
                    break;
                case ModifierKeys.Shift:
                    switch (e.Key)
                    {
                        case Key.Tab:
                        case Key.Return:
                        case Key.Escape:
                        case Key.Left:
                        case Key.Up:
                        case Key.Right:
                        case Key.Down:
                            break;
                        default:
                            e.Handled = true;
                            break;
                    }
                    break;
                default:
                    e.Handled = true;
                    break;
            }
            this.SelectionStart = this.Text.Trim().Length;
            this.SelectionLength = 0;
            base.OnPreviewKeyDown(e);
        }

        protected override void OnPreviewTextInput(TextCompositionEventArgs e)
        {
            if (!((IEnumerable<char>)this.ValidChars).Contains<char>(e.Text[0]))
                e.Handled = true;
            else
                base.OnPreviewTextInput(e);
        }

        private string GetNextChar(string currentChar)
        {
            if (currentChar.Trim() == "")
                return this.ValidChars[0].ToString();
            char ch = currentChar.Trim().ToUpper().ToCharArray()[0];
            for (int index = 0; index < this.ValidChars.Length; ++index)
            {
                if ((int)this.ValidChars[index] == (int)ch)
                    return index == this.ValidChars.Length - 1 ? this.ValidChars[0].ToString() : this.ValidChars[index + 1].ToString();
            }
            return currentChar;
        }

        public object Value
        {
            get
            {
                return this.GetValue(CustomTextBox.ValueProperty);
            }
            set
            {
                this.SetValue(CustomTextBox.ValueProperty, value);
            }
        }
    }
}
