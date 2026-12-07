	#include <xc.inc>

	
extrn	servo_azi_h, servo_azi_l, servo_alt_h, servo_alt_l, step_sizer
extrn	SPI_servo_click_init, Send_servo_instruction
extrn	init_sensor, read_sensor, multi_init, sensei
extrn	delay_ms
extrn	I2C_init, mux_select, sen_sel
extrn	get_azi_coord, get_alt_coord
psect	code, abs
	
main:
	org	0x0
	goto	start

	org	0x100		    ; Main code starts here at address 0x100

start:	    
	movlw	3
	movwf	step_sizer, A	    ;step sizer is a proportionality constant for movement
	call	I2C_init
	call	multi_init
	call	motor_init	    ;initialise the sensors and servos
	movlw	210		    ; Delay 420ms to allow int time
	call	delay_ms
	movlw	210
	call	delay_ms
	bra	read_move
	
read_move:
	call	sensei		    ; reads in all the sensors
	call	get_azi_coord	    ; finds new azi coord
	call	get_alt_coord	    ; finds new alt coord
	call	Send_servo_instruction
	movlw	210		    ; delays 420 ms for the sensor int time
	call	delay_ms
	movlw	210
	call	delay_ms
	bra	read_move

motor_init:	;resets servos to default positions
	call	SPI_servo_click_init
	movlw	0x0E
	movwf	servo_azi_h, A
	movlw	0xCD
	movwf	servo_azi_l, A
	movlw	0x0E
	movwf	servo_alt_h, A
	movlw	0xC5
	movwf	servo_alt_l, A
	call	Send_servo_instruction
	return

