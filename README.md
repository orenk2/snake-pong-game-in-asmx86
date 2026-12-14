# Snake & Pong in x86 Assembly (TASM)

Two classic arcade games, **Snake** and **Pong**, written entirely in x86 Assembly using TASM.
Built as a school project about low-level programming and how the CPU, memory, and I/O work under the hood.

## Games

- **Snake** - Guide the snake, collect food, and grow without hitting the walls or yourself.
- **Pong** - A classic two-paddle game where you keep the ball in play and score points with a friend.

## Technologies

- Language: x86 Assembly (16-bit)
- Assembler: TASM (Turbo Assembler)
- Linker: TLINK
- Environment: DOS / DOSBox

## What I Learned

- Working directly with registers, the stack, and memory segments
- Handling keyboard input and interrupts
- Drawing to the screen at a low level
- Structuring a program using procedures and macros
- Debugging at the instruction level

## How to Run

1. Install [DOSBox](https://www.dosbox.com/) and make sure TASM and TLINK are available.
2. Clone the repository:
   git clone https://github.com/orenk2/snake-pong-game-in-asmx86-task.git
3. Mount the project folder in DOSBox, then assemble and link:
 - cycles = max
 - tasm /zi snake3.asm
 - tlink /v snake3.obj
 - snake3.exe
5. Do the same for `pong.asm`.

## Controls

**Snake:** W,A,S,D and the arrows and q to exit
**Pong:** W/S for the left side player and arrow up and down for the right side player

## Author

Oren Kapon
