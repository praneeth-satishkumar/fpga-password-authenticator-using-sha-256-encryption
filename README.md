# FPGA Password Authentication System

This project implements a secure **password authentication system** on the **Basys 3 FPGA board**, with UART serial communication and visual feedback via LEDs connected through the PMOD header.

---

## 🛠 Features

✅ Set an initial password stored as a SHA-256 hash  
✅ Authenticate user input via serial UART  
✅ Lock the system after 3 failed attempts  
✅ Display status using LEDs and 7-segment display  
✅ Compatible with a Python host interface script  

---

## ⚙️ Hardware Requirements

- Digilent Basys 3 Board
- Breadboard
- Two LEDs (Red & Green)
- Two 220 Ω resistors
- Jumper wires

### PMOD JB Connections

| JB Pin | FPGA Pin | Function        |
|--------|----------|-----------------|
| JB1    | A14      | Red LED         |
| JB3    | A16      | Green LED       |

> **Tip:** Use current-limiting resistors in series with LEDs (220 Ω recommended).

**Example wiring:**  
![Breadboard Setup](./Circuit-Image-with-Connections.jpg)

---

## 🖥️ Host Software Requirements

- Python 3.x
- `pyserial` library (`pip install pyserial`)

---

## 📂 Project Files

- **Verilog Modules**
  - `sha256_core.v` – Computes SHA-256 hashes
  - `uart_rx.v` / `uart_tx.v` – UART receiver/transmitter
  - `baudrate_gen.v` – Generates baud ticks for 9600 baud
  - `fsm_controller.v` – Manages password input, comparison, and lockout
  - `bram.v` – Simple block RAM to store the hashed password
  - `lockout.v` – Tracks failed attempts and locks after 3 tries
  - `reset_button.v` – Debounced reset
  - `top.v` – Top-level module tying everything together
- **Python Script**
  - `uart_interface.py` – Command-line interface to set and verify passwords via serial port

---

## 🚀 Usage Instructions

### 1️⃣ Programming the FPGA

1. Open Vivado.
2. Create a project and add all Verilog sources.
3. Generate the bitstream.
4. Program the Basys 3 board.

---

### 2️⃣ Connecting LEDs

- Wire the Red LED between **JB1 (A14)** and GND.
- Wire the Green LED between **JB3 (A16)** and GND.
- Insert 220 Ω resistors in series.

---

### 3️⃣ Running the Python Interface

Make sure the board is connected to your PC over USB.

Edit `uart_interface.py` to set your COM port:
```python
PORT = "COM13"
BAUD_RATE = 9600
```
---

### Run:

python uart_interface.py

### Workflow:

1. Setup Password: Enter a password to hash and store.

2. Enter Password: Type passwords to authenticate.

3. The script shows:

  - Auth OK (green LED lights)

  - Wrong (red LED lights)

  - Locked (system locks after 3 failures)

---

## 🧩 System Overview

Modules:

 - fsm_controller orchestrates password setup, comparison, and UART responses.

 - sha256_core computes hashes.

 - uart_rx and uart_tx handle serial I/O.

 - bram saves the stored hash.

 - lockout counts failed attempts.

 - top instantiates and connects everything.

---

## 💡 Example Session

```python
Setup Password:
> abcd
Enter Password:
> test
Wrong
Try again...
> abcd
Auth OK
```
---

## 📝 License
MIT License. See LICENSE file for details.

🙏 Acknowledgments
This project demonstrates a complete FPGA-based authentication system combining digital design and Python scripting.

---
