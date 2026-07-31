from pathlib import Path
import vitis

repo = Path(__file__).resolve().parents[1]
workspace = repo / "Projects/vitis_uart"
platform = workspace / "zybo_uart_platform/export/zybo_uart_platform/zybo_uart_platform.xpfm"

client = vitis.create_client()
client.set_workspace(path=str(workspace))
if (workspace / "uart_hello/vitis-comp.json").is_file():
    app = client.get_component(name="uart_hello")
else:
    app = client.create_app_component(
        name="uart_hello",
        platform=str(platform),
        domain="standalone_a9",
        template="hello_world",
    )
app.build()
