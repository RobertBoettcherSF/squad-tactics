-- File: src/squad_tactics-native_files.adb | Version: 0.1.0 | Updated: 2026-12-07

with Ada.Streams.Stream_IO;
with Squad_Tactics.Diagnostics;

package body Squad_Tactics.Native_Files is

   function Read_All (Path : String) return String is
      use Ada.Streams;
      File : Stream_IO.File_Type;
   begin
      begin
         Stream_IO.Open (File, Stream_IO.In_File, Path);
      exception
         when Stream_IO.Name_Error | Stream_IO.Use_Error =>
            Diagnostics.Check (False, "cannot open " & Path);
      end;
      declare
         Size   : constant Natural := Natural (Stream_IO.Size (File));
         Buffer : Stream_Element_Array (1 .. Stream_Element_Offset (Size));
         Last   : Stream_Element_Offset;
         Result : String (1 .. Size);
      begin
         Stream_IO.Read (File, Buffer, Last);
         Stream_IO.Close (File);
         Diagnostics.Check (Natural (Last) = Size, "short read " & Path);
         for I in Result'Range loop
            Result (I) := Character'Val (Buffer (Stream_Element_Offset (I)));
         end loop;
         return Result;
      end;
   end Read_All;

end Squad_Tactics.Native_Files;
