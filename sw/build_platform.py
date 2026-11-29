from filecmp import cmp
from pathlib import Path
import vitis

repo = Path(__file__).resolve().parents[1]
exports = (repo / "bin").glob("zybo_uart-*/zybo_uart-*.xsa")
xsa = max(exports, key=lambda path: (path.stat().st_mtime_ns, path.name), default=None)
if xsa is None:
    raise SystemExit("No UART hardware export found. Run ./Hog/Do WORKFLOW zybo_uart first.")
print(f"Using UART hardware export: {xsa}")
workspace = repo / "Projects/vitis_uart"

client = vitis.create_client()
client.set_workspace(path=str(workspace))
if (workspace / "zybo_uart_platform/vitis-comp.json").is_file():
    platform = client.get_component(name="zybo_uart_platform")
    installed_xsa = workspace / "zybo_uart_platform/hw" / xsa.name
    if not installed_xsa.is_file() or not cmp(xsa, installed_xsa, shallow=False):
        platform.update_hw(hw_design=str(xsa))
else:
    platform = client.create_platform_component(
        name="zybo_uart_platform",
        hw_design=str(xsa),
        cpu="ps7_cortexa9_0",
        os="standalone",
        domain_name="standalone_a9",
    )
platform.build()
