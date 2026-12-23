#!/usr/bin/env python3
"""Runner MAM 2.9.7: servidor dedicado offline, cluster proprio MAM297.
Uso: run_mam297.py --mam-dir DIR --label NOME [--cmds-file cmds.txt] [--keep-save] [--no-mam]
Evidencia em ~/workspace/mam297/evidencia/."""
import argparse, json, os, re, select, shutil, subprocess, sys, time

BASE = os.path.expanduser("~/workspace/dst-server")
SERVER = os.path.join(BASE, "server")
BIN = os.path.join(SERVER, "bin64", "dontstarve_dedicated_server_nullrenderer_x64")
PERSIST = os.path.expanduser("~/workspace/mam-magia/persist")
CLUSTER = "MAGIA96"
CLUSTER_DST = os.path.join(PERSIST, CLUSTER)
LOG = os.path.join(CLUSTER_DST, "Master", "server_log.txt")
EVIDENCE = os.path.expanduser("~/workspace/mam-magia/evidencia")
MX = os.path.expanduser("~/workspace/modxpector/modxpector")

CLUSTER_INI = """[GAMEPLAY]
game_mode = survival
max_players = 1
pvp = false
pause_when_empty = false
[NETWORK]
cluster_name = MAGIA96
cluster_description = Offline headless MAM 2.9.7 audit/fixes
cluster_intention = cooperative
offline_cluster = true
lan_only_cluster = true
whitelist_slots = 0
tick_rate = 15
steam_authentication_port = 8776
steam_master_server_port = 27026
[MISC]
console_enabled = true
max_snapshots = 1
[SHARD]
shard_enabled = false
"""
SERVER_INI = "[NETWORK]\nserver_port = 11014\n[SHARD]\nis_master = true\n[ACCOUNT]\nencode_user_path = true\n"
WORLDGEN = 'return {\n  override_enabled = true,\n  preset = "SURVIVAL_TOGETHER",\n}\n'

def prepare(mam_dir, keep_save, mam_config=None):
    mods = [("modxpector", MX, '{ test_mode = true, open_key = "KEY_F6" }')]
    if mam_dir:
        mods.append(("metals_and_reforged", mam_dir, mam_config))
    for dirname, src, _ in mods:
        dst = os.path.join(SERVER, "mods", dirname)
        probe = os.path.join("scripts", "components", "aoespell.lua")
        same = False
        if dirname == "metals_and_reforged" and os.path.isfile(os.path.join(dst, probe)):
            import hashlib
            h = lambda f: hashlib.sha256(open(f, "rb").read()).hexdigest()
            same = h(os.path.join(dst, probe)) == h(os.path.join(src, probe))
            print("MOD_KEEP_IDENTICAL", dirname, same, flush=True)
        if same:
            continue
        if os.path.isdir(dst):
            shutil.rmtree(dst)
        shutil.copytree(src, dst, ignore=shutil.ignore_patterns(".git", "__pycache__"))
    if os.path.isdir(CLUSTER_DST) and not keep_save:
        shutil.rmtree(CLUSTER_DST)
    os.makedirs(os.path.join(CLUSTER_DST, "Master"), exist_ok=True)
    open(os.path.join(CLUSTER_DST, "cluster.ini"), "w").write(CLUSTER_INI)
    open(os.path.join(CLUSTER_DST, "Master", "server.ini"), "w").write(SERVER_INI)
    open(os.path.join(CLUSTER_DST, "Master", "worldgenoverride.lua"), "w").write(WORLDGEN)
    lines = ["return {"]
    for dirname, _, cfg in mods:
        if cfg:
            lines.append('  ["%s"] = { enabled = true, configuration_options = %s },' % (dirname, cfg))
        else:
            lines.append('  ["%s"] = { enabled = true },' % dirname)
    lines.append("}")
    open(os.path.join(CLUSTER_DST, "Master", "modoverrides.lua"), "w").write("\n".join(lines) + "\n")

def read_log():
    try:
        return open(LOG, errors="replace").read()
    except OSError:
        return ""

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--mam-dir")
    ap.add_argument("--label", required=True)
    ap.add_argument("--cmds-file")
    ap.add_argument("--keep-save", action="store_true")
    ap.add_argument("--mam-config")
    ap.add_argument("--done-marker", default="MAM297_DONE=1")
    ap.add_argument("--timeout", type=int, default=420)
    args = ap.parse_args()
    os.makedirs(EVIDENCE, exist_ok=True)
    checks = []
    if args.cmds_file:
        for line in open(args.cmds_file):
            line = line.strip()
            if not line or line.startswith("--"):
                continue
            if line.startswith("SLEEP "):
                checks.append(("sleep", float(line.split()[1])))
            else:
                checks.append(line)
    prepare(args.mam_dir, args.keep_save, args.mam_config)
    cmd = [BIN, "-cluster", CLUSTER, "-shard", "Master", "-offline",
           "-console", "-skip_update_server_mods",
           "-persistent_storage_root", PERSIST, "-conf_dir", ".",
           "-ugc_directory", os.path.join(BASE, "ugc")]
    print("CMD", " ".join(cmd), "label", args.label, "mam", args.mam_dir, flush=True)
    env = dict(os.environ)
    shim = os.path.join(BASE, "udp_shim.so")
    if os.path.isfile(shim):
        env["LD_PRELOAD"] = shim
    proc = subprocess.Popen(cmd, cwd=os.path.join(SERVER, "bin64"),
                            stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, text=True, bufsize=1, env=env)
    out = []
    def drain(predicate, timeout, label):
        deadline = time.time() + timeout
        buf = ""
        while time.time() < deadline:
            if proc.poll() is not None:
                try:
                    rest, _ = proc.communicate(timeout=5)
                    if rest:
                        out.append(rest); buf += rest
                except Exception:
                    pass
                break
            ready, _, _ = select.select([proc.stdout], [], [], 1.0)
            if ready:
                line = proc.stdout.readline()
                if not line:
                    break
                out.append(line); buf += line
                if predicate(buf):
                    print(f"[{label}] matched", flush=True); return True
            if predicate(read_log()):
                print(f"[{label}] matched in server_log", flush=True); return True
        print(f"[{label}] TIMEOUT/exited rc={proc.poll()}", flush=True)
        return predicate(buf) or predicate(read_log())
    crash_re = re.compile(r"Error loading mod|Server failed to start|stack traceback")
    ready = drain(lambda s: (("World generated" in s or "Sim paused" in s)
                  and "Server failed" not in s)
                  or ("Error loading mod" in s), args.timeout, "ready")
    log_now = read_log()
    crashed = ("Error loading mod" in log_now or "Server failed" in log_now) \
        and "World generated" not in log_now and "Sim paused" not in log_now
    print("READY", ready, "crashed_boot", crashed, "rc", proc.poll(), flush=True)
    time.sleep(5)
    if proc.poll() is None and ready and not crashed and checks:
        for check in checks:
            if isinstance(check, tuple):
                time.sleep(check[1]); continue
            if proc.poll() is not None:
                break
            print("SEND", check[:160], flush=True)
            try:
                proc.stdin.write(check + "\n"); proc.stdin.flush()
            except (BrokenPipeError, ValueError):
                break
            time.sleep(2)
        drain(lambda s: args.done_marker in s or "MXVP_DONE=1" in s, args.timeout, "checks")
        try:
            proc.stdin.write("c_shutdown(true)\n"); proc.stdin.flush()
        except (BrokenPipeError, ValueError):
            pass
        try:
            proc.wait(timeout=90)
        except subprocess.TimeoutExpired:
            proc.terminate()
            try:
                proc.wait(timeout=15)
            except subprocess.TimeoutExpired:
                proc.kill()
    elif proc.poll() is None:
        try:
            proc.terminate(); proc.wait(timeout=15)
        except Exception:
            proc.kill()
    try:
        rest, _ = proc.communicate(timeout=10)
        if rest:
            out.append(rest)
    except Exception:
        pass
    stdout = "".join(out); log = read_log(); combined = stdout + "\n" + log
    open(os.path.join(EVIDENCE, args.label + "_stdout.log"), "w").write(stdout)
    open(os.path.join(EVIDENCE, args.label + "_server_log.txt"), "w").write(log)
    markers, seen = [], set()
    for line in combined.splitlines():
        if any(t in line for t in ("MAM297", "MXVP", "[ModXpector]", "LUA ERROR", "stack traceback")):
            m = re.sub(r"^\[[0-9:]+]:?\s*", "", line.strip())
            if m not in seen and "RemoteCommandInput" not in m:
                seen.add(m); markers.append(m)
    open(os.path.join(EVIDENCE, args.label + "_markers.txt"), "w").write("\n".join(markers) + "\n")
    summary = {"label": args.label, "mam_dir": args.mam_dir, "ready": ready,
               "crashed_boot": crashed, "rc": proc.returncode,
               "done": (args.done_marker in combined or "MXVP_DONE=1" in combined),
               "lua_errors": combined.count("LUA ERROR")}
    json.dump(summary, open(os.path.join(EVIDENCE, args.label + "_summary.json"), "w"),
              indent=2, ensure_ascii=False)
    print("=== MARKERS ===")
    for mline in markers:
        print(mline[:500])
    print("SUMMARY", json.dumps(summary, ensure_ascii=False))
    return 0

if __name__ == "__main__":
    sys.exit(main())
