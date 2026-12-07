-- File: src/squad_tactics-text_table.adb | Version: 0.1.0 | Updated: 2026-12-07

with Squad_Tactics.Diagnostics;

package body Squad_Tactics.Text_Table is

   use Squad_Tactics.Diagnostics;

   function Image (N : Positive) return String is
      Raw : constant String := Positive'Image (N);
   begin
      return Raw (Raw'First + 1 .. Raw'Last);
   end Image;

   function Find (T : Table; Key : String) return Natural is
   begin
      for I in 1 .. T.Used loop
         if T.Items (I).Key (1 .. T.Items (I).Key_Len) = Key then
            return I;
         end if;
      end loop;
      return 0;
   end Find;

   procedure Add_Line
     (Line : String; Where : String; Into : in out Table)
   is
      Eq : Natural := 0;
   begin
      for I in Line'Range loop
         if Line (I) = '=' then
            Eq := I;
            exit;
         end if;
      end loop;
      Check (Eq > Line'First, "expected key=value", Where);
      declare
         Key   : constant String := Line (Line'First .. Eq - 1);
         Value : constant String := Line (Eq + 1 .. Line'Last);
      begin
         Check (Key'Length <= Max_Key, "key too long", Where);
         Check (Value'Length <= Max_Value, "value too long", Where);
         Check (Find (Into, Key) = 0, "duplicate key " & Key, Where);
         Check (Into.Used < Max_Entries, "too many entries", Where);
         Into.Used := Into.Used + 1;
         Into.Items (Into.Used).Key (1 .. Key'Length) := Key;
         Into.Items (Into.Used).Key_Len := Key'Length;
         Into.Items (Into.Used).Value (1 .. Value'Length) := Value;
         Into.Items (Into.Used).Value_Len := Value'Length;
      end;
   end Add_Line;

   procedure Parse (Content : String; Source : String; Into : out Table) is
      Start   : Positive := Content'First;
      Line_No : Positive := 1;

      procedure Handle (Last : Natural) is
         Line : constant String := Content (Start .. Last);
      begin
         if Line'Length > 0 and then Line (Line'First) /= '#' then
            Add_Line (Line, Source & ":" & Image (Line_No), Into);
         end if;
      end Handle;
   begin
      Into.Used := 0;
      for I in Content'Range loop
         if Content (I) = ASCII.LF then
            Handle (I - 1);
            Start := I + 1;
            Line_No := Line_No + 1;
         end if;
      end loop;
      if Start <= Content'Last then
         Handle (Content'Last);
      end if;
   end Parse;

   function Count (T : Table) return Natural is (T.Used);

   function Get (T : Table; Key : String) return String is
      Index : constant Natural := Find (T, Key);
   begin
      Check (Index > 0, "missing key " & Key);
      return T.Items (Index).Value (1 .. T.Items (Index).Value_Len);
   end Get;

end Squad_Tactics.Text_Table;
