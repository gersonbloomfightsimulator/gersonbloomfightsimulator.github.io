#!/usr/bin/env python3
"""Build the GitHub Pages version of Gerson Fight from the Kristal mod."""

from argparse import ArgumentParser
from json import loads
from pathlib import Path
from shutil import copy2
from subprocess import run
from tempfile import TemporaryDirectory
from zipfile import ZIP_DEFLATED, ZipFile


ROOT = Path(__file__).resolve().parents[1]
KRISTAL = "https://github.com/KristalTeam/Kristal.git"
KRISTAL_REVISION = "6a976a96060e42b997275f75cd7953ddb2aec2d7"
ENGINE_PATHS = (
    "main.lua", "conf.lua", "VERSION", "icon.png", "LICENSE",
    "gamecontrollerdb.txt", "assets", "configs", "data", "data_templates",
    "mod_template", "mods", "src",
)
MOD_PATHS = ("mod.lua", "mod.json", "LICENSE", "README.md", "assets", "scripts")
PAGE_FILES = (
    "gerson.html", "arcade.js", "cast.png", "jevil.js", "jevil.png", "revolving.mp3", "chaos.mp3",
    "index.html", "robots.txt", "sitemap.xml", "style.css", "player.js", "THIRD-PARTY.txt",
    "Kristal-LICENSE.txt", "love.js-LICENSE.txt", "LOVE-LICENSE.txt",
)
RUNTIME_FILES = ("game.data", "game.js", "love.js", "love.wasm")


def add_paths(archive, folder, paths):
    for path in paths:
        entry = folder / path
        files = sorted(entry.rglob("*")) if entry.is_dir() else (entry,)
        for file in files:
            if file.is_file() and not file.name.startswith("."):
                archive.write(file, file.relative_to(folder).as_posix())


def build(output, checkout):
    output.mkdir(parents=True, exist_ok=True)
    mod_info = loads((ROOT / "mod.json").read_text(encoding="utf-8"))
    release_zip = output / f"Gerson-Fight-{mod_info['version']}.zip"
    with ZipFile(release_zip, "w", ZIP_DEFLATED) as archive:
        add_paths(archive, ROOT, MOD_PATHS)

    with TemporaryDirectory(prefix="gerson-web-") as temporary:
        staging = Path(temporary)
        engine = staging / "kristal"
        run(["git", "init", "-q", str(engine)], check=True)
        run(["git", "-C", str(engine), "fetch", "-q", "--depth", "1", checkout, KRISTAL_REVISION], check=True)
        run(["git", "-C", str(engine), "checkout", "-q", "--detach", "FETCH_HEAD"], check=True)
        run(["git", "-C", str(engine), "apply", str(ROOT / "web/kristal.patch")], check=True)

        mod = engine / "mods/gerson_fight"
        with ZipFile(release_zip) as archive:
            archive.extractall(mod)
        game = staging / "game.love"
        with ZipFile(game, "w", ZIP_DEFLATED) as archive:
            add_paths(archive, engine, ENGINE_PATHS)
        runtime = staging / "runtime"
        run([
            "npx", "--yes", "--package=love.js@11.4.1", "love.js", "--compatibility",
            "--title", mod_info["name"], "--memory", "268435456", str(game), str(runtime),
        ], check=True)
        # Reuse the output unlocked by the player's click. Only the OpenAL
        # playback context is shared; the runtime manages capture separately.
        loader = runtime / "love.js"
        code = loader.read_bytes()
        factory = b"if(options){ac=new AudioContext(options)}else{ac=new AudioContext}"
        if code.count(factory) != 1:
            raise ValueError("The love.js OpenAL output factory changed")
        # The HTML launcher owns the tab title, including after Kristal starts.
        set_title = b"setWindowTitle=function(title){document.title=title}"
        if code.count(set_title) != 1:
            raise ValueError("The love.js window title hook changed")
        code = code.replace(set_title, b"setWindowTitle=function(){}")
        loader.write_bytes(code.replace(factory, b"if(Module.createGameAudioContext){ac=Module.createGameAudioContext(options)}else " + factory))
        for name in RUNTIME_FILES:
            copy2(runtime / name, output / name)

    for name in PAGE_FILES:
        copy2(ROOT / "web" / name, output / name)
    copy2(ROOT / "assets/sprites/enemies/gerson/idle_1.png", output / "gerson-portrait.png")
    (output / ".nojekyll").touch()


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="directory for the built web version")
    parser.add_argument("--engine", default=KRISTAL, help="Kristal Git checkout or URL")
    arguments = parser.parse_args()
    build(arguments.output.resolve(), arguments.engine)
