	#include <xc.inc>
	
	
global servo_azi_h, servo_azi_l, servo_alt_h, servo_alt_l
global SPI_servo_click_init, Send_servo_instruction
	
extrn delay_x4us

psect udata_acs
 
    servo_azi_h: ds 1	;reserved data space for servo inputs
    servo_azi_l: ds 1
    servo_alt_h: ds 1
    servo_alt_l: ds 1
    
    servo_ins_1: ds 1	;reserved data space for servo instructions
    servo_ins_2: ds 1
    servo_ins_3: ds 1
    
    zeros_counter: ds 1	;a counter variable, originally for sending zeros
    
psect serbo, class = CODE
 
SPI_servo_click_init:
    
    movlw 0x21
    movwf SSP1CON1, A   ;Set clock to f/16 = 4MHz
    bsf CKE1	    ;Set clock edge to negative
  
    
    bcf	    TRISC, 1, A ;allows the PWM to output
    bcf	    TRISC, 0, A ;sets RST pin to output
    bsf	    LATC, 0, A ;drive RC0 high
    movlb   0x0F
    movlw   0x00
    movwf   CCPTMRS0, B	;Set ECCP2 to use timer2
    movlw   0x0C
    movwf   CCP2CON, B	;Set ECCP2 to PWM mode
    movlw   0x4D
    movwf   PR2, B	;Set Timer period for PWM to match 204.8 kHz
    movlw   0x27
    movwf   CCPR2L, B	;Set duty cycle to 50%
    movlw   0x04
    movwf   T2CON, B	;Activate Timer 2
    movlb   0x00
    
    
    bcf TRISC, PORTC_SDO1_POSN, A   ;Set serial data port to output
    bcf TRISC, PORTC_SCK1_POSN, A   ;Set serial clock port to output
    bcf TRISE, 0, A		    ;Set chip select to output for LAT
    
    call Servo_control
    return
    
Servo_control: ;This section was made with the help of Google Gemini
		;Gemini was used to find the correct sequence of bytes for the 193 bit shift register for correct setup
    movlw   0x01 ;selects control latch instead of GS data
    call    SPI_servo_transmit
    movlw   0x08
    movwf   zeros_counter, A
    movlw   0x00
    call    Redundant_bits
    movlw   0x03
    call    SPI_servo_transmit ;Sets the servo controller to output and repeat
    movlw   0x04
    movwf   zeros_counter, A
    movlw   0x00
    call    Redundant_bits
    movlw   0x7F
    call    SPI_servo_transmit ;Sets all output channels to 100%
    movlw   0x0A
    movwf   zeros_counter, A
    movlw   0xFF
    call    Redundant_bits ;Set all the outputs on the click board to max
    bsf	    LATE, 0, A
    movlw   0x01
    call    delay_x4us
    bcf	    LATE, 0, A ;Pulse the CS channel to tell it to accept the input
    return
    
    
    
SPI_servo_transmit:
    movwf SSP1BUF, A ;Place W in the output buffer

Servo_wait_transmit:
    btfss   PIR1, 3, A
    bra	    Servo_wait_transmit
    bcf	    PIR1, 3, A
    return


Servo_instruction:
    swapf   servo_azi_h, W, A	;Take low nibble of azi_h and place it in high nibble of ins_1
    movwf   servo_ins_1, A
    swapf   servo_azi_l, W, A 
    andlw   0x0F ;Take high nibble of azi_l and place it in low nibble of W 
    iorwf   servo_ins_1, F, A ;Combine both nibbles into ins_1
    swapf   servo_azi_l, W, A 
    andlw   0xF0 ;Take the low nibble of azi_l and place it in the high nibble of ins_2
    movwf   servo_ins_2, A
    movf    servo_alt_h, W, A
    iorwf   servo_ins_2, F, A ;Place the low nibble of alt_h in ins_2
    movff   servo_alt_l, servo_ins_3 ;Place alt_l in ins_3
    return
    
Send_servo_instruction:
    movlw   0x16
    movwf   zeros_counter, A
    call    Servo_instruction
    movlw   0x00
    call    Redundant_bits ; Send 16 bytes of 0x00 to tell the click board that this is an instruction and to set channels 2-15 to 0
    movf    servo_ins_1, W, A
    call    SPI_servo_transmit ; Send servo ins_1 - 3
    movf    servo_ins_2, W, A
    call    SPI_servo_transmit
    movf    servo_ins_3, W, A
    call    SPI_servo_transmit
    bsf	    LATE, 0, A
    movlw   0x01
    call    delay_x4us
    bcf	    LATE, 0, A ;Pulse CS to tell it to execute the instruction
    return

Redundant_bits: ; Sends W Reg a number of times equal to zeros_counter
    call    SPI_servo_transmit
    decfsz  zeros_counter, F, A
    bra	    Redundant_bits
    return
    
    
    





