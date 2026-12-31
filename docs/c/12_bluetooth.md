# C12: Messages from your phone

**You will make:** type on your phone, and the board reacts. A number appears on the
display, and `red`, `green`, `blue` or `off` changes LD10.

**You will learn:** how Bluetooth Low Energy works, and how a program reacts to
things that happen whenever they like.

!!! note "Test status"
    Tested on a rev D board on 2026-12-30 with a laptop playing the phone. It
    connected, sent messages, left and came back, and the display and LD10 got the
    right values. A number sent from a real phone also appeared on the display.

## The idea

Bluetooth Low Energy is not like a phone call. It is more like a **wall of mailboxes**:

1. The board shouts its name a few times a second. This is **advertising**.
2. A phone hears it and connects.
3. The phone finds a list of mailboxes, called **characteristics**. Each has a
   number and rules: read only, write only, or "tell me when it changes".
4. The phone puts a message in one, and the board is told.

**Why so indirect?** Radios use a lot of power. With mailboxes, both sides can keep
the radio off most of the time and only wake up to check.

## Make it

You need the platform from [the starter circuit](../starter/README.md). Then use
the same clicks as [C1](01_buttons/README.md), steps 1 to 7:

| Box | Value |
|---|---|
| Name | `my_bluetooth` |
| Platform | `starter_platform` |
| Source file | `~/fpga/c12_bluetooth/main.c` |

Wait for `Ready` in the **/dev/ttyUSB1** tab.

## Use your phone

You need a free app that can write to Bluetooth mailboxes, such as **nRF Connect**
by Nordic Semiconductor. Its buttons may look a little different from this:

1. Scan, find **Blackboard** and tap **Connect**. LD0 turns on.
2. Open the service with **A002** in its number.
3. Find the characteristic with **C304** and tap the **up arrow** (write).
4. Choose **Text** or **UTF-8**, not hex. Type `1234` and send it.
5. Try `green`, then `off`. Use small letters.

**Do not use the phone's own Bluetooth settings.** They are for headphones and
keyboards, and do not show mailboxes.

## The code

```c
--8<-- "examples/c12_bluetooth/main.c"
```

## Why it works

- **Why `+WRITE:0,1,3,,5,hello`.** That is how the module reports a message:
  connection, service, mailbox, an empty place, length, text. Counting five commas
  finds the text.
- **Why C304.** The module's old software has several mailboxes. In our test C302
  delivered longer messages but told the sender they had failed. C304 did it properly.
- **Why the name is in hex.** The advertisement is raw bytes. Each part starts with
  its length and its type, so any phone can skip the parts it does not know.
- **Why become visible again.** The module stops advertising when someone connects.
  Without this step, the board could be used only once.
- **Why check the message.** It comes from outside, so it can be anything. The
  program only acts on words and numbers it expects. `99999` is ignored.

!!! warning "There is no password"
    Anyone nearby can connect while this runs. That is fine for a light. Do not
    control a door or a heater like this.

## Now try this

1. Add `yellow` and `purple`.
2. Let `up` and `down` change the number on the display.
3. Make a message set the light's brightness.

## If something goes wrong

| What you see | Fix |
|---|---|
| "Bluetooth did not start" | Run it again |
| The phone does not find it | Someone may be connected already: look at LD0 |
| Connected, but nothing happens | Use C304, send as text, and small letters |
| A Linux laptop connects, then drops | We saw this with the laptop's own Bluetooth service and this old module. A phone worked |

## Read more (official)

- Espressif: [Bluetooth LE commands](https://docs.espressif.com/projects/esp-at/en/latest/esp32/AT_Command_Set/BLE_AT_Commands.html), for newer software, so some differ
- RealDigital: [The UART controller](https://www.realdigital.org/doc/ef3498f424aaa1b20b5199907ba12b4c), the link to the module

Next: [C13: Sound meter](13_sound.md)
