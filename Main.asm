; Super Mario Game
; Ayoob Haroon (20i-0777)

INCLUDE Irvine32.inc

; --------------------
; Constants
; --------------------
MAX_X      EQU 79
MAX_Y      EQU 23

; Colors
BLACK      EQU 0
BLUE       EQU 1
GREEN      EQU 2
CYAN       EQU 3
RED        EQU 4
MAGENTA    EQU 5
BROWN      EQU 6
LIGHTGRAY  EQU 7
DARKGRAY   EQU 8
LIGHTBLUE  EQU 9
LIGHTGREEN EQU 10
LIGHTCYAN  EQU 11
LIGHTRED   EQU 12
PINK       EQU 13
YELLOW     EQU 14
WHITE      EQU 15

; --------------------
; Data
; --------------------
.data
title1      BYTE "  Hiiiiiii , WELCOME TO SUPER MARIO BROS  ",0
title2      BYTE "  My Name is Ayoob Haroon ,,, Roll: 20i-0777",0
menuHelp    BYTE "  Press S to Start  |  H High Score  |  X Exit",0
pressAny    BYTE "  Press any key to continue...",0

lblScore    BYTE "SCORE:",0
lblCoins    BYTE "COINS:",0
lblWorld    BYTE "WORLD:",0
lblTime     BYTE "TIME:",0
lblLives    BYTE "LIVES:",0

; Player state
playerX     DWORD 5
playerY     DWORD 20
playerChar  BYTE 'M'
playerColor BYTE LIGHTGREEN
playerLives DWORD 3
playerScore DWORD 0
playerCoins DWORD 0
playerWorld  DWORD 1
playerTime   DWORD 400

hasFire     DWORD 1            ; Fire Master Mario (my roll no ends with 7)
maxEnemies  DWORD 4
maxFires    DWORD 4

; Enemies (simple goombas)
enemyX      DWORD 28, 42, 56, 70
enemyY      DWORD 20, 20, 18, 20
enemyAlive  DWORD 1, 1, 1, 1

; Fireballs arrays
fireX       DWORD 0,0,0,0
fireY       DWORD 0,0,0,0
fireDir     DWORD 0,0,0,0   ; 1=right (we keep only right)
fireActive  DWORD 0,0,0,0

; Coins positions
coinX       DWORD 12,20,26,30,36,48,55,62
coinY       DWORD 18,18,18,18,18,16,16,16
coinAlive   DWORD 1,1,1,1,1,1,1,1
numCoins    DWORD 8

; Boss
bossX       DWORD 60
bossY       DWORD 18
bossHP      DWORD 6
bossAlive   DWORD 0

; temp
lastKey     BYTE 0

.code


;always DL=col, DH=row 


; --------------------
; Draw HUD
; --------------------
DrawHUD PROC
    ; Score
    mov dl, 1
    mov dh, 0
    call Gotoxy
    mov edx, OFFSET lblScore
    call WriteString
    mov eax, playerScore
    call WriteInt

    ; Coins
    mov dl, 18
    mov dh, 0
    call Gotoxy
    mov edx, OFFSET lblCoins
    call WriteString
    mov eax, playerCoins
    call WriteInt

    ; World
    mov dl, 34
    mov dh, 0
    call Gotoxy
    mov edx, OFFSET lblWorld
    call WriteString
    mov eax, playerWorld
    call WriteInt

    ; Time
    mov dl, 48
    mov dh, 0
    call Gotoxy
    mov edx, OFFSET lblTime
    call WriteString
    mov eax, playerTime
    call WriteInt

    ; Lives
    mov dl, 62
    mov dh, 0
    call Gotoxy
    mov edx, OFFSET lblLives
    call WriteString
    mov eax, playerLives
    call WriteInt

    ret
DrawHUD ENDP

; --------------------
; Draw ground (bottom row)
; --------------------
DrawLevel PROC
    call Clrscr
    mov ecx, 0
drawGroundLoop:
    cmp ecx, 80
    jge drawGroundDone
    mov dl, cl
    mov dh, MAX_Y
    call Gotoxy
    mov al, '='
    push eax                
    mov eax, LIGHTGREEN
    call SetTextColor
    pop eax                 
    call WriteChar
    inc ecx
    jmp drawGroundLoop
drawGroundDone:
    ret
DrawLevel ENDP

; --------------------
; Draw Player at playerX, playerY
; --------------------
DrawPlayer PROC
    mov eax, playerX
    mov ebx, playerY
    mov dl, al
    mov dh, bl
    call Gotoxy
    movzx eax, playerColor  ; color in EAX
    call SetTextColor
    mov al, playerChar
    call WriteChar
    ret
DrawPlayer ENDP

ErasePlayer PROC
    mov eax, playerX
    mov ebx, playerY
    mov dl, al
    mov dh, bl
    call Gotoxy
    mov al, ' '
    call WriteChar
    ret
ErasePlayer ENDP

; --------------------
; Draw enemies
; --------------------
DrawEnemies PROC
    mov ecx, 0
enDrawLoop:
    cmp ecx, maxEnemies
    jae enDrawDone
    mov eax, enemyAlive[ecx*4]
    cmp eax, 0
    je enNextDraw
    mov eax, enemyX[ecx*4]
    mov ebx, enemyY[ecx*4]
    mov dl, al
    mov dh, bl
    call Gotoxy
    mov eax, BROWN
    call SetTextColor
    mov al, 'G'
    call WriteChar
enNextDraw:
    inc ecx
    jmp enDrawLoop
enDrawDone:
    ret
DrawEnemies ENDP

; --------------------
; Update enemies: simple left movement and wrap
; --------------------
UpdateEnemies PROC
    mov ecx, 0
enUpdateLoop:
    cmp ecx, maxEnemies
    jae enUpdateDone
    mov eax, enemyAlive[ecx*4]
    cmp eax, 0
    je enNextUpdate
    mov eax, enemyX[ecx*4]
    sub eax, 1
    cmp eax, 2
    jge enStoreX
    mov eax, 78
enStoreX:
    mov enemyX[ecx*4], eax
enNextUpdate:
    inc ecx
    jmp enUpdateLoop
enUpdateDone:
    ret
UpdateEnemies ENDP

; --------------------
; Draw coins
; --------------------
DrawCoins PROC
    mov ecx, 0
coinDrawLoop:
    cmp ecx, numCoins
    jae coinDrawDone
    mov eax, coinAlive[ecx*4]
    cmp eax, 0
    je coinNext
    mov eax, coinX[ecx*4]
    mov ebx, coinY[ecx*4]
    mov dl, al
    mov dh, bl
    call Gotoxy
    mov eax, YELLOW
    call SetTextColor
    mov al, 'o'
    call WriteChar
coinNext:
    inc ecx
    jmp coinDrawLoop
coinDrawDone:
    ret
DrawCoins ENDP

; --------------------
; Spawn a fireball (from player) - simple right-only
; --------------------
SpawnFire PROC
    mov ecx, 0
findFire:
    cmp ecx, maxFires
    jae noFire
    mov eax, fireActive[ecx*4]
    cmp eax, 0
    jne incf
    ; use this slot
    mov dword ptr fireActive[ecx*4], 1
    mov eax, playerX
    mov fireX[ecx*4], eax
    mov eax, playerY
    mov fireY[ecx*4], eax
    mov dword ptr fireDir[ecx*4], 1
    ret
incf:
    inc ecx
    jmp findFire
noFire:
    ret
SpawnFire ENDP

; --------------------
; Update fires: move right, draw, collide with enemies/boss
; --------------------
UpdateFires PROC
    mov ecx, 0
firesLoop:
    cmp ecx, maxFires
    jae firesDone
    mov eax, fireActive[ecx*4]
    cmp eax, 0
    je nextFire
    ; move
    mov eax, fireX[ecx*4]
    add eax, 1
    mov fireX[ecx*4], eax
    ; if offscreen deactivate
    cmp eax, MAX_X
    jg deactivateFire
    ; draw fire
    mov ebx, fireY[ecx*4]
    mov dl, al
    mov dh, bl
    call Gotoxy
    mov eax, LIGHTBLUE
    call SetTextColor
    mov al, '*'
    call WriteChar

    ; collision with enemies
    mov edi, 0
checkEnemyHit:
    cmp edi, maxEnemies
    jae afterEnemyHit
    mov esi, enemyAlive[edi*4]
    cmp esi, 0
    je enNextCheck
    mov esi, enemyX[edi*4]
    cmp esi, eax
    jne enNextCheck
    mov esi, enemyY[edi*4]
    cmp esi, ebx
    jne enNextCheck
    ; hit: kill enemy and deactivate fire and award points
    mov dword ptr enemyAlive[edi*4], 0
    add playerScore, 200
    mov dword ptr fireActive[ecx*4], 0
    jmp nextFire
enNextCheck:
    inc edi
    jmp checkEnemyHit
afterEnemyHit:

    ; collision with boss
    mov esi, bossAlive
    cmp esi, 0
    je skipBossHit
    mov esi, bossX
    cmp esi, eax
    jne skipBossHit
    mov esi, bossY
    cmp esi, ebx
    jne skipBossHit
    dec bossHP
    mov dword ptr fireActive[ecx*4], 0
    jmp nextFire
skipBossHit:

    jmp nextFire

deactivateFire:
    mov dword ptr fireActive[ecx*4], 0
    jmp nextFire

nextFire:
    inc ecx
    jmp firesLoop
firesDone:
    ret
UpdateFires ENDP

; --------------------
; Check collisions: coins, enemy-player, boss-player
; --------------------
CheckCollisions PROC
    ; coins
    mov ecx, 0
coinLoop:
    cmp ecx, numCoins
    jae coinDone
    mov eax, coinAlive[ecx*4]
    cmp eax, 0
    je coinNext
    mov eax, coinX[ecx*4]
    mov ebx, playerX
    cmp eax, ebx
    jne coinNext
    mov eax, coinY[ecx*4]
    mov ebx, playerY
    cmp eax, ebx
    jne coinNext
    ; collect
    mov dword ptr coinAlive[ecx*4], 0
    inc playerCoins
    add playerScore, 200
coinNext:
    inc ecx
    jmp coinLoop
coinDone:

    ; enemies vs player
    mov ecx, 0
enLoop:
    cmp ecx, maxEnemies
    jae enDone
    mov eax, enemyAlive[ecx*4]
    cmp eax, 0
    je enNext
    mov eax, enemyX[ecx*4]
    mov ebx, playerX
    cmp eax, ebx
    jne enNext
    mov eax, enemyY[ecx*4]
    mov ebx, playerY
    cmp eax, ebx
    jne enNext
    ; collision
    mov eax, hasFire
    cmp eax, 0
    jne killEnemy
    dec playerLives
    mov playerX, 5
    mov playerY, 20
    jmp enNext
killEnemy:
    mov dword ptr enemyAlive[ecx*4], 0
    add playerScore, 200
enNext:
    inc ecx
    jmp enLoop
enDone:

    ; boss vs player
    mov eax, bossAlive
    cmp eax, 0
    je doneColl
    mov eax, bossX
    mov ebx, playerX
    cmp eax, ebx
    jne doneColl
    mov eax, bossY
    mov ebx, playerY
    cmp eax, ebx
    jne doneColl
    dec playerLives
    mov playerX, 5
    mov playerY, 20

doneColl:
    ret
CheckCollisions ENDP

; --------------------
; Title / Menu
; --------------------
ShowTitle PROC
    call Clrscr
    mov dl, 5
    mov dh, 5
    call Gotoxy
    mov edx, OFFSET title1
    call WriteString
    mov dl, 5
    mov dh, 7
    call Gotoxy
    mov edx, OFFSET title2
    call WriteString
    mov dl, 5
    mov dh, 10
    call Gotoxy
    mov edx, OFFSET menuHelp
    call WriteString

titleWait:
    call ReadChar
    cmp al, 's'
    je startGame
    cmp al, 'S'
    je startGame
    cmp al, 'h'
    je showHigh
    cmp al, 'H'
    je showHigh
    cmp al, 'x'
    je exitProg
    cmp al, 'X'
    je exitProg
    jmp titleWait

showHigh:
    call Clrscr
    mov dl, 5
    mov dh, 8
    call Gotoxy
    mov edx, OFFSET pressAny
    call WriteString
    call ReadChar
    jmp ShowTitle

startGame:
    ret

exitProg:
    exit

ShowTitle ENDP

; --------------------
; Variable jump
; --------------------
DoJump PROC
    push ebp
    mov ebp, esp
    pushad

    mov ecx, [ebp+8]
jumpUpLoop:
    cmp ecx, 0
    je jumpDown
    ; erase old position
    mov eax, playerX
    mov ebx, playerY
    mov dl, al
    mov dh, bl
    call Gotoxy
    mov al, ' '
    call WriteChar
    ; decrement Y (move up)
    mov eax, playerY
    sub eax, 1
    mov playerY, eax
    ; draw at new pos
    mov eax, playerX
    mov ebx, playerY
    mov dl, al
    mov dh, bl
    call Gotoxy
    movzx eax, playerColor   
    call SetTextColor
    mov al, playerChar       
    call WriteChar
    ; delay small
    mov eax, 60
    call Delay
    dec ecx
    jmp jumpUpLoop

jumpDown:
    popad
    pop ebp
    ret 4
DoJump ENDP

; --------------------
; Level complete (simple)
; --------------------
LevelComplete PROC
    call Clrscr
    mov dl, 20
    mov dh, 10
    call Gotoxy
    mov edx, OFFSET pressAny
    call WriteString
    call ReadChar
    ret
LevelComplete ENDP

; --------------------
; Pause
; --------------------
ShowPause PROC
    mov dl, 30
    mov dh, 10
    call Gotoxy
    mov edx, OFFSET pressAny
    call WriteString
    call ReadChar
    ret
ShowPause ENDP

; --------------------
; Run Level1
; --------------------
RunLevel1 PROC
    ; set initial positions & reset coins & enemies active
    mov playerWorld, 1
    mov playerX, 5
    mov playerY, 20
    mov ecx, 0
resetCoins:
    cmp ecx, numCoins
    jae coinsResetDone
    mov dword ptr coinAlive[ecx*4], 1
    inc ecx
    jmp resetCoins
coinsResetDone:
    ; ensure enemies alive
    mov dword ptr enemyAlive[0], 1
    mov dword ptr enemyAlive[4], 1
    mov dword ptr enemyAlive[8], 1
    mov dword ptr enemyAlive[12], 1

mainLoop:
    call DrawLevel
    call DrawHUD
    call DrawEnemies
    call DrawCoins
    call DrawPlayer
    call UpdateEnemies
    call UpdateFires

    ; input
    call ReadChar
    cmp al, 'p'
    je doPause
    cmp al, 'a'
    je mvLeft
    cmp al, 'd'
    je mvRight
    cmp al, 'w'
    je jumpShort
    cmp al, 'W'
    je jumpLong
    cmp al, 's'      
    je mvDown
    cmp al, 'S'      
    je mvDown
    cmp al, 'f'
    je fireCmd
    cmp al, 'x'
    je exitLevel
    jmp afterInput

mvLeft:
    mov eax, playerX
    dec eax
    cmp eax, 1
    jl afterInput
    mov playerX, eax
    jmp afterInput

mvRight:
    mov eax, playerX
    inc eax
    cmp eax, MAX_X
    jg afterInput
    mov playerX, eax
    jmp afterInput

jumpShort:
    push 2
    call DoJump
    jmp afterInput

jumpLong:
    push 4
    call DoJump
    jmp afterInput

mvDown:              
    mov eax, playerY
    inc eax
    cmp eax, MAX_Y-1  
    jge afterInput
    mov playerY, eax
    jmp afterInput

fireCmd:
    mov eax, hasFire
    cmp eax, 0
    je afterInput
    call SpawnFire
    jmp afterInput

doPause:
    call ShowPause
    jmp mainLoop

afterInput:
    call CheckCollisions

    ; level finish: reach x >= 78
    mov eax, playerX
    cmp eax, 78
    jl afterChecks
    call LevelComplete
    ret

afterChecks:
    ; decrement time
    mov eax, playerTime
    dec eax
    mov playerTime, eax
    cmp eax, 0
    jg skipTimeOut
    dec playerLives
    mov playerX, 5
    mov playerY, 20
skipTimeOut:
    ; tiny delay so game speed is playable
    mov eax, 80
    call Delay
    jmp mainLoop

exitLevel:
    ret
RunLevel1 ENDP

; --------------------
; Run Boss Level
; --------------------
RunBoss PROC
    mov playerWorld, 2
    mov playerX, 5
    mov playerY, 20
    mov bossAlive, 1
    mov bossHP, 6

bossMain:
    call DrawLevel
    call DrawHUD
    ; draw boss if alive
    mov eax, bossAlive
    cmp eax, 0
    je bossAfterDraw
    mov eax, bossX
    mov ebx, bossY
    mov dl, al
    mov dh, bl
    call Gotoxy
    mov eax, RED
    call SetTextColor
    mov al, 'B'
    call WriteChar
bossAfterDraw:

    call DrawEnemies
    call DrawCoins
    call DrawPlayer
    call UpdateEnemies
    call UpdateFires

    call ReadChar
    cmp al, 'p'
    je bossPause
    cmp al, 'a'
    je bossLeft
    cmp al, 'd'
    je bossRight
    cmp al, 'w'
    je bossJump
    cmp al, 's'      
    je bossDown
    cmp al, 'S'      
    je bossDown
    cmp al, 'f'
    je bossFire
    cmp al, 'x'
    je bossExit
    jmp bossCont

bossLeft:
    mov eax, playerX
    dec eax
    cmp eax, 1
    jl bossCont
    mov playerX, eax
    jmp bossCont

bossRight:
    mov eax, playerX
    inc eax
    cmp eax, MAX_X
    jg bossCont
    mov playerX, eax
    jmp bossCont

bossJump:
    push 3
    call DoJump
    jmp bossCont

bossDown:            
    mov eax, playerY
    inc eax
    cmp eax, MAX_Y-1  
    jge bossCont
    mov playerY, eax
    jmp bossCont

bossFire:
    mov eax, hasFire
    cmp eax, 0
    je bossCont
    call SpawnFire
    jmp bossCont

bossPause:
    call ShowPause
    jmp bossMain

bossExit:
    ret

bossCont:
    ; simple boss movement: left-right oscillation
    mov eax, bossX
    cmp eax, 50
    jl moveRightDir
    cmp eax, 75
    jg moveLeftDir
    ; otherwise move left
    dec bossX
    jmp bossAfterMove
moveRightDir:
    inc bossX
    jmp bossAfterMove
moveLeftDir:
    dec bossX
bossAfterMove:

    call CheckCollisions

    ; check boss HP
    mov eax, bossHP
    cmp eax, 0
    jg bossDelay
    mov bossAlive, 0
    call LevelComplete
    ret

bossDelay:
    mov eax, 60
    call Delay
    jmp bossMain

RunBoss ENDP

; --------------------
; Main
; --------------------
main PROC
    ; initial  setup
    mov playerColor, LIGHTGREEN
    mov playerLives, 3
    mov hasFire, 1

    call ShowTitle
    call RunLevel1
    call RunBoss

    call Clrscr
    mov dl, 20
    mov dh, 10
    call Gotoxy
    mov edx, OFFSET title1
    call WriteString
    mov dl, 20
    mov dh, 12
    call Gotoxy
    mov edx, OFFSET pressAny
    call WriteString
    call ReadChar

    exit
main ENDP

END main