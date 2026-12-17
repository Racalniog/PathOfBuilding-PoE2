"""Run CalcGaps.lua in an upstream checkout, which has no --gaps flag and no BuildOptimizer module.

Mirrors OptimizeBuild.py's run(): same LuaJIT boot sequence, cwd = <src-dir>, runtime = <src-dir>/../runtime.
Usage: python run_census.py <abs-src-dir> <out-tsv>
"""
import ctypes
import os
import sys


def lua_string(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def run(src, script, args):
    src = os.path.abspath(src)
    runtime = os.path.abspath(os.path.join(src, "..", "runtime"))
    if hasattr(os, "add_dll_directory"):
        os.add_dll_directory(runtime)
    os.environ["PATH"] = runtime + os.pathsep + os.environ.get("PATH", "")
    os.chdir(src)
    lua = ctypes.CDLL(os.path.join(runtime, "lua51.dll"))
    lua.luaL_newstate.restype = ctypes.c_void_p
    lua.luaL_openlibs.argtypes = [ctypes.c_void_p]
    lua.luaL_loadstring.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    lua.lua_pcall.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int]
    lua.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]
    lua.lua_tolstring.restype = ctypes.c_char_p
    state = lua.luaL_newstate()
    lua.luaL_openlibs(state)
    boot = "\n".join([
        'package.path = "../runtime/lua/?.lua;../runtime/lua/?/init.lua;" .. package.path',
        'package.cpath = "../runtime/?.dll;" .. package.cpath',
        "arg = { " + ", ".join(lua_string(a) for a in args) + " }",
        "local ok, err = xpcall(function() dofile(" + lua_string(script) + ") end, debug.traceback)",
        "io.stdout:flush()",
        "if not ok then io.stderr:write(tostring(err), string.char(10)) os.exit(1) end",
    ])
    if lua.luaL_loadstring(state, boot.encode("utf-8")) or lua.lua_pcall(state, 0, 0, 0):
        message = lua.lua_tolstring(state, -1, None)
        sys.stderr.write((message or b"Lua error").decode("utf-8", "replace") + "\n")
        return 1
    return 0


if __name__ == "__main__":
    import os
    here = os.path.dirname(os.path.abspath(__file__))
    sys.exit(run(sys.argv[1] if len(sys.argv) > 1 else here, "CalcGaps.lua", sys.argv[2:]))