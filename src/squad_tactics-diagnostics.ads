-- File: src/squad_tactics-diagnostics.ads | Version: 0.1.0 | Updated: 2026-12-07
--  Failed checks surface with file and line, and a crash prints a stack trace.
--  No suppressed warnings, no silent clamps, no fallbacks (FLEET-RULES).

with Ada.Exceptions;
with GNAT.Source_Info;

package Squad_Tactics.Diagnostics is

   Validation_Failed : exception;

   procedure Check
     (Condition : Boolean;
      Message   : String;
      Location  : String := GNAT.Source_Info.Source_Location);
   --  Raises Validation_Failed with "<Location>: <Message>" when Condition
   --  is False. Location defaults to the caller's file:line.

   procedure Report_Exception (Occurrence : Ada.Exceptions.Exception_Occurrence);
   --  Writes name, message and a symbolic stack trace to standard error.

end Squad_Tactics.Diagnostics;
