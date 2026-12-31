# C19: Gyroscope

**You will make:** the board measures how far you turned it on the table.

**You will learn:** how to get an angle from a speed, and why small errors grow.

!!! note "Test status"
    Run on a rev D board on 2026-12-30: a quarter turn shows about 90 or 270.
    At rest it drifted about 2 degrees in a few minutes.

## The idea

[The digital level](09_level.md) used gravity. That works for tilting, but turning
flat on a table does not change gravity at all. A **gyroscope** measures something else: how
**fast** you turn.

To get an angle, add up many small pieces: speed x time. If you turn 90 degrees a second for half a second,
you turned 45 degrees. We do this about 119 times a second.

## Make it

Use the same clicks as [C1](01_buttons/README.md), steps 1 to 7:

| Box | Value |
|---|---|
| Name | `my_gyro` |
| Platform | `starter_platform` |
| Source file | `~/fpga/c19_gyro/main.c` |

```c
--8<-- "examples/c19_gyro/main.c"
```

## What you should see

1. Keep the board still for the first two seconds.
2. Lay it flat and turn it a quarter of a circle. The display should show about **90** or **270**, depending on
   the direction.
3. Turn it back. It should come back close to **0**.
4. **BTN0** makes the current direction zero.

## Why it works

- **Why it measures an error first.** At rest, the sensor does not say 0. Ours said 151, more than 1 degree a
  second. Without the correction, the angle would run away by itself.
- **Why the angle still drifts.** The correction is never perfect, and every small error is added up too.
  After some minutes, the angle is off. This is called drift.
- **Why phones use both sensors.** The gyroscope is quick but drifts. Gravity does not drift, but it shakes.
  Together they are good. A compass does the same job for turning.
- **Why whole numbers and not `float`.** The angle is kept in millionths of a degree, so nothing gets rounded away
  when we add thousands of tiny pieces.
- **Why there is a limit.** We set the sensor to 245 degrees a second. If you turn faster, it misses some.

## Now try this

1. Let it lie still for five minutes. How far does it drift?
2. Let the [servo](17_servo.md) turn the other way, so an arm always points in the same direction.
3. Measure all three axes. X is at `0x18` and Y at `0x1A`.

## Read more (official)

- RealDigital: [The motion sensor on the Blackboard](https://www.realdigital.org/doc/7f359f787e945b7fcacd96a02ecde123), with its register list
- RealDigital: [The SPI bus](https://www.realdigital.org/doc/6c55fef7bba4a22ff35dce46a3c359af)
