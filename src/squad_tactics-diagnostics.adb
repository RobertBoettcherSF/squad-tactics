-- File: src/squad_tactics-diagnostics.adb | Version: 0.1.0 | Updated: 2026-12-07

with Ada.Text_IO;
with GNAT.Traceback.Symbolic;

package body Squad_Tactics.Diagnostics is

   procedure Check
     (Condition : Boolean;
      Message   : String;
      Location  : String := GNAT.Source_Info.Source_Location) is
   begin
      if not Condition then
         raise Validation_Failed with Location & ": " & Message;
      end if;
   end Check;

   procedure Report_Exception (Occurrence : Ada.Exceptions.Exception_Occurrence) is
      use Ada.Text_IO;
   begin
      Put_Line (Standard_Error,
                "VALIDATION/CRASH: " & Ada.Exceptions.Exception_Name (Occurrence)
                & ": " & Ada.Exceptions.Exception_Message (Occurrence));
      Put_Line (Standard_Error, "Stack trace:");
      Put_Line (Standard_Error, GNAT.Traceback.Symbolic.Symbolic_Traceback (Occurrence));
   end Report_Exception;

end Squad_Tactics.Diagnostics;
