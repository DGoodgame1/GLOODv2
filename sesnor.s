	#include <xc.inc>
	
;global	write_data_start, check_ack, send_byte, stop_write
;global	read_data_start, read_byte, read_last_byte, stop_read
global	init_sensor, read_sensor, write_data_start, send_byte, stop_write
global	read_data_start, read_last_byte, stop_read, multi_init, sensei
global	sen_lf_l, sen_lf_h
extrn	add_sel, mux_add, sen_add_r, sen_add_w, sen_sel, mux_select
	
psect udata_acs
 
sen_lf_h: ds 1
sen_lf_l: ds 1	;data bytes for left sensor
sen_rg_h: ds 1
sen_rg_l: ds 1	;data bytes for right sensor
sen_up_h: ds 1
sen_up_l: ds 1	;data bytes for up sensor
sen_dn_h: ds 1
sen_dn_l: ds 1	;data bytes for down sensor
temp_var: ds 1
    

psect sesnor, class = CODE
 
check_transmit:			    ;designed with help from Google Gemini
    btfsc   SSP2STAT, 2, A	    ;checks if trasnmit is in progress
    bra	    check_transmit	    ;skips only when transmit finished
    call    check_idle
    return

check_idle:
    movf    SSP2CON2, W, A	    ;gets SSP2CON2
    andlw   0x1F		    ;selects only the bits that indicate bus activity (SEN, RSEN, PEN, RCEN, ACKEN)
    bnz	    check_idle		    ;repeats until all bits are zero
    return
    
 
write_data_start:
    call    check_transmit
    bcf	    PIR2, 4, A
    bsf	    SSP2CON2, 0, A	    ;set start bit (auto-cleared)
    call    check_transmit
    movff   add_sel, SSP2BUF	    ;send slave address (first 7 bits) and W bit
    call    check_transmit
    call    check_ack
    return
    
check_ack:
    btfsc   SSP2CON2, 6, A	    ;bit 6 of SSP2CON2 is 0 if slave has received
    bra	    check_ack
    return

send_byte:			    ;moves WREG into buffer and sends it
    movwf   SSP2BUF, A
    call    check_transmit
    call    check_ack
    return
    
stop_write:			    ;sets stop bit
    bsf	    SSP2CON2, 2, A
    call    check_transmit
    return
    
read_data_start:
    bsf	    SSP2CON2, 0, A	    ;sets start bit (auto-cleared)
    call    check_transmit
    movff   add_sel, SSP2BUF	    ;send slave address (first 7 bits) and R bit
    call    check_transmit
    call    check_ack
    return
    
read_last_byte:
    call    check_transmit
    bsf	    SSP2CON2, 3, A	    ;enable RCEN
    call    buf_full		    ;wait until buffer is full
    movff   SSP2BUF, temp_var	    ;send byte to a temporary register (WREG gets altered so cannot be used)
    bsf	    SSP2CON2, 5, A	    ;set master ack bit (to nack)
    bsf	    SSP2CON2, 4, A	    ;send ack to slave
    bcf	    SSP2CON2, 3, A	    ;Disable RCEN
    call    check_transmit
    return
    
stop_read:
    bsf	    SSP2CON2, 2, A	    ;set stop bit
    call    check_transmit
    return
    
buf_full:
    btfss   SSP2STAT, 0, A	    ;check if buffer is full
    bra	    buf_full
    return

    
init_sensor:	;Initialise sensor
    movff   sen_add_w, add_sel
    call    write_data_start
    movlw   0b10000000		    ;no clear interrupts, not using any multi_byte protocol and config talk to control reg
    call    send_byte
    movlw   0b00000011		    ;power up sensor
    call    send_byte
    call    stop_write
    call    write_data_start
    movlw   0b10000001		    ;talk to timing reg
    call    send_byte
    movlw   0b00010010		    ;set high gain, ignore manual timing, integ time of 402ms 
    call    send_byte
    call    stop_write
    
    return
    
read_sensor:
    movff   sen_add_w, add_sel
    call    write_data_start
    movlw   0b10001100		    ;talk to channel 0 low byte reg
    call    send_byte
    call    stop_write
    movff   sen_add_r, add_sel
    call    read_data_start	    ;prep to read
    call    read_last_byte	    ;get low byte to temp_var
    call    stop_read
    movff   temp_var, POSTINC0	    ;send to FSR0 and postinc

    movff   sen_add_w, add_sel
    call    write_data_start
    movlw   0b10001101		    ;talk to channel 0 high byte reg
    call    send_byte
    call    stop_write
    movff   sen_add_r, add_sel
    call    read_data_start	    ;prep to read
    call    read_last_byte	    ;get high byte to temp_var
    call    stop_read
    movff   temp_var, POSTINC0	    ;send to FSR0 and postinc
    
    return

multi_init:
    movlw   0x01		    
    movwf   sen_sel, A		    ;set sensor select to channel 0
    call    mux_select		    ;update mux
    call    init_sensor		    ;init the left sensor
    movlw   0x04		    ;set sensor select to channel 2
    movwf   sen_sel, A	
    call    mux_select		    ;update mux
    call    init_sensor		    ;init right sensor
    movlw   0x10
    movwf   sen_sel, A		    ;sensor select channel 4
    call    mux_select
    call    init_sensor		    ;init up sensor
    movlw   0x40	
    movwf   sen_sel, A		    ;sensor select channel 6
    call    mux_select	
    call    init_sensor		    ;init down sensor
    return
    
sensei:
    lfsr    0, 0x700		    ;set FSR0 to 0x700
    movlw   0x01		    
    movwf   sen_sel, A		    ;set sensor select to channel 0
    call    mux_select		    ;update mux
    call    read_sensor		    ;read the left sensor
    movlw   0x04		    ;set sensor select to channel 2
    movwf   sen_sel, A	
    call    mux_select		    ;update mux
    call    read_sensor		    ;read right sensor
    movlw   0x10
    movwf   sen_sel, A		    ;sensor select channel 4
    call    mux_select
    call    read_sensor		    ;read up sensor
    movlw   0x40	
    movwf   sen_sel, A		    ;sensor select channel 6
    call    mux_select	
    call    read_sensor		    ;read down sensor
    return
    
    