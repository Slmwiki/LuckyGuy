# ‡ Security check of nbgw.py: shows what the current gateway does NOT block (replay, forged chk, spoofing, UART control, queue flood).
# Author: Claude (Anthropic AI model), author_type AI; commissioned by A. Lunev. Host only (CPython).
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 A. Lunev
import sys; import os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from nbgw import Gateway, chk_packet, cjson
t=[0]
def clk(): t[0]+=1; return "2026112402%09d"%t[0]
g=Gateway({},clk)
T={"n":1,"title":"t"}; T["chk"]=chk_packet("S01","21.5","room","temp",T)
p="S01(21.5;room;temp+"+cjson(T)+")"
print("orig",g.handle(p,"aa"),"replay",g.handle(p,"aa"))
# tamper and recompute chk without any key
T2={"n":1,"title":"t"}; T2["chk"]=chk_packet("S01","99.9","room","temp",T2)
print("forged",g.handle("S01(99.9;room;temp+"+cjson(T2)+")","bb"))
print("nochk",g.handle('S01(1;2;3+{})',"cc"))
print("spoof other id from other mac",g.handle('S02(1;2;3+{})',"cc"))
g.control('NB-gw(x;y;z+{"chk":"off","max":100000})'); print("cfg",g.cfg["chk"],g.cfg["max"])
g2=Gateway({},clk)
for i in range(100): g2.handle("bad","ff")
print("flood bad -> q",len(g2.q),"dropped",g2.q.dropped, "good now:",g2.handle('S01(1;2;3+{})',"aa"))
print(g2.q.pop())
