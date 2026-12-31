# Run from the repo root: vitis -s blink_c/vitis_build.py
# Builds the FSBL (bootloader) and main.c from blink_c/build/system.xsa.
import os
import shutil
import vitis

root = os.path.join(os.getcwd(), "blink_c")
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
    # Send xil_printf to UART1: that is the one wired to the board's USB port.
    # The default, UART0, goes elsewhere and nothing shows up on the computer.
    domain = platform.get_domain(name="standalone_domain")
    for param in ("standalone_stdin", "standalone_stdout"):
        domain.set_config(option="os", param=param, value="ps7_uart_1")
    platform.build()
    app = client.create_app_component(
        name="app",
        platform=client.find_platform_in_repos("plat"),
        domain="standalone_domain",
        template="empty_application",
    )
    app.import_files(from_loc=root, files=["main.c"], dest_dir_in_cmp="src")
    app.build()
finally:
    vitis.dispose()
