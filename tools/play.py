import sys,os,time;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from bridge import call
def lu(c,w="Server"): return call("execute_luau",{"datamodel_type":w,"code":c})
def shot(n): return call("screen_capture",{"datamodel_type":"Client","capture_id":n})
if __name__=="__main__":
    print(call("start_stop_play",{"is_start":True})[:200]);time.sleep(8);print(shot("start"));print(call("get_console_output")[-2500:])
