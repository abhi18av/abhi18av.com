"""Write assets/reference.docx for the active profile: fonts, colours, spacing
and margins that echo the PDF theme. DOCX stays single-column."""
import os, re, subprocess, zipfile, io

STYLES = {  # theme: (body font, heading font, accent, body size in half-points)
    "altacv": ("PT Sans", "PT Serif", "8F0D0D", 18),
    "awesome": ("Helvetica Neue", "Helvetica Neue", "DC3522", 18),
    "basic": ("Times New Roman", "Times New Roman", "26428B", 19),
    "boxed": ("Calibri", "Calibri", "404040", 19),
    "brilliant": ("Avenir Next", "Avenir Next", "0395DE", 18),
    "classic": ("Times New Roman", "Helvetica", "000000", 20),
    "imprecv": ("Times New Roman", "Times New Roman", "000000", 20),
    "modern": ("Georgia", "Helvetica Neue", "1C75BC", 17),
    "modern-cv": ("Helvetica Neue", "Helvetica Neue", "262F99", 18),
}

profile = os.environ.get("CV_PROFILE") or "academia"
theme = os.environ.get("CV_THEME")
if not theme:
    text = open(f"profiles/{profile}.yaml", encoding="utf-8").read()
    theme = re.search(r"^theme:\s*(\S+)", text, re.M).group(1)
body, head, accent, size = STYLES[theme]

base = subprocess.run(["quarto", "pandoc", "--print-default-data-file", "reference.docx"],
                      capture_output=True, check=True).stdout

def fonts(name):
    return f'<w:rFonts w:ascii="{name}" w:hAnsi="{name}" w:cs="{name}" w:eastAsia="{name}"/>'

def restyle(xml, style_id, ppr, rpr):
    pattern = rf'(<w:style [^>]*w:styleId="{style_id}"[^>]*>)(.*?)(</w:style>)'
    def repl(m):
        inner = re.sub(r"<w:pPr>.*?</w:pPr>|<w:pPr ?/>|<w:rPr>.*?</w:rPr>|<w:rPr ?/>", "", m.group(2), flags=re.S)
        return f"{m.group(1)}{inner}<w:pPr>{ppr}</w:pPr><w:rPr>{rpr}</w:rPr>{m.group(3)}"
    return re.sub(pattern, repl, xml, count=1, flags=re.S)

def space(before, after):
    return f'<w:spacing w:before="{before}" w:after="{after}" w:line="240" w:lineRule="auto"/>'

def run(font, points, color="000000", bold=False):
    return (fonts(font) + ("<w:b/>" if bold else "") + f'<w:color w:val="{color}"/>'
            + f'<w:sz w:val="{points}"/><w:szCs w:val="{points}"/>')

def edit(name, data):
    if name == "word/styles.xml":
        xml = data.decode()
        xml = re.sub(r"<w:rPrDefault>.*?</w:rPrDefault>",
                     f"<w:rPrDefault><w:rPr>{run(body, size)}</w:rPr></w:rPrDefault>", xml, flags=re.S)
        for sid in ("BodyText", "FirstParagraph"):
            xml = restyle(xml, sid, space(20, 60), run(body, size))
        xml = restyle(xml, "Compact", space(0, 10), run(body, size))
        xml = restyle(xml, "Title", '<w:jc w:val="left"/>' + space(0, 40), run(head, 44, "000000", True))
        xml = restyle(xml, "Subtitle", '<w:jc w:val="left"/>' + space(0, 80), run(head, size + 3, accent))
        rule = f'<w:pBdr><w:bottom w:val="single" w:sz="8" w:space="2" w:color="{accent}"/></w:pBdr>'
        # Quarto shifts "##" to level 1 only for Typst; in DOCX it stays Heading 2
        xml = restyle(xml, "Heading2", "<w:keepNext/>" + rule + space(200, 100) + '<w:outlineLvl w:val="1"/>',
                      run(head, size + 6, accent, True))
        xml = restyle(xml, "Heading3", "<w:keepNext/>" + space(120, 30) + '<w:outlineLvl w:val="2"/>',
                      run(head, size + 2, "000000", True))
        xml = restyle(xml, "Heading4", "<w:keepNext/>" + space(80, 30) + '<w:outlineLvl w:val="3"/>',
                      run(head, size, accent, True))
        return xml.encode()
    if name == "word/document.xml":
        xml = data.decode()
        page = ('<w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="850" w:right="850" w:bottom="850" '
                'w:left="850" w:header="400" w:footer="400" w:gutter="0"/>')
        if re.search(r"<w:sectPr ?/>", xml):
            xml = re.sub(r"<w:sectPr ?/>", f"<w:sectPr>{page}</w:sectPr>", xml)
        else:
            xml = re.sub(r"<w:pgSz[^>]*/>|<w:pgMar[^>]*/>", "", xml)
            xml = xml.replace("</w:sectPr>", page + "</w:sectPr>")
        return xml.encode()
    return data

os.makedirs("assets", exist_ok=True)
with zipfile.ZipFile(io.BytesIO(base)) as src, zipfile.ZipFile("assets/reference.docx", "w", zipfile.ZIP_DEFLATED) as out:
    for item in src.infolist():
        out.writestr(item, edit(item.filename, src.read(item.filename)))
