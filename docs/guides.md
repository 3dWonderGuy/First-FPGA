# All project guides

| Guide | Made with | You see |
|---|---|---|
| [C1: Buttons and a colour LED](c/01_buttons/README.md) | C | LD8 changes colour |
| [C2: Talk to the board](c/02_keyboard.md) | C | Letters you type control the LEDs |
| [C3: Temperature](c/03_temperature.md) | C | The temperature on your computer |
| [C4: Thumbwheel](c/04_thumbwheel.md) | C | A bar of LEDs follows the wheel |
| [C5: Two things at once](c/05_timer.md) | C | LD0 blinks while the program is busy |
| [C6: Reaction game](c/06_reaction.md) | C | Your reaction time |
| [C7: Remember a number](c/07_save.md) | C | A number that survives power-off |
| [The starter circuit](starter/README.md) | Verilog and blocks | Connects most of the board to C |
| [C8: Switches and the display](c/08_switches.md) | C | Switches light LEDs, the display counts |
| [C9: Digital level](c/09_level.md) | C | Tilt the board: a light moves, the display shows degrees |
| [C10: Mix any colour](c/10_colour.md) | C | The thumbwheel chooses the colour of LD10 and LD11 |
| [C11: Wi-Fi scanner](c/11_scanner.md) | C | How many Wi-Fi networks are nearby |
| [C12: Messages from your phone](c/12_bluetooth.md) | C | Type on a phone, the display and LD10 change |
| [C13: Sound meter](c/13_sound.md) | C and a bigger circuit | LEDs jump with the noise in the room |
| [C14: A picture on a screen](c/14_hdmi.md) | C and a bigger circuit | Colour bars, then a square you move by tilting |
| [C15: Temperature logger](c/15_logger.md) | C and the file library | Temperatures saved to a file on an SD card |
| [C16: Music](c/16_music.md) | C and a bigger circuit | The switches play notes on the headphone output |
| [C17: Servo](c/17_servo.md) | C | The thumbwheel turns a motor |
| [C18: Pmod connectors](c/18_pmod.md) | C | Lights and buttons on plug-in modules, and a pin test |
| [C19: Gyroscope](c/19_gyro.md) | C | Shows how far you turned the board |
| [Full first project](gui_guide/README.md) | C and a drawn circuit | LD0 double flash |
| [Quick guide: ten LEDs](quick_guide/README.md) | C | LD0 and LD1 take turns |
| [V1: Switches to LEDs](verilog/01_switches.md) | Verilog | Start here for Verilog: write, simulate, build and load a circuit |
| [V2: Logic with switches](verilog/02_gates.md) | Verilog | Seven gates, each on its own light |
| [V3: The adder](verilog/03_adder.md) | Verilog | Adds two numbers from the switches |
| [V4: A blinking light](verilog/04_blink.md) | Verilog | The clock, counting time, and timing numbers |
| [V5: A button that counts](verilog/05_button.md) | Verilog | A clean button block for all later projects |
| [V6: Numbers on the display](verilog/06_display.md) | Verilog | Counts from 0 to 9999, with a display block to use again |
| [V7: The combination lock](verilog/07_lock.md) | Verilog | State machines: a circuit that does things in order |
| [V8: The reaction game](verilog/08_reaction.md) | Verilog | Your blocks together: how fast are you? |
| [V9: Fading lights](verilog/09_fade.md) | Verilog | Brightness, breathing and a rainbow, and how to make a slow circuit faster |
| [V10: The recorder](verilog/10_recorder.md) | Verilog | Memory: record a rhythm, or a button bounce in slow motion |
| [V11: Pong on a monitor](verilog/11_pong.md) | Verilog | A video game on HDMI, with no processor and no program |
| [V12: Your own photo](verilog/12_photo.md) | Verilog | A photo on HDMI, with switches as filters |
| [V13: Record your voice](verilog/13_voice.md) | Verilog | Record sound, see it on the monitor, play it slowly or backwards |
| [VC1: The FPGA joins the race](together/01_race.md) | Verilog and C | 16 workers against the processor: when is the FPGA faster? |
| [VC2: Flappy Bird](together/02_flappy.md) | Verilog and C | The FPGA draws, C plays by the rules, the SD card keeps the best score |
| Build Flappy Bird yourself: [1 picture](together/02a_picture.md), [2 wiring](together/02b_wiring.md), [3 game](together/02c_game.md) | Verilog and C | The same game in small steps, with every wire and every line explained |
| [D1: An adder from five gates](drawing/01_adder.md) | Drawing | Gates and wires in Vivado, without writing Verilog |
| [D2: Your own block, used four times](drawing/02_adder4.md) | Drawing | Pack gates into a block, copy it, and add two 4-bit numbers |
| [D3: A clock from finished blocks](drawing/03_clock.md) | Drawing | Minutes and seconds from ready-made counters, gates and your own display block |
| [D4: A light show from memory](drawing/04_show.md) | Drawing and C | C fills a memory with two doors, and a drawn circuit plays it alone |
| [Circuit logic](guide3_logic/README.md) | Verilog | 3 LEDs: one light moves |
| [Drawing a circuit](guide4_drawing/README.md) | Blocks | 4 LEDs count in binary |
| [Circuit and C together](guide5_circuit_and_c/README.md) | Verilog and C | 5 LEDs: slow, then fast |
| [Set up assembly, click by click](assembly/00_setup.md) | Assembly | Start here: which program to open, and every click up to a running program |
| [A1: Add two numbers](assembly/01_add.md) | ARM assembly | Nine instructions, and watching the processor think |
| [A2: Decide and repeat](assembly/02_count.md) | ARM assembly | Count button presses, and stop the program with a breakpoint |
| [A3: Functions and the stack](assembly/03_functions.md) | ARM assembly | Your own functions, and calling C from assembly |
| [A4: A race against the compiler](assembly/04_compiler.md) | Assembly and C | Which is faster? Measured in ticks, with a surprise |
| [Assembly](guide6_assembly/README.md) | ARM assembly | 6 LEDs: odd and even swap |

The source files are in
[examples](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples) and
[leds](https://github.com/3dWonderGuy/First-FPGA/tree/main/leds).
