; Snake Game made using 8086 Assembly Language
; Control the snake using arrow keys.
; Press Esc to exit.

name "snake"

org     100h

jmp     start

; ------ data section ------

s_size  equ     15

snake dw s_size dup(0)
tail    dw      ?
slen    dw      7       ; current length

left    equ     4bh
right   equ     4dh
up      equ     48h
down    equ     50h

cur_dir db      right
wait_time dw    0

; food
fx      db      30
fy      db      12

; score
score   dw      0

msg     db "==== SNAKE GAME ====", 0dh,0ah
        db "Arrow keys to move", 0dh,0ah
        db "Eat food (@)", 0dh,0ah
        db "Esc to exit", 0dh,0ah
        db "====================", 0dh,0ah, 0ah
        db "Press any key!$"

sc_msg  db "Score:$"

; ------ code section ------

start:

mov dx, offset msg
mov ah, 9 
int 21h

mov ah, 00h
int 16h

; clear screen
mov ax, 0003h
int 10h

mov     ah, 1
mov     ch, 2bh
mov     cl, 0bh
int     10h

; init snake at center
mov snake[0], 0c28h

game_loop:

mov     al, 0
mov     ah, 05h
int     10h

; show score
mov dh, 0
mov dl, 0
mov ah, 02h
int 10h
mov dx, offset sc_msg
mov ah, 9
int 21h
mov ax, score
call pnum

; draw food
mov dh, fy
mov dl, fx
mov ah, 02h
int 10h
mov al, '@'
mov ah, 09h
mov bl, 0ch
mov cx, 1
int 10h

; show head
mov     dx, snake[0]
mov     ah, 02h
int     10h
mov     al, 'O'
mov     ah, 09h
mov     bl, 0eh
mov     cx, 1
int     10h

; keep tail
mov     bx, slen
shl     bx, 1
sub     bx, 2
mov     ax, snake[bx]
mov     tail, ax

call    move_snake

; check if ate food
mov al, b.snake[0]
cmp al, fx
jne nofood
mov al, b.snake[1]
cmp al, fy
jne nofood

; ate food!
inc score
mov ax, slen
cmp ax, s_size
jae nofood
inc slen

; new food
mov ah, 00h
int 1ah
mov ax, dx
xor dx, dx
mov cx, 70
div cx
add dl, 5
mov fx, dl

mov ax, score
add ax, 100
xor dx, dx
mov cx, 20
div cx
add dl, 2
mov fy, dl

nofood:

; hide tail
mov     dx, tail
mov     ah, 02h
int     10h
mov     al, ' '
mov     ah, 09h
mov     bl, 0eh
mov     cx, 1
int     10h

; check key
mov     ah, 01h
int     16h
jz      no_key

mov     ah, 00h
int     16h

cmp     al, 1bh
je      stop_game

mov     cur_dir, ah

no_key:

; delay
mov     ah, 00h
int     1ah
cmp     dx, wait_time
jb      no_key
add     dx, 4
mov     wait_time, dx

jmp     game_loop


stop_game:

mov     ah, 1
mov     ch, 0bh
mov     cl, 0bh
int     10h

ret

; ------ functions ------

move_snake proc near

mov     ax, 40h
mov     es, ax

  mov   bx, slen
  shl   bx, 1
  sub   bx, 2
  mov   di, bx
  mov   cx, slen
  dec   cx
move_array:
  cmp   cx, 0
  je    done_move
  mov   ax, snake[di-2]
  mov   snake[di], ax
  sub   di, 2
  loop  move_array

done_move:

cmp     cur_dir, left
  je    move_left
cmp     cur_dir, right
  je    move_right
cmp     cur_dir, up
  je    move_up
cmp     cur_dir, down
  je    move_down

jmp     stop_move

move_left:
  mov   al, b.snake[0]
  dec   al
  mov   b.snake[0], al
  cmp   al, -1
  jne   stop_move       
  mov   al, es:[4ah]
  dec   al
  mov   b.snake[0], al
  jmp   stop_move

move_right:
  mov   al, b.snake[0]
  inc   al
  mov   b.snake[0], al
  cmp   al, es:[4ah]
  jb    stop_move
  mov   b.snake[0], 0
  jmp   stop_move

move_up:
  mov   al, b.snake[1]
  dec   al
  mov   b.snake[1], al
  cmp   al, 0
  jne   stop_move
  mov   al, es:[84h]
  mov   b.snake[1], al
  jmp   stop_move

move_down:
  mov   al, b.snake[1]
  inc   al
  mov   b.snake[1], al
  cmp   al, es:[84h]
  jbe   stop_move
  mov   b.snake[1], 0
  jmp   stop_move

stop_move:
  ret
move_snake endp

pnum proc near
push ax
push bx
push cx
push dx

mov cx, 0
mov bx, 10

pn1:
xor dx, dx
div bx
push dx
inc cx
cmp ax, 0
jne pn1

pn2:
pop dx
add dl, '0'
mov ah, 02h
int 21h
loop pn2

pop dx
pop cx
pop bx
pop ax
ret
pnum endp