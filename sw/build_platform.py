from pathlib import Path
import vitis

repo = Path(__file__).resolve().parents[1]
xsa = repo / "bin/zybo_uart-v0.0.3-7597593/zybo_uart-v0.0.3-7597593.xsa"
workspace = repo / "Projects/vitis_uart"

client = vitis.create_client()
client.set_workspace(path=str(workspace))
platform = client.create_platform_component(
    name="zybo_uart_platform",
    hw_design=str(xsa),
    cpu="ps7_cortexa9_0",
    os="standalone",
    domain_name="standalone_a9",
)
platform.build()
