#!/usr/bin/env python3
"""Preview panel cutscene v13: komposit BG + bust + kotak dialog + label nama.

Layout mengikuti gaya yang disetujui pengguna / preview v12:
- BG scene terbuka +-2/3 layar atas, kotak dialog gelap semi-transparan di bawah.
- Bust kecil di sudut kotak dialog (Heri/pihaknya kiri, lawan kanan),
  label nama kuning di bawah bust. Tanpa portrait besar berbingkai.
- Teks contoh dari docs/CUTSCENE-DIALOG-CHAPTER.md (Masanis).

Output: previews/preview-cutscene-*.png (720x1280).
Jalankan dari root proyek: python3 tools/make_preview_cutscene_v13.py
"""
from PIL import Image, ImageDraw, ImageFont
import os
import textwrap

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
A = os.path.join(ROOT, "assets/cutscene_v13")
INTRO = os.path.join(ROOT, "assets/intro_v12")
OUT = os.path.join(ROOT, "previews")
os.makedirs(OUT, exist_ok=True)

W, H = 720, 1280
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
FONT_B = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
GOLD = (232, 184, 96)
YELLOW = (255, 214, 90)
WHITE = (245, 242, 235)
BOX_FILL = (14, 12, 42, 222)  # gelap semi-transparan

# (file, bg, bust, sisi, nama, judul chapter, panel, teks dialog Masanis)
PANELS = [
    ("preview-cutscene-bos5-petani.png", f"{A}/bg-bos5-ladang-lembah-embun.png",
     f"{A}/bust-petani.png", "kanan", "Petani",
     "Stage 5 • Slime di Jalan Setapak", "Panel 1/4",
     "Berhenti dulu, Nak. Di tikungan itu ada Slime Besar. Kemarin gerobak saya saja dia duduki."),
    ("preview-cutscene-bos10-penjaga-peta.png", f"{A}/bg-bos10-gerbang-akar-rawa.png",
     f"{A}/bust-penjaga-peta.png", "kanan", "Penjaga Peta",
     "Stage 10 • Gerbang Akar Rawa Kabut", "Panel 3/4",
     "Satu lagi. Di ujung hutan ada Golem. Badannya menutup semua lajur, tidak ada celah jalan kaki."),
    ("preview-cutscene-bos15-heri.png", f"{A}/bg-bos15-pos-tol-celah.png",
     f"{A}/bust-heri-isekai.png", "kiri", "Heri",
     "Stage 15 • Celah Pegunungan Batu Langit", "Panel 4/4",
     "Berarti bukan jalan yang ditutup. Ada yang tidak mau besi ini sampai. Saya antar, Pak. Pelan-pelan, tapi sampai."),
    ("preview-cutscene-sabotase-kapten.png", f"{A}/bg-sabotase-pos-cegatan.png",
     f"{A}/bust-kapten-pasukan-penyabot.png", "kanan", "Kapten Pasukan",
     "Stage Sabotase • Pos Cegatan Kerajaan", "Panel 2/9",
     "Berhenti, Porter. Atas perintah kerajaan, tas itu disita. Kau ditahan karena menyelundupkan barang perang."),
    ("preview-cutscene-sabotase-anak-desa.png", f"{A}/bg-sabotase-pos-cegatan.png",
     f"{INTRO}/bust-anak-desa.png", "kanan", "Anak Desa",
     "Stage Sabotase • Pos Cegatan Kerajaan", "Panel 6/9",
     "Kak Heri... Ibu bilang Kakak pasti datang. Kakak bawa paket buat aku nggak?"),
    # ending.pre2 = panel tiba sebelum portal: BG tanpa gunung wajib;
    # BG gunung hanya mulai panel portal/reveal (QC Fufufafa 2026-12-26).
    ("preview-cutscene-ending-clone.png", f"{A}/bg-ending-halaman-kastil-tanpa-gunung.png",
     f"{A}/bust-clone-raja-iblis-retak.png", "kanan", "Raja Iblis",
     "Stage 20 • Halaman Kastil Benua Kelam", "Panel 2/5",
     "Porter kecil berani masuk istanaku? Antar paketmu ke neraka! Antar paketmu ke neraka!"),
    ("preview-cutscene-ending-putri-reveal.png", f"{A}/bg-ending-halaman-kastil-gunung.png",
     f"{A}/bust-putri.png", "kanan", "Putri",
     "Stage 20 • Sesudah Portal Gunung", "Panel 2/6",
     "Inti segelnya salinan. Retak sejak awal, polanya berulang... Ini bukan Raja Iblis. Ini clone yang ditinggal untuk memimpin invasi."),
    # Tambahan redistribusi 2026-12-26 23:41: tutup celah audit BG.
    ("preview-cutscene-ch1-gang-siang.png", f"{A}/bg-ch1-gang-perumahan-siang.png",
     f"{INTRO}/portrait-heri-bumi.png", "kiri", "Heri",
     "Chapter 1 • Kehidupan Kurir", "Panel 1/4",
     "Nomor rumah cocok. Nama cocok. Paket cocok. Tinggal orangnya aja yang cocok."),
    ("preview-cutscene-hutan-bangun.png", f"{A}/bg-hutan-bangun-isekai-pagi.png",
     f"{A}/bust-heri-isekai.png", "kiri", "Heri",
     "Chapter 7 • Bangun di Hutan Asing", "Panel 4/6",
     "Ini... di mana? Tadi saya masih di gang rumah."),
    ("preview-cutscene-ending-tiba-tanpa-gunung.png", f"{A}/bg-ending-halaman-kastil-tanpa-gunung.png",
     f"{A}/bust-heri-isekai.png", "kiri", "Heri",
     "Stage 20 • Tiba di Kastil", "Panel 1/5",
     "Sampai juga. Rute suplai memang tidak dijaga jenderal. Yang dijaga cuma gerbang depannya."),
    ("preview-cutscene-epilog-istana.png", f"{A}/bg-epilog-halaman-istana-pagi.png",
     f"{A}/bust-heri-isekai.png", "kiri", "Heri",
     "Epilog • Halaman Istana Pagi", "Panel 2/4",
     "Terima kasih. Gelarnya saya terima, kontrak eksklusifnya tidak. Kalau saya cuma antar untuk istana, desa ujung jalan siapa yang antar?"),
    ("preview-cutscene-epilog-jalan-kota.png", f"{A}/bg-epilog-jalan-keluar-kota.png",
     f"{A}/bust-heri-isekai.png", "kiri", "Heri",
     "Epilog • Jalan Keluar Kota", "Panel 4/4",
     "Saya juga bermimpi, Pak. Rute saya saja yang lebih jauh. Ada satu alamat yang belum ketemu jalannya. Sampai ketemu, saya tetap kurir bebas."),
    # Tambahan redistribusi Bahlul: prop close-up + UI papan status.
    # Teks dari locale data/locales/id.json (boss15.post2, sabotase.pre9,
    # isekai1.line2 + speaker.status_board + ch7.status_board).
    ("preview-cutscene-bos15-prop-kantong.png", f"{A}/bg-bos15-pos-tol-celah.png",
     f"{A}/bust-heri-isekai.png", "kiri", "Heri",
     "Stage 15 — Besi dari Desa Tambang", "Panel 2/4",
     "Pak, waktu dia kabur, kantong bayarannya jatuh. Cap di kantong ini... cap gudang kerajaan.",
     {"prop_path": f"{A}/prop-kantong-pembayaran-cap-gudang.png"}),
    ("preview-cutscene-sabotase-prop-surat.png", f"{A}/bg-sabotase-pos-cegatan.png",
     f"{A}/bust-heri-isekai.png", "kiri", "Heri",
     "Stage Sabotase — Resi yang Tidak Cocok", "Panel 9/9",
     "Capnya dua, nomornya melompat. Itu bukan perintah kerajaan, Kapten. Itu dicetak buru-buru oleh orang yang tak pernah antre di loketnya.",
     {"prop_path": f"{A}/prop-surat-perintah-dua-cap.png"}),
    ("preview-cutscene-bangun-papan-status.png", f"{A}/bg-hutan-bangun-isekai-pagi.png",
     None, "tengah", "Papan Status",
     "Chapter 7/7 • Pengiriman Terakhir", "Panel 5/6",
     "Cahaya samar melayang di depannya. Tidak ada siapa pun di sekitar.",
     {"status_board": True}),
]


def rounded(draw, box, radius, **kw):
    draw.rounded_rectangle(box, radius=radius, **kw)


def render(fname, bg_path, bust_path, side, name, title, panel_label, text,
           prop_path=None, status_board=False):
    img = Image.open(bg_path).convert("RGBA").resize((W, H), Image.LANCZOS)

    # Prop close-up (bukti) sebagai inset kanan-atas area scene.
    if prop_path:
        prop = Image.open(prop_path).convert("RGB").resize((300, 300), Image.LANCZOS)
        px, py = 392, 116
        shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        ImageDraw.Draw(shadow).rounded_rectangle(
            (px + 8, py + 10, px + 308, py + 310), radius=18, fill=(0, 0, 0, 150))
        img.alpha_composite(shadow)
        img.paste(prop, (px, py))
        ImageDraw.Draw(img).rounded_rectangle(
            (px, py, px + 300, py + 300), radius=18, outline=GOLD + (255,), width=4)

    # UI papan status melayang di tengah scene; teks dari locale dirender
    # di sini sebagai contoh — di game dirender kode, bukan dibakar ke aset.
    if status_board:
        board = Image.open(f"{A}/ui-papan-status.png").convert("RGBA")
        bw = 540
        bh = int(board.height * bw / board.width)
        bx, by = (W - bw) // 2, 150
        img.alpha_composite(board.resize((bw, bh), Image.LANCZOS), (bx, by))
        bd = ImageDraw.Draw(img)
        scale = bw / board.width
        for label, cy, size, color in [
                ("Papan Status", 87, 36, YELLOW),       # intro.speaker.status_board
                ("Job: Porter — Lv.0", 200, 46, WHITE)]:  # intro.ch7.status_board
            font = ImageFont.truetype(FONT_B, int(size * scale))
            tw = bd.textlength(label, font=font)
            bd.text((bx + (bw - tw) / 2, by + cy * scale - font.size / 2),
                    label, font=font, fill=color + (255,))

    overlay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)

    # Bar judul atas + tombol Menu (mengikuti preview v12)
    rounded(d, (18, 22, 512, 76), 27, fill=(14, 12, 42, 205), outline=GOLD + (255,), width=2)
    title_font = ImageFont.truetype(FONT, 25)
    while d.textlength(title, font=title_font) > 452 and title_font.size > 18:
        title_font = ImageFont.truetype(FONT, title_font.size - 1)
    d.text((38, 36), title, font=title_font, fill=WHITE + (255,))
    rounded(d, (528, 22, 702, 76), 27, fill=(14, 12, 42, 225), outline=GOLD + (255,), width=2)
    d.text((566, 35), "× Menu", font=ImageFont.truetype(FONT_B, 27), fill=WHITE + (255,))

    # Kotak dialog bawah: scene terbuka di atasnya (+-2/3 layar)
    box = (24, 856, 696, 1216)
    rounded(d, box, 26, fill=BOX_FILL, outline=GOLD + (255,), width=3)
    img.alpha_composite(overlay)
    d = ImageDraw.Draw(img)

    # Bust kecil di sudut kotak + label nama kuning di bawahnya.
    # bust_path None = panel narasi/papan status: teks lebar penuh, tanpa bust.
    bust_size = 158
    pad = 26
    if bust_path is None:
        text_x0, text_x1 = box[0] + pad, box[2] - pad
    elif side == "kiri":
        bx = box[0] + pad
        text_x0, text_x1 = bx + bust_size + 24, box[2] - pad
    else:
        bx = box[2] - pad - bust_size
        text_x0, text_x1 = box[0] + pad, bx - 24
    if bust_path is not None:
        by = box[1] + pad
        bust = Image.open(bust_path).convert("RGB").resize((bust_size, bust_size), Image.LANCZOS)
        img.paste(bust, (bx, by))
        d.rounded_rectangle((bx, by, bx + bust_size, by + bust_size), radius=14,
                            outline=GOLD + (255,), width=3)
        name_font = ImageFont.truetype(FONT_B, 27)
        while d.textlength(name, font=name_font) > bust_size + 16 and name_font.size > 18:
            name_font = ImageFont.truetype(FONT_B, name_font.size - 1)
        nw = d.textlength(name, font=name_font)
        d.text((bx + (bust_size - nw) / 2, by + bust_size + 10), name,
               font=name_font, fill=YELLOW + (255,))

    # Teks dialog: wrap ke lebar aman; font menyusut otomatis untuk baris
    # panjang (>~140 karakter) agar tidak tembus panel (spesifikasi Ganjar).
    max_w = text_x1 - text_x0
    text_top = box[1] + pad + 4
    text_bottom_limit = box[3] - 78  # ruang baris Panel/tombol
    for font_size in (33, 31, 29, 27):
        text_font = ImageFont.truetype(FONT, font_size)
        line_h = int(font_size * 1.33)
        lines, cur = [], ""
        for word in text.split():
            trial = f"{cur} {word}".strip()
            if d.textlength(trial, font=text_font) <= max_w:
                cur = trial
            else:
                lines.append(cur)
                cur = word
        if cur:
            lines.append(cur)
        if text_top + len(lines) * line_h <= text_bottom_limit:
            break
    assert text_top + len(lines) * line_h <= text_bottom_limit, (
        f"{fname}: teks {len(lines)} baris tembus panel")
    for i, line in enumerate(lines):
        d.text((text_x0, text_top + i * line_h), line, font=text_font, fill=WHITE + (255,))

    # Baris bawah: Panel x/y + tombol Lewati/Lanjut
    d.text((box[0] + pad, box[3] - 56), panel_label,
           font=ImageFont.truetype(FONT, 25), fill=WHITE + (255,))
    rounded(d, (356, box[3] - 66, 498, box[3] - 16), 25,
            fill=(70, 66, 96, 255), outline=GOLD + (255,), width=2)
    d.text((388, box[3] - 56), "Lewati", font=ImageFont.truetype(FONT, 26), fill=WHITE + (255,))
    rounded(d, (510, box[3] - 66, 672, box[3] - 16), 25,
            fill=(110, 44, 160, 255), outline=GOLD + (255,), width=2)
    d.text((538, box[3] - 56), "Lanjut ▶", font=ImageFont.truetype(FONT_B, 26), fill=WHITE + (255,))

    out = os.path.join(OUT, fname)
    img.convert("RGB").save(out)
    print(f"{fname}: font {font_size}px, {len(lines)} baris teks, muat (batas bawah teks y="
          f"{text_top + len(lines) * line_h} <= {text_bottom_limit})")


if __name__ == "__main__":
    for panel in PANELS:
        render(*panel[:8], **(panel[8] if len(panel) > 8 else {}))
