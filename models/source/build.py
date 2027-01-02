"""Makes the model files of the game. Run it from this folder:

    blender --background --factory-startup --python build.py -- wolf human

Without names it makes all of them.
"""
import importlib
import os
import sys
import traceback

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

SETS = ("people", "animals", "monsters", "nature", "places", "things")


def main():
    wanted = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for name in SETS:
        if not os.path.exists(os.path.join(os.path.dirname(os.path.abspath(__file__)), name + ".py")):
            continue
        models = importlib.import_module(name).ALL
        for key, make in models.items():
            if not wanted or key in wanted or name in wanted:
                try:
                    make()
                except Exception:
                    print("FAILED", key)
                    traceback.print_exc()


main()
