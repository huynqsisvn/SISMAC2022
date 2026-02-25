using Infragistics.Windows.DataPresenter;
using SasControls;
using SasErrorLib;
using SasFormBrowes;
using System;
using System.Linq;
using System.Collections;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Threading;

namespace COSXLT.CODMNVL
{
  public class StartUp : StartupBase
  {
    public static DataSet DataSourceReport = new DataSet();
    private static SqlCommand cmd = new SqlCommand();
    public static bool isNew = true;
    public static int M_ROUND = 0;
    private static DataRow CommandInfo;
    private static SasFormBrowes.FormBrowse2 oBrowse;
    public static DateTime M_ngay_ct0;
    public static codmnvlLoc _frmLoc;
    public static string sMapx;
    public static string sMasp;

    public override void Run()
    {
      StartupBase.Namespace = "COSXLT.CODMNVL";
      try
      {
        StartUp.M_ngay_ct0 = Convert.ToDateTime(StartupBase.SasObj.GetSysvar("M_NGAY_KY1"));
        StartUp.CommandInfo = SysFunc.GetCommandInfo(StartupBase.SasObj, StartupBase.Menu_Id);
        if (StartUp.CommandInfo == null)
          return;
        StartUp._frmLoc = new codmnvlLoc();
        StartUp._frmLoc.Title = SysFunc.Cat_Dau(StartUp.CommandInfo[StartupBase.M_LAN.Equals("V") ? "bar" : "bar2"].ToString());
        StartUp._frmLoc.ShowDialog();
      }
      catch (Exception ex)
      {
        ErrorLog.CatchMessage(ex);
      }
    }

    public static void CallGridVouchers(bool isFirstLoad, string mapx, string masp)
    {
      try
      {
        StartUp.sMapx = mapx;
        StartUp.sMasp = masp;
        if (isFirstLoad)
        {
          StartUp.CommandInfo["store_proc"].ToString().Split('|');
          StartUp.cmd = new SqlCommand(StartUp.CommandInfo["store_proc"].ToString());
          StartUp.cmd.CommandType = CommandType.StoredProcedure;
          StartUp.cmd.Parameters.Add("@Mapx", SqlDbType.VarChar).Value = (object) mapx.Trim();
          StartUp.cmd.Parameters.Add("@Masp", SqlDbType.VarChar).Value = (object) masp.Trim();
          DataTable table1 = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[0].Copy();
          DataTable table2 = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[1].Copy();
          table1.TableName = "tbMain";
          table2.TableName = "tbDetail";
          StartUp.DataSourceReport.Tables.Add(table1);
          StartUp.DataSourceReport.Tables.Add(table2);
          DataRelation relation = new DataRelation("tag_Relation", table1.Columns["tag"], table2.Columns["tag"], false);
          StartUp.DataSourceReport.Relations.Add(relation);
          string[] strArray = StartUp.CommandInfo[StartupBase.M_LAN.Equals("V") ? "VBrowse1" : "EBrowse1"].ToString().Trim().Split('|');
          string strBrowse = strArray[0];
          string strBrowseCt = strArray[1];
          StartUp.oBrowse = new SasFormBrowes.FormBrowse2(StartupBase.SasObj, table1.DefaultView, table2.DefaultView, strBrowse, strBrowseCt, "tag");
          StartUp.oBrowse.Esc += new SasFormBrowes.FormBrowse2.GridKeyUp_Esc(StartUp.oBrowse_Esc);
          StartUp.oBrowse.CTRL_R += new SasFormBrowes.FormBrowse2.GridKeyUp_CTRL_R(StartUp.oBrowse_CTRL_R);
          StartUp.oBrowse.F2 += new SasFormBrowes.FormBrowse2.GridKeyUp_F2(StartUp.oBrowse_F2);
          StartUp.oBrowse.F3 += new SasFormBrowes.FormBrowse2.GridKeyUp_F3(StartUp.oBrowse_F3);
          StartUp.oBrowse.F4 += new SasFormBrowes.FormBrowse2.GridKeyUp_F4(StartUp.oBrowse_F4);
          StartUp.oBrowse.F8 += new SasFormBrowes.FormBrowse2.GridKeyUp_F8(StartUp.oBrowse_F8);
          StartUp.oBrowse.frmBrw.oBrowseCt.PreviewKeyDown += new KeyEventHandler(StartUp.oBrowseCt_PreviewKeyDown);
          StartUp.oBrowse.frmBrw.oBrowse.FieldSettings.AllowEdit = new bool?(false);
          StartUp.oBrowse.frmBrw.Title = SysFunc.Cat_Dau(StartUp.CommandInfo[StartupBase.M_LAN.Equals("V") ? "bar" : "bar2"].ToString());
          (StartUp.oBrowse.frmBrw.ToolBar.FindName("btnRefresh") as Button).Visibility = Visibility.Collapsed;
          (StartUp.oBrowse.frmBrw.ToolBar.FindName("btnEdit") as Button).Visibility = Visibility.Collapsed;
          (StartUp.oBrowse.frmBrw.ToolBar.FindName("btnDetail") as Button).Visibility = Visibility.Collapsed;
          (StartUp.oBrowse.frmBrw.ToolBar.FindName("btnExport") as Button).Visibility = Visibility.Collapsed;
          (StartUp.oBrowse.frmBrw.ToolBar.FindName("btnPrint") as Button).Visibility = Visibility.Collapsed;
          (StartUp.oBrowse.frmBrw.ToolBar.FindName("btnOption") as Button).Visibility = Visibility.Collapsed;
          ToolBarButton toolBarButton1 = new ToolBarButton();
          toolBarButton1.Text = "Mới";
          toolBarButton1.Name = "btnMoi";
          toolBarButton1.ToolTip = (object) "F4";
          toolBarButton1.ImagePath = "Images\\AddNew.png";
          toolBarButton1.BorderBrush = (Brush) null;
          toolBarButton1.Click += new RoutedEventHandler(StartUp.btnMoi_Click);
          ToolBarButton toolBarButton2 = new ToolBarButton();
          toolBarButton2.Text = "Copy";
          toolBarButton2.Name = "btnCopy";
          toolBarButton2.ToolTip = (object) "Ctrl+F4";
          toolBarButton2.ImagePath = "Images\\Copy.png";
          toolBarButton2.BorderBrush = (Brush) null;
          toolBarButton2.Click += new RoutedEventHandler(StartUp.btnCopy_Click);
          ToolBarButton toolBarButton3 = new ToolBarButton();
          toolBarButton3.Text = "Sửa";
          toolBarButton3.Name = "btnSua";
          toolBarButton3.ToolTip = (object) "F3";
          toolBarButton3.ImagePath = "Images\\Edit.png";
          toolBarButton3.BorderBrush = (Brush) null;
          toolBarButton3.Click += new RoutedEventHandler(StartUp.btnSua_Click);
          ToolBarButton toolBarButton4 = new ToolBarButton();
          toolBarButton4.Text = "Xem";
          toolBarButton4.Name = "btnXem";
          toolBarButton4.ToolTip = (object) "F2";
          toolBarButton4.ImagePath = "Images\\View.png";
          toolBarButton4.BorderBrush = (Brush) null;
          toolBarButton4.Click += new RoutedEventHandler(StartUp.btnXem_Click);
          ToolBarButton toolBarButton5 = new ToolBarButton();
          toolBarButton5.Text = "Xóa";
          toolBarButton5.Name = "btnXoa";
          toolBarButton5.ToolTip = (object) "F8";
          toolBarButton5.ImagePath = "Images\\Delete.png";
          toolBarButton5.BorderBrush = (Brush) null;
          toolBarButton5.Click += new RoutedEventHandler(StartUp.btnXoa_Click);
          if (StartUp.oBrowse.frmBrw.ToolBar.FindName("tbReport") is ToolBar name)
          {
            name.Items.Add((object) toolBarButton1);
            name.Items.Add((object) toolBarButton2);
            name.Items.Add((object) toolBarButton3);
            name.Items.Add((object) toolBarButton4);
            name.Items.Add((object) toolBarButton5);
          }
        }
        else
        {
          StartUp.DataSourceReport.Relations.Remove("tag_Relation");
          StartUp.DataSourceReport.Tables.Remove("tbMain");
          StartUp.DataSourceReport.Tables.Remove("tbDetail");
          DataTable table1 = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[0].Copy();
          table1.TableName = "tbMain";
          StartUp.oBrowse.frmBrw.oBrowse.DataSource = (IEnumerable) table1.DefaultView;
          StartUp.oBrowse.ObrowseView = table1.DefaultView;
          StartUp.DataSourceReport.Tables.Add(table1);
          DataTable table2 = StartupBase.SasObj.ExcuteReader(StartUp.cmd).Tables[1].Copy();
          table2.TableName = "tbDetail";
          StartUp.oBrowse.frmBrw.oBrowseCt.DataSource = (IEnumerable) table2.DefaultView;
          StartUp.oBrowse.ObrowseViewCt = table2.DefaultView;
          StartUp.DataSourceReport.Tables.Add(table2);
          DataRelation relation = new DataRelation("tag_Relation", table1.Columns["tag"], table2.Columns["tag"], false);
          StartUp.DataSourceReport.Relations.Add(relation);
        }
        if (!isFirstLoad)
          return;
        StartUp.oBrowse.frmBrw.oBrowse.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate) new Action(() => StartUp.oBrowse.frmBrw.oBrowse.Focus()));
        StartUp.oBrowse.frmBrw.LanguageID = "COSXLT.CODMNVL_2";
        StartUp.oBrowse.ShowDialog();
        if (!Process.GetCurrentProcess().ProcessName.Equals("SasProcess"))
          Application.Current.Shutdown();
      }
      catch (Exception ex)
      {
        ErrorLog.CatchMessage(ex);
      }
    }

    private static void oBrowse_F2(object sender, EventArgs e)
    {
      if (StartUp.oBrowse.ActiveRecord == null)
        return;
      StartUp.V_Xem();
    }

    private static void btnCopy_Click(object sender, RoutedEventArgs e)
    {
      if (StartUp.oBrowse.ActiveRecord == null)
        return;
      StartUp.V_Copy();
    }

    private static void btnSua_Click(object sender, RoutedEventArgs e)
    {
      if (StartUp.oBrowse.ActiveRecord == null)
        return;
      StartUp.V_Sua();
    }

    private static void btnXem_Click(object sender, RoutedEventArgs e)
    {
      if (StartUp.oBrowse.ActiveRecord == null)
        return;
      StartUp.V_Xem();
    }

    private static void btnMoi_Click(object sender, RoutedEventArgs e)
    {
      StartUp.V_Moi();
    }

    private static void btnXoa_Click(object sender, RoutedEventArgs e)
    {
      if (StartUp.oBrowse.ActiveRecord == null)
        return;
      StartUp.V_Xoa();
    }

    public static void V_Moi()
    {
      StartUp.isNew = true;
      DataRecord activeRecord1 = StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord as DataRecord;
      DataRecord activeRecord2 = StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord as DataRecord;
      string empty1 = string.Empty;
      string empty2 = string.Empty;
      string empty3 = string.Empty;
      int count = StartUp.DataSourceReport.Tables[0].DefaultView.Count;
      int index = 0;
      FrmCapNhat frmCapNhat = new FrmCapNhat(empty1, empty2, empty3);
      frmCapNhat.Title = StartupBase.M_LAN.Equals("V") ? "Them dinh muc nguyen vat lieu" : "Additional material norm";
      frmCapNhat.FormInEditMode.IsEditMode = true;
      frmCapNhat.ShowDialog();
      index = 0;
      if (count == StartUp.DataSourceReport.Tables[0].DefaultView.Count || StartUp.oBrowse == null || StartUp.DataSourceReport.Tables[0].DefaultView.Count <= 0)
        return;
      for (int index1 = 0; index1 < StartUp.DataSourceReport.Tables[0].DefaultView.Count; ++index1)
      {
        if (frmCapNhat.txtMaPx.Text.Trim().ToString().Equals(StartUp.DataSourceReport.Tables[0].DefaultView[index1]["ma_px"].ToString().Trim()) && frmCapNhat.txtMaSp.Text.Trim().ToString().Equals(StartUp.DataSourceReport.Tables[0].DefaultView[index1]["ma_sp"].ToString().Trim()))
        {
          index = index1;
          break;
        }
      }
      StartUp.oBrowse.frmBrw.oBrowse.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate) new Action(() => StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord = (Record) (StartUp.oBrowse.frmBrw.oBrowse.Records[index] as DataRecord)));
    }

    public static void V_Copy()
    {
      StartUp.isNew = true;
      DataRecord activeRecord1 = StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord as DataRecord;
      DataRecord activeRecord2 = StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord as DataRecord;
      string empty1 = string.Empty;
      string empty2 = string.Empty;
      string empty3 = string.Empty;
      if (activeRecord1 == null || activeRecord1.RecordType != RecordType.DataRecord)
        return;
      int index = 0;
      int count = StartUp.DataSourceReport.Tables[0].DefaultView.Count;
      FrmCapNhat frmCapNhat = new FrmCapNhat(activeRecord1.Cells["ma_px"].Value.ToString() + (object) '_' + activeRecord1.Cells["ma_sp"].Value.ToString(), activeRecord1.Cells["ma_px"].Value.ToString(), activeRecord1.Cells["ma_sp"].Value.ToString());
      frmCapNhat.Title = StartupBase.M_LAN.Equals("V") ? "Them dinh muc nguyen vat lieu" : "Additional material norm";
      frmCapNhat.FormInEditMode.IsEditMode = true;
      frmCapNhat.ShowDialog();
      index = 0;
      if (count == StartUp.DataSourceReport.Tables[0].DefaultView.Count || StartUp.oBrowse == null || StartUp.DataSourceReport.Tables[0].DefaultView.Count <= 0)
        return;
      for (int index1 = 0; index1 < StartUp.DataSourceReport.Tables[0].DefaultView.Count; ++index1)
      {
        if (frmCapNhat.txtMaPx.Text.Trim().ToString().Equals(StartUp.DataSourceReport.Tables[0].DefaultView[index1]["ma_px"].ToString().Trim()) && frmCapNhat.txtMaSp.Text.Trim().ToString().Equals(StartUp.DataSourceReport.Tables[0].DefaultView[index1]["ma_sp"].ToString().Trim()))
        {
          index = index1;
          break;
        }
      }
      StartUp.oBrowse.frmBrw.oBrowse.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate) new Action(() => StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord = (Record) (StartUp.oBrowse.frmBrw.oBrowse.Records[index] as DataRecord)));
    }

    public static void V_Sua()
    {
      StartUp.isNew = false;
      DataRecord activeRecord1 = StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord as DataRecord;
      DataRecord activeRecord2 = StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord as DataRecord;
      string empty1 = string.Empty;
      string empty2 = string.Empty;
      string empty3 = string.Empty;
      if (activeRecord1 == null || activeRecord1.RecordType != RecordType.DataRecord)
        return;
      int index = StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord.Index;
      FrmCapNhat frmCapNhat = new FrmCapNhat(activeRecord1.Cells["ma_px"].Value.ToString() + (object) '_' + activeRecord1.Cells["ma_sp"].Value.ToString(), activeRecord1.Cells["ma_px"].Value.ToString(), activeRecord1.Cells["ma_sp"].Value.ToString());
      frmCapNhat.Title = StartupBase.M_LAN.Equals("V") ? "Sua dinh muc nguyen vat lieu" : "Fix material norm";
      frmCapNhat.FormInEditMode.IsEditMode = true;
      frmCapNhat.ShowDialog();
      index = 0;
      if (StartUp.DataSourceReport.Tables[0].DefaultView.Count > 0)
      {
        for (int index1 = 0; index1 < StartUp.DataSourceReport.Tables[0].DefaultView.Count; ++index1)
        {
          if (frmCapNhat.txtMaPx.Text.Trim().ToString().Equals(StartUp.DataSourceReport.Tables[0].DefaultView[index1]["ma_px"].ToString().Trim()) && frmCapNhat.txtMaSp.Text.Trim().ToString().Equals(StartUp.DataSourceReport.Tables[0].DefaultView[index1]["ma_sp"].ToString().Trim()))
          {
            index = index1;
            break;
          }
        }
        StartUp.oBrowse.frmBrw.oBrowse.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate) new Action(() => StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord = (Record) (StartUp.oBrowse.frmBrw.oBrowse.Records[index] as DataRecord)));
      }
    }

    public static void V_Xem()
    {
      StartUp.isNew = false;
      DataRecord activeRecord1 = StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord as DataRecord;
      DataRecord activeRecord2 = StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord as DataRecord;
      string empty1 = string.Empty;
      string empty2 = string.Empty;
      string empty3 = string.Empty;
      if (activeRecord1 == null || activeRecord1.RecordType != RecordType.DataRecord)
        return;
      int index = StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord.Index;
      FrmCapNhat frmCapNhat = new FrmCapNhat(activeRecord1.Cells["ma_px"].Value.ToString() + (object) '_' + activeRecord1.Cells["ma_sp"].Value.ToString(), activeRecord1.Cells["ma_px"].Value.ToString(), activeRecord1.Cells["ma_sp"].Value.ToString());
      frmCapNhat.Title = StartupBase.M_LAN.Equals("V") ? "Xem dinh muc nguyen vat lieu" : "Fix material norm";
      frmCapNhat.FormInEditMode.IsEditMode = false;
      frmCapNhat.ShowDialog();
    }

    public static void V_Xoa()
    {
      string empty1 = string.Empty;
      string empty2 = string.Empty;
      if (!(StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord is DataRecord activeRecord) || activeRecord.RecordType != RecordType.DataRecord || ExMessageBox.Show(2675, StartupBase.SasObj, "Có chắc chắn xóa không?", "SIS MAC", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) != MessageBoxResult.Yes)
        return;
      string str1 = activeRecord.Cells["ma_px"].Value.ToString();
      string str2 = activeRecord.Cells["ma_sp"].Value.ToString();
      SqlCommand sqlcmd1 = new SqlCommand();
      sqlcmd1.CommandText = "Delete [cosxlt-Dmdmvtct] Where ma_px = @Mapx and ma_sp = @Masp";
      sqlcmd1.Parameters.Add("@Mapx", SqlDbType.VarChar).Value = (object) str1;
      sqlcmd1.Parameters.Add("@Masp", SqlDbType.VarChar).Value = (object) str2;
      StartupBase.SasObj.ExcuteNonQuery(sqlcmd1);
      SqlCommand sqlcmd2 = new SqlCommand();
      sqlcmd2.CommandText = "Delete [cosxlt-Dmdmvt] Where ma_px = @Mapx and ma_sp = @Masp";
      sqlcmd2.Parameters.Add("@Mapx", SqlDbType.VarChar).Value = (object) str1;
      sqlcmd2.Parameters.Add("@Masp", SqlDbType.VarChar).Value = (object) str2;
      StartupBase.SasObj.ExcuteNonQuery(sqlcmd2);
      int visibleIndex = StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord.VisibleIndex;
      StartUp.CallGridVouchers(false, "", "");
      StartUp.oBrowse.frmBrw.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate) new Action(() =>
      {
        if (StartUp.oBrowse.frmBrw.oBrowse.RecordManager.GetFilteredInDataRecords().Count<DataRecord>() > visibleIndex)
        {
          StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord = (Record) StartUp.oBrowse.frmBrw.oBrowse.RecordManager.GetFilteredInDataRecords().ElementAt<DataRecord>(visibleIndex - 1);
        }
        else
        {
          StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord = (Record) StartUp.oBrowse.frmBrw.oBrowse.RecordManager.GetFilteredInDataRecords().LastOrDefault<DataRecord>();
          StartUp.oBrowse.frmBrw.Dispatcher.BeginInvoke(DispatcherPriority.Background, (Delegate) new Action(() =>
          {
            if (StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord == null || StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord.VisibleIndex != -1)
              return;
            StartUp.oBrowse.frmBrw.oBrowse.ActiveRecord = (Record) StartUp.oBrowse.frmBrw.oBrowse.RecordManager.GetFilteredInDataRecords().LastOrDefault<DataRecord>();
          }));
        }
      }));
    }

    private static void oBrowseCt_PreviewKeyDown(object sender, KeyEventArgs e)
    {
      if (e.Key == Key.F2)
        StartUp.V_Xem();
      if (e.Key == Key.F3)
        StartUp.V_Sua();
      else if (e.Key == Key.F4 && Keyboard.Modifiers == ModifierKeys.None)
      {
        StartUp.V_Moi();
      }
      else
      {
        if (e.Key != Key.F8)
          return;
        StartUp.V_Xoa();
      }
    }

    private static void oBrowse_F8(object sender, EventArgs e)
    {
      StartUp.V_Xoa();
    }

    private static void oBrowse_F3(object sender, EventArgs e)
    {
      StartUp.V_Sua();
    }

    private static void oBrowse_F4(object sender, EventArgs e)
    {
      if (Keyboard.Modifiers == ModifierKeys.Control)
      {
        StartUp.V_Copy();
      }
      else
      {
        if (Keyboard.Modifiers != ModifierKeys.None)
          return;
        StartUp.V_Moi();
      }
    }

    public static void oBrowse_Esc(object sender, EventArgs e)
    {
    }

    private static void oBrowse_CTRL_R(object sender, EventArgs e)
    {
      StartUp.CallGridVouchers(false, "", "");
    }
  }
}
