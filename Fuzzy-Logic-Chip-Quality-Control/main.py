import os
import sys

import matplotlib
matplotlib.use("TkAgg")
import matplotlib.pyplot as plt
import numpy as np
import skfuzzy as fuzz
import skfuzzy.membership as mf

# data.txt, main.py'nin (exe'de exe dosyasinin) yaninda aranir; calisma klasoru fark etmez
base_dir = os.path.dirname(os.path.abspath(sys.executable if getattr(sys, "frozen", False) else __file__))


def load_data(path):
    rows = []
    with open(path, "r", encoding="utf-8-sig") as file:
        for line in file:
            parts = line.strip().split(",")
            try:
                rows.append((float(parts[0]), float(parts[1])))
            except (ValueError, IndexError):
                if line.strip():
                    print("Skipped invalid row:", line.strip())
    return rows


try:
    data_rows = load_data(os.path.join(base_dir, "data.txt"))
except (OSError, UnicodeDecodeError) as error:
    data_rows = []
    print("data.txt could not be read:", error)
if not data_rows:
    try:
        input("No data. Press Enter to exit.")
    except EOFError:
        pass
    sys.exit(1)

x_temp = np.arange(0, 101, 1)
x_firm = np.arange(0, 101, 1)
y_quality = np.arange(0, 101, 1)

temp_low = mf.trapmf(x_temp, [0, 0, 10, 40])
temp_med = mf.trimf(x_temp, [20, 50, 80])
temp_high = mf.trapmf(x_temp, [60, 90, 100, 100])

firm_low = mf.trimf(x_firm, [0, 0, 40])
firm_med = mf.trimf(x_firm, [30, 50, 70])
firm_high = mf.trimf(x_firm, [60, 100, 100])

quality_verylow = mf.trimf(y_quality, [0, 0, 25])
quality_bitlow = mf.trimf(y_quality, [0, 25, 50])
quality_middle = mf.trimf(y_quality, [25, 50, 75])
quality_bithigh = mf.trimf(y_quality, [50, 75, 100])
quality_veryhigh = mf.trimf(y_quality, [75, 100, 100])

fig, (ax0, ax1, ax2) = plt.subplots(nrows=3, figsize=(6, 10))
ax0.plot(x_temp, temp_low, 'r', linewidth=2, label='Low')
ax0.plot(x_temp, temp_med, 'g', linewidth=2, label='Medium')
ax0.plot(x_temp, temp_high, 'b', linewidth=2, label='High')
ax0.set_title('Temperature Resistance')
ax0.legend()

ax1.plot(x_firm, firm_low, 'r', linewidth=2, label='Low')
ax1.plot(x_firm, firm_med, 'g', linewidth=2, label='Medium')
ax1.plot(x_firm, firm_high, 'b', linewidth=2, label='High')
ax1.set_title('Firmness')
ax1.legend()

ax2.plot(y_quality, quality_verylow, 'r', linewidth=2, label='Very Low Quality')
ax2.plot(y_quality, quality_bitlow, 'g', linewidth=2, label='Bit Low Quality')
ax2.plot(y_quality, quality_middle, 'b', linewidth=2, label='Medium Quality')
ax2.plot(y_quality, quality_bithigh, 'y', linewidth=2, label='Bit High Quality')
ax2.plot(y_quality, quality_veryhigh, 'c', linewidth=2, label='Very High Quality')
ax2.set_title('Quality Levels')
ax2.legend()
plt.tight_layout()
plt.show()

while True:
    try:
        selection = input(f"Select Data Index (0-{len(data_rows) - 1}, q = quit): ").strip()
    except (EOFError, KeyboardInterrupt):
        break
    if selection.lower() == "q":
        break
    if not selection.isdecimal() or int(selection) >= len(data_rows):
        print("Invalid index.")
        continue
    input_temp, input_firm = data_rows[int(selection)]
    print(f"Data: [Temperature Resistance: {input_temp}\tFirmness: {input_firm}]")

    temp_fit_low = fuzz.interp_membership(x_temp, temp_low, input_temp)
    temp_fit_med = fuzz.interp_membership(x_temp, temp_med, input_temp)
    temp_fit_high = fuzz.interp_membership(x_temp, temp_high, input_temp)

    firm_fit_low = fuzz.interp_membership(x_firm, firm_low, input_firm)
    firm_fit_med = fuzz.interp_membership(x_firm, firm_med, input_firm)
    firm_fit_high = fuzz.interp_membership(x_firm, firm_high, input_firm)

    rule0 = np.fmin(np.fmax(temp_fit_med, firm_fit_med), quality_middle)
    rule1 = np.fmin(np.fmin(temp_fit_low, firm_fit_low), quality_verylow)
    rule2 = np.fmin(np.fmin(temp_fit_low, firm_fit_med), quality_verylow)
    rule3 = np.fmin(np.fmin(temp_fit_low, firm_fit_high), quality_bitlow)
    rule4 = np.fmin(np.fmin(temp_fit_med, firm_fit_low), quality_bitlow)
    rule5 = np.fmin(np.fmin(temp_fit_med, firm_fit_med), quality_middle)
    rule6 = np.fmin(np.fmin(temp_fit_med, firm_fit_high), quality_bithigh)
    rule7 = np.fmin(np.fmin(temp_fit_high, firm_fit_low), quality_bithigh)
    rule8 = np.fmin(np.fmin(temp_fit_high, firm_fit_med), quality_veryhigh)
    rule9 = np.fmin(np.fmin(temp_fit_high, firm_fit_high), quality_veryhigh)

    out_verylow = np.fmax(rule1, rule2)
    out_bitlow = np.fmax(rule3, rule4)
    out_middle = np.fmax(rule0, rule5)
    out_bithigh = np.fmax(rule6, rule7)
    out_veryhigh = np.fmax(rule8, rule9)

    result0 = np.zeros_like(y_quality)
    fig, ax3 = plt.subplots(figsize=(7, 4))
    ax3.fill_between(y_quality, result0, out_verylow, facecolor='r', alpha=0.7)
    ax3.plot(y_quality, quality_verylow, 'r', linestyle="--")
    ax3.fill_between(y_quality, result0, out_bitlow, facecolor='g', alpha=0.7)
    ax3.plot(y_quality, quality_bitlow, 'g', linestyle="--")
    ax3.fill_between(y_quality, result0, out_middle, facecolor='g', alpha=0.7)
    ax3.plot(y_quality, quality_middle, 'b', linestyle="--")
    ax3.fill_between(y_quality, result0, out_bithigh, facecolor='g', alpha=0.7)
    ax3.plot(y_quality, quality_bithigh, 'm', linestyle="--")
    ax3.fill_between(y_quality, result0, out_veryhigh, facecolor='g', alpha=0.7)
    ax3.plot(y_quality, quality_veryhigh, 'c', linestyle="--")
    ax3.set_title("Result")
    plt.tight_layout()
    plt.show()

    out_result = np.fmax(rule1, np.fmax(rule2, np.fmax(rule3, np.fmax(rule4, np.fmax(rule5, np.fmax(rule6, np.fmax(rule7, np.fmax(rule8, rule9))))))))
    if out_result.max() <= 0:
        print("No rule matched this data.")
        continue
    defuzzified = fuzz.defuzz(y_quality, out_result, 'centroid')
    result = fuzz.interp_membership(y_quality, out_result, defuzzified)
    print("Quality Value:", defuzzified)
    fig, ax4 = plt.subplots(figsize=(7, 4))
    ax4.plot(y_quality, quality_verylow, 'r', linewidth=0.5, linestyle='--')
    ax4.plot(y_quality, quality_bitlow, 'g', linewidth=0.5, linestyle='--')
    ax4.plot(y_quality, quality_middle, 'b', linewidth=0.5, linestyle='--')
    ax4.plot(y_quality, quality_bithigh, 'm', linewidth=0.5, linestyle='--')
    ax4.plot(y_quality, quality_veryhigh, 'c', linewidth=0.5, linestyle='--')
    ax4.fill_between(y_quality, result0, out_result, facecolor='Orange', alpha=0.7)
    ax4.plot([defuzzified, defuzzified], [0, result], 'k', linewidth=1.5, alpha=0.9)
    ax4.set_title('Defuzzification by Centroid')
    plt.tight_layout()
    plt.show()
