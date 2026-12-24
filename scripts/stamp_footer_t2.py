"""Estampa pie de página institucional Univalle en Informe_Taller_2_Practica_AWS.pdf."""

import os
import fitz

PDF_PATH = r"C:\Users\jefes\OneDrive\Desktop\computacion distribuida\taller-2-aws\informe\Informe_Taller_2_Practica_AWS.pdf"

doc = fitz.open(PDF_PATH)
total = len(doc)

for idx, page in enumerate(doc, start=1):
    rect = page.rect
    footer_text = (
        f"Universidad del Valle · Maestría en Computación para el Desarrollo de Aplicaciones Inteligentes"
        f" · Taller 2 (Práctica AWS)  |  Página {idx} de {total}"
    )
    y_line = rect.height - 34
    page.draw_line(
        fitz.Point(48, y_line),
        fitz.Point(rect.width - 48, y_line),
        color=(0.82, 0.84, 0.86),
        width=0.5,
    )
    box = fitz.Rect(36, rect.height - 30, rect.width - 36, rect.height - 14)
    page.insert_textbox(
        box,
        footer_text,
        fontsize=7.6,
        fontname="helv",
        color=(0.42, 0.45, 0.50),
        align=fitz.TEXT_ALIGN_CENTER,
    )

tmp_path = PDF_PATH + ".tmp.pdf"
doc.save(tmp_path, garbage=4, deflate=True)
doc.close()
os.replace(tmp_path, PDF_PATH)
print(f"Stamped footer on {total} pages -> {PDF_PATH}")
