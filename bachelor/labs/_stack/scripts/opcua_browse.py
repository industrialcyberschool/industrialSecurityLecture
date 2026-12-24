#!/usr/bin/env python3
"""Look at the plant's OPC UA server: what security it offers, and (with a login) its address space.

    python3 /labs/scripts/opcua_browse.py                          # endpoints only: no session needed
    python3 /labs/scripts/opcua_browse.py --user NAME --password PW   # also log in and browse the Objects folder

The CybICS OPC UA server (172.18.0.5:4840) mirrors the PLC's process values. It advertises anonymous logins but
refuses them, so browsing needs an account.
"""
import argparse
import asyncio

from asyncua import Client

ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
ap.add_argument("--url", default="opc.tcp://172.18.0.5:4840")
ap.add_argument("--user")
ap.add_argument("--password")
a = ap.parse_args()


async def browse(node, depth, maxdepth=3):
    for ch in await node.get_children():
        name = (await ch.read_browse_name()).to_string()
        try:
            val = await ch.read_value()
            line = f"= {val!r}"
        except Exception:
            line = ""
        print("  " * depth + f"- {name}  [{ch.nodeid.to_string()}] {line}")
        if depth < maxdepth and name not in ("0:Server",):
            await browse(ch, depth + 1, maxdepth)


async def main():
    c = Client(url=a.url, timeout=5)
    for e in await c.connect_and_get_server_endpoints():
        tokens = ", ".join(t.TokenType.name for t in e.UserIdentityTokens)
        print(f"endpoint  policy={e.SecurityPolicyUri.split('#')[-1]:<15} mode={e.SecurityMode.name.rstrip("_"):<15} logins: {tokens}")
    if not a.user:
        return
    c.set_user(a.user)
    c.set_password(a.password or "")
    async with c:
        print("logged in as", a.user, "-- Objects folder:")
        await browse(c.nodes.objects, 1)

asyncio.run(main())
