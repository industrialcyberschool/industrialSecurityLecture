PROGRAM main
  VAR
    Start AT %IX0.0 : BOOL;
    Stop AT %IX0.1 : BOOL := TRUE;
    Guard1 AT %IX0.2 : BOOL := TRUE;
    Guard2 AT %IX0.3 : BOOL := TRUE;
    Motor AT %QX0.0 : BOOL;
    Lamp AT %QX0.1 : BOOL;
  END_VAR

  (* Seal-in latch with guards and stop (Stop is normally closed). *)
  (* Keep each VAR line single-spaced and comment-free: OpenPLC's *)
  (* Monitoring page parses them with split(' ') and skips lines  *)
  (* that contain a comment.                                       *)
  Motor := (Start OR Motor) AND Stop AND Guard1 AND Guard2;
  Lamp  := Motor;
END_PROGRAM

CONFIGURATION Config0
  RESOURCE Res0 ON PLC
    TASK MainTask(INTERVAL := T#20ms, PRIORITY := 0);
    PROGRAM Inst0 WITH MainTask : main;
  END_RESOURCE
END_CONFIGURATION
