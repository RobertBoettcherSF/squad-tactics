-- File: tests/smoke.adb | Version: 0.1.0 | Updated: 2026-12-07
--  Native -gnata smoke: calls every unit once with contracts on (D-027).
--  One summary line per suite, "smoke ok" last.

with Ada.Exceptions;
with Ada.Strings.Fixed;
with Ada.Text_IO;
with Squad_Tactics.Diagnostics;
with Squad_Tactics.Hash;
with Squad_Tactics.Native_Files;
with Squad_Tactics.Text_Table;

procedure Smoke is
   use Squad_Tactics;

   procedure Suite_Hash is
   begin
      --  Published FNV-1a 64-bit test vectors.
      Diagnostics.Check (Hash.Image (Hash.FNV_1a ("")) = "cbf29ce484222325", "empty");
      Diagnostics.Check (Hash.Image (Hash.FNV_1a ("a")) = "af63dc4c8601ec8c", "a");
      Diagnostics.Check (Hash.Image (Hash.FNV_1a ("foobar")) = "85944171f73967e8", "foobar");
      Ada.Text_IO.Put_Line ("hash ok");
   end Suite_Hash;

   procedure Suite_Text_Table is
      T : Text_Table.Table;
      Raised : Boolean := False;
   begin
      Text_Table.Parse ("# c" & ASCII.LF & "a=1" & ASCII.LF & ASCII.LF & "b=x=y", "mem", T);
      Diagnostics.Check (Text_Table.Count (T) = 2, "count");
      Diagnostics.Check (Text_Table.Get (T, "b") = "x=y", "value keeps equals sign");
      begin
         Text_Table.Parse ("a=1" & ASCII.LF & "a=2", "mem", T);
      exception
         when E : Diagnostics.Validation_Failed =>
            Raised := True;
            Diagnostics.Check
              (Ada.Strings.Fixed.Index (Ada.Exceptions.Exception_Message (E), "mem:2") > 0,
               "failure names source and line");
      end;
      Diagnostics.Check (Raised, "duplicate key must fail");
      Ada.Text_IO.Put_Line ("text_table ok");
   end Suite_Text_Table;

   procedure Suite_Data is
      T : Text_Table.Table;
   begin
      Text_Table.Parse
        (Native_Files.Read_All ("data/text/en-GB.txt"), "data/text/en-GB.txt", T);
      Diagnostics.Check (Text_Table.Get (T, "title") = "Squad Tactics", "title");
      Ada.Text_IO.Put_Line ("data ok");
   end Suite_Data;
begin
   Suite_Hash;
   Suite_Text_Table;
   Suite_Data;
   Ada.Text_IO.Put_Line ("smoke ok");
end Smoke;
