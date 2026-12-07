	#include <xc.inc>
	
global	I2C_init, mux_select
global	mux_add, sen_add_r, sen_add_w, add_sel, sen_sel
extrn	write_data_start, send_byte, stop_write, read_data_start
extrn	stop_write, read_last_byte
psect udata_acs

mux_add:    ds 1
sen_add_r:  ds 1	;sensor address + read
sen_add_w:  ds 1	;sensor address + write
add_sel:    ds 1	;dummy variable to hold address
sen_sel:    ds 1	;sensor select variable



psect mux, class = CODE

I2C_init:
    
    movlw   0b01010010
    movwf   sen_add_w, A
    movlw   0b01010011
    movwf   sen_add_r, A
    movlw   0b11100000
    movwf   mux_add, A
    bsf TRISD, 5, A
    bsf TRISD, 6, A	    ;Set SDA2 and SCL2 to input (no manual toggling)

    movlw 0x9F
    movwf SSP2ADD, A    ;Set Baud rate to 100kHz

    movlw 0x40
    movwf SSP2STAT, A   ;Set baud rate control and enable SMBus

    movlw 0b00101000
    movwf SSP2CON1, A   ;Enable MSSP2 serial and set master mode
    
    return
	
    
mux_select: ;selects the channel currently stored in sen_sel
    movff   mux_add, add_sel
    call    write_data_start
    movf    sen_sel, W, A
    call    send_byte
    call    stop_write
    return


