walker init_hotel {
    can start;
    has rooms = [];
    has guests = [];

    rooms += spawn node, {"type": "room", "number": 101, "status": "available"};
    rooms += spawn node, {"type": "room", "number": 102, "status": "available"};
    rooms += spawn node, {"type": "room", "number": 103, "status": "available"};

    std.out("Hotel initialized with 3 rooms.");
}

walker check_in(name: str, room_number: int) {
    can start;
    for r in root.rooms {
        if r.number == room_number {
            if r.status == "available" {
                g = spawn node, {"type": "guest", "name": name, "status": "checked_in"};
                root.guests += g;
                r.status = "occupied";
                r.guest = name;
                std.out(name + " checked into room " + str(room_number));
            } else {
                std.out("Room " + str(room_number) + " is not available.");
            }
            return;
        }
    }
    std.out("Room not found!");
}

walker check_out(name: str) {
    can start;
    for g in root.guests {
        if g.name == name and g.status == "checked_in" {
            for r in root.rooms {
                if "guest" in r and r.guest == name {
                    r.status = "available";
                    del r.guest;
                    g.status = "checked_out";
                    std.out(name + " checked out from room " + str(r.number));
                    return;
                }
            }
        }
    }
    std.out("Guest not found or already checked out!");
}

walker show_status {
    can start;
    std.out("=== HOTEL STATUS ===");
    std.out("Rooms:");
    for r in root.rooms {
        std.out("Room " + str(r.number) + ": " + r.status);
    }
    std.out("Guests:");
    for g in root.guests {
        std.out(g.name + ": " + g.status);
    }
    std.out("====================");
}

# --- Entry Walker ---
walker hotel_cli {
    can start;

    spawn init_hotel();

    # Because Jac doesn’t have std.in() or dynamic loops,
    # we simulate the CLI by calling each action manually here.
    std.out("Simulated CLI Mode:");
    spawn check_in(name="John Doe", room_number=101);
    spawn show_status();
    spawn check_out(name="John Doe");
    spawn show_status();
}