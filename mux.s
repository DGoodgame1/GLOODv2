	#include <xc.inc>
	
    psect udata_acs

    mux_add: ds 1



    psect mux, class = CODE

    I2C_init:
	bcf TRISD, 5
	bcf TRISD, 6	    ;Set SDA2 and SCL2 to output
	
	movlw 0x27
	movwf SSP2ADD, A    ;Set Baud rate to 400kHz
	
	movlw 0x00
	movwf SSP2STAT, A   ;Set baud rate control and disables SMBus
	
	movlw 0b00101000
	movwf SSP2CON1, A   ;Enable MSSP2 serial and set master mode
	
    
    


