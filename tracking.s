	#include <xc.inc>
	
global azi_h_step, azi_l_step, alt_h_step, alt_l_step, step_sizer
global get_azi_coord, get_alt_coord
	
extrn servo_azi_h, servo_azi_l, servo_alt_h, servo_alt_l

psect udata_acs
    azi_h_step: ds 1
    azi_l_step: ds 1
    alt_h_step: ds 1
    alt_l_step: ds 1
    azi_neg_reg: ds 1
    alt_neg_reg: ds 1
    
    step_sizer: ds 1	;however many 8ths you want 
    h_copy: ds 1
    
psect tracking, class=CODE

get_azi_step:	    ; calculates move steps for motor in latitude and longitude
		    ; and puts it in RAM	    
    movlb   0x07	;select bank 7 where sensor readings are
    
    movf    0x01, W, B	;move 'left' sensor high byte to W
    cpfsgt  0x03, B	;skip if 'right' > 'left'
    bra	    swapper_azi
    bra	    regular_azi
    
step_calc_azi:
    ;code to times by step_sizer/8
    mulwf   step_sizer, A   ;times sensor difference by step sizer
    ;then shift the 16-bit result 3 bits to the right to div by 8
    rrcf    PRODL, f, A
    rrcf    PRODL, f, A
    rrcf    PRODL, f, A	;shift low byte of multiplication 3 to right
    movff   PRODH, h_copy   ;make a copy of PRODH to get shifted high byte later
    rlcf    PRODH, f, A
    rlcf    PRODH, f, A
    rlcf    PRODH, f, A
    rlcf    PRODH, f, A
    rlcf    PRODH, W, A ;shift high byte of multiplication 5 to left
    iorwf   PRODL, W, A
    movwf   azi_l_step, A
    rrcf    h_copy, f, A
    rrcf    h_copy, f, A
    rrcf    h_copy, W, A
    movwf   azi_h_step, A
    
    movlb   0x00 ; reset bank select
    return  ; go back to wherever get_azi_step was called
    
swapper_azi:
    setf    azi_neg_reg, A  ;set neg_reg to 0xFF to indicate neg step
    movf    0x03, W, B
    subwf   0x01, W, B
    bra	    step_calc_azi
    
regular_azi:
    clrf    azi_neg_reg, A  ;make sure neg_reg is 0x00 to indicate pos step
    subwf   0x03, W, B
    bra	    step_calc_azi

    
get_alt_step:	    ; calculates move steps for motor in latitude and longitude
		    ; and puts it in RAM	    
    movlb   0x07	;select bank 7 where sensor readings are
    
    movf    0x05, W, B	;move 'up' sensor high byte to W
    cpfsgt  0x07, B	;skip if 'down' > 'up'
    bra	    swapper_alt
    bra	    regular_alt
    
step_calc_alt:
    ;code to times by step_sizer/8
    mulwf   step_sizer, A   ;times sensor difference by step sizer
    ;then shift the 16-bit result 3 bits to the right to div by 8
    rrcf    PRODL, f, A
    rrcf    PRODL, f, A
    rrcf    PRODL, f, A	;shift low byte of multiplication 3 to right
    movff   PRODH, h_copy   ;make a copy of PRODH to get shifted high byte later
    rlcf    PRODH, f, A
    rlcf    PRODH, f, A
    rlcf    PRODH, f, A
    rlcf    PRODH, f, A
    rlcf    PRODH, W, A ;shift high byte of multiplication 5 to left
    iorwf   PRODL, W, A
    movwf   alt_l_step, A
    rrcf    h_copy, f, A
    rrcf    h_copy, f, A
    rrcf    h_copy, W, A
    movwf   alt_h_step, A
    
    movlb   0x00 ; reset bank select
    return  ; go back to wherever get_alt_step was called
    
swapper_alt:
    setf    alt_neg_reg, A  ;set neg_reg to 0xFF to indicate neg step
    movf    0x07, W, B
    subwf   0x05, W, B
    bra	    step_calc_alt
    
regular_alt:
    clrf    alt_neg_reg, A  ;make sure neg_reg is 0x00 to indicate pos step
    subwf   0x07, W, B
    bra	    step_calc_alt
    
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;AZI COORD GETTER
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
get_azi_coord:
    call    get_azi_step
    ; check pos/neg step
    movlw   0x00
    cpfsgt  azi_neg_reg, A
    bra	    add_step
    bra	    sub_step
    
add_step:
    ; add step to current position
    movf    azi_l_step, W, A
    addwf   servo_azi_l, f, A
    movf    azi_h_step, W, A
    addwfc  servo_azi_h, f, A ; with carry
    
check_upper:
    ; check high byte hasn't exceeded upper limit on motor range
    movlw   0x0E
    cpfsgt  servo_azi_h, A
    return
    bra	    sort_me_out
    
sub_step:
    ; add step to current position
    movf    azi_l_step, W, A
    subwf   servo_azi_l, f, A
    movf    azi_h_step, W, A
    subwfb  servo_azi_h, f, A ; with borrow

check_lower:
    ; check high byte hasn't exceeded lower limit on motor range
    movlw   0x0E
    cpfslt  servo_azi_h, A
    return
    bra	    sort_me_out2
    
sort_me_out:
    movlw   0x0F
    cpfseq  servo_azi_h, A
    bra     get_azi_mark2
    bra	    check_low_b
    
check_low_b:
    movlw   0xAB
    cpfsgt  servo_azi_l, A
    return  ; go back to where get_azi_coord was called, it's fine
    bra	    get_azi_mark2
    
get_azi_mark2:
    movlw   0xBC
    subwf   servo_azi_l, f, A
    movlw   0x01
    subwfb  servo_azi_h, f, A    ;subtract the range from the coord
    bra	    check_upper
    
sort_me_out2:
    movlw   0x0D
    cpfseq  servo_azi_h, A
    bra     get_azi_mark3
    bra	    check_low_b2
    
check_low_b2:
    movlw   0xEE
    cpfslt  servo_azi_l, A
    return  ; go back to where get_azi_coord was called, it's fine
    bra	    get_azi_mark3
    
get_azi_mark3:
    movlw   0xBC
    addwf   servo_azi_l, f, A
    movlw   0x01
    addwfc  servo_azi_h, f, A    ;add the range from the coord
    bra	    check_lower
    
    
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;ALT COORD GETTER
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
get_alt_coord:
    call    get_alt_step
    ; check pos/neg step
    movlw   0x00
    cpfsgt  alt_neg_reg, A
    bra	    alt_add_step
    bra	    alt_sub_step
    
alt_add_step:
    ; add step to current position
    movf    alt_l_step, W, A
    addwf   servo_alt_l, f, A
    movf    alt_h_step, W, A
    addwfc  servo_alt_h, f, A ; with carry
    
alt_check_upper:
    ; check high byte hasn't exceeded upper limit on motor range
    movlw   0x0E
    cpfsgt  servo_alt_h, A
    return
    bra	    alt_sort_me_out
    
alt_sub_step:
    ; add step to current position
    movf    alt_l_step, W, A
    subwf   servo_alt_l, f, A
    movf    alt_h_step, W, A
    subwfb  servo_alt_h, f, A ; with borrow

alt_check_lower:
    ; check high byte hasn't exceeded lower limit on motor range
    movlw   0x0F
    cpfslt  servo_alt_h, A
    return
    bra	    alt_sort_me_out2
    
alt_sort_me_out:
    movlw   0x0F
    cpfseq  servo_alt_h, A
    bra     get_alt_mark2
    bra	    alt_check_low_b
    
alt_check_low_b:
    movlw   0x91
    cpfsgt  servo_alt_l, A
    return  ; go back to where get_alt_coord was called, it's fine
    bra	    get_alt_mark2
    
get_alt_mark2:
    movlw   0x88
    subwf   servo_alt_l, f, A
    movlw   0x01
    subwfb  servo_alt_h, f, A    ;subtract the range from the coord
    bra	    alt_check_upper
    
alt_sort_me_out2:
    movlw   0x0E
    cpfseq  servo_alt_h, A
    bra     get_alt_mark3
    bra	    alt_check_low_b2
    
alt_check_low_b2:
    movlw   0x09
    cpfslt  servo_alt_l, A
    return  ; go back to where get_alt_coord was called, it's fine
    bra	    get_alt_mark3
    
get_alt_mark3:
    movlw   0x88
    addwf   servo_alt_l, f, A
    movlw   0x01
    addwfc  servo_alt_h, f, A    ;add the range from the coord
    bra	    alt_check_lower