-- File: src/squad_tactics_main.adb | Version: 0.1.0 | Updated: 2026-12-07
--  Skeleton entry point: prints the title from data/text/en-GB.txt and a hash
--  of the banner line. "--fail-demo" triggers a failed check to show the trace.

with Ada.Command_Line;
with Ada.Text_IO;
with Squad_Tactics.Diagnostics;
with Squad_Tactics.Hash;
with Squad_Tactics.Native_Files;
with Squad_Tactics.Text_Table;

procedure Squad_Tactics_Main is
   use Squad_Tactics;

   Data_Path : constant String := "data/text/en-GB.txt";
   Strings   : Text_Table.Table;
begin
   if Ada.Command_Line.Argument_Count = 1
     and then Ada.Command_Line.Argument (1) = "--fail-demo"
   then
      Diagnostics.Check (False, "demo of a failed validation");
   end if;

   Text_Table.Parse (Native_Files.Read_All (Data_Path), Data_Path, Strings);
   declare
      Banner : constant String :=
        Text_Table.Get (Strings, "title") & " v" & Version;
   begin
      Ada.Text_IO.Put_Line (Banner);
      Ada.Text_IO.Put_Line (Text_Table.Get (Strings, "tagline"));
      Ada.Text_IO.Put_Line ("banner hash " & Hash.Image (Hash.FNV_1a (Banner)));
   end;
exception
   when E : others =>
      Diagnostics.Report_Exception (E);
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
end Squad_Tactics_Main;
