;lAB 7
;Jacob Horsley
;RCET
;Fifth Semester
;Interrupt Program (ISR)
;Git URL:
  
;Device Setup
;-------------------------------------------------------------------------------
;Configuration
    ; CONFIG1
  CONFIG FOSC = XT ; Oscillator Selection bits (XT oscillator: Crystal/resonator on RA6/OSC2/CLKOUT and RA7/OSC1/CLKIN)
  CONFIG WDTE = OFF ; Watchdog Timer Enable bit (WDT disabled and can be enabled by SWDTEN bit of the WDTCON register)
  CONFIG PWRTE = OFF ; Power-up Timer Enable bit (PWRT disabled)
  CONFIG MCLRE = ON ; RE3/MCLR pin function select bit (RE3/MCLR pin function is MCLR)
  CONFIG CP = OFF ; Code Protection bit (Program memory code protection is disabled)
  CONFIG CPD = OFF ; Data Code Protection bit (Data memory code protection is disabled)
  CONFIG BOREN = OFF ; Brown Out Reset Selection bits (BOR disabled)
  CONFIG IESO = OFF ; Internal External Switchover bit (Internal/External Switchover mode is disabled)
  CONFIG FCMEN = OFF ; Fail-Safe Clock Monitor Enabled bit (Fail-Safe Clock Monitor is disabled)
  CONFIG LVP = OFF ; Low Voltage Programming Enable bit (RB3 pin has digital I/O, HV on MCLR must be used for programming)
; CONFIG2
  CONFIG BOR4V = BOR40V ; Brown-out Reset Selection bit (Brown-out Reset set to 4.0V)
  CONFIG WRT = OFF ; Flash Program Memory Self Write Enable bits (Write protection off)
// config statements should precede project file includes.
;Include Statements
#include <xc.inc>
  
;Code Section
;------------------------------------------------------------------------------
  
;Register/Variable Setup
  SOMEVALUE EQU 0x5f ;assign a value to a variable
;Start of Program
;Reset vector address
 PSECT resetVect,class=CODE,delta=2
    GOTO Start
  
;Setup Code that runs once at power up/reset
PSECT code,class=CODE,delta=2
;For interrupts
PSECT isrVect, class=CODE,delta=2
GOTO INTERRUPT
;--------------------------------------------------------------------------------
Start:
Setup:
;Bank 3 (for ANSELH)
BSF STATUS, 5 ; Go to Bank 3
BSF STATUS, 6 ; Go to Bank 3
CLRF ANSELH ; Sets pin function, Digital I/O
CLRF ANSEL
MOVLW 0X40
MOVWF OPTION_REG
   
;BANK 2
BSF STATUS,5
BSF STATUS,6
CLRF CM2CON1
CLRF CM2CON0

   
;Bank 1 (for TRISB, WPUB, IOCB, OPTION_REG, TRISC)
BSF STATUS, 5
BCF STATUS, 6 ; Go to Bank 1
MOVLW 0X03 ;Put bits into register
MOVWF TRISB ;The bits moved in make PortB all inputs
MOVLW 0X00 ;Load bits into register
MOVWF WPUB ;weak pullups Enabled
MOVLW 0X00 ;IOCB IS DISABLED WITH ALL ZERO'S
MOVWF IOCB ; Enables interrupt-on-change for RB0/RB1
CLRF OPTION_REG ; Clears OPTION_REG (enables pull-ups globally, etc.)
CLRF TRISC ;Enables PortC as outputs
CLRF PSTRCON ;Disable PWM
CLRF PCON ;Cleared power control register
MOVLW 0X00 ;Using the MOVLW allows for fine tuning (As opposed to CRLF)
MOVWF TRISA ;All pins set to output
MOVLW 0X02
MOVWF PIE1
MOVLW 0XFF
MOVWF PR2
   
;Bank 0 (for INTCON, ports, peripherals)
BCF STATUS, 5 ;Go to Bank 0
BCF STATUS, 6 ; Go to Bank 0
MOVLW 0XC0
MOVWF INTCON ;Controls interrupts (GIE=1, RBIE=1)
CLRF PIR1
CLRF CCP1CON ; Disables PWM
CLRF PORTB ;Clears the bits in PortB
CLRF CCP2CON ;Disables the second PWM function
CLRF PORTC ;Clears the bits in PortC
CLRF RCSTA ;Turns off the control register
CLRF SSPCON ;Turns off the serial control port
CLRF T1CON ;Turns off the timer register
CLRF PSTRCON ;Disables PWM pulse steering
CLRF CM2CON1 ;Disables Comparator 2
MOVLW 0X00
MOVWF TMR2
MOVLW 0X7C
MOVWF T2CON
   
MOVLW 0XFF
MOVWF TIMER_COUNT
;--------------------------------------------------------------------------------
;Register and value setup
TIMER_COUNT EQU 0X25 ;Software counter for overflows
WSAVE EQU 0X26
STAT_SAVE EQU 0X27
C_SAVE EQU 0X28
;--------------------------------------------------------------------------------
;Main Program Loop (Loops forever)
MAINLOOP:
    
GOTO MAINLOOP
;MOVLW 0XFF
;MOVWF PORTC
   
;MOVLW 0X05
;MOVWF T2CON
;INCF PORTC,1 ;Store in Port C
GOTO MAINLOOP
;--------------------------------------------------------------------------------
;Interrupt Service Routine
INTERRUPT:
    MOVWF WSAVE
    MOVF STATUS,0
    MOVWF STAT_SAVE
   
   BCF STATUS, 5
   BCF STATUS, 6
   BCF PIR1,1
   
   DECFSZ TIMER_COUNT, F
   BTFSC STATUS, 0
   GOTO END_ISR
   
   MOVLW 0XFF
   MOVWF TIMER_COUNT
   
   MOVF PORTC, W
   XORLW 0XFF
   MOVWF PORTC
   
END_ISR:
   
   SWAPF STAT_SAVE,W
   MOVWF STATUS
   SWAPF WSAVE, F
   SWAPF WSAVE, W
   
   RETFIE
END ;End of code. This is required