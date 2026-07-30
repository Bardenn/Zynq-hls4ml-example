from pathlib import Path
from shutil import copyfile

import vitis

sw = Path(__file__).resolve().parent
workspace = sw.parent / "Projects/vitis_uart"
platform = workspace / "zybo_uart_platform/export/zybo_uart_platform/zybo_uart_platform.xpfm"
app_dir = workspace / "xor_server"

client = vitis.create_client()
client.set_workspace(path=str(workspace))

if (app_dir / "vitis-comp.json").is_file():
    app = client.get_component(name="xor_server")
else:
    app = client.create_app_component(
        name="xor_server",
        platform=str(platform),
        domain="standalone_a9",
        template="empty_application",
    )

copyfile(sw / "xor_server.c", app_dir / "src/xor_server.c")
app.build()
