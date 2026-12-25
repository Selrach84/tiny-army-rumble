ROOT=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
import sys
R=ROOT+"/"
sys.path.insert(0,R+"tools")
from bridge import call
src=open(R+"tests/fair.luau").read()
if "Mode: Play" in call("get_studio_state",{}): sys.exit("USER IS PLAYING")
for tog in ("true",):
  for d in sys.argv[1:]:
    for k in ("Normal","Clever"):
      r=call("execute_luau",{"datamodel_type":"Edit","code":src.replace("SKILL",f'"{k}"').replace("COUNT","80").replace("TOGETHER",tog).replace("SETUP","C.Team.Damage="+d)})
      print("boost",d,"|",r.split("| matches")[0],flush=True)
