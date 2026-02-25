using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Windows;
using System.Windows.Media;

namespace Inlo
{
    class SysFuncCus
    {
        public static T FindChild<T>(DependencyObject parent, string name) where T : DependencyObject
        {
            for (int childIndex = 0; childIndex < VisualTreeHelper.GetChildrenCount(parent); ++childIndex)
            {
                DependencyObject child1 = VisualTreeHelper.GetChild(parent, childIndex);
                if ((child1.GetValue(FrameworkElement.NameProperty) as string).ToLower() == name.ToLower())
                    return child1 as T;
                T child2 = SysFuncCus.FindChild<T>(child1, name);
                if ((object)child2 != null)
                    return child2;
            }
            return default(T);
        }
        public static DependencyObject FindChild<T>(DependencyObject parent) where T : UIElement
        {
            if (parent == null)
                return (DependencyObject)null;
            if (parent is T)
                return parent;
            int childrenCount = VisualTreeHelper.GetChildrenCount(parent);
            for (int childIndex = 0; childIndex < childrenCount; ++childIndex)
            {
                DependencyObject child = SysFuncCus.FindChild<T>(VisualTreeHelper.GetChild(parent, childIndex));
                if (child != null)
                    return child;
            }
            return (DependencyObject)null;
        }
        public static T FindParent<T>(DependencyObject obj) where T : DependencyObject
        {
            if (obj == null)
                return default(T);
            if (obj is T)
                return obj as T;
            FrameworkElement frameworkElement = obj as FrameworkElement;
            if (frameworkElement == null)
                return default(T);
            return SysFuncCus.FindParent<T>(frameworkElement.Parent);
        }
    }
}
