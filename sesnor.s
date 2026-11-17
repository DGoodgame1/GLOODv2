	#include <xc.inc>
	
psect udata_acs
 
sen_add: ds 1	;sensor address
sen_lf_h: ds 1
sen_lf_l: ds 1	;data bytes for left sensor
sen_rg_h: ds 1
sen_rg_l: ds 1	;data bytes for right sensor
sen_up_h: ds 1
sen_up_l: ds 1	;data bytes for up sensor
sen_dn_h: ds 1
sen_dn_l: ds 1	;data bytes for down sensor
    

psect sesnor, class = CODE
 
write_data_start:
    bsf	    SSP2CON2, 0, A	    ;Sets start bit (auto-cleared)
    movlw   0x29
	
	


