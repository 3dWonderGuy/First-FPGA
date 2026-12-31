# Run from the repo root: vitis -s blink/vitis_build.py
# Builds the FSBL and a small app from build/system.xsa.
# (Replaces the xsct script: xsct is legacy and needs extra X11 tools.)
import os
import shutil
import vitis

root = os.getcwd()
workspace = os.path.join(root, "build", "vitis")
shutil.rmtree(workspace, ignore_errors=True)
os.makedirs(workspace)

client = vitis.create_client()
try:
    client.set_workspace(workspace)
    platform = client.create_platform_component(
        name="plat",
        hw_design=os.path.join(root, "build", "system.xsa"),
        os="standalone",
        cpu="ps7_cortexa9_0",
        domain_name="standalone_domain",
    )
    platform.build()
    app = client.create_app_component(
        name="app",
        platform=client.find_platform_in_repos("plat"),
        domain="standalone_domain",
        template="hello_world",
    )
    app.build()
finally:
    vitis.dispose()
