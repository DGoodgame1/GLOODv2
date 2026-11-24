	#include <xc.inc>

	
extrn	servo_azi_h, servo_azi_l, servo_alt_h, servo_alt_l
extrn	SPI_servo_click_init, Send_servo_instruction
extrn	init_sensor, read_sensor, sen_lf_l, sen_lf_h
extrn	delay_ms
extrn	I2C_init, mux_select, sen_sel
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
	call	I2C_init
	movlw	0x04
	movwf	sen_sel
	call	mux_select
	call	init_sensor
	movlw	210		    ; Delay 420ms to allow int time
	call	delay_ms
	movlw	210
	call	delay_ms
	bra	read
	
read:
	call	read_sensor
	movff	sen_lf_l, PORTJ, A
	movff	sen_lf_h, PORTH, A
	movlw	255		    ; Wait about a second for us to read it
	call	delay_ms
	movlw	255
	call	delay_ms
	movlw	255
	call	delay_ms
	movlw	255
	call	delay_ms
	bra	read

move_motor:
	call	SPI_servo_click_init
	movlw	0x0D
	movwf	servo_azi_h, A
	movwf	servo_alt_h, A
	movlw	0xE3
	movwf	servo_azi_l, A
	movwf	servo_alt_l, A
	call	Send_servo_instruction

loop:
	bra	loop
	end	main
