;22l-6681
;22l-6730

[org 0x100]

jmp start1


rand: dw 0
randnum: dw 0
oldisr:dd 0
oldtimer:dd 0
speed_array: dw 0,0,0,0,0,0
locations: dw 0,0,0,0,0,0
ascii: dw 0,0,0,0,0,0
colors: dw 1,2,3,4,5,6
count1: dw 0
count2: dw 0
count3: dw 0
count4: dw 0
count5: dw 0
count6: dw 0
box_location: dw 0
word_count:dw 0
catched:dw 0
missed:dw 0
message1:db 'score',0
message2:db 'missed',0
message3:db 'GAME OVER',0
track:dw 0



clrscr:
mov ax,0xb800
mov es,ax
mov di,0
nextloc:
mov word[es:di],0x0720
add di,2
cmp di,4000
jne nextloc
ret


clrscr_for_box:
mov ax,0xb800
mov es,ax
mov di,3840
nextloc1:
mov word[es:di],0x0720
add di,2
cmp di,4000
jne nextloc1
ret


printnum:
push bp
mov bp, sp
push es
push ax
push bx
push cx
push dx

mov ax, 0xb800
mov es, ax ; point es to video base
mov ax, [bp+4] ; load number in ax
mov bx, 10 ; use base 10 for division
mov cx, 0 ; initialize count of digits
nextdigit: mov dx, 0 ; zero upper half of dividend
div bx ; divide by 10
add dl, 0x30 ; convert digit into ascii value
push dx ; save ascii value on stack
inc cx ; increment count of values
cmp ax, 0 ; is the quotient zero
jnz nextdigit ; if no divide it again
nextpos: pop dx ; remove a digit from the stack
mov dh, 0x07 ; use normal attribute
mov [es:di], dx ; print char on screen
add di, 2 ; move to next screen location
loop nextpos ; repeat for all digits on stack

pop dx
pop cx
pop bx
pop ax
pop es
pop bp
ret 2

; taking n as parameter, generate random number from 0 to n nad return in the stack
randG:
   push bp
   mov bp, sp
   pusha
   cmp word [rand], 0
   jne next

  MOV     AH, 00h   ; interrupt to get system timer in CX:DX
  INT     1AH
  inc word [rand]
  mov     [randnum], dx
  jmp next1

  next:
  mov     ax, 25173          ; LCG Multiplier
  mul     word  [randnum]     ; DX:AX = LCG multiplier * seed
  add     ax, 13849          ; Add LCG increment value
  ; Modulo 65536, AX = (multiplier*seed+increment) mod 65536
  mov     [randnum], ax          ; Update seed = return value

 next1:xor dx, dx
 mov ax, [randnum]
 mov cx, [bp+4]
 inc cx
 div cx
 
 mov [bp+6], dx
 popa
 pop bp
 ret 2


box:
in al,0x60
cmp al,0x4B
jne checkright
call clrscr_for_box
sub si,2
cmp si,3838
jne continue_left
mov si,3998

continue_left:
mov al,0xDC
mov ah,0x07
mov word [es:si],ax
mov [box_location],si
jmp nomatch

checkright:
cmp al,0x4D
jne nomatch
call clrscr_for_box
add si,2
cmp si,4000
jne continue_right
mov si,3840

continue_right:
mov al,0xDC
mov ah,0x07
mov word [es:si],ax
mov [box_location],si

nomatch:
jmp far [cs:oldisr]



timer:
push ax
push bx
push cx
push dx
push si
push di

mov ax,[cs:speed_array]
inc word [cs:count1]
cmp [cs:count1],ax

jne continue1

mov word [cs:count1],0
mov bx,0
call print

continue1:
mov ax,[cs:speed_array+2]
inc word [cs:count2]
cmp [cs:count2],ax

jne continue2

mov word [cs:count2],0
mov bx,2
call print

continue2:
mov ax,[cs:speed_array+4]
inc word [cs:count3]
cmp [cs:count3],ax

jne continue3

mov word [cs:count3],0
mov bx,4
call print


continue3:
mov ax,[cs:speed_array+6]
inc word [cs:count4]
cmp [cs:count4],ax

jne continue4

mov word [cs:count4],0
mov bx,6
call print


continue4:
mov ax,[cs:speed_array+8]
inc word [cs:count5]
cmp [cs:count5],ax

jne continue5

mov word [cs:count5],0
mov bx,8
call print


continue5:
mov ax,[cs:speed_array+10]
inc word [cs:count6]
cmp [cs:count6],ax

jne end_interrupt

mov word [cs:count6],0
mov bx,10
call print


end_interrupt:

mov al, 0x20
out 0x20, al ; end of interrupt
pop di
pop si
pop dx
pop cx
pop bx
pop ax
iret


print:
push es
push ax
push cx
push dx
mov ax,0xb800
mov es,ax
mov dx,0x0720    ;space
mov di,[cs:locations+bx]
mov [es:di],dx
add di,160
mov ax,[box_location]
cmp ax,di
je skip_print
mov dx,[cs:ascii+bx]
mov cx,[cs:colors+bx]
mov dh,cl
mov [es:di],dx
mov [locations+bx],di
mov ax,[box_location]


cmp di,4000
jb end_print



skip_print:
cmp ax,di
je word_catched
inc word [missed]
cmp word [missed],10
jb skip1
mov word [track],1

skip1:

jmp skip

word_catched:
mov word[es:di],0x07DC
mov [box_location],di
inc word [catched]

skip:
mov di,156
push word [catched]
call printnum

mov di,316
push word [missed]
call printnum
dec word [word_count]

call update_alphabets


end_print:
pop dx
pop cx
pop ax
pop es
ret


game_over:
call clrscr
mov ax,0xb800
mov es,ax
mov di,1838
mov si,message3
mov ah,0x04
mov cx,9
print3:
mov al,[si]
mov [es:di],ax
inc si
add di,2
loop print3
ret


update_alphabets:
push es
push ax
push cx
push dx
push si
push di

mov ax,0xb800
mov es,ax


;loop to generate random alphabets at random columns
loop_to_generate_alphabets1:
sub sp, 2
push 25
call randG
pop dx
add dx,65
mov [ascii+bx],dx
mov cl,dl


;speed
sub sp, 2
push 65
call randG
pop dx
add dx,5
mov [speed_array+bx],dx


mov ax,2
sub sp, 2
push 70
call randG
pop dx
mul dx
mov di,ax      ;column number
mov [locations+bx],ax
add bx,2
mov [es:di],cx

inc word [word_count]
cmp word [word_count],6
je end_update_alphabets

jmp loop_to_generate_alphabets1

end_update_alphabets:
pop di
pop si
pop dx
pop cx
pop ax
pop es
ret



printing_alphabets:
push es
push ax
push bx
push cx
push dx
push si
push di

mov cx,6
mov ax,0xb800
mov es,ax
mov si,0

;loop to generate random alphabets at random columns
loop_to_generate_alphabets:
sub sp, 2
push 25
call randG
pop dx
add dx,65

mov [ascii+si],dx
mov bl,dl


;speed
sub sp, 2
push 65
call randG
pop dx
add dx,5
mov [speed_array+si],dx


mov ax,2
sub sp, 2
push 70
call randG
pop dx
mul dx
mov di,ax      ;column number
mov [locations+si],ax
add si,2
mov [es:di],bx

inc word [word_count]
cmp word [word_count],6
je end_printing_alphabets

loop loop_to_generate_alphabets

end_printing_alphabets:
pop di
pop si
pop dx
pop cx
pop bx
pop ax
pop es
ret

start1:
call clrscr



mov ax,0xb800
mov es,ax
mov di,142
mov si,message1
mov ah,0x07
mov cx,5
print1:
mov al,[si]
mov [es:di],ax
inc si
add di,2
loop print1

mov di,302
mov si,message2
mov ah,0x07
mov cx,6
print2:
mov al,[si]
mov [es:di],ax
inc si
add di,2
loop print2

call printing_alphabets

mov di,156
push word [catched]
call printnum

mov di,316
push word [missed]
call printnum


mov si,3920

mov di,3920
mov ah,0x07
mov al,0xDC
mov word[es:di],ax
mov [box_location],di


mov ax,0
mov es,ax
mov ax,[es:9*4]
mov [oldisr],ax
mov ax,[es:9*4+2]
mov [oldisr+2],ax
mov ax,[es:8*4]
mov [oldtimer],ax
mov ax,[es:8*4+2]
mov [oldtimer+2],ax


cli
mov word [es:8*4],timer
mov word [es:8*4+2],cs
mov word [es:9*4],box
mov word [es:9*4+2],cs
sti

 
l1:
cmp word [track],1
je gameover
jmp l1


gameover:
call clrscr

mov di,78
mov si,message3
mov ah,0x07
mov cx,9
print4:
mov al,[si]
mov [es:di],ax
inc si
add di,2
loop print4
mov ax,[oldisr]
mov bx,[oldisr+2]
mov cx,[oldtimer]
mov dx,[oldtimer+2]

mov ax,0
mov es,ax
mov ax,[oldisr]
cli
mov [es:9*4],ax
mov [es:9*4+2],bx
mov [es:8*4],cx
mov [es:8*4+2],dx
sti
 
mov ax,0x4c00
int 21h