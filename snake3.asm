IDEAL
MODEL small
STACK 100h
DATASEG
;
Xsnake_head dw 12
Ysnake_head dw 80
;
Xprev_snake_head dw ?
Yprev_snake_head dw ?
;
Xsnake_body dw 30 dup (?)
Ysnake_body dw 30 dup (?)
;
current_length dw 0
;
last_dir dw 'R'
;
Xapple dw 0
Yapple dw 0
;
speeder dw 0FFFh

; --------------------------
; Your variables here
; --------------------------
CODESEG

proc clrscr
	push bp
	mov bp, sp
	push cx
	push ax
	push di
	mov ax, 0B800h ; load the video segmant
    mov es, ax
	xor di, di
	mov cx, 160*25
 clr:
	mov ah, 0
	mov al, ' '
	mov [es:di], ax
	add di, 2
	loop clr
	
	int 10h ; dox function to print
	pop di
	pop ax
	pop cx
	pop bp
 ret
endp clrscr

proc board
	push bp
	mov bp, sp
	push cx
	push ax
	push di
	xor di, di
	mov cx, 80
	mov al, 5
	mov ah, 0ch
 topboard:
	
	mov [es:di], ax
	add di, 2
	loop topboard
	
	mov di, 160*24
	mov cx, 80
 lowboard:
	mov [es:di], ax
	add di, 2
	loop lowboard
	
	mov di, 160
	mov cx, 23
 leftboard:
	mov [es:di], ax
	add di, 160
	loop leftboard
	
	mov di, 318
	mov cx, 23
 rightboard:
	mov [es:di], ax
	add di, 160
	loop rightboard
	
	int 10h ; dos function for print
	pop di
	pop ax
	pop cx
	pop bp
 ret
endp board

proc draw_head_snake
	push bp
	mov bp, sp
	push ax
	push bx
	push di
    push es
	push si

    mov ax, 0B800h
    mov es, ax
	;calculate the position for the snake head
	mov si, [bp+6]
	mov ax, [si]
	mov bx, 160
	mul bx
	mov di, ax
	mov si, [bp+4]
	mov bx, [si]
	add di, bx
	mov ah, 2 ;color green
	;checks the dir and print the head accordingly
    mov si, [bp + 8]
	cmp [word ptr si], 'R'
	je d_right
    mov si, [bp + 8]
	cmp [word ptr si], 'D'
	je d_down
    mov si, [bp + 8]
	cmp [word ptr si], 'U'
	je d_up
    mov si, [bp + 8]
	cmp [word ptr si], 'L'
	je d_left
 d_right:
	mov al, '>'
	jmp changed
 d_down:
	mov al, 'v'
	jmp changed
 d_up: 
	mov al, '^'
	jmp changed
 d_left:
	mov al, '<'
 changed:
	mov [es:di], ax
	int 10h ;use this int to print the snake head
	
	pop si
    pop es
	pop di
	pop bx
	pop ax
	pop bp
 ret 6
endp draw_head_snake

proc keyboard
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    push dx
    push si
    ;push offset last_dir ;12
    ;push offset yprev_snake_head ;10
    ;push offset xprev_snake_head ;8
    ;push offset ysnake_head ;6
    ;push offset xsnake_head ;4
    ;call keyboard
    ; Save previous snake head position
    mov si, [bp+4]
    mov ax, [si]
    mov bx, [bp+8]
    mov [word ptr bx], ax

    mov si, [bp+6]
    mov ax, [si]
    mov bx, [bp+10]
    mov [word ptr bx], ax

    ; Check if key is pressed
    mov ah, 01h
    int 16h
    jz continue

    ; Read key
    mov ah, 00h
    int 16h

    ; Store direction in dx
    mov si, [bp+12]
    mov dx, [si]

    cmp al, 'w'
	je up
	cmp ah, 48h
    je up
    cmp al, 'a'
	je left
	cmp ah, 4bh
    je left
    cmp al, 's'
	je down
	cmp ah, 50h
    je down
    cmp al, 'd'
	je right
	cmp ah, 4dh
    je right
    cmp al, 'q'
    je sec_exit
    jmp continue

    ; Direction input handlers with 180-turn prevention
 up:
    cmp dl, 'D'
    je continue
    mov [byte ptr si], 'U'
    jmp continue

 left:
    cmp dl, 'R'
    je continue
    mov [byte ptr si], 'L'
    jmp continue

 down:
    cmp dl, 'U'
    je continue
    mov [byte ptr si], 'D'
    jmp continue

 right:
    cmp dl, 'L'
    je continue
    mov [byte ptr si], 'R'
    jmp continue

    ; Exit
 sec_exit:
    mov ah, 0
    mov al, 2
    int 10h
    mov ax, 4c00h
    int 21h

 continue:
    ; Continue moving in current direction
    mov si, [bp+12]
    mov al, [si]

    mov si, [bp+4] ; xsnake_head
    mov dx, [si]
    cmp al, 'U'
    jne check_left
    dec dx
    mov [word ptr si], dx
    jmp done_move

 check_left:
    cmp al, 'L'
    jne check_down
    mov si, [bp+6]
    mov dx, [si]
    sub dx, 2
    mov [word ptr si], dx
    jmp done_move

 check_down:
    cmp al, 'D'
    jne check_right
    mov si, [bp+4]
    mov dx, [si]
    inc dx
    mov [word ptr si], dx
    jmp done_move

 check_right:
    cmp al, 'R'
    jne done_move
    mov si, [bp+6]
    mov dx, [si]
    add dx, 2
    mov [word ptr si], dx

 done_move:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
 ret 10
endp keyboard

proc delay
	push bp
	mov bp, sp
	push cx
	push dx
	push bx
	xor dx, dx
	xor cx, cx
	mov cx, 038Fh
 delay2:
	mov bx, [bp+4]
	mov dx, [bx]
 delay3:
	dec dx
	cmp dx, 0
	jne delay3
	loop delay2
	
	pop bx
	pop dx
	pop cx
	pop bp
 ret 2
endp delay

proc del_head
	push bp
	mov bp, sp
	push ax
	push bx
	push di
    push si

	mov ax, 0B800h
    mov es, ax
	;does the same as draw head but deletes it
	mov si, [bp+6]
	mov ax, [si]
	mov bx, 160
	mul bx
	mov di, ax
	mov si, [bp+4]
	mov bx, [si]
	add di, bx
	mov ah, 0
	mov al, ' '
	mov [es:di], ax
	int 10h
	
	pop si
	pop di
	pop bx
	pop ax
	pop bp
 ret 4
endp del_head

proc rules
	push bp
	mov bp, sp
	push ax
	push cx
	push bx
	push si
	
    ;push offset current_length ;[bp +12]
    ;push offset yprev_snake_head ;[bp +10]
    ;push offset xprev_snake_head ;[bp +8]
    ;push offset ysnake_head ;[bp +6]
    ;push offset xsnake_head ;[bp +4]

	xor si, si
	mov si, [bp+6]
	mov ax, 0
	cmp [si], ax  ;left
	je exit4
	mov si, [bp+4]
	mov ax, 0
	cmp [si], ax ;up
	je exit4
	mov si, [bp+4]
	mov ax, 24
	cmp [si], ax ;down
	je exit4
	mov si, [bp+6]
	mov ax, 158
	cmp [si], ax ;right
	jae exit4
	

	mov si, [bp+12]
	mov cx, [si]
	xor si, si
 check_body: ;checks if the snake head touches the body if so end the game
	mov bx, [bp+8]
	mov ax, [bx + si]
	mov bx, [bp+4]
	cmp ax, [bx]
	jne con5
	mov bx, [bp+10]
	mov ax, [bx + si]
	mov bx, [bp+6]
	cmp ax, [bx]
	je exit4
 con5:
	add si, 2
	loop check_body
	jmp no5
	
 exit4:
	mov ah, 0
	mov al, 2
	int 10h
	mov ax, 4c00h
	int 21h 
 no5:
	pop si
	pop bx
	pop cx
	pop ax
	pop bp
 ret 5
endp rules

proc random_apple
    push bp
    mov bp, sp
    push ax
    push bx
    push dx
	push si

    mov ah, 00h
    int 1Ah
    mov ax, dx
    xor dx, dx
    mov bx, 23
    div bx
    inc dx
    mov si, [bp+4] ;
    mov [word ptr si], dx

    ; same for Y
    mov ah, 00h
    int 1Ah
    mov ax, dx
    xor dx, dx
    mov bx, 78
    div bx
    shl dx, 1
    add dx, 2
    mov si, [bp+6] ;
    mov [word ptr si], dx

	pop si
    pop dx
    pop bx
    pop ax
    pop bp
 ret 4
endp random_apple

proc draw_apple
	push bp
	mov bp, sp
	push ax
	push di
	push bx
	push si
	
	mov ax, 0B800h
    mov es, ax
	mov si, [bp+4]
	mov ax, [si]
	mov bx, 160
	mul bx
	mov di, ax
	mov si, [bp+6]
	mov bx, [si]
	add di, bx
	mov ah, 5
	mov al, '@'
	mov [es:di], ax
	int 10h
	
	pop si
	pop bx
	pop di
	pop ax
	pop bp
 ret 4
endp draw_apple

proc check_apple_eaten
    push bp
    mov bp, sp
    push ax
    push di
    push si
	push bx
    ;push offset current_length;[bp +22]
    ;push offset xsnake_body;[bp +20]
    ;push offset ysnake_body ;[bp +18]
    ;push offset yprev_snake_head ;[bp +16]
    ;push offset xprev_snake_head ;[bp +14]
	;push offset xapple        ; [bp+12]
    ;push offset yapple         ; [bp+10]
    ;push offset xsnake_head    ; [bp+8]
    ;push offset ysnake_head    ; [bp+6]
    ;push offset speeder        ; [bp+4]

    mov si, [bp+10]
    mov ax, [si]
    mov si, [bp+8]
	mov bx, [si]
    cmp ax, bx
	jne not_eaten

    mov si, [bp+12]
    mov ax, [si]
    mov si, [bp+6]
	mov bx, [si]
    cmp ax, bx
    jne not_eaten

	mov bx, [bp+22] ;curr
	push bx
	mov bx, [bp+14] ;xp
	push bx
	mov bx, [bp+20] ;xb
	push bx
	mov bx, [bp+16];yp
	push bx
	mov bx, [bp+18];yb
	push bx
	call make_snake_bigger 

	mov bx, [bp+12]
	push bx
	mov bx, [bp+10]
	push bx
    call random_apple

	mov bx, [bp+12]
	push bx
	mov bx, [bp+10]
	push bx
    call draw_apple

	mov si, [bp+4]
    sub [word ptr si], 09Fh

    jmp realy_not_eaten

 not_eaten:
	mov bx, [bp+22]; curr
	push bx
	mov bx, [bp+20];xb
	push bx
	mov bx, [bp+18];yb
	push bx
	mov bx, [bp+16];yp
	push bx
	mov bx, [bp+14];xp
	push bx
    call move_body
 realy_not_eaten:
	pop bx
    pop si
    pop di
    pop ax
    pop bp
 ret 20
endp check_apple_eaten

proc make_snake_bigger
	push bp
	mov bp, sp
	push ax
	push si
	push cx
	push dx
	push bx

	;mov bx, [bp+12] ;curr
	;mov bx, [bp+10] ;xp
	;mov bx, [bp+8] ;xb
	;mov bx, [bp+6];yp
	;mov bx, [bp+4];yb

    mov ax, 0B800h
    mov es, ax
	mov si, [bp+12]
	mov bx, 0
	cmp [si], bx
	jne has_body

	;first grow of the snake makes his body
	mov si, [bp+10]
	mov ax, [si]
	mov si, [bp+8]
	mov [word ptr si], ax

	mov si, [bp+6]
	mov ax, [si]
	mov si, [bp+4]
	mov [word ptr si], ax
	jmp grow_done

 has_body:
	mov bx, [bp+12]
	mov cx, [bx]
	mov si, [bx]
	dec si
	shl si, 1      

	;shift every cell of the snake body one cell forward
 shift_loop:
	mov bx, [bp+8]
	add [bx], si
	;mov dx, 2
	;sub [bx], dx
	mov ax, [bx+si-2]
	;add [bx], si
	mov [bx+si], ax
	mov bx, [bp+4]
	;add [bx], si
	;mov dx, 2
	;sub [bx], dx
	mov ax, [bx+si-2]
	;add [bx], si
	mov [bx+si], ax
	sub si, 2
	cmp si, 0
	jg shift_loop

	;gets the snake head location for the first part of the snakes body
	mov bx, [bp+10]
	mov ax, [bx]
	mov si, [bp+8]
	mov [word ptr si], ax

	mov bx, [bp+6]
	mov ax, [bx]
	mov si, [bp+4]
	mov [word ptr si], ax
	
	
 grow_done:
	mov si, [bp+12]
	inc [word ptr si]
	
 GROW:
	pop bx
	pop dx
	pop cx
	pop si
	pop ax
	pop bp
 ret 10
endp make_snake_bigger

proc draw_body
	push bp
	mov bp, sp
	push si
	push cx
	push dx
	push bx
    push ax
	push di

    ;push offset current_length 8
    ;push offset xsnake_body 6
    ;push offset ysnake_body 4

    mov ax, 0B800h
    mov es, ax
	xor si, si
	mov bx, [bp+8]
	mov cx, [bx]
	jcxz con ;checks if cx = 0 if so jmp to label
 draw_it:
	mov bx, [bp+6]
	mov ax, [bx+si]
	mov bx, 160
	mul bx
	mov di, ax
	mov bx, [bp+4]
	add di, [bx+si]
	mov ah, 2
	mov al, 'o'
	mov [es:di], ax
	int 10h
	add si, 2
	loop draw_it
 con:
	pop di
    pop ax
	pop bx
	pop dx
	pop cx
	pop si
	pop bp
 ret 6
endp draw_body

proc del_body
	push bp
	mov bp, sp
	push si
	push cx
	push dx
	push bx
    push ax
	push di

    ;push offset current_length 8
    ;push offset xsnake_body 6
    ;push offset ysnake_body 4

    mov ax, 0B800h
    mov es, ax
	xor si, si
	mov bx, [bp+8]
	mov cx, [bx]
	jcxz con2 ;checks if cx = 0 if so jmp to label
 del_it:
	mov bx, [bp+6]
	mov ax, [bx+si]
	mov bx, 160
	mul bx
	mov di, ax
	mov bx, [bp+4]
	add di, [bx+si]
	mov ah, 0
	mov al, ' '
	mov [es:di], ax
	int 10h
	add si, 2
	loop del_it
 con2:
	pop di
    pop ax
	pop bx
	pop dx
	pop cx
	pop si
	pop bp
 ret 6
endp del_body

proc move_body
	push bp
	mov bp, sp
	push ax
	push si
	push cx
	push bx
	push dx
	;mov bx, [bp+12]; curr
	;mov bx, [bp+10];xb
	;mov bx, [bp+8];yb
	;mov bx, [bp+6];yp
	;mov bx, [bp+4];xp
	mov si, [bp+12]
	mov cx, [si]
	jcxz dont_move ;checks if the length is 0 if so dont move the body

 ;start from the last cell
	mov si, cx
	dec si
	shl si, 1 ;shl bec its word NOT byte

	;shift every cell of the snake body one cell forward
 move_loop:
	mov bx, [bp+10]
	mov ax, [bx+si-2] ;its minus 2 bec we started from the last cell
	mov bx, [bp+10]
	mov [bx+si], ax
	mov bx, [bp+8]
	mov ax, [bx+si-2] ;its minus 2 bec we started from the last cell
	mov bx, [bp+8]
	mov [bx+si], ax
	sub si, 2
	cmp si, 0
	jg move_loop

	;gets the snake head location for the first part of the snakes body
	mov si, [bp+4]
	mov ax, [si]
	mov si, [bp+10]
	mov [word ptr si], ax
	mov si, [bp+6]
	mov ax, [si]
	mov si, [bp+8]
	mov [word ptr si], ax

 dont_move:
	pop dx
	pop bx
	pop cx
	pop si
	pop ax
	pop bp
 ret 10
endp move_body

start:
	mov ax, @data
	mov ds, ax
	mov ax, 0B800h
    mov es, ax
	call clrscr
	call board

    push offset last_dir
    push offset xsnake_head
    push offset ysnake_head
    call draw_head_snake

    push offset xapple
    push offset yapple
    call random_apple

    push offset xapple
    push offset yapple
    call draw_apple

 mover:
    push offset speeder
	call delay

    push offset xsnake_head
    push offset ysnake_head
	call del_head

    push offset current_length
    push offset xsnake_body
    push offset ysnake_body
	call del_body

    push offset last_dir ;12
    push offset yprev_snake_head ;10
    push offset xprev_snake_head ;8
    push offset ysnake_head ;6
    push offset xsnake_head ;4
    call keyboard

    push offset current_length ;[bp +12]
    push offset ysnake_body ;[bp +10]
    push offset xsnake_body ;[bp +8]
    push offset ysnake_head ;[bp +6]
    push offset xsnake_head ;[bp +4]
    call rules

    push offset current_length;[bp +22]
    push offset xsnake_body;[bp +20]
    push offset ysnake_body ;[bp +18]
    push offset yprev_snake_head ;[bp +16]
    push offset xprev_snake_head ;[bp +14]
	push offset xapple        ; [bp+12]
    push offset yapple         ; [bp+10]
    push offset xsnake_head    ; [bp+8]
    push offset ysnake_head    ; [bp+6]
    push offset speeder        ; [bp+4]
    call check_apple_eaten

    push offset last_dir
    push offset xsnake_head
    push offset ysnake_head
    call draw_head_snake

    push offset current_length
    push offset xsnake_body
    push offset ysnake_body
	call draw_body

	call board

	jmp mover
; --------------------------
; Your code here
; --------------------------

exit:
	mov ax, 4c00h
	int 21h
END start