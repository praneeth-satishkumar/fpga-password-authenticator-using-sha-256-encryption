import serial
import time

# COM port and baud rate
PORT = "COM13"
BAUD_RATE = 9600

# Open serial connection
try:
    ser = serial.Serial(PORT, BAUD_RATE, timeout=1)
    time.sleep(2)  # Give time for the connection to settle
except serial.SerialException as e:
    print(f"Failed to open serial port: {e}")
    exit()

def send_data(data_str):
    data_bytes = data_str.encode('utf-8')
    data_bytes += b'\x00' * (64 - len(data_bytes))  # pad with null bytes to 64
    ser.write(data_bytes)

def receive_response():
    response = ser.read(64)  # Read up to 64 bytes
    try:
        return response.decode('utf-8').strip('\x00\r\n')
    except UnicodeDecodeError:
        return "<Invalid UTF-8>"

# Step 1: Setup Password
print("Setup Password:")
password = input("> ")
send_data(password)

# Step 2: Wait for Enter Password prompt
time.sleep(2)
print("Enter Password:")
while True:
    entered = input("> ")
    send_data(entered)
    time.sleep(2)

    # Step 3: Receive feedback
    feedback = receive_response()
    if feedback.lower() != "wlocked":
        print(feedback)

        if feedback.lower() == "auth ok":
            print("Authentication successful!")
            break
        else:
            print("Try again...")
    else:
        print("Locked")
        print("System locked after 3 failed attempts.")
        break

# Close serial connection
ser.close()
