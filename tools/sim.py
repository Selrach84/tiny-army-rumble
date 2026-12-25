import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from bridge import call,R
for a in sys.argv[2:]: print(call("execute_luau",{"datamodel_type":"Edit","code":open(R+"/tests/matches.luau").read().replace("SKILL",f'"{a}"').replace("COUNT",sys.argv[1])}))
