"""
COMP337 Term Project - Part 1
Hotel Reception Management (Python + MySQL)

Requirements:  pip install mysql-connector-python
Run:           python hotel_app.py
"""

import sys
from datetime import datetime

import mysql.connector
from mysql.connector import Error

# ---------------------------------------------------------------
# Connection settings - change the password to your own
# ---------------------------------------------------------------
DB_CONFIG = {
    "host": "localhost",
    "port": 3306,
    "user": "root",
    "password": "12345",
    "database": "hotel_reception",
    "charset": "utf8mb4",
}


# ---------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------
def get_connection():
    """Open a connection. Returns None if it fails."""
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        if conn.is_connected():
            return conn
    except Error as e:
        print(f"[ERROR] Could not connect to the database: {e}")
    return None


def fetch_all(conn, sql, params=None):
    """Run a SELECT and return the rows as a list of dicts."""
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute(sql, params or ())
        return cursor.fetchall()
    finally:
        cursor.close()  # always release the cursor


def print_table(rows):
    """Print rows (list of dicts) as an aligned text table."""
    if not rows:
        print("  (no rows)")
        return
    headers = list(rows[0].keys())
    widths = {h: max(len(h), *(len(str(r[h])) for r in rows)) for h in headers}
    print(" | ".join(h.ljust(widths[h]) for h in headers))
    print("-+-".join("-" * widths[h] for h in headers))
    for r in rows:
        print(" | ".join(str(r[h]).ljust(widths[h]) for h in headers))
    print(f"({len(rows)} row(s))")


def read_int(prompt):
    while True:
        try:
            return int(input(prompt).strip())
        except ValueError:
            print("  Please enter a number.")


def read_date(prompt):
    while True:
        try:
            return datetime.strptime(input(prompt).strip(), "%Y-%m-%d").date()
        except ValueError:
            print("  Invalid date. Use the format YYYY-MM-DD.")


# ---------------------------------------------------------------
# 1) SELECT with JOINs (no user input)
# ---------------------------------------------------------------
def list_reservations(conn):
    sql = """
        SELECT r.reservation_id AS id,
               CONCAT(g.first_name, ' ', g.last_name) AS guest,
               rm.room_number AS room,
               rt.type_name   AS type,
               r.check_in_date  AS check_in,
               r.check_out_date AS check_out,
               r.status
        FROM reservations r
        JOIN guests g      ON r.guest_id = g.guest_id
        JOIN rooms rm      ON r.room_id  = rm.room_id
        JOIN room_types rt ON rm.type_id = rt.type_id
        ORDER BY r.check_in_date, r.reservation_id
    """
    try:
        print_table(fetch_all(conn, sql))
    except Error as e:
        print(f"[ERROR] Query failed: {e}")


# ---------------------------------------------------------------
# 2) Parameterized SELECT queries (user input)
# ---------------------------------------------------------------
def search_guests(conn):
    term = input("Last name (or part of it): ").strip()
    sql = """
        SELECT guest_id, first_name, last_name, phone, email
        FROM guests
        WHERE last_name LIKE %s
        ORDER BY last_name
    """
    try:
        print_table(fetch_all(conn, sql, (f"%{term}%",)))
    except Error as e:
        print(f"[ERROR] Query failed: {e}")


def available_rooms(conn):
    check_in = read_date("Check-in  date (YYYY-MM-DD): ")
    check_out = read_date("Check-out date (YYYY-MM-DD): ")
    if check_out <= check_in:
        print("  Check-out must be after check-in.")
        return
    sql = """
        SELECT rm.room_id, rm.room_number, rt.type_name AS type,
               rt.capacity, rt.price_per_night
        FROM rooms rm
        JOIN room_types rt ON rm.type_id = rt.type_id
        WHERE rm.status <> 'maintenance'
          AND rm.room_id NOT IN (
                SELECT room_id FROM reservations
                WHERE status IN ('booked', 'checked_in')
                  AND check_in_date  < %s
                  AND check_out_date > %s)
        ORDER BY rm.room_number
    """
    try:
        print_table(fetch_all(conn, sql, (check_out, check_in)))
    except Error as e:
        print(f"[ERROR] Query failed: {e}")


# ---------------------------------------------------------------
# 3) INSERT operations
# ---------------------------------------------------------------
def add_guest(conn):
    first = input("First name: ").strip()
    last = input("Last name : ").strip()
    phone = input("Phone     : ").strip()
    email = input("E-mail    : ").strip()
    id_no = input("ID / passport no: ").strip()
    sql = """
        INSERT INTO guests (first_name, last_name, phone, email, id_number)
        VALUES (%s, %s, %s, %s, %s)
    """
    cursor = conn.cursor()
    try:
        cursor.execute(sql, (first, last, phone, email, id_no))
        conn.commit()
        print(f"  Guest added with ID {cursor.lastrowid}.")
    except Error as e:
        conn.rollback()
        print(f"[ERROR] Guest could not be added: {e}")
    finally:
        cursor.close()


def make_reservation(conn):
    guest_id = read_int("Guest ID : ")
    room_id = read_int("Room ID  : ")
    staff_id = read_int("Staff ID : ")
    check_in = read_date("Check-in  date (YYYY-MM-DD): ")
    check_out = read_date("Check-out date (YYYY-MM-DD): ")
    num_guests = read_int("Number of guests: ")

    if check_out <= check_in:
        print("  Check-out must be after check-in.")
        return

    cursor = conn.cursor(dictionary=True)
    try:
        # room exists? capacity ok?
        cursor.execute(
            """SELECT rm.status, rt.capacity, rt.price_per_night
               FROM rooms rm JOIN room_types rt ON rm.type_id = rt.type_id
               WHERE rm.room_id = %s""",
            (room_id,),
        )
        room = cursor.fetchone()
        if room is None:
            print("  No such room.")
            return
        if room["status"] == "maintenance":
            print("  This room is under maintenance.")
            return
        if num_guests > room["capacity"]:
            print(f"  Room capacity is {room['capacity']}.")
            return

        # date overlap check
        cursor.execute(
            """SELECT COUNT(*) AS cnt FROM reservations
               WHERE room_id = %s AND status IN ('booked', 'checked_in')
                 AND check_in_date < %s AND check_out_date > %s""",
            (room_id, check_out, check_in),
        )
        if cursor.fetchone()["cnt"] > 0:
            print("  The room is already reserved for these dates.")
            return

        cursor.execute(
            """INSERT INTO reservations
               (guest_id, room_id, staff_id, check_in_date, check_out_date, num_guests)
               VALUES (%s, %s, %s, %s, %s, %s)""",
            (guest_id, room_id, staff_id, check_in, check_out, num_guests),
        )
        conn.commit()
        nights = (check_out - check_in).days
        total = nights * room["price_per_night"]
        print(f"  Reservation {cursor.lastrowid} created: {nights} night(s), "
              f"estimated total {total:.2f} TL.")
    except Error as e:
        conn.rollback()
        print(f"[ERROR] Reservation could not be created: {e}")
    finally:
        cursor.close()


# ---------------------------------------------------------------
# 4) UPDATE operations
# ---------------------------------------------------------------
def check_out_guest(conn):
    res_id = read_int("Reservation ID to check out: ")
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute(
            "SELECT room_id, status FROM reservations WHERE reservation_id = %s",
            (res_id,),
        )
        res = cursor.fetchone()
        if res is None:
            print("  No such reservation.")
            return
        if res["status"] != "checked_in":
            print(f"  Cannot check out: current status is '{res['status']}'.")
            return

        # both updates succeed or neither does
        cursor.execute(
            "UPDATE reservations SET status = 'checked_out' WHERE reservation_id = %s",
            (res_id,),
        )
        cursor.execute(
            "UPDATE rooms SET status = 'available' WHERE room_id = %s",
            (res["room_id"],),
        )
        conn.commit()
        print("  Check-out completed. The room is available again.")
    except Error as e:
        conn.rollback()
        print(f"[ERROR] Check-out failed: {e}")
    finally:
        cursor.close()


def cancel_reservation(conn):
    res_id = read_int("Reservation ID to cancel: ")
    cursor = conn.cursor()
    try:
        cursor.execute(
            """UPDATE reservations SET status = 'cancelled'
               WHERE reservation_id = %s AND status = 'booked'""",
            (res_id,),
        )
        conn.commit()
        if cursor.rowcount == 0:
            print("  Nothing cancelled (reservation not found or not in 'booked' status).")
        else:
            print("  Reservation cancelled.")
    except Error as e:
        conn.rollback()
        print(f"[ERROR] Cancellation failed: {e}")
    finally:
        cursor.close()


# ---------------------------------------------------------------
# Menu
# ---------------------------------------------------------------
MENU = """
===== HOTEL RECEPTION =====
1) List all reservations
2) Search guests by last name
3) Find available rooms for a date range
4) Add a new guest
5) Make a reservation
6) Check out a guest
7) Cancel a reservation
0) Exit
"""

ACTIONS = {
    "1": list_reservations,
    "2": search_guests,
    "3": available_rooms,
    "4": add_guest,
    "5": make_reservation,
    "6": check_out_guest,
    "7": cancel_reservation,
}


def main():
    conn = get_connection()
    if conn is None:
        sys.exit(1)
    print(f"Connected to MySQL server {conn.get_server_info()} "
          f"(database: {DB_CONFIG['database']})")

    try:
        while True:
            print(MENU)
            choice = input("Your choice: ").strip()
            if choice == "0":
                break
            action = ACTIONS.get(choice)
            if action is None:
                print("  Invalid choice.")
                continue
            action(conn)
    except KeyboardInterrupt:
        print("\nInterrupted.")
    finally:
        conn.close()  # always release the connection
        print("Connection closed. Goodbye!")


if __name__ == "__main__":
    main()