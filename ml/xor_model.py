## Stupid Simple XOR model to get things working
import keras
import numpy as np


def build_model():
    inputs = keras.Input(shape=(2,), name="bits")
    hidden = keras.layers.Dense(2, activation="relu", name="differences")(inputs)
    output = keras.layers.Dense(1, name="xor_value")(hidden)
    model = keras.Model(inputs, output, name="xor_net")

    model.get_layer("differences").set_weights([
        np.array([[1, -1], [-1, 1]], dtype=np.float32),
        np.zeros(2, dtype=np.float32),
    ])

    model.get_layer("xor_value").set_weights([
        np.ones((2, 1), dtype=np.float32),
        np.zeros(1, dtype=np.float32),
    ])

    return model


if __name__ == "__main__":
    pairs = np.array([[0, 0], [0, 1], [1, 0], [1, 1]], dtype=np.float32)
    actual = build_model()(pairs).numpy().ravel()

    for (a, b), value in zip(pairs, actual):
        print(f"{a:.0f} {b:.0f} -> {value:g}")

    np.testing.assert_array_equal(actual, [0, 1, 1, 0])
    print("All four XOR cases passed.")
