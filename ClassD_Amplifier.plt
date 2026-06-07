[Transient Analysis]
{
   Npanes: 3
   {
      traces: 1 {524288,0,"V(audio_in)"}
      X: ('m',0,0,0.0005,0.005)
      Y[0]: (' ',0,-2,0.5,2)
      Y[1]: (' ',0,1e308,0,-1e308)
      Volts: (' ',0,0,0,-2,0.5,2)
      Log: 0 0 0
      GridStyle: 1
      Notes: "Input Audio Signal (1kHz, 1Vp)"
   },
   {
      traces: 1 {524289,0,"V(sw)"}
      X: ('m',0,0,0.0005,0.005)
      Y[0]: (' ',0,-5,5,30)
      Y[1]: (' ',0,1e308,0,-1e308)
      Volts: (' ',0,0,0,-5,5,30)
      Log: 0 0 0
      GridStyle: 1
      Notes: "Switching Node - PWM @ 384 kHz"
   },
   {
      traces: 1 {524290,0,"V(filt_out)"}
      X: ('m',0,0,0.0005,0.005)
      Y[0]: (' ',0,-15,5,15)
      Y[1]: (' ',0,1e308,0,-1e308)
      Volts: (' ',0,0,0,-15,5,15)
      Log: 0 0 0
      GridStyle: 1
      Notes: "Output - Reconstructed Audio (LC filtered)"
   }
}
