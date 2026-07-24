# Converting the Keras XOR model to HLS4ML C++ code.
# Vitis instead of vivadoAccelerator, to extend to PS.
# Runs synth if --synth passed.
import hls4ml
import numpy as np

from xor_model import build_model


hls_model = hls4ml.converters.convert_from_keras_model(
    build_model(),
    backend="Vitis", 
    part="xc7z010clg400-1",
    clock_period=8,
    io_type="io_parallel",
    project_name="xor_nn",
    output_dir="Projects/xor_hls",
    hls_config={"Model": {"Precision": "ap_fixed<8,4>", "ReuseFactor": 1}},
)
hls_model.compile()

# Test hls4ml model against Keras model.
pairs = np.array([[0, 0], [0, 1], [1, 0], [1, 1]], dtype=np.float32)
actual = hls_model.predict(pairs).ravel()
for (a, b), value in zip(pairs, actual):
    print(f"{a:.0f} {b:.0f} -> {value:g}")

np.testing.assert_array_equal(actual, [0, 1, 1, 0])
print("All four hls4ml cases passed.")


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--synth", action="store_true", help="Synthesize HLS"
    )
    if parser.parse_args().synth:
        hls_model.build(csim=False, synth=True, cosim=False)