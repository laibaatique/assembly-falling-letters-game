# Falling Letters Game (x86 Assembly)

A real-time console-based game implemented in x86 Assembly. The program uses hardware interrupts, direct video memory manipulation, and low-level input handling to simulate a falling letters game where the player catches letters using a movable box.

## Features

* Real-time gameplay using timer interrupt
* Keyboard interrupt handling (arrow keys)
* Direct video memory rendering (0xB800)
* Random letter generation
* Score tracking (caught vs missed)
* Game over condition after multiple misses

## Gameplay

* Letters fall from the top of the screen
* Player moves a box left/right using arrow keys
* Catch letters to increase score
* Missing letters increases miss count
* Game ends after reaching miss limit

## Concepts Used

* x86 Assembly Programming
* Interrupt Handling (INT 8 - Timer, INT 9 - Keyboard)
* Direct Memory Access (Video Memory)
* Low-Level I/O Operations
* Random Number Generation (LCG + BIOS Timer)
* Real-Time Game Loop

## How to Run

1. Assemble the code using an assembler (e.g., MASM/TASM)
2. Run in DOSBox or compatible emulator
3. Use arrow keys to control the box

## Output

* Animated falling letters
* Live score and missed count
* Game over screen

---

This project demonstrates low-level system programming and real-time interaction using assembly language.
