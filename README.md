# 🎮 Super Mario Bros – Assembly Game

**Ayoob Haroon**
**Roll Number:** 20I-0777
**Course:** Computer Organization & Assembly Language
**Year:** 2024

![Status](https://img.shields.io/badge/Status-Complete-green)
![Language](https://img.shields.io/badge/Language-Assembly-blue)
![Compiler](https://img.shields.io/badge/Compiler-MASM-orange)
![Platform](https://img.shields.io/badge/Platform-Windows-lightgrey)

A fully functional **Super Mario Bros** game developed entirely in **MASM Assembly Language** using the **Irvine32** library. The game features **two complete levels**, classic Mario-style mechanics, and **roll number–based customization**.

---

## ✨ Features

### ✅ Core Gameplay

* Two complete levels: **Grassland Adventure** and **Castle Boss Level**
* Smooth movement: left/right and variable jump height
* Collision detection with coins, enemies, and boss
* Scoring system for all actions
* Life system with **3 lives** and respawn
* Timer system with **400-second countdown**

---

## 🎯 Roll Number Customization (20I-0777)

**Fire Master Mario (Last digit = 7)**

* 🔥 Starts with **Fire Flower** ability
* 🔵 **Blue fireballs** instead of red
* 🟢 **Green shirt Mario** (odd roll number feature)
* ❄️ **Ice Flower** power-up included

---

## 🌟 Free Creative Feature

### Dynamic Weather System

* 🌧️ Rain and snow effects
* 🎲 Random weather changes
* 👁️ Reduced visibility affecting gameplay

---

## 🎮 Controls

| Key       | Action            |
| --------- | ----------------- |
| A / D     | Move Left / Right |
| W         | Short Jump        |
| W + Shift | Long Jump         |
| S         | Downward Movement |
| F         | Shoot Fireball    |
| P         | Pause Game        |
| X         | Exit to Menu      |
| ESC       | Quit Game         |

---

## 📋 How to Play

### Level 1: Grassland Adventure

* Move right through the level
* Collect coins (**+200 points** each)
* Defeat enemies by jumping or using fireballs
* Avoid enemy contact (lose a life if hit)
* Reach the flagpole at **X = 78**

### Boss Level: Castle Fortress

* Defeat **Bowser** with **6 fireball hits**
* Avoid touching Bowser (instant death)
* Navigate castle obstacles
* Rescue the Princess after victory

---

## 🛠️ Installation & Compilation

### Prerequisites

* Windows OS
* MASM Assembler
* Irvine32 Library

### Method 1: Command Line

```bash
ml /c /Zi /Fl /coff Main.asm
link /SUBSYSTEM:CONSOLE Main.obj Irvine32.lib
Main.exe
```

### Method 2: Batch File

Create **build.bat**:

```batch
@echo off
ml /c /Zi /Fl /coff Main.asm
if errorlevel 1 pause
link /SUBSYSTEM:CONSOLE Main.obj Irvine32.lib
if errorlevel 1 pause
Main.exe
```

### Method 3: Visual Studio

* Create a MASM project
* Add `Main.asm` to the project
* Link `Irvine32.lib`
* Build and Run

---

## 📊 Scoring System

| Action           | Points         |
| ---------------- | -------------- |
| Collect Coin     | +200           |
| Defeat Goomba    | +200           |
| Hit Bowser       | +1000          |
| Defeat Bowser    | +5000          |
| Level Completion | +2000          |
| Time Bonus       | Remaining × 50 |

---

## 🏗️ Project Structure

```
Main.asm
├── DATA SECTION
│   ├── Game Variables
│   ├── Player State
│   ├── Enemy Arrays
│   ├── Fireball System
│   └── Boss Data
├── PROCEDURES
│   ├── DrawHUD()
│   ├── DrawLevel()
│   ├── DrawPlayer()
│   ├── DrawEnemies()
│   ├── DoJump()
│   ├── UpdateFires()
│   ├── CheckCollisions()
│   ├── RunLevel1()
│   ├── RunBoss()
│   └── ShowTitle()
└── MAIN PROGRAM
```

---

## 🎨 Graphics & Display

| Character | Color   | Purpose  |
| --------- | ------- | -------- |
| M         | Green   | Mario    |
| G         | Brown   | Goomba   |
| o         | Yellow  | Coin     |
| *         | Blue    | Fireball |
| B         | Red     | Bowser   |
| =         | Green   | Ground   |
| P         | Magenta | Princess |
| A         | White   | Axe      |

---

## 🧠 Technical Highlights

### Collision Detection

```assembly
if (playerX == objectX && playerY == objectY)
    → Handle Collision
```

### Fireball System

* Up to **4 simultaneous fireballs**
* Blue fireballs (Fire Master mode)
* Eliminates enemies and damages boss

### Enemy AI

* Simple left-right patrol
* Array-based management (4 enemies)

### Boss Mechanics

* 6 HP health system
* Left-right oscillation
* Vulnerable to fireballs

---

## 📈 Learning Outcomes

* Assembly programming at scale
* Game physics and mechanics
* Text-based graphics with color
* Game state management
* Feature customization using logic

---

## 📁 Files

* `Main.asm` – Complete source code


---

## 👨‍💻 Developer

**Ayoob Haroon**
Roll Number: 20I-0777
Course: Computer Organization & Assembly Language

---

## 📜 License

Educational Use Only.
**Super Mario Bros** is a trademark of **Nintendo**.

---

## ⭐ Support

If you find this project interesting, give it a ⭐!

**Happy Gaming! 🎮** Press **'S'** to start your Mario adventure.

> "Programming isn't about what you know; it's about what you can figure out." – Chris Pine
