# Penalty Save: 

## ECE 287 final project.

##A soccer penalty game on the DE1-SoC board, written in Verilog. User plays goalie. The computer shoots left, middle or right and you dive to block it. 2-player mode available

##Demo video: (YouTube link here)

##The full in-depth report is in the Wiki.

## Game Rules:
-Each game is 5 kicks.

-The shot direction is random (left, middle or right).

-You can only dive while the ball is in the air, and only once per kick.

-If the ball hits the goalie it's a save. If it reaches the net it's a goal.

-Every kick is faster than the last one.

-After 5 kicks the game ends. HEX0 keeps your best score until the board is turned off.

## Controls:
-KEY1 = start / play again

-KEY3 = dive left

-KEY0 = dive right

-SW0 = reset (keep it down to play and to turn on the screen)

-SW1 = 2 player mode. A friend aims with SW9 (left) or SW8 (right) (if bioth are turned on it will go middle everytime)

-HEX5-HEX4 show the round, HEX3-HEX1 show saves - goals, HEX0 shows best score. LEDR8-LEDR4 show which kicks you saved.

## Prerequisites:
-DE1-SoC board (5CSEMA5F31C6) with power and USB cable

-Quartus Prime Lite

-VGA monitor and VGA cable

## Setup and Installation: (Please try this out and comment)
-Download or clone this repo.

-Open penalty_save.qpf in Quartus(click all files in the bottom right if you do not see it). The pins and files should already be set up.

-Click Processing > Start Compilation.

-Plug in the board and turn it on if not on already.

-Open Tools > Programmer. Set Hardware Setup to DE-SoC 

-Click Auto Detect and pick 5CSEMA5. Click the second device, then Change File and pick output_files/penalty_save.sof.

-Check Program/Configure and click Start.

-Plug the VGA cable into the monitor, put SW0 down and press KEY1 and enjoy!
