	#include <xc.inc>

	
extrn	servo_azi_h, servo_azi_l, servo_alt_h, servo_alt_l, step_sizer
extrn	SPI_servo_click_init, Send_servo_instruction
extrn	init_sensor, read_sensor, sen_lf_l, sen_lf_h, multi_init, sensei
extrn	delay_ms
extrn	I2C_init, mux_select, sen_sel
extrn	get_azi_coord, get_alt_coord
psect	code, abs
	
main:
	org	0x0
	goto	start

	org	0x100		    ; Main code starts here at address 0x100

start:	    
	clrf	TRISH, A	    ; Set H and J as outputs to check sensors
	clrf	TRISJ, A
	clrf	PORTH, A
	clrf	PORTJ, A
	movlw	3
	movwf	step_sizer
	call	I2C_init
	call	multi_init
	call	motor_init
	movlw	210		    ; Delay 420ms to allow int time
	call	delay_ms
	movlw	210
	call	delay_ms
	bra	read_move
	
read_move:
	call	sensei
	call	get_azi_coord
	call	get_alt_coord
	call	Send_servo_instruction
	movlw	255		    ; Wait about a second for us to read it
	call	delay_ms
	movlw	255
	call	delay_ms
	bra	read_move

motor_init:
	call	SPI_servo_click_init
	movlw	0x0E
	movwf	servo_azi_h, A
	movwf	servo_alt_h, A
	movlw	0xCD
	movwf	servo_azi_l, A
	movwf	servo_alt_l, A
	call	Send_servo_instruction
	return

loop:
	bra	loop
	end	main
