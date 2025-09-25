import wx

def run():
    dlg = wx.FileDialog(None, message="Select a file", wildcard="All files (*.xlsx)|*.xlsx?", style=wx.FD_OPEN | wx.FD_FILE_MUST_EXIST)
    if dlg.ShowModal() == wx.ID_OK:
        path = dlg.GetPath()
        
    dlg.Destroy()