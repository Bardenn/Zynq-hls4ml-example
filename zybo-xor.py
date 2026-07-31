#!/usr/bin/env -S uv run python
import argparse
import sys

import serial

parser = argparse.ArgumentParser(description="Run XOR on the Zybo FPGA")
parser.add_argument("a", type=int, choices=(0, 1))
parser.add_argument("b", type=int, choices=(0, 1))
parser.add_argument(
    "--port",
    default="/dev/serial/by-id/usb-Digilent_Digilent_Adept_USB_Device_210279652201-if01-port0",
)
args = parser.parse_args()

request = str(args.a + 2 * args.b).encode("ascii")
try:
    with serial.Serial(args.port, 115200, timeout=2, write_timeout=2) as uart:
        uart.reset_input_buffer()
        uart.write(request)
        reply = uart.readline()
except serial.SerialException as error:
    sys.exit(f"UART error: {error}")

if reply not in (b"0\n", b"1\n"):
    sys.exit(f"Unexpected UART reply: {reply!r}" if reply else "Timed out waiting for the Zybo")

print(reply.decode("ascii").strip())
