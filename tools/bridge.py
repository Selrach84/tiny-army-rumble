#!/usr/bin/env python3
"""Keeps one Studio connection open. Start: bridge.py serve   Use: bridge.py TOOL JSON|@file [--out DIR]"""
import sys,os,json,socket,time,threading
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));SOCK="/tmp/tiny-army-studio.sock"
def serve():
    from studio import Studio
    s=Studio(timeout=170);lock=threading.Lock()
    def sid():
        for _ in range(20):
            try:l=json.loads(s.call("list_roblox_studios",{}))["studios"]
            except Exception:l=[]
            if l:return l[0]["id"]
            time.sleep(.5)
        raise RuntimeError("no Studio connected")
    def handle(c):
        try:
            d=b""
            while not d.endswith(b"\n"):
                k=c.recv(65536)
                if not k:break
                d+=k
            q=json.loads(d);a=q["args"]
            with lock:
                if q["tool"]!="list_roblox_studios": a.setdefault("studio_id",sid())
                r=s.call(q["tool"],a,q["out"])
        except Exception as e:r="BRIDGE ERROR %r"%e
        c.sendall(r.encode());c.close()
    if os.path.exists(SOCK):os.unlink(SOCK)
    v=socket.socket(socket.AF_UNIX);v.bind(SOCK);os.chmod(SOCK,0o600);v.listen(8);print("ready",flush=True)
    while True:
        c,_=v.accept();threading.Thread(target=handle,args=(c,),daemon=True).start()
def call(tool,args=None,out=R+"/out"):
    c=socket.socket(socket.AF_UNIX);c.settimeout(180);c.connect(SOCK);c.sendall(json.dumps({"tool":tool,"args":args or {},"out":out}).encode()+b"\n");d=b""
    while True:
        k=c.recv(65536)
        if not k:return d.decode()
        d+=k
if __name__=="__main__":
    if sys.argv[1]=="serve":serve()
    else:
        j=sys.argv[2] if len(sys.argv)>2 else "{}";print(call(sys.argv[1],json.load(open(j[1:])) if j[0]=="@" else json.loads(j)))
