	#include <xc.inc>

	
extrn servo_azi_h, servo_azi_l, servo_alt_h, servo_alt_l
extrn SPI_servo_click_init, Send_servo_instruction
psect	code, abs
	
main:
	org	0x0
	goto	start

	org	0x100		    ; Main code starts here at address 0x100
start:
	call	SPI_servo_click_init
	movlw	0x0F
	movwf	servo_azi_h, A
	movwf	servo_alt_h, A
	movlw	0x33
	movwf	servo_azi_l, A
	movwf	servo_alt_l, A

loop:
	call	Send_servo_instruction
	bra	loop
	end	main
