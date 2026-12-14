IDEAL
MODEL small
STACK 100h
DATASEG
;menu
msg1 db 'Made by Oren Kapon$'
msg2 db 'Press I for instructions$'
msg3 db 'Press H to start$'
msg4 db 'Press Q to quit$'
;intr
Imsg1 db 'P1 press W up S down$'
Imsg2 db 'P2 press arrow down for down$'
Imsg3 db 'Arrow up for up$'
Imsg4 db 'Press H to start$'
Imsg5 db 'Press Q to quit$'
Imsg6 db 'The first player to get to 5 wins$'
;end screen
Emsg1 db 'P1 WON$'
Emsg2 db 'P2 WON$'
Emsg3 db 'Press Y to play again$'
Emsg4 db 'Press Q to quit$'
;
top_p1 dw 9
top_p2 dw 9
;
Xball dw 10
Yball dw 82
ball_dx dw 1
ball_dy dw 2
;
starter dw 0
instructions dw 0
;
scoreP1 dw 0
scoreP2 dw 0
winner dw 0
;
key_inputs db 5 dup (0)
;
old_isr_offset dw 0
old_isr_segment dw 0
;
play_again dw 0
;
faster dw 033h
; --------------------------
; Your variables here
; --------------------------
CODESEG

proc delay
	push bp
	mov bp, sp
	push cx
	push dx
	push bx
	xor dx, dx
	xor cx, cx
	mov bx, [bp+4]
	mov cx, [bx]
	mov dx, 0fh
 delay2:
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

proc clrscr
	push ax 
	push cx 
	push dx 
	push bx
	mov ax,0600H ;06 TO SCROLL & 00 FOR FULLJ SCREEN
	mov bh,0H ;ATTRIBUTE 7 FOR BACKGROUND AND 1 FOR FOREGROUND
	mov cx,0000H ;STARTING COORDINATES
	mov dx,184FH ;ENDING COORDINATES
	int 10H ;FOR VIDEO DISPLAY
	pop bx
	pop dx 
	pop cx 
	pop ax
 ret
endp clrscr

proc board
	push bp
	mov bp, sp
	push cx
	push ax
	push di
	xor di, di
	mov ah, 0FFFFh
	mov al, ' '
	mov [es:di], ax

	mov di, 158
	mov [ES:DI], ax

	mov di, 160
	mov cx, 25
 leftboard:
	mov [es:di], ax
	add di, 160
	loop leftboard
	
	mov di, 318
	mov cx, 25
 rightboard:
	mov [es:di], ax
	add di, 160
	loop rightboard
	
    mov ah, 2
	mov al, '|'
	mov di, 80
	mov cx, 25
 mid_board:
	mov [es:di], ax
	add di, 160
	loop mid_board
	int 10h ; dos function for print

	pop di
	pop ax
	pop cx
	pop bp
 ret
endp board

proc draw_matka
	push bp
	mov bp, sp
	push ax
	push bx
	push di
	push cx
	push si
	push es
	;push offset top_p1 = 9
	;push offset top_p2 = 9

 	;calculate the position for the matka head
	mov si, [bp+6]
	mov ax, [si]
	dec ax
	mov bx, 160
	mul bx
	mov di, ax
	add di, 4
	mov ah, 2 ;color green
	mov al, '|'

    mov cx, 4
 bigger_matka:
    add di, 160
	mov [es:di], ax
    loop bigger_matka

	mov si, [bp+4]
	mov ax, [si]
	dec ax
	mov bx, 160
	mul bx
	mov di, ax
	add di, 154
	mov ah, 2 ;color green
	mov al, '|'

    mov cx, 4
 bigger_matka2:
    add di, 160
	mov [es:di], ax
    loop bigger_matka2
	int 10h ;use this int to print the matka head

	pop es
	pop si
    pop cx
	pop di
	pop bx
	pop ax
	pop bp
 ret 4
endp draw_matka

proc del_matka
	push bp
	mov bp, sp
	push ax
	push bx
	push di
	push cx
	push si

	;push offset top_p1 6
	;push offset top_p2 4
 	;calculate the position for the matka head
	mov si, [bp+6]
	mov ax, [si]
	dec ax
	mov bx, 160
	mul bx
	mov di, ax
	add di, 4
	mov ah, 0 ;color green
	mov al, ' '

    mov cx, 4
 bigger_matka3:
    add di, 160
	mov [es:di], ax
    loop bigger_matka3

	mov si, [bp+4]
	mov ax, [si]
	dec ax
	mov bx, 160
	mul bx
	mov di, ax
	add di, 154
	mov ah, 0 ;color green
	mov al, ' '

    mov cx, 4
 bigger_matka4:
    add di, 160
	mov [es:di], ax
    loop bigger_matka4
	int 10h ;use this int to print the matka head
	
	pop si
    pop cx
	pop di
	pop bx
	pop ax
	pop bp
 ret 4
endp del_matka

proc keyboard ;down add x, up decrease x, 
	push bp
	mov bp, sp
	push ax
	push cx
	push si
	push bx
	;push offset old_isr_offset 12
	;push offset old_isr_segment 10
	; push offset key_inputs 8
	; push offset top_p1 6
	; push offset top_p2 4
	mov si, [bp+8]
	cmp [word ptr si], 1 ;checks if w has been pressed
	jne skip_p1_up
	mov bx, [bp+6]
	push bx
	mov bx, [bp+4]
	push bx
	call del_matka
	mov si, [bp+6]
	dec [word ptr si]
 skip_p1_up:

	mov si, [bp+8]
	cmp [byte ptr si + 1], 1 ;checks if s has been pressed
	jne skip_p1_down
	mov bx, [bp+6]
	push bx
	mov bx, [bp+4]
	push bx
	call del_matka
	mov si, [bp+6]
	inc [word ptr si]
 skip_p1_down:

	mov si, [bp+8]
	cmp [byte ptr si + 2], 1 ;checks if arrow up has been pressed
	jne skip_p2_up
	mov bx, [bp+6]
	push bx
	mov bx, [bp+4]
	push bx
	call del_matka
	mov si, [bp+4]
	dec [word ptr si]
 skip_p2_up:

	mov si, [bp+8]
	cmp [byte ptr si + 3], 1 ;checks if arrow down has been pressed
	jne skip_p2_down
	mov bx, [bp+6]
	push bx
	mov bx, [bp+4]
	push bx
	call del_matka
	mov si, [bp+4]
	inc [word ptr si]
 skip_p2_down:

	mov si, [bp+8]
	cmp [byte ptr si + 4], 1 ;checks if q has been pressed
	je sec_exit
	jmp ex_keyboard
	
 sec_exit:
	mov bx, [bp+12] ;offset
	push bx
	mov bx, [bp+10] ;segmenet
	push bx
    call change_handler_restore
	mov ah, 0
	mov al, 2
	int 10h
	mov ax, 4c00h
	int 21h ; make the code end

 ex_keyboard:
	pop bx
	pop si
	pop cx
	pop ax
	pop bp
 ret 10
endp keyboard

proc score
	push bp
	mov bp, sp
    push ax
    push di

	;push offset scoreP2 6
	;push offset scoreP1 4

    mov ah, 02h
	mov si, [bp+4]
	mov al, [si]
	add al, '0'
	mov di, 70
	mov [es:di], ax
    mov ah, 02h
	mov si, [bp+6]
	mov al, [si]
	add al, '0'
	mov di, 90
	mov [es:di], ax
	int 10h ; dos function for print
    
    pop di
    pop ax
    pop bp
 ret 4
endp score

proc del_ball
	push bp
	mov bp, sp
	push ax
	push di
	push bx
    push si
	push dx

	;push offset Xball 6
	;push offset Yball 4

	mov si, [bp+6]
	mov ax, [si]
	mov bx, 160
	mul bx
	mov di, ax
	mov si, [bp+4]
	mov dx, [si]
	add di, dx
	mov ah, 0 ;color green
	mov al, ' '
	mov [es:di], ax
	int 10h
	
	pop dx
    pop si
	pop bx
	pop di
	pop ax
	pop bp
 ret 4
endp del_ball

proc print_ball
	push bp
	mov bp, sp
    push ax
    push bx
    push dx
    push di
	push si

	;push offset Xball 6
	;push offset Yball 4

	mov si, [bp+6]
	mov ax, [si]
	mov bx, 160
	mul bx
	mov di, ax
	mov si, [bp+4]
	mov dx, [si]
	add di, dx
	mov ah, 14 ;color yellow
	mov al, 'o'
	mov [es:di], ax
	int 10h

	pop si
    pop di
    pop dx
    pop bx
    pop ax
    pop bp
 ret 4
endp print_ball

proc move_ball
	push bp
	mov bp, sp
	push si
	push bx
	push ax
	;adds the direction of the ball to x and y ball so it moves
	;push offset ball_dx 10
	;push offset Xball 8
	;push offset ball_dy 6
	;push offset Yball 4
	mov si, [bp+10]
	mov ax, [si]
	mov bx, [bp+8]
	add [bx], ax

	mov si, [bp+6] 
	mov ax, [si]
	mov bx, [bp+4]
	add [bx], ax

	pop ax
	pop bx
	pop si
	pop bp
 ret 8
endp move_ball

proc check_matka_coll
	push bp
	mov bp, sp
	push ax
	push cx
	push si
	push bx
	push dx
	;faster 22
	;scoreP1 20
	;scoreP2 18
	;p1 14
	;p2 12
	;dx 10
	;dy 8
	;x 6
	;y 4

	mov si, [bp+6]
	mov ax, [si]
	mov si, [bp+4] ;y
	cmp [word ptr si], 154
	je xorer
	cmp [word ptr si], 4
	jne skiip_it
	xor si, si
	mov bx, [bp+14]
	mov cx, 4

 checker1:
	mov bx, [bp+14]
	mov dx, [bx]
	add dx, si
	cmp ax, dx
	je neg_dy
	add si, 1
	loop checker1
	jmp inc_score

 xorer:
	xor si, si
	mov cx, 4
 checker2:
	mov bx, [bp+12]
	mov dx, [bx]
	add dx, si
	cmp ax, dx
	je neg_dy
	add si, 1
	loop checker2
	jmp inc_score
 neg_dy:
	mov si, [bp+8]
	neg [word ptr si]
	jmp skiip_it

 inc_score:
	mov bx, [bp+22]
	push bx
	mov bx, [bp+20]
	push bx
	mov bx, [bp+18]
	push bx
	mov bx, [bp+6]
	push bx
	mov bx, [bp+4]
	push bx
	call check_score

 skiip_it:

	pop dx
	pop bx
	pop si
	pop cx
	pop ax
	pop bp
 ret 18
endp check_matka_coll

proc check_score
	push bp
	mov bp, sp
	push si
	;push offset faster 12
	;push offset scoreP1 10
	;push offset scoreP2 8
	;push offset Xball 6
	;push offset Yball 4
	mov si, [bp+4]
	cmp [word ptr si], 2
	je p2_scored
	cmp [word ptr si], 156
	je p1_scored
	jmp end_it
	;resets the ball location after the goal
 p1_scored:
	mov si, [bp+10]
	inc [word ptr si]
	mov si, [bp+4]
	mov [word ptr si], 82
	mov si, [bp+6]
	mov [word ptr si], 10
	mov si, [bp+12]
	sub [word ptr si], 5
	jmp end_it
 p2_scored:
	mov si, [bp+8]
	inc [word ptr si]
	mov si, [bp+4]
	mov [word ptr si], 82
	mov si, [bp+6]
	mov [word ptr si], 10
	mov si, [bp+12]
	sub [word ptr si], 5

 end_it:
	pop si
	pop bp
 ret 10
endp check_score

proc check_wall_coll
	push bp
	mov bp, sp
	push ax
	push cx
	push si
	push bx
	;dx 10
	;dy 8
	;x 6
	;y 4
	mov si, [bp+6]
	cmp [word ptr si], 0
	je neg_dx
	cmp [word ptr si], 24
	jne dont_neg
 
 neg_dx:
	mov si, [bp+10]
	neg [word ptr si]

 dont_neg:
	pop bx
	pop si
	pop cx
	pop ax
	pop bp
 ret 8
endp check_wall_coll

proc rules
	push bp
	mov bp, sp
	push si


	;push offset top_p1 6
	;push offset top_p2 4

	mov si, [bp+6]
    cmp [word ptr si], 22
    jne dont_reset_yet
    mov [word ptr si], 21
 dont_reset_yet:
    cmp [word ptr si], -1
    jne dont_reset
    mov [word ptr si], 0
 dont_reset:
 
	mov si, [bp+4]
    cmp [word ptr si], 22
    jne dont_reset_yet2
    mov [word ptr si], 21
 dont_reset_yet2:
    cmp [word ptr si], -1
    jne dont_reset2
    mov [word ptr si], 0
 dont_reset2:

	pop si
	pop bp
 ret 4
endp rules

proc key_menu
	push bp
	mov bp, sp
	push ax
	push si


	mov ah, 01h
	int 16h
	jz skip_it
	mov ah, 00h
	int 16h
	cmp al, 'i'
	je instrucions1
	cmp al, 'h'
	je start_it
	cmp al, 'q'
	je sec_exit2
	jmp skip_it

 sec_exit2:
	mov ah, 0
	mov al, 2
	int 10h
	mov ax, 4c00h
	int 21h ; make the code end
 
 start_it:
	mov si, [bp+4] ;starter 
	inc [word ptr si]
	jmp skip_it

 instrucions1:
	mov si, [bp+6] ;inst
	inc [word ptr si]

 skip_it:
	pop si
	pop ax
	pop bp
 ret 4
endp key_menu

proc OpeningScreen
	push bp
	mov bp, sp
	push ax 
	push cx 
	push dx 
	push bx 


	mov dl,7 ;columm
	mov dh,1 ;row
	mov ah,2
	mov bh,0
	int 10h 

	mov dx, [bp+4] 
	mov ah,9h
	int 21h 
	mov dl,7
	mov dh,3 ;
	mov ah,2
	mov bh,0
	int 10h 

	mov dx, [bp+6] 
	mov ah,9h
	int 21h 

	mov dl,7
	mov dh,5
	mov ah,2
	mov bh,0
	int 10h 

	mov dx, [bp+8] 
	mov ah,9h
	int 21h 

	mov dl,7
	mov dh,7
	mov ah,2
	mov bh,0
	int 10h 

	mov dx, [bp+10] 
	mov ah,9h
	int 21h 

	pop bx
	pop dx 
	pop cx 
	pop ax
	pop bp
 ret 8
endp OpeningScreen

proc inst_menu
	push bp
	mov bp, sp
	push ax 
	push cx 
	push dx 
	push bx 


	mov dl,5 ;columm
	mov dh,3 ;row
	mov ah,2
	mov bh,0
	int 10h 

	mov dx, [bp+4] 
	mov ah,9h
	int 21h 
	mov dl,5
	mov dh,5
	mov ah,2
	mov bh,0
	int 10h 

	mov dx, [bp+6] 
	mov ah,9h
	int 21h 

	mov dl,5
	mov dh,7
	mov ah,2
	mov bh,0
	int 10h 

	mov dx, [bp+8] 
	mov ah,9h
	int 21h 

	mov dl,5
	mov dh,9
	mov ah,2
	mov bh,0
	int 10h 

	mov dx, [bp+10] 
	mov ah,9h
	int 21h 

	mov dl,5
	mov dh,11
	mov ah,2
	mov bh,0
	int 10h 

	mov dx, [bp+12] 
	mov ah,9h
	int 21h 

	mov dl,5
	mov dh,1
	mov ah,2
	mov bh,0
	int 10h 

	mov dx, [bp+14] 
	mov ah,9h
	int 21h 

	pop bx
	pop dx 
	pop cx 
	pop ax
	pop bp
 ret 12
endp inst_menu

proc end_screen
	push bp
	mov bp, sp
	push si
	push ax
	push dx
	;push offset winner 12
	;push offset Emsg1 10 
	;push offset Emsg2 8
	;push offset Emsg3 6
	;push offset Emsg4 4

	mov si, [bp+12]
	cmp [word ptr si], 1
	je p1_won
	cmp [word ptr si], 2
	je p2_won
 p1_won:


	mov dl,5 ;columm
	mov dh,1 ;row
	mov ah,2
	mov bh,0
	int 10h 

	mov dx, [bp+10] 
	mov ah,9h

	int 21h 
	mov dl,5
	mov dh,3
	mov ah,2
	mov bh,0
	int 10h 

	mov dx, [bp+6] 
	mov ah,9h
	int 21h

	mov dl,5
	mov dh,5
	mov ah,2
	mov bh,0
	int 10h 

	mov dx, [bp+4] 
	mov ah,9h
	int 21h 
	jmp oki


 p2_won:
	call clrscr

	mov dl,5
	mov dh,1
	mov ah,2
	mov bh,0
	int 10h 

	mov dx, [bp+8] 
	mov ah,9h
	int 21h 

	mov dl,5
	mov dh,3
	mov ah,2
	mov bh,0
	int 10h 

	mov dx, [bp+6] 
	mov ah,9h
	int 21h 

	mov dl,5
	mov dh,5
	mov ah,2
	mov bh,0
	int 10h 

	mov dx, [bp+4] 
	mov ah,9h
	int 21h 

 oki:
	pop dx
	pop ax
	pop si
	pop bp
 ret 10
endp end_screen

proc check_winner
	push bp
	mov bp, sp
	push si
	push bx
	;checks if score is 5 and if so end the game
	; push offset old_isr_offset 22
	; push offset old_isr_segment 20
	; push offset play_again 18
	; push offset winner 16
	; push offset scoreP1 14
	; push offset scoreP2 12
	; push offset Emsg1 10
	; push offset Emsg2 8
	; push offset Emsg3 6
	; push offset Emsg4 4
	mov si, [bp+14]
	cmp [word ptr si], 5
	je p1_wins

	mov si, [bp+12]
	cmp [word ptr si], 5
	je p2_wins
	jmp losers
 p1_wins: 
	mov ah, 0 ; set display mode function.
	mov al, 13h ; mode 13h = 320x200 pixels, 256 colors.
	int 10h
	mov bx, [bp+22]
	push bx
	mov bx, [bp+20]
	push bx
	call change_handler_restore
	call clrscr
	mov si, [bp+16]
	inc [word ptr si]
	mov bx, [bp+16]
	push bx
	mov bx, [bp+10]
	push bx
	mov bx, [bp+8]
	push bx
	mov bx, [bp+6]
	push bx
	mov bx, [bp+4]
	push bx
	call end_screen
	mov si, [bp+18]
 key_restarter:
	mov bx, [bp+22]
	push bx
	mov bx, [bp+20]
	push bx
	mov bx, [bp+18]
	push bx
	call keyboard_end_screen
	cmp [word ptr si], 1
	je losers
	jmp key_restarter

 p2_wins: 
	mov ah, 0 ; set display mode function.
	mov al, 13h ; mode 13h = 320x200 pixels, 256 colors.
	int 10h
	call clrscr
	mov bx, [bp+22]
	push bx
	mov bx, [bp+20]
	push bx
	call change_handler_restore
	mov si, [bp+16]
	add [word ptr si], 2
	mov bx, [bp+16]
	push bx
	mov bx, [bp+10]
	push bx
	mov bx, [bp+8]
	push bx
	mov bx, [bp+6]
	push bx
	mov bx, [bp+4]
	push bx
	call end_screen
	mov si, [bp+18]
 key_restarter2:
	mov bx, [bp+22]
	push bx
	mov bx, [bp+20]
	push bx
	mov bx, [bp+18]
	push bx
	call keyboard_end_screen
	cmp [word ptr si], 1
	je losers
	jmp key_restarter2

 losers:

	pop bx
	pop si
	pop bp
 ret 20
endp check_winner

proc change_handler_install
	push bp
	mov bp, sp
	push ax
	push es
	push si
	;push offset old_isr_offset
	;push offset old_isr_segment
    xor ax, ax
    mov es, ax
    cli
    mov ax, [word ptr es:9*4]
	mov si, [bp+6]
    mov [word ptr si], ax
    mov ax, [word ptr es:9*4+2]
	mov si, [bp+4]
    mov [word ptr si], ax
    mov [word ptr es:9*4], offset my_isr
    mov [word ptr es:9*4+2], cs
    sti
	pop si
	pop ax
	pop es
	pop bp
 ret 4
endp change_handler_install

proc change_handler_restore
	push bp
	mov bp, sp
	push ax
	push es
	push si
	;offset 6
	;segmenet 4
    xor ax, ax
    mov es, ax
    cli
	mov si, [bp+6]
    mov ax, [si]
    mov [word ptr es:9*4], ax
	mov si, [bp+4]
    mov ax, [si]
    mov [word ptr es:9*4+2], ax
    sti
	pop si
	pop ax
	pop es
	pop bp
 ret 4
endp change_handler_restore

proc my_isr
 ; my isr for keyboard   
	push    ax
	push    bx
    push    cx
    push    dx
	push    di
	push    si


 	; read keyboard scan code
    in      al, 60h

	; update keyboard state
    xor     bh, bh
    mov     bl, al
    and     bl, 7Fh     ; bx = scan code
	cmp bl, 11h ;w
	jne check1
	mov bl,0
	jmp end_check
	
 check1:
	cmp bl, 1fh ;s
	jne check2
	mov bl,1
	jmp end_check
	
 check2:
	cmp bl, 48h		    ;arrow up
	jne check3
	mov bl,2
	jmp end_check
	
 check3:
	cmp bl, 50h		    ;arrow down
	jne check4
	mov bl,3
	jmp end_check
	
 check4:
    cmp bl, 10h		    ; if click on q
	jne end_check
	mov bl, 4
	
 end_check:
    push cx
	mov cx, 7
    shr al, cl              ; al = 0 if pressed, 1 if released
	pop cx
    xor al, 1               ; al = 1 if pressed, 0 if released
    mov     [key_inputs+bx], al  ; save pressed buttons in array key_inputs
    in      al, 61h
    mov     ah, al
    or      al, 80h
    out     61h, al
    mov     al, ah
    out     61h, al

    mov     al, 20h
    out     20h, al
	
    pop     si
    pop     di                       ;
    pop     dx
    pop     cx
    pop     bx
    pop     ax
   
 iret
endp my_isr

proc keyboard_end_screen
	push bp
	mov bp, sp
	push ax
	push si
	push bx

	mov ah, 01h
	int 16h
	jz skiiiiip_it
	mov ah, 00h
	int 16h
	cmp al, 'y'
	je restart_it
	cmp al, 'q'
	je quit_it
	jmp skiiiiip_it

 quit_it:
	mov bx, [bp+8]
	push bx
	mov bx, [bp+6]
	push bx
	call change_handler_restore
	mov ah, 0
	mov al, 2
	int 10h
	mov ax, 4c00h
	int 21h ; make the code end
 
 restart_it:
	mov si, [bp+4] 
	inc [word ptr si]

 skiiiiip_it:
	pop bx
	pop si
	pop ax
	pop bp
 ret 6
endp keyboard_end_screen

start:
	mov ax, @data
	mov ds, ax
 play:
	mov [top_p1], 9
	mov [top_p2], 9
	mov [starter], 0
	mov [winner], 0
	mov [instructions], 0
	mov [Xball], 10
	mov [Yball], 82
	mov [play_again], 0
	mov [scorep1], 0
	mov [scorep2], 0
	mov [faster], 033h
	mov ah, 0 ; set display mode function.
	mov al, 13h ; mode 13h = 320x200 pixels, 256 colors.
	int 10h
    call clrscr
	push offset msg4
	push offset msg3
	push offset msg2 
	push offset msg1
	call openingscreen
 menuer:
	push offset instructions
	push offset starter
	call key_menu

	cmp [instructions], 1
	je intructions_123
	cmp [starter], 1
	je mover
	jmp menuer

 intructions_123:
	mov ah, 0 ; set display mode function.
	mov al, 13h ; mode 13h = 320x200 pixels, 256 colors.
	int 10h
	call clrscr
 
	push offset Imsg6
	push offset Imsg5
	push offset Imsg4
	push offset Imsg3
	push offset Imsg2
	push offset Imsg1
	call inst_menu
 intructions_12:
	push offset instructions
	push offset starter
	call key_menu

	cmp [starter], 1
	je mover
	jmp intructions_12
 mover:
	push offset old_isr_offset
	push offset old_isr_segment
	call change_handler_install
	mov ah, 0 ; set display mode function.
	mov al, 13h ; mode 13h = 320x200 pixels, 256 colors.
	int 10h
	call clrscr
	mov ah, 0
	mov al, 3
	int 10h
    mov ax, 0B800h
    mov es, ax
 mover1:

	push offset faster
	call delay
	
	push offset old_isr_offset
	push offset old_isr_segment
	push offset key_inputs
	push offset top_p1
	push offset top_p2
    call keyboard
	
	push offset Xball
	push offset Yball
	call del_ball

	push offset faster
	push offset scoreP1
	push offset scoreP2
	push offset Xball
	push offset Yball
	call check_score

	push offset faster
	push offset scoreP1
	push offset scoreP2
	push offset top_p1
	push offset top_p2
	push offset ball_dx
	push offset ball_dy
	push offset Xball
	push offset Yball
	call check_matka_coll

	push offset ball_dx
	push offset ball_dy
	push offset Xball
	push offset Yball
	call check_wall_coll

	push offset ball_dx
	push offset Xball
	push offset ball_dy
	push offset Yball
	call move_ball

	push offset Xball
	push offset Yball
	call print_ball

	push offset top_p1
	push offset top_p2
    call draw_matka

	push offset top_p1
	push offset top_p2
	call rules

    call board

	push offset scoreP2
	push offset scoreP1
    call score

	push offset old_isr_offset
	push offset old_isr_segment
	push offset play_again
	push offset winner
	push offset scoreP1
	push offset scoreP2
	push offset Emsg1
	push offset Emsg2
	push offset Emsg3
	push offset Emsg4
	call check_winner

	cmp [play_again], 1
	je play2
	jmp dont
 play2:
	jmp play
 dont:
    jmp mover1

; --------------------------
; Your code here
; --------------------------
	
exit:
	mov ax, 4c00h
	int 21h
END start