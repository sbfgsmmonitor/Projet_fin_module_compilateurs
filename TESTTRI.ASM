.model small
Pile Segment Para Public 'pile'
.stack 8192
Pile Ends
Donnees Segment Para Public 'donnees'
    C1   DW 1
    C2   DW 10
    C3   DB 27
    DB "Entrer 10 nombres (0=fin) :"
    C4   DW 1
    C5   DW 1
    C6   DW 10
    C7   DB 4
    DB " => "
    C8   DW 0
    C9   DW 1
    C10   DW 11
    C11   DW 1
    C12   DW 1
    C13   DW 10
    C14   DW 1
    C15   DW 1
    C16   DW 1
    C17   DW 1
    C18   DW 1
    C19   DB 4
    DB " => "
    C20   DW 1
    C21   DB 25
    DB "**** Vous avez introduis "
    C22   DB 10
    DB " nombre(s)"
    C23   DW 0
    ptr_f     DW ?
    call_tab  DB 512 dup (?) ;; 128*4
    top_var   DW ?
    var_area  DB 32767 dup (?)
    cr_lf     DB 2,0Dh,0Ah
    read_pr   DB 2,"? "
    err_msg0  DB "Erreur … l'execution : $"
    err_div   DB "102 (Division par z‚ro)",13,10,"$"
    err_stk   DB "103 (Pile satur‚e)",13,10,"$"
    err_tab   DB "100 (Indice hors limite)",13,10,"$"
    err_msg1  DB "[Execution is Interrupted]",13,10,"$"
Donnees Ends
Code Segment Para Public 'code'
    assume cs:code,ds:donnees,ss:pile
eval_ofs proc near
    mov ax,ptr_f
    shl ax,1
    shl ax,1
    add ax,offset call_tab
cherche_ofs:
    mov si,ax
    cmp cx,word ptr [si]
    jz trouve_ofs
    sub ax,4
    jmp cherche_ofs
trouve_ofs:
    add ax,2
    mov si,ax
    mov bx,word ptr [si]
    add bx,dx
    ret
eval_ofs endp
proc_head proc near
    inc ptr_f
    cmp ptr_f,128
    jnz fph
    mov dx,offset err_stk
    call proc_err
fph:
    mov ax,ptr_f
    shl ax,1
    shl ax,1
    add ax,offset call_tab
    mov si,ax
    mov word ptr [si],dx
    inc si
    inc si
    mov ax,top_var
    mov word ptr [si],ax
    mov ax,si
    ret
proc_head endp
prog_head proc near
    mov ptr_f,0
    mov ax,offset call_tab
    mov si,ax
    xor ax,ax
    mov word ptr [si],ax
    inc si
    inc si
    mov ax,offset var_area
    mov top_var,ax
    mov word ptr [si],ax
    ret
prog_head endp
num2str proc near
    mov ax,dx
    xor cl,cl
    mov bx,10
    xor ch,ch
    test ah,80h
    jz dn2s
    inc ch
    xor ax,ax
    sub ax,dx
dn2s:
    or ax,ax
    jz fn2s
    xor dx,dx
    div bx
    push dx
    inc cl
    jmp dn2s
fn2s:
    or cl,cl
    jnz en2s
    inc cl
    xor dx,dx
    push dx
en2s:
    add cl,ch
    mov dx,top_var
    mov si,dx
    mov byte ptr [si],cl
    inc si
    sub cl,ch
    or ch,ch
    jz hn2s
    mov byte ptr [si],"-"
    inc si
hn2s:
    or cl,cl
    jz gn2s
    pop bx
    add bl,30h
    mov byte ptr [si],bl
    inc si
    dec cl
    jmp hn2s
gn2s:
    mov bx,si
    mov dx,top_var
    mov top_var,bx
    ret
num2str endp
str2num proc near
    mov si,dx
    mov cl,byte ptr [si]
    inc si
    xor ax,ax
js2n:
    or cl,cl
    jz is2n
    mov ch,byte ptr [si]
    cmp ch," "
    jnz ks2n
    inc si
    dec cl
    jmp js2n
ks2n:
    or cl,cl
    jz is2n
    mov ch,byte ptr [si]
    cmp ch,"+"
    jnz hs2n
    inc si
    dec cl
    jmp is2n
hs2n:
    cmp ch,"-"
    jnz is2n
    mov dl,1
    push dx
    inc si
    dec cl
    jmp es2n
is2n:
    push ax
es2n:
    or cl,cl
    jz fs2n
    mov ch,byte ptr [si]
    cmp ch," "
    jz  gs2n
    cmp ch,30h
    jl  fs2n
    cmp ch,39h
    jg  fs2n
    sub ch,30h
    mov bx,10
    xor dx,dx
    mul bx
    xor dx,dx
    mov dl,ch
    add ax,dx
    inc si
gs2n:
    dec cl
    jmp es2n
fs2n:
    pop dx
    or dl,dl
    jz ls2n
    mov dx,ax
    xor ax,ax
    sub ax,dx
ls2n:
    mov dx,ax
    ret
str2num endp
wrt_str proc near
    xor cx,cx
    mov si,dx
    mov cl,byte ptr [si]
    inc dx
    xor bx,bx
    mov ah,40h
    int 21h
    ret
wrt_str endp
wrt_crlf proc near
    mov dx,offset cr_lf
    call wrt_str
    ret
wrt_crlf endp
wrt_prompt proc near
    mov dx,offset read_pr
    call wrt_str
    ret
wrt_prompt endp
read_str proc near
    call wrt_prompt
    mov dx,top_var
    push dx
    mov si,dx
    mov byte ptr [si],255
    mov ah,0Ah
    int 21h
    pop dx
    inc dx
    mov si,dx
    mov al,byte ptr [si]
    ret
read_str endp
proc_err proc near
    push dx
    call wrt_crlf
    mov dx,offset err_msg0
    mov ah,09h
    int 21h
    pop dx
    mov ah,09h
    int 21h
    mov dx,offset err_msg1
    mov ah,09h
    int 21h
    mov ax,4c01h
    int 21h
    ret
proc_err endp
str_conc proc near
    mov dx,top_var
    mov si,ax
    mov cl,byte ptr [si]
    add cl,byte ptr [bx]
    push bx
    mov bx,dx
    mov byte ptr [bx],cl
    mov cl,byte ptr [si]
    inc dx
    inc ax
cbn0:
    or cl,cl
    jz ccn0
    mov si,ax
    mov bl,byte ptr [si]
    mov si,dx
    mov byte ptr [si],bl
    inc dx
    inc ax
    dec cl
    jmp cbn0
ccn0:
    pop ax
    mov si,ax
    mov cl,byte ptr [si]
    inc ax
cdn0:
    or cl,cl
    jz cen0
    mov si,ax
    mov bl,byte ptr [si]
    mov si,dx
    mov byte ptr [si],bl
    inc dx
    inc ax
    dec cl
    jmp cdn0
cen0:
    mov ax,top_var
    mov top_var,dx
    ret
str_conc endp
str_egal proc near
    mov si,ax
    mov cl,byte ptr [si]
    mov ch,byte ptr [bx]
    inc ax
    inc bx
egl1:
    or cl,cl
    jz egf1
    or ch,ch
    jz egf1
    mov si,ax
    mov dl,byte ptr [si]
    cmp dl,byte ptr [bx]
    jne egy1
    inc ax
    inc bx
    dec cl
    dec ch
    jmp egl1
egf1:
    cmp cl,ch
    jz egx1
egy1:
    xor ax,ax
    jmp fgl1
egx1:
    mov ax,1
fgl1:
    ret
str_egal endp
str_diff proc near
    mov si,ax
    mov cl,byte ptr [si]
    mov ch,byte ptr [bx]
    inc ax
    inc bx
egl2:
    or cl,cl
    jz egf2
    or ch,ch
    jz egf2
    mov si,ax
    mov dl,byte ptr [si]
    cmp dl,byte ptr [bx]
    jne egy2
    inc ax
    inc bx
    dec cl
    dec ch
    jmp egl2
egf2:
    cmp cl,ch
    jz egx2
egy2:
    mov ax,1
    jmp fgl2
egx2:
    xor ax,ax
fgl2:
    ret
str_diff endp
str_sup proc near
    mov si,ax
    mov cl,byte ptr [si]
    mov ch,byte ptr [bx]
    inc ax
    inc bx
egl3:
    or cl,cl
    jz egf3
    or ch,ch
    jz egf3
    mov si,ax
    mov dl,byte ptr [si]
    cmp dl,byte ptr [bx]
    jne egy3
    inc ax
    inc bx
    dec cl
    dec ch
    jmp egl3
egf3:
    cmp cl,ch
egy3:
    jg egx3
    xor ax,ax
    jmp fgl3
egx3:
    mov ax,1
fgl3:
    ret
str_sup endp
str_inf proc near
    mov si,ax
    mov cl,byte ptr [si]
    mov ch,byte ptr [bx]
    inc ax
    inc bx
egl4:
    or cl,cl
    jz egf4
    or ch,ch
    jz egf4
    mov si,ax
    mov dl,byte ptr [si]
    cmp dl,byte ptr [bx]
    jne egy4
    inc ax
    inc bx
    dec cl
    dec ch
    jmp egl4
egf4:
    cmp cl,ch
egy4:
    jl egx4
    xor ax,ax
    jmp fgl4
egx4:
    mov ax,1
fgl4:
    ret
str_inf endp
str_supeg proc near
    mov si,ax
    mov cl,byte ptr [si]
    mov ch,byte ptr [bx]
    inc ax
    inc bx
egl5:
    or cl,cl
    jz egf5
    or ch,ch
    jz egf5
    mov si,ax
    mov dl,byte ptr [si]
    cmp dl,byte ptr [bx]
    jne egy5
    inc ax
    inc bx
    dec cl
    dec ch
    jmp egl5
egf5:
    cmp cl,ch
egy5:
    jge egx5
    xor ax,ax
    jmp fgl5
egx5:
    mov ax,1
fgl5:
    ret
str_supeg endp
str_infeg proc near
    mov si,ax
    mov cl,byte ptr [si]
    mov ch,byte ptr [bx]
    inc ax
    inc bx
egl6:
    or cl,cl
    jz egf6
    or ch,ch
    jz egf6
    mov si,ax
    mov dl,byte ptr [si]
    cmp dl,byte ptr [bx]
    jne egy6
    inc ax
    inc bx
    dec cl
    dec ch
    jmp egl6
egf6:
    cmp cl,ch
egy6:
    jle egx6
    xor ax,ax
    jmp fgl6
egx6:
    mov ax,1
fgl6:
    ret
str_infeg endp
Pr4 PROC NEAR
    mov dx,1
    call proc_head
    mov ax,top_var
    push ax
    add ax,2
    mov top_var,ax
    mov ax,top_var
    push ax
    mov ax,offset C3
    push ax
    pop dx
    call wrt_str
    call wrt_crlf
    pop ax
    mov top_var,ax
    mov ax,top_var
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov ax,C4
    push ax
    pop ax
    pop bx
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    pop ax
    mov word ptr [bx],ax
    pop ax
    mov top_var,ax
    mov ax,top_var
    push ax
    mov cx,0
    mov dx,20
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov ax,C5
    push ax
    pop bx
    xor ax,ax
    sub ax,bx
    push ax
    pop ax
    pop bx
    push ax
    mov cx,0
    mov dx,20
    call eval_ofs
    pop ax
    mov word ptr [bx],ax
    pop ax
    mov top_var,ax
Wh18:
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov ax,C6
    push ax
    pop bx
    pop ax
    cmp ax,bx
    jg dif21
    mov ax,1
    jmp egl21
dif21:
    xor ax,ax
egl21:
    push ax
    POP ax
    OR ax,ax
    JNZ do18
    JMP Ff18
do18:
    mov ax,top_var
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    pop dx
    call num2str
    call wrt_str
    mov ax,offset C7
    push ax
    pop dx
    call wrt_str
    call wrt_crlf
    pop ax
    mov top_var,ax
    mov ax,top_var
    push ax
    call read_str
    or al,al
    jnz srd29
    mov si,dx
    inc byte ptr [si]
    inc dx
    mov si,dx
    mov byte ptr [si],"0"
    dec dx
srd29:
    call str2num
    push dx
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,0
    mov dx,0
    call eval_ofs
    pop ax
    cmp ax,1
    jnl stb32
etb32:
    mov dx,offset err_tab
    call proc_err
stb32:
    cmp ax,10
    jg etb32
    sub ax,1
    pop cx
    shl ax,1
    add bx,ax
    mov word ptr [bx],cx
    call wrt_crlf
    pop ax
    mov top_var,ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,0
    mov dx,0
    call eval_ofs
    pop ax
    cmp ax,1
    jnl stb36
etb36:
    mov dx,offset err_tab
    call proc_err
stb36:
    cmp ax,10
    jg etb36
    sub ax,1
    shl ax,1
    add bx,ax
    mov cx,word ptr [bx]
    push cx
    mov ax,C8
    push ax
    pop bx
    pop ax
    cmp ax,bx
    jnz dif38
    mov ax,1
    jmp egl38
dif38:
    xor ax,ax
egl38:
    push ax
    POP ax
    OR ax,ax
    JNZ th33
    JMP El33
th33:
    mov ax,top_var
    push ax
    mov cx,0
    mov dx,20
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov ax,C9
    push ax
    pop bx
    pop ax
    sub ax,bx
    push ax
    pop ax
    pop bx
    push ax
    mov cx,0
    mov dx,20
    call eval_ofs
    pop ax
    mov word ptr [bx],ax
    pop ax
    mov top_var,ax
    mov ax,top_var
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov ax,C10
    push ax
    pop ax
    pop bx
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    pop ax
    mov word ptr [bx],ax
    pop ax
    mov top_var,ax
    JMP Fs33
El33:
Fs33:
    mov ax,top_var
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov ax,C11
    push ax
    pop bx
    pop ax
    add ax,bx
    push ax
    pop ax
    pop bx
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    pop ax
    mov word ptr [bx],ax
    pop ax
    mov top_var,ax
    JMP Wh18
Ff18:
    mov cx,0
    mov dx,20
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov ax,C12
    push ax
    pop bx
    xor ax,ax
    sub ax,bx
    push ax
    pop bx
    pop ax
    cmp ax,bx
    jnz dif60
    mov ax,1
    jmp egl60
dif60:
    xor ax,ax
egl60:
    push ax
    POP ax
    OR ax,ax
    JNZ th56
    JMP El56
th56:
    mov ax,top_var
    push ax
    mov cx,0
    mov dx,20
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov ax,C13
    push ax
    pop ax
    pop bx
    push ax
    mov cx,0
    mov dx,20
    call eval_ofs
    pop ax
    mov word ptr [bx],ax
    pop ax
    mov top_var,ax
    JMP Fs56
El56:
Fs56:
    pop ax
    mov top_var,ax
    dec ptr_f
    ret
Pr4 endp
Pr67 PROC NEAR
    mov dx,1
    call proc_head
    mov ax,top_var
    push ax
    add ax,6
    mov top_var,ax
    mov ax,top_var
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov ax,C14
    push ax
    pop ax
    pop bx
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    pop ax
    mov word ptr [bx],ax
    pop ax
    mov top_var,ax
Wh75:
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,0
    mov dx,20
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    pop bx
    pop ax
    cmp ax,bx
    jnl dif78
    mov ax,1
    jmp egl78
dif78:
    xor ax,ax
egl78:
    push ax
    POP ax
    OR ax,ax
    JNZ do75
    JMP Ff75
do75:
    mov ax,top_var
    push ax
    mov cx,1
    mov dx,2
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov ax,C15
    push ax
    pop bx
    pop ax
    add ax,bx
    push ax
    pop ax
    pop bx
    push ax
    mov cx,1
    mov dx,2
    call eval_ofs
    pop ax
    mov word ptr [bx],ax
    pop ax
    mov top_var,ax
Wh86:
    mov cx,1
    mov dx,2
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,0
    mov dx,20
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    pop bx
    pop ax
    cmp ax,bx
    jg dif89
    mov ax,1
    jmp egl89
dif89:
    xor ax,ax
egl89:
    push ax
    POP ax
    OR ax,ax
    JNZ do86
    JMP Ff86
do86:
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,0
    mov dx,0
    call eval_ofs
    pop ax
    cmp ax,1
    jnl stb94
etb94:
    mov dx,offset err_tab
    call proc_err
stb94:
    cmp ax,10
    jg etb94
    sub ax,1
    shl ax,1
    add bx,ax
    mov cx,word ptr [bx]
    push cx
    mov cx,1
    mov dx,2
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,0
    mov dx,0
    call eval_ofs
    pop ax
    cmp ax,1
    jnl stb97
etb97:
    mov dx,offset err_tab
    call proc_err
stb97:
    cmp ax,10
    jg etb97
    sub ax,1
    shl ax,1
    add bx,ax
    mov cx,word ptr [bx]
    push cx
    pop bx
    pop ax
    cmp ax,bx
    jng dif98
    mov ax,1
    jmp egl98
dif98:
    xor ax,ax
egl98:
    push ax
    POP ax
    OR ax,ax
    JNZ th91
    JMP El91
th91:
    mov ax,top_var
    push ax
    mov cx,1
    mov dx,4
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,0
    mov dx,0
    call eval_ofs
    pop ax
    cmp ax,1
    jnl stb103
etb103:
    mov dx,offset err_tab
    call proc_err
stb103:
    cmp ax,10
    jg etb103
    sub ax,1
    shl ax,1
    add bx,ax
    mov cx,word ptr [bx]
    push cx
    pop ax
    pop bx
    push ax
    mov cx,1
    mov dx,4
    call eval_ofs
    pop ax
    mov word ptr [bx],ax
    pop ax
    mov top_var,ax
    mov ax,top_var
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,0
    mov dx,0
    call eval_ofs
    pop ax
    cmp ax,1
    jnl stb108
etb108:
    mov dx,offset err_tab
    call proc_err
stb108:
    cmp ax,10
    jg etb108
    sub ax,1
    shl ax,1
    add bx,ax
    mov cx,word ptr [bx]
    push cx
    mov cx,1
    mov dx,2
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,0
    mov dx,0
    call eval_ofs
    pop ax
    cmp ax,1
    jnl stb111
etb111:
    mov dx,offset err_tab
    call proc_err
stb111:
    cmp ax,10
    jg etb111
    sub ax,1
    shl ax,1
    add bx,ax
    mov cx,word ptr [bx]
    push cx
    pop ax
    pop bx
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,0
    mov dx,0
    call eval_ofs
    pop ax
    cmp ax,1
    jnl stb109
etb109:
    mov dx,offset err_tab
    call proc_err
stb109:
    cmp ax,10
    jg etb109
    sub ax,1
    pop cx
    shl ax,1
    add bx,ax
    mov word ptr [bx],cx
    pop ax
    mov top_var,ax
    mov ax,top_var
    push ax
    mov cx,1
    mov dx,2
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,0
    mov dx,0
    call eval_ofs
    pop ax
    cmp ax,1
    jnl stb116
etb116:
    mov dx,offset err_tab
    call proc_err
stb116:
    cmp ax,10
    jg etb116
    sub ax,1
    shl ax,1
    add bx,ax
    mov cx,word ptr [bx]
    push cx
    mov cx,1
    mov dx,4
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    pop ax
    pop bx
    push ax
    mov cx,1
    mov dx,2
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,0
    mov dx,0
    call eval_ofs
    pop ax
    cmp ax,1
    jnl stb117
etb117:
    mov dx,offset err_tab
    call proc_err
stb117:
    cmp ax,10
    jg etb117
    sub ax,1
    pop cx
    shl ax,1
    add bx,ax
    mov word ptr [bx],cx
    pop ax
    mov top_var,ax
    JMP Fs91
El91:
Fs91:
    mov ax,top_var
    push ax
    mov cx,1
    mov dx,2
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,1
    mov dx,2
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov ax,C16
    push ax
    pop bx
    pop ax
    add ax,bx
    push ax
    pop ax
    pop bx
    push ax
    mov cx,1
    mov dx,2
    call eval_ofs
    pop ax
    mov word ptr [bx],ax
    pop ax
    mov top_var,ax
    JMP Wh86
Ff86:
    mov ax,top_var
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov ax,C17
    push ax
    pop bx
    pop ax
    add ax,bx
    push ax
    pop ax
    pop bx
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    pop ax
    mov word ptr [bx],ax
    pop ax
    mov top_var,ax
    JMP Wh75
Ff75:
    pop ax
    mov top_var,ax
    dec ptr_f
    ret
Pr67 endp
Pr133 PROC NEAR
    mov dx,1
    call proc_head
    mov ax,top_var
    push ax
    add ax,2
    mov top_var,ax
    mov ax,top_var
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov ax,C18
    push ax
    pop ax
    pop bx
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    pop ax
    mov word ptr [bx],ax
    pop ax
    mov top_var,ax
Wh139:
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,0
    mov dx,20
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    pop bx
    pop ax
    cmp ax,bx
    jg dif142
    mov ax,1
    jmp egl142
dif142:
    xor ax,ax
egl142:
    push ax
    POP ax
    OR ax,ax
    JNZ do139
    JMP Ff139
do139:
    mov ax,top_var
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    pop dx
    call num2str
    call wrt_str
    mov ax,offset C19
    push ax
    pop dx
    call wrt_str
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,0
    mov dx,0
    call eval_ofs
    pop ax
    cmp ax,1
    jnl stb151
etb151:
    mov dx,offset err_tab
    call proc_err
stb151:
    cmp ax,10
    jg etb151
    sub ax,1
    shl ax,1
    add bx,ax
    mov cx,word ptr [bx]
    push cx
    pop dx
    call num2str
    call wrt_str
    call wrt_crlf
    pop ax
    mov top_var,ax
    mov ax,top_var
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov ax,C20
    push ax
    pop bx
    pop ax
    add ax,bx
    push ax
    pop ax
    pop bx
    push ax
    mov cx,1
    mov dx,0
    call eval_ofs
    pop ax
    mov word ptr [bx],ax
    pop ax
    mov top_var,ax
    JMP Wh139
Ff139:
    pop ax
    mov top_var,ax
    dec ptr_f
    ret
Pr133 endp
MAIN proc far
    mov ax,donnees
    mov ds,ax
    call prog_head
    mov ax,top_var
    add ax,22
    mov top_var,ax
    call Pr4
    mov ax,top_var
    push ax
    mov ax,offset C21
    push ax
    pop dx
    call wrt_str
    mov cx,0
    mov dx,20
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    pop dx
    call num2str
    call wrt_str
    mov ax,offset C22
    push ax
    pop dx
    call wrt_str
    call wrt_crlf
    pop ax
    mov top_var,ax
    mov cx,0
    mov dx,20
    call eval_ofs
    mov ax,word ptr [bx]
    push ax
    mov ax,C23
    push ax
    pop bx
    pop ax
    cmp ax,bx
    jng dif171
    mov ax,1
    jmp egl171
dif171:
    xor ax,ax
egl171:
    push ax
    POP ax
    OR ax,ax
    JNZ th168
    JMP El168
th168:
    call Pr67
    call Pr133
    JMP Fs168
El168:
Fs168:
    mov ax,4c00h
    int 21h
MAIN endp
code ends
     end MAIN
