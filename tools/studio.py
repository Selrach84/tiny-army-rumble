#!/usr/bin/env python3
"""Tiny client for Roblox Studio's built-in MCP server.
studio.py list | studio.py call TOOL JSON|@file.json   (images are saved to --out DIR)"""
import json,subprocess,sys,threading,queue,base64,os,time
BIN="/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP"
class Studio:
    def __init__(s,timeout=90):
        s.t=timeout;s.n=0;s.q=queue.Queue()
        s.p=subprocess.Popen([BIN],stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.DEVNULL,text=True,bufsize=1)
        threading.Thread(target=lambda:[s.q.put(l) for l in s.p.stdout],daemon=True).start()
        s.info=s.rpc("initialize",{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"claude-code","version":"1"}})
        s.send({"jsonrpc":"2.0","method":"notifications/initialized"})
    def send(s,o): s.p.stdin.write(json.dumps(o)+"\n");s.p.stdin.flush()
    def rpc(s,m,p=None):
        s.n+=1;i=s.n;s.send({"jsonrpc":"2.0","id":i,"method":m,"params":p or {}});end=time.time()+s.t
        while time.time()<end:
            try:o=json.loads(s.q.get(timeout=max(.1,end-time.time())))
            except queue.Empty:break
            except ValueError:continue
            if o.get("id")==i and ("result" in o or "error" in o): return o.get("result",o)
        raise TimeoutError(m)
    def call(s,tool,args,out="/tmp"):
        r=s.rpc("tools/call",{"name":tool,"arguments":args});txt=[]
        for c in r.get("content",[]) if "content" in r else [{"type":"text","text":json.dumps(r)}]:
            if c["type"]=="text":txt.append(c["text"])
            elif c.get("data"):
                os.makedirs(out,exist_ok=True);f=os.path.join(out,f"{tool}-{int(time.time()*1000)}."+c.get("mimeType","image/png").split("/")[-1]);open(f,"wb").write(base64.b64decode(c["data"]));txt.append("[saved "+f+"]")
        return "\n".join(txt)
    def close(s): s.p.terminate()
if __name__=="__main__":
    a=sys.argv[1:];out="/tmp"
    if "--out" in a: k=a.index("--out");out=a[k+1];del a[k:k+2]
    s=Studio()
    try:
        if a[0]=="list":
            for t in s.rpc("tools/list")["tools"]:print(t["name"],json.dumps(t["inputSchema"].get("properties",{}))[:700])
        else:
            j=a[2] if len(a)>2 else "{}";print(s.call(a[1],json.load(open(j[1:])) if j[0]=="@" else json.loads(j),out))
    finally:s.close()
