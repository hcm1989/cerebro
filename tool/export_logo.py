"""Resize the Cerebro mark into launcher assets. One-shot export."""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SRC = Path(
    r"C:\Users\Helder Mateus\.grok\sessions"
    r"\C%3A%5CUsers%5CHelder%20Mateus%5CIdeaProjects%5Ccerebro"
    r"\01a033a6-b2da-7c33-9e40-7715c71a4d25\images\1.jpg"
)


def save_png(img: Image.Image, path: Path, size: int) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    resized = img.resize((size, size), Image.Resampling.LANCZOS)
    resized.save(path, format="PNG")


def main() -> None:
    src = Image.open(SRC).convert("RGBA")
    master = src.resize((1024, 1024), Image.Resampling.LANCZOS)

    assets = ROOT / "assets" / "logo"
    assets.mkdir(parents=True, exist_ok=True)
    master.save(assets / "cerebro_icon.png", format="PNG")

    ico_sizes = [16, 24, 32, 48, 64, 128, 256]
    ico_images = [
        master.resize((s, s), Image.Resampling.LANCZOS) for s in ico_sizes
    ]
    ico_path = ROOT / "windows" / "runner" / "resources" / "app_icon.ico"
    ico_images[0].save(
        ico_path,
        format="ICO",
        sizes=[(s, s) for s in ico_sizes],
        append_images=ico_images[1:],
    )

    android = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    res = ROOT / "android" / "app" / "src" / "main" / "res"
    for folder, size in android.items():
        save_png(master, res / folder / "ic_launcher.png", size)

    web = ROOT / "web"
    save_png(master, web / "favicon.png", 32)
    save_png(master, web / "icons" / "Icon-192.png", 192)
    save_png(master, web / "icons" / "Icon-512.png", 512)
    save_png(master, web / "icons" / "Icon-maskable-192.png", 192)
    save_png(master, web / "icons" / "Icon-maskable-512.png", 512)

    macos = ROOT / "macos" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    for size in (16, 32, 64, 128, 256, 512, 1024):
        save_png(master, macos / f"app_icon_{size}.png", size)

    ios = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    ios_files = {
        "Icon-App-20x20@1x.png": 20,
        "Icon-App-20x20@2x.png": 40,
        "Icon-App-20x20@3x.png": 60,
        "Icon-App-29x29@1x.png": 29,
        "Icon-App-29x29@2x.png": 58,
        "Icon-App-29x29@3x.png": 87,
        "Icon-App-40x40@1x.png": 40,
        "Icon-App-40x40@2x.png": 80,
        "Icon-App-40x40@3x.png": 120,
        "Icon-App-60x60@2x.png": 120,
        "Icon-App-60x60@3x.png": 180,
        "Icon-App-76x76@1x.png": 76,
        "Icon-App-76x76@2x.png": 152,
        "Icon-App-83.5x83.5@2x.png": 167,
        "Icon-App-1024x1024@1x.png": 1024,
    }
    for name, size in ios_files.items():
        save_png(master, ios / name, size)

    print("exported", assets / "cerebro_icon.png")
    print("exported", ico_path)


if __name__ == "__main__":
    main()
