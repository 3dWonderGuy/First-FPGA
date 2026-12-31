# C17: Servo

**You will make:** the thumbwheel turns a servo motor. A button makes it swing by itself.

**You will learn:** how one wire can tell a motor which angle to go to.

!!! note "Test status"
    Run on a rev D board on 2026-12-30, **without a servo**. The thumbwheel, the display and
    the pulse numbers are right, and the pulse circuit was simulated. No motor has moved yet.

**You need:** a small hobby servo with three wires, such as an SG90.

## The idea

A servo is a motor that knows its own position. You send it a pulse 50 times a second.
**The length of the pulse is the angle:**

| Pulse | Position |
|---|---|
| 1000 us | One side |
| 1500 us | Middle |
| 2000 us | Other side |

Inside, a small circuit compares the pulse with the real position and turns the motor until
they match. If you push against it, it pushes back.

## Connect the servo

!!! warning "Turn the board off first, and check the wires"
    Power in the wrong place can destroy a servo.

| Pin on the board | What it is | Usual wire colour |
|---|---|---|
| 1 | Ground | Brown or black |
| 2 | Power | Red |
| 3 | Signal | Orange, yellow or white |

These pins are from the rev D [circuit drawing](https://www.realdigital.org/downloads/bfea4bfc8ec2d05539fc8e2fa9cd66aa.pdf), page 9. Look for the mark at pin 1 on the
board. Power is in the middle, so if you plug it in backwards the servo should only stay still.

**The power comes through jumper JP1.** Pin 1 is ground, pin 2 goes to the servos, and pin 3 is the board's
5 V. For one small servo, put the jumper on **pins 2 and 3**. With several servos, the
board may reset, because each can take 300 mA or more. Then use the extra power socket `EXTP`.

## Make it

Use the same clicks as [C1](01_buttons/README.md), steps 1 to 7:

| Box | Value |
|---|---|
| Name | `my_servo` |
| Platform | `starter_platform` |
| Source file | `~/fpga/c17_servo/main.c` |

```c
--8<-- "examples/c17_servo/main.c"
```

## What you should see

- The thumbwheel sets the angle. The display shows 0 to 180, and one LED moves along.
- **BTN0** swings from side to side by itself. **BTN1** switches the signal off and on.
- All four connectors do the same.

You can try all of this without a servo.

## Why it works

- **Why a pulse and not a voltage.** A voltage changes a little on its way through a wire. The
  length of a pulse does not.
- **Why a circuit makes the pulse.** 10 microseconds too long is about 2 degrees too far. If C were busy
  at the wrong moment, the servo would shake. The `servo_pwm` circuit is never busy.
- **Why small steps.** A jump from 0 to 180 makes the motor pull as much current as it can,
  and the board may reset.
- **Why the program starts at 1000 to 2000.** Not every servo can go further. Pushing against its
  end makes it hot. Try more in small steps.
- **Why the circuit has a limit too.** It never makes a pulse longer than 2500 us, even if C has a mistake.

## Now try this

1. Give each connector its own angle.
2. Combine it with [the digital level](09_level.md): keep an arm level while you tilt the board.
3. Move the servo from your phone, with [Bluetooth](12_bluetooth.md).

## If something goes wrong

| What you see | Fix |
|---|---|
| The angle changes, but the servo does not move | Check JP1 and the direction of the plug |
| The board restarts | The servo takes too much power. Use `EXTP` |
| It hums at one end | It is pushing against its stop. Bring `PULSE_MIN` and `PULSE_MAX` closer together |
| It turns without stopping | It is a "continuous rotation" servo: the pulse sets its speed |

## Read more (official)

- RealDigital: [Introduction to the board](https://www.realdigital.org/doc/30280f10e43c47ef6966d0f59a70bde9), about power and JP1
- RealDigital: [Circuit drawing of the board](https://www.realdigital.org/downloads/bfea4bfc8ec2d05539fc8e2fa9cd66aa.pdf), page 9

Next: [C18: Pmod connectors](18_pmod.md)
