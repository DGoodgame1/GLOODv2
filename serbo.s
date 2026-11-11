	#include <xc.inc>
	
	
global servo_azi_h, servo_azi_l, servo_alt_h, servo_alt_l
global SPI_servo_click_init, Send_servo_instruction
	
extrn delay_x4us

psect udata_acs
 
    servo_azi_h: ds 1
    servo_azi_l: ds 1
    servo_alt_h: ds 1
    servo_alt_l: ds 1
    
    servo_ins_1: ds 1
    servo_ins_2: ds 1
    servo_ins_3: ds 1
    
    zeros_counter: ds 1
    
psect serbo, class = CODE
 
SPI_servo_click_init:
    
    movlw 0x22
    movwf SSP1CON1, A   ;Set clock to f/64
    bsf CKE1	    ;Set clock edge to negative
    ;bsf SSP1CON1, 5, A	;Set MSSP1 to enable
    ;bcf SSP1CON1, 4, A	;Set clock polarity negative
    
    bcf	    TRISC, 1, A
    movlb   0x0F
    movlw   0x00
    movwf   CCPTMRS0, B	;Set ECCP2 to use timer2
    movlw   0x0C
    movwf   CCP2CON, B	;Set ECCP2 to PWM mode
    movlw   0x03
    movwf   PR2, B	;Set Timer period for PWM
    movlw   0x02
    movwf   CCPR2L, B	;Set duty cycle to 50%
    movlw   0x04
    movwf   T2CON, B	;Activate Timer 2
    movlb   0x00
    
    
    bcf TRISC, PORTC_SDO1_POSN, A   ;Set serial data port to output
    bcf TRISC, PORTC_SCK1_POSN, A   ;Set serial clock port to output
    bcf TRISE, 0, A		    ;Set chip select to output for LAT
    return
    

SPI_servo_transmit:
    movwf SSP1BUF, A

Servo_wait_transmit:
    btfss   PIR1, 3, A
    bra	    Servo_wait_transmit
    bcf	    PIR1, 3, A
    return


Servo_instruction:
    swapf   servo_azi_h, W, A	;swap 
    addwf   high(servo_azi_l), W, A
    movwf   servo_ins_1, A
    swapf   servo_azi_l, W, A
    andlw   0xF0
    addwf   servo_alt_h, A
    movwf   servo_ins_2, A
    movff   servo_alt_l, servo_ins_3
    return
    
Send_servo_instruction:
    movlw   0x15
    movwf   zeros_counter, A
    call    Servo_instruction
    movlw   0x00
    call    SPI_servo_transmit
    movf    servo_ins_1, A
    call    SPI_servo_transmit
    movf    servo_ins_2, A
    call    SPI_servo_transmit
    movf    servo_ins_3, A
    call    SPI_servo_transmit
    movlw   0x00
    call    Redundant_zeros
    bsf	    PORTE, 0, A
    movlw   0x01
    call    delay_x4us
    bcf	    PORTE, 0, A
    return

Redundant_zeros:
    cpfsgt  zeros_counter, A
    return
    call    SPI_servo_transmit
    decf    zeros_counter, F, A
    bra	    Redundant_zeros
    
    
    





