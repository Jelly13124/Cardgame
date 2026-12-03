"""The two Bureau HUDs use one small, padded atlas of original console symbols."""
from pathlib import Path


INK = "#10192f"
MILK = "#fff2db"
MINT = "#90f1c7"

# Payroll chip: a keyed left edge, one clipped corner and a mint read slit.
# The standalone inventory/reward PNG and both HUDs use this same drawing.
SCRIP_CHIP = f'''<g transform="rotate(-13 32 32)" stroke="{INK}" stroke-width="2.7"
    stroke-linecap="round" stroke-linejoin="round">
  <path fill="#b87828" stroke-width="3.4" d="M8 18 Q8 15 11 15 L42 15 55 27
    57 32 57 47 Q57 50 54 51 L14 51 Q11 51 10 48 L8 43 8 39
    14 39 14 35 8 35 8 29 14 29 14 25 8 25Z"/>
  <path fill="#ffca52" d="M8 16 Q8 13.5 11 13.5 Q26 13 42 13.5 L55 25.5
    55 43 Q55 46 52 46.5 Q32 47 11 46.5 Q8 46.5 8 44 L8 39
    14 39 14 34 8 34 8 29 14 29 14 24 8 24Z"/>
  <path fill="#85efcb" d="M26 23.5 Q26 22.5 27.5 22.5 L42 22.5 46 26
    45.5 28.5 27.5 28.5 Q26 28.5 26 27Z"/>
</g>'''

# Each 64-unit tile has transparent clearance on all sides. Room glyphs are
# white masks, so the same picture can use cream ink at rest and navy on mint.
SYMBOLS = {
    "caps": SCRIP_CHIP,
    "scrap": f'''<g stroke="{INK}" stroke-width="2.6" stroke-linejoin="round">
      <path fill="#9298b4" d="M6 29 18 23 21 15 36 12 43 19 56 23 60 34 55 47 39 50 29 46 17 51 5 44 3 37Z"/>
      <path fill="#c4c9dc" d="m6 29 12-6 3-8 15-3 7 7 12 4-9 7-11-1-7 9-15 1-9-2Z"/>
      <path fill="none" stroke-width="2.1" d="m29 46 6-8-1-9m12 1 8 2m-32-8 6-2"/></g>''',
    "medical": '''<path fill="white" fill-rule="evenodd" d="M20 17v-3q0-7 7-7h11q7 0 7 7v3h8q6 0 6 7v25q0 6-7 6H12q-7 0-7-6V24q0-7 7-7zm5 0h15v-3q0-2-3-2h-9q-3 0-3 2zm3 10v6h-7v7h7v7h8v-7h7v-7h-7v-6z"/>''',
    "shop": '''<path fill="white" fill-rule="evenodd" d="M12 10h40l8 13v6q0 5-5 7v18H9V36q-5-2-5-7v-6zm1 25v14h10V37h13v12h14V36q-5 0-8-4-5 7-11 0-6 7-12 0-2 3-6 3z"/>''',
    "bridge": '''<g fill="none" stroke="white" stroke-width="4.5" stroke-linecap="round">
      <circle cx="32" cy="32" r="18"/><circle cx="32" cy="32" r="4" fill="white"/>
      <path d="M32 5v23m0 8v23M5 32h23m8 0h23M13 13l16 16m6 6 16 16m0-38L35 29m-6 6L13 51"/></g>''',
    "workshop": '''<path fill="white" fill-rule="evenodd" d="M40 7a15 15 0 0 0-15 19L7 44q-5 5 1 11 5 5 11-1l18-19A15 15 0 0 0 56 15l-9 10-8-2-2-7 10-9q-4-1-7 0zM12 48a2.7 2.7 0 1 1 0 5.4 2.7 2.7 0 0 1 0-5.4z"/>''',
    "storage": '''<path fill="white" d="M22 7h20q2 0 2 2v18H20V9q0-2 2-2zm9 0v6h3V7zM6 31h22q2 0 2 2v19H4V33q0-2 2-2zm9 0v6h3v-6zm21 0h22q2 0 2 2v19H34V33q0-2 2-2zm9 0v6h3v-6z" fill-rule="evenodd"/>''',
    "settings": f'''<path fill="{MINT}" stroke="{INK}" stroke-width="2.5" stroke-linejoin="round" fill-rule="evenodd" d="M27 5h10l1.5 7q3 .7 5 2.5l6-3.5 7 7-4 6q1.5 2.4 2 5l7 1v9l-7 1q-1 3-2.5 5l3.5 5-7 7-5.5-3.5-5.5 2L36.5 61h-10L25 54.5l-5-2-5.5 3.5-7-7 4-5.5-2.5-5L3 37v-9l7-1q.6-3 2.5-5L9 16l7-7 6 4q2-1.3 4-2zm5 17a10 10 0 1 0 .1 20A10 10 0 0 0 32 22z"/>''',
    "heart": f'''<path stroke="{INK}" stroke-width="3" fill="#ff7158" d="M32 55C25 49 6 36 6 23 5 8 23 4 32 17 41 4 59 9 58 23 57 34 44 47 32 55Z"/>
      <path fill="none" stroke="#ffcbbb" stroke-width="3" stroke-linecap="round" d="M12 22q0-6 5-8"/>''',
    "deck": f'''<g stroke="{INK}" stroke-linejoin="round" stroke-width="2.8">
      <path fill="{MILK}" d="m21 12 35 4-5 40-35-4z"/><path fill="#e9ad87" d="m9 13 35-3 4 43-35 3z"/>
      <path fill="#ff7857" d="m14 8 33-3q2 0 2 3l4 45q0 3-3 3l-32 3q-2 0-2-3L12 12q0-4 2-4z"/>
      <path fill="none" stroke="{MILK}" stroke-width="2" d="m17 12 27-3 4 43-27 3z"/>
      <path fill="{MILK}" stroke-width="2" d="m32 20 3.4 6 7 .6-4.7 5.2 1 6.8-6-3.5-6.3 2.8 1.5-6.6-4.6-4.9 7-.8z"/></g>''',
    "timer": f'''<circle cx="32" cy="32" r="26" stroke="{INK}" stroke-width="3" fill="#ffca6b"/>
      <circle cx="32" cy="32" r="20" stroke="{INK}" stroke-width="2" fill="#ffe4a7"/>
      <path d="m32 17 .5 15 8-4" stroke="{INK}" stroke-width="3" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
      <circle cx="32" cy="32" r="2.6" fill="{INK}"/>''',
}


def build():
    tile = 96
    groups = [f'<g transform="translate({index * 64} 0)">{drawing}</g>'
              for index, drawing in enumerate(SYMBOLS.values())]
    atlas = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{len(groups) * tile}" '
             f'height="{tile}" viewBox="0 0 {len(groups) * 64} 64">\n'
             + "\n".join(groups) + "\n</svg>\n")
    target = Path(__file__).resolve().parents[2] / "run_system/assets/images/ui/topbar/bureau_symbols.svg"
    target.write_text(atlas, encoding="utf-8")


if __name__ == "__main__":
    build()
