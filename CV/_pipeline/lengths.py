"""Page count and last-page fill for built PDFs: python3 lengths.py out/*.pdf"""
import subprocess, sys, tempfile, glob, os
from PIL import Image, ImageOps

for pdf in sys.argv[1:]:
    info = subprocess.run(["pdfinfo", pdf], capture_output=True, text=True, check=True).stdout
    pages = int(next(l for l in info.splitlines() if l.startswith("Pages:")).split()[1])
    with tempfile.TemporaryDirectory() as d:
        subprocess.run(["pdftoppm", "-r", "30", "-png", "-f", str(pages), "-l", str(pages),
                        pdf, d + "/p"], check=True)
        im = ImageOps.invert(Image.open(glob.glob(d + "/p*.png")[0]).convert("L"))
    # ignore the bottom 8%, where page numbers sit
    box = im.crop((0, 0, im.width, int(im.height * 0.92))).point(lambda v: 255 if v > 20 else 0).getbbox()
    fill = round(100 * box[3] / (im.height * 0.92)) if box else 0
    print(f"{os.path.basename(pdf)}\t{pages} pages\tlast page {fill}% full")
