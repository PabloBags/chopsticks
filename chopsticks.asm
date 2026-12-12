# Chopsticks

        .data
hands:   .word 1, 1, 1, 1
welcome: .asciiz "Welcome to Chopsticks!\n\n"
turn1:   .asciiz "Player 1 (bottom)'s Turn:\n"
turn2:   .asciiz "Player 2 (top)'s Turn:\n"
menu:    .asciiz "Enter 1 to split.\nEnter 2 to use left hand.\nEnter 3 to use right hand.\n"
menu2:   .asciiz "Enter 2 to attack left hand.\nEnter 3 to attack right hand.\n"
illegal: .asciiz "ILLEGAL MOVE!\n"
tabs:    .asciiz "\t\t"
lines:   .asciiz "\n\n\n"
newline: .asciiz "\n\n"
win1:    .asciiz "Player 1 wins!\n"
win2:    .asciiz "Player 2 wins!\n"

        .text
main:
        li   $v0, 4
        la   $a0, welcome
        syscall
        jal  board
        li   $s0, 0

loop:
        
        la   $s2, hands
        addi $s3, $s2, 8
        la   $a0, turn1
        beq  $s0, $zero, ask
        la   $s3, hands
        addi $s2, $s3, 8
        la   $a0, turn2
ask:
        li   $v0, 4
        syscall
        la   $a0, menu
        syscall
        li   $v0, 5
        syscall
        li   $t0, 1
        bne  $v0, $t0, attack

        
        lw   $t1, 0($s2)
        lw   $t2, 4($s2)
        beq  $t1, $zero, split
        bne  $t2, $zero, bad
        move $t2, $t1
split:
        beq  $t2, $zero, bad
        andi $t3, $t2, 1
        bne  $t3, $zero, bad
        srl  $t2, $t2, 1
        sw   $t2, 0($s2)
        sw   $t2, 4($s2)
        j    done

attack:
        # 2 -> offset 0 (left), 3 -> offset 4 (right)
        addi $t0, $v0, -2
        sll  $t0, $t0, 2
        add  $t0, $t0, $s2
        lw   $t1, 0($t0)
        beq  $t1, $zero, bad

        li   $v0, 4
        la   $a0, menu2
        syscall
        li   $v0, 5
        syscall
        addi $t0, $v0, -2
        sll  $t0, $t0, 2
        add  $t0, $t0, $s3
        lw   $t2, 0($t0)
        beq  $t2, $zero, bad

        add  $t2, $t2, $t1
        li   $t3, 5
        div  $t2, $t3
        mfhi $t2
        sw   $t2, 0($t0)

done:
        jal  board
        # check if other player is out
        lw   $t1, 0($s3)
        lw   $t2, 4($s3)
        add  $t1, $t1, $t2
        beq  $t1, $zero, win
        xori $s0, $s0, 1
        j    loop

bad:
        li   $v0, 4
        la   $a0, illegal
        syscall
        jal  board
        j    loop

win:
        li   $v0, 4
        la   $a0, win1
        beq  $s0, $zero, end
        la   $a0, win2
end:
        syscall
        li   $v0, 10
        syscall


        la   $t4, hands
        li   $v0, 1
        lw   $a0, 12($t4)
        syscall
        li   $v0, 4
        la   $a0, tabs
        syscall
        li   $v0, 1
        lw   $a0, 8($t4)
        syscall
        li   $v0, 4
        la   $a0, lines
        syscall
        li   $v0, 1
        lw   $a0, 0($t4)
        syscall
        li   $v0, 4
        la   $a0, tabs
        syscall
        li   $v0, 1
        lw   $a0, 4($t4)
        syscall
        li   $v0, 4
        la   $a0, newline
        syscall
        jr   $ra