	#include <xc.inc>
	
global	I2C_init
	
psect udata_acs

mux_add: ds 1



psect mux, class = CODE

I2C_init:
    bsf TRISD, 5, A
    bsf TRISD, 6, A	    ;Set SDA2 and SCL2 to input (no manual toggling)

    movlw 0x9F
    movwf SSP2ADD, A    ;Set Baud rate to 400kHz

    movlw 0x40
    movwf SSP2STAT, A   ;Set baud rate control and disables SMBus

    movlw 0b00101000
    movwf SSP2CON1, A   ;Enable MSSP2 serial and set master mode
    
    return
	
    
    


