import wx
import argparse
import sys
import os
import traceback

sys.path.insert(0, os.getcwd())

def excepthook(type, value, tb):
    err_msg = "".join(traceback.format_exception(type, value, tb))
    wx.MessageBox(err_msg, "Unhandled Exception", wx.OK | wx.ICON_ERROR)

sys.excepthook = excepthook

parser = argparse.ArgumentParser()
parser.add_argument(
    "-t", "--tool",      # опциональный аргумент
    type=str,
    help="Код утилиты для запуска",
    required=True
)

if __name__ == "__main__":
	app = wx.App(0)
	args = parser.parse_args()
	if args.tool == "filter_db_asksm":
		import tools.filter_db_asksm

		tools.filter_db_asksm.run()
	else:
		raise RuntimeError("Неизвестная утилита %s" % args.tool)
	app.MainLoop()