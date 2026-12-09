#!/usr/bin/env python3

# Print the path to a random image in $HOME/dotfiles/Wallpapers

import os
import random
import subprocess

wallpapers_dir = os.path.expanduser("~/dotfiles/Wallpapers")

wallpapers = os.listdir(wallpapers_dir)
wallpaper = random.choice(wallpapers)

complete_path = os.path.join(wallpapers_dir, wallpaper)

# save the wallpaper path in a file
with open(os.path.expanduser("~/.cache/.wallpaper"), "w") as f:
    f.write(complete_path)
    f.close()

# extract colors from the wallpaper (resolve getcss.py relative to this
# script, not the caller's cwd)
script_dir = os.path.dirname(os.path.abspath(__file__))
css = subprocess.run(
    [os.path.join(script_dir, "getcss.py")], capture_output=True
).stdout.decode("utf-8")

arg = f"getcss={css}"

# Bare "eww": on NixOS it lives in the system profile (on PATH), not
# ~/.local/bin — the old hardcoded path made every theme update fail
# silently after the nix migration.
subprocess.run(["eww", "update", arg])

print(complete_path)
